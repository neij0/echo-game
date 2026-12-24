shader_type spatial;
// A part laid just over a character's skin (the Echo's painted eyes, her
// mouth). Unlike the body (character.gdshader) it never writes depth:
// depth_draw_opaque writes depth only in the opaque pass, and writing ALPHA
// keeps the part in the transparent pass (so the sonar edge pass, which reads
// the opaque depth buffer only, skips it, like every character surface).
// Neither its fully nor its partly transparent pixels hide anything behind
// them, and from behind the head it is culled and depth-tested away.
// No rim: the eyes and mouth take only the light and their own glow.
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec3 body_color : source_color = vec3(1.0);
// The part's glow (the glow energy is set every frame by CharacterModel).
uniform vec3 glow_color : source_color = vec3(0.0);
uniform float glow_energy = 0.0;
// The paint (the Echo's eyes: one texture for both eyes, the lit share baked
// into its colour, its alpha the eye's outline).
uniform bool use_paint = false;
uniform sampler2D paint_texture : source_color, filter_linear_mipmap, repeat_disable;
// The glow mask (RGB: what glows and in which colour; the iris, not the pupil,
// liner or white). Without one, the paint glows where it has colour.
uniform bool use_glow_mask = false;
uniform sampler2D glow_texture : source_color, filter_linear_mipmap, repeat_disable;
// Pulled this many units towards the camera in depth only (it stays where it
// is on screen), so it never fights the skin under it (0 = off).
uniform float depth_bias = 0.0;
// The hurt flash (HurtFlash): linear colour and share of the part it covers.
uniform vec3 flash_color = vec3(1.0);
uniform float flash_amount = 0.0;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (depth_bias != 0.0) {
		if (PROJECTION_MATRIX[3][3] != 0.0) {
			view.z += depth_bias; // orthographic: the camera looks along -z
		} else {
			view.xyz -= normalize(view.xyz) * depth_bias;
		}
	}
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	vec4 paint = use_paint ? texture(paint_texture, UV) : vec4(1.0);
	vec3 glow = use_glow_mask ? texture(glow_texture, UV).rgb : paint.rgb;
	ALBEDO = body_color * paint.rgb;
	ROUGHNESS = 0.9;
	EMISSION = glow_color * glow_energy * glow;
	if (flash_amount > 0.0) {
		ALBEDO *= 1.0 - flash_amount;
		EMISSION = mix(EMISSION, flash_color, flash_amount);
	}
	ALPHA = paint.a;
}
