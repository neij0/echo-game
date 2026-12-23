extends "res://tools/echo_in_game.gd"
## Validation of the Echo's Idle pose pass (2026-12-21) in the REAL game (needs
## a window): game.tscn, Ocean stage 1 level 1, the fixed spawn seed, the real
## game camera, darkness and lights. Run with --fixed-fps 60:
## godot --path . --fixed-fps 60 res://tools/echo_pose_fix.tscn -- <folder> [section ...]
## Sections (default: all but video): before_after, directions, close, strip,
## regressions; video (alone: a short preview for --write-movie, see
## below).
## "Before" is the first Idle (its animations, saved from the echo.glb of
## before the pass, in tools/echo_pose_fix_before.res) put onto the same model
## (the AnimationPlayer's library swapped), "after" the Idle the model has now:
## both really played by the game, one after the other, with the same
## inputs. Pairs are before on the left, after on the right.
## With the extra word v2 (e.g. "v2 directions close") "before" is the approved
## Idle of commit b30ef7a instead (tools/echo_pose_fix_before_v2.res).
## The camera's zoom is held at its closest gameplay size (min_size: the
## players together) so every picture is framed the same.
## The arm reading from the game camera is measured on every frame: the angle
## on screen between her body's line (head -> hips) and each arm (shoulder ->
## middle fingertip): 0 = along the body, 90 = straight out (a T).
## Video: godot --path . --fixed-fps 30 --write-movie <file.avi> res://tools/echo_pose_fix.tscn -- <folder> video
## (a 1280 x 720 window, the HUD hidden, the camera close: her Idle loop facing
## three ways; the first second or so is the level loading).

const BEFORE_LIBRARY: String = "res://tools/echo_pose_fix_before.res"
## The approved Idle of commit b30ef7a (before the hands-off-the-petals tweak).
const BEFORE_V2_LIBRARY: String = "res://tools/echo_pose_fix_before_v2.res"
## Crop round her for the sequences (pixels at 1080p), and the enlargement.
const CROP: int = 220
const CLOSE_SIZE: float = 3.2
const ARM_BONES: Dictionary[String, Array] = {
	"left": ["LeftUpperArm", "LeftMiddleDistal"],
	"right": ["RightUpperArm", "RightMiddleDistal"],
}

var _new_library: AnimationLibrary
var _old_library: AnimationLibrary
var _library_label: String = "after"


func _run() -> void:
	var video: bool = _sections.has("video")
	get_window().size = Vector2i(1280, 720) if video else Vector2i(1920, 1080)
	await _open_game()
	_rest_params = _material_params()
	var player: AnimationPlayer = _model().get_animation_player()
	_new_library = player.get_animation_library(&"")
	_old_library = load(BEFORE_V2_LIBRARY if _sections.has("v2") else BEFORE_LIBRARY) as AnimationLibrary
	_note("Echo pose pass validation; seed %d; Idle now %.2f s, before %.2f s; camera held at size %.2f" % [
		SEED, _idle_length(_new_library), _idle_length(_old_library), _camera.min_size])
	_camera.max_size = _camera.min_size
	if video:
		await _section_video()
	else:
		if _wants("before_after"):
			await _section_pose_before_after()
		if _wants("directions"):
			await _section_directions()
		if _wants("close"):
			await _section_close()
		if _wants("strip"):
			await _section_strip()
		if _wants("regressions"):
			await _section_regressions()
	_use_library(false)
	var file := FileAccess.open(_folder.path_join("motion_log.txt"), FileAccess.WRITE)
	if file:
		file.store_string("\n".join(_log) + "\n")
	print("ECHO POSE FIX: done")
	get_tree().quit()


# --- Sections -----------------------------------------------------------------

func _section_pose_before_after() -> void:
	var folder: String = _sub("01_before_after")
	for scene: String in ["a_standing_alone", "b_beside_guardian", "c_after_stop"]:
		var shots: Array[Image] = []
		for before: bool in [true, false]:
			_use_library(before)
			await _reset_scene()
			var spot: Vector3 = _open_spot(_screen_right(), 7.0)
			_place(_echo, spot)
			if scene == "b_beside_guardian":
				_place(_guardian, spot + _screen_right() * 1.3)
			else:
				_place(_guardian, spot + _screen_right() * 3.2 + _screen_down() * 1.5)
			if scene == "c_after_stop":
				await _wait(0.6)
				_hold(_screen_right())
				await _wait(1.0)
				_release()
				await _until_idle()
				await _wait(0.5)
			else:
				_echo.facing = _screen_down()
				await _wait(2.0)
			shots.append(await _grab_full())
		_save_pair(shots[0], shots[1], folder, scene)
	_note("  01_before_after: before (left) / after (right); a and b facing the camera after 2 s, c 0.5 s after the Stop ended (she swam to screen right)")


## The stationary Idle facing 8 ways, at four moments of the loop, and the
## moment the arms read widest (measured on every frame of a whole loop).
func _section_directions() -> void:
	var folder: String = _sub("02_eight_directions")
	var widest_both: Array[Image] = []
	for before: bool in [true, false]:
		_use_library(before)
		var label: String = "before" if before else "after"
		var length: float = _idle_length(_old_library if before else _new_library)
		var phases: Array[Array] = []
		for p: int in 4:
			var shots: Array[Image] = []
			phases.append(shots)
		var widest: Array[Image] = []
		var worst: float = 0.0
		var lines: PackedStringArray = []
		for step: int in 8:
			var direction: Vector3 = _screen_right().rotated(Vector3.UP, -TAU * step / 8.0)
			await _face_and_idle(direction)
			# A whole loop: the moments 0, 1/4, 1/2, 3/4 and the widest arm.
			var frames: int = roundi(length * 60.0)
			var best: float = -1.0
			var best_frame: int = 0
			var best_side: String = ""
			for i: int in frames:
				if i % (frames / 4) == 0 and i / (frames / 4) < 4:
					phases[i / (frames / 4)].append(await _grab_crop(CROP))
				else:
					await get_tree().process_frame
				var angles: Dictionary = _arm_angles()
				for side: String in angles:
					if angles[side] > best:
						best = angles[side]
						best_frame = i
						best_side = side
			# The loop repeats: the widest moment again, one loop later.
			for i: int in best_frame:
				await get_tree().process_frame
			widest.append(await _grab_crop(CROP))
			var check: Dictionary = _arm_angles()
			worst = maxf(worst, best)
			lines.append("%d: widest %.0f deg (%s arm, %.2f s into the loop; again one loop later: %.0f)" % [
				step * 45, best, best_side, best_frame / 60.0, check[best_side]])
		for p: int in 4:
			_save_sheet(phases[p], 4, folder.path_join("%s_phase_%d.jpg" % [label, p]))
		_save_sheet(widest, 4, folder.path_join("%s_widest.jpg" % label))
		widest_both.append_array(widest)
		_note("  %s (Idle %.2f s): arm angle on screen from her body line, widest moment per direction (screen right, then every 45 degrees clockwise):" % [label, length])
		for line: String in lines:
			_note("    " + line)
		_note("  %s: WIDEST over every direction and the whole loop: %.0f deg" % [label, worst])
	_save_sheet(widest_both, 8, folder.path_join("before_vs_after_widest.jpg"))
	_note("  02: <label>_phase_<n> = 8 directions at n/4 of the loop (from Idle frame 1, after a Stop), <label>_widest = the moment the arms read widest; before_vs_after_widest: top row before, bottom row after")


## Close-ups with the real camera brought close: facing the camera, side on,
## three-quarter, before / after.
func _section_close() -> void:
	var folder: String = _sub("03_close")
	var min_before: float = _camera.min_size
	_camera.min_size = CLOSE_SIZE
	_camera.max_size = CLOSE_SIZE
	_camera.size = CLOSE_SIZE
	var views: Dictionary[String, Vector3] = {
		"front": _screen_down(), "side": _screen_right(), "three_quarter": _screen_down().rotated(Vector3.UP, PI * 0.25),
		"back_three_quarter": (-_screen_down()).rotated(Vector3.UP, PI * 0.25),
	}
	for view: String in views:
		var shots: Array[Image] = []
		for before: bool in [true, false]:
			_use_library(before)
			_solo_camera(true)
			await _face_and_idle(views[view])
			await _wait(1.0)
			shots.append(await _grab_full())
			_solo_camera(false)
		_save_pair(shots[0], shots[1], folder, view, 760)
	_camera.min_size = min_before
	_camera.max_size = min_before
	_note("  03_close: the game camera at size %.1f, framing her alone; before (left) / after (right), 1.0 s into the Idle after a Stop" % CLOSE_SIZE)


## The Idle over one whole loop: every 0.5 s from Idle frame 1, at game
## distance and close.
func _section_strip() -> void:
	var folder: String = _sub("04_idle_strip")
	_use_library(false)
	var length: float = _idle_length(_new_library)
	for close: bool in [false, true]:
		var size: float = _camera.min_size
		if close:
			_camera.min_size = CLOSE_SIZE
			_camera.max_size = CLOSE_SIZE
			_camera.size = CLOSE_SIZE
		_solo_camera(close)
		await _face_and_idle(_screen_down().rotated(Vector3.UP, PI * 0.2))
		var shots: Array[Image] = []
		var steps: int = roundi(length / 0.5)
		_begin_track("idle_loop_%s" % ("close" if close else "game_distance"))
		for i: int in steps * 30 + 1:
			if i % 30 == 0:
				shots.append(await _grab_crop(700 if close else CROP, 1 if close else 2))
			await _frame_tracked()
		_end_track()
		_save_sheet(shots, 7, folder.path_join("idle_strip_%s.jpg" % ("close" if close else "game_distance")))
		if close:
			_solo_camera(false)
			_camera.min_size = size
			_camera.max_size = size
	_note("  04_idle_strip: every 0.5 s of the %.1f s loop from Idle frame 1 (the last picture = the first again)" % length)


## The transitions round the Idle, tracked (pops, Stop, blend, the feet).
func _section_regressions() -> void:
	var folder: String = _sub("05_regressions")
	_use_library(false)
	await _reset_scene()
	# Stop -> Idle.
	await _go_open(_screen_right(), 9.0)
	_hold(_screen_right())
	await _wait(1.0)
	_release()
	await _sequence(folder, "a_stop_to_idle", 90, 6, 300)
	_note("    (a: the Stop then the Idle: %s)" % ("the Idle runs" if not _model().is_stopping() else "STILL STOPPING"))
	# Idle -> Swim.
	await _wait(1.5)
	_hold(-_screen_right())
	await _sequence(folder, "b_idle_to_swim", 48, 4, 300)
	_release()
	await _wait(2.0)
	# An interrupted Stop.
	await _go_open(_screen_right(), 9.0)
	_hold(_screen_right())
	await _wait(1.0)
	_release()
	_begin_track("c_interrupted_stop")
	var frames: Array[Image] = []
	for i: int in 72:
		if i == 18:
			_hold(_screen_down())
		if i == 50:
			_release()
		await _frame_tracked()
		if i % 6 == 0:
			frames.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_save_sheet(frames, 6, folder.path_join("c_interrupted_stop.jpg"))
	await _wait(1.5)
	# Rapid restarts.
	await _go_open(_screen_right(), 8.0)
	_begin_track("d_rapid_restarts")
	frames.clear()
	for cycle: int in 5:
		_hold(_screen_right() if cycle % 2 == 0 else _screen_down())
		for i: int in 10:
			await _frame_tracked()
		_release()
		for i: int in 14:
			await _frame_tracked()
			if i % 7 == 0:
				frames.append(_enlarged(_crop_echo(await _grab(), 300)))
	for i: int in 90:
		await _frame_tracked()
	_end_track()
	_save_sheet(frames, 5, folder.path_join("d_rapid_restarts.jpg"))
	# Sonar while standing still.
	await _wait(1.0)
	await _wait_pulse_ready()
	_begin_track("e_sonar_stationary")
	frames.clear()
	for i: int in 60:
		if i == 3:
			_echo_pulse_now()
		await _frame_tracked()
		if i % 6 == 0:
			frames.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_save_sheet(frames, 5, folder.path_join("e_sonar_stationary.jpg"))
	_note("    (e: materials 2 s after: %s)" % await _params_later(2.0))
	# Downed from the Idle, the floor, the Guardian's revive, back to the Idle.
	_place(_guardian, _echo.global_position + _screen_right() * 2.5)
	await _wait(1.0)
	_begin_track("f_downed_from_idle")
	frames.clear()
	for i: int in 60:
		if i == 2:
			_echo.health.down(PlayerHealth.Cause.CREATURE)
		await _frame_tracked()
		if i % 6 == 0:
			frames.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	_save_sheet(frames, 5, folder.path_join("f_downed_from_idle.jpg"))
	_note("    (f: downed: feet %.3f above the floor, body middle %.3f from her position)" % [_lowest_foot(), _body_middle_offset()])
	_place(_guardian, _echo.global_position + _screen_right() * 0.8)
	_guardian.facing = (-_screen_right()).normalized()
	await _wait(0.3)
	var revive_time: float = (_guardian.get_node("Revive") as ReviveHelper).get_revive_time()
	Input.action_press("p2_action")
	_begin_track("g_revive_back_to_idle")
	frames.clear()
	var total: int = roundi((revive_time + 2.0) * 60.0)
	for i: int in total:
		await _frame_tracked()
		if i % (total / 15) == 0:
			frames.append(_enlarged(_crop_echo(await _grab(), 300)))
	_end_track()
	Input.action_release("p2_action")
	_save_sheet(frames, 5, folder.path_join("g_revive_back_to_idle.jpg"))
	_note("    (g: revived %s, swim blend %.2f, stopping %s, feet %.3f above the floor)" % [
		str(not _echo.health.is_downed), _model().get_swim_blend(), str(_model().is_stopping()), _lowest_foot()])


## A short 1280 x 720 preview of the Idle for --write-movie: facing the camera,
## three-quarter and side, a whole loop each.
func _section_video() -> void:
	var hud: Node = _game.find_child("Hud", true, false)
	if hud is CanvasItem:
		(hud as CanvasItem).visible = false
	elif hud is CanvasLayer:
		(hud as CanvasLayer).visible = false
	_camera.min_size = 3.6
	_camera.max_size = 3.6
	_camera.size = 3.6
	_use_library(false)
	await _reset_scene()
	var spot: Vector3 = _open_spot(_screen_right(), 7.0)
	_place(_echo, spot)
	_place(_guardian, spot + _screen_right() * 6.0)
	_solo_camera(true)
	await _wait(1.2)
	for direction: Vector3 in [_screen_down(), _screen_down().rotated(Vector3.UP, PI * 0.25), _screen_right()]:
		_echo.facing = direction.normalized()
		await _wait(_idle_length(_new_library))
	_solo_camera(false)


# --- Helpers ------------------------------------------------------------------

## before = the first Idle's animations on the model, else its own.
func _use_library(before: bool) -> void:
	var player: AnimationPlayer = _model().get_animation_player()
	var wanted: AnimationLibrary = _old_library if before else _new_library
	if player.get_animation_library(&"") == wanted:
		return
	player.remove_animation_library(&"")
	player.add_animation_library(&"", wanted)
	_library_label = "before" if before else "after"


## on: the shared camera frames the Echo alone (the Guardian leaves the
## "players" group it follows); off: both again.
func _solo_camera(on: bool) -> void:
	if on and _guardian.is_in_group("players"):
		_guardian.remove_from_group("players")
	elif not on and not _guardian.is_in_group("players"):
		_guardian.add_to_group("players")


func _idle_length(library: AnimationLibrary) -> float:
	return library.get_animation(&"Idle").length if library and library.has_animation(&"Idle") else 0.0


## Swims her a little that way in open water, lets go, and waits until the
## Stop has handed over to the Idle: the Idle then runs from its frame 1, she
## faces that way, the Guardian stands well aside.
func _face_and_idle(direction: Vector3) -> void:
	await _reset_scene()
	var spot: Vector3 = _open_spot(direction, 6.0)
	_place(_echo, spot)
	_place(_guardian, spot - direction * 1.0 + direction.cross(Vector3.UP).normalized() * 3.4 + _screen_down() * 1.2)
	await _wait(0.4)
	_hold(direction)
	await _wait(0.8)
	_release()
	await _until_idle()


## Waits for the Stop to start and end (Idle frame 1 on the frame it ends).
func _until_idle() -> void:
	for i: int in 30:
		if _model().is_stopping():
			break
		await get_tree().process_frame
	for i: int in 120:
		if not _model().is_stopping():
			return
		await get_tree().process_frame


## The arms' angles on screen from her body line (degrees).
func _arm_angles() -> Dictionary:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var skeleton: Skeleton3D = _model().get_skeleton()
	var at := func(bone_name: String) -> Vector2:
		return camera.unproject_position(skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(bone_name)).origin)
	var body: Vector2 = (at.call("Hips") as Vector2) - (at.call("Head") as Vector2)
	var angles: Dictionary = {}
	for side: String in ARM_BONES:
		var arm: Vector2 = (at.call(ARM_BONES[side][1]) as Vector2) - (at.call(ARM_BONES[side][0]) as Vector2)
		angles[side] = rad_to_deg(absf(body.angle_to(arm)))
	return angles


func _params_later(seconds: float) -> String:
	await _wait(seconds)
	return _params_report()


## The frame just drawn, not converted (linear float with HDR 2D): crops are
## converted after cropping (_crop_echo), far faster than a whole frame.
func _grab() -> Image:
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _crop_echo(image: Image, width: int, height: int = 0) -> Image:
	return _to_srgb(super(image, width, height))


## A crop round her, enlarged.
func _grab_crop(size: int, factor: int = 2) -> Image:
	return _enlarged(_crop_echo(await _grab(), size), factor)


func _grab_full() -> Image:
	return _to_srgb(await _grab())


## before | after: crops round her, a close crop x2, and both full frames.
func _save_pair(before: Image, after: Image, folder: String, pair_name: String, crop: int = 0) -> void:
	var size := Vector2i(crop if crop > 0 else 700, crop if crop > 0 else 620)
	var both: Image = Image.create(size.x * 2 + 8, size.y, false, Image.FORMAT_RGB8)
	both.fill(Color(0.5, 0.5, 0.5))
	both.blit_rect(_crop_echo(before, size.x, size.y), Rect2i(Vector2i.ZERO, size), Vector2i.ZERO)
	both.blit_rect(_crop_echo(after, size.x, size.y), Rect2i(Vector2i.ZERO, size), Vector2i(size.x + 8, 0))
	_save_jpg(both, folder.path_join(pair_name + "_before_after.jpg"))
	if crop <= 0:
		var close: Image = Image.create(560 * 2 + 8, 560, false, Image.FORMAT_RGB8)
		close.fill(Color(0.5, 0.5, 0.5))
		close.blit_rect(_enlarged(_crop_echo(before, 280)), Rect2i(0, 0, 560, 560), Vector2i.ZERO)
		close.blit_rect(_enlarged(_crop_echo(after, 280)), Rect2i(0, 0, 560, 560), Vector2i(568, 0))
		_save_jpg(close, folder.path_join(pair_name + "_before_after_x2.jpg"))
	_save_jpg(before, folder.path_join(pair_name + "_before_full.jpg"))
	_save_jpg(after, folder.path_join(pair_name + "_after_full.jpg"))
