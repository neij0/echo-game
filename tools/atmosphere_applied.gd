extends "res://tools/lookdev_world.gd"
## Pictures and numbers of the Ocean's ACTIVE atmosphere (its rooms' looks,
## WorldAtmosphere) in the REAL game (needs a window). Run with
## --fixed-fps 60 so every frame is 1/60 s:
## godot --path . --fixed-fps 60 res://tools/atmosphere_applied.tscn -- <folder> [section ...]
## Sections:
## c_fix: C (Bioluminescent) beside the game's own look in the same paused
## frames (pulse ring, afterglow, the narrow passage, a woken safe coral beside
## mossy rock), then the sparkle test: both players swim right through a pulse
## while CONSECUTIVE frames are saved with the camera's movement
## (raw/<look>.bin + .txt, read by tools/atmosphere_twinkle.py).
## rooms: every kind of room as the game shows it, in the dark and in a pulse.
## darkness: creatures hidden in the dark, behind rock and beside the Guardian,
## before / during / after a pulse, in a calm, a danger and a special room:
## the baseline and the active atmosphere in the same paused frames.
## readable: the Echo, the Guardian, a safe coral, an Exposed creature and the
## HUD in the baseline, A, B, C and halfway between them: colours measured.
## transitions: both players swim from room to room; every frame's brightness
## is compared with the same swim in the baseline; strips of the pictures.

const C_FILE: String = "res://worlds/ocean/atmosphere/bioluminescent.tres"
## The part of the screen the sparkle test saves: beside the players, in the
## pulse, no character in it.
const MOTION_AREA := Rect2i(1130, 330, 640, 420)
const MOTION_FRAMES: int = 48
## Level index in stage 1, room, name of the pictures.
const ROOMS: Array[Array] = [[0, Vector2i(0, 0), "calm_open_water"], [0, Vector2i(1, 2), "danger_rock_tunnel"],
	[0, Vector2i(1, 1), "danger_lockdown_arena"], [0, Vector2i(2, 0), "special_anemone_grotto"],
	[2, Vector2i(1, 2), "danger_boss_arena"]]

## Frames of a pulse's own flash, left out of the frame-to-frame changes.
const PULSE_FLASH_FRAMES: int = 12

## _use_look shows the active atmosphere for a look at this index (-1 = never).
var _active_index: int = -1


func _run() -> void:
	seed(SEED)
	get_window().size = SCREEN
	_build_develop()
	await _open_game()
	_atmosphere = Atmosphere.find(get_tree())
	(_game.get_node("Hud/DebugLabel") as Control).modulate.a = 0.0
	for folder: String in ["", "sheets", "full", "raw"]:
		DirAccess.make_dir_recursive_absolute(_folder.path_join(folder))
	if _wants("c_fix"):
		await _section_c_fix()
	if _wants("rooms"):
		await _section_rooms()
	if _wants("darkness"):
		await _section_darkness()
	if _wants("readable"):
		await _section_readable()
	if _wants("transitions"):
		await _section_transitions()
	var file := FileAccess.open(_folder.path_join("visibility_log.txt"), FileAccess.WRITE)
	if file:
		file.store_string("\n".join(_log) + "\n")
	print("ATMOSPHERE APPLIED: done")
	get_tree().quit()


# --- C, before and after its fix ---------------------------------------------------

func _section_c_fix() -> void:
	_looks.assign([null, load(C_FILE) as AtmosphereLook])
	_names.assign(["Current", "C  Bioluminescent"])
	_keys.assign(["current", "c"])
	_short.assign(["Now", "C"])
	await _reset_scene()
	_place(_echo, _open_spot(_screen_right(), 5.0))
	_place(_guardian, _echo.global_position + _screen_right() * 1.6 + _screen_down() * 0.6)
	await _wait(1.5)
	await _pulse_here()
	await _wait(0.35)
	await _shoot("c1_pulse_ring")
	await _wait(1.25)
	await _shoot("c2_afterglow")
	await _wait(5.0)
	var door: Vector3 = _doorway()
	_place(_echo, door + Vector3(0.0, 0.0, -0.6))
	_place(_guardian, door + Vector3(-0.8, 0.0, -2.2))
	await _wait(1.5)
	await _pulse_here()
	await _wait(0.8)
	await _shoot("c3_narrow_passage_pulse")
	await _wait(5.0)
	# The safe coral that stands closest to rock, woken by a pulse.
	var coral: Coral = _coral_by_rock()
	var beside: Vector3 = _open_beside(coral.global_position, 3.0)
	_place(_echo, beside)
	_place(_guardian, beside + (beside - coral.global_position).normalized() * 1.2)
	_camera.snap_to_players()
	await _wait(1.0)
	await _pulse_here()
	await _wait(1.0)
	_note("coral at %s on screen" % _camera.unproject_position(coral.global_position))
	await _shoot("c4_safe_coral_beside_moss")
	await _wait(6.0)
	for i: int in _looks.size():
		await _record_motion(i)


## Both players swim right through a fresh pulse; every frame of MOTION_AREA
## and the camera's movement on screen (pixels) are saved.
func _record_motion(index: int) -> void:
	_atmosphere.show_only(_looks[index])
	_atmosphere.apply_now()
	await _reset_scene()
	var snow := _game.get_node("MarineSnow") as Node3D
	snow.visible = false
	var spot: Vector3 = _open_spot(_screen_right(), 9.0)
	_place(_echo, spot)
	_place(_guardian, spot - _screen_right() * 1.2 + _screen_down() * 0.8)
	_camera.snap_to_players()
	await _wait(1.0)
	_hold(_screen_right())
	Input.action_press("p2_move_right")
	await _wait(0.5)
	await _pulse_here()
	var raw := FileAccess.open(_folder.path_join("raw/%s.bin" % _keys[index]), FileAccess.WRITE)
	var moves := PackedStringArray(["%d %d %d" % [MOTION_AREA.size.x, MOTION_AREA.size.y, MOTION_FRAMES]])
	for frame: int in MOTION_FRAMES:
		await get_tree().process_frame
		var picture: Image = await _raw()
		var at: Vector2 = _camera.unproject_position(spot)
		moves.append("%.4f %.4f %.4f" % [at.x, at.y, _camera.size])
		var part: Image = picture.get_region(MOTION_AREA)
		part.convert(Image.FORMAT_RGBF)
		raw.store_buffer(part.get_data())
	raw.close()
	var text := FileAccess.open(_folder.path_join("raw/%s.txt" % _keys[index]), FileAccess.WRITE)
	text.store_string("\n".join(moves) + "\n")
	_release()
	Input.action_release("p2_move_right")
	snow.visible = true
	_atmosphere.show_only(null)
	_atmosphere.apply_now()
	await _wait(5.0)


## The coral with the most rock round it (so moss is in the picture).
func _coral_by_rock() -> Coral:
	var layout: LevelBuilder.Layout = _builder.get_layout()
	var best: Coral = null
	var most: int = -1
	for node: Node in get_tree().get_nodes_in_group("corals"):
		var coral := node as Coral
		var rock: int = 0
		for step: int in 16:
			var at: Vector2 = _builder.to_plan(coral.global_position) + Vector2.RIGHT.rotated(TAU * step / 16.0) * 110.0
			rock += 1 if layout.validator.is_near_blocked(at, 10.0) else 0
		if rock > most:
			most = rock
			best = coral
	return best


func _is_open(spot: Vector3) -> bool:
	var validator: LayoutValidator = _builder.get_layout().validator
	var plan: Vector2 = _builder.to_plan(spot)
	return validator.is_reachable(plan) and not validator.is_near_blocked(plan, 30.0)


## Open floor at a distance from a point, in its sight.
func _open_beside(from: Vector3, distance: float) -> Vector3:
	var layout: LevelBuilder.Layout = _builder.get_layout()
	for step: int in 24:
		var spot: Vector3 = from + Vector3.RIGHT.rotated(Vector3.UP, TAU * step / 24.0) * distance
		var plan: Vector2 = _builder.to_plan(spot)
		if layout.validator.is_reachable(plan) and not layout.validator.is_near_blocked(plan, 45.0) and _sees(from, spot):
			return spot
	return from


# --- The active atmosphere ----------------------------------------------------------

func _use_look(index: int) -> void:
	if index == _active_index:
		_atmosphere.follow_world = true
	else:
		super._use_look(index)


## Both players on open floor in a room of the level that is built.
func _enter(cell: Vector2i) -> void:
	_atmosphere.follow_world = true
	_pulse_from = Vector3.INF
	Sonar.find(get_tree()).clear_pulses()
	_spawn = _room_middle(cell)
	_place(_echo, _open_spot(_screen_right(), 3.5))
	_place(_guardian, _echo.global_position + _screen_right() * 1.6 + _screen_down() * 0.6)
	_echo.facing = _screen_down()
	_guardian.facing = _screen_down()
	_echo.pressure.value = _echo.pressure.max_value
	_guardian.pressure.value = _guardian.pressure.max_value
	_protect()
	_camera.snap_to_players()
	_atmosphere.snap()
	await _wait(1.6)
	await _wait_pulse_ready()


func _room_middle(cell: Vector2i) -> Vector3:
	return _builder.to_world((Vector2(cell) + Vector2(0.5, 0.5)) * _builder.world.room_size)


func _go_to_level(level: int) -> void:
	if _stage.level_index == level:
		return
	_stage._start_level(level)
	await _wait(1.0)
	_freeze_creatures()


## One picture of the game as it is now.
func _picture(shot: String) -> Image:
	var image: Image = await _develop_image(await _raw())
	image.save_jpg(_folder.path_join("full/%s.jpg" % shot), 0.9)
	return image


func _section_rooms() -> void:
	for room: Array in ROOMS:
		await _go_to_level(room[0])
		await _enter(room[1])
		var images: Array[Image] = []
		images.append(await _picture("room_%s_1_dark" % room[2]))
		await _pulse_here()
		await _wait(0.4)
		images.append(await _picture("room_%s_2_pulse" % room[2]))
		await _wait(0.9)
		images.append(await _picture("room_%s_3_afterglow" % room[2]))
		_note("%s: %s" % [room[2], _atmosphere.get_zone().zone_name])
		await _sheet("room_%s" % room[2], images, ["%s: in the dark" % _atmosphere.get_zone().zone_name, "pulse", "afterglow"], 3)
		await _wait(5.0)


func _section_darkness() -> void:
	_looks.assign([null, null])
	_active_index = 1
	_names.assign(["Baseline", "Active (by room)"])
	_keys.assign(["baseline", "active"])
	_short.assign(["Now", "Active"])
	_full = false
	await _go_to_level(0)
	for room: Array in [ROOMS[0], ROOMS[2], ROOMS[3]]:
		await _enter(room[1])
		_place(_guardian, _echo.global_position - _screen_right() * 4.0 + _screen_down() * 1.0)
		await _wait(0.6)
		_watched["sensed (1.4 from the Guardian)"] = _bring(0, _guardian.global_position - _screen_right() * 1.4)
		_watched["in the open dark (7 from her)"] = _bring(1, _echo.global_position + _screen_right() * 7.0)
		var behind: Vector3 = _behind_from(_echo.global_position)
		if behind != Vector3.INF:
			_watched["behind rock (never reached)"] = _bring(2, behind)
		else:
			_note("no spot behind rock on screen")
		await _wait(1.0)
		await _shoot("dark_%s_1_before" % room[2])
		await _pulse_here()
		await _wait(0.95)
		await _shoot("dark_%s_2_pulse" % room[2])
		await _wait(5.5)
		_pulse_from = Vector3.INF
		await _shoot("dark_%s_3_after" % room[2])
		_dismiss()
	_active_index = -1


## Looks halfway between two (what a transition shows).
func _between(a: AtmosphereLook, b: AtmosphereLook) -> AtmosphereLook:
	var middle := AtmosphereLook.new()
	middle.set_blend(a, b, 0.5)
	return middle


func _section_readable() -> void:
	await _go_to_level(0)
	var a := load(LOOK_FILES[1]) as AtmosphereLook
	var b := load(LOOK_FILES[2]) as AtmosphereLook
	var c := load(LOOK_FILES[3]) as AtmosphereLook
	_looks.assign([null, a, b, c, _between(a, b), _between(b, c)])
	_names.assign(["Baseline", "A", "B", "C", "halfway A - B", "halfway B - C"])
	_full = false
	await _reset_scene()
	# A row on screen: the coral, the Echo, the Guardian, the creature.
	var coral: Coral = null
	var row: Vector3
	for node: Node in get_tree().get_nodes_in_group("corals"):
		for step: int in 16:
			var along: Vector3 = _screen_right().rotated(Vector3.UP, TAU * step / 16.0)
			var free: bool = true
			for reach: float in [2.6, 4.4, 6.6]:
				free = free and _is_open((node as Coral).global_position + along * reach)
			if free and coral == null and _sees((node as Coral).global_position + along * 2.6, (node as Coral).global_position + along * 0.5):
				coral = node as Coral
				row = along
	if coral == null:
		_note("readable: no coral with room beside it")
		return
	_place(_echo, coral.global_position + row * 2.6)
	_place(_guardian, coral.global_position + row * 4.4)
	_camera.snap_to_players()
	await _wait(1.0)
	var creature: Creature = _bring(0, coral.global_position + row * 6.6)
	await _wait(0.3)
	await _pulse_here()
	await _wait(1.2)
	get_tree().paused = true
	var snow := _game.get_node("MarineSnow") as Node3D
	snow.visible = false
	var spots: Dictionary[String, Rect2i] = {
		"Echo": _around(_echo.global_position + Vector3.UP * 0.75, 12, 30),
		"Guardian's gold": _around(_guardian.global_position + Vector3.UP * 0.9, 60, 60),
		"safe coral": _around(coral.global_position + Vector3.UP * 0.25, 18, 16),
		"ground by the coral": _around(coral.global_position + _screen_down() * 1.1, 20, 10),
		"Exposed creature": _around(creature.global_position + Vector3.UP * creature.body_height * 0.5, 30, 30),
		"HUD": Rect2i(20, 14, 340, 100),
	}
	_note("readable: mean colour on screen (0-255), its hue, brightness")
	var images: Array[Image] = []
	for i: int in _looks.size():
		_use_look(i)
		_atmosphere.apply_now()
		for frame: int in SETTLE_FRAMES:
			await get_tree().process_frame
		var image: Image = await _develop_image(await _raw())
		images.append(image)
		var line: String = "  %-14s" % _names[i]
		for spot: String in spots:
			var part: Image = image.get_region(spots[spot])
			var color: Color = _warmest(part) if spot.begins_with("Guardian") else _mean(part)
			line += "   %s %d %d %d (hue %d, %d)" % [spot, roundi(color.r * 255.0), roundi(color.g * 255.0), roundi(color.b * 255.0),
				roundi(color.h * 360.0), roundi(color.get_luminance() * 255.0)]
		_note(line)
	snow.visible = true
	await _sheet("readable", images, _names, 3)
	_dismiss()
	get_tree().paused = false
	_atmosphere.follow_world = true
	await _wait(4.0)


func _around(at: Vector3, half_width: int, half_height: int) -> Rect2i:
	var middle: Vector2 = _camera.unproject_position(at)
	return Rect2i(int(middle.x) - half_width, int(middle.y) - half_height, half_width * 2, half_height * 2)


## Mean of the warmest 3 % of the pixels (red over blue).
static func _warmest(image: Image) -> Color:
	var colors: Array[Color] = []
	for y: int in image.get_height():
		for x: int in image.get_width():
			colors.append(image.get_pixel(x, y))
	colors.sort_custom(func(a: Color, b: Color) -> bool: return a.r - a.b > b.r - b.b)
	var count: int = maxi(colors.size() * 3 / 100, 1)
	var sum := Vector3.ZERO
	for i: int in count:
		sum += Vector3(colors[i].r, colors[i].g, colors[i].b) / count
	return Color(sum.x, sum.y, sum.z)


static func _mean(image: Image) -> Color:
	var sum := Vector3.ZERO
	for y: int in image.get_height():
		for x: int in image.get_width():
			var color: Color = image.get_pixel(x, y)
			sum += Vector3(color.r, color.g, color.b)
	sum /= float(image.get_width() * image.get_height())
	return Color(sum.x, sum.y, sum.z)


## Name, where the players swim (rooms), units per second, how far apart.
func _section_transitions() -> void:
	await _go_to_level(0)
	await _swim("calm_to_danger", [Vector2(1.5, 0.78), Vector2(1.5, 1.25)], 4.6, 1.0, true)
	await _swim("calm_to_special", [Vector2(1.75, 0.5), Vector2(2.25, 0.5)], 4.6, 1.0, true)
	await _swim("there_and_back_fast", [Vector2(1.5, 0.9), Vector2(1.5, 1.1), Vector2(1.5, 0.9), Vector2(1.5, 1.1), Vector2(1.5, 0.9)], 14.0, 1.0, false)
	await _swim("stopping_on_the_border", [Vector2(1.5, 0.85), Vector2(1.5, 1.0), Vector2(1.5, 1.06), Vector2(1.5, 1.0)], 3.0, 1.0, false)
	await _swim("players_apart", [Vector2(1.5, 0.85), Vector2(1.5, 1.2)], 4.6, 9.0, false)


## The same swim in the baseline and in the active atmosphere, a pulse on the
## way; the brightness of every frame, then the largest change between two.
func _swim(shot: String, path: Array[Vector2], speed: float, apart: float, strip: bool) -> void:
	var room: float = _builder.world.room_size * _builder.world.units_per_pixel
	var steps: Array[Vector3] = []
	for i: int in range(1, path.size()):
		var from := Vector3(path[i - 1].x, 0.0, path[i - 1].y) * room
		var to := Vector3(path[i].x, 0.0, path[i].y) * room
		var count: int = maxi(roundi(from.distance_to(to) / speed * 60.0), 1)
		for k: int in count:
			steps.append(from.lerp(to, float(k + 1) / count))
	for k: int in 150:
		steps.append(steps[steps.size() - 1])
	var along := Vector3(path[1].x - path[0].x, 0.0, path[1].y - path[0].y).normalized()
	var snow := _game.get_node("MarineSnow") as Node3D
	snow.visible = false
	var tracks: Array[PackedFloat32Array] = []
	var images: Array[Image] = []
	var names: Array[String] = []
	for active: bool in [false, true]:
		if active:
			_atmosphere.follow_world = true
		else:
			_atmosphere.show_only(null)
		Sonar.find(get_tree()).clear_pulses()
		_place(_echo, steps[0])
		_place(_guardian, steps[0] - along * apart + along.cross(Vector3.UP) * 0.8)
		_camera.snap_to_players()
		_atmosphere.snap()
		await _wait(1.2)
		var track := PackedFloat32Array()
		var every: int = maxi(steps.size() / 9, 1)
		for i: int in steps.size():
			_echo.global_position = steps[i]
			_guardian.global_position = steps[i] - along * apart + along.cross(Vector3.UP) * 0.8
			if i == 30:
				Sonar.find(get_tree()).add_pulse(steps[i], (_echo.get_node("Pulse") as PulseAbility).get_radius(), 0.8)
			await get_tree().process_frame
			var raw: Image = await _raw()
			if active and strip and i % every == 0 and images.size() < 9:
				images.append(await _develop_image(raw))
				names.append("%.1f s   %s%s" % [i / 60.0, _atmosphere.get_zone().zone_name, "   (blending)" if _atmosphere.is_blending() else ""])
			raw.resize(64, 36, Image.INTERPOLATE_BILINEAR)
			track.append(_screen_brightness(raw))
		tracks.append(track)
	snow.visible = true
	# The baseline swim has the same movement, lights and pulse: what is left of
	# the difference is the change of atmosphere alone.
	var most: float = 0.0
	var jolt: float = 0.0
	var brighter: float = -INF
	var control: float = 0.0
	for i: int in range(2, steps.size()):
		var now: float = tracks[1][i] - tracks[0][i]
		var last: float = tracks[1][i - 1] - tracks[0][i - 1]
		var before: float = tracks[1][i - 2] - tracks[0][i - 2]
		brighter = maxf(brighter, now)
		if i >= 30 and i < 30 + PULSE_FLASH_FRAMES:
			continue
		most = maxf(most, absf(now - last))
		jolt = maxf(jolt, absf(now - 2.0 * last + before))
		control = maxf(control, absf(tracks[0][i] - tracks[0][i - 1]))
	_note("%s: the atmosphere changes the picture's brightness by at most %.3f a frame, largest jolt %.3f (the swim itself: up to %.3f a frame); at most %+.2f brighter than the baseline (0-255)" % [
		shot, most, jolt, control, brighter])
	if strip:
		await _sheet("transition_%s" % shot, images, names, 3)


## Brightness (0-255, sRGB) of a small linear picture without the HUD rows.
static func _screen_brightness(raw: Image) -> float:
	var sum: float = 0.0
	var count: int = 0
	for y: int in range(5, raw.get_height()):
		for x: int in raw.get_width():
			sum += raw.get_pixel(x, y).linear_to_srgb().get_luminance()
			count += 1
	return sum / count * 255.0
