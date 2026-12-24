extends Node
## Headless checks of the Echo's final model in the game (her "Body" in
## scenes/echo.tscn), run as a scene (needs the Game autoload):
## godot --headless --path . --fixed-fps 60 res://tools/test_echo_model.tscn
## 1. The scenes: the Echo wears the final model (one CharacterModel, the
##    approved settings, tied to her Player), the Guardian keeps his capsule;
##    collision shapes, layers and gameplay values are those of before; one
##    AnimationTree, one PlayerLight + one FaceLight, the pulse signal
##    connected once.
## 2. Real input (the p1_ move actions): she swims (Swim blend), lets go (the
##    Stop, then the Idle), reverses (no snap, one side), never darts without a
##    burst, follows her Player, and no watched bone pops. Pulse flare, hurt,
##    downed and revive change the materials and put them back exactly.
## 3. The real game.tscn: restarts and down / revive leave one model, one
##    tree, two lights and one connection, and the model follows her Player
##    after the teleport of a restart.

const ECHO_SCENE: PackedScene = preload("res://scenes/echo.tscn")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/guardian.tscn")
const ECHO_GLB: String = "res://assets/models/characters/final/echo.glb"
const WATCHED: Array[String] = ["Head", "LeftHand", "RightHand", "LeftFoot", "RightFoot", "Hips"]
const POP_RATIO: float = 3.0
const POP_FLOOR: float = 0.0006

var _failures: int = 0
var _checks: int = 0
var _world: Node3D
var _echo: Player
var _guardian: Player
var _model: CharacterModel
var _track: Array[PackedVector3Array] = []
var _bones: PackedInt32Array = []
var _blend: PackedFloat32Array = []
var _stopping: Array[bool] = []
var _yaw: PackedFloat32Array = []


## Runs after every other node in the frame: how far the model is from the
## Player's interpolated transform (the place the renderer draws the Player).
class EndOfFrame extends Node:
	var model: CharacterModel
	var player: Player
	var largest: float = 0.0

	func _ready() -> void:
		process_priority = 100000

	func _process(_delta: float) -> void:
		if model and player:
			var drawn: Vector3 = player.get_global_transform_interpolated().origin
			largest = maxf(largest, Vector2(model.global_position.x, model.global_position.z).distance_to(Vector2(drawn.x, drawn.z)))


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	print("TEST ECHO MODEL")
	await _check_scenes()
	await _check_motion()
	await _check_effects()
	await _check_skin()
	await _check_game_reloads()
	print("RESULT: %d checks, %d failed" % [_checks, _failures])
	print("RESULT: %s" % ("ECHO MODEL OK" if _failures == 0 else "ECHO MODEL FAILED"))
	get_tree().quit(1 if _failures > 0 else 0)


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if condition:
		print("  ok   ", label)
	else:
		_failures += 1
		print("  FAIL ", label)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


# --- 1. Scenes ----------------------------------------------------------------

func _check_scenes() -> void:
	print(" scenes")
	_world = Node3D.new()
	add_child(_world)
	_echo = ECHO_SCENE.instantiate() as Player
	_guardian = GUARDIAN_SCENE.instantiate() as Player
	_world.add_child(_echo)
	_world.add_child(_guardian)
	_echo.global_position = Vector3(0.0, 0.0, 0.0)
	_guardian.global_position = Vector3(3.0, 0.0, 0.0)
	await _frames(3)
	_model = _echo.get_node_or_null("Body") as CharacterModel
	_check(_model != null, "the Echo's Body is a CharacterModel")
	if _model == null:
		return
	_check(_model.model != null and _model.model.resource_path == ECHO_GLB, "it shows the final Echo (%s)" % ECHO_GLB)
	_check(_model.player == _echo and _model.top_level, "it is tied to her Player (and follows it as top level)")
	_check(is_equal_approx(_model.model_scale, 1.3), "model_scale 1.30 (%.2f)" % _model.model_scale)
	_check(_model.model_layers == 1024, "model_layers = layer 11 (%d)" % _model.model_layers)
	_check(_model.idle_animation == &"Idle" and _model.swim_animation == &"Swim" and _model.dart_animation == &"Dart"
		and _model.stop_animation == &"Stop" and _model.smooth_turning, "Idle / Swim / Dart / Stop and smooth turning")
	_check(_model.get_index() == 1, "the Body stays the player's second child (index %d)" % _model.get_index())
	var holder := _model.get_node("Model") as Node3D
	var scale: float = holder.transform.basis.get_scale().y
	var total: float = scale * _model.global_transform.basis.get_scale().y
	_check(is_equal_approx(total, 1.3), "the scale is applied once (drawn at %.3f)" % total)
	_check(_echo.transform.basis.get_scale().is_equal_approx(Vector3.ONE), "the physics body is not scaled")
	var models: int = 0
	var capsules: int = 0
	var bad_layers: int = 0
	for node: Node in _echo.find_children("*", "", true, false):
		if node is CharacterModel:
			models += 1
		if node is CapsuleBody:
			capsules += 1
		if node is MeshInstance3D and _model.is_ancestor_of(node) and (node as MeshInstance3D).layers != 1024:
			bad_layers += 1
	_check(models == 1, "exactly one CharacterModel in the Echo (%d)" % models)
	_check(capsules == 0, "no capsule left in the Echo (%d)" % capsules)
	_check(bad_layers == 0, "every model mesh on layer 11 only (%d not)" % bad_layers)
	_check(_guardian.get_node_or_null("Body") is CapsuleBody, "the Guardian's Body is still a CapsuleBody")
	_check((_guardian.get_node("Body") as Node).get_index() == 1, "the Guardian's Body stays his second child")
	var guardian_models: int = 0
	for node: Node in _guardian.find_children("*", "", true, false):
		if node is CharacterModel:
			guardian_models += 1
	_check(guardian_models == 0, "the Guardian wears no model")
	var guardian_body := _guardian.get_node("Body") as CapsuleBody
	_check(guardian_body.color == Color(1, 0.75, 0.25, 1) and is_equal_approx(guardian_body.rim_energy, 1.1),
		"the Guardian's capsule keeps its colour and rim")
	# Collision and gameplay values (those of before the model).
	_check_shape(_echo, 0.28, 1.0, 0.5, "Echo")
	_check_shape(_guardian, 0.32, 1.6, 0.8, "Guardian")
	_check(_echo.collision_layer == 2 and _echo.collision_mask == 1, "Echo collision layer 2, mask 1")
	_check(is_equal_approx(_echo.max_speed, 5.2) and is_equal_approx(_echo.acceleration, 18.0)
		and is_equal_approx(_echo.drag, 2.5) and is_equal_approx(_echo.glide_drag, 1.2),
		"Echo movement values unchanged (5.2 / 18 / 2.5 / 1.2)")
	_check(is_equal_approx(_echo.body_radius, 0.28) and is_equal_approx(_echo.body_height, 1.0)
		and is_equal_approx(_echo.light_reveal_radius, 2.3), "Echo body size and light reveal radius unchanged")
	_check(is_equal_approx(_guardian.max_speed, 4.6) and is_equal_approx(_guardian.acceleration, 12.0),
		"Guardian movement values unchanged")
	# One tree, one animation player, the lights, the signal.
	var trees: int = _model.find_children("*", "AnimationTree", true, false).size()
	var players: int = _model.find_children("*", "AnimationPlayer", true, false).size()
	_check(trees == 1 and _model.get_animation_tree() != null and _model.get_animation_tree().active,
		"one active AnimationTree (%d)" % trees)
	_check(players == 1, "one AnimationPlayer (%d)" % players)
	var lights: Array[Node] = _echo.find_children("*", "Light3D", true, false)
	var face_lights: int = 0
	var player_lights: int = 0
	for light: Node in lights:
		if light is FaceLight:
			face_lights += 1
		elif light is PlayerLight:
			player_lights += 1
	_check(lights.size() == 2 and face_lights == 1 and player_lights == 1,
		"one PlayerLight and one FaceLight, no other light (%d lights)" % lights.size())
	var face := _echo.get_node("FaceLight") as FaceLight
	_check(face.light_cull_mask == 1024 and not face.shadow_enabled, "the FaceLight lights only layer 11, no shadow")
	_check((_echo.light.light_cull_mask & 1024) == 0, "the PlayerLight leaves layer 11 out")
	_check(_connections_to_model() == 1, "the pulse signal is connected to the model once")


func _check_shape(player: Player, radius: float, height: float, y: float, label: String) -> void:
	var shape_node := player.get_node("CollisionShape3D") as CollisionShape3D
	var capsule := shape_node.shape as CapsuleShape3D
	_check(capsule != null and is_equal_approx(capsule.radius, radius) and is_equal_approx(capsule.height, height)
		and is_equal_approx(shape_node.position.y, y) and shape_node.transform.basis.is_equal_approx(Basis.IDENTITY),
		"%s collision capsule unchanged (r %.2f, h %.2f, y %.2f)" % [label, radius, height, y])


func _connections_to_model() -> int:
	var count: int = 0
	for connection: Dictionary in _echo.pulse_emitted.get_connections():
		if (connection["callable"] as Callable).get_object() == _model:
			count += 1
	return count


# --- 2. Motion ----------------------------------------------------------------

func _check_motion() -> void:
	print(" motion (real input)")
	if _model == null:
		return
	_guardian.global_position = Vector3(3.0, 0.0, 6.0)
	for bone_name: String in WATCHED:
		var bone: int = _model.get_skeleton().find_bone(bone_name)
		if bone >= 0:
			_bones.append(bone)
			_track.append(PackedVector3Array())
	_check(_bones.size() == WATCHED.size(), "the watched bones exist (%d of %d)" % [_bones.size(), WATCHED.size()])
	var watch := EndOfFrame.new()
	watch.model = _model
	watch.player = _echo
	add_child(watch)
	await _record(30)
	_check(_model.get_swim_blend() == 0.0 and not _model.is_stopping(), "standing still: the Idle")
	# Swim right.
	Input.action_press("p1_move_right")
	await _record(60)
	_check(_model.get_swim_blend() > 0.9 and _model.get_swim_blend() <= 1.0001,
		"swimming: the Swim (blend %.2f)" % _model.get_swim_blend())
	var facing_yaw: float = atan2(_echo.facing.x, _echo.facing.z)
	_check(absf(wrapf(_model.get_yaw() - facing_yaw, -PI, PI)) < deg_to_rad(2.0), "she faces where she swims")
	_check(watch.largest < 0.001, "the model is drawn exactly where her Player is drawn (at most %.4f apart)" % watch.largest)
	var top: float = 0.0
	for value: float in _blend:
		top = maxf(top, value)
	_check(top <= 1.0001, "no Dart without a burst (blend at most %.3f)" % top)
	# Let go: the Stop, then the Idle.
	Input.action_release("p1_move_right")
	var start: int = _stopping.size()
	await _record(int((_model._stop_length + 0.5) * 60.0))
	var began: int = _stopping.find(true, start)
	_check(began >= 0 and began - start <= 2, "letting go plays the Stop (frame %d)" % (began - start))
	_check(not _model.is_stopping() and _model.get_swim_blend() == 0.0, "after the Stop: the Idle")
	# Reversal: right, then left at once.
	Input.action_press("p1_move_right")
	await _record(50)
	Input.action_release("p1_move_right")
	Input.action_press("p1_move_left")
	start = _yaw.size()
	await _record(50)
	var largest: float = 0.0
	var changes: int = 0
	var side: float = 0.0
	for i: int in range(start + 1, _yaw.size()):
		var step: float = wrapf(_yaw[i] - _yaw[i - 1], -PI, PI)
		largest = maxf(largest, absf(step))
		if absf(step) > 0.002:
			if side != 0.0 and signf(step) != side:
				changes += 1
			side = signf(step)
	_check(largest <= deg_to_rad(_model.max_turn_speed_degrees) / 60.0 * 1.05,
		"the reversal never snaps (largest step %.1f deg a frame)" % rad_to_deg(largest))
	_check(changes == 0, "the reversal swings round one side (%d changes)" % changes)
	var low: float = INF
	for i: int in range(start, _blend.size()):
		low = minf(low, _blend[i])
	_check(low >= 0.3, "she keeps swimming through the reversal (blend at least %.2f)" % low)
	Input.action_release("p1_move_left")
	# Start / stop again and again.
	for cycle: int in 3:
		Input.action_press("p1_move_up")
		await _record(20)
		Input.action_release("p1_move_up")
		await _record(20)
	await _record(60)
	_check(_pops().is_empty(), "no watched bone pops in %d frames (%s)" % [_blend.size(), "; ".join(_pops())])


func _record(frames: int) -> void:
	for i: int in frames:
		await get_tree().process_frame
		var skeleton: Skeleton3D = _model.get_skeleton()
		for b: int in _bones.size():
			_track[b].append(skeleton.global_transform * skeleton.get_bone_global_pose(_bones[b]).origin - _model.global_position)
		_blend.append(_model.get_swim_blend())
		_stopping.append(_model.is_stopping())
		_yaw.append(_model.get_yaw())


func _pops() -> PackedStringArray:
	var pops: PackedStringArray = []
	for b: int in _track.size():
		var points: PackedVector3Array = _track[b]
		var accel: PackedFloat32Array = []
		accel.resize(points.size())
		for i: int in range(1, points.size() - 1):
			accel[i] = (points[i + 1] - 2.0 * points[i] + points[i - 1]).length()
		for i: int in range(5, points.size() - 5):
			var around: float = 0.0
			for offset: int in [-4, -3, -2, 2, 3, 4]:
				around = maxf(around, accel[i + offset])
			if accel[i] > around * POP_RATIO + POP_FLOOR:
				pops.append("%s f%d %.2f vs %.2f mm/f2" % [WATCHED[b], i, accel[i] * 1000.0, around * 1000.0])
	return pops


# --- Effects ------------------------------------------------------------------

func _check_effects() -> void:
	print(" effects")
	if _model == null:
		return
	await _frames(10)
	var rest: Array[Array] = _params()
	var glow_index: int = -1
	for i: int in rest.size():
		if rest[i][0] != null and float(rest[i][0]) > 0.0:
			glow_index = i
			break
	_check(glow_index >= 0, "the model has glowing surfaces")
	# Pulse flare.
	_echo.pulse_emitted.emit(_echo.global_position)
	await _frames(2)
	_check(float(_params()[glow_index][0]) > float(rest[glow_index][0]) * 1.5, "the pulse flares the glow")
	await get_tree().create_timer(_model.pulse_flare_time + 0.2).timeout
	_check(_same(_params(), rest), "after the flare every material is back at rest")
	# Hurt (not downing).
	_echo.health.take_hit(_echo.global_position + Vector3(0.8, 0.0, 0.0))
	await get_tree().process_frame
	await get_tree().process_frame
	_check(_model.get_hurt_amount() > 0.5 and _flash_everywhere(), "a hit flashes every part of her body")
	await _frames(20)
	_check(_model.visible and _same(_params(), rest), "a hit leaves the model and its materials as they were")
	# Pulse, then a hit at once.
	_echo.health._invulnerable_left = 0.0
	_echo.pulse_emitted.emit(_echo.global_position)
	await _frames(2)
	_echo.health.take_hit(_echo.global_position + Vector3(0.0, 0.0, 0.8))
	await get_tree().create_timer(_model.pulse_flare_time + 0.3).timeout
	_check(_same(_params(), rest), "pulse + hit: the materials come back to rest")
	# Hit after hit: the flash starts again, it never adds up.
	var strongest: float = 0.0
	for i: int in 12:
		_echo.health._invulnerable_left = 0.0
		_echo.health.refill()
		_echo.health.take_hit(_echo.global_position + Vector3(0.0, 0.0, 0.8 if i % 2 == 0 else -0.8))
		for frame: int in 2:
			await get_tree().process_frame
			strongest = maxf(strongest, _model.get_hurt_amount())
	_check(strongest <= _model.hurt_flash.strength + 0.0001, "twelve hits in a row: the flash never adds up (%.2f)" % strongest)
	await get_tree().create_timer(0.4).timeout
	_check(_same(_params(), rest), "and the materials are back at rest")
	# Downed in the middle of a flash.
	_echo.health._invulnerable_left = 0.0
	_echo.health.take_hit(_echo.global_position + Vector3(0.8, 0.0, 0.0))
	await get_tree().process_frame
	# Downed: dims and tilts; revived: back exactly.
	Input.action_press("p1_move_down")
	await _frames(20)
	_echo.health.down(PlayerHealth.Cause.CREATURE)
	await get_tree().create_timer(0.6).timeout
	Input.action_release("p1_move_down")
	var dimmed: float = float(_params()[glow_index][0])
	_check(is_equal_approx(dimmed, float(rest[glow_index][0]) * _model.downed_glow_share), "downed: the glow dims to its share")
	var tilt: float = rad_to_deg((_model.get_node("Model") as Node3D).transform.basis.orthonormalized().get_euler().x)
	_check(absf(tilt - _model.downed_tilt_degrees) < 1.0, "downed: tilted %.1f deg" % tilt)
	_check(not _model.is_stopping(), "downed: no Stop plays")
	var middle: Vector3 = (_bone_world("Head") + (_bone_world("LeftFoot") + _bone_world("RightFoot")) * 0.5) * 0.5
	var off: float = Vector2(middle.x, middle.z).distance_to(Vector2(_echo.global_position.x, _echo.global_position.z))
	_check(off < 0.2, "downed: the middle of her body lies over her position, the revive ring (%.3f off)" % off)
	var lowest: float = INF
	var highest: float = -INF
	for frame: int in 370:
		await get_tree().process_frame
		var bottom: float = _lowest_bone()
		lowest = minf(lowest, bottom)
		highest = maxf(highest, bottom)
	_check(lowest >= 0.0 and highest <= 0.05, "downed: over a whole Idle nothing goes under the floor or floats (%.3f to %.3f)" % [lowest, highest])
	_echo.pulse_emitted.emit(_echo.global_position)
	_echo.health.revive()
	await get_tree().create_timer(maxf(0.5, _model.pulse_flare_time) + 0.2).timeout
	_check(_same(_params(), rest), "revived (with a pulse on the way): the materials are back at rest")
	var height: float = (_model.get_node("Model") as Node3D).position.y
	_check(absf(height - _model.hover_height) < 0.005, "revived: back at the hover height (%.3f)" % height)
	_check(absf(_model.get_downed_shift()) < 0.001, "revived: the downed shift is gone (%.4f)" % _model.get_downed_shift())
	Input.action_press("p1_move_right")
	await _frames(40)
	Input.action_release("p1_move_right")
	_check(_model.get_swim_blend() > 0.8, "revived: she swims at once (blend %.2f)" % _model.get_swim_blend())


# --- The soft skin -------------------------------------------------------------

func _check_skin() -> void:
	print(" soft skin")
	if _model == null:
		return
	var chosen: CharacterSkinStyle = _model.skin_style
	_check(chosen != null and chosen.resource_path == "res://vfx/echo_skin_balanced_fuzz.tres", "the game wears the locked skin, Balanced + fine fuzz")
	var fallback := load("res://vfx/echo_skin_balanced.tres") as CharacterSkinStyle
	_check(chosen != null and chosen.strand_light > 0.0 and chosen.outline > 0.0 and chosen.strand_gain == 0.0, "it has the rim fix and the fine fuzz")
	_check(fallback != null and fallback.strand_light == 0.0 and fallback.outline == 0.0, "the Balanced fallback is untouched: no strands, no outline")
	var skin: Array[ShaderMaterial] = _model.get_skin_materials()
	_check(skin.size() == 1 and skin[0].resource_name == "Body", "one skin surface: the bare body")
	if skin.size() != 1:
		return
	var others: Array = _other_values(skin)
	var before: Array[Array] = _params()
	_check_rest_table(skin[0])
	for name_of: String in ["subtle", "balanced", "rich", "balanced_rim", "balanced_fuzz", "balanced_fuzz_plus"]:
		var style := load("res://vfx/echo_skin_%s.tres" % name_of) as CharacterSkinStyle
		_check(style != null, "%s: loads" % name_of)
		if style == null:
			continue
		_model.set_skin_style(style)
		await _frames(3)
		_check(skin[0].shader == CharacterModel.SKIN_SHADER and is_equal_approx(float(skin[0].get_shader_parameter("skin_fuzz")), style.fuzz)
			and is_equal_approx(float(skin[0].get_shader_parameter("skin_strand_light")), style.strand_light)
			and is_equal_approx(float(skin[0].get_shader_parameter("skin_outline")), style.outline),
			"%s: worn by the skin" % name_of)
		_check(_other_values(skin) == others, "%s: eyes, mouth, brows, crystal, petals and tips are untouched" % name_of)
		_check(_same(_params(), before), "%s: rim, edge light and glow are as they were" % name_of)
		# The hurt flash and the downed dimming reach it, and leave it.
		_echo.health.hit_taken.emit()
		await _frames(2)
		_check(_flash_everywhere(), "%s: the hurt flash covers the whole body" % name_of)
		await get_tree().create_timer(0.4).timeout
		_echo.health.down(PlayerHealth.Cause.CREATURE)
		await _frames(40)
		_check(is_equal_approx(float(skin[0].get_shader_parameter("rim_energy")), _model.rim_energy * _model.downed_glow_share),
			"%s: downed dims it" % name_of)
		_echo.health.revive()
		await _frames(40)
		_check(_same(_params(), before), "%s: back at rest after a hit, down and revive" % name_of)
	# The quiet places stay on the face while she swims: the middle of each eye
	# and of the mouth, moved by their own skinning, comes back to its place.
	# Read at every final pose, the one the skin is drawn with (connected after
	# the model, so it has answered already; a headless run never draws).
	var skeleton: Skeleton3D = _model.get_skeleton()
	var head: int = skeleton.find_bone(_model.skin_head_bone)
	var eyes: MeshInstance3D = _model.find_child("Eyes", true, false)
	var mouth: MeshInstance3D = _model.find_child("Mouth", true, false)
	var parts: Array[MeshInstance3D] = [eyes, eyes, mouth]
	var points: Array[Vector3] = [_middle(eyes, -1.0), _middle(eyes, 1.0), _middle(mouth, 0.0)]
	var on_place: bool = true
	for i: int in 3:
		var place: Vector4 = _model.skin_quiet_places[i]
		on_place = on_place and points[i].distance_to(Vector3(place.x, place.y, place.z)) < place.w
	_check(on_place, "the quiet places lie on the two eyes and the mouth")
	var off: Array[float] = []
	var measure: Callable = func() -> void:
		var to_rest: Transform3D = skin[0].get_shader_parameter("skin_head_to_rest")
		for i: int in 3:
			var drawn: Vector3 = skeleton.get_bone_global_pose(head) * _head_bind(parts[i]) * points[i]
			off.append((to_rest * drawn).distance_to(points[i]))
	skeleton.skeleton_updated.connect(measure)
	Input.action_press("p1_move_right")
	await _frames(30)
	Input.action_release("p1_move_right")
	skeleton.skeleton_updated.disconnect(measure)
	_check(off.size() >= 75 and off.max() < 0.0001,
		"and stay there while she swims (%d readings, at most %.3f mm off)" % [off.size(), off.max() * 1000.0 if not off.is_empty() else -1.0])
	_model.set_skin_style(null)
	_check(skin[0].shader == CharacterModel.BODY_SHADER, "the fallback: the plain body shader, as before the soft skin")
	_model.set_skin_style(chosen)
	_check(skin[0].shader == CharacterModel.SKIN_SHADER, "and back to the chosen skin")
	await get_tree().create_timer(1.0).timeout


## The table the strands are fixed to the skin with: every vertex of the mesh
## at its place at rest, its shares of the flows adding up to one.
func _check_rest_table(skin: ShaderMaterial) -> void:
	var part: MeshInstance3D = _model.find_child("Cube", true, false)
	var vertices: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var table: Image = (skin.get_shader_parameter("skin_rest") as Texture2D).get_image()
	var wide: int = table.get_width()
	var off: float = 0.0
	var share_off: float = 0.0
	for vertex: int in vertices.size():
		var place: Color = table.get_pixel(vertex * 2 % wide, vertex * 2 / wide)
		var flow: Color = table.get_pixel((vertex * 2 + 1) % wide, (vertex * 2 + 1) / wide)
		off = maxf(off, Vector3(place.r, place.g, place.b).distance_to(vertices[vertex]))
		share_off = maxf(share_off, absf(flow.r + flow.g + flow.b + flow.a - 1.0))
	_check(off < 0.000001, "the strands' table holds every vertex at rest (%d)" % vertices.size())
	_check(share_off < 0.01, "and its shares of the fur's directions add up to one (at most %.4f off)" % share_off)


## The middle of a face mesh at rest (side: -1 / 1 = only that half of it).
func _middle(part: MeshInstance3D, side: float) -> Vector3:
	var vertices: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var centre: float = part.mesh.get_aabb().get_center().x
	var low := Vector3.INF
	var high := -Vector3.INF
	for vertex: Vector3 in vertices:
		if side == 0.0 or (vertex.x - centre) * side > 0.0:
			low = low.min(vertex)
			high = high.max(vertex)
	return (low + high) * 0.5


func _head_bind(part: MeshInstance3D) -> Transform3D:
	for bind: int in part.skin.get_bind_count():
		if part.skin.get_bind_name(bind) == StringName(_model.skin_head_bone):
			return part.skin.get_bind_pose(bind)
	return Transform3D.IDENTITY


## Shader and every value of the surfaces that are not skin.
func _other_values(skin: Array[ShaderMaterial]) -> Array:
	var values: Array = []
	for material: ShaderMaterial in _model.get_materials():
		if material in skin:
			continue
		values.append(material.shader)
		for uniform: Dictionary in material.shader.get_shader_uniform_list():
			values.append(material.get_shader_parameter(uniform["name"]))
	return values


func _flash_everywhere() -> bool:
	for material: ShaderMaterial in _model.get_materials():
		if float(material.get_shader_parameter("flash_amount")) <= 0.5:
			return false
	return true


## Height of her lowest bone (feet, tails, fingers...) above the floor.
func _lowest_bone() -> float:
	var skeleton: Skeleton3D = _model.get_skeleton()
	var lowest: float = INF
	for bone: int in skeleton.get_bone_count():
		lowest = minf(lowest, (skeleton.global_transform * skeleton.get_bone_global_pose(bone)).origin.y)
	return lowest


func _bone_world(bone_name: String) -> Vector3:
	var skeleton: Skeleton3D = _model.get_skeleton()
	return skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(bone_name)).origin


func _params() -> Array[Array]:
	var params: Array[Array] = []
	for material: ShaderMaterial in _model.get_materials():
		params.append([material.get_shader_parameter("glow_energy"), material.get_shader_parameter("rim_energy"),
			material.get_shader_parameter("edge_energy"), material.get_shader_parameter("flash_amount")])
	return params


func _same(a: Array[Array], b: Array[Array]) -> bool:
	if a.size() != b.size():
		return false
	for i: int in a.size():
		for j: int in a[i].size():
			if (a[i][j] == null) != (b[i][j] == null):
				return false
			if a[i][j] != null and absf(float(a[i][j]) - float(b[i][j])) > 0.0001:
				return false
	return true


# --- 3. The real game ---------------------------------------------------------

func _check_game_reloads() -> void:
	print(" game.tscn reloads")
	_world.queue_free()
	await _frames(2)
	Game.started_from_menu = false
	var game: Node3D = GameSceneLoader.instantiate(SaveData.Mode.CALM)
	add_child(game)
	await get_tree().create_timer(0.8).timeout
	var stage := game.get_node("StageManager") as StageManager
	var echo: Player = null
	for player: Player in stage.players:
		if player.player_number == 1:
			echo = player
	_check(echo != null and echo.get_node_or_null("Body") is CharacterModel, "game.tscn: the Echo wears the final model")
	if echo == null or not echo.get_node_or_null("Body") is CharacterModel:
		game.queue_free()
		return
	var before: Dictionary = _counts(echo)
	for i: int in 3:
		stage.restart_level()
		await get_tree().create_timer(0.4).timeout
		echo.health.down(PlayerHealth.Cause.CREATURE)
		await _frames(5)
		echo.health.revive()
		await _frames(5)
	var after: Dictionary = _counts(echo)
	_check(before == after, "3 restarts + 3 down / revive: nothing piles up (%s)" % str(after))
	_check(int(after["models"]) == 1 and int(after["trees"]) == 1 and int(after["lights"]) == 2 and int(after["connections"]) == 1,
		"one model, one tree, two lights, one connection")
	var model := echo.get_node("Body") as CharacterModel
	stage.restart_level()
	await _frames(2)
	var apart: float = Vector2(model.global_position.x, model.global_position.z).distance_to(
		Vector2(echo.global_position.x, echo.global_position.z))
	_check(apart < 0.01, "after a restart the model is at her Player (%.4f apart)" % apart)
	game.queue_free()
	await _frames(2)


func _counts(echo: Player) -> Dictionary:
	var models: int = 0
	var trees: int = 0
	var lights: int = 0
	for node: Node in echo.find_children("*", "", true, false):
		if node is CharacterModel:
			models += 1
		elif node is AnimationTree:
			trees += 1
		elif node is Light3D:
			lights += 1
	var model := echo.get_node("Body") as CharacterModel
	var connections: int = 0
	for connection: Dictionary in echo.pulse_emitted.get_connections():
		if (connection["callable"] as Callable).get_object() == model:
			connections += 1
	return {"models": models, "trees": trees, "lights": lights, "connections": connections,
		"materials": model.get_materials().size()}
