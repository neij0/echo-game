shader_type spatial;
// The ring of an Exposed kill (KillBurst): one thin, slightly uneven line on
// the floor with a faint glow inside it. Additive, drawn before the characters.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.76, 0.3);
uniform float energy = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	float uneven = 0.65 + 0.35 * sin(angle * 3.0 + 0.7) * sin(angle * 7.0);
	float x = (r - 0.86) / 0.035;
	float line = exp(-x * x) * uneven;
	float inside = 0.10 * smoothstep(0.1, 0.86, r) * (1.0 - smoothstep(0.86, 0.98, r));
	ALBEDO = color * energy * (line + inside);
}
