class_name Atmosphere
extends Node
## Shows the atmosphere of the place the players are in and blends from one to
## the next. A game-wide system: it knows no world. The looks and rules come
## from the world being played (WorldConfig.atmosphere, a WorldAtmosphere) and
## from the level (LevelDefinition.atmosphere): one zone per room, plus local
## ones. A world without any keeps its own baseline: null is handed over and
## every system uses its own values.
## The shared camera's focus decides (both players share one camera, so the
## middle between them counts, never one player alone). This node draws nothing
## itself: Darkness, Sonar and LevelBuilder ("atmosphere_listeners":
## apply_atmosphere(look)) show the values with what they already have.
## A zone is entered only `hysteresis` past its border and kept until another
## one is, so players hovering on a border (or a middle over solid rock) do not
## flip the look; a change starts from whatever is on screen at that moment, so
## turning back halfway never jumps. A new level or a restart (built behind the
## black fade) shows its look at once and forgets which secrets were found.
## A secret zone (AtmosphereZone.secret) does not exist here until a player is
## discovery_depth inside it.

const SCREEN_SHADER: Shader = preload("res://shaders/atmosphere_screen.gdshader")

## Off = the world's and level's own atmosphere is ignored and `look` (or
## `zones`) below is shown instead (look-dev tools and tests).
@export var follow_world: bool = true:
	set(value):
		follow_world = value
		_place_known = false
## Only with follow_world off. null = the world's baseline.
@export var look: AtmosphereLook
@export var zones: Array[AtmosphereZone] = []
## Seconds from one look to the next.
@export_range(0.1, 10.0) var transition_time: float = 2.2
## The longest step of a blend (seconds): a frame that took long (a level's
## navigation, a window dragged) must not make the look jump.
@export var longest_step: float = 0.05
## World units past a zone's border before the look changes.
@export var hysteresis: float = 1.5
## World units a player must be inside a secret zone for it to be found (past
## the doorway's rock band).
@export var discovery_depth: float = 4.0
## Canvas layer of the optional vignette / grain (the HUD is above it).
@export var screen_layer: int = 1

var _builder: LevelBuilder
var _place_known: bool = false
var _level: LevelDefinition
var _world: WorldConfig
var _found: Array[AtmosphereZone] = []
var _zone: AtmosphereZone
var _target: AtmosphereLook
var _progress: float = 1.0
var _snap: bool = true
## After a snap: the camera may still be on its way to the players (a level
## start), so their own middle decides until it has arrived.
var _arriving: bool = true
## The look on screen while one is shown, and where the running change began.
var _shown: AtmosphereLook = AtmosphereLook.new()
var _from: AtmosphereLook = AtmosphereLook.new()
var _screen: CanvasLayer
var _screen_material: ShaderMaterial


func _ready() -> void:
	add_to_group("atmosphere")
	# After the camera, so its focus is this frame's.
	process_priority = 10


static func find(tree: SceneTree) -> Atmosphere:
	return tree.get_first_node_in_group("atmosphere") as Atmosphere if tree else null


## The zone shown or being faded to (null = none).
func get_zone() -> AtmosphereZone:
	return _zone


## The look shown or being faded to (null = the world's baseline).
func get_target() -> AtmosphereLook:
	return _target


## How much brighter a sensed creature is drawn in the look on screen
## (AtmosphereLook.sensed_gain, also halfway through a change).
func get_sensed_gain() -> float:
	if _progress < 1.0:
		return _shown.sensed_gain
	return _target.sensed_gain if _target else 1.0


func is_blending() -> bool:
	return _progress < 1.0


## False only for a secret zone nobody has been in yet.
func is_known(zone: AtmosphereZone) -> bool:
	return not zone.secret or zone in _found


## Shows one look everywhere instead of the world's atmosphere (null = the
## world's baseline): look-dev tools and tests.
func show_only(shown: AtmosphereLook) -> void:
	follow_world = false
	zones = []
	look = shown


## Shows the look of the current place at once on the next frame.
func snap() -> void:
	_snap = true


## Shows the look of the current place now (also while the game is paused).
func apply_now() -> void:
	_snap = true
	_process(0.0)


## The world's own values as a look (what a blend from or to "none" uses).
func own_look() -> AtmosphereLook:
	var own := AtmosphereLook.new()
	get_tree().call_group("atmosphere_listeners", "describe_atmosphere", own)
	return own


func _process(delta: float) -> void:
	_read_place()
	_find_secrets()
	_zone = _find_zone()
	var wanted: AtmosphereLook = _zone.look if _zone else (null if follow_world else look)
	if _snap:
		_snap = false
		_arriving = true
		_target = wanted
		_progress = 1.0
		_show(_target)
		return
	if wanted != _target:
		var now: AtmosphereLook = _look_on_screen()
		_from.set_blend(now, now, 0.0)
		_target = wanted
		_progress = 0.0
	if _progress >= 1.0:
		return
	_progress = minf(_progress + minf(delta, longest_step) / maxf(transition_time, 0.01), 1.0)
	if _progress >= 1.0:
		_show(_target)
		return
	_shown.set_blend(_from, _target if _target else own_look(), smoothstep(0.0, 1.0, _progress))
	_show(_shown)


## The zones of the level that is built now (follow_world).
func _read_place() -> void:
	if _builder == null:
		_builder = get_tree().get_first_node_in_group("level") as LevelBuilder
		if _builder == null:
			return
		_builder.level_built.connect(_on_level_built)
	if not follow_world or (_place_known and _builder.world == _world and _builder.get_definition() == _level):
		return
	_place_known = true
	_world = _builder.world
	_level = _builder.get_definition()
	_found.clear()
	zones = _world.atmosphere.build_zones(_level) if _world and _world.atmosphere else ([] as Array[AtmosphereZone])


func _on_level_built(_index: int) -> void:
	_place_known = false
	_found.clear()
	_zone = null
	snap()


func _look_on_screen() -> AtmosphereLook:
	if _progress < 1.0:
		return _shown
	return _target if _target else own_look()


## Hands a look (null = none) to everything that shows it.
func _show(shown: AtmosphereLook) -> void:
	get_tree().call_group("atmosphere_listeners", "apply_atmosphere", shown)
	_update_screen(shown)


## Marks the secret zones a player has gone into.
func _find_secrets() -> void:
	for zone: AtmosphereZone in zones:
		if not zone.secret or zone in _found:
			continue
		for player: Player in Players.all(get_tree()):
			if zone.contains(_to_rooms(player.global_position), -_to_room_share(discovery_depth)):
				_found.append(zone)
				break


## The first zone in the list that has the focus (local zones come first); the
## one shown is left only for another one, not at its border.
func _find_zone() -> AtmosphereZone:
	if zones.is_empty() or _builder == null or _builder.world == null:
		return null
	var players: Array[Player] = Players.all(get_tree())
	var camera: SharedCamera = SharedCamera.find(get_tree())
	if camera == null or players.is_empty():
		return _zone if _zone in zones else null
	var focus: Vector2 = _to_rooms(camera.get_focus())
	if _snap or _arriving:
		var middle := Vector3.ZERO
		for player: Player in players:
			middle += player.global_position / players.size()
		_arriving = focus.distance_to(_to_rooms(middle)) > _to_room_share(hysteresis)
		if _snap or _arriving:
			focus = _to_rooms(middle)
	var margin: float = 0.0 if _snap else _to_room_share(hysteresis)
	for zone: AtmosphereZone in zones:
		if is_known(zone) and zone.contains(focus, margin if zone == _zone else -margin):
			return zone
	return _zone if _zone in zones else null


## A floor position in rooms of the level's grid.
func _to_rooms(at: Vector3) -> Vector2:
	return _builder.to_plan(at) / _builder.world.room_size


func _to_room_share(units: float) -> float:
	return units / maxf(_builder.world.room_size * _builder.world.units_per_pixel, 0.01)


## The optional vignette and grain: one multiplied rectangle over the world,
## which exists only while a look uses it.
func _update_screen(shown: AtmosphereLook) -> void:
	var wanted: bool = shown != null and (shown.vignette > 0.0 or shown.grain > 0.0)
	if not wanted:
		if _screen:
			_screen.queue_free()
			_screen = null
		return
	if _screen == null:
		_screen = CanvasLayer.new()
		_screen.name = "Screen"
		_screen.layer = screen_layer
		var rect := ColorRect.new()
		rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_screen_material = ShaderMaterial.new()
		_screen_material.shader = SCREEN_SHADER
		rect.material = _screen_material
		_screen.add_child(rect)
		add_child(_screen)
	_screen_material.set_shader_parameter("vignette", shown.vignette)
	_screen_material.set_shader_parameter("vignette_start", shown.vignette_start)
	_screen_material.set_shader_parameter("grain", shown.grain)
