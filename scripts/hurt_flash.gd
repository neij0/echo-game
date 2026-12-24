class_name HurtFlash
extends RefCounted
## Plays a HurtFlashStyle on the materials of one body. It only ever writes its
## own two shader values (flash_color, flash_amount), and flash_amount ends on
## exactly 0, so whatever else drives those materials (glow, rim, dimming) is
## never touched and nothing can stay behind. A hit during a flash starts it
## again: flashes never add up.

var style: HurtFlashStyle
var _materials: Array[ShaderMaterial] = []
var _age: float = INF
var _written: float = 0.0


func _init(flash_style: HurtFlashStyle, materials: Array[ShaderMaterial]) -> void:
	style = flash_style
	_materials = materials
	for material: ShaderMaterial in _materials:
		if style:
			var light: Color = style.color.srgb_to_linear()
			material.set_shader_parameter("flash_color", Vector3(light.r, light.g, light.b) * style.energy)
		material.set_shader_parameter("flash_amount", 0.0)


func start() -> void:
	_age = 0.0


## Share of the flash on the body right now.
func get_amount() -> float:
	if style == null or _age > style.hold_time + style.fade_time:
		return 0.0
	var left: float = 1.0 - maxf(_age - style.hold_time, 0.0) / maxf(style.fade_time, 0.001)
	return style.strength * maxf(left, 0.0) * maxf(left, 0.0)


## Once a frame: shows the flash as it is now, then moves it on (the frame of
## the hit already shows it).
func advance(delta: float) -> void:
	var amount: float = get_amount()
	_age += delta
	if amount == _written:
		return
	_written = amount
	for material: ShaderMaterial in _materials:
		material.set_shader_parameter("flash_amount", amount)
