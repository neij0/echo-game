extends Node3D
## Headless checks of the blockout character models (Phase C silhouette pass):
## godot --headless --path . --fixed-fps 60 res://tools/test_characters.tscn
## Every variant of the Echo and the Guardian: it loads, has the humanoid rig
## and its bone chains, wears the shared character shader, stands in its pose
## (arms down, not the T-pose), stays inside the triangle budget; the Echo is
## pale, glows only in the pulse's cyan / white (no gold), is small and has
## flat human feet; the Guardian is dark and tall, glows only in warm amber /
## gold and carries his sword; the chains drift a little at rest, trail when
## the character moves (without streaming out flat) and settle again; the
## basic animations (legs moving, the pulse pose, the sword hold and swing).
## Then the hand-made final Echo: her "Idle" plays by itself, loops without a
## seam, floats her up and down and lets the soft parts follow through; her
## swim animations: the tree blends idle -> swim -> dart, starts smoothly,
## darts with a dash, plays the Stop when she lets go and hands over to the
## idle on its end, swings round one side on a reversal and banks, and no
## watched bone ever pops (a frame whose acceleration spikes against the
## frames around it) through the whole run. Her face: the painted eyes (one
## mesh, one material, the eye texture in the shared shader, blended, drawn
## after the body and pulled towards the camera) and the mouth with its shape
## keys.
## "-- log" prints how far every chain's end moves (and the swim run's
## largest acceleration per phase).

const HUMANOID: Array[String] = ["Hips", "Spine", "Chest", "Neck", "Head",
	"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToes", "RightUpperLeg", "RightLowerLeg", "RightFoot", "RightToes"]

@export var max_triangles: int = 4000
## Seconds a new model is left to settle (it starts in its modelled shape
## and is lifted to its hover height), the chains are watched at rest, and
## while the model moves.
@export var settle_time: float = 1.5
@export var rest_time: float = 4.0
@export var move_time: float = 1.5
## Largest angle (degrees) a chain's end may swing from its modelled place at
## rest, and while the character moves at its full speed.
@export var max_rest_swing: float = 30.0
## The hand-made Echo's "Idle": how many moments of the loop are looked at,
## the least her body must float up and down, and how far apart the two ends
## of the loop may be (metres).
@export var idle_steps: int = 40
@export var idle_min_bob: float = 0.02
@export var idle_max_seam: float = 0.0005
## Its length (s): a 6 s loop since the pose pass (2026-12-21).
@export var idle_min_length: float = 5.5
@export var idle_max_length: float = 6.5
## The speed across the seam: the change of speed there (one 24 fps frame
## either side) may be at most this many times the largest change of speed
## anywhere in the loop (a smooth loop: about 1).
@export var idle_seam_accel_ratio: float = 1.5
## The swim run: bones watched for pops (a spike = a frame's acceleration
## above pop_ratio x the largest of the frames 2-4 away, plus pop_floor metres
## per frame squared), and how soon the start reaches full swim (s).
@export var swim_watched: Array[String] = ["Root", "Head", "LeftHand", "LeftFoot", "TailMid_6", "TailRight_6",
	"Lantern.L", "Ear_end.L", "Skirt3_end.L"]
@export var pop_ratio: float = 3.0
@export var pop_floor: float = 0.0006
@export var swim_start_max_time: float = 0.8
@export var max_cloak_trail: float = 40.0
@export var max_chain_trail: float = 120.0

var _checks: int = 0
var _failed: int = 0
var _log: bool = false
## Chain name -> the end bone's place in the model's space, read after the
## skeleton's modifiers ran.
var _ends: Dictionary[String, Vector3] = {}
var _watched: CharacterModel
## The swim run, one entry per frame.
var _swim_bones: Array[int] = []
var _swim_track: Array[PackedVector3Array] = []
var _swim_yaw: PackedFloat32Array = []
var _swim_blend: PackedFloat32Array = []
var _swim_bank: PackedFloat32Array = []
var _swim_stopping: Array[bool] = []
var _swim_phases: Array[Dictionary] = []


func _ready() -> void:
	_log = OS.get_cmdline_user_args().has("log")
	_run.call_deferred()


func _run() -> void:
	var heads: Dictionary[String, float] = {}
	for variant: int in [CharacterTest.FINAL, 0, 1, 2]:
		heads["echo"] = await _check_character("echo", variant, CharacterTest.ECHO_BLOCKOUT, 5.2)
		heads["guardian"] = await _check_character("guardian", variant, CharacterTest.GUARDIAN_BLOCKOUT, 4.6)
	_check(heads["guardian"] > heads["echo"] * 1.5, "the Guardian stands at least 1.5x as tall as the Echo (%.2f vs %.2f)" % [
		heads["guardian"], heads["echo"]])
	await _check_final_echo_face()
	await _check_final_echo_idle()
	await _check_final_echo_swim()
	print("CHARACTER TEST: %d checks, %d failed" % [_checks, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


## The hand-made final Echo's face (tools/blender/apply_echo_face.py): the
## eyes are one mesh with one painted material, the eyes and the mouth wear
## the face shader (blended, never writing depth, culling their backs, no rim,
## no outline pass, drawn after the body, pulled towards the camera, casting
## no shadow); the eye texture is 1024 x 512, VRAM-compressed, transparent
## round the eye, teal / cyan in the iris with white at the corners; the glow
## mask makes the iris glow and leaves the pupil, liner and white dark; the
## mouth has its three expression shape keys over the neutral smile, all off;
## the brows wear the face shader too; the blush is painted into the eye
## texture under the eye; and the old Eye is gone.
func _check_final_echo_face() -> void:
	var model := CharacterTest.ECHO_FINAL.instantiate() as CharacterModel
	add_child(model)
	await get_tree().process_frame
	var parts: Dictionary[String, MeshInstance3D] = {}
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		parts[String(node.name)] = node as MeshInstance3D
	_check(not parts.has("Eye"), "final Echo: the old Eye mesh is not exported")
	var code: String = CharacterModel.FACE_SHADER.code
	_check(code.contains("depth_draw_opaque") and not code.contains("depth_draw_always")
		and code.contains("cull_back") and code.contains("ALPHA =") and not code.contains("rim_"),
		"final Echo: the face shader is blended, writes no depth (depth_draw_opaque), culls its back, has no rim")
	var eyes: MeshInstance3D = parts.get("Eyes")
	_check(eyes != null and eyes.mesh.get_surface_count() == 1, "final Echo: both eyes are one mesh with one material")
	if eyes != null:
		var material := eyes.get_surface_override_material(0) as ShaderMaterial
		var painted: bool = material != null and material.shader == CharacterModel.FACE_SHADER \
			and bool(material.get_shader_parameter("use_paint")) \
			and material.get_shader_parameter("paint_texture") is Texture2D
		_check(painted, "final Echo: the eyes wear the face shader with the eye texture")
		if painted:
			_check(material.render_priority > 0 and float(material.get_shader_parameter("depth_bias")) > 0.0
				and material.next_pass == null,
				"final Echo: the eyes draw after the body, pulled towards the camera, no outline pass")
			var glow: float = material.get_shader_parameter("glow_energy")
			_check(glow > 0.0, "final Echo: the eyes glow (%.2f)" % glow)
			var image: Image = (material.get_shader_parameter("paint_texture") as Texture2D).get_image()
			_check(image.get_width() == 1024 and image.get_height() == 512 and image.is_compressed(),
				"final Echo: the eye texture is 1024 x 512, VRAM-compressed (%d x %d, %s)"
				% [image.get_width(), image.get_height(), "compressed" if image.is_compressed() else "lossless"])
			if image.is_compressed():
				image.decompress()
			# her right eye in the left half; the design is 60 mm square per eye
			var corner: Color = image.get_pixel(0, 0)
			var iris: Color = _eye_pixel(image, 0.0, -8.0)
			var white: Color = _eye_pixel(image, 16.0, -1.0)
			_check(corner.a < 0.05 and iris.a > 0.9 and iris.b >= iris.r and iris.g > iris.r,
				"final Echo: the eye texture is transparent round the eye and teal / cyan in the iris (%s)" % iris)
			_check(white.a > 0.9 and minf(white.r, minf(white.g, white.b)) > 0.7,
				"final Echo: the white shows at the outer corner (%s)" % white)
			var blush: Color = _eye_pixel(image, 13.5, -20.5)
			var below: Color = _eye_pixel(image, 13.5, -29.5)
			var outer: Color = _eye_pixel(image, 18.0, -20.5)
			var lower: Color = _eye_pixel(image, 10.0, -24.0)
			_check(blush.a > 0.2 and blush.a < 0.4 and blush.r > blush.b and blush.r > blush.g and below.a < 0.05,
				"final Echo: the blush is one soft patch under the eye, gone before the texture's edge (%s, %s)"
				% [blush, below])
			_check(outer.a > 0.13 and outer.a < blush.a and lower.a > 0.06 and lower.a < blush.a and outer.r > outer.b,
				"final Echo: the blush fades out gradually: still faintly pink towards the side and below (no small dot) (%s, %s)"
				% [outer, lower])
			var mask_texture: Texture2D = material.get_shader_parameter("glow_texture")
			_check(bool(material.get_shader_parameter("use_glow_mask")) and mask_texture != null,
				"final Echo: the eyes have their glow mask")
			if mask_texture != null:
				var mask: Image = mask_texture.get_image()
				if mask.is_compressed():
					mask.decompress()
				var lit: Color = _eye_pixel(mask, 0.0, -8.0)
				var dark: Array[float] = [_eye_pixel(mask, 0.0, 0.4).get_luminance(),
					_eye_pixel(mask, 16.0, -1.0).get_luminance(), _eye_pixel(mask, -1.6, 18.5).get_luminance()]
				_check(lit.g > 0.25 and lit.b > 0.25 and lit.r < lit.g and dark.max() < 0.06,
					"final Echo: the glow mask lights the iris (%s) and leaves the pupil, white and liner dark (%s)"
					% [lit, dark])
		_check(eyes.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "final Echo: the eyes cast no shadow")
	var mouth: MeshInstance3D = parts.get("Mouth")
	var keys := PackedStringArray()
	if mouth != null:
		var array_mesh := mouth.mesh as ArrayMesh
		for index: int in array_mesh.get_blend_shape_count():
			keys.append(String(array_mesh.get_blend_shape_name(index)))
		var mouth_material := mouth.get_surface_override_material(0) as ShaderMaterial
		_check(mouth_material != null and mouth_material.shader == CharacterModel.FACE_SHADER
			and mouth_material.get_shader_parameter("rim_energy") == null and mouth_material.next_pass == null
			and mouth.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"final Echo: the mouth wears the face shader: no rim, no outline pass, no shadow")
	_check(mouth != null and keys == PackedStringArray(["smile", "open", "sad"]),
		"final Echo: the mouth has its shape keys over the neutral smile (%s)" % ", ".join(keys))
	if mouth != null:
		var values := PackedFloat32Array()
		for index: int in keys.size():
			values.append(mouth.get_blend_shape_value(index))
		_check(values.size() == 3 and values[0] == 0.0 and values[1] == 0.0 and values[2] == 0.0,
			"final Echo: the mouth shows the neutral smile alone (expressions off: %s)" % values)
	var brows: MeshInstance3D = parts.get("Brows")
	var brow_material: ShaderMaterial = null
	if brows != null:
		brow_material = brows.get_surface_override_material(0) as ShaderMaterial
	_check(brow_material != null and brow_material.shader == CharacterModel.FACE_SHADER
		and bool(brow_material.get_shader_parameter("use_paint"))
		and brow_material.get_shader_parameter("rim_energy") == null and brow_material.next_pass == null
		and brows.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"final Echo: the brows wear the face shader with their texture: no rim, no outline pass, no shadow")
	if brow_material != null:
		var brow_image: Image = (brow_material.get_shader_parameter("paint_texture") as Texture2D).get_image()
		_check(brow_image.get_width() == 512 and brow_image.get_height() == 256 and brow_image.is_compressed(),
			"final Echo: the brow texture is 512 x 256, VRAM-compressed (%d x %d)"
			% [brow_image.get_width(), brow_image.get_height()])
	model.free()


## A pixel of the eye texture (or its glow mask) at (a, b) mm of her right eye
## (left half; a outwards, b up from the eye's centre; 60 mm per half).
func _eye_pixel(image: Image, a: float, b: float) -> Color:
	var half: float = image.get_width() / 2.0
	var x: int = clampi(int((0.5 + a / 60.0) * half), 0, int(half) - 1)
	var y: int = clampi(int((0.5 - b / 60.0) * image.get_height()), 0, image.get_height() - 1)
	return image.get_pixel(x, y)


## The hand-made final Echo's own animation (tools/blender/make_echo_idle.py):
## it plays by itself, loops seamlessly, floats her up and down, and the soft
## parts follow through further than the body itself.
func _check_final_echo_idle() -> void:
	var model := CharacterTest.ECHO_FINAL.instantiate() as CharacterModel
	# The Idle alone (no swim tree), so its AnimationPlayer can be sought.
	model.swim_animation = &""
	add_child(model)
	await get_tree().process_frame
	await get_tree().process_frame
	var skeleton: Skeleton3D = model.get_skeleton()
	var player: AnimationPlayer = model.get_animation_player()
	_check(skeleton != null and player != null, "final Echo: the model is rigged and has an AnimationPlayer")
	if skeleton == null or player == null:
		model.free()
		return
	_check(player.is_playing() and player.current_animation == "Idle",
		"final Echo: \"Idle\" plays by itself (playing \"%s\")" % player.current_animation)
	var idle: Animation = player.get_animation("Idle")
	_check(idle != null and idle.loop_mode == Animation.LOOP_LINEAR, "final Echo: \"Idle\" loops")
	if idle == null:
		model.free()
		return
	_check(idle.length > idle_min_length and idle.length < idle_max_length,
		"final Echo: \"Idle\" is %.2f s long" % idle.length)
	var watched: Array[String] = ["Root", "Head", "TailMid_6", "Lantern.L"]
	var travel: Dictionary[String, Vector3] = {}
	var low: Dictionary[String, Vector3] = {}
	var high: Dictionary[String, Vector3] = {}
	var first: Dictionary[String, Vector3] = {}
	var last: Dictionary[String, Vector3] = {}
	for step: int in idle_steps + 1:
		player.seek(idle.length * float(step) / float(idle_steps), true)
		await get_tree().process_frame
		for bone_name: String in watched:
			var bone: int = skeleton.find_bone(bone_name)
			if bone < 0:
				continue
			var at: Vector3 = skeleton.get_bone_global_pose(bone).origin
			low[bone_name] = at if not low.has(bone_name) else low[bone_name].min(at)
			high[bone_name] = at if not high.has(bone_name) else high[bone_name].max(at)
			if step == 0:
				first[bone_name] = at
			last[bone_name] = at
	for bone_name: String in watched:
		if low.has(bone_name):
			travel[bone_name] = high[bone_name] - low[bone_name]
	_check(travel.has("Root") and travel["Root"].y > idle_min_bob,
		"final Echo: she floats up and down (%.1f mm)" % (travel.get("Root", Vector3.ZERO).y * 1000.0))
	for bone_name: String in ["TailMid_6", "Lantern.L"]:
		_check(travel.has(bone_name) and travel[bone_name].length() > travel["Root"].length(),
			"final Echo: %s follows through further than the body (%.1f mm)" % [
				bone_name, travel.get(bone_name, Vector3.ZERO).length() * 1000.0])
	var seam: float = 0.0
	for bone_name: String in watched:
		if first.has(bone_name):
			seam = maxf(seam, first[bone_name].distance_to(last[bone_name]))
	_check(seam < idle_max_seam, "final Echo: the loop closes (%.3f mm between its ends)" % (seam * 1000.0))
	# The speed carries on across the seam: the change of speed over one frame
	# either side of it, against the largest anywhere in the loop.
	var frame: float = 1.0 / 24.0
	var seam_accel: float = 0.0
	var largest_accel: float = 0.0
	var seam_bones: Array[String] = ["Root", "Head", "LeftHand", "RightHand", "TailMid_6", "Lantern.L", "Skirt3_end.L"]
	var samples: int = roundi(idle.length / frame)
	var at: Dictionary[String, Array] = {}
	for step: int in samples + 2:
		player.seek(fposmod(frame * float(step - 1), idle.length), true)
		await get_tree().process_frame
		for bone_name: String in seam_bones:
			var bone: int = skeleton.find_bone(bone_name)
			if bone >= 0:
				if not at.has(bone_name):
					at[bone_name] = []
				at[bone_name].append(skeleton.get_bone_global_pose(bone).origin)
	for bone_name: String in at:
		var points: Array = at[bone_name]
		for i: int in range(1, points.size() - 1):
			var accel: float = ((points[i + 1] as Vector3) - 2.0 * (points[i] as Vector3) + (points[i - 1] as Vector3)).length()
			if i == 1:
				seam_accel = maxf(seam_accel, accel)
			else:
				largest_accel = maxf(largest_accel, accel)
	_check(seam_accel <= largest_accel * idle_seam_accel_ratio,
		"final Echo: the speed carries on across the loop's seam (change of speed there %.3f mm/f2, largest in the loop %.3f)" % [
			seam_accel * 1000.0, largest_accel * 1000.0])
	model.queue_free()
	await get_tree().process_frame


## The hand-made final Echo's swim animations (make_echo_swim.py), played by
## her tree with the preview inputs (no player): idle, start, swim, a dash,
## the Stop, swim again, a reversal, the Stop again. The watched bones are
## followed in the world (her turn and bank included) on every frame, and no
## frame may pop.
func _check_final_echo_swim() -> void:
	var model := CharacterTest.ECHO_FINAL.instantiate() as CharacterModel
	model.preview_facing = Vector3.BACK
	add_child(model)
	await get_tree().process_frame
	await get_tree().process_frame
	var tree: AnimationTree = model.get_animation_tree()
	var animations: AnimationPlayer = model.get_animation_player()
	_check(tree != null and animations != null, "final Echo swim: the model has its swim AnimationTree")
	if tree == null or animations == null:
		model.free()
		return
	var names_found: bool = animations.has_animation("Swim") and animations.has_animation("Dart") and animations.has_animation("Stop")
	_check(names_found, "final Echo swim: the model has \"Swim\", \"Dart\" and \"Stop\"")
	if not names_found:
		model.free()
		return
	_check(animations.get_animation("Swim").loop_mode == Animation.LOOP_LINEAR
		and animations.get_animation("Dart").loop_mode == Animation.LOOP_LINEAR
		and animations.get_animation("Stop").loop_mode == Animation.LOOP_NONE,
		"final Echo swim: Swim and Dart loop, Stop plays once")
	var stop_length: float = animations.get_animation("Stop").length
	var skeleton: Skeleton3D = model.get_skeleton()
	_swim_bones.clear()
	_swim_track.clear()
	for bone_name: String in swim_watched:
		_swim_bones.append(skeleton.find_bone(bone_name))
		_swim_track.append(PackedVector3Array())
	_check(not _swim_bones.has(-1), "final Echo swim: every watched bone exists (%s)" % ", ".join(swim_watched))
	if _swim_bones.has(-1):
		model.free()
		return
	_swim_yaw.clear()
	_swim_blend.clear()
	_swim_stopping.clear()
	_swim_bank.clear()
	_swim_phases.clear()
	var frame_time: float = 1.0 / float(Engine.physics_ticks_per_second)
	await _swim_record(model, "idle", 0.5)
	# Start: the blend rises without a jump and reaches the swim soon.
	model.preview_speed = model.preview_max_speed
	var start: int = _swim_blend.size()
	await _swim_record(model, "start", 1.5)
	var full_at: int = -1
	for i: int in range(start, _swim_blend.size()):
		if _swim_blend[i] >= 0.95:
			full_at = i
			break
	_check(_swim_blend[start] < 0.15, "final Echo swim: starting does not jump (blend %.3f on the first frame)" % _swim_blend[start])
	_check(full_at >= 0 and (full_at - start) * frame_time <= swim_start_max_time,
		"final Echo swim: full swim %.2f s after starting" % ((full_at - start) * frame_time if full_at >= 0 else INF))
	# The dash: Dart, held a little after it, never the Stop.
	model.preview_dash = true
	start = _swim_blend.size()
	await _swim_record(model, "dash", 0.16)
	model.preview_dash = false
	await _swim_record(model, "dart hold", 1.0)
	var top: float = 0.0
	var stopped_in_dash: bool = false
	for i: int in range(start, _swim_blend.size()):
		top = maxf(top, _swim_blend[i])
		stopped_in_dash = stopped_in_dash or _swim_stopping[i]
	_check(top >= model.dart_blend_at * 0.9, "final Echo swim: the dash darts (blend up to %.2f of %.2f)" % [top, model.dart_blend_at])
	_check(not stopped_in_dash, "final Echo swim: no Stop during the dash")
	_check(absf(_swim_blend[_swim_blend.size() - 1] - 1.0) < 0.05, "final Echo swim: back to the swim after the dash (%.2f)" % _swim_blend[_swim_blend.size() - 1])
	# Letting go: the Stop, as long as the animation, then the idle.
	model.preview_speed = 0.0
	start = _swim_blend.size()
	await _swim_record(model, "stop", stop_length + 0.6)
	_check_stop(start, stop_length, frame_time, "")
	# Swimming again, then a reversal: one side, speed-limited, with a bank.
	model.preview_speed = model.preview_max_speed
	await _swim_record(model, "swim again", 1.2)
	model.preview_facing = Vector3.FORWARD
	start = _swim_yaw.size()
	await _swim_record(model, "reverse", 0.9)
	var side: float = 0.0
	var flips: int = 0
	var largest_step: float = 0.0
	var largest_bank: float = 0.0
	for i: int in range(start, _swim_yaw.size()):
		var step: float = wrapf(_swim_yaw[i] - _swim_yaw[i - 1], -PI, PI)
		largest_step = maxf(largest_step, absf(step))
		largest_bank = maxf(largest_bank, absf(_swim_bank[i]))
		if absf(step) > 1e-4:
			if side != 0.0 and signf(step) != side:
				flips += 1
			side = signf(step)
	var end_error: float = absf(wrapf(_swim_yaw[_swim_yaw.size() - 1] - PI, -PI, PI))
	_check(flips == 0, "final Echo swim: the reversal swings round one side (%d change(s) of side)" % flips)
	_check(largest_step <= deg_to_rad(model.max_turn_speed_degrees) * frame_time * 1.05,
		"final Echo swim: no snap in the reversal (largest step %.1f deg a frame)" % rad_to_deg(largest_step))
	_check(end_error < deg_to_rad(2.0), "final Echo swim: the reversal ends facing the new way (%.2f deg off)" % rad_to_deg(end_error))
	_check(largest_bank > 1.0 and largest_bank <= model.bank_degrees + 0.01,
		"final Echo swim: she banks into the turn (%.1f deg, at most %.1f)" % [largest_bank, model.bank_degrees])
	model.preview_speed = 0.0
	start = _swim_blend.size()
	await _swim_record(model, "stop again", stop_length + 0.6)
	_check_stop(start, stop_length, frame_time, " again")
	# Pops: a frame whose acceleration spikes against the frames around it.
	var pops: PackedStringArray = []
	for b: int in _swim_bones.size():
		var points: PackedVector3Array = _swim_track[b]
		var accel: PackedFloat32Array = []
		accel.resize(points.size())
		for i: int in range(1, points.size() - 1):
			accel[i] = (points[i + 1] - 2.0 * points[i] + points[i - 1]).length()
		for i: int in range(5, points.size() - 5):
			var around: float = 0.0
			for offset: int in [-4, -3, -2, 2, 3, 4]:
				around = maxf(around, accel[i + offset])
			if accel[i] > around * pop_ratio + pop_floor:
				pops.append("%s at frame %d (%s): %.2f mm/frame2 against %.2f" % [
					swim_watched[b], i, _phase_at(i), accel[i] * 1000.0, around * 1000.0])
		if _log:
			var by_phase: PackedStringArray = []
			for p: int in _swim_phases.size():
				var first: int = maxi(int(_swim_phases[p]["start"]), 1)
				var last: int = int(_swim_phases[p + 1]["start"]) if p + 1 < _swim_phases.size() else points.size() - 1
				var largest: float = 0.0
				for i: int in range(first, mini(last, points.size() - 1)):
					largest = maxf(largest, accel[i])
				by_phase.append("%s %.2f" % [_swim_phases[p]["name"], largest * 1000.0])
			print("   accel (mm/frame2) %s: %s" % [swim_watched[b], ", ".join(by_phase)])
	for pop: String in pops:
		print("   POP ", pop)
	_check(pops.is_empty(), "final Echo swim: no bone pops in %d frames (start, swim, dash, stop, reversal, stop)" % _swim_blend.size())
	model.queue_free()
	await get_tree().process_frame


func _check_stop(start: int, stop_length: float, frame_time: float, label: String) -> void:
	var began: int = -1
	var ended: int = -1
	for i: int in range(start, _swim_stopping.size()):
		if _swim_stopping[i] and began < 0:
			began = i
		elif began >= 0 and not _swim_stopping[i] and ended < 0:
			ended = i
	_check(began >= 0 and began - start <= 1, "final Echo swim: letting go plays the Stop%s (frame %d after)" % [label, began - start])
	var frames: int = ended - began
	_check(ended > 0 and absf(frames * frame_time - stop_length) <= frame_time * 1.5,
		"final Echo swim: the Stop%s plays to its end (%.3f s of %.3f s)" % [label, frames * frame_time, stop_length])
	_check(_swim_blend[_swim_blend.size() - 1] == 0.0, "final Echo swim: the idle after the Stop%s" % label)


## Follows the model for seconds, every frame (the watched bones in the world,
## its yaw, blend, Stop and bank).
func _swim_record(model: CharacterModel, phase: String, seconds: float) -> void:
	_swim_phases.append({"name": phase, "start": _swim_blend.size()})
	var frames: int = maxi(1, roundi(seconds * Engine.physics_ticks_per_second))
	var skeleton: Skeleton3D = model.get_skeleton()
	for frame: int in frames:
		await get_tree().process_frame
		for b: int in _swim_bones.size():
			_swim_track[b].append(skeleton.global_transform * skeleton.get_bone_global_pose(_swim_bones[b]).origin)
		_swim_yaw.append(model.get_yaw())
		_swim_blend.append(model.get_swim_blend())
		_swim_stopping.append(model.is_stopping())
		_swim_bank.append(model.get_bank())


func _phase_at(frame: int) -> String:
	var found: String = ""
	for phase: Dictionary in _swim_phases:
		if int(phase["start"]) <= frame:
			found = phase["name"]
	return found


## Returns the height of the top of the head (the rig's Head bone, at rest).
func _check_character(character: String, variant: int, scene: PackedScene, speed: float) -> float:
	var label: String = "%s %s" % [character, CharacterTest.VARIANTS[variant].to_upper()]
	var model := scene.instantiate() as CharacterModel
	model.model = CharacterTest.model_of(character, variant)
	add_child(model)
	await get_tree().process_frame
	await get_tree().process_frame
	var skeleton: Skeleton3D = model.get_skeleton()
	_check(skeleton != null, "%s: has a skeleton" % label)
	if skeleton == null:
		model.free()
		return 0.0
	var missing := PackedStringArray()
	for bone: String in HUMANOID:
		if skeleton.find_bone(bone) < 0:
			missing.append(bone)
	_check(missing.is_empty(), "%s: has every humanoid bone (missing: %s)" % [label, ", ".join(missing)])

	var triangles: int = 0
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (node as MeshInstance3D).mesh
		for surface: int in mesh.get_surface_count():
			triangles += (mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	_check(triangles > 500 and triangles <= max_triangles, "%s: %d triangles (at most %d)" % [label, triangles, max_triangles])

	var materials: Array[ShaderMaterial] = model.get_materials()
	var shared: bool = not materials.is_empty()
	var glows: int = 0
	var wrong_glow := PackedStringArray()
	var body := Color.BLACK
	for material: ShaderMaterial in materials:
		shared = shared and material.shader == CharacterModel.BODY_SHADER and material.next_pass != null
		var energy: float = material.get_shader_parameter("glow_energy") if material.get_shader_parameter("glow_energy") != null else 0.0
		if energy > 0.0:
			glows += 1
			var glow: Color = material.get_shader_parameter("glow_color")
			# The Echo: cyan / white (blue at least as strong as red). The
			# Guardian: warm (red clearly stronger than blue).
			if (character == "echo" and glow.b < glow.r) or (character == "guardian" and glow.r <= glow.b):
				wrong_glow.append(material.resource_name)
		elif material.resource_name.ends_with("_body") or material.resource_name.ends_with("_cloak"):
			body = material.get_shader_parameter("body_color")
	_check(shared, "%s: every surface wears the shared character shader and the outline through rock" % label)
	_check(glows >= 2, "%s: has glowing parts (%d)" % [label, glows])
	if character == "echo":
		_check(wrong_glow.is_empty(), "%s: glows only in cyan / white, no gold (%s)" % [label, ", ".join(wrong_glow)])
		_check(body.get_luminance() > 0.4, "%s: the body is pale (%.2f)" % [label, body.get_luminance()])
	else:
		_check(wrong_glow.is_empty(), "%s: glows only in amber / gold (%s)" % [label, ", ".join(wrong_glow)])
		_check(body.get_luminance() < 0.25, "%s: the cloak is dark (%.2f)" % [label, body.get_luminance()])
		_check(skeleton.find_bone("Sword") >= 0, "%s: carries the sword on its own bone" % label)

	# The pose: arms down. The rest (T-pose): feet flat on the floor.
	var hand: float = skeleton.get_bone_global_pose(skeleton.find_bone("LeftHand")).origin.y
	var shoulder: float = skeleton.get_bone_global_pose(skeleton.find_bone("LeftUpperArm")).origin.y
	_check(hand < shoulder - 0.15 * shoulder, "%s: the arms hang down in the pose (hand %.2f, shoulder %.2f)" % [label, hand, shoulder])
	var hip: Vector3 = skeleton.get_bone_global_rest(skeleton.find_bone("LeftUpperLeg")).origin
	var knee: Vector3 = skeleton.get_bone_global_rest(skeleton.find_bone("LeftLowerLeg")).origin
	var ankle: Vector3 = skeleton.get_bone_global_rest(skeleton.find_bone("LeftFoot")).origin
	var toes: Vector3 = skeleton.get_bone_global_rest(skeleton.find_bone("LeftToes")).origin
	var leg: float = hip.y - ankle.y
	# A human leg: the ankle sits just above the floor (no raised heel as on a
	# hoof or a toe-walker), the foot lies forward of it on the floor, and the
	# knee is on the straight line from hip to ankle (it does not bend back).
	_check(ankle.y < leg * 0.2 and toes.y <= ankle.y and toes.z > ankle.z + leg * 0.08,
		"%s: flat human feet (ankle %.2f high on a %.2f leg, toes %.2f ahead)" % [label, ankle.y, leg, toes.z - ankle.z])
	_check(knee.z > lerpf(hip.z, ankle.z, 0.5) - leg * 0.03 and absf(knee.y - lerpf(hip.y, ankle.y, 0.5)) < leg * 0.15,
		"%s: straight human legs (the knee does not bend backwards)" % label)

	# The chains.
	var chains: PackedStringArray = model.get_chain_names()
	var expected: Array[String] = ["AntennaL", "AntennaR", "Tail"]
	if character == "guardian":
		expected = ["CloakL", "CloakFL", "CloakFR", "CloakR", "CloakBR", "CloakBL"]
		if variant == CharacterTest.FINAL:
			expected = ["ScarfL", "ScarfR", "Cloak1", "Cloak2", "Cloak3"]
	var absent := PackedStringArray()
	for chain: String in expected:
		if not chains.has(chain):
			absent.append(chain)
	_check(absent.is_empty(), "%s: has its swaying chains (missing: %s; has %d)" % [label, ", ".join(absent), chains.size()])
	_watched = model
	skeleton.skeleton_updated.connect(_read_ends)
	await get_tree().process_frame
	await get_tree().process_frame
	var modelled: Dictionary[String, Vector3] = {}
	var roots: Dictionary[String, Vector3] = {}
	for chain: String in chains:
		modelled[chain] = skeleton.get_bone_global_pose(skeleton.find_bone(chain + "_end")).origin
		roots[chain] = skeleton.get_bone_global_pose(skeleton.find_bone(chain + "_1")).origin
	# At rest: every chain drifts, none swings far.
	var rest: Dictionary[String, Vector2] = await _watch(chains, modelled, roots, rest_time + settle_time, Vector3.ZERO, settle_time)
	var still := PackedStringArray()
	var wild := PackedStringArray()
	for chain: String in chains:
		if rest[chain].x < 0.3:
			still.append("%s %.1f" % [chain, rest[chain].x])
		if rest[chain].y > max_rest_swing:
			wild.append("%s %.0f" % [chain, rest[chain].y])
	_check(still.is_empty(), "%s: every chain drifts at rest (too still, degrees: %s)" % [label, ", ".join(still)])
	_check(wild.is_empty(), "%s: no chain swings far at rest (degrees: %s)" % [label, ", ".join(wild)])
	# Moving sideways at full speed: the chains trail, the cloak keeps its shape.
	var moving: Dictionary[String, Vector2] = await _watch(chains, modelled, roots, move_time, Vector3(speed, 0.0, 0.0))
	var stiff := PackedStringArray()
	var streaming := PackedStringArray()
	for chain: String in chains:
		if moving[chain].y < rest[chain].y + 1.0:
			stiff.append("%s %.1f" % [chain, moving[chain].y])
		if moving[chain].y > (max_cloak_trail if chain.begins_with("Cloak") else max_chain_trail):
			streaming.append("%s %.0f" % [chain, moving[chain].y])
	_check(stiff.is_empty(), "%s: every chain trails when the character moves (degrees: %s)" % [label, ", ".join(stiff)])
	_check(streaming.is_empty(), "%s: no chain streams out flat at full speed (degrees: %s)" % [label, ", ".join(streaming)])
	# Standing again: back near the modelled shape.
	var settled: Dictionary[String, Vector2] = await _watch(chains, modelled, roots, settle_time + 1.0, Vector3.ZERO, settle_time)
	var off := PackedStringArray()
	for chain: String in chains:
		if settled[chain].y > max_rest_swing:
			off.append("%s %.0f" % [chain, settled[chain].y])
	_check(off.is_empty(), "%s: the chains settle again after moving (degrees: %s)" % [label, ", ".join(off)])
	if _log:
		for chain: String in chains:
			print("  %s %-10s rest: drift %.1f, swing %.1f   moving: swing %.1f   settled: %.1f (degrees)" % [label, chain,
				rest[chain].x, rest[chain].y, moving[chain].y, settled[chain].y])

	await _check_moves(label, character, model, skeleton, speed)
	var head: float = skeleton.get_bone_global_rest(skeleton.find_bone("Head")).origin.y
	_watched = null
	model.free()
	return head


## The basic animations: the legs move with the distance travelled; the Echo
## raises her arms in the pulse pose and lowers them again; the Guardian holds
## his sword at an angle and the blade follows a swing.
func _check_moves(label: String, character: String, model: CharacterModel, skeleton: Skeleton3D, speed: float) -> void:
	var foot: int = skeleton.find_bone("LeftFoot")
	var low: float = INF
	var high: float = -INF
	model.preview_speed = speed
	for i: int in 60:
		await get_tree().process_frame
		var z: float = skeleton.get_bone_global_pose(foot).origin.z
		low = minf(low, z)
		high = maxf(high, z)
	model.preview_speed = 0.0
	_check(high - low > 0.05, "%s: the legs move while it travels (the foot swings %.2f)" % [label, high - low])
	await get_tree().create_timer(0.6).timeout
	if character == "echo":
		var hand: int = skeleton.find_bone("LeftHand")
		var shoulder: float = skeleton.get_bone_global_pose(skeleton.find_bone("LeftUpperArm")).origin.y
		model.flare()
		await get_tree().create_timer(0.1).timeout
		var raised: float = skeleton.get_bone_global_pose(hand).origin.y
		await get_tree().create_timer(1.0).timeout
		var lowered: float = skeleton.get_bone_global_pose(hand).origin.y
		_check(raised > shoulder and lowered < shoulder - 0.1, "%s: the pulse pose raises the arms, then they come down (%.2f, then %.2f; shoulder %.2f)" % [
			label, raised, lowered, shoulder])
	else:
		var sword: int = skeleton.find_bone("Sword")
		var rest: Vector3 = skeleton.get_bone_global_pose(sword).basis.y.normalized()
		_check(rest.y < -0.1 and rest.y > -0.8, "%s: the sword is held at an angle, not hanging straight down (%.2f)" % [label, rest.y])
		var slash := Vector3(0.5, 0.0, 0.85).normalized()
		model.preview_swing = slash
		await get_tree().create_timer(0.3).timeout
		var blade: Vector3 = skeleton.get_bone_global_pose(sword).basis.y.normalized()
		model.preview_swing = Vector3.ZERO
		_check(blade.dot(slash) > 0.95, "%s: the blade follows the swing (%.2f)" % [label, blade.dot(slash)])
		await get_tree().create_timer(0.6).timeout
		var back: Vector3 = skeleton.get_bone_global_pose(sword).basis.y.normalized()
		_check(back.dot(rest) > 0.98, "%s: the sword returns to its hold after the swing" % label)


## Watches the chains' ends for some seconds while the model moves at
## velocity (skip: seconds ignored at the start). Per chain: x = how far the
## end wandered (degrees, seen from the chain's root), y = its largest angle
## from the modelled place.
func _watch(chains: PackedStringArray, modelled: Dictionary[String, Vector3], roots: Dictionary[String, Vector3], seconds: float,
		velocity: Vector3, skip: float = 0.0) -> Dictionary[String, Vector2]:
	var low: Dictionary[String, float] = {}
	var high: Dictionary[String, float] = {}
	var first: Dictionary[String, Vector3] = {}
	var wander: Dictionary[String, float] = {}
	var left: float = seconds
	while left > 0.0:
		await get_tree().process_frame
		var delta: float = get_process_delta_time()
		left -= delta
		_watched.position += velocity * delta
		if seconds - left < skip:
			continue
		for chain: String in chains:
			if not _ends.has(chain):
				continue
			var now: Vector3 = _ends[chain] - roots[chain]
			var angle: float = rad_to_deg(now.angle_to(modelled[chain] - roots[chain]))
			high[chain] = maxf(high.get(chain, 0.0), angle)
			if not first.has(chain):
				first[chain] = now
			wander[chain] = maxf(wander.get(chain, 0.0), rad_to_deg(now.angle_to(first[chain])))
	var result: Dictionary[String, Vector2] = {}
	for chain: String in chains:
		result[chain] = Vector2(wander.get(chain, 0.0), high.get(chain, 0.0))
	return result


func _read_ends() -> void:
	if _watched == null:
		return
	var skeleton: Skeleton3D = _watched.get_skeleton()
	for chain: String in _watched.get_chain_names():
		_ends[chain] = skeleton.get_bone_global_pose(skeleton.find_bone(chain + "_end")).origin


func _check(passed: bool, text: String) -> void:
	_checks += 1
	if not passed:
		_failed += 1
	print("%s  %s" % ["ok  " if passed else "FAIL", text])
