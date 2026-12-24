shader_type spatial;
// The core of a pulse (PulseImpact): a thin ring of light closing on it, then a
// small glint. Always faces the camera and is drawn over the character that
// carries it: kept small, so it never hides them.
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;

uniform vec3 color : source_color = vec3(0.4, 0.86, 1.0);
uniform vec3 edge_color : source_color = vec3(0.82, 0.97, 1.0);
// Shares of the quad's half size.
uniform float ring_at = 1.0;
uniform float ring_energy = 0.0;
uniform float glint_size = 0.2;
uniform float glint_energy = 0.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3])
		* mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
			vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float x = (r - ring_at) / 0.09;
	float ring = exp(-x * x) * (1.0 - smoothstep(0.85, 1.0, r));
	float g = r / max(glint_size, 0.01);
	// A soft point with four short rays, like light caught in a crystal.
	vec2 a = abs(p) / max(glint_size, 0.01);
	float rays = exp(-a.x * 5.0 - a.y * 0.9) + exp(-a.y * 5.0 - a.x * 0.9);
	float glint = (exp(-g * g * 2.0) + 0.5 * rays) * (1.0 - smoothstep(0.7, 1.0, r));
	ALBEDO = color * ring * ring_energy + edge_color * glint * glint_energy;
}
