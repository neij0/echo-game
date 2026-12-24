class_name KillBurst
extends Node3D
## Exposed kills, in the look of a KillBurstStyle. The ring lies on the floor
## and is drawn behind the characters; the embers are hidden by whatever stands
## in front of them. A fixed number of slots: many kills at once reuse the
## oldest one and nothing piles up.

const RING_SHADER: Shader = preload("res://shaders/kill_ring.gdshader")
## Behind every character (0), like the shell of a pulse.
const RING_PRIORITY: int = -4

@export var style: KillBurstStyle
@export var slots: int = 6
## Height of the ring above the floor and of the embers' start.
@export var ring_height: float = 0.05
@export var ember_height: float = 0.45

var _rings: Array[MeshInstance3D] = []
var _materials: Array[ShaderMaterial] = []
var _embers: Array[GPUParticles3D] = []
var _ages: PackedFloat32Array = PackedFloat32Array()
var _next: int = 0


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if style == null:
		return
	var mesh := PlaneMesh.new()
	mesh.size = Vector2.ONE * 2.0
	for i: int in slots:
		var material := ShaderMaterial.new()
		material.shader = RING_SHADER
		material.render_priority = RING_PRIORITY
		material.set_shader_parameter("color", style.color)
		var ring := MeshInstance3D.new()
		ring.name = "Ring%d" % i
		ring.mesh = mesh
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		add_child(ring)
		_rings.append(ring)
		_materials.append(material)
		_embers.append(_add_embers(i))
		_ages.append(-1.0)


func burst(at: Vector3) -> void:
	if style == null:
		return
	var slot: int = _next
	_next = (_next + 1) % _rings.size()
	_ages[slot] = 0.0
	_rings[slot].global_position = Vector3(at.x, ring_height, at.z)
	_embers[slot].global_position = Vector3(at.x, ember_height, at.z)
	_embers[slot].restart()
	_embers[slot].emitting = true
	_show_ring(slot)


## Kills whose ring still shows (tests).
func get_active_count() -> int:
	var count: int = 0
	for age: float in _ages:
		count += 1 if age >= 0.0 else 0
	return count


func _process(delta: float) -> void:
	for i: int in _ages.size():
		if _ages[i] < 0.0:
			continue
		_ages[i] += delta
		if _ages[i] >= style.ring_time:
			_ages[i] = -1.0
		_show_ring(i)


func _show_ring(slot: int) -> void:
	_rings[slot].visible = _ages[slot] >= 0.0
	if _ages[slot] < 0.0:
		return
	var t: float = _ages[slot] / maxf(style.ring_time, 0.001)
	_rings[slot].scale = Vector3.ONE * lerpf(style.ring_from, style.ring_to, 1.0 - (1.0 - t) * (1.0 - t))
	_materials[slot].set_shader_parameter("energy", style.ring_energy * (1.0 - t))


func _add_embers(index: int) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = "Embers%d" % index
	particles.one_shot = true
	particles.emitting = false
	particles.local_coords = false
	particles.explosiveness = 0.9
	particles.amount = maxi(style.ember_count, 1)
	particles.lifetime = maxf(style.ember_time, 0.01)
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad := QuadMesh.new()
	quad.size = Vector2(style.ember_size * 0.4, style.ember_size)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = style.ember_texture
	material.disable_fog = true
	material.disable_receive_shadows = true
	quad.material = material
	particles.draw_pass_1 = quad
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.22
	process.direction = Vector3.UP
	process.spread = 75.0
	process.gravity = Vector3.UP * style.ember_rise
	process.initial_velocity_min = style.ember_speed_min
	process.initial_velocity_max = style.ember_speed_max
	process.damping_min = 2.0
	process.damping_max = 4.0
	process.scale_min = 0.6
	process.scale_max = 1.2
	process.particle_flag_align_y = true
	process.color = Color(style.ember_color.r * style.ember_energy, style.ember_color.g * style.ember_energy, style.ember_color.b * style.ember_energy)
	var ramp := Gradient.new()
	ramp.set_color(0, Color.WHITE)
	ramp.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var ramp_texture := GradientTexture1D.new()
	ramp_texture.gradient = ramp
	process.color_ramp = ramp_texture
	particles.process_material = process
	add_child(particles)
	return particles
