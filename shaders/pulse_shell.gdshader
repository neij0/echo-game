shader_type spatial;
// The shell of a pulse (PulseImpact): a translucent dome of light riding the
// sonar's front. Clear in the middle, a thin highlight where it curves away,
// and a fainter second line inside it. Additive and low, drawn before the
// characters (render priority), hidden by rock.
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled, shadows_disabled;

uniform vec3 color : source_color = vec3(0.4, 0.86, 1.0);
uniform vec3 edge_color : source_color = vec3(0.82, 0.97, 1.0);
uniform float edge_energy = 0.0;
uniform float fill_energy = 0.0;
uniform float edge_power = 5.0;
uniform float echo_at = 0.74;
uniform float echo_share = 0.4;
uniform float shimmer = 0.45;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	// 0 in the middle of the shell, 1 on its outline (as seen on screen).
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float across = sqrt(1.0 - facing * facing);
	// Uneven along the shell, from the position itself: no seam, no pole.
	float uneven = 0.5 + 0.5 * sin(local.x * 5.3 + local.y * 3.1) * sin(local.z * 6.1 - local.y * 2.3 + 1.3);
	float light = mix(1.0, uneven, shimmer);
	// The mesh's very rim is faded, so its facets never show.
	float rim = pow(across, edge_power * 7.0) * smoothstep(0.0, 0.12, facing);
	float body = pow(across, edge_power);
	float x = (across - echo_at) / 0.045;
	float second = exp(-x * x) * echo_share;
	ALBEDO = color * (fill_energy + edge_energy * (0.25 * body + second * 0.7 + rim * 0.6) * light) + edge_color * edge_energy * rim * rim * 0.6 * light;
}
