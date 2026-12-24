class_name CharacterSkinStyle
extends Resource
## A soft skin for a character's skin surface (CharacterModel.skin_style,
## shaders/soft_skin.gdshaderinc): pearl under very short, fine fuzz. It only
## changes how the skin answers the lights that reach it: it glows nowhere,
## lights nothing and costs no triangle or pass (only the strands read a texture). Values are shares, the
## tints are hue only, so one style works under any world's light.

@export var title: String = ""

@export_group("Pearl")
## The skin's white facing the eye, and turned away from it; the higher the
## power, the closer to the outline the change happens.
@export var front_tint: Color = Color.WHITE
@export var edge_tint: Color = Color.WHITE
@export var pearl_power: float = 1.5

@export_group("Soft Shadow")
## How far light creeps past the edge of a shadow, and the hue of the dim side.
@export_range(0.0, 1.0) var wrap: float = 0.0
@export var shade_tint: Color = Color.WHITE

@export_group("Fuzz")
## The light caught by the hairs where the surface turns away; a higher
## roughness spreads it further over the surface.
@export_range(0.0, 4.0) var fuzz: float = 0.0
@export_range(0.1, 1.0) var fuzz_roughness: float = 0.5
@export var fuzz_tint: Color = Color.WHITE
## Light the hairs keep from the skin that faces the eye (velvet).
@export_range(0.0, 0.5) var fuzz_cover: float = 0.0

@export_group("Silk")
## A broad, low highlight: strength, width (0.2 tight - 1 very broad), and its
## tint facing the eye / turned away.
@export_range(0.0, 1.0) var silk: float = 0.0
@export_range(0.1, 1.0) var silk_width: float = 0.5
@export var silk_warm: Color = Color.WHITE
@export var silk_cool: Color = Color.WHITE

@export_group("Strands")
## Fine strokes along the fur, in close-ups only: how much a strand catches or
## loses of the sheen (0 = none), how far it leans the surface, and the share of
## that lean the body's own shading takes.
@export_range(0.0, 2.0) var strand_light: float = 0.0
@export_range(0.0, 1.0) var strand_lean: float = 0.0
@export_range(0.0, 1.0) var strand_body: float = 0.3
## How much stronger in the character's skin_strand_places (1 = twice).
@export_range(0.0, 3.0) var strand_gain: float = 0.0

@export_group("Distance")
## World units per pixel up to which the skin is fully itself (a close-up),
## and from which only far_share of it is left (the game camera: 0.013).
@export var near_pixel: float = 0.0008
@export var far_pixel: float = 0.005
@export_range(0.0, 1.0) var far_share: float = 0.5
## Share of the drawn rim and edge light the sheen replaces in a close-up.
@export_range(0.0, 1.0) var rim_yield: float = 0.0
## A little pearl light on the outline there instead, so the shaded side parts
## from dark water (0 = none); the higher the power, the thinner.
@export_range(0.0, 1.0) var outline: float = 0.0
@export var outline_power: float = 3.0
@export var outline_tint: Color = Color.WHITE


## Writes the style to a material that wears the soft skin shader.
func apply_to(material: ShaderMaterial) -> void:
	material.set_shader_parameter("skin_front_tint", front_tint)
	material.set_shader_parameter("skin_edge_tint", edge_tint)
	material.set_shader_parameter("skin_pearl_power", pearl_power)
	material.set_shader_parameter("skin_wrap", wrap)
	material.set_shader_parameter("skin_shade_tint", shade_tint)
	material.set_shader_parameter("skin_fuzz", fuzz)
	material.set_shader_parameter("skin_fuzz_roughness", fuzz_roughness)
	material.set_shader_parameter("skin_fuzz_tint", fuzz_tint)
	material.set_shader_parameter("skin_fuzz_cover", fuzz_cover)
	material.set_shader_parameter("skin_silk", silk)
	material.set_shader_parameter("skin_silk_width", silk_width)
	material.set_shader_parameter("skin_silk_warm", silk_warm)
	material.set_shader_parameter("skin_silk_cool", silk_cool)
	material.set_shader_parameter("skin_near_pixel", near_pixel)
	material.set_shader_parameter("skin_far_pixel", far_pixel)
	material.set_shader_parameter("skin_far_share", far_share)
	material.set_shader_parameter("skin_rim_yield", rim_yield)
	material.set_shader_parameter("skin_outline", outline)
	material.set_shader_parameter("skin_outline_power", outline_power)
	material.set_shader_parameter("skin_outline_tint", outline_tint)
	material.set_shader_parameter("skin_strand_light", strand_light)
	material.set_shader_parameter("skin_strand_lean", strand_lean)
	material.set_shader_parameter("skin_strand_body", strand_body)
	material.set_shader_parameter("skin_strand_gain", strand_gain)
