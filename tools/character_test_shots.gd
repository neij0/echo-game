class_name CharacterTestShots
extends Node
## Pictures of the blockouts (needs a window):
## godot --path . res://tools/character_test.tscn -- pictures <folder> [variants]
## - sheet_echo / sheet_guardian: the final blockout from the front, the side
##   and the back, lights up, camera close (the game camera's angle).
## - game_...: the real players in their final blockouts at the game's camera
##   distance, cut out of the 1080p frame at its real pixels: in the dark, the
##   pulse (the Echo's pulse pose) and its afterglow, swimming / walking, the
##   Guardian's sword swing.
## - "variants": also the sheets of the first three variants of each.
## - "final": only the hand-made final Echo (final_...): close (dark, pulse,
##   afterglow, studio light) and at the game distance (dark, pulse,
##   afterglow) beside the Guardian's final blockout, then at the game
##   distance for each of the test's final_scales (final_game_scale_<x>_...:
##   dark and pulse).
## - "refine": only the hand-made final Echo at her chosen size in the game's
##   darkness (refine_...): close and at the game distance, standing still,
##   swimming towards the camera and swimming sideways.
## - "swim": only the hand-made final Echo's swim animations, a scripted run on
##   open floor (lights up, the camera on her alone): from idle she swims
##   right, cruises, dashes (the Guardian's DashSkill, lent to her), lets go
##   (the Stop), swims right again, reverses to the left (180 degrees) and
##   lets go again. Frame strips (every swim_every frames, left to right, top
##   to bottom) from the game camera (close) and from a level side camera:
##   swim_1_start, swim_2_cruise, swim_3_dash, swim_4_stop, swim_5_turn,
##   swim_6_stop_again (_game / _side).
## - "face": only the hand-made final Echo's face (face_...), in the game's
##   darkness: close (front and 3/4), then from the
##   game camera (the pair, and her head enlarged x face_zoom with no
##   smoothing, so every pixel shows), standing still and swimming towards
##   the camera; face_frames pictures in a row of each, to look for flicker.

@export var test: CharacterTest
@export var folder: String = ""
## Also the sheets of the first variants (A, B, C).
@export var with_variants: bool = false
## Only the pictures of the hand-made final Echo.
@export var final_only: bool = false
## Only the darkness pictures of the hand-made final Echo, still and moving.
@export var refine_only: bool = false
## Her moves in those pictures: the action held (towards the camera, then away
## from the Guardian, who stands on her right) and the picture's name; the
## seconds it is held (the lean is near its full angle by then), and how far
## back she starts, so she ends near where she stood.
@export var refine_moves: Dictionary[String, String] = {
	"p1_move_down": "2_moving_toward",
	"p1_move_left": "3_moving_side",
}
@export var refine_move_time: float = 0.45
@export var refine_lead: float = 1.1
## The final Echo's close view: the view height and the units between the two.
@export var final_close_view: float = 2.4
@export var final_close_distance: float = 1.3
@export var settle_time: float = 1.2
## Where the sheets are set up (clear of the rooms), and their floor's size.
@export var sheet_spot: Vector3 = Vector3(-60.0, 0.0, -60.0)
@export var sheet_floor: float = 40.0
## Sheets: units between two views (front, side, back) and between two rows,
## and the view height per row.
@export var echo_spacing: Vector2 = Vector2(1.55, 2.8)
@export var echo_view: float = 2.9
@export var guardian_spacing: Vector2 = Vector2(2.0, 4.4)
@export var guardian_view: float = 3.6
## Size in pixels of the cut-out round the players in the game pictures.
@export var crop_size: Vector2i = Vector2i(960, 600)
## Units between the two players in the game pictures.
@export var pair_distance: float = 1.8
## Seconds the players move before the "moving" picture, and into the
## Guardian's swing / the Echo's pulse pose before theirs.
@export var move_time: float = 0.7
@export var swing_wait: float = 0.1
@export var pulse_pose_wait: float = 0.12
## The sheet of the moves: units between two figures, and the view height.
@export var moves_spacing: float = 2.0
@export var moves_view: float = 7.0
@export_range(0.1, 1.0) var jpg_quality: float = 0.92
## Only the swim strips of the hand-made final Echo.
@export var swim_only: bool = false
## Only the face pictures of the hand-made final Echo.
@export var face_only: bool = false
@export_group("Face")
## The close view's height (units), the cut-out round her eyes (close), the
## game camera's head cut-out and how much it is enlarged.
@export var face_view: float = 0.45
@export var face_crop: Vector2i = Vector2i(900, 640)
@export var face_game_crop: Vector2i = Vector2i(64, 48)
@export var face_zoom: int = 8
## The soft light of the face close-ups: the studio light's ambient and sun
## energy (its own values turn her white skin and the glowing iris white).
@export var face_soft_light: Vector2 = Vector2(0.3, 0.6)
## Pictures in a row per state and the frames between two.
@export var face_frames: int = 4
@export var face_frame_gap: int = 7
@export_group("")
@export_group("Swim strips")
## A tile every this many frames (run with --fixed-fps 60), tiles per row,
## the tile size in pixels, the game camera's view height (units), the side
## camera's view height (metres) and its distance.
@export var swim_every: int = 3
@export var swim_columns: int = 12
@export var swim_tile: Vector2i = Vector2i(320, 320)
@export var swim_view: float = 7.5
@export var swim_side_view: float = 2.6
## Height (units) the side camera looks at, above her floor point.
@export var swim_side_height: float = 0.85
@export var swim_side_distance: float = 8.0
## Frames recorded before each change of input, and after it per strip.
@export var swim_lead: int = 6
@export var swim_frames: Dictionary[String, int] = {
	"swim_1_start": 45, "swim_2_cruise": 102, "swim_3_dash": 66, "swim_4_stop": 84,
	"swim_5_turn": 60, "swim_6_stop_again": 84,
}

var _side_view: SubViewport
var _side_camera: Camera3D
var _swim_heading: Vector3 = Vector3.RIGHT
var _swim_away: Vector3 = Vector3.FORWARD
var _game_tiles: Array[Image] = []
var _side_tiles: Array[Image] = []
var _swim_tick: int = 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	_run.call_deferred()


func _run() -> void:
	get_window().size = Vector2i(1920, 1080)
	test._info.visible = false
	test.set_creatures_frozen(true)
	await _wait(0.5)
	if face_only:
		await _face_pictures()
		get_tree().quit()
		return
	if swim_only:
		await _swim_pictures()
		get_tree().quit()
		return
	if refine_only:
		await _refine_pictures()
		get_tree().quit()
		return
	if final_only:
		await _final_pictures()
		get_tree().quit()
		return
	await _sheets()
	await _game_pictures()
	get_tree().quit()


## The hand-made final Echo, static: close, then at the game distance; each
## in the dark, at the pulse front and in its afterglow.
func _final_pictures() -> void:
	var start: Vector3 = test.echo.global_position
	var right: Vector3 = _flat(test.camera.global_basis.x)
	var away: Vector3 = _flat(-test.camera.global_basis.z)
	test.set_variants(CharacterTest.HAND, CharacterTest.FINAL)
	test.set_close_view(true, final_close_view)
	_place_pair(start, right, away, final_close_distance)
	await _pulse_pictures("final_close", false)
	test.set_studio_light(true)
	await _wait(0.3)
	await _save("final_close_studio")
	test.set_studio_light(false)
	test.set_close_view(false)
	_place_pair(start, right, away)
	await _pulse_pictures("final_game", true)
	for index: int in test.final_scales.size():
		test.set_final_scale(index)
		_place_pair(start, right, away)
		await _pulse_pictures("final_game_scale_%d" % roundi(test.final_scales[index] * 100.0), true, false)
	test.set_final_scale(0)


## The hand-made final Echo at her chosen size (the test's starting
## final_scale_index), in the game's darkness: close, then at the game
## distance; standing still, then swimming (refine_moves).
func _refine_pictures() -> void:
	var start: Vector3 = test.echo.global_position
	var right: Vector3 = _flat(test.camera.global_basis.x)
	var away: Vector3 = _flat(-test.camera.global_basis.z)
	test.set_variants(CharacterTest.HAND, CharacterTest.FINAL)
	test.set_final_scale(test.final_scale_index)
	for view: String in ["close", "game"]:
		var close: bool = view == "close"
		test.set_close_view(close, final_close_view)
		_place_pair(start, right, away, final_close_distance if close else 0.0)
		await _wait(settle_time)
		await _save("refine_%s_1_still" % view, not close)
		for action: String in refine_moves:
			var heading: Vector3 = -away if action.ends_with("down") else -right
			_place_pair(start - heading * refine_lead, right, away, final_close_distance if close else 0.0)
			test.guardian.global_position = start + right * (final_close_distance if close else pair_distance)
			test.guardian.reset_physics_interpolation()
			await _wait(0.4)
			Input.action_press(action)
			await _wait(refine_move_time)
			await _save("refine_%s_%s" % [view, refine_moves[action]], not close)
			Input.action_release(action)
			await _wait(0.6)
	test.set_close_view(false)


## The hand-made final Echo's face, close and from the game camera.
func _face_pictures() -> void:
	var start: Vector3 = test.echo.global_position
	var right: Vector3 = _flat(test.camera.global_basis.x)
	var away: Vector3 = _flat(-test.camera.global_basis.z)
	test.set_variants(CharacterTest.HAND, CharacterTest.FINAL)
	test.set_final_scale(test.final_scale_index)
	test.set_close_view(true, face_view)
	# front, 3/4, the side and from behind (the eyes, brows and mouth must not show
	# through), in the game's darkness with her face light
	var turns: Dictionary[String, Vector3] = {"front": -away, "34": (-away + right * 0.8).normalized(),
		"back": away, "back34": (away + right * 0.8).normalized(), "side": right}
	for turn: String in turns:
		_place_pair(start, right, away, 0.6)
		test.echo.facing = turns[turn]
		await _wait(settle_time)
		# The camera on her eyes (the shared camera would frame both players).
		test.camera.set_process(false)
		await _face_row("face_close_%s" % turn, face_crop, 1, -1, true)
		test.camera.set_process(true)
	# the same close-ups in soft light (the studio light), front and 3/4; her
	# FaceLight is made for the darkness and blows her out in it (pictures only)
	var studio_before := Vector2(test.studio_ambient, test.studio_sun)
	test.studio_ambient = face_soft_light.x
	test.studio_sun = face_soft_light.y
	test.set_studio_light(true)
	var face_light := test.echo.find_child("FaceLight", true, false) as Light3D
	if face_light:
		face_light.visible = false
	# (and from the side and behind: the head's shading under a second light
	# direction, gameplay face polish 2026-12-21)
	for turn: String in ["front", "34", "side", "back", "back34"]:
		_place_pair(start, right, away, 0.6)
		test.echo.facing = turns[turn]
		await _wait(settle_time)
		test.camera.set_process(false)
		await _face_row("face_close_soft_%s" % turn, face_crop, 1, -1, true)
		test.camera.set_process(true)
	test.set_studio_light(false)
	if face_light:
		face_light.visible = true
	test.studio_ambient = studio_before.x
	test.studio_sun = studio_before.y
	test.set_close_view(false)
	_place_pair(start, right, away)
	test.echo.facing = -away
	await _wait(settle_time)
	await _save("face_game_pair", true)
	await _face_row("face_game_still", face_game_crop, face_zoom)
	test.echo.facing = away
	await _wait(settle_time)
	await _face_row("face_game_back", face_game_crop, face_zoom)
	test.echo.facing = -away
	await _wait(settle_time)
	_place_pair(start + away * refine_lead, right, away)
	await _wait(0.4)
	Input.action_press("p1_move_down")
	await _wait(refine_move_time)
	await _face_row("face_game_swimming", face_game_crop, face_zoom)
	Input.action_release("p1_move_down")
	await _wait(0.6)


## face_frames pictures (face_frame_gap frames apart) of her head side by
## side: the cut-out round it, enlarged by zoom with no smoothing. aim: the
## camera is held on her eyes.
func _face_row(file_name: String, crop: Vector2i, zoom: int, count: int = -1, aim: bool = false) -> void:
	var tiles: Array[Image] = []
	for index: int in (face_frames if count < 0 else count):
		for _frame: int in (face_frame_gap if index > 0 else 1):
			if aim:
				test.camera.global_position = _eyes_point() + test.camera.global_basis.z * test.camera.distance
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		var head: Vector3 = _eyes_point()
		var scale: Vector2 = Vector2(image.get_size()) / get_viewport().get_visible_rect().size
		var at: Vector2i = Vector2i(test.camera.unproject_position(head) * scale) - crop / 2
		at = at.clamp(Vector2i.ZERO, image.get_size() - crop)
		var tile: Image = _to_srgb(image.get_region(Rect2i(at, crop)))
		if zoom > 1:
			tile.resize(crop.x * zoom, crop.y * zoom, Image.INTERPOLATE_NEAREST)
		tiles.append(tile)
	var size: Vector2i = tiles[0].get_size()
	var row: Image = Image.create(size.x * tiles.size() + 8 * (tiles.size() - 1), size.y, false, Image.FORMAT_RGB8)
	row.fill(Color(0.3, 0.3, 0.32))
	for index: int in tiles.size():
		row.blit_rect(tiles[index], Rect2i(Vector2i.ZERO, size), Vector2i(index * (size.x + 8), 0))
	row.save_jpg(folder.path_join(file_name + ".jpg"), jpg_quality)
	print("saved ", file_name)


## Between her two eye bones (world), as drawn this frame.
func _eyes_point() -> Vector3:
	var skeleton: Skeleton3D = test.echo_final_model.get_skeleton()
	var point := Vector3.ZERO
	for bone: String in ["LeftEye", "RightEye"]:
		point += skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(bone)).origin
	return point * 0.5


## Dark, the pulse front and the afterglow (prefix_1_dark ...).
func _pulse_pictures(prefix: String, cut_out: bool, afterglow: bool = true) -> void:
	var pulse := test.echo.get_node("Pulse") as PulseAbility
	await _wait(settle_time + maxf(pulse.cooldown_left, 0.0))
	await _save(prefix + "_1_dark", cut_out)
	await get_tree().physics_frame
	pulse.emit_pulse()
	await _wait(pulse.pulse_expand_time * 0.3)
	await _save(prefix + "_2_pulse", cut_out)
	await _wait(pulse.pulse_expand_time * 0.7 + 1.0)
	if afterglow:
		await _save(prefix + "_3_afterglow", cut_out)
	await _wait(test.sonar.get_lifetime(pulse.pulse_expand_time))


func _sheets() -> void:
	var start: Array[Vector3] = [test.echo.global_position, test.guardian.global_position]
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(sheet_floor, sheet_floor)
	ground.mesh = plane
	ground.material_override = test._surface_material(test.floor_color)
	ground.position = sheet_spot
	test.add_child(ground)
	for player: Player in [test.echo, test.guardian]:
		player.visible = false
		player.global_position = sheet_spot
		player.reset_physics_interpolation()
	test.set_studio_light(true)
	await _sheet("sheet_echo", "echo", [CharacterTest.FINAL])
	await _sheet("sheet_guardian", "guardian", [CharacterTest.FINAL])
	await _moves_sheet()
	if with_variants:
		await _sheet("sheet_echo_variants", "echo", [0, 1, 2])
		await _sheet("sheet_guardian_variants", "guardian", [0, 1, 2])
	test.set_studio_light(false)
	test.set_close_view(false)
	ground.queue_free()
	test.echo.visible = true
	test.guardian.visible = true
	test.echo.global_position = start[0]
	test.guardian.global_position = start[1]
	for player: Player in [test.echo, test.guardian]:
		player.reset_physics_interpolation()
	test.camera.snap_to_players()
	await _wait(0.5)


## One row per variant: front, side and back, lights up, camera close.
func _sheet(file_name: String, character: String, variants: Array[int]) -> void:
	var is_echo: bool = character == "echo"
	var spacing: Vector2 = echo_spacing if is_echo else guardian_spacing
	var rows: int = variants.size()
	test.set_close_view(true, (echo_view if is_echo else guardian_view) + spacing.y * 0.72 * (rows - 1))
	test.camera.snap_to_players()
	await _wait(0.2)
	var right: Vector3 = _flat(test.camera.global_basis.x)
	var away: Vector3 = _flat(-test.camera.global_basis.z)
	var facings: Array[Vector3] = [-away, right, away]
	var names: Array[String] = CharacterTest.ECHO_NAMES if is_echo else CharacterTest.GUARDIAN_NAMES
	var holder := Node3D.new()
	test.add_child(holder)
	for row: int in rows:
		var variant: int = variants[row]
		var depth: Vector3 = away * ((rows - 1) * 0.5 - row) * spacing.y
		for view: int in 3:
			var model := (CharacterTest.ECHO_BLOCKOUT if is_echo else CharacterTest.GUARDIAN_BLOCKOUT).instantiate() as CharacterModel
			model.model = CharacterTest.model_of(character, variant)
			holder.add_child(model)
			model.global_position = sheet_spot + right * (view - 1) * spacing.x + depth
			model.rotation.y = atan2(facings[view].x, facings[view].z)
		var label := Label3D.new()
		label.text = "%s %s" % [["A", "B", "C", "Final"][variant], names[variant]]
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.font_size = 64
		label.pixel_size = 0.0016 * (1.0 if is_echo else 1.6) * (1.0 + 0.6 * (rows - 1))
		label.modulate = Color(0.85, 0.95, 1.0)
		holder.add_child(label)
		label.global_position = sheet_spot - right * spacing.x * 0.5 + depth + Vector3(0.0, 1.75 if is_echo else 2.75, 0.0)
	await _wait(settle_time)
	await _save(file_name)
	holder.free()


## The basic animations, lights up: the Echo idle, swimming and in her pulse
## pose; the Guardian idle, walking and in a sword swing.
func _moves_sheet() -> void:
	test.set_close_view(true, moves_view)
	test.camera.snap_to_players()
	await _wait(0.2)
	var right: Vector3 = _flat(test.camera.global_basis.x)
	var away: Vector3 = _flat(-test.camera.global_basis.z)
	var facing: Vector3 = (-away + right * 0.8).normalized()
	var holder := Node3D.new()
	test.add_child(holder)
	var models: Array[CharacterModel] = []
	for i: int in 6:
		var is_echo: bool = i < 3
		var model := (CharacterTest.ECHO_BLOCKOUT if is_echo else CharacterTest.GUARDIAN_BLOCKOUT).instantiate() as CharacterModel
		holder.add_child(model)
		model.global_position = sheet_spot + right * (i - 2.5) * moves_spacing
		model.rotation.y = atan2(facing.x, facing.z)
		models.append(model)
	models[1].preview_speed = models[1].preview_max_speed
	models[4].preview_speed = models[4].preview_max_speed
	models[5].preview_swing = Vector3(0.45, 0.0, 0.9)
	await _wait(settle_time + 0.37)
	models[2].flare()
	await _wait(pulse_pose_wait)
	await _save("sheet_moves")
	holder.free()


## The real players in their final blockouts, at the game distance.
func _game_pictures() -> void:
	var pulse := test.echo.get_node("Pulse") as PulseAbility
	var start: Vector3 = test.echo.global_position
	test.set_variants(CharacterTest.FINAL, CharacterTest.FINAL)
	var right: Vector3 = _flat(test.camera.global_basis.x)
	var away: Vector3 = _flat(-test.camera.global_basis.z)
	_place_pair(start, right, away)
	await _wait(settle_time + maxf(pulse.cooldown_left, 0.0))
	await _save("game_1_dark", true)
	await get_tree().physics_frame
	pulse.emit_pulse()
	await _wait(pulse.pulse_expand_time * 0.3)
	await _save("game_3_pulse", true)
	await _save("game_3_pulse_whole_frame")
	await _wait(pulse.pulse_expand_time * 0.7 + 1.0)
	await _save("game_4_afterglow", true)
	await _wait(test.sonar.get_lifetime(pulse.pulse_expand_time))
	# The sword swing (the first hit of the combo, then the finisher).
	_send("p2_action", true)
	await _wait(swing_wait)
	_send("p2_action", false)
	await _save("game_5_swing", true)
	await _wait(1.2)
	for action: String in ["p1_move_right", "p2_move_right"]:
		Input.action_press(action)
	await _wait(move_time)
	await _save("game_6_moving", true)
	await _wait(0.13)
	await _save("game_6_moving_next_step", true)
	for action: String in ["p1_move_right", "p2_move_right"]:
		Input.action_release(action)
	await _wait(0.6)


## The swim run (see the top of the file).
func _swim_pictures() -> void:
	var right: Vector3 = _flat(test.camera.global_basis.x)
	_swim_away = _flat(-test.camera.global_basis.z)
	_swim_heading = right
	test.set_variants(CharacterTest.HAND, CharacterTest.FINAL)
	test.set_final_scale(test.final_scale_index)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(sheet_floor * 2.0, sheet_floor * 2.0)
	ground.mesh = plane
	ground.material_override = test._surface_material(test.floor_color)
	ground.position = sheet_spot
	test.add_child(ground)
	# The Echo alone: the camera follows only her and nothing leashes her.
	test.guardian.remove_from_group("players")
	test.guardian.visible = false
	test.guardian.global_position = sheet_spot - right * sheet_floor * 0.8 + _swim_away * sheet_floor * 0.8
	test.guardian.reset_physics_interpolation()
	test.echo.global_position = sheet_spot - right * sheet_floor * 0.45
	test.echo.facing = (-_swim_away + right * 0.45).normalized()
	test.echo.velocity = Vector3.ZERO
	test.echo.reset_physics_interpolation()
	var dash := (load("res://scenes/skills/dash.tscn") as PackedScene).instantiate() as DashSkill
	dash.setup(test.echo, load("res://skills/guardian/dash.tres") as SkillDefinition, 1)
	test.echo.add_child(dash)
	PlayerSkills.of(test.echo).active = dash
	test.set_studio_light(true)
	# Her FaceLight is made for the darkness: in the studio light it blows her
	# out when she faces the camera (pictures only).
	var face_light := test.echo.find_child("FaceLight", true, false) as Light3D
	if face_light:
		face_light.visible = false
	test.set_close_view(true, swim_view)
	test.camera.snap_to_players()
	_side_view = SubViewport.new()
	_side_view.size = swim_tile
	_side_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_side_camera = Camera3D.new()
	_side_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_side_camera.size = swim_side_view
	# Moved every frame from the Echo's drawn position: not interpolated.
	_side_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_side_view.add_child(_side_camera)
	add_child(_side_view)
	_side_camera.current = true
	await _wait(settle_time)
	await _swim_strip("swim_1_start", "p1_move_right", true)
	await _swim_strip("swim_2_cruise", "", false)
	await _swim_strip("swim_3_dash", "dash", false, dash)
	# Back to the cruise before letting go.
	await _wait(0.6)
	await _swim_strip("swim_4_stop", "p1_move_right", false)
	await _wait(0.6)
	Input.action_press("p1_move_right")
	await _wait(1.4)
	await _swim_strip("swim_5_turn", "p1_move_left", true, null, "p1_move_right")
	await _wait(0.9)
	await _swim_strip("swim_6_stop_again", "p1_move_left", false)
	Input.action_release("p1_move_left")
	test.set_studio_light(false)


## One strip: swim_lead frames, then the change (an action pressed or
## released, or the dash), then the strip's frames. release_first: an action
## released at the change (the reversal).
func _swim_strip(file_name: String, change: String, press: bool, dash: DashSkill = null, release_first: String = "") -> void:
	_game_tiles.clear()
	_side_tiles.clear()
	await _swim_record(swim_lead)
	if release_first != "":
		Input.action_release(release_first)
	if change == "dash":
		dash.dash()
	elif change != "":
		if press:
			Input.action_press(change)
		else:
			Input.action_release(change)
	await _swim_record(swim_frames[file_name])
	_save_strip(file_name + "_game", _game_tiles)
	_save_strip(file_name + "_side", _side_tiles)


func _process(_delta: float) -> void:
	if _side_camera:
		var at: Vector3 = test.echo.get_global_transform_interpolated().origin + Vector3(0.0, swim_side_height, 0.0)
		_side_camera.global_transform = Transform3D(Basis.looking_at(_swim_away), at - _swim_away * swim_side_distance)


func _swim_record(frames: int) -> void:
	for frame: int in frames:
		var at: Vector3 = test.echo.get_global_transform_interpolated().origin + Vector3(0.0, 0.6, 0.0)
		await RenderingServer.frame_post_draw
		if _swim_tick % swim_every == 0:
			var image: Image = get_viewport().get_texture().get_image()
			var scale: Vector2 = Vector2(image.get_size()) / get_viewport().get_visible_rect().size
			var corner: Vector2i = Vector2i(test.camera.unproject_position(at) * scale) - swim_tile / 2
			corner = corner.clamp(Vector2i.ZERO, image.get_size() - swim_tile)
			_game_tiles.append(_to_srgb(image.get_region(Rect2i(corner, swim_tile))))
			_side_tiles.append(_to_srgb(_side_view.get_texture().get_image()))
		_swim_tick += 1


func _save_strip(file_name: String, tiles: Array[Image]) -> void:
	if tiles.is_empty():
		return
	var rows: int = ceili(float(tiles.size()) / float(swim_columns))
	var columns: int = mini(tiles.size(), swim_columns)
	var strip: Image = Image.create(columns * swim_tile.x, rows * swim_tile.y, false, Image.FORMAT_RGB8)
	strip.fill(Color(0.05, 0.05, 0.06))
	for index: int in tiles.size():
		var tile: Image = tiles[index]
		strip.blit_rect(tile, Rect2i(Vector2i.ZERO, tile.get_size()),
				Vector2i(index % swim_columns * swim_tile.x, index / swim_columns * swim_tile.y))
	strip.save_jpg(folder.path_join(file_name + ".jpg"), jpg_quality)
	print("saved ", file_name, " (", tiles.size(), " tiles)")


## A viewport picture as 8-bit sRGB (an HDR one is linear float data).
func _to_srgb(image: Image) -> Image:
	if image.get_format() != Image.FORMAT_RGBA8 and image.get_format() != Image.FORMAT_RGB8:
		for y: int in image.get_height():
			for x: int in image.get_width():
				image.set_pixel(x, y, image.get_pixel(x, y).linear_to_srgb())
	image.convert(Image.FORMAT_RGB8)
	return image


func _place_pair(start: Vector3, right: Vector3, away: Vector3, distance: float = 0.0) -> void:
	test.echo.global_position = start
	test.guardian.global_position = start + right * (distance if distance > 0.0 else pair_distance)
	test.echo.facing = (-away + right * 0.45).normalized()
	test.guardian.facing = (-away - right * 0.45).normalized()
	for player: Player in [test.echo, test.guardian]:
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
	test.camera.snap_to_players()


func _send(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _flat(direction: Vector3) -> Vector3:
	return Vector3(direction.x, 0.0, direction.z).normalized()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## The viewport is linear float data (HDR): converted for the picture.
## cut_out: only the part round the two players, at its real pixels.
func _save(file_name: String, cut_out: bool = false) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	if cut_out:
		var middle: Vector3 = (test.echo.global_position + test.guardian.global_position) * 0.5 + Vector3(0.0, 0.8, 0.0)
		var scale: Vector2 = Vector2(image.get_size()) / get_viewport().get_visible_rect().size
		var at: Vector2i = Vector2i(test.camera.unproject_position(middle) * scale) - crop_size / 2
		at = at.clamp(Vector2i.ZERO, image.get_size() - crop_size)
		image = image.get_region(Rect2i(at, crop_size))
	if image.get_format() != Image.FORMAT_RGBA8 and image.get_format() != Image.FORMAT_RGB8:
		for y: int in image.get_height():
			for x: int in image.get_width():
				image.set_pixel(x, y, image.get_pixel(x, y).linear_to_srgb())
		image.convert(Image.FORMAT_RGB8)
	image.save_jpg(folder.path_join(file_name + ".jpg"), jpg_quality)
	print("saved ", file_name)
