class_name CharacterModel
extends Node3D
## A player's 3D model in place of the CapsuleBody. The Echo wears the
## hand-made final model in the game (scenes/characters/echo_final.tscn is
## her "Body" in scenes/echo.tscn); the BLOCKOUT placeholders
## (assets/models/characters/blockout, not final art) are only shown in
## tools/character_test.tscn. The Guardian is still a CapsuleBody.
## It puts the game's shared character shader on every surface of the model
## (the model's own materials only say the colour and the glow of each part),
## the same outline through rock as the capsule, sets a standing pose on the
## T-posed rig (each bone aimed along a direction), and gives every bone chain
## of the model (<Name>_1 ... <Name>_end) a BoneSway. With a player: it
## follows the player's drawn position, turns to face where the player
## faces, hovers and bobs, leans into the movement, flares its glow with the
## pulse, sinks and dims when downed and takes the sword's small lunge.
## Its basic animations come from a CharacterMoves resource (idle, swim /
## walk by the distance travelled, the pulse pose, the sword swing following
## the slash of the SwordAbility): every frame the bones are aimed again.
## Without a player it just stands where it is put (tools; preview_speed and
## preview_swing play its moves there).
## A model with its own swim animations (the hand-made Echo: Idle, Swim,
## Dart, Stop from make_echo_swim.py) gets an AnimationTree instead of the
## looping idle: a smoothed blend line idle -> swim -> dart by speed (dart
## also during the Dash and dart_hold_time after it), the Stop when she lets
## go while swimming (it ends on the idle's first frame and hands over to it
## on that exact moment), the code lean replaced by swim_lean_degrees (the
## poses lean already), and with smooth_turning a critically damped turn that
## swings round one side on a reversal and banks into turns.

const BODY_SHADER: Shader = preload("res://shaders/character.gdshader")
## The same surface with a soft skin on top (skin_style).
const SKIN_SHADER: Shader = preload("res://shaders/character_skin.gdshader")
## Sizes of the arrays in shaders/soft_skin.gdshaderinc.
const SKIN_BONE_VECTORS: int = 48
const SKIN_QUIET_PLACES: int = 4
const SKIN_FLOWS: int = 4
const SKIN_STRAND_PLACES: int = 6
## Texels in a row of the table of rest places.
const SKIN_REST_WIDTH: int = 256
## Parts laid over the skin (face_meshes): never write depth, no rim.
const FACE_SHADER: Shader = preload("res://shaders/character_face.gdshader")
const SEE_THROUGH_SHADER: Shader = preload("res://shaders/see_through.gdshader")

@export var player: Player
## The model: a scene with a Skeleton3D and its skinned meshes. Its front is +z.
@export var model: PackedScene

@export_group("Look")
@export var rim_color: Color = Color(0.3, 0.9, 1.0)
@export var rim_energy: float = 0.6
@export var rim_power: float = 2.5
## Size of the drawn model (1 = as modelled). Only the look: the player's
## collision stays as it is.
@export var model_scale: float = 1.0
## Multiplies the glow of the model's glowing parts.
@export var glow_scale: float = 1.0
## Colour of the outline shown through rock.
@export var outline_color: Color = Color(0.3, 0.9, 1.0)
## Use the model's painted vertex colours on the surfaces that have them
## (they multiply the part's colour). Off for the blockouts.
@export var use_vertex_colors: bool = false
## Material name -> glow energy, for a part whose material has no emission
## of its own (its glow colour is then its own colour). The model's emission,
## when it has one, wins.
@export var glow_materials: Dictionary[String, float] = {}
## Mesh name -> glow energy, for one part that must glow more (or less) than
## the others of its material (the Echo's eyes share Glow with her crystal);
## its colour stays the material's. Wins over glow_materials.
@export var glow_meshes: Dictionary[String, float] = {}
## Meshes laid just over the skin (the Echo's eyes and mouth), in their own
## shader (character_face.gdshader: blended, never writes depth, culls its
## back): drawn after the body (face_render_priority), pulled face_depth_bias
## units towards the camera in depth only, no rim, no shadow and no outline
## through rock. A part whose material has a colour texture (the eyes) is
## painted with it (its alpha is the part's outline); its emission texture,
## if any, is the glow mask (what glows, in which colour).
@export var face_meshes: PackedStringArray = []
@export var face_depth_bias: float = 0.0015
@export var face_render_priority: int = 1
## The render layers of every mesh of the model. The Echo's model is on a
## layer of its own: her PlayerLight leaves it out and her FaceLight lights
## only it.
@export_flags_3d_render var model_layers: int = 1

@export_group("Edge Light")
## A soft sheen in the rim colour along the edges of the outer parts (hands,
## legs, tails: from edge_near to edge_far units round edge_center, model
## space), so the silhouette reads in the dark. Drawn only: it lights nothing.
## A later skin material (fuzz, pearl) goes on top: keep it low. 0 = off.
@export var edge_energy: float = 0.0
@export var edge_power: float = 1.6
@export var edge_center: Vector3 = Vector3(0.0, 0.65, 0.0)
@export var edge_near: float = 0.12
@export var edge_far: float = 0.5

@export_group("Skin")
## A soft skin (pearl, fine fuzz) on the skin_meshes; null = the plain body.
## Switched while it runs with set_skin_style.
@export var skin_style: CharacterSkinStyle
## The meshes that are bare skin (never the eyes, mouth or painted parts).
@export var skin_meshes: PackedStringArray = []
## Bone name -> how soft the skin is there (share of the style). A bone not
## listed takes its parent's; the roots start at 1. Blended by the bone
## weights the mesh already has.
@export var skin_bone_shares: Dictionary[String, float] = {}
## Quiet places of the face (the eyes, nose, lips; at most 4): centre in the
## model at rest (xyz), radius (w), and the share of the softness left there.
@export var skin_quiet_places: Array[Vector4] = []
@export_range(0.0, 1.0) var skin_quiet_share: float = 0.4
## The bone that carries them.
@export var skin_head_bone: String = "Head"
## Fine strands (a style's strand_*): their map (tools/make_fuzz_strands.py) and
## the size of one tile of it, across and along the strands.
@export var skin_strand_map: Texture2D
@export var skin_strand_tile: Vector2 = Vector2(0.034, 0.068)
## Which way the fur runs (at most 4 flows): along the axis, or away from the
## pole it points at (w = 1), round an origin (xyz), in the model at rest.
@export var skin_flow_origins: Array[Vector4] = []
@export var skin_flow_axes: Array[Vector3] = []
## Bone name -> index of its flow. A bone not listed takes its parent's; the
## roots start at 0. Blended by the bone weights.
@export var skin_flow_bones: Dictionary[String, int] = {}
## Where a style's strand_gain counts (at most 6): centre at rest, radius.
@export var skin_strand_places: Array[Vector4] = []

@export_group("Hurt")
## The flash of the body when this player is hit (null = none).
@export var hurt_flash: HurtFlashStyle

@export_group("Pose")
## Bone name -> the direction it points along, in the model's own space
## (x = the character's left, y = up, z = forward). Bones not listed keep
## their place on their parent.
@export var pose: Dictionary[String, Vector3] = {}
## Bone name -> a turn about its own length, in degrees, after the aim.
@export var rolls: Dictionary[String, float] = {}

@export_group("Moves")
## An animation of the model itself (made in Blender and imported with the
## model) that plays, looping, as soon as the model is shown: the hand-made
## Echo's "Idle". Empty = none, and the model is posed by the code below
## instead (the blockouts).
@export var idle_animation: StringName = &""
## The basic animations (null = only the pose above).
@export var moves: CharacterMoves
## Seconds the pulse pose lasts.
@export var pulse_pose_time: float = 0.55
## How fast the swing pose comes in and goes out (per second).
@export var swing_in: float = 16.0
@export var swing_out: float = 6.0
## Speed that counts as full speed when there is no player (tools).
@export var preview_max_speed: float = 5.0

@export_group("Swimming")
## The model's own swim animations (the hand-made Echo: make_echo_swim.py).
## With swim_animation set, an AnimationTree blends idle_animation ->
## swim_animation -> dart_animation by a smoothed speed, and plays
## stop_animation when she lets go while swimming, handing over to the idle
## on its first frame (the Stop ends on it). Empty = idle_animation alone.
@export var swim_animation: StringName = &""
@export var dart_animation: StringName = &""
@export var stop_animation: StringName = &""
## Where Dart sits on the blend line (idle 0, swim 1 = the full cruise speed).
@export var dart_blend_at: float = 1.6
## Speed (share of the cruise speed) at which a burst along her facing is all
## Dart; bursts against the facing (knockback) never dart.
@export var dart_full_speed_share: float = 1.6
## Seconds Dart is held after a dash (the Dash itself lasts 0.16 s: too short
## for the pose to read).
@export var dart_hold_time: float = 0.35
## While the move input is held, the blend is at least this share of its
## strength, so she keeps swimming through a turn that passes a standstill.
@export_range(0.0, 1.0) var input_swim_share: float = 0.6
## Move input (0-1) below which she counts as letting go.
@export_range(0.0, 1.0) var input_deadzone: float = 0.15
## Seconds the blend takes to follow the speed (critically damped, so it
## never jumps): idle <-> swim (starting: the body tips forward), and towards
## or away from Dart.
@export var blend_smooth_time: float = 0.25
@export var dart_smooth_time: float = 0.14
## Letting go with the blend at least this far towards Swim plays the Stop;
## below it she only eases back into the idle.
@export_range(0.0, 1.0) var stop_min_blend: float = 0.45
## Seconds of the cross-fade into the Stop, and out of it when she swims
## again before it has finished.
@export var stop_blend_in: float = 0.18
@export var stop_interrupt_blend: float = 0.25
## Forward lean (degrees) added by the code at full speed while the swim
## animations play (their poses lean already; lean_degrees is for models
## without them).
@export var swim_lean_degrees: float = 0.0

@export_group("Turning")
## Turn with a smooth, speed-limited swing and bank into turns (else: follow
## the facing at turn_speed, the blockouts).
@export var smooth_turning: bool = false
## Seconds a turn takes to settle (critically damped), and its top speed.
@export var turn_smooth_time: float = 0.16
@export var max_turn_speed_degrees: float = 480.0
## A turn sharper than this is a reversal: she swings round on one side
## (the side she is already turning to, else the one that shows her front to
## the camera) and keeps to it, instead of flipping.
@export var reverse_degrees: float = 150.0
## Bank (roll into the turn): degrees per degree / s of turning, at full
## swim; its limit, how fast it follows, and the height it turns about.
@export var bank_per_turn_speed: float = 0.04
@export var bank_degrees: float = 12.0
@export var bank_smooth_time: float = 0.12
@export var bank_pivot_height: float = 0.55

@export_group("Motion")
## How fast it turns to the player's facing.
@export var turn_speed: float = 12.0
## Height it floats above the floor, and the size and speed of its bob.
@export var hover_height: float = 0.0
@export var bob_height: float = 0.0
@export var bob_speed: float = 1.6
## Forward lean at full speed (degrees), and how fast the lean follows.
@export var lean_degrees: float = 0.0
@export var lean_speed: float = 6.0

@export_group("Pulse")
## How much brighter the glow is right after the player's pulse (0 = no
## flare), and how long the flare lasts.
@export var pulse_flare: float = 0.0
@export var pulse_flare_time: float = 0.6
## Where the energy of the pulse gathers (the chest crystal): a point of the
## model at rest (model space) and the bone that carries it ("" = the middle).
@export var pulse_core_bone: String = ""
@export var pulse_core_point: Vector3 = Vector3(0.0, 0.7, 0.0)

@export_group("Downed")
## Share of the glow and rim that is left, the forward tilt and the height.
@export_range(0.0, 1.0) var downed_glow_share: float = 0.25
@export var downed_tilt_degrees: float = 55.0
@export var downed_height: float = 0.0
## Downed: instead of downed_height, hold the body so high that its lowest bone
## stays this far above the floor (the thickness of a foot or a tail tip),
## whatever its animation does: never in the sand, never floating. Only the
## look: the player, the collision and the revive ring stay. Below 0 = off.
@export var downed_clearance: float = -1.0
## Downed: move the tilted body back along her facing so the middle of the
## drawn body lies over the player's position (where the revive ring is), not
## in front of it (the tilt turns the body about its feet). The amount is half
## the model's drawn height x the tilt's sine.
@export var downed_centered: bool = false
## How fast it goes down and comes back up (share per second; the change
## eases in and out over that time, so the tilt never starts or stops at full
## speed).
@export var change_speed: float = 6.0

@export_group("Chains")
## Sway settings by chain name (the longest matching prefix wins); chains
## with no settings stay stiff.
@export var chains: Array[BoneChainSettings] = []

var _holder: Node3D
var _skeleton: Skeleton3D
## The player of idle_animation, when the model has one.
var _animation: AnimationPlayer
var _see_through: ShaderMaterial
## The model's surfaces: {"material": ShaderMaterial, "glow": float}.
var _surfaces: Array[Dictionary] = []
var _sways: Array[BoneSway] = []
var _yaw: float = 0.0
var _downed: float = 0.0
var _lean: float = 0.0
var _flare: float = 0.0
var _time: float = 0.0
var _stride: float = 0.0
var _pulse_pose: float = 0.0
var _swing: float = 0.0
var _swing_direction: Vector3 = Vector3.BACK
## Height of the top of the model at rest (model units, before model_scale).
var _model_top: float = 0.0
## The player's SwordAbility, looked up once (null = none).
var _sword: SwordAbility
var _sword_checked: bool = false
## The dim and flare last written to the materials (written only on change).
var _written_dim: float = -1.0
var _written_flare: float = -1.0
var _hurt: HurtFlash
## The skin surfaces, the bone that carries the quiet places and its bind.
var _skin_materials: Array[ShaderMaterial] = []
var _skin_head: int = -1
var _skin_head_bind: Transform3D
## The bones watched for the floor while downed, and the skeleton's place in
## the model holder.
var _floor_bones: PackedInt32Array = PackedInt32Array()
var _skeleton_place: Transform3D
## The swim AnimationTree (null = none) and its parts.
var _tree: AnimationTree
var _stop_length: float = 0.0
var _stopping: bool = false
var _stop_time: float = 0.0
## The blend line's value (0 idle, 1 swim, dart_blend_at dart), its speed,
## the Dart hold left after a dash.
var _blend: float = 0.0
var _blend_velocity: float = 0.0
## The first smoothing stage of the blend.
var _blend_goal: float = 0.0
var _blend_goal_velocity: float = 0.0
var _dart_left: float = 0.0
var _yaw_velocity: float = 0.0
## +1 / -1 while a reversal swings round on that side, 0 otherwise.
var _turn_side: float = 0.0
var _bank: float = 0.0
var _bank_velocity: float = 0.0
## Tools (no player): the speed it moves at (units / s), and the direction of
## a sword swing in the model space (zero = no swing).
var preview_speed: float = 0.0
var preview_swing: Vector3 = Vector3.ZERO
## Tools: the direction it faces (zero = it keeps its turn), and a dash.
var preview_facing: Vector3 = Vector3.ZERO
var preview_dash: bool = false


func _ready() -> void:
	if player:
		top_level = true
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		player.pulse_emitted.connect(_on_pulse_emitted)
		# The player's own references are not set yet when its children are ready.
		var health := player.get_node_or_null("Health") as PlayerHealth
		if health:
			health.hit_taken.connect(func() -> void: _hurt.start())
		_yaw = atan2(player.facing.x, player.facing.z)
	_build()


## Shows another model (same settings).
func set_model(scene: PackedScene) -> void:
	if scene == model and _holder != null:
		return
	model = scene
	if is_inside_tree():
		_build()


func get_skeleton() -> Skeleton3D:
	return _skeleton


## The model's own AnimationPlayer, when idle_animation found one.
func get_animation_player() -> AnimationPlayer:
	return _animation


## Names of the chains that sway.
func get_chain_names() -> PackedStringArray:
	var names := PackedStringArray()
	for sway: BoneSway in _sways:
		names.append(String(sway.name).trim_prefix("Sway"))
	return names


## The shared-shader materials of the model's surfaces.
func get_materials() -> Array[ShaderMaterial]:
	var materials: Array[ShaderMaterial] = []
	for surface: Dictionary in _surfaces:
		materials.append(surface["material"] as ShaderMaterial)
	return materials


## Shows another soft skin (null = the plain body), at once and also while the
## game is paused. Nothing else of the materials changes: glow, rim, dimming
## and a running hurt flash go on.
func set_skin_style(style: CharacterSkinStyle) -> void:
	skin_style = style
	for material: ShaderMaterial in _skin_materials:
		material.shader = SKIN_SHADER if style else BODY_SHADER
		if style:
			style.apply_to(material)
	_follow_head()


## The materials of the skin_meshes.
func get_skin_materials() -> Array[ShaderMaterial]:
	return _skin_materials


## Height above the floor it floats at.
func get_hover_height() -> float:
	return hover_height


## How far it is into the downed look (0 standing - 1 down), eased
## (smootherstep: no jump in speed or acceleration at either end).
func get_downed_share() -> float:
	var t: float = clampf(_downed, 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


## How far the drawn body is moved back along her facing (downed_centered).
func get_downed_shift() -> float:
	return -_holder.position.z if _holder else 0.0


## The world position of the pulse's core (pulse_core_bone), as drawn.
func get_pulse_core() -> Vector3:
	var bone: int = _skeleton.find_bone(pulse_core_bone) if _skeleton and pulse_core_bone != "" else -1
	if bone < 0:
		return (_holder.global_transform if _holder else global_transform) * pulse_core_point
	var carried: Vector3 = _skeleton.get_bone_global_rest(bone).affine_inverse() * pulse_core_point
	return _skeleton.global_transform * (_skeleton.get_bone_global_pose(bone) * carried)


## Share of the hurt flash on the body right now (tests).
func get_hurt_amount() -> float:
	return _hurt.get_amount() if _hurt else 0.0


## Starts the glow flare and the pose of a pulse.
func flare() -> void:
	_flare = 1.0
	_pulse_pose = 1.0


func _process(delta: float) -> void:
	_time += delta
	var speed: float = preview_speed
	var speed_share: float = clampf(preview_speed / maxf(preview_max_speed, 0.01), 0.0, 1.0)
	var downed: bool = false
	var swinging: bool = preview_swing != Vector3.ZERO
	if swinging:
		_swing_direction = preview_swing
	# Swim inputs: the speed as a share of the cruise speed (above 1 in a
	# burst), how hard the move input is pushed, a burst along the facing.
	var speed_raw: float = speed_share
	var input_strength: float = 1.0 if preview_speed > 0.0 else 0.0
	var along_facing: bool = true
	var dashing: bool = preview_dash
	var facing: Vector3 = preview_facing
	if player:
		facing = player.facing
		var sword: SwordAbility = _get_sword()
		var lunge: Vector3 = sword.get_lunge_offset() if sword else Vector3.ZERO
		var flat_velocity := Vector3(player.velocity.x, 0.0, player.velocity.z)
		speed = flat_velocity.length()
		speed_share = clampf(speed / maxf(player.max_speed, 0.01), 0.0, 1.0)
		speed_raw = speed / maxf(player.get_top_speed(flat_velocity), 0.01)
		downed = player.health != null and player.health.is_downed
		input_strength = 0.0 if (downed or player.move_locked) else minf(player.get_move_direction().length(), 1.0)
		along_facing = speed < 0.01 or flat_velocity.normalized().dot(player.facing) > 0.7
		dashing = _is_dashing()
		swinging = sword != null and sword.is_attacking() and not downed
		_turn_towards(facing, delta)
		global_transform = Transform3D(Basis(Vector3.UP, _yaw), player.get_global_transform_interpolated().origin + lunge)
		if swinging:
			# The direction of the blade in the slash, in the model space.
			_swing_direction = global_transform.basis.inverse() * sword.get_blade_direction()
	elif facing != Vector3.ZERO:
		_turn_towards(facing, delta)
		rotation.y = _yaw
	_downed = move_toward(_downed, 1.0 if downed else 0.0, change_speed * delta)
	var down: float = get_downed_share()
	_lean = lerpf(_lean, speed_share, 1.0 - exp(-lean_speed * delta))
	_flare = maxf(_flare - delta / maxf(pulse_flare_time, 0.01), 0.0)
	if _tree:
		_update_swim(delta, speed_raw, input_strength, along_facing, dashing, downed)
	var height: float = lerpf(hover_height + sin(_time * bob_speed) * bob_height, downed_height, down)
	var lean: float = swim_lean_degrees if _tree else lean_degrees
	var tilt: float = deg_to_rad(lerpf(lean * _lean, downed_tilt_degrees, down))
	var back: float = 0.0
	if downed_centered:
		back = _model_top * model_scale * 0.5 * sin(deg_to_rad(downed_tilt_degrees)) * down
	var bank := Transform3D.IDENTITY
	if smooth_turning:
		var swim_share: float = clampf(_blend, 0.0, 1.0) * (1.0 - down)
		var bank_target: float = clampf(-rad_to_deg(_yaw_velocity) * bank_per_turn_speed * swim_share, -bank_degrees, bank_degrees)
		var smoothed: Vector2 = _smooth_damp(_bank, bank_target, _bank_velocity, bank_smooth_time, delta)
		_bank = smoothed.x
		_bank_velocity = smoothed.y
		# A roll about her forward axis (+z), at bank_pivot_height.
		var pivot := Vector3(0.0, bank_pivot_height, 0.0)
		bank = Transform3D(Basis(Vector3.BACK, deg_to_rad(_bank)), Vector3.ZERO).translated_local(-pivot).translated(pivot)
	var posed: Transform3D = bank * Transform3D(Basis(Vector3.RIGHT, tilt).scaled(Vector3.ONE * model_scale), Vector3.ZERO)
	if downed_clearance >= 0.0 and down > 0.0:
		var needed: float = downed_clearance - _lowest_bone(posed)
		var hovering: float = hover_height + sin(_time * bob_speed) * bob_height
		height = maxf(lerpf(hovering, maxf(needed, downed_height), down), minf(needed, hovering))
	_holder.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, height, -back)) * posed
	if moves and _skeleton:
		_stride += speed * delta / maxf(moves.stride_length, 0.01) * TAU
		_pulse_pose = maxf(_pulse_pose - delta / maxf(pulse_pose_time, 0.01), 0.0)
		_swing = move_toward(_swing, 1.0 if swinging else 0.0, (swing_in if swinging else swing_out) * delta)
		var aims: Dictionary[String, Vector3] = pose.duplicate()
		aims.merge(moves.aims(_time, _stride, speed_share * (1.0 - down), maxf(_pulse_pose, _swing), _swing_direction), true)
		_apply_pose(aims)
	_hurt.advance(delta)
	var dim: float = lerpf(1.0, downed_glow_share, down)
	if dim == _written_dim and _flare == _written_flare:
		return
	_written_dim = dim
	_written_flare = _flare
	for surface: Dictionary in _surfaces:
		var material := surface["material"] as ShaderMaterial
		if material.shader == BODY_SHADER or material.shader == SKIN_SHADER:
			material.set_shader_parameter("rim_energy", rim_energy * dim)
			material.set_shader_parameter("edge_energy", edge_energy * dim)
		material.set_shader_parameter("glow_energy", float(surface["glow"]) * glow_scale * dim * (1.0 + pulse_flare * _flare))


func _on_pulse_emitted(_origin: Vector3) -> void:
	flare()


## Height of the lowest bone in the pose of this frame, with the holder at
## `posed` (0 = the player's floor).
func _lowest_bone(posed: Transform3D) -> float:
	var lowest: float = INF
	var place: Transform3D = posed * _skeleton_place
	for bone: int in _floor_bones:
		lowest = minf(lowest, (place * _skeleton.get_bone_global_pose(bone).origin).y)
	return lowest if lowest < INF else 0.0


func _get_sword() -> SwordAbility:
	if not _sword_checked or (_sword != null and not is_instance_valid(_sword)):
		_sword_checked = true
		_sword = player.get_node_or_null("Sword") as SwordAbility
	return _sword


## The AnimationTree of the swim animations (null = none).
func get_animation_tree() -> AnimationTree:
	return _tree


## The blend line's value: 0 idle, 1 swim, dart_blend_at dart.
func get_swim_blend() -> float:
	return _blend


## True while the Stop plays.
func is_stopping() -> bool:
	return _stopping


## Its yaw (radians about the vertical) and how fast it turns (radians / s).
func get_yaw() -> float:
	return _yaw


func get_yaw_velocity() -> float:
	return _yaw_velocity


## Its bank into the turn (degrees).
func get_bank() -> float:
	return _bank


## Turns towards a facing: at turn_speed, or (smooth_turning) with a
## critically damped, speed-limited swing that keeps to one side through a
## reversal.
func _turn_towards(facing: Vector3, delta: float) -> void:
	var target: float = atan2(facing.x, facing.z)
	if not smooth_turning:
		_yaw = lerp_angle(_yaw, target, 1.0 - exp(-turn_speed * delta))
		return
	var difference: float = wrapf(target - _yaw, -PI, PI)
	if absf(difference) > deg_to_rad(reverse_degrees):
		if _turn_side == 0.0:
			_turn_side = signf(_yaw_velocity) if absf(_yaw_velocity) > 0.5 else _front_side()
		if signf(difference) != _turn_side:
			difference += TAU * _turn_side
	else:
		_turn_side = 0.0
	var smoothed: Vector2 = _smooth_damp(_yaw, _yaw + difference, _yaw_velocity, turn_smooth_time, delta,
			deg_to_rad(max_turn_speed_degrees))
	_yaw = wrapf(smoothed.x, -PI, PI)
	_yaw_velocity = smoothed.y


## The side (+1 / -1) on which a reversal shows her front to the camera.
func _front_side() -> float:
	var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null:
		return 1.0
	var toward_camera := Vector3(camera.global_basis.z.x, 0.0, camera.global_basis.z.z)
	var halfway: float = _yaw + PI * 0.5
	return 1.0 if Vector3(sin(halfway), 0.0, cos(halfway)).dot(toward_camera) >= 0.0 else -1.0


func _is_dashing() -> bool:
	var skills: PlayerSkills = PlayerSkills.of(player)
	var dash := skills.active as DashSkill if skills else null
	return dash != null and is_instance_valid(dash) and dash.is_in_use()


## The swim blend and the Stop, then the tree is advanced by hand (so the
## Stop hands over to the idle on the exact moment it ends).
func _update_swim(delta: float, speed_raw: float, input_strength: float, along_facing: bool, dashing: bool,
		downed: bool) -> void:
	var driving: bool = input_strength > input_deadzone and not downed
	_dart_left = dart_hold_time if dashing else maxf(_dart_left - delta, 0.0)
	var target: float = 0.0
	if driving:
		target = maxf(minf(speed_raw, 1.0), input_strength * input_swim_share)
		if speed_raw > 1.0 and along_facing and dart_animation != &"":
			target = remap(minf(speed_raw, dart_full_speed_share), 1.0, maxf(dart_full_speed_share, 1.001), 1.0, dart_blend_at)
	if _dart_left > 0.0 and dart_animation != &"" and not downed:
		target = dart_blend_at
	if _stopping:
		# _stop_time = where the Stop is now; after = where this frame takes it.
		var after: float = _stop_time + delta
		if driving or dashing or downed:
			# Swimming again before the Stop has finished: cross-fade back.
			_stopping = false
			_request_state("move", stop_interrupt_blend)
		elif after >= _stop_length:
			# The Stop ends on the idle's first frame: play it to its very end,
			# then the idle from its start (no fade: the poses are the same).
			_tree.advance(maxf(_stop_length - _stop_time, 0.0))
			_stopping = false
			_blend = 0.0
			_blend_velocity = 0.0
			_blend_goal = 0.0
			_blend_goal_velocity = 0.0
			_tree.set("parameters/move/blend_position", 0.0)
			_request_state("move", 0.0)
			# The switch restarts the idle in a step of its own (a restart in a
			# step with time would swallow that time and start the idle late).
			_tree.advance(0.0)
			_tree.advance(after - _stop_length)
			return
		else:
			_stop_time = after
	elif not driving and _dart_left <= 0.0 and _blend >= stop_min_blend and stop_animation != &"" and not downed:
		# Never during a dash or its Dart hold (it would start and stop again).
		_stopping = true
		# The switch restarts the Stop at 0 in the advance below (its time is
		# swallowed by the restart): it starts moving on the next frame.
		_stop_time = 0.0
		_request_state("stop", stop_blend_in)
	# Two smoothing stages, half the time each: the blend starts and ends
	# moving with no jump in speed or in acceleration. During the Stop the
	# line eases towards the idle where it is not seen (or barely, in the
	# cross-fade), ready for the idle afterwards.
	var time: float = dart_smooth_time if (target > 1.0 or _blend > 1.0) else blend_smooth_time
	var first: Vector2 = _smooth_damp(_blend_goal, target, _blend_goal_velocity, time * 0.5, delta)
	_blend_goal = first.x
	_blend_goal_velocity = first.y
	var second: Vector2 = _smooth_damp(_blend, _blend_goal, _blend_velocity, time * 0.5, delta)
	_blend = second.x
	_blend_velocity = second.y
	_tree.set("parameters/move/blend_position", _blend)
	_tree.advance(delta)


func _request_state(state: String, fade: float) -> void:
	var transition := (_tree.tree_root as AnimationNodeBlendTree).get_node(&"state") as AnimationNodeTransition
	transition.xfade_time = fade
	_tree.set("parameters/state/transition_request", state)


## Moves value towards target like a critically damped spring that takes
## about smooth_time to arrive, never overshooting (SmoothDamp). Returns the
## new value and its speed.
static func _smooth_damp(value: float, target: float, velocity: float, smooth_time: float, delta: float,
		max_speed: float = INF) -> Vector2:
	var time: float = maxf(smooth_time, 0.0001)
	var omega: float = 2.0 / time
	var x: float = omega * delta
	var decay: float = 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var change: float = value - target
	if max_speed < INF:
		change = clampf(change, -max_speed * time, max_speed * time)
	var goal: float = value - change
	var temp: float = (velocity + omega * change) * delta
	var new_velocity: float = (velocity - omega * temp) * decay
	var new_value: float = goal + (change + temp) * decay
	if (target - value > 0.0) == (new_value > target):
		new_value = target
		new_velocity = 0.0
	return Vector2(new_value, new_velocity)


func _build() -> void:
	if _holder:
		remove_child(_holder)
		_holder.free()
	_surfaces.clear()
	_sways.clear()
	_skin_materials.clear()
	_skin_head = -1
	_written_dim = -1.0
	_written_flare = -1.0
	_skeleton = null
	_floor_bones.clear()
	_hurt = HurtFlash.new(hurt_flash, [])
	_holder = Node3D.new()
	_holder.name = "Model"
	add_child(_holder)
	if model == null:
		return
	_see_through = ShaderMaterial.new()
	_see_through.shader = SEE_THROUGH_SHADER
	_see_through.set_shader_parameter("outline_color", outline_color)
	var instance: Node = model.instantiate()
	_holder.add_child(instance)
	_model_top = 0.0
	for node: Node in instance.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		var to_model: Transform3D = (instance as Node3D).global_transform.affine_inverse() * mesh_instance.global_transform \
				if instance is Node3D else mesh_instance.transform
		var box: AABB = to_model * mesh_instance.mesh.get_aabb()
		_model_top = maxf(_model_top, box.end.y)
		for surface: int in mesh_instance.mesh.get_surface_count():
			var painted: bool = use_vertex_colors and (mesh_instance.mesh.surface_get_format(surface) & Mesh.ARRAY_FORMAT_COLOR) != 0
			var source: Material = mesh_instance.mesh.surface_get_material(surface)
			var material := _material_for(source, painted)
			if face_meshes.has(String(mesh_instance.name)):
				_make_face_part(material, source)
				mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if glow_meshes.has(String(mesh_instance.name)):
				_set_glow(material, glow_meshes[String(mesh_instance.name)])
			if skin_meshes.has(String(mesh_instance.name)):
				_skin_materials.append(material)
			mesh_instance.set_surface_override_material(surface, material)
		mesh_instance.layers = model_layers
	_hurt = HurtFlash.new(hurt_flash, get_materials())
	var skeletons: Array[Node] = instance.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	_skeleton = skeletons[0] as Skeleton3D
	_skeleton_place = _holder.global_transform.affine_inverse() * _skeleton.global_transform
	for bone: int in _skeleton.get_bone_count():
		# A root bone is the rig's origin, not a part of the body.
		if _skeleton.get_bone_parent(bone) >= 0:
			_floor_bones.append(bone)
	_prepare_skin(instance)
	_apply_pose(pose)
	_add_chains()
	_play_idle(instance)


## Gives the skin surfaces the softness of each bone and the quiet places
## (numbers only: the mesh is read, never changed), then the style.
func _prepare_skin(instance: Node) -> void:
	for node: Node in instance.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if not skin_meshes.has(String(part.name)) or part.skin == null:
			continue
		var shares := PackedVector4Array()
		shares.resize(SKIN_BONE_VECTORS)
		for bind: int in mini(part.skin.get_bind_count(), SKIN_BONE_VECTORS * 4):
			var bone: int = _bind_bone(part.skin, bind)
			shares[bind / 4][bind % 4] = _bone_share(bone)
			if bone >= 0 and _skeleton.get_bone_name(bone) == skin_head_bone:
				_skin_head = bone
				_skin_head_bind = part.skin.get_bind_pose(bind)
		var places := PackedVector4Array(skin_quiet_places)
		places.resize(SKIN_QUIET_PLACES)
		var origins := PackedVector4Array(skin_flow_origins)
		origins.resize(SKIN_FLOWS)
		var axes := PackedVector3Array()
		for axis: Vector3 in skin_flow_axes:
			axes.append(axis.normalized())
		axes.resize(SKIN_FLOWS)
		var strand_places := PackedVector4Array(skin_strand_places)
		strand_places.resize(SKIN_STRAND_PLACES)
		for surface: int in part.mesh.get_surface_count():
			var material := part.get_surface_override_material(surface) as ShaderMaterial
			if skin_strand_map:
				material.set_shader_parameter("skin_rest", _rest_table(part, surface))
				material.set_shader_parameter("skin_strand_map", skin_strand_map)
				material.set_shader_parameter("skin_strand_tile", skin_strand_tile)
				material.set_shader_parameter("skin_flow_origins", origins)
				material.set_shader_parameter("skin_flow_axes", axes)
				material.set_shader_parameter("skin_strand_places", strand_places)
			material.set_shader_parameter("skin_bones", shares)
			material.set_shader_parameter("skin_quiet", places)
			material.set_shader_parameter("skin_quiet_share", skin_quiet_share)
	if _skin_materials.is_empty():
		return
	_skeleton.skeleton_updated.connect(_follow_head)
	set_skin_style(skin_style)


func _bind_bone(skin: Skin, bind: int) -> int:
	var bone_name: StringName = skin.get_bind_name(bind)
	return _skeleton.find_bone(bone_name) if bone_name != &"" else skin.get_bind_bone(bind)


## Two texels per vertex, by its number: its place at rest, and its share of
## each flow. Read from the mesh as imported; the mesh itself never changes.
func _rest_table(part: MeshInstance3D, surface: int) -> ImageTexture:
	var arrays: Array = part.mesh.surface_get_arrays(surface)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var per_vertex: int = bones.size() / vertices.size()
	var flows := PackedInt32Array()
	for bind: int in part.skin.get_bind_count():
		flows.append(_bone_flow(_bind_bone(part.skin, bind)))
	var rows: int = ceili(vertices.size() * 2.0 / SKIN_REST_WIDTH)
	var data := PackedFloat32Array()
	data.resize(SKIN_REST_WIDTH * rows * 4)
	for vertex: int in vertices.size():
		var at: int = vertex * 8
		data[at] = vertices[vertex].x
		data[at + 1] = vertices[vertex].y
		data[at + 2] = vertices[vertex].z
		for i: int in range(vertex * per_vertex, (vertex + 1) * per_vertex):
			data[at + 4 + flows[bones[i]]] += weights[i]
	return ImageTexture.create_from_image(
		Image.create_from_data(SKIN_REST_WIDTH, rows, false, Image.FORMAT_RGBAF, data.to_byte_array()))


## The flow of a bone: its own, else that of the nearest parent with one.
func _bone_flow(bone: int) -> int:
	while bone >= 0:
		var bone_name: String = _skeleton.get_bone_name(bone)
		if skin_flow_bones.has(bone_name):
			return clampi(skin_flow_bones[bone_name], 0, SKIN_FLOWS - 1)
		bone = _skeleton.get_bone_parent(bone)
	return 0


## The softness of a bone: its own, else that of the nearest parent with one.
func _bone_share(bone: int) -> float:
	while bone >= 0:
		var bone_name: String = _skeleton.get_bone_name(bone)
		if skin_bone_shares.has(bone_name):
			return skin_bone_shares[bone_name]
		bone = _skeleton.get_bone_parent(bone)
	return 1.0


## Keeps the quiet places on the face: posed -> rest, from the head bone.
func _follow_head() -> void:
	if skin_style == null or _skin_head < 0:
		return
	var to_rest: Transform3D = (_skeleton.get_bone_global_pose(_skin_head) * _skin_head_bind).affine_inverse()
	for material: ShaderMaterial in _skin_materials:
		material.set_shader_parameter("skin_head_to_rest", to_rest)


## Starts the model's own looping animation, when it has one; with the swim
## animations, the AnimationTree that blends them instead.
func _play_idle(instance: Node) -> void:
	_animation = null
	_tree = null
	_stopping = false
	_blend = 0.0
	_blend_velocity = 0.0
	_blend_goal = 0.0
	_blend_goal_velocity = 0.0
	if idle_animation == &"":
		return
	for node: Node in instance.find_children("*", "AnimationPlayer", true, false):
		var player := node as AnimationPlayer
		if not player.has_animation(idle_animation):
			continue
		_animation = player
		if swim_animation != &"" and player.has_animation(swim_animation):
			_build_swim_tree(player)
		else:
			player.play(idle_animation)
		return
	push_warning("CharacterModel: the model has no animation \"%s\"" % idle_animation)


## state (Transition): "move" = the blend line idle (0) -> swim (1) -> dart
## (dart_blend_at), "stop" = the Stop. Both restart when switched to, so the
## idle starts on its first frame when the Stop ends. Advanced by hand.
func _build_swim_tree(player: AnimationPlayer) -> void:
	var line := AnimationNodeBlendSpace1D.new()
	line.min_space = 0.0
	line.max_space = maxf(dart_blend_at, 1.0)
	line.sync = false
	line.add_blend_point(_animation_node(idle_animation), 0.0)
	line.add_blend_point(_animation_node(swim_animation), 1.0)
	if dart_animation != &"" and player.has_animation(dart_animation):
		line.add_blend_point(_animation_node(dart_animation), dart_blend_at)
	else:
		dart_animation = &""
	var root := AnimationNodeBlendTree.new()
	root.add_node(&"move", line)
	var transition := AnimationNodeTransition.new()
	transition.input_count = 2
	transition.set_input_name(0, "move")
	transition.set_input_name(1, "stop")
	transition.set_input_reset(0, true)
	transition.set_input_reset(1, true)
	# Cross-fades ease in and out (no sudden change of speed at either end).
	var ease := Curve.new()
	ease.add_point(Vector2(0.0, 0.0), 0.0, 0.0)
	ease.add_point(Vector2(1.0, 1.0), 0.0, 0.0)
	transition.xfade_curve = ease
	root.add_node(&"state", transition)
	root.connect_node(&"state", 0, &"move")
	if stop_animation != &"" and player.has_animation(stop_animation):
		root.add_node(&"stop", _animation_node(stop_animation))
		root.connect_node(&"state", 1, &"stop")
		_stop_length = player.get_animation(stop_animation).length
	else:
		stop_animation = &""
		root.add_node(&"stop", _animation_node(idle_animation))
		root.connect_node(&"state", 1, &"stop")
	root.connect_node(&"output", 0, &"state")
	_tree = AnimationTree.new()
	_tree.name = "SwimTree"
	_tree.tree_root = root
	_tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.stop()
	player.get_parent().add_child(_tree)
	_tree.anim_player = _tree.get_path_to(player)
	_tree.active = true
	_tree.advance(0.0)


func _animation_node(animation_name: StringName) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = animation_name
	return node


## The shared character material for one surface: the model's material gives
## the colour of the part and, if it glows, the glow. painted: the surface's
## vertex colours multiply the colour.
func _material_for(source: Material, painted: bool = false) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = BODY_SHADER
	material.set_shader_parameter("rim_color", rim_color)
	material.set_shader_parameter("rim_energy", rim_energy)
	material.set_shader_parameter("rim_power", rim_power)
	material.set_shader_parameter("use_vertex_color", painted)
	material.set_shader_parameter("edge_energy", edge_energy)
	material.set_shader_parameter("edge_power", edge_power)
	material.set_shader_parameter("edge_center", edge_center)
	material.set_shader_parameter("edge_near", edge_near)
	material.set_shader_parameter("edge_far", edge_far)
	var glow: float = 0.0
	var standard := source as BaseMaterial3D
	if standard:
		material.resource_name = standard.resource_name
		material.set_shader_parameter("body_color", standard.albedo_color)
		if standard.emission_enabled:
			glow = standard.emission_energy_multiplier
			material.set_shader_parameter("glow_color", standard.emission)
			material.set_shader_parameter("glow_energy", glow * glow_scale)
		elif glow_materials.has(standard.resource_name):
			glow = glow_materials[standard.resource_name]
			material.set_shader_parameter("glow_color", standard.albedo_color)
			material.set_shader_parameter("glow_energy", glow * glow_scale)
	material.next_pass = _see_through
	_surfaces.append({"material": material, "glow": glow})
	return material


## A part over the skin (face_meshes): the face shader, painted with its
## colour texture and glowing through its emission texture when it has them,
## drawn after the body and pulled towards the camera.
func _make_face_part(material: ShaderMaterial, source: Material) -> void:
	material.shader = FACE_SHADER
	for body_only: String in ["rim_color", "rim_energy", "rim_power", "use_vertex_color",
			"edge_energy", "edge_power", "edge_center", "edge_near", "edge_far"]:
		material.set_shader_parameter(body_only, null)
	material.next_pass = null
	material.render_priority = face_render_priority
	material.set_shader_parameter("depth_bias", face_depth_bias)
	var standard := source as BaseMaterial3D
	if standard and standard.albedo_texture:
		material.set_shader_parameter("use_paint", true)
		material.set_shader_parameter("paint_texture", standard.albedo_texture)
	if standard and standard.emission_enabled and standard.emission_texture:
		material.set_shader_parameter("use_glow_mask", true)
		material.set_shader_parameter("glow_texture", standard.emission_texture)


## Gives one surface its own glow energy (its glow colour is kept, else its
## body colour).
func _set_glow(material: ShaderMaterial, glow: float) -> void:
	for surface: Dictionary in _surfaces:
		if surface["material"] == material:
			surface["glow"] = glow
	if material.get_shader_parameter("glow_color") == null:
		material.set_shader_parameter("glow_color", material.get_shader_parameter("body_color"))
	material.set_shader_parameter("glow_energy", glow * glow_scale)


## Aims the listed bones, parents before children.
func _apply_pose(aims: Dictionary[String, Vector3]) -> void:
	_skeleton.reset_bone_poses()
	for bone: int in _skeleton.get_parentless_bones():
		_pose_bone(bone, aims)


func _pose_bone(bone: int, aims: Dictionary[String, Vector3]) -> void:
	var bone_name: String = _skeleton.get_bone_name(bone)
	if aims.has(bone_name) or rolls.has(bone_name):
		var global: Transform3D = _skeleton.get_bone_global_pose(bone)
		if aims.has(bone_name) and not aims[bone_name].is_zero_approx():
			# A bone points along its own y.
			global.basis = Basis(Quaternion(global.basis.y.normalized(), aims[bone_name].normalized())) * global.basis
		if rolls.has(bone_name):
			global.basis = Basis(global.basis.y.normalized(), deg_to_rad(rolls[bone_name])) * global.basis
		_skeleton.set_bone_global_pose(bone, global)
	for child: int in _skeleton.get_bone_children(bone):
		_pose_bone(child, aims)


## A BoneSway for every chain (<Name>_1 ... <Name>_end) that has settings.
func _add_chains() -> void:
	for bone: int in _skeleton.get_bone_count():
		var first: String = _skeleton.get_bone_name(bone)
		if not first.ends_with("_1"):
			continue
		var chain: String = first.trim_suffix("_1")
		var settings: BoneChainSettings = _settings_for(chain)
		if settings == null or _skeleton.find_bone(chain + "_end") < 0:
			continue
		var sway := BoneSway.new()
		sway.name = "Sway" + chain
		_skeleton.add_child(sway)
		sway.setup(first, chain + "_end", settings, float(_sways.size()) * 1.9)
		_sways.append(sway)


func _settings_for(chain: String) -> BoneChainSettings:
	var best: BoneChainSettings = null
	for settings: BoneChainSettings in chains:
		if settings and chain.begins_with(settings.prefix) and (best == null or settings.prefix.length() > best.prefix.length()):
			best = settings
	return best
