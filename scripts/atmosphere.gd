class_name Atmosphere
extends Node
## Shows an AtmosphereLook and blends between looks: `look` for the whole
## level, or the look of the AtmosphereZone the shared camera's focus is in
## (both players share one camera, so the middle between them decides, never
## one player alone). It draws nothing itself: Darkness, Sonar and
## LevelBuilder ("atmosphere_listeners": apply_atmosphere(look)) show the
## values with what they already have; null gives them their own values back.
## Nothing set (the default) = the game exactly as it is without this node.
## A zone is entered / left only `hysteresis` past its border, so players
## hovering on it do not flip the look; a change starts from whatever is on
## screen at that moment, so turning back halfway never jumps. A new level or
## a restart (built behind the black fade) shows its look at once.

const SCREEN_SHADER: Shader = preload("res://shaders/atmosphere_screen.gdshader")

## null = the game's own look.
@export var look: AtmosphereLook
@export var zones: Array[AtmosphereZone] = []
## Seconds from one look to the next.
@export_range(0.1, 10.0) var transition_time: float = 2.2
## World units past a zone's border before the look changes.
@export var hysteresis: float = 1.5
## Canvas layer of the optional vignette / grain (the HUD is above it).
@export var screen_layer: int = 1

var _builder: LevelBuilder
var _zone: AtmosphereZone
var _target: AtmosphereLook
var _progress: float = 1.0
var _snap: bool = true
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


## The look shown or being faded to (null = the game's own).
func get_target() -> AtmosphereLook:
	return _target


func is_blending() -> bool:
	return _progress < 1.0


## Shows the look of the current place at once on the next frame.
func snap() -> void:
	_snap = true


## Shows the look of the current place now (also while the game is paused).
func apply_now() -> void:
	_snap = true
	_process(0.0)


## The game's own values as a look (what a blend from or to "none" uses).
func own_look() -> AtmosphereLook:
	var own := AtmosphereLook.new()
	get_tree().call_group("atmosphere_listeners", "describe_atmosphere", own)
	return own


func _process(delta: float) -> void:
	if _builder == null:
		_builder = get_tree().get_first_node_in_group("level") as LevelBuilder
		if _builder:
			_builder.level_built.connect(func(_index: int) -> void: snap())
	_zone = _find_zone()
	var wanted: AtmosphereLook = _zone.look if _zone else look
	if _snap:
		_snap = false
		_target = wanted
		_progress = 1.0
		_show(_target)
		return
	if wanted != _target:
		_from.set_blend(_look_on_screen(), _look_on_screen(), 0.0)
		_target = wanted
		_progress = 0.0
	if _progress >= 1.0:
		return
	_progress = minf(_progress + delta / maxf(transition_time, 0.01), 1.0)
	if _progress >= 1.0:
		_show(_target)
		return
	_shown.set_blend(_from, _target if _target else own_look(), smoothstep(0.0, 1.0, _progress))
	_show(_shown)


func _look_on_screen() -> AtmosphereLook:
	if _progress < 1.0:
		return _shown
	return _target if _target else own_look()


## Hands a look (null = none) to everything that shows it.
func _show(shown: AtmosphereLook) -> void:
	get_tree().call_group("atmosphere_listeners", "apply_atmosphere", shown)
	_update_screen(shown)


func _find_zone() -> AtmosphereZone:
	if zones.is_empty() or _builder == null or _builder.world == null:
		return null
	var camera: SharedCamera = SharedCamera.find(get_tree())
	if camera == null:
		return null
	var room: float = _builder.world.room_size
	var focus: Vector2 = _builder.to_plan(camera.get_focus()) / room
	var margin: float = 0.0 if _snap else hysteresis / maxf(room * _builder.world.units_per_pixel, 0.01)
	if _zone in zones and _belongs(_zone) and _zone.contains(focus, margin):
		return _zone
	for zone: AtmosphereZone in zones:
		if _belongs(zone) and zone.contains(focus, -margin):
			return zone
	return null


func _belongs(zone: AtmosphereZone) -> bool:
	return zone != null and (zone.level_index < 0 or zone.level_index == _builder.global_level_index)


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
