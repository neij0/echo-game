shader_type canvas_item;
// Optional vignette and film grain (AtmosphereLook, both off by default):
// one rectangle multiplied over the finished picture. It only ever takes
// light away, in proportion to what is there, so black stays black and free
// of noise, and it needs no copy of the screen.
render_mode blend_mul, unshaded;

uniform float vignette = 0.0;
uniform float vignette_start = 0.55;
uniform float grain = 0.0;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	float corner = length((SCREEN_UV - 0.5) * 2.0) / sqrt(2.0);
	float dark = 1.0 - vignette * smoothstep(vignette_start, 1.0, corner);
	// A new pattern 24 times a second.
	float speck = hash(FRAGCOORD.xy + floor(TIME * 24.0) * 7.13);
	COLOR = vec4(vec3(dark * (1.0 - grain * speck)), 1.0);
}
