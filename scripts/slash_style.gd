class_name SlashStyle
extends Resource
## Look of the Guardian's sword slash (SlashVfx reads it; values only, no
## logic). Gold, because gold is the Guardian's colour and the colour of the
## Exposed ring (docs/vfx_style_guide.md, section 1).
##
## One arc, never two: a crescent lying in the plane the sword swings in
## (nearly the ground plane, tipped a little towards the camera), its outer
## rim exactly where the blade edge is. Thin and pointed at the tail, widest
## near the leading edge; near-white at the rim, warm gold just inside it,
## transparent towards the inner side and the tail.
##
## The four stages of the effect family have their own values:
## anticipation (the blade pulls back and the start of the arc glows faintly),
## release (the crescent sweeps with the blade, a glint at its tip, a few
## sparks shed from the leading edge), impact (sparks and a flash on the floor
## where it hit), fade (a scrolling noise dissolves the trail from behind).
##
## The textures are greyscale sprites from the Kenney Particle Pack (CC0,
## assets/textures/particles/): every colour comes from this resource.

@export_group("Colour")
## The body of the crescent, just inside the blade edge.
@export var color: Color = Color(1.0, 0.72, 0.28)
## The hot core line at the blade edge itself (the arc's outer rim).
@export var edge_color: Color = Color(1.0, 0.95, 0.86)
## Brightness of the arc (over 1 blooms).
@export var energy: float = 2.0
@export var spark_color: Color = Color(1.0, 0.82, 0.42)
@export var flash_color: Color = Color(1.0, 0.86, 0.5)

@export_group("Arc Shape")
## Degrees the arc's plane is tipped towards the camera. A sword swings
## level, so the crescent stays near the ground plane and reads as an
## ellipse round the Guardian; a few degrees give it its face back.
@export_range(0.0, 60.0) var tilt_degrees: float = 20.0
## Width of the crescent at its widest, as a share of the blade's reach
## (the outer rim always sits at the reach: the arc is never bigger than it).
@export_range(0.0, 0.5) var width_ratio: float = 0.11
## Where along the arc it is widest (0 = the tail, 1 = the leading edge).
@export_range(0.05, 0.95) var widest_at: float = 0.82
## Width at the leading edge, as a share of the widest point.
@export_range(0.0, 1.0) var lead_width_share: float = 0.72
## Share of the width taken by the hot core line at the outer rim.
@export_range(0.02, 0.9) var core_share: float = 0.18
## Opacity of the gold just inside the core, as a share of the core's (it
## fades to nothing towards the inner side).
@export_range(0.0, 1.0) var body_alpha_share: float = 0.3
## The finisher's crescent is this much wider...
@export var finisher_width_scale: float = 1.2
## ...and this much brighter.
@export var finisher_boost: float = 1.4
## Segments the crescent would have over a full circle (it uses its share).
@export_range(16, 256) var segments: int = 96

@export_group("Anticipation")
## Before the blade swings (the finisher's wind-up): a faint glow along the
## stretch of floor the arc will sweep, so the swing is read before it lands.
@export_range(0.0, 1.0) var windup_alpha: float = 0.16
## How much of the coming arc it covers (0-1 of the full arc).
@export_range(0.0, 1.0) var windup_share: float = 0.35

@export_group("Release")
## Opacity of the hot core line at the leading edge.
@export_range(0.0, 1.0) var band_alpha: float = 0.8
## Share of the arc over which the tail fades in behind the blade.
@export_range(0.02, 1.0) var trail_fade: float = 0.35
## Seconds the whole arc lives, counted from the first frame of the sweep
## (the sweep itself is over well before that; the rest is the dissolve).
@export var life_quick: float = 0.15
@export var life_finisher: float = 0.22
## The glint at the blade's tip: size in world units and opacity.
@export var tip_size: float = 0.26
@export_range(0.0, 2.0) var tip_alpha: float = 0.35

@export_group("Dissolve")
## The trail is eaten away from behind by a scrolling noise texture rather
## than fading as one block: how much of the dissolve the noise decides.
@export_range(0.0, 1.0) var noise_strength: float = 0.45
## Size of the noise over the arc (x = along it, y = across it).
@export var noise_scale: Vector2 = Vector2(1.8, 1.0)
## Texture widths it scrolls along the arc in a second.
@export var noise_scroll: float = 1.8
## How much faster the tail goes than the leading edge (0 = evenly).
@export_range(0.0, 4.0) var tail_power: float = 1.6
## Share of the arc's life the leading edge survives (lower = longer).
@export_range(0.0, 1.0) var lead_erode: float = 0.35
## How soft the dissolving edge is.
@export_range(0.02, 1.0) var edge_softness: float = 0.45

@export_group("Edge Sparks")
## A few small sparks shed from the leading edge while it sweeps (0 = none).
@export var edge_spark_count: int = 20
@export var edge_spark_size: float = 0.1
@export var edge_spark_speed_min: float = 0.5
@export var edge_spark_speed_max: float = 1.7
@export var edge_spark_time: float = 0.26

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

@export_group("Textures")
## Kenney Particle Pack sprites (greyscale, CC0; see the folder's LICENSE.md).
@export var spark_texture: Texture2D
@export var flash_texture: Texture2D
@export var tip_texture: Texture2D
## The cloud whose red channel dissolves the trail.
@export var noise_texture: Texture2D
