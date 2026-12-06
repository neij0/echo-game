class_name SlashStyle
extends Resource
## Look of the Guardian's sword slash (SlashVfx reads it; values only, no
## logic). Gold, because gold is the Guardian's colour and the colour of the
## Exposed ring (docs/vfx_style_guide.md, section 1).
##
## The four stages of the effect family have their own values:
## anticipation (the blade pulls back and the start of the arc glows faintly),
## release (the arc band sweeps with the blade, a textured smear over it and a
## glint at the tip), impact (sparks and a flash on the floor where it hit),
## fade (the arc thins out after the swing).
##
## The textures are greyscale sprites from the Kenney Particle Pack (CC0,
## assets/textures/particles/): every colour comes from this resource.

@export_group("Colour")
## Tint of the arc, the smear and the tip glint (alpha comes from the stages).
@export var color: Color = Color(1.0, 0.72, 0.28)
## Brightness of the arc band (over 1 blooms).
@export var energy: float = 2.0
@export var spark_color: Color = Color(1.0, 0.82, 0.42)
@export var flash_color: Color = Color(1.0, 0.86, 0.5)

@export_group("Anticipation")
## Before the blade swings (the finisher's wind-up): a faint glow along the
## stretch of floor the arc will sweep, so the swing is read before it lands.
@export_range(0.0, 1.0) var windup_alpha: float = 0.18
## How much of the coming arc it covers (0-1 of the full arc).
@export_range(0.0, 1.0) var windup_share: float = 0.35

@export_group("Release")
## Opacity of the newest part of the band (it fades along the trail).
@export_range(0.0, 1.0) var band_alpha: float = 0.5
## Inner edge of the band, as a share of the reach.
@export_range(0.0, 1.0) var band_inner_ratio: float = 0.72
## The finisher's band is this much brighter.
@export var finisher_boost: float = 1.5
## The textured smear over the band: opacity, its size as a share of the
## reach, and how far along the blade its middle sits.
@export_range(0.0, 2.0) var smear_alpha: float = 0.32
@export var smear_size: float = 1.5
@export var smear_offset: float = 0.45
## The glint at the blade's tip: size in world units and opacity.
@export var tip_size: float = 0.42
@export_range(0.0, 2.0) var tip_alpha: float = 0.4

@export_group("Impact")
## Sparks thrown from the contact point.
@export var spark_count: int = 10
@export var spark_speed_min: float = 2.2
@export var spark_speed_max: float = 5.5
## Half the cone they fly in, round the direction of the blow (degrees).
@export var spark_spread_degrees: float = 55.0
@export var spark_size: float = 0.17
@export var spark_time: float = 0.3
## Sparks and flash of the heaviest hit, as a multiple of these values.
@export var heavy_scale: float = 1.6
## The flash on the floor at the contact point.
@export var flash_size: float = 0.75
@export_range(0.0, 2.0) var flash_alpha: float = 0.8
@export var flash_time: float = 0.14

@export_group("Fade")
## Seconds the arc takes to disappear after the swing has ended.
@export var fade_time: float = 0.16

@export_group("Textures")
## Kenney Particle Pack sprites (greyscale, CC0; see the folder's LICENSE.md).
@export var smear_texture: Texture2D
@export var spark_texture: Texture2D
@export var flash_texture: Texture2D
@export var tip_texture: Texture2D
