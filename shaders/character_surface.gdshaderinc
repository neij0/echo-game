// The surface of every character: included by character.gdshader (players,
// creatures) and, with SOFT_SKIN defined, by character_skin.gdshader.
uniform vec3 body_color : source_color = vec3(0.02, 0.03, 0.04);
// The model's painted vertex colours (linear) multiply the body colour.
uniform bool use_vertex_color = false;
uniform vec3 rim_color : source_color = vec3(0.3, 0.9, 1.0);
uniform float rim_energy = 1.0;
uniform float rim_power = 2.5;
// A part that glows all over (0 = none).
uniform vec3 glow_color : source_color = vec3(0.0);
uniform float glow_energy = 0.0;
// A soft light along the edges of the thin outer parts (hands, legs, tails),
// so a slim character does not dissolve into the dark: none at the middle of
// the body (within edge_near of edge_center, model space), all of it from
// edge_far on. Wide and low on purpose: a sheen, not a line. It is only drawn,
// it lights nothing. 0 = off.
uniform float edge_energy = 0.0;
uniform float edge_power = 1.6;
uniform vec3 edge_center = vec3(0.0);
uniform float edge_near = 0.1;
uniform float edge_far = 0.5;
// The hurt flash (HurtFlash): linear colour and share of the body it covers.
uniform vec3 flash_color = vec3(1.0);
uniform float flash_amount = 0.0;

varying float extremity;

#ifdef SOFT_SKIN
#include "soft_skin.gdshaderinc"
#endif

void vertex() {
	extremity = smoothstep(edge_near, edge_far, distance(VERTEX, edge_center));
#ifdef SOFT_SKIN
	skin_closeness = skin_get_closeness((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, PROJECTION_MATRIX, VIEWPORT_SIZE.y);
	skin_region = skin_get_region(BONE_INDICES, BONE_WEIGHTS);
	skin_head_point = (skin_head_to_rest * vec4(VERTEX, 1.0)).xyz;
	skin_rest_point = vec3(0.0);
	skin_flow = vec4(0.0);
	if (skin_strand_light > 0.0) {
		skin_rest_point = skin_get_rest(VERTEX_ID);
		skin_flow = skin_get_flow(VERTEX_ID);
	}
#endif
}

void fragment() {
	ALBEDO = body_color * (use_vertex_color ? COLOR.rgb : vec3(1.0));
	ROUGHNESS = 0.9;
	float turned = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = rim_color * (pow(turned, rim_power) * rim_energy + pow(turned, edge_power) * edge_energy * extremity)
		+ glow_color * glow_energy;
#ifdef SOFT_SKIN
	skin_amount = skin_get_amount();
	ALBEDO *= skin_pearl(turned);
	// Close up the light-responsive sheen takes over from the drawn rim, so the
	// two never pile up; at the game's distance the rim is untouched.
	// What it gives up may come back as pearl light on the outline alone.
	EMISSION = EMISSION * (1.0 - skin_rim_yield * skin_closeness)
		+ skin_outline_tint * (skin_outline * skin_closeness * skin_region * pow(turned, skin_outline_power));
	skin_strands = vec4(0.0);
	if (skin_strand_light > 0.0 && skin_closeness > 0.0) {
		skin_strands = skin_get_strands(skin_rest_point, skin_flow, dFdx(skin_rest_point), dFdy(skin_rest_point), dFdx(VERTEX), dFdy(VERTEX))
			* (skin_amount * skin_closeness * skin_get_strand_gain(skin_rest_point));
	}
#endif
	if (flash_amount > 0.0) {
		ALBEDO *= 1.0 - flash_amount;
		EMISSION = mix(EMISSION, flash_color, flash_amount);
	}
	ALPHA = 1.0;
}

#ifdef SOFT_SKIN
void light() {
	// Everything goes through DIFFUSE_LIGHT (times ALBEDO): the hurt flash,
	// which fades ALBEDO out, takes the sheen away with it.
	DIFFUSE_LIGHT += skin_light(NORMAL, VIEW, LIGHT, ROUGHNESS, skin_strands) * ATTENUATION * LIGHT_COLOR;
}
#endif
