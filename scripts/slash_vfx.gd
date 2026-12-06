class_name SlashVfx
extends Node3D
## The look of the Guardian's sword slash, in the four stages of the VFX guide
## (docs/vfx_style_guide.md, section 3a). The SwordAbility owns the swing and
## tells this node where the blade is; this node owns nothing but the look.
##
## anticipation: show_windup() draws a faint glow over the floor the arc is
##   about to sweep (the finisher's wind-up, while the blade pulls back);
## release: show_swing() draws the band trailing the blade, a textured smear
##   over it and a glint at the tip;
## impact: impact() throws sparks out of the contact point and puts a short
##   flash on the floor there;
## fade: end_swing() lets the band thin out over fade_time.
##
## Every colour, size and time is in the SlashStyle resource
## (vfx/guardian_slash.tres); the sprites are Kenney Particle Pack (CC0).
## Sound stays with the sword (no new sounds are added here).

@export var style: SlashStyle

@export_group("Parts")
## The arc (band, smear, tip glint) and the impact sparks can be switched off
## on their own (tools/combat_feel_test.tscn compares them).
@export var arc_enabled: bool = true
@export var sparks_enabled: bool = true

@export_group("Pools")
## How many impacts can be seen at once (sparks and floor flashes).
@export var impact_slots: int = 4
## Height above the floor the sparks are thrown from.
@export var spark_height: float = 0.5

var _band: GlowLines
var _smear: MeshInstance3D
var _smear_material: StandardMaterial3D
var _tip: MeshInstance3D
var _tip_material: StandardMaterial3D
var _sparks: Array[GPUParticles3D] = []
var _flashes: Array[MeshInstance3D] = []
var _flash_materials: Array[StandardMaterial3D] = []
var _flash_ages: PackedFloat32Array = PackedFloat32Array()
var _next_slot: int = 0
## The last band drawn, kept so the fade can draw it again, thinner.
var _last: Dictionary = {}
var _fade_left: float = 0.0
var _swinging: bool = false


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	global_transform = Transform3D.IDENTITY
	_build()


func _process(delta: float) -> void:
	_update_flashes(delta)
	if _swinging:
		_swinging = false
		return
	if _fade_left <= 0.0:
		return
	_fade_left = maxf(_fade_left - delta, 0.0)
	var share: float = _fade_left / maxf(_fade(), 0.001)
	if share <= 0.0 or _last.is_empty():
		_clear_arc()
		return
	_draw_band(_last["origin"] as Vector3, _last["from"] as float, _last["to"] as float,
		_last["reach"] as float, (_last["alpha"] as float) * share, _last["boost"] as float,
		_last["height"] as float)
	_place_tip(_last["origin"] as Vector3, _last["to"] as float, _last["reach"] as float,
		_last["height"] as float, share)
	_place_smear(_last["origin"] as Vector3, _last["to"] as float, _last["reach"] as float,
		_last["height"] as float, share)


## Anticipation: the stretch of floor the coming arc will sweep, very faint.
func show_windup(origin: Vector3, from_angle: float, to_angle: float, reach: float, height: float) -> void:
	_swinging = true
	if style == null or not arc_enabled:
		_clear_arc()
		return
	var share: float = clampf(style.windup_share, 0.0, 1.0)
	var end_angle: float = from_angle + (to_angle - from_angle) * share
	_draw_band(origin, from_angle, end_angle, reach, style.windup_alpha, 1.0, height)
	_smear.visible = false
	_tip.visible = false
	_last = {"origin": origin, "from": from_angle, "to": end_angle, "reach": reach,
		"alpha": style.windup_alpha, "boost": 1.0, "height": height}
	_fade_left = 0.0


## Release: the band trails the blade from the start of the arc to where it is
## now (t = how far through the swing, 0-1).
func show_swing(origin: Vector3, from_angle: float, blade_angle: float, reach: float,
		is_finisher: bool, t: float, height: float) -> void:
	_swinging = true
	if style == null or not arc_enabled:
		_clear_arc()
		return
	var boost: float = style.finisher_boost if is_finisher else 1.0
	var alpha: float = style.band_alpha * (1.0 - clampf(t, 0.0, 1.0))
	_draw_band(origin, from_angle, blade_angle, reach, alpha, boost, height)
	_place_smear(origin, blade_angle, reach, height, 1.0 - clampf(t, 0.0, 1.0))
	_place_tip(origin, blade_angle, reach, height, 1.0 - clampf(t, 0.0, 1.0))
	_last = {"origin": origin, "from": from_angle, "to": blade_angle, "reach": reach,
		"alpha": alpha, "boost": boost, "height": height}


## Fade: the swing is over, the arc thins out from where it stopped.
func end_swing() -> void:
	if style == null or _last.is_empty():
		_clear_arc()
		return
	_fade_left = _fade()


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
	_fade_left = 0.0
	_last.clear()
	_clear_arc()


func _fade() -> float:
	return style.fade_time if style else 0.0


func _clear_arc() -> void:
	_band.clear()
	_band.commit()
	_smear.visible = false
	_tip.visible = false


func _draw_band(origin: Vector3, from_angle: float, to_angle: float, reach: float,
		alpha: float, boost: float, height: float) -> void:
	_band.clear()
	if alpha > 0.0 and not is_equal_approx(from_angle, to_angle):
		_band.set_energy(style.energy * boost)
		_band.add_band(origin, reach * style.band_inner_ratio, reach, from_angle, to_angle,
			Color(style.color, 0.0), Color(style.color, alpha), height)
	_band.commit()


## The textured smear lies on the floor, its crescent pointing along the blade.
func _place_smear(origin: Vector3, angle: float, reach: float, height: float, share: float) -> void:
	var alpha: float = style.smear_alpha * clampf(share, 0.0, 1.0)
	_smear.visible = alpha > 0.001 and style.smear_texture != null
	if not _smear.visible:
		return
	var out := Vector3(cos(angle), 0.0, sin(angle))
	_smear.global_transform = _floor_transform(origin + out * reach * style.smear_offset,
		out, reach * style.smear_size, height)
	_smear_material.albedo_color = Color(style.color.r * style.energy, style.color.g * style.energy,
		style.color.b * style.energy, alpha)


## A glint at the blade's tip, facing the camera.
func _place_tip(origin: Vector3, angle: float, reach: float, height: float, share: float) -> void:
	var alpha: float = style.tip_alpha * clampf(share, 0.0, 1.0)
	_tip.visible = alpha > 0.001 and style.tip_texture != null
	if not _tip.visible:
		return
	var out := Vector3(cos(angle), 0.0, sin(angle))
	_tip.global_position = origin + out * reach + Vector3(0.0, height, 0.0)
	_tip.scale = Vector3.ONE * style.tip_size
	_tip_material.albedo_color = Color(style.color.r * style.energy, style.color.g * style.energy,
		style.color.b * style.energy, alpha)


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
	_band = GlowLines.new()
	_band.name = "Band"
	_band.energy = style.energy if style else 2.0
	add_child(_band)
	_smear = _add_quad("Smear", style.smear_texture if style else null, false)
	_smear_material = _smear.material_override as StandardMaterial3D
	_tip = _add_quad("TipGlint", style.tip_texture if style else null, true)
	_tip_material = _tip.material_override as StandardMaterial3D
	for i: int in maxi(impact_slots, 1):
		_sparks.append(_add_sparks(i))
		var flash: MeshInstance3D = _add_quad("ImpactFlash%d" % i, style.flash_texture if style else null, false)
		_flashes.append(flash)
		_flash_materials.append(flash.material_override as StandardMaterial3D)
		_flash_ages.append(0.0)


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
	particles.draw_pass_1 = _spark_mesh()
	particles.process_material = _spark_process()
	add_child(particles)
	return particles


func _spark_mesh() -> Mesh:
	var quad := QuadMesh.new()
	var size: float = style.spark_size if style else 0.16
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
