// The Guardian's slash crescent (SlashVfx builds the mesh, SlashStyle holds
// the values). The mesh is a ribbon lying in the swing's plane: UV.x runs from
// the tail (0) to the leading edge (1), UV.y across it from the outer rim (0,
// the blade edge) to the inner side (1). The vertex colour carries the
// gradient: near-white at the rim, warm gold just inside it, transparent
// towards the inner side and the tail.
//
// This shader only adds the dissolve: a scrolling noise texture eats the
// trail away from behind, so the arc does not just fade as a whole block.
// Additive and unshaded, drawn over everything like the other marks.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never,
	depth_test_disabled, shadows_disabled, fog_disabled, vertex_lighting;

// Greyscale cloud (Kenney Particle Pack, CC0): its red channel is the noise.
uniform sampler2D noise_texture : filter_linear_mipmap, repeat_enable;
// Brightness of the whole arc (over 1 blooms).
uniform float energy : hint_range(0.0, 16.0) = 2.0;
// 0 = untouched, 1 = gone: how far through its life the arc is.
uniform float erode : hint_range(0.0, 1.0) = 0.0;
// Texture widths the noise has scrolled along the arc.
uniform float scroll = 0.0;
uniform vec2 noise_scale = vec2(1.8, 1.0);
// How much of the dissolve the noise decides (0 = an even fade).
uniform float noise_strength : hint_range(0.0, 1.0) = 0.45;
// How much faster the tail goes than the leading edge.
uniform float tail_power : hint_range(0.0, 4.0) = 1.6;
// Share of the arc's life the leading edge survives (lower = longer).
uniform float lead_erode : hint_range(0.0, 1.0) = 0.35;
uniform float edge_softness : hint_range(0.02, 1.0) = 0.45;

void fragment() {
	// Mirrored tiling: the sprite does not tile, folding it hides the seams.
	vec2 uv = vec2(UV.x * noise_scale.x - scroll, UV.y * noise_scale.y);
	uv = abs(fract(uv * 0.5) * 2.0 - 1.0);
	float n = texture(noise_texture, uv).r;
	float value = mix(1.0, n, noise_strength);
	// The further behind the blade, the sooner it goes.
	float behind = pow(clamp(1.0 - UV.x, 0.0, 1.0), tail_power);
	float threshold = clamp(erode * (lead_erode + behind), 0.0, 1.5);
	float mask = smoothstep(threshold, threshold + edge_softness, value);
	ALBEDO = COLOR.rgb * energy;
	ALPHA = COLOR.a * mask;
}
