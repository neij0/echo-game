shader_type spatial;
// Players and creatures: a dark body with a glowing rim, and for a model's
// glowing parts (core, tips, trims, blade) a glow of their own. Writing ALPHA
// puts them in the transparent pass, so the sonar edge pass (which only reads
// the opaque depth buffer) never outlines them.
render_mode depth_draw_always, cull_back;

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

void vertex() {
	extremity = smoothstep(edge_near, edge_far, distance(VERTEX, edge_center));
}

void fragment() {
	ALBEDO = body_color * (use_vertex_color ? COLOR.rgb : vec3(1.0));
	ROUGHNESS = 0.9;
	float turned = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = rim_color * (pow(turned, rim_power) * rim_energy + pow(turned, edge_power) * edge_energy * extremity)
		+ glow_color * glow_energy;
	if (flash_amount > 0.0) {
		ALBEDO *= 1.0 - flash_amount;
		EMISSION = mix(EMISSION, flash_color, flash_amount);
	}
	ALPHA = 1.0;
}
