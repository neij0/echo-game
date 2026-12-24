class_name AtmosphereLook
extends Resource
## One art direction of the water (a .tres per look, worlds/<world>/atmosphere/):
## the hue of the world ambient, the fog and the silt haze, how the sonar's
## light ages, the glow and the colour grade. Shown by the Atmosphere node,
## which hands it to the systems that already draw these things (Darkness,
## Sonar, LevelBuilder: apply_atmosphere). No look at all = the game's own
## values, untouched.
## A look may make the darkness more beautiful, never more revealing, so:
## - every tint is a HUE only: it is scaled to the brightness of the colour it
##   replaces (match_luminance), so a lighter tint does not light more;
## - world_share and the fog shares only go down from the game's values;
## - the grade only darkens the low end (shadow tint, contrast);
## - everything that glows in a pulse is multiplied by the pulse's own light on
##   that spot, so it shows nothing the pulse does not already show.
## Stage darkness, the Brightness option and boss darkness still multiply the
## world ambient as before.

@export_group("World Ambient")
@export var world_tint: Color = Color(0.14, 0.26, 0.62)
## Shares of the world's own energy and fog distances (1 = as it is).
@export_range(0.0, 1.0) var world_share: float = 1.0
@export_range(0.3, 1.0) var world_fog_begin_share: float = 1.0
@export_range(0.3, 1.0) var world_fog_end_share: float = 1.0

@export_group("Water")
## The fog the players' lights shine into, and the silt haze near the floor.
@export var fog_tint: Color = Color(0.35, 0.55, 0.8)
@export_range(-0.9, 0.9) var fog_anisotropy: float = 0.5
@export var haze_tint: Color = Color(0.5, 0.68, 0.85)
## Share of the haze's own density. More also hides more of the floor.
@export_range(0.5, 2.0) var haze_share: float = 1.0

@export_group("Sonar Light")
## The front of the pulse (keep it the Echo's cyan / white).
@export var wave_tint: Color = Color(0.65, 0.82, 0.95)
## What its light turns into as it ages and as it gets farther from her.
@export var rest_tint: Color = Color(0.65, 0.82, 0.95)
@export_range(0.0, 1.0) var rest_by_age: float = 0.0
@export_range(0.0, 1.0) var rest_by_distance: float = 0.0
## The water itself glowing where the pulse passes (0 = it stays dark).
@export var mist_color: Color = Color(0.3, 0.7, 0.9)
@export_range(0.0, 4.0) var mist_glow: float = 0.0
## Share of that glow left behind the front, fading with the lit ground
## (0 = only a crest travelling with it, towards 1 = a veil that lingers).
@export_range(0.0, 1.0) var mist_linger: float = 0.5
## Moss on the rock and sparse living grains in the sand answering the pulse
## (0 = none). Keep the hue well away from whatever means "safe" in the world.
@export var life_color: Color = Color(0.2, 0.75, 0.65)
@export_range(0.0, 12.0) var life_glow: float = 0.0
## Share of the ground's polished grains, which glint in every light and
## twinkle as the camera moves (1 = all, as without a look).
@export_range(0.0, 1.0) var grain_share: float = 1.0

@export_group("Glow")
@export var glow_intensity: float = 0.9
@export var glow_bloom: float = 0.08
@export var glow_threshold: float = 1.0

@export_group("Grade")
## 1 = none. Above: darker below the pivot, brighter above it.
@export_range(1.0, 1.6) var contrast: float = 1.0
## Screen brightness (sRGB, 0-1) the contrast turns round.
@export_range(0.05, 0.5) var contrast_pivot: float = 0.2
@export_range(0.5, 1.5) var saturation: float = 1.0
## Hue of the darkest tones (white = none); gone at shadow_range (sRGB).
@export var shadow_tint: Color = Color(1.0, 1.0, 1.0)
@export_range(0.05, 0.6) var shadow_range: float = 0.3

@export_group("Readability")
## How much brighter the eyes of a creature felt by a CloseSense glow, to make
## up for what this look takes off them (1 = nothing), so the sense reads the
## same in every place. Their glow is nearly all there is to see of it. Small
## steps: they sit right where the bloom starts (1.04 = a fifth brighter on
## screen). Measured: tools/readability.tscn, section sense. Only those eyes.
@export_range(1.0, 1.5, 0.001) var sensed_gain: float = 1.0

@export_group("Screen")
## Both off by default; drawn over the world only, under the HUD.
@export_range(0.0, 1.0) var vignette: float = 0.0
## Where the vignette starts (0 = the middle of the screen, 1 = its corner).
@export_range(0.0, 1.0) var vignette_start: float = 0.55
## A share of the picture's own brightness, so black stays clean.
@export_range(0.0, 0.3) var grain: float = 0.0


## Every value of a look (its own exports), once.
static var _fields: PackedStringArray = []


static func fields() -> PackedStringArray:
	if _fields.is_empty():
		for property: Dictionary in (AtmosphereLook as GDScript).get_script_property_list():
			if int(property["usage"]) & PROPERTY_USAGE_STORAGE:
				_fields.append(property["name"])
	return _fields


## Writes the look `share` of the way from a to b into this one.
func set_blend(a: AtmosphereLook, b: AtmosphereLook, share: float) -> void:
	for field: String in fields():
		set(field, lerp(a.get(field), b.get(field), share))


## tint's hue at the brightness of base (both as picked, sRGB).
static func match_luminance(tint: Color, base: Color) -> Color:
	var hue: Color = tint.srgb_to_linear()
	var wanted: float = base.srgb_to_linear().get_luminance()
	var has: float = hue.get_luminance()
	if has <= 0.0001:
		return base
	var gain: float = wanted / has
	return Color(hue.r * gain, hue.g * gain, hue.b * gain).linear_to_srgb()


## True when the look needs the grade's curve (colour correction).
func has_curve() -> bool:
	return contrast > 1.0 or shadow_tint != Color.WHITE


## The grade at screen value x (0-1, sRGB), per channel.
func grade(x: float) -> Color:
	var y: float = x
	if x < contrast_pivot:
		y = contrast_pivot * pow(x / contrast_pivot, contrast)
	else:
		y = 1.0 - (1.0 - contrast_pivot) * pow((1.0 - x) / (1.0 - contrast_pivot), contrast)
	# The tint only takes light away (its strongest channel is kept).
	var strongest: float = maxf(maxf(shadow_tint.r, shadow_tint.g), maxf(shadow_tint.b, 0.001))
	var tint: Color = (shadow_tint / strongest).lerp(Color.WHITE, smoothstep(0.0, shadow_range, x))
	return Color(y * tint.r, y * tint.g, y * tint.b)


## The grade as a row of `steps` linear colours: grade(x) at each texel's middle,
## the first one black, so black stays black (many steps, or the faintest rock
## would sink into it). Written out in one loop: a change of look makes a new
## one every frame.
func grade_curve(steps: int) -> PackedColorArray:
	var curve := PackedColorArray()
	curve.resize(steps)
	var below: float = contrast_pivot
	var above: float = 1.0 - contrast_pivot
	var strongest: float = maxf(maxf(shadow_tint.r, shadow_tint.g), maxf(shadow_tint.b, 0.001))
	var tint: Color = shadow_tint / strongest
	var white := Color.WHITE
	curve[0] = Color.BLACK
	for i: int in range(1, steps):
		var x: float = (i + 0.5) / steps
		var y: float = below * pow(x / below, contrast) if x < below else 1.0 - above * pow((1.0 - x) / above, contrast)
		var color: Color = tint.lerp(white, smoothstep(0.0, shadow_range, x)) * y if x < shadow_range else Color(y, y, y)
		color.a = 1.0
		curve[i] = color.srgb_to_linear()
	return curve
