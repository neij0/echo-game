class_name CombatFeelTest
extends Node3D
## Combat feel test stage (run with F6): a flat, open arena with both real
## players, a row of dummy creatures and one big "boss" dummy, so the Guardian
## melee can be felt and each part of it compared on its own.
##
## The dummies are real Creatures that stand still, never chase, never hurt
## anyone and never die (they are always revealed, so he can always hit them):
## the hit itself is what is being looked at, not the fight.
##
## Keys: 1 hit stop, 2 camera shake, 3 the creature's white flash, 4 the slash
## arc (the crescent, its tip glint and edge sparks), 5 the impact sparks,
## 6 gamepad rumble, 7 the Exposed ring toned down / as it was before the pass,
## 0 everything on / off, E = Expose the dummies (the gold ring), R = back to
## the start (dummies on their marks, players healed).
## Guardian: arrow keys + Enter (sword), Echo: WASD + Space (pulse), or two
## gamepads.
## "-- shots <folder>" saves the pictures of the slash and the ring
## (CombatFeelShots).

const ECHO_SCENE: PackedScene = preload("res://scenes/echo.tscn")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/guardian.tscn")
const CREATURE_SCENE: PackedScene = preload("res://scenes/creature.tscn")
const SURFACE_SHADER: Shader = preload("res://shaders/rock_surface.gdshader")
const PING_STREAM: AudioStream = preload("res://assets/audio/sfx/pulse_ping.wav")
const TICK_STREAM: AudioStream = preload("res://assets/audio/sonar_tick.wav")
const THUMP_STREAM: AudioStream = preload("res://assets/audio/sfx/pulse_thump.wav")

@export_group("Arena")
## Side of the sand floor, in world units.
@export var floor_size: float = 36.0
@export var floor_color: Color = Color(0.15, 0.19, 0.25)
## Where the players start.
@export var echo_start: Vector3 = Vector3(-2.4, 0.0, 2.6)
@export var guardian_start: Vector3 = Vector3(-1.0, 0.0, 2.6)

@export_group("Dummies")
## Normal dummies, side by side.
@export var dummy_count: int = 3
@export var dummy_spacing: float = 3.2
@export var dummy_line_z: float = -0.4
## The big one (a boss-sized body that hardly staggers).
@export var boss_dummy_radius: float = 0.92
@export var boss_dummy_at: Vector3 = Vector3(6.2, 0.0, 1.4)
## Seconds between the reveals that keep a dummy hittable.
@export var reveal_interval: float = 1.0
## How long key E keeps a dummy Exposed.
@export var expose_time: float = 6.0

@export_group("Exposed Ring Before")
## The ring's values before the feel pass toned it down (key 7 shows them
## again, for the before / after pictures).
@export var old_ring_energy: float = 3.0
@export var old_ring_width: float = 0.06
@export var old_ring_start_alpha: float = 1.0
@export var old_ring_end_alpha: float = 0.5
@export var old_ring_tick_length: float = 0.14

var sonar: Sonar
var camera: SharedCamera
var awareness: DepthAwareness
var echo: Player
var guardian: Player
var sword: SwordAbility
var feel: CombatFeel
var slash: SlashVfx
var dummies: Array[Creature] = []
## Key 7: the Exposed ring drawn the way it was before the feel pass.
var old_exposed_ring: bool = false

var _starts: Array[Vector3] = []
## The ring values of the toned-down version, read from the first dummy.
var _new_ring: Dictionary = {}
var _reveal_left: float = 0.0
var _info: Label


func _ready() -> void:
	_add(Darkness.new(), "Darkness")
	_add(AudioDirector.new(), "AudioDirector")
	awareness = _add(DepthAwareness.new(), "DepthAwareness") as DepthAwareness
	sonar = _add(Sonar.new(), "Sonar") as Sonar
	var sonar_audio := SonarAudio.new()
	sonar_audio.sonar = sonar
	sonar_audio.ping_stream = PING_STREAM
	sonar_audio.tick_stream = TICK_STREAM
	sonar_audio.thump_stream = THUMP_STREAM
	_add(sonar_audio, "SonarAudio")
	camera = _add(SharedCamera.new(), "SharedCamera") as SharedCamera
	_add(MarineSnow.new(), "MarineSnow")
	_build_floor()
	_build_players()
	_build_dummies()
	_build_info()
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments.size() >= 2 and arguments[0] == "shots":
		var shots := CombatFeelShots.new()
		shots.test = self
		shots.folder = arguments[1]
		add_child(shots)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_1:
			feel.hit_stop_enabled = not feel.hit_stop_enabled
		KEY_2:
			feel.shake_enabled = not feel.shake_enabled
		KEY_3:
			feel.flash_enabled = not feel.flash_enabled
		KEY_4:
			slash.arc_enabled = not slash.arc_enabled
		KEY_5:
			slash.sparks_enabled = not slash.sparks_enabled
		KEY_6:
			feel.rumble_enabled = not feel.rumble_enabled
		KEY_7:
			set_old_exposed_ring(not old_exposed_ring)
		KEY_0:
			set_all_parts(not feel.hit_stop_enabled)
		KEY_E:
			expose_dummies()
		KEY_R:
			reset()


func set_all_parts(on: bool) -> void:
	feel.hit_stop_enabled = on
	feel.shake_enabled = on
	feel.flash_enabled = on
	feel.rumble_enabled = on
	slash.arc_enabled = on
	slash.sparks_enabled = on


## Every dummy Exposed, so the gold ring can be looked at.
func expose_dummies() -> void:
	for dummy: Creature in dummies:
		if is_instance_valid(dummy):
			dummy.expose(expose_time)


## The Exposed ring with the values it had before the feel pass (key 7).
func set_old_exposed_ring(on: bool) -> void:
	old_exposed_ring = on
	for dummy: Creature in dummies:
		var ring := dummy.get_node("ExposedMark") as ExposedMark
		ring.set_energy(old_ring_energy if on else _new_ring["energy"])
		ring.width = old_ring_width if on else _new_ring["width"]
		ring.start_alpha = old_ring_start_alpha if on else _new_ring["start_alpha"]
		ring.end_alpha = old_ring_end_alpha if on else _new_ring["end_alpha"]
		ring.tick_length = old_ring_tick_length if on else _new_ring["tick_length"]


## Players healed and back at the start, dummies back on their marks.
func reset() -> void:
	for player: Player in [echo, guardian]:
		player.health.revive()
		player.health.refill()
		player.velocity = Vector3.ZERO
	echo.global_position = echo_start
	guardian.global_position = guardian_start
	for player: Player in [echo, guardian]:
		player.reset_physics_interpolation()
	for i: int in dummies.size():
		dummies[i].global_position = _starts[i]
		dummies[i].velocity = Vector3.ZERO
		dummies[i].reset_physics_interpolation()
	camera.snap_to_players()


func _process(delta: float) -> void:
	_reveal_left -= delta
	if _reveal_left <= 0.0:
		_reveal_left = reveal_interval
		for dummy: Creature in dummies:
			# Keeps them hittable without a pulse (they never go Exposed on
			# their own: exposed_finisher_kills is off, so no instant kill).
			dummy.on_sonar_hit(guardian.global_position)
	_info.text = "COMBAT FEEL TEST   %d FPS\n" % int(Engine.get_frames_per_second()) \
		+ "[1] hit stop: %s   [2] shake: %s   [3] flash: %s   [4] slash arc: %s   [5] sparks: %s   [6] rumble: %s\n" % [
			_on(feel.hit_stop_enabled), _on(feel.shake_enabled), _on(feel.flash_enabled),
			_on(slash.arc_enabled), _on(slash.sparks_enabled), _on(feel.rumble_enabled)] \
		+ "[0] all on / off   [7] Exposed ring: %s   [E] Expose the dummies   [R] restart\n" % [
			"BEFORE (strong)" if old_exposed_ring else "toned down"] \
		+ "Guardian: arrow keys + Enter (sword, 3-hit combo)   Echo: WASD + Space (pulse)   or two gamepads"


## How long hit `index` of the combo lasts (0 and 1 = quick, 2 = finisher):
## the picture tool waits one out before pressing again.
func hit_duration(index: int) -> float:
	if index == 2:
		return sword.finisher_windup + sword.finisher_duration
	return sword.quick_duration


static func _on(enabled: bool) -> String:
	return "ON" if enabled else "off"


func _add(node: Node, node_name: String) -> Node:
	node.name = node_name
	add_child(node)
	return node


func _build_floor() -> void:
	var material := ShaderMaterial.new()
	material.shader = SURFACE_SHADER
	material.set_shader_parameter("base_color", floor_color)
	sonar.register_material(material)
	var darkness: Darkness = Darkness.find(get_tree())
	if darkness:
		darkness.register_material(material)
	var plane := PlaneMesh.new()
	plane.size = Vector2(floor_size, floor_size)
	var instance := MeshInstance3D.new()
	instance.name = "Floor"
	instance.mesh = plane
	instance.material_override = material
	add_child(instance)


func _build_players() -> void:
	echo = ECHO_SCENE.instantiate() as Player
	echo.position = echo_start
	add_child(echo)
	guardian = GUARDIAN_SCENE.instantiate() as Player
	guardian.position = guardian_start
	add_child(guardian)
	for player: Player in [echo, guardian]:
		player.pressure.drain_scale = 0.0
		player.pulse_emitted.connect(_on_pulse_emitted.bind(player))
	sword = guardian.get_node("Sword") as SwordAbility
	feel = sword.get_combat_feel()
	slash = sword.get_slash_vfx()


func _on_pulse_emitted(origin: Vector3, player: Player) -> void:
	awareness.add_pulse()
	get_tree().call_group("creatures", "hear_pulse", origin, player)


func _build_dummies() -> void:
	var first: float = -dummy_spacing * float(dummy_count - 1) * 0.5
	for i: int in dummy_count:
		_add_dummy(Vector3(first + dummy_spacing * float(i), 0.0, dummy_line_z), 0.0)
	_add_dummy(boss_dummy_at, boss_dummy_radius)
	var ring := dummies[0].get_node("ExposedMark") as ExposedMark
	_new_ring = {"energy": ring.energy, "width": ring.width, "start_alpha": ring.start_alpha,
		"end_alpha": ring.end_alpha, "tick_length": ring.tick_length}


## A creature that only stands there and takes hits. body_radius 0 = the
## normal size, anything else makes a big one (the boss dummy).
func _add_dummy(at: Vector3, radius: float) -> void:
	var dummy := CREATURE_SCENE.instantiate() as Creature
	# Never moves, never notices anyone, never gives up its spot.
	dummy.min_speed = 0.0
	dummy.max_speed = 0.0
	dummy.wander_radius = 0.0
	dummy.spot_distance = 0.0
	dummy.pulse_spot_distance = 0.0
	dummy.hearing_range = 0.0
	dummy.responds_to_alerts = false
	dummy.lunge_enabled = false
	dummy.use_navigation = false
	# Takes every hit without dying, and a finisher never kills it outright.
	dummy.max_health = 9999
	dummy.exposed_finisher_kills = false
	if radius > 0.0:
		dummy.body_radius = radius
		dummy.body_height = radius * 2.0
		# A heavy body hardly staggers.
		dummy.stagger_scale = 0.35
		dummy.type_color = Color(1.0, 0.45, 0.2)
	dummy.position = at
	add_child(dummy)
	if radius > 0.0:
		_resize(dummy.get_node("CollisionShape3D") as CollisionShape3D, radius)
		_resize(dummy.get_node("Hitbox/CollisionShape3D") as CollisionShape3D, radius)
	# Nothing it touches is hurt: this is a stand, not a fight.
	(dummy.get_node("Hitbox") as Area3D).monitoring = false
	# Its sonar echo stays as bright as its outline, so the reveals that keep
	# it hittable do not make it blink.
	var body := dummy.get_node("Body") as CreatureBody
	body.echo_start_energy = body.outline_energy
	body.echo_end_energy = body.outline_energy
	dummies.append(dummy)
	_starts.append(at)


func _resize(shape_node: CollisionShape3D, radius: float) -> void:
	var sphere := shape_node.shape as SphereShape3D
	if sphere:
		var bigger := SphereShape3D.new()
		bigger.radius = radius
		shape_node.shape = bigger
		shape_node.position.y = radius
		return
	var cylinder := shape_node.shape as CylinderShape3D
	if cylinder:
		var wider := CylinderShape3D.new()
		wider.radius = radius * 1.1
		wider.height = radius * 3.0
		shape_node.shape = wider
		shape_node.position.y = radius


func _build_info() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Info"
	add_child(layer)
	_info = Label.new()
	_info.position = Vector2(16.0, 12.0)
	_info.modulate = Color(0.6, 0.8, 0.9, 0.7)
	layer.add_child(_info)
