extends "res://tools/atmosphere_applied.gd"
## The readability pass in the REAL game (needs a window): Ocean levels, the
## zones active, the game's own darkness. Run with --fixed-fps 60 (not bench):
## godot --path . --fixed-fps 60 res://tools/readability.tscn -- <folder> [section ...]
## Sheets are consecutive frames (crops, enlarged where it says so), numbers in
## visibility_log.txt. The same file runs in an older checkout of the game, so
## before and after are the same moments.
## pulse: the impact of a pulse in A, B and C, a Guardian and a creature beside
## her; how much of the picture round each of them is burnt white per frame.
## combat: the finisher on an Exposed creature during a pulse.
## hurt: a hit on the Echo, then on the Guardian.
## dark: the Echo alone in each zone; how far her limbs stand out.
## sense: hidden and sensed creatures, the baseline and the active look in the
## same paused frames (atmosphere_applied's darkness section).
## downed: down and up again from Idle and from Swim: the lowest point of the
## drawn body (every vertex, skinned) above the floor, and its movement.
## stress: overlapping hits, pulses, kills, a zone change, downed in a flash;
## afterwards every shader value of both bodies must be what it was.
## bench (alone, without --fixed-fps): repeated pulses and kills, vsync off.

const ZONES: Array[Array] = [[Vector2i(0, 0), "A"], [Vector2i(1, 1), "B"], [Vector2i(2, 0), "C"]]
## Frames after the event that are shown.
const PULSE_FRAMES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 18, 24, 32, 48]
const HURT_FRAMES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 12, 16]
const CROP := Vector2i(520, 440)
## Linear value above which a pixel's three channels count as burnt white.
const BURNT: float = 0.9
const LIMBS: Array[String] = ["LeftFoot", "RightFoot", "LeftHand", "RightHand", "LeftLowerLeg", "RightLowerLeg",
	"TailMid_5", "TailLeft_5", "TailRight_5"]

var _bench_times := PackedFloat32Array()
var _bench_on: bool = false
var _quiet: bool = false
var _cast: Array[Creature] = []


func _run() -> void:
	seed(SEED)
	get_tree().process_frame.connect(_follow_looks)
	get_window().size = SCREEN
	_build_develop()
	await _open_game()
	_quiet = true
	_atmosphere = Atmosphere.find(get_tree())
	(_game.get_node("Hud/DebugLabel") as Control).modulate.a = 0.0
	for folder: String in ["", "sheets", "full", "raw"]:
		DirAccess.make_dir_recursive_absolute(_folder.path_join(folder))
	if _wants("pulse"):
		await _section_impact()
	if _wants("combat"):
		await _section_fight()
	if _wants("hurt"):
		await _section_hurt()
	if _wants("dark"):
		await _section_dark()
	if _wants("sense"):
		await _section_darkness()
	if _wants("downed"):
		await _section_down()
	if _wants("stress"):
		await _section_stress()
	if _sections.has("bench"):
		await _section_bench()
	var file := FileAccess.open(_folder.path_join("visibility_log.txt"), FileAccess.WRITE)
	if file:
		file.store_string("\n".join(_log) + "\n")
	print("READABILITY: done")
	get_tree().quit()


## The looks are compared in one paused frame: the eyes follow each of them.
func _follow_looks() -> void:
	if not get_tree().paused:
		return
	for creature: Variant in _cast:
		if is_instance_valid(creature):
			((creature as Creature).get_node("Eyes") as CreatureEyes)._process(0.0)


func _process(delta: float) -> void:
	if _quiet and is_instance_valid(_game):
		# Only the creatures a section brings in take part (a lockdown wakes more).
		for node: Node in get_tree().get_nodes_in_group("creatures"):
			var creature := node as Creature
			if creature and not creature in _cast:
				_cast_out(creature)
	if _bench_on:
		_bench_times.append(delta)


func _cast_out(creature: Creature) -> void:
	for group: String in LevelTest.FROZEN_GROUPS:
		creature.remove_from_group(group)
	creature.visible = false
	creature.process_mode = Node.PROCESS_MODE_DISABLED


func _bring(index: int, at: Vector3) -> Creature:
	var creature: Creature = super(index, at)
	_cast.append(creature)
	return creature


func _go_to_level(level: int) -> void:
	_quiet = false
	_dismiss()
	await super(level)
	_quiet = true


func _dismiss() -> void:
	_cast.clear()
	super()


# --- Sections -------------------------------------------------------------------

func _section_impact() -> void:
	for zone: Array in ZONES:
		await _enter(zone[0])
		var creature: Creature = _bring(0, _echo.global_position - _screen_right() * 2.0 + _screen_down() * 0.5)
		await _wait(0.5)
		var middle: Vector3 = _echo.global_position + Vector3.UP * 0.5
		var frames: Array[Image] = await _record(func() -> void: _echo_pulse_now(), PULSE_FRAMES, middle, CROP, [
			_echo.global_position + Vector3.UP * 0.75, _guardian.global_position + Vector3.UP * 0.9,
			creature.global_position + Vector3.UP * 0.4])
		_note("pulse %s (%s): burnt white round Echo / Guardian / creature, worst frame %s, frames over 5 %% %s" % [
			zone[1], _atmosphere.get_zone().zone_name, _percent(_worst), str(_over)])
		await _strip("pulse_%s" % zone[1], frames, PULSE_FRAMES, 5)
		_dismiss()
		await _wait(4.5)


func _section_fight() -> void:
	await _enter(ZONES[1][0])
	var victims: Array[Creature] = await _stage_fight(1)
	var shown: Array[int] = [0, 2, 4, 6, 9, 12, 16, 20, 24, 28, 30, 32, 34, 36, 38, 41, 44, 48, 54, 60]
	var frames: Array[Image] = await _record(func() -> void: _echo_pulse_now(), shown, _guardian.global_position + Vector3.UP * 0.4,
		Vector2i(640, 440), [_echo.global_position + Vector3.UP * 0.75, _guardian.global_position + Vector3.UP * 0.9], _attack_step)
	_note("combat: burnt white round Echo / Guardian, worst frame %s, frames over 5 %% %s; killed %s" % [
		_percent(_worst), str(_over), str(not is_instance_valid(victims[0]))])
	await _strip("combat_pulse_and_kill", frames, shown, 5)
	await _wait(4.0)


## The Guardian, facing `count` creatures in reach, the Echo behind him.
func _stage_fight(count: int) -> Array[Creature]:
	var spot: Vector3 = _open_spot(_screen_right(), 5.0)
	_place(_echo, spot)
	_place(_guardian, spot + _screen_right() * 1.7)
	_guardian.facing = _screen_right()
	var victims: Array[Creature] = []
	for i: int in count:
		var angle: float = (float(i) - (count - 1) * 0.5) * 0.9
		var creature: Creature = _bring(i, _guardian.global_position + _screen_right().rotated(Vector3.UP, angle) * 1.25)
		creature.health = 1000
		victims.append(creature)
	_camera.snap_to_players()
	await _wait(1.2)
	return victims


## Three hits from frame 12 on (the third is the finisher).
func _attack_step(frame: int) -> void:
	if frame in [12, 22, 32]:
		(_guardian.get_node("Sword") as SwordAbility)._on_attack_pressed()


func _section_hurt() -> void:
	await _enter(ZONES[0][0])
	for player: Player in [_echo, _guardian]:
		var before: Array = _shader_values()
		var frames: Array[Image] = await _record(func() -> void: _hurt(player, _screen_right() if player == _echo else -_screen_right()), HURT_FRAMES,
			(_echo.global_position + _guardian.global_position) * 0.5 + Vector3.UP * 0.5, CROP, [])
		await _strip("hurt_%s" % player.display_name.to_lower(), frames, HURT_FRAMES, 6)
		await _wait(1.0)
		_note("hurt %s: materials after it as before: %s" % [player.display_name, str(_shader_values() == before)])


func _section_dark() -> void:
	for zone: Array in ZONES:
		await _enter(zone[0])
		_place(_guardian, _echo.global_position - _screen_right() * 9.0)
		var snow := _game.get_node("MarineSnow") as Node3D
		snow.visible = false
		for facing: Array in [["front", _screen_down()], ["side", _screen_right()], ["back", -_screen_down()]]:
			_echo.facing = facing[1]
			await _wait(1.0)
			var at := Vector2i(_camera.unproject_position(_echo.global_position + Vector3.UP * 0.6))
			var raw: Image = await _raw()
			_note("dark %s %s: limbs against the water round them (0-255): %s" % [zone[1], facing[0], _limb_contrast(raw)])
			var part: Image = await _develop_image(raw.get_region(Rect2i(at - Vector2i(130, 120), Vector2i(260, 240))))
			part.resize(780, 720, Image.INTERPOLATE_NEAREST)
			part.save_jpg(_folder.path_join("raw/dark_%s_%s.jpg" % [zone[1], facing[0]]), 0.95)
		snow.visible = true
	var images: Array[Image] = []
	var names: Array[String] = []
	for zone: Array in ZONES:
		for facing: String in ["front", "side", "back"]:
			images.append(Image.load_from_file(_folder.path_join("raw/dark_%s_%s.jpg" % [zone[1], facing])))
			names.append("%s  %s" % [zone[1], facing])
	await _grid("dark_echo_alone", images, names, 3, Vector2(600, 554))


## Mean over the limbs: the brightest pixels on it against the water beside it.
func _limb_contrast(raw: Image) -> String:
	var skeleton: Skeleton3D = _model().get_skeleton()
	var limb: float = 0.0
	var water: float = 0.0
	for bone_name: String in LIMBS:
		var bone: int = skeleton.find_bone(bone_name)
		var at: Vector2 = _camera.unproject_position((skeleton.global_transform * skeleton.get_bone_global_pose(bone)).origin)
		var values: Array[float] = []
		for y: int in range(-3, 4):
			for x: int in range(-3, 4):
				values.append(_brightness(raw, int(at.x) + x, int(at.y) + y, 0))
		values.sort()
		values.reverse()
		for i: int in 6:
			limb += values[i] / 6.0 / LIMBS.size()
		values.clear()
		for step: int in 16:
			var beside: Vector2 = at + Vector2.RIGHT.rotated(TAU * step / 16.0) * 26.0
			values.append(_brightness(raw, int(beside.x), int(beside.y), 1))
		values.sort()
		water += values[5] / LIMBS.size()
	return "limbs %.1f, water %.1f, difference %.1f" % [limb, water, limb - water]


func _section_down() -> void:
	await _enter(ZONES[0][0])
	for start: String in ["idle", "swim"]:
		var spot: Vector3 = _open_spot(_screen_right(), 7.0)
		_place(_echo, spot)
		_place(_guardian, spot - _screen_right() * 3.0)
		_echo.facing = _screen_right()
		_camera.snap_to_players()
		await _wait(1.5)
		if start == "swim":
			_hold(_screen_right())
			await _wait(0.7)
		await _follow_down("down_from_%s" % start, func() -> void: _echo.health.down(PlayerHealth.Cause.CREATURE), 60)
		_release()
		# A whole loop of the Idle on the floor.
		await _follow_down("lying_%s" % start, func() -> void: pass, 370, false)
		await _side_picture("lying_%s_side" % start)
		var ring: Vector3 = _echo.global_position
		_place(_guardian, _echo.global_position + _screen_right() * 0.9)
		Input.action_press("p2_action")
		await _wait(1.0)
		await _side_picture("reviving_%s" % start, false)
		await _wait(0.75)
		await _follow_down("up_from_%s" % start, func() -> void: pass, 90)
		Input.action_release("p2_action")
		_note("  revived: %s; her position moved %.4f while down" % [str(not _echo.health.is_downed), ring.distance_to(_echo.global_position)])
		_protect()
		await _wait(1.0)


## Every frame: the lowest vertex of the drawn body and the height of her hips.
func _follow_down(label: String, act: Callable, frames: int, strip: bool = true) -> void:
	var lows := PackedFloat32Array()
	var hips := PackedFloat32Array()
	var images: Array[Image] = []
	var shown: Array[int] = []
	var skeleton: Skeleton3D = _model().get_skeleton()
	act.call()
	for frame: int in frames:
		await get_tree().process_frame
		if not strip and frame % 6 != 0:
			continue
		await RenderingServer.frame_post_draw
		lows.append(_lowest_vertex())
		hips.append((skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("Hips"))).origin.y)
		if strip and frame % 4 == 0 and images.size() < 15:
			var at := Vector2i(_camera.unproject_position(_echo.global_position + Vector3.UP * 0.4))
			images.append(get_viewport().get_texture().get_image().get_region(Rect2i(at - Vector2i(150, 130), Vector2i(300, 260))))
			shown.append(frame)
	var jolt: float = 0.0
	var fastest: float = 0.0
	for i: int in range(2, hips.size()):
		fastest = maxf(fastest, absf(hips[i] - hips[i - 1]))
		jolt = maxf(jolt, absf(hips[i] - 2.0 * hips[i - 1] + hips[i - 2]))
	var sorted: PackedFloat32Array = lows.duplicate()
	sorted.sort()
	_note("%s: lowest point of the body %.3f to %.3f above the floor (first %.3f, last %.3f); hips move at most %.4f a frame, largest change of that %.4f" % [
		label, sorted[0], sorted[sorted.size() - 1], lows[0], lows[lows.size() - 1], fastest, jolt])
	if strip:
		var line := PackedStringArray()
		for i: int in mini(hips.size(), 24):
			line.append("%.3f/%.3f" % [hips[i], lows[i]])
		_note("  hips / lowest, frame by frame: " + " ".join(line))
		await _strip(label, images, shown, 5)


func _lowest_vertex() -> float:
	var lowest: float = INF
	for node: Node in _model().find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.mesh == null or part.skin == null:
			continue
		var baked: ArrayMesh = part.bake_mesh_from_current_skeleton_pose()
		var place: Transform3D = part.global_transform
		for surface: int in baked.get_surface_count():
			for point: Vector3 in baked.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
				lowest = minf(lowest, (place * point).y)
	return lowest


## Her from the side, low over the floor (the game's own light), x1.
func _side_picture(label: String, side: bool = true) -> void:
	var camera := Camera3D.new()
	add_child(camera)
	if side:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 2.4
		camera.look_at_from_position(_echo.global_position + _screen_down() * 3.0 + Vector3.UP * 0.75, _echo.global_position + Vector3.UP * 0.45)
		camera.make_current()
	for frame: int in 3:
		await get_tree().process_frame
	var image: Image = await _develop_image(await _raw())
	if side:
		image.save_jpg(_folder.path_join("full/%s.jpg" % label), 0.9)
		_camera.make_current()
	else:
		var at := Vector2i(_camera.unproject_position(_echo.global_position))
		image.get_region(Rect2i(at - Vector2i(260, 220), Vector2i(520, 440))).save_jpg(_folder.path_join("full/%s.jpg" % label), 0.92)
	camera.queue_free()
	await get_tree().process_frame


func _section_stress() -> void:
	await _enter(ZONES[0][0])
	var before: Array = _shader_values()
	var right: Vector3 = _screen_right()
	# A hit on the Echo in the middle of her own pulse.
	await _stress("1_pulse_and_echo_hurt", ZONES[0][0], 1, func(frame: int) -> void:
		if frame == 0:
			_echo_pulse_now()
		if frame == 6:
			_hurt(_echo, right), before)
	await _stress("2_guardian_attacks_while_hurt", ZONES[1][0], 1, func(frame: int) -> void:
		if frame == 0:
			_echo_pulse_now()
		_attack_step(frame)
		if frame in [14, 34]:
			_hurt(_guardian, -right), before)
	await _stress("3_three_kills_in_a_pulse", ZONES[1][0], 3, func(frame: int) -> void:
		if frame == 0:
			_echo_pulse_now()
		_attack_step(frame), before)
	await _stress("4_hurt_in_a_zone_change", ZONES[1][0], 0, func(frame: int) -> void:
		if frame == 0:
			# One room up is calm: the look starts to change right away.
			var room: float = _builder.world.room_size * _builder.world.units_per_pixel
			for player: Player in [_echo, _guardian]:
				_place(player, Vector3(room * 1.5 + player.player_number * 1.2, 0.0, room * 0.88))
			_camera.snap_to_players()
		if frame in [10, 30]:
			_hurt(_echo, right)
			_hurt(_guardian, -right), before)
	await _stress("5_downed_in_a_flash", ZONES[0][0], 0, func(frame: int) -> void:
		if frame == 2:
			_hurt(_echo, right)
		if frame == 5:
			_echo.health.set_segments(0.5)
			_hurt(_echo, right)
		if frame == 44:
			_echo.health.revive(), before)
	await _stress("6_hit_again_and_again", ZONES[2][0], 0, func(frame: int) -> void:
		if frame == 0:
			_echo_pulse_now()
		if frame % 3 == 0 and frame < 30:
			_echo.health.refill()
			_guardian.health.refill()
			_hurt(_echo, right)
			_hurt(_guardian, -right), before)


func _stress(label: String, cell: Vector2i, creatures: int, step: Callable, before: Array) -> void:
	await _enter(cell)
	var victims: Array[Creature] = []
	if creatures > 0:
		_quiet = creatures < 3
		victims = await _stage_fight(creatures)
	var shown: Array[int] = [0, 3, 6, 7, 9, 12, 15, 18, 24, 30, 33, 36, 39, 42, 45, 48, 52, 56, 62, 70]
	var watched: Array = [_echo.global_position + Vector3.UP * 0.75, _guardian.global_position + Vector3.UP * 0.9]
	var middle: Vector3 = (_echo.global_position + _guardian.global_position) * 0.5 + Vector3.UP * 0.4
	if label.begins_with("4"):
		middle = Vector3.INF
	var frames: Array[Image] = await _record(func() -> void: pass, shown, middle, Vector2i(640, 440), watched, step)
	await _strip("stress_%s" % label, frames, shown, 5)
	var killed: int = 0
	for victim: Variant in victims:
		if is_instance_valid(victim):
			_cast_out(victim as Creature)
		else:
			killed += 1
	_quiet = true
	_cast.clear()
	for i: int in range(_frozen.size() - 1, -1, -1):
		if not is_instance_valid(_frozen[i]):
			_frozen.remove_at(i)
	_echo.health.revive()
	_echo.health.refill()
	_guardian.health.refill()
	await _wait(5.0)
	_note("stress %s: kills %d of %d; burnt white round Echo / Guardian, worst frame %s; every shader value of both bodies back: %s; pulse effects left: %d" % [
		label, killed, victims.size(), _percent(_worst), str(_shader_values() == before), _effects_left()])


func _effects_left() -> int:
	var count: int = 0
	for child: Node in Sonar.find(get_tree()).get_children():
		count += 1 if child.name != "PulseRipple" else 0
	return count


# --- Benchmark --------------------------------------------------------------------

## Three kinds of seconds, taking turns: quiet, a pulse every 0.5 s, and a pulse
## with four kills every 0.5 s.
func _section_bench() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _enter(ZONES[1][0])
	var viewport: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	var sword := _guardian.get_node("Sword") as SwordAbility
	var totals: Array[Dictionary] = [{}, {}, {}]
	for turn: int in 3:
		for kind: int in 3:
			_bench_times.clear()
			var gpu: float = 0.0
			var cpu: float = 0.0
			var draws: float = 0.0
			_bench_on = true
			for beat: int in 8:
				await get_tree().physics_frame
				if kind > 0:
					Sonar.find(get_tree()).add_pulse(_echo.global_position, (_echo.get_node("Pulse") as PulseAbility).get_radius(), 0.8)
				if kind == 2:
					for i: int in 4:
						sword._on_exposed_kill(_guardian.global_position + Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 4.0) * 1.4)
				var until: int = Time.get_ticks_msec() + 500
				while Time.get_ticks_msec() < until:
					await get_tree().process_frame
					gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
					cpu += RenderingServer.viewport_get_measured_render_time_cpu(viewport)
					draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			_bench_on = false
			var times: PackedFloat32Array = _bench_times.duplicate()
			times.sort()
			var sum: float = 0.0
			for time: float in times:
				sum += time
			var worst: float = 0.0
			var slowest: int = maxi(times.size() / 100, 1)
			for i: int in slowest:
				worst += times[times.size() - 1 - i] / slowest
			var result: Dictionary = {"frame": sum / times.size() * 1000.0, "low": worst * 1000.0, "max": times[times.size() - 1] * 1000.0,
				"gpu": gpu / times.size(), "cpu": cpu / times.size(), "draws": draws / times.size()}
			for key: String in result:
				totals[kind][key] = float(totals[kind].get(key, 0.0)) + float(result[key]) / 3.0
			await get_tree().create_timer(1.0).timeout
	_note("BENCH %s, %s, 1080p, vsync off, 3 x 4 s each" % [RenderingServer.get_video_adapter_name(), OS.get_processor_name()])
	for kind: int in 3:
		var t: Dictionary = totals[kind]
		_note("  %-34s frame %.2f ms, slowest 1 %% %.2f ms, worst %.2f ms, render CPU %.2f ms, GPU %.2f ms, draw calls %.0f" % [
			["quiet", "a pulse every 0.5 s", "a pulse + 4 kills every 0.5 s"][kind], t["frame"], t["low"], t["max"], t["cpu"], t["gpu"], t["draws"]])


# --- Helpers ----------------------------------------------------------------------

## Worst share of burnt pixels round each watched point, and how many of the
## recorded frames are over 5 %.
var _worst: PackedFloat32Array = []
var _over: PackedInt32Array = []


## Calls act on a physics step, then keeps the listed frames (crops round a
## point; INF = round the middle of the players); step(frame) runs before each.
func _record(act: Callable, shown: Array[int], middle: Vector3, crop: Vector2i, watched: Array, step: Callable = Callable()) -> Array[Image]:
	_worst.clear()
	_over.clear()
	for i: int in watched.size():
		_worst.append(0.0)
		_over.append(0)
	var crops: Array[Image] = []
	await get_tree().physics_frame
	act.call()
	for frame: int in shown[shown.size() - 1] + 1:
		if step.is_valid():
			step.call(frame)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if not frame in shown and frame > 20:
			continue
		var raw: Image = get_viewport().get_texture().get_image()
		for i: int in watched.size():
			var share: float = _burnt(raw, _camera.unproject_position(watched[i]))
			_worst[i] = maxf(_worst[i], share)
			_over[i] += 1 if share > 0.05 else 0
		if frame in shown:
			var center: Vector3 = middle if middle != Vector3.INF else (_echo.global_position + _guardian.global_position) * 0.5 + Vector3.UP * 0.4
			var at := Vector2i(_camera.unproject_position(center))
			at = at.clamp(crop / 2, SCREEN - crop / 2)
			crops.append(raw.get_region(Rect2i(at - crop / 2, crop)))
	return crops


## Share of the 90 x 120 pixels round a point that are burnt white.
static func _burnt(raw: Image, at: Vector2) -> float:
	var burnt: int = 0
	var count: int = 0
	for y: int in range(-60, 60, 3):
		for x: int in range(-45, 45, 3):
			var px: int = clampi(int(at.x) + x, 0, raw.get_width() - 1)
			var py: int = clampi(int(at.y) + y, 0, raw.get_height() - 1)
			var color: Color = raw.get_pixel(px, py)
			burnt += 1 if minf(color.r, minf(color.g, color.b)) > BURNT else 0
			count += 1
	return float(burnt) / count


static func _percent(shares: PackedFloat32Array) -> String:
	var parts := PackedStringArray()
	for share: float in shares:
		parts.append("%.0f %%" % (share * 100.0))
	return " / ".join(parts)


func _strip(shot: String, raws: Array[Image], frames: Array[int], columns: int) -> void:
	var images: Array[Image] = []
	var names: Array[String] = []
	for i: int in raws.size():
		images.append(await _develop_image(raws[i]))
		names.append("frame %d   %.2f s" % [frames[i], frames[i] / 60.0])
	var size := Vector2(raws[0].get_size())
	await _grid(shot, images, names, columns, size * (480.0 / size.x))


func _grid(shot: String, images: Array[Image], names: Array[String], columns: int, cell: Vector2) -> void:
	var sheet := Image.create(int(cell.x + 6.0) * columns, int(cell.y + 6.0) * ceili(float(images.size()) / columns), false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.35, 0.35, 0.35))
	for i: int in images.size():
		var picture: Image = images[i]
		picture.convert(Image.FORMAT_RGB8)
		picture.resize(int(cell.x), int(cell.y), Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), Vector2i(int(cell.x + 6.0) * (i % columns), int(cell.y + 6.0) * (i / columns)))
	sheet.save_jpg(_folder.path_join("sheets/%s.jpg" % shot), 0.9)
	print("sheet %s: %s" % [shot, ", ".join(names)])


## A creature's hit on one player (their invulnerability lifted first).
func _hurt(player: Player, direction: Vector3) -> void:
	player.health._invulnerable_left = 0.0
	player.health.take_hit(player.global_position + direction.normalized() * 0.8)
	player.health.make_invulnerable(600.0)


## Every value of every material on both bodies, and which material is where.
func _shader_values() -> Array:
	var values: Array = []
	for player: Player in [_echo, _guardian]:
		var body: Node = player.get_node("Body")
		var parts: Array[Node] = body.find_children("*", "MeshInstance3D", true, false)
		if body is MeshInstance3D:
			parts.append(body)
		for node: Node in parts:
			var part := node as MeshInstance3D
			for surface: int in part.mesh.get_surface_count():
				var material := part.get_active_material(surface) as ShaderMaterial
				if material == null:
					continue
				values.append(material.get_instance_id())
				for uniform: Dictionary in material.shader.get_shader_uniform_list():
					values.append([uniform["name"], material.get_shader_parameter(uniform["name"])])
	return values
