class_name SlashVfx
extends Node3D
## The look of the Guardian's sword slash, in the four stages of the VFX guide
## (docs/vfx_style_guide.md, section 3a). The SwordAbility owns the swing and
## tells this node where the blade is; this node owns nothing but the look,
## and it is the only slash visual there is.
##
## The arc is one crescent lying in the plane the sword swings in: nearly the
## ground plane, tipped style.tilt_degrees towards the camera, so in the
## tilted view it reads as an ellipse sweeping round the Guardian. Its outer
## rim is exactly the blade's reach, it comes to a point at the tail and is
## widest near the leading edge, and it is near-white at the rim, gold just
## inside it and transparent further in (shaders/slash_arc.gdshader).
##
## anticipation: show_windup() puts a faint, thin crescent over the stretch
##   the arc is about to sweep (the finisher's wind-up);
## release: start_swing() starts the arc's own clock, show_swing() sweeps the
##   leading edge with the blade, with a glint and a few sparks at its tip;
## impact: impact() throws sparks out of the contact point and puts a short
##   flash on the floor there;
## fade: the trail is dissolved from behind by a scrolling noise and the whole
##   arc is gone after life_quick / life_finisher seconds, whether or not the
##   swing is still playing.
##
## Every colour, size and time is in the SlashStyle resource
## (vfx/guardian_slash.tres); the sprites are Kenney Particle Pack (CC0).
## Sound stays with the sword (no new sounds are added here).

const ARC_SHADER: Shader = preload("res://shaders/slash_arc.gdshader")

@export var style: SlashStyle

@export_group("Parts")
## The arc (crescent, tip glint, edge sparks) and the impact sparks can be
## switched off on their own (tools/combat_feel_test.tscn compares them).
@export var arc_enabled: bool = true
@export var sparks_enabled: bool = true

@export_group("Pools")
## How many impacts can be seen at once (sparks and floor flashes).
@export var impact_slots: int = 4
## Height above the floor the impact sparks are thrown from.
@export var spark_height: float = 0.5

var _arc: MeshInstance3D
var _arc_mesh: ImmediateMesh
var _arc_material: ShaderMaterial
var _tip: MeshInstance3D
var _tip_material: StandardMaterial3D
var _edge_sparks: GPUParticles3D
var _sparks: Array[GPUParticles3D] = []
var _flashes: Array[MeshInstance3D] = []
var _flash_materials: Array[StandardMaterial3D] = []
var _flash_ages: PackedFloat32Array = PackedFloat32Array()
var _next_slot: int = 0
## The arc as it was last given (empty = nothing to draw). It is drawn again
## every frame, so it finishes its life even once the swing has ended.
var _shown: Dictionary = {}
## Seconds since the sweep started, and how long the arc lives (0 = no clock:
## the wind-up stays until the release replaces it). Once the life is up the
## arc is done for this swing: the sword may still be swinging (the hit is
## longer than the arc), and show_swing must not bring it back.
var _age: float = 0.0
var _life: float = 0.0
var _alive: bool = false
var _scroll: float = 0.0
var _sweeping: bool = false


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	global_transform = Transform3D.IDENTITY
	_build()


func _process(delta: float) -> void:
	_update_flashes(delta)
	if style:
		_scroll += delta * style.noise_scroll
	if _shown.is_empty():
		return
	if _life > 0.0:
		_age += delta
		if _age >= _life:
			clear()
			return
	_draw()


## Anticipation: the stretch the coming arc will sweep, very faint and thin.
func show_windup(origin: Vector3, from_angle: float, to_angle: float, reach: float,
		is_finisher: bool, height: float) -> void:
	if style == null or not arc_enabled:
		clear()
		return
	var share: float = clampf(style.windup_share, 0.0, 1.0)
	_shown = {"origin": origin, "from": from_angle,
		"to": from_angle + (to_angle - from_angle) * share, "reach": reach,
		"alpha": style.windup_alpha, "boost": 1.0, "height": height,
		"width_scale": style.finisher_width_scale if is_finisher else 1.0}
	_age = 0.0
	_life = 0.0
	_alive = true
	_set_sweeping(false)


## Release: the blade starts moving. The arc gets its own clock here, so it
## lives exactly life_quick / life_finisher seconds however long the hit runs.
func start_swing(is_finisher: bool) -> void:
	if style == null or not arc_enabled:
		return
	_age = 0.0
	_life = maxf(style.life_finisher if is_finisher else style.life_quick, 0.01)
	_alive = true
	_set_sweeping(true)


## Release: the crescent from the start of the arc to where the blade is now.
func show_swing(origin: Vector3, from_angle: float, blade_angle: float, reach: float,
		is_finisher: bool, height: float) -> void:
	if style == null or not arc_enabled:
		clear()
		return
	if not _alive:
		# The arc has already lived its life; the rest of this hit shows none.
		return
	_shown = {"origin": origin, "from": from_angle, "to": blade_angle, "reach": reach,
		"alpha": style.band_alpha, "boost": style.finisher_boost if is_finisher else 1.0,
		"height": height,
		"width_scale": style.finisher_width_scale if is_finisher else 1.0}


## The swing is over: the leading edge stops shedding sparks, the arc runs out
## its own life (the dissolve) from where it stopped.
func end_swing() -> void:
	_set_sweeping(false)


## Impact: sparks out of the contact point along the blow, and a flash on the
## floor there. strength 0-1 (a quick slash to the heaviest hit).
func impact(at: Vector3, direction: Vector3, strength: float) -> void:
	if style == null or not sparks_enabled or _sparks.is_empty():
		return
	var amount: float = clampf(strength, 0.0, 1.0)
	var scale_up: float = lerpf(1.0, style.heavy_scale, amount)
	var slot: int = _next_slot
	_next_slot = (_next_slot + 1) % _sparks.size()
	var sparks: GPUParticles3D = _sparks[slot]
	var process := sparks.process_material as ParticleProcessMaterial
	var aim: Vector3 = Vector3(direction.x, 0.0, direction.z)
	process.direction = aim.normalized() if aim.length() > 0.001 else Vector3.FORWARD
	process.initial_velocity_min = style.spark_speed_min * scale_up
	process.initial_velocity_max = style.spark_speed_max * scale_up
	sparks.lifetime = maxf(style.spark_time * scale_up, 0.01)
	sparks.amount_ratio = clampf(lerpf(0.6, 1.0, amount), 0.1, 1.0)
	sparks.global_position = Vector3(at.x, spark_height, at.z)
	sparks.restart()
	sparks.emitting = true
	_flashes[slot].global_transform = _floor_transform(Vector3(at.x, 0.0, at.z),
		Vector3.RIGHT, style.flash_size * scale_up, spark_height * 0.5)
	_flashes[slot].visible = true
	_flash_ages[slot] = 0.0
	_flash_materials[slot].albedo_color = _flash_tint(1.0)


## Everything off at once (the player went down, the look was switched off).
func clear() -> void:
	_shown.clear()
	_age = 0.0
	_life = 0.0
	_alive = false
	_arc_mesh.clear_surfaces()
	_arc.visible = false
	_tip.visible = false
	_set_sweeping(false)


# --- The arc --------------------------------------------------------------------

func _draw() -> void:
	var origin: Vector3 = _shown["origin"]
	var from_angle: float = _shown["from"]
	var to_angle: float = _shown["to"]
	var reach: float = _shown["reach"]
	var height: float = _shown["height"]
	var base: Vector3 = origin + Vector3(0.0, height, 0.0)
	var axis: Vector3 = _screen_right()
	var tilt: float = deg_to_rad(style.tilt_degrees)
	_build_arc_mesh(base, axis, tilt, from_angle, to_angle, reach)
	_arc_material.set_shader_parameter("energy", style.energy * (_shown["boost"] as float))
	_arc_material.set_shader_parameter("erode", _age / _life if _life > 0.0 else 0.0)
	_arc_material.set_shader_parameter("scroll", _scroll)
	var lead: Vector3 = _arc_point(base, axis, tilt, to_angle, reach)
	_place_tip(lead)
	if _edge_sparks.emitting:
		_edge_sparks.global_position = lead


func _build_arc_mesh(base: Vector3, axis: Vector3, tilt: float, from_angle: float,
		to_angle: float, reach: float) -> void:
	_arc_mesh.clear_surfaces()
	var span: float = to_angle - from_angle
	var alpha: float = _shown["alpha"]
	var width: float = reach * style.width_ratio * (_shown["width_scale"] as float)
	_arc.visible = absf(span) > 0.0001 and alpha > 0.001 and width > 0.0001
	if not _arc.visible:
		return
	var steps: int = clampi(ceili(absf(span) / TAU * float(style.segments)), 4, 160)
	var gold: Color = style.color
	var hot: Color = style.edge_color
	var previous: PackedVector3Array = PackedVector3Array()
	var previous_colors: PackedColorArray = PackedColorArray()
	var previous_s: float = 0.0
	_arc_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in steps + 1:
		var s: float = float(i) / float(steps)
		var w: float = width * _width_profile(s)
		var a: float = alpha * smoothstep(0.0, style.trail_fade, s)
		var angle: float = from_angle + span * s
		var row := PackedVector3Array([
			_arc_point(base, axis, tilt, angle, reach),
			_arc_point(base, axis, tilt, angle, reach - w * style.core_share),
			_arc_point(base, axis, tilt, angle, reach - w)])
		var colors := PackedColorArray([
			Color(hot.r, hot.g, hot.b, a),
			Color(gold.r, gold.g, gold.b, a * style.body_alpha_share),
			Color(gold.r, gold.g, gold.b, 0.0)])
		if i > 0:
			for k: int in 2:
				var v0: float = float(k) * 0.5
				var v1: float = float(k + 1) * 0.5
				_triangle(previous[k], previous[k + 1], row[k + 1],
					previous_colors[k], previous_colors[k + 1], colors[k + 1],
					Vector2(previous_s, v0), Vector2(previous_s, v1), Vector2(s, v1))
				_triangle(previous[k], row[k + 1], row[k],
					previous_colors[k], colors[k + 1], colors[k],
					Vector2(previous_s, v0), Vector2(s, v1), Vector2(s, v0))
		previous = row
		previous_colors = colors
		previous_s = s
	_arc_mesh.surface_end()


## Width along the arc: a point at the tail, widest at widest_at, a little
## narrower again at the leading edge (a crescent, not a band).
func _width_profile(s: float) -> float:
	var peak: float = clampf(style.widest_at, 0.05, 0.95)
	if s <= peak:
		return smoothstep(0.0, 1.0, s / peak)
	return lerpf(1.0, style.lead_width_share, smoothstep(0.0, 1.0, (s - peak) / (1.0 - peak)))


## A point of the arc: on the floor plane round the base, then the whole
## plane tipped towards the camera about the screen's horizontal axis.
static func _arc_point(base: Vector3, axis: Vector3, tilt: float, angle: float, radius: float) -> Vector3:
	return base + (Vector3(cos(angle), 0.0, sin(angle)) * radius).rotated(axis, tilt)


## The floor direction that is "right" on the screen (the tilt's axis).
func _screen_right() -> Vector3:
	var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera == null:
		return Vector3.RIGHT
	var right: Vector3 = Vector3(camera.global_basis.x.x, 0.0, camera.global_basis.x.z)
	return right.normalized() if right.length() > 0.001 else Vector3.RIGHT


func _triangle(a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color,
		ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	_arc_mesh.surface_set_color(ca)
	_arc_mesh.surface_set_uv(ua)
	_arc_mesh.surface_add_vertex(a)
	_arc_mesh.surface_set_color(cb)
	_arc_mesh.surface_set_uv(ub)
	_arc_mesh.surface_add_vertex(b)
	_arc_mesh.surface_set_color(cc)
	_arc_mesh.surface_set_uv(uc)
	_arc_mesh.surface_add_vertex(c)


## A glint at the blade's tip, facing the camera.
func _place_tip(at: Vector3) -> void:
	var alpha: float = style.tip_alpha * (_shown["alpha"] as float) / maxf(style.band_alpha, 0.001)
	_tip.visible = alpha > 0.001 and style.tip_texture != null
	if not _tip.visible:
		return
	_tip.global_position = at
	_tip.scale = Vector3.ONE * style.tip_size
	_tip_material.albedo_color = Color(style.edge_color.r * style.energy,
		style.edge_color.g * style.energy, style.edge_color.b * style.energy, alpha)


## The sparks shed from the leading edge while it sweeps.
func _set_sweeping(on: bool) -> void:
	var wanted: bool = on and style != null and arc_enabled and style.edge_spark_count > 0
	if wanted == _sweeping:
		return
	_sweeping = wanted
	if wanted:
		_edge_sparks.restart()
	_edge_sparks.emitting = wanted


# --- Impact ---------------------------------------------------------------------

func _update_flashes(delta: float) -> void:
	for i: int in _flash_ages.size():
		if not _flashes[i].visible:
			continue
		_flash_ages[i] += delta
		var left: float = 1.0 - _flash_ages[i] / maxf(style.flash_time if style else 0.1, 0.001)
		if left <= 0.0:
			_flashes[i].visible = false
			continue
		_flash_materials[i].albedo_color = _flash_tint(left)


func _flash_tint(share: float) -> Color:
	var tint: Color = style.flash_color if style else Color.WHITE
	var alpha: float = (style.flash_alpha if style else 1.0) * share
	return Color(tint.r * 2.0, tint.g * 2.0, tint.b * 2.0, alpha)


## A quad lying on the floor at `height`, its own "up" (the image's bottom)
## pointing along `forward`.
func _floor_transform(at: Vector3, forward: Vector3, size: float, height: float) -> Transform3D:
	var along: Vector3 = Vector3(forward.x, 0.0, forward.z)
	along = along.normalized() if along.length() > 0.001 else Vector3.FORWARD
	var y_axis: Vector3 = -along
	var basis := Basis(y_axis.cross(Vector3.UP), y_axis, Vector3.UP).scaled(Vector3.ONE * size)
	return Transform3D(basis, Vector3(at.x, height, at.z))


# --- Build ----------------------------------------------------------------------

func _build() -> void:
	_build_arc()
	_tip = _add_quad("TipGlint", style.tip_texture if style else null, true)
	_tip_material = _tip.material_override as StandardMaterial3D
	_edge_sparks = _add_edge_sparks()
	for i: int in maxi(impact_slots, 1):
		_sparks.append(_add_sparks(i))
		var flash: MeshInstance3D = _add_quad("ImpactFlash%d" % i, style.flash_texture if style else null, false)
		_flashes.append(flash)
		_flash_materials.append(flash.material_override as StandardMaterial3D)
		_flash_ages.append(0.0)


func _build_arc() -> void:
	_arc_mesh = ImmediateMesh.new()
	_arc_material = ShaderMaterial.new()
	_arc_material.shader = ARC_SHADER
	_arc_material.render_priority = 10
	if style:
		_arc_material.set_shader_parameter("noise_texture", style.noise_texture)
		_arc_material.set_shader_parameter("noise_scale", style.noise_scale)
		_arc_material.set_shader_parameter("noise_strength", style.noise_strength)
		_arc_material.set_shader_parameter("tail_power", style.tail_power)
		_arc_material.set_shader_parameter("lead_erode", style.lead_erode)
		_arc_material.set_shader_parameter("edge_softness", style.edge_softness)
	_arc = MeshInstance3D.new()
	_arc.name = "Arc"
	_arc.mesh = _arc_mesh
	_arc.material_override = _arc_material
	_arc.top_level = true
	_arc.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The points are world positions: never cull it on its own transform.
	_arc.custom_aabb = AABB(Vector3.ONE * -10000.0, Vector3.ONE * 20000.0)
	_arc.visible = false
	add_child(_arc)


func _add_quad(node_name: String, texture: Texture2D, billboard: bool) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = quad
	instance.top_level = true
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.material_override = _sprite_material(texture, billboard)
	instance.visible = false
	add_child(instance)
	return instance


func _sprite_material(texture: Texture2D, billboard: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_texture = texture
	material.no_depth_test = true
	material.render_priority = 10
	material.disable_fog = true
	material.disable_receive_shadows = true
	if billboard:
		material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		material.billboard_keep_scale = true
	return material


## The small sparks the leading edge sheds while it sweeps (one emitter,
## moved to the blade tip every frame; the sparks stay where they were shed).
func _add_edge_sparks() -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = "EdgeSparks"
	particles.top_level = true
	particles.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	particles.emitting = false
	particles.local_coords = false
	particles.amount = maxi(style.edge_spark_count if style else 20, 1)
	particles.lifetime = maxf(style.edge_spark_time if style else 0.26, 0.01)
	particles.draw_pass_1 = _spark_mesh(style.edge_spark_size if style else 0.1)
	var process := _spark_process()
	process.spread = 180.0
	process.initial_velocity_min = style.edge_spark_speed_min if style else 0.5
	process.initial_velocity_max = style.edge_spark_speed_max if style else 1.7
	process.emission_sphere_radius = 0.04
	particles.process_material = process
	add_child(particles)
	return particles


func _add_sparks(index: int) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = "Sparks%d" % index
	particles.top_level = true
	particles.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	particles.one_shot = true
	particles.emitting = false
	particles.local_coords = false
	particles.explosiveness = 1.0
	particles.amount = maxi(style.spark_count if style else 10, 1)
	particles.lifetime = maxf(style.spark_time if style else 0.3, 0.01)
	particles.draw_pass_1 = _spark_mesh(style.spark_size if style else 0.16)
	particles.process_material = _spark_process()
	add_child(particles)
	return particles


func _spark_mesh(size: float) -> Mesh:
	var quad := QuadMesh.new()
	# Longer than wide: the sprite is a streak along its own +y.
	quad.size = Vector2(size * 0.35, size)
	quad.material = _sprite_material(style.spark_texture if style else null, false)
	return quad


func _spark_process() -> ParticleProcessMaterial:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.08
	process.spread = style.spark_spread_degrees if style else 55.0
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = style.spark_speed_min if style else 2.0
	process.initial_velocity_max = style.spark_speed_max if style else 5.0
	process.damping_min = 4.0
	process.damping_max = 9.0
	process.scale_min = 0.7
	process.scale_max = 1.3
	# The streak points where it flies.
	process.particle_flag_align_y = true
	var tint: Color = style.spark_color if style else Color(1.0, 0.82, 0.42)
	process.color = Color(tint.r * 3.0, tint.g * 3.0, tint.b * 3.0, 1.0)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	ramp.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	ramp.add_point(0.55, Color(1.0, 1.0, 1.0, 0.85))
	var ramp_texture := GradientTexture1D.new()
	ramp_texture.gradient = ramp
	process.color_ramp = ramp_texture
	var sizes := Curve.new()
	sizes.add_point(Vector2(0.0, 1.0))
	sizes.add_point(Vector2(1.0, 0.25))
	var size_texture := CurveTexture.new()
	size_texture.curve = sizes
	process.scale_curve = size_texture
	return process
