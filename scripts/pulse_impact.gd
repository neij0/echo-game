class_name PulseImpact
extends Node3D
## One pulse leaving its source, in the look of a PulseImpactStyle: the core
## gathers light for a moment, then a translucent shell rides the sonar's front
## outward and fades. Created by Sonar.add_pulse, removes itself when it is
## over. The shell is drawn before the characters and creatures (render
## priority), so it never covers one, and rock hides it.
## The source (optional) answers get_pulse_core() -> Vector3 (where the energy
## is, followed while it gathers) and get_pulse_light_mask() -> int (the render
## layers the light may reach, so a source is not burnt out by its own flash).

const CORE_SHADER: Shader = preload("res://shaders/pulse_core.gdshader")
const SHELL_SHADER: Shader = preload("res://shaders/pulse_shell.gdshader")
## Behind every character (0), after the ripple pass (-10).
const SHELL_PRIORITY: int = -5
## Over the character's body (0) and face (1).
const CORE_PRIORITY: int = 2

## Shared by every pulse.
static var _quad: QuadMesh
static var _sphere: SphereMesh

var _style: PulseImpactStyle
var _source: Node3D
var _origin: Vector3
var _core: Vector3
var _speed: float = 1.0
var _reach: float = 1.0
var _age: float = 0.0
var _core_material: ShaderMaterial
var _shell_material: ShaderMaterial
var _core_quad: MeshInstance3D
var _shell: MeshInstance3D
var _light: OmniLight3D


## origin: where the sonar's front starts; core_height: the height of the core
## when there is no source; speed: the front's (units / s).
func setup(style: PulseImpactStyle, source: Node3D, origin: Vector3, core_height: float, speed: float, max_radius: float) -> void:
	_style = style
	_source = source
	_origin = origin
	_core = Vector3(origin.x, core_height, origin.z)
	_speed = speed
	_reach = minf(style.shell_reach, max_radius)


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# After the body that carries the core, so the glint never trails it.
	process_priority = 10
	_build_shapes()
	_core_material = _material(CORE_SHADER, CORE_PRIORITY)
	_core_quad = _add_mesh(_quad, _core_material)
	_shell_material = _material(SHELL_SHADER, SHELL_PRIORITY)
	_shell_material.set_shader_parameter("edge_power", _style.edge_power)
	_shell_material.set_shader_parameter("echo_at", _style.echo_at)
	_shell_material.set_shader_parameter("echo_share", _style.echo_share)
	_shell_material.set_shader_parameter("shimmer", _style.shimmer)
	_shell = _add_mesh(_sphere, _shell_material)
	_light = OmniLight3D.new()
	_light.light_color = _style.color.lerp(_style.edge_color, 0.5)
	_light.omni_range = _style.light_range
	_light.shadow_enabled = true
	if is_instance_valid(_source) and _source.has_method("get_pulse_light_mask"):
		_light.light_cull_mask = _source.call("get_pulse_light_mask")
	add_child(_light)
	_show()


func _process(delta: float) -> void:
	_age += delta
	if _age >= get_duration():
		queue_free()
		return
	_show()


## Seconds until nothing of it is left.
func get_duration() -> float:
	return maxf(_style.gather_time + maxf(_style.glint_time, _style.light_time), _reach / maxf(_speed, 0.01))


## Radius of the shell now: out of the core, then on the sonar's front.
func get_shell_radius() -> float:
	var since: float = _age - _style.gather_time
	if since <= 0.0:
		return 0.0
	return minf(_age * _speed, _reach) * smoothstep(0.0, 1.0, minf(since / maxf(_style.catch_up_time, 0.001), 1.0))


func _show() -> void:
	if is_instance_valid(_source) and _source.has_method("get_pulse_core"):
		_core = _source.call("get_pulse_core")
	var gather: float = clampf(_age / maxf(_style.gather_time, 0.001), 0.0, 1.0)
	var since: float = maxf(_age - _style.gather_time, 0.0)
	# The core: a ring closing on it, a glint that dies away after the release.
	var glint: float = gather * gather if since <= 0.0 else pow(maxf(1.0 - since / maxf(_style.glint_time, 0.001), 0.0), 2.0)
	_core_quad.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * _style.gather_radius), _core)
	_core_quad.visible = glint > 0.0 or since <= 0.0
	_core_material.set_shader_parameter("ring_at", 1.0 - gather)
	_core_material.set_shader_parameter("ring_energy", _style.ring_energy * sin(gather * PI))
	_core_material.set_shader_parameter("glint_size", _style.glint_radius / maxf(_style.gather_radius, 0.01))
	_core_material.set_shader_parameter("glint_energy", _style.glint_energy * glint)
	# The shell: thin and clear, gone at its reach.
	var radius: float = get_shell_radius()
	var left: float = 1.0 - radius / maxf(_reach, 0.01)
	_shell.visible = radius > 0.05 and left > 0.0
	if _shell.visible:
		var middle := Vector3(_origin.x, _core.y * left, _origin.z)
		_shell.global_transform = Transform3D(Basis.from_scale(Vector3(radius, radius * _style.shell_flatness, radius)), middle)
		var strength: float = left * smoothstep(0.0, 0.6, radius)
		_shell_material.set_shader_parameter("edge_energy", _style.edge_energy * strength)
		_shell_material.set_shader_parameter("fill_energy", _style.fill_energy * strength)
	_light.global_position = _core + Vector3.UP * _style.light_lift
	_light.light_energy = _style.light_energy * (gather * gather if since <= 0.0
		else pow(maxf(1.0 - since / maxf(_style.light_time, 0.001), 0.0), 2.0))


static func _build_shapes() -> void:
	if _quad:
		return
	_quad = QuadMesh.new()
	_quad.size = Vector2.ONE * 2.0
	_sphere = SphereMesh.new()
	_sphere.radius = 1.0
	_sphere.height = 2.0
	_sphere.radial_segments = 64
	_sphere.rings = 24


func _material(shader: Shader, priority: int) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.render_priority = priority
	material.set_shader_parameter("color", _style.color)
	material.set_shader_parameter("edge_color", _style.edge_color)
	return material


func _add_mesh(shape: Mesh, material: ShaderMaterial) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part
