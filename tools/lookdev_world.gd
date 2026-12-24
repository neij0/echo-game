extends "res://tools/echo_in_game.gd"
## Look-dev of the Ocean's atmosphere looks (AtmosphereLook) in the REAL game
## (needs a window): game.tscn, Ocean stage 1 level 1, a fixed spawn seed. Run
## with --fixed-fps 60 so every frame is 1/60 s:
## godot --path . --fixed-fps 60 res://tools/lookdev_world.tscn -- <folder> [section ...]
## Sections (default: all but preview): pulse, players, creatures, passages,
## combat, boss; preview (alone: the same 12 s in one look, for
## --write-movie, see below); quick = only the sheets, no full-size pictures.
## Every matched picture is ONE paused frame of the game shown in each look in
## turn (Current = the baseline, A, B, C): same seed, positions, camera, animation, enemies
## and moment of the pulse. The looks only differ by what is measured here.
## Each look gets SETTLE_FRAMES frames, so the volumetric fog (blended over
## time) has settled. Per shot: full/<shot>_<look>.jpg (1080p) and
## sheets/<shot>.jpg (the four together, labelled).
## visibility_log.txt: brightness (0-255 on screen) of the ground no light and
## no pulse reaches, of the ground by the players and in the pulse, and how
## (largest rise on the floor and on rock apart), and how
## far each hidden creature stands out from the ground round it, per look.
## The looks in their rooms (the active atmosphere): tools/atmosphere_applied.
## Preview: godot --path . --fixed-fps 30 --write-movie <file.avi>
## res://tools/lookdev_world.tscn -- <folder> preview <0-3> (1280 x 720).

const LOOK_FILES: Array[String] = ["", "res://worlds/ocean/atmosphere/deep_calm.tres",
	"res://worlds/ocean/atmosphere/cinematic_abyss.tres", "res://worlds/ocean/atmosphere/bioluminescent.tres"]
const LOOK_NAMES: Array[String] = ["Current", "A  Deep Calm", "B  Cinematic Abyss", "C  Bioluminescent"]
const LOOK_KEYS: Array[String] = ["current", "a_deep_calm", "b_cinematic_abyss", "c_bioluminescent"]
const SETTLE_FRAMES: int = 24
## Ground this far from both players counts as far (past every light).
const FAR_FROM_PLAYERS: float = 8.0
const SCREEN := Vector2i(1920, 1080)
const TO_SRGB: String = "shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec3 c = clamp(texture(TEXTURE, UV).rgb, 0.0, 1.0);
	COLOR = vec4(mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)), 1.0);
}"

var _atmosphere: Atmosphere
var _looks: Array[AtmosphereLook] = []
## Titles, file names and short names (log) of _looks.
var _names: Array[String] = LOOK_NAMES.duplicate()
var _keys: Array[String] = LOOK_KEYS.duplicate()
var _short: Array[String] = ["Now", "A", "B", "C"]
var _full: bool = true
var _develop: SubViewport
var _develop_rect: TextureRect
## Where the last pulse started (INF = none yet in this shot).
var _pulse_from: Vector3 = Vector3.INF
## Creatures to measure: name -> creature.
var _watched: Dictionary[String, Creature] = {}


func _run() -> void:
	seed(SEED)
	get_window().size = SCREEN
	for file: String in LOOK_FILES:
		_looks.append(load(file) as AtmosphereLook if file != "" else null)
	_full = not _sections.has("quick")
	_sections.erase("quick")
	_build_develop()
	await _open_game()
	_atmosphere = Atmosphere.find(get_tree())
	(_game.get_node("Hud/DebugLabel") as Control).modulate.a = 0.0
	if _sections.has("preview"):
		await _section_preview(int(_sections[_sections.find("preview") + 1]))
		get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute(_folder.path_join("sheets"))
	DirAccess.make_dir_recursive_absolute(_folder.path_join("full"))
	_note("Ocean atmosphere looks: seed %d, 1920 x 1080, brightness %d %%. Numbers are 0-255 on screen." % [SEED, roundi(Game.brightness * 100.0)])
	if _wants("pulse"):
		await _section_pulse()
	if _wants("players"):
		await _section_players()
	if _wants("creatures"):
		await _section_creatures()
	if _wants("passages"):
		await _section_passages()
	if _wants("combat"):
		await _section_combat()
	if _wants("boss"):
		await _section_boss()
	var file := FileAccess.open(_folder.path_join("visibility_log.txt"), FileAccess.WRITE)
	if file:
		file.store_string("\n".join(_log) + "\n")
	print("LOOKDEV WORLD: done")
	get_tree().quit()


# --- Sections -----------------------------------------------------------------

## One pulse from the dark to the dark again.
func _section_pulse() -> void:
	await _reset_scene()
	_place(_echo, _open_spot(_screen_right(), 5.0))
	_place(_guardian, _echo.global_position + _screen_right() * 1.6 + _screen_down() * 0.6)
	await _wait(1.5)
	await _shoot("01_dark_before_pulse")
	await _pulse_here()
	await _wait(0.05)
	await _shoot("02_pulse_impact")
	await _wait(0.3)
	await _shoot("03_pulse_ring")
	await _wait(0.5)
	await _shoot("04_pulse_full")
	await _wait(0.75)
	await _shoot("05_afterglow")
	await _wait(1.3)
	await _shoot("06_fading")
	await _wait(3.0)
	_pulse_from = Vector3.INF
	await _shoot("07_dark_again")


func _section_players() -> void:
	await _reset_scene()
	var spot: Vector3 = _open_spot(_screen_right(), 9.0)
	_place(_echo, spot)
	_place(_guardian, spot - _screen_right() * 1.2 + _screen_down() * 0.8)
	await _wait(0.8)
	_hold(_screen_right())
	Input.action_press("p2_move_right")
	await _wait(0.8)
	await _shoot("08_together_swimming")
	Input.action_release("p2_move_right")
	_release()
	# The Echo leaves him and swims into the dark.
	_place(_echo, spot)
	_place(_guardian, spot - _screen_right() * 6.0)
	_hold(_screen_right())
	await _wait(1.2)
	await _shoot("09_echo_into_the_dark")
	_release()
	_place(_guardian, _open_spot(_screen_down(), 2.0, Vector3.ZERO, 0.0, 9.0))
	await _wait(2.0)
	await _shoot("10_guardian_separated")


## Three creatures held still: beside the Guardian (inside his close sense),
## in the open dark (the pulse reaches it), behind rock (it never does).
func _section_creatures() -> void:
	await _reset_scene()
	_place(_echo, _open_spot(_screen_right(), 8.0))
	_place(_guardian, _echo.global_position - _screen_right() * 4.0 + _screen_down() * 1.0)
	await _wait(0.6)
	_watched["sensed (1.4 from the Guardian)"] = _bring(0, _guardian.global_position - _screen_right() * 1.4)
	_watched["in the open (7 from her)"] = _bring(1, _echo.global_position + _screen_right() * 7.0)
	var behind: Vector3 = _behind_from(_echo.global_position)
	if behind != Vector3.INF:
		_watched["behind rock (never reached)"] = _bring(2, behind)
	else:
		_note("no spot behind rock on screen")
	await _wait(1.0)
	await _shoot("11_creatures_before_pulse")
	await _pulse_here()
	await _wait(0.95)
	await _shoot("12_creatures_pulse")
	await _wait(5.5)
	_pulse_from = Vector3.INF
	await _shoot("13_creatures_after_pulse")
	_dismiss()


func _section_passages() -> void:
	await _reset_scene()
	var behind: Vector3 = await _behind_rock(ViewCutaway.find(get_tree()))
	if behind != Vector3.INF:
		_place(_guardian, behind + _screen_down() * 3.0)
		await _wait(1.0)
		await _shoot("14_rock_cutaway")
	# The doorway between the first two rooms: the narrowest way in the level.
	var door: Vector3 = _doorway()
	_place(_echo, door + Vector3(0.0, 0.0, -0.6))
	_place(_guardian, door + Vector3(-0.8, 0.0, -2.2))
	await _wait(1.5)
	await _shoot("15_narrow_passage")
	await _pulse_here()
	await _wait(0.8)
	await _shoot("16_narrow_passage_pulse")


func _section_combat() -> void:
	await _reset_scene()
	_place(_echo, _open_spot(_screen_right(), 5.0))
	var creature: Creature = _bring(0, _echo.global_position + _screen_right() * 2.6)
	creature.health = 10000
	_place(_guardian, creature.global_position - _screen_right() * 1.1 + _screen_down() * 0.4)
	_guardian.facing = (creature.global_position - _guardian.global_position).normalized()
	await _wait(1.0)
	await _pulse_here()
	await _wait(0.5)
	await _shoot("17_combat_exposed")
	(_guardian.get_node("Sword") as SwordAbility)._on_attack_pressed()
	await _wait(0.1)
	await _shoot("17_combat_slash")
	_dismiss()
	await _wait(4.0)
	_pulse_from = Vector3.INF
	_hit_now(_screen_right())
	await _wait(0.05)
	await _shoot("18_damage_feedback")
	await _wait(1.0)
	_echo.health.down(PlayerHealth.Cause.CREATURE)
	await _wait(1.0)
	(_echo.get_node("DistressPulse") as DistressPulse).emit_pulse()
	await _wait(0.35)
	await _shoot("19_downed_distress")
	await _wait(3.5)
	_place(_guardian, _echo.global_position + _screen_right() * 0.8)
	_guardian.facing = -_screen_right()
	await _wait(0.3)
	Input.action_press("p2_action")
	await _wait(0.8)
	await _shoot("20_revive")
	Input.action_release("p2_action")


## The arena darkness a boss can ask for (Darkness.set_extra_darkness).
func _section_boss() -> void:
	await _reset_scene()
	_place(_echo, _open_spot(_screen_right(), 5.0))
	_place(_guardian, _echo.global_position + _screen_right() * 1.6)
	await _wait(1.2)
	for amount: float in [0.0, 0.6]:
		get_tree().call_group("darkness", "set_extra_darkness", amount)
		await _wait(0.1)
		await _shoot("21_boss_darkness_%d" % roundi(amount * 100.0))
	get_tree().call_group("darkness", "set_extra_darkness", 0.0)


## The same 12 seconds live in one look: idle, a pulse, swimming, a second
## pulse while the first still glows, back to the dark.
func _section_preview(index: int) -> void:
	get_window().size = Vector2i(1280, 720)
	_atmosphere.show_only(_looks[index])
	_atmosphere.apply_now()
	await _reset_scene()
	_place(_echo, _open_spot(_screen_right(), 9.0))
	_place(_guardian, _echo.global_position - _screen_right() * 1.4 + _screen_down() * 0.8)
	_bring(0, _echo.global_position + _screen_right() * 6.0 - _screen_down() * 1.5)
	await _wait(1.5)
	await _pulse_here()
	await _wait(4.0)
	_hold(_screen_right())
	Input.action_press("p2_move_right")
	await _wait(1.0)
	await _pulse_here()
	await _wait(0.6)
	_release()
	Input.action_release("p2_move_right")
	await _wait(0.7)
	await _pulse_here()
	await _wait(4.5)


# --- Scene helpers --------------------------------------------------------------

func _reset_scene() -> void:
	_pulse_from = Vector3.INF
	Sonar.find(get_tree()).clear_pulses()
	await super._reset_scene()


func _pulse_here() -> void:
	await get_tree().physics_frame
	_pulse_from = _echo.global_position
	_echo_pulse_now()


## A frozen creature brought back where it stands still (staggered: its
## visibility still follows the lights, the close sense and the pulse).
func _bring(index: int, at: Vector3) -> Creature:
	var usable: Array[Creature] = []
	for candidate: Creature in _frozen:
		if is_instance_valid(candidate) and not candidate is Sentinel:
			usable.append(candidate)
	var creature: Creature = usable[index]
	for group: String in LevelTest.FROZEN_GROUPS:
		creature.add_to_group(group)
	creature.visible = true
	creature.process_mode = Node.PROCESS_MODE_INHERIT
	creature._stagger_left = 1000000.0
	creature.velocity = Vector3.ZERO
	creature.global_position = Vector3(at.x, 0.0, at.z)
	creature.reset_physics_interpolation()
	return creature


func _dismiss() -> void:
	_watched.clear()
	for creature: Creature in _frozen:
		if is_instance_valid(creature) and creature.visible:
			for group: String in LevelTest.FROZEN_GROUPS:
				creature.remove_from_group(group)
			creature.visible = false
			creature.process_mode = Node.PROCESS_MODE_DISABLED


## Open floor on screen that rock hides from a point (nearest; INF = none).
func _behind_from(from: Vector3) -> Vector3:
	var layout: LevelBuilder.Layout = _builder.get_layout()
	var best: Vector3 = Vector3.INF
	for x: int in range(-14, 15):
		for z: int in range(-14, 15):
			var spot: Vector3 = from + Vector3(x, 0.0, z) * 0.75
			var plan: Vector2 = _builder.to_plan(spot)
			var on_screen: Vector2 = _camera.unproject_position(spot)
			if not Rect2(Vector2(80.0, 200.0), Vector2(SCREEN) - Vector2(160.0, 280.0)).has_point(on_screen):
				continue
			if not layout.validator.is_reachable(plan) or layout.validator.is_near_blocked(plan, 30.0) or _sees(from, spot):
				continue
			if spot.distance_to(from) > 5.0 and spot.distance_to(_guardian.global_position) > 5.0 \
					and (best == Vector3.INF or spot.distance_to(from) < best.distance_to(from)):
				best = spot
	return best


func _sees(from: Vector3, to: Vector3) -> bool:
	var lift := Vector3(0.0, 0.6, 0.0)
	return _echo.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from + lift, to + lift, 1)).is_empty()


## The middle of the doorway between the start room and the room below it.
func _doorway() -> Vector3:
	var room: float = _builder.world.room_size * _builder.world.units_per_pixel
	return Vector3(room * 0.5, 0.0, room)


# --- Matched pictures -------------------------------------------------------------

func _use_look(index: int) -> void:
	_atmosphere.show_only(_looks[index])


## The frame of this moment in every look (the game paused meanwhile).
func _shoot(shot: String) -> void:
	get_tree().paused = true
	await get_tree().process_frame
	var images: Array[Image] = []
	var measured: Array[Dictionary] = []
	var snow := _game.get_node("MarineSnow") as Node3D
	for i: int in _looks.size():
		_use_look(i)
		_atmosphere.apply_now()
		for frame: int in SETTLE_FRAMES:
			await get_tree().process_frame
		var raw: Image = await _raw()
		# Measured without the snow: its specks keep swaying while paused.
		snow.visible = false
		await get_tree().process_frame
		measured.append(_measure(await _raw()))
		snow.visible = true
		var image: Image = await _develop_image(raw)
		images.append(image)
		if _full:
			image.save_jpg(_folder.path_join("full/%s_%s.jpg" % [shot, _keys[i]]), 0.88)
	_atmosphere.show_only(null)
	_atmosphere.apply_now()
	_report(shot, measured)
	await _sheet(shot, images, _names, 2)
	get_tree().paused = false


## The frame just drawn (linear float).
func _raw() -> Image:
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _build_develop() -> void:
	_develop = SubViewport.new()
	_develop.disable_3d = true
	_develop.use_hdr_2d = false
	_develop.size = SCREEN
	_develop.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_develop)
	_develop_rect = TextureRect.new()
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = TO_SRGB
	_develop_rect.material = material
	_develop.add_child(_develop_rect)


## Linear float -> an sRGB picture, on the GPU.
func _develop_image(raw: Image) -> Image:
	_develop.size = raw.get_size()
	_develop_rect.texture = ImageTexture.create_from_image(raw)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = _develop.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	return image


## Labelled pictures side by side (each half size).
func _sheet(shot: String, images: Array[Image], names: Array[String], columns: int) -> void:
	var viewport := SubViewport.new()
	viewport.disable_3d = true
	viewport.use_hdr_2d = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var grid := GridContainer.new()
	grid.columns = columns
	grid.theme = Game.ui_theme
	var cell := Vector2(960.0, 540.0) if columns == 2 else Vector2(800.0, 450.0)
	for i: int in images.size():
		var box := VBoxContainer.new()
		var label := Label.new()
		label.text = names[i]
		label.add_theme_font_size_override("font_size", 20)
		label.add_theme_color_override("font_color", Color.WHITE)
		box.add_child(label)
		var picture := TextureRect.new()
		picture.texture = ImageTexture.create_from_image(images[i])
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.custom_minimum_size = cell
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		box.add_child(picture)
		grid.add_child(box)
	viewport.add_child(grid)
	add_child(viewport)
	await get_tree().process_frame
	viewport.size = Vector2i(grid.get_combined_minimum_size())
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var sheet: Image = viewport.get_texture().get_image()
	sheet.convert(Image.FORMAT_RGB8)
	sheet.save_jpg(_folder.path_join("sheets/%s.jpg" % shot), 0.9)
	viewport.queue_free()
	print("sheet ", shot)


# --- Measuring --------------------------------------------------------------------

## Brightness (0-255 on screen) at each measured spot of the picture.
func _measure(raw: Image) -> Dictionary:
	var hidden := PackedFloat32Array()
	var near := PackedFloat32Array()
	var lit := PackedFloat32Array()
	var hidden_at := PackedVector2Array()
	var on_rock: Dictionary[int, bool] = {}
	var reach: float = (_echo.get_node("Pulse") as PulseAbility).get_radius()
	for y: int in range(170, SCREEN.y - 20, 36):
		for x: int in range(20, SCREEN.x, 36):
			var from: Vector3 = _camera.project_ray_origin(Vector2(x, y))
			var along: Vector3 = _camera.project_ray_normal(Vector2(x, y))
			var ground: Vector3 = from - along * (from.y / along.y)
			var to_players: float = minf(_flat(ground, _echo.global_position), _flat(ground, _guardian.global_position))
			var reached: bool = _pulse_from != Vector3.INF and _flat(ground, _pulse_from) < reach and _sees(_pulse_from, ground)
			var value: float = _brightness(raw, x, y, 2)
			if to_players < 3.0:
				near.append(value)
			elif reached:
				lit.append(value)
			elif to_players > FAR_FROM_PLAYERS:
				hidden.append(value)
				hidden_at.append(Vector2(x, y))
				if _shows_rock(from, along):
					on_rock[hidden.size() - 1] = true
	var result: Dictionary = {"hidden": hidden, "near": near, "lit": lit, "hidden_at": hidden_at, "on_rock": on_rock, "creatures": {}}
	for watched: String in _watched:
		var creature: Creature = _watched[watched]
		var at: Vector2 = _camera.unproject_position(creature.global_position + Vector3(0.0, creature.body_height * 0.5, 0.0))
		var body: float = _brightness(raw, int(at.x), int(at.y), 8)
		var round_it: float = 0.0
		for step: int in 12:
			var offset: Vector2 = Vector2.RIGHT.rotated(TAU * step / 12.0) * 62.0
			round_it += _brightness(raw, int(at.x + offset.x), int(at.y + offset.y), 3) / 12.0
		(result["creatures"] as Dictionary)[watched] = Vector2(body, round_it)
	return result


## Mean brightness (0-255, sRGB) of the pixels within `half` of a pixel.
func _brightness(raw: Image, x: int, y: int, half: int) -> float:
	var sum: float = 0.0
	var count: int = 0
	for py: int in range(maxi(y - half, 0), mini(y + half + 1, raw.get_height())):
		for px: int in range(maxi(x - half, 0), mini(x + half + 1, raw.get_width())):
			sum += raw.get_pixel(px, py).get_luminance()
			count += 1
	var mean: float = sum / maxf(count, 1.0)
	return Color(mean, mean, mean).linear_to_srgb().r * 255.0


func _report(shot: String, measured: Array[Dictionary]) -> void:
	_note(shot)
	for group: String in ["hidden", "near", "lit"]:
		var base: PackedFloat32Array = measured[0][group]
		if base.is_empty():
			continue
		var line: String = "  %-6s (%4d spots)" % [group, base.size()]
		for i: int in measured.size():
			var values: PackedFloat32Array = measured[i][group]
			var sorted: PackedFloat32Array = values.duplicate()
			sorted.sort()
			var mean: float = 0.0
			var most: float = -INF
			for k: int in values.size():
				mean += values[k] / values.size()
				most = maxf(most, values[k] - base[k])
			line += "   %s mean %.1f p95 %.1f%s" % [_short[i], mean, sorted[int(sorted.size() * 0.95)],
				"" if i == 0 else " (largest rise %+.1f)" % most]
			if group == "hidden" and i > 0:
				for rock: bool in [false, true]:
					var k: int = _largest_rise(base, values, measured[i]["on_rock"] as Dictionary[int, bool], rock)
					if k >= 0:
						var spot: Vector2 = (measured[i]["hidden_at"] as PackedVector2Array)[k]
						line += " (%s %+.1f: %.1f -> %.1f at %d, %d)" % ["rock" if rock else "floor", values[k] - base[k], base[k], values[k], int(spot.x), int(spot.y)]
		_note(line)
	for watched: String in _watched:
		var line: String = "  creature %s: body / ground" % watched
		for i: int in measured.size():
			var pair: Vector2 = (measured[i]["creatures"] as Dictionary)[watched]
			line += "   %s %.1f / %.1f" % [_short[i], pair.x, pair.y]
		_note(line)


## The hidden spot with the largest rise, among those that show the floor or
## those that show rock (its top or side can be lit while the floor behind it
## is hidden).
func _largest_rise(base: PackedFloat32Array, values: PackedFloat32Array, on_rock: Dictionary[int, bool], rock: bool) -> int:
	var found: int = -1
	for k: int in values.size():
		if on_rock.has(k) == rock and (found < 0 or values[k] - base[k] > values[found] - base[found]):
			found = k
	return found


## True when a screen ray meets rock before the floor.
func _shows_rock(from: Vector3, along: Vector3) -> bool:
	var validator: LayoutValidator = _builder.get_layout().validator
	for step: int in 14:
		var height: float = 1.4 - 0.1 * step
		if validator.is_near_blocked(_builder.to_plan(from - along * ((from.y - height) / along.y)), 10.0):
			return true
	return false


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
