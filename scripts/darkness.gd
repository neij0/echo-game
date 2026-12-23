class_name Darkness
extends WorldEnvironment
## The darkness of the 3D world: a black background, a near-zero ambient light
## on everything (so creatures and characters are only seen by real lights and
## reveals), volumetric fog that the lights shine into, and the glow of
## everything brighter than glow_threshold (sonar lines, rims, eyes).
## World ambient: the world's own faint deep-blue light from the far surface,
## uniform on every level surface (floor, rock, outer rock; the materials are
## registered with register_material), sinking into darkness with distance
## from the camera's focus like fog (shaders/world_ambient.gdshaderinc). So the
## floor and rock silhouettes on screen read faintly while the far layout
## stays black: the pulse is still the way to see it. Values from the
## WorldConfig (apply_world), a share per stage (StageDefinition.
## world_ambient_scale, apply_stage). The Brightness setting (Game.brightness,
## a narrow range) scales both ambients a little.
## An AtmosphereLook (apply_atmosphere, handed over by Atmosphere) changes the
## hues, the glow and the grade; without one everything here is as exported.

## Steps of the grade's curve (AtmosphereLook.grade).
const GRADE_STEPS: int = 1024

@export_group("Ambient")
## The far ambient on everything (characters, creatures): near zero on purpose.
@export var ambient_color: Color = Color(0.1, 0.18, 0.32)
@export var ambient_energy: float = 0.0294

@export_group("World Ambient")
## Set from the WorldConfig (world_ambient_*) when a world is applied.
@export var world_color: Color = Color(0.14, 0.26, 0.62)
@export var world_energy: float = 0.42
## Distance from the camera's focus (world units, on the floor) where the fog
## starts / where the world ambient has sunk into darkness.
@export var world_fog_begin: float = 9.0
@export var world_fog_end: float = 22.0
## Off = no world ambient (a debug comparison: level test key L).
@export var world_enabled: bool = true

@export_group("Fog")
@export var fog_enabled: bool = true
@export var fog_density: float = 0.05
@export var fog_color: Color = Color(0.35, 0.55, 0.8)
## 0 = light spreads evenly in the fog, towards 1 = it glows round the lights.
@export_range(-0.9, 0.9) var fog_anisotropy: float = 0.5
## How far from the camera the fog is computed (the camera is far away).
@export var fog_length: float = 96.0

@export_group("Glow")
@export var glow_enabled: bool = true
## Colours above this brightness glow. 1.0 = only HDR (over-bright) colours.
@export var glow_threshold: float = 1.0
@export var glow_intensity: float = 0.9
@export var glow_bloom: float = 0.08

## 0-1: share taken off the ambient on top of everything (a boss phase
## darkens its arena; set_extra_darkness, "darkness" group).
var extra_darkness: float = 0.0
## Share of the world ambient this stage uses (apply_stage).
var stage_scale: float = 1.0
var _materials: Array[ShaderMaterial] = []
## The look shown (null = none) and its world ambient colour.
var _look: AtmosphereLook
var _look_world_color: Color
var _grade_image: Image
var _grade_texture: ImageTexture
## The grade values the curve texture holds.
var _grade_key: Array = []


func _ready() -> void:
	add_to_group("stage_listeners")
	add_to_group("world_listeners")
	add_to_group("darkness")
	add_to_group("atmosphere_listeners")
	environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color.BLACK
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_enabled = glow_enabled
	environment.glow_intensity = glow_intensity
	environment.glow_bloom = glow_bloom
	environment.glow_hdr_threshold = glow_threshold
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	environment.volumetric_fog_enabled = fog_enabled
	environment.volumetric_fog_density = fog_density
	environment.volumetric_fog_albedo = fog_color
	environment.volumetric_fog_anisotropy = fog_anisotropy
	environment.volumetric_fog_length = fog_length
	environment.volumetric_fog_ambient_inject = 0.0
	_apply_ambient()


## Called (via the "darkness" group), e.g. by the Angler's last phase; 0 = off.
func set_extra_darkness(amount: float) -> void:
	extra_darkness = clampf(amount, 0.0, 1.0)


## Called (via the "stage_listeners" group) by StageManager.
func apply_stage(stage: StageDefinition) -> void:
	ambient_color = stage.ambient_color
	stage_scale = stage.world_ambient_scale


## Called (via the "world_listeners" group) when a world is applied.
func apply_world(world: WorldConfig) -> void:
	world_color = world.world_ambient_color
	world_energy = world.world_ambient_energy
	world_fog_begin = world.world_ambient_fog_begin
	world_fog_end = world.world_ambient_fog_end
	if _look:
		apply_atmosphere(_look)


## A level surface material (a shader including world_ambient.gdshaderinc)
## that takes the world ambient.
func register_material(material: ShaderMaterial) -> void:
	if not material in _materials:
		_materials.append(material)
	_push(material, _focus())


static func find(tree: SceneTree) -> Darkness:
	return tree.get_first_node_in_group("darkness") as Darkness


func _process(_delta: float) -> void:
	_apply_ambient()
	var focus: Vector3 = _focus()
	for material: ShaderMaterial in _materials:
		_push(material, focus)


## The world ambient's energy right now (brightness, stage, boss darkness).
func get_world_energy() -> float:
	if not world_enabled:
		return 0.0
	return world_energy * (_look.world_share if _look else 1.0) * stage_scale * _brightness() * (1.0 - extra_darkness)


func _push(material: ShaderMaterial, focus: Vector3) -> void:
	material.set_shader_parameter("world_ambient_color", _look_world_color if _look else world_color)
	material.set_shader_parameter("world_ambient_energy", get_world_energy())
	material.set_shader_parameter("world_ambient_focus", focus)
	material.set_shader_parameter("world_ambient_fog_begin", world_fog_begin * (_look.world_fog_begin_share if _look else 1.0))
	material.set_shader_parameter("world_ambient_fog_end", world_fog_end * (_look.world_fog_end_share if _look else 1.0))


## Called (via the "atmosphere_listeners" group) by Atmosphere; null = back to
## the exported values.
func apply_atmosphere(look: AtmosphereLook) -> void:
	_look = look
	if look:
		_look_world_color = AtmosphereLook.match_luminance(look.world_tint, world_color)
	environment.volumetric_fog_albedo = AtmosphereLook.match_luminance(look.fog_tint, fog_color) if look else fog_color
	environment.volumetric_fog_anisotropy = look.fog_anisotropy if look else fog_anisotropy
	environment.glow_intensity = look.glow_intensity if look else glow_intensity
	environment.glow_bloom = look.glow_bloom if look else glow_bloom
	environment.glow_hdr_threshold = look.glow_threshold if look else glow_threshold
	environment.adjustment_saturation = look.saturation if look else 1.0
	var curve: bool = look != null and look.has_curve()
	environment.adjustment_color_correction = _grade_curve(look) if curve else null
	environment.adjustment_enabled = curve or (look != null and look.saturation != 1.0)
	var focus: Vector3 = _focus()
	for material: ShaderMaterial in _materials:
		_push(material, focus)


## Writes this node's own values into a look (Atmosphere.own_look).
func describe_atmosphere(own: AtmosphereLook) -> void:
	own.world_tint = world_color
	own.fog_tint = fog_color
	own.fog_anisotropy = fog_anisotropy
	own.glow_intensity = glow_intensity
	own.glow_bloom = glow_bloom
	own.glow_threshold = glow_threshold


## The look's grade as a curve per channel (the tonemapper's own colour
## correction: no extra pass). Looked up with the sRGB value; a float texture
## is read back as linear, so linear is what it holds. Float, so the dark end
## keeps its steps.
func _grade_curve(look: AtmosphereLook) -> ImageTexture:
	var key: Array = [look.contrast, look.contrast_pivot, look.shadow_tint, look.shadow_range]
	if _grade_texture and key == _grade_key:
		return _grade_texture
	_grade_key = key
	if _grade_image == null:
		_grade_image = Image.create(GRADE_STEPS, 1, false, Image.FORMAT_RGBAF)
	for i: int in GRADE_STEPS:
		# A texel is read at its middle; the first one is black, so black stays
		# black (many steps, or the faintest rock would sink into it).
		var x: float = (float(i) + 0.5) / float(GRADE_STEPS) if i > 0 else 0.0
		_grade_image.set_pixel(i, 0, look.grade(x).srgb_to_linear())
	if _grade_texture == null:
		_grade_texture = ImageTexture.create_from_image(_grade_image)
	else:
		_grade_texture.update(_grade_image)
	return _grade_texture


## The camera's focus (the fog is measured from it), else the players' middle.
func _focus() -> Vector3:
	if not is_inside_tree():
		return Vector3.ZERO
	var camera := get_tree().get_first_node_in_group("shared_camera") as SharedCamera
	if camera:
		return camera.get_focus()
	var players: Array[Player] = Players.all(get_tree())
	if players.is_empty():
		return Vector3.ZERO
	var sum := Vector3.ZERO
	for player: Player in players:
		sum += player.global_position
	return sum / players.size()


func _apply_ambient() -> void:
	environment.ambient_light_color = ambient_color
	environment.ambient_light_energy = ambient_energy * _brightness() * (1.0 - extra_darkness)


func _brightness() -> float:
	# Looked up by path, so tools that run without autoloads can load this.
	var game := get_node_or_null("/root/Game") as GameState
	return game.brightness if game else 1.0
