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
// A part painted on the skin (the Echo's eyes: one texture, its alpha the
// eye's outline): the paint multiplies the body colour and the glow, no rim.
uniform bool use_paint = false;
uniform sampler2D paint_texture : source_color, filter_linear_mipmap, repeat_disable;
// A part laid just over the skin (eyes, mouth): pulled this many units
// towards the camera in depth only (it stays where it is on screen), so it
// never fights the skin under it, at any distance (0 = off).
uniform float depth_bias = 0.0;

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
	ALBEDO = body_color * (use_vertex_color ? COLOR.rgb : vec3(1.0)) * paint.rgb;
	ROUGHNESS = 0.9;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	EMISSION = (use_paint ? vec3(0.0) : rim_color * rim * rim_energy) + glow_color * glow_energy * paint.rgb;
	ALPHA = paint.a;
}
