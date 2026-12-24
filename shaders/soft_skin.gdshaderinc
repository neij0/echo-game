// A soft skin: pearl white under extremely short, fine fuzz. No hairs, no
// noise, no textures: it is only how the surface answers the lights that reach
// it, so it can never crawl or sparkle, and in the dark it adds nothing.
// - fuzz: light caught by the tips of the hairs where the surface turns away
//   from the eye (the Charlie sheen of cloth shading), broad and light-lit;
// - a soft terminator: light creeps a little past the edge of the shadow and
//   the dim side turns cooler, so shadows stay but never cut hard or go grey;
// - pearl: warm white facing the eye, a cooler white turned away, and a broad
//   silky highlight that shifts the same way.
// The values are a character's own (CharacterSkinStyle, CharacterModel); the
// defaults here are no skin at all.

uniform vec3 skin_front_tint : source_color = vec3(1.0);
uniform vec3 skin_edge_tint : source_color = vec3(1.0);
uniform float skin_pearl_power = 1.5;
uniform float skin_wrap = 0.0;
uniform vec3 skin_shade_tint : source_color = vec3(1.0);
uniform float skin_fuzz = 0.0;
uniform float skin_fuzz_roughness = 0.5;
uniform vec3 skin_fuzz_tint : source_color = vec3(1.0);
// Share of the light the fuzz keeps from the skin facing the eye (velvet).
uniform float skin_fuzz_cover = 0.0;
uniform float skin_silk = 0.0;
uniform float skin_silk_width = 0.5;
uniform vec3 skin_silk_warm : source_color = vec3(1.0);
uniform vec3 skin_silk_cool : source_color = vec3(1.0);
uniform float skin_rim_yield = 0.0;
// World units per pixel at which the skin is fully itself / at its far share.
uniform float skin_near_pixel = 0.0008;
uniform float skin_far_pixel = 0.005;
uniform float skin_far_share = 0.5;
// Softness of each region: one share per bone of the skin (four to a vec4),
// blended by the bone weights the mesh already has.
uniform vec4 skin_bones[48];
// Quiet places on the head (eyes, nose, lips): centre in the model at rest
// (xyz) and radius; the head is rigid, so skin_head_to_rest (posed -> rest)
// keeps them on the face whatever it does.
uniform mat4 skin_head_to_rest = mat4(1.0);
uniform vec4 skin_quiet[4];
uniform float skin_quiet_share = 1.0;

varying float skin_closeness;
varying float skin_region;
varying vec3 skin_head_point;
varying float skin_amount;

float skin_get_closeness(float view_z, mat4 projection, float viewport_height) {
	float height = 2.0 / abs(projection[1][1]);
	// Perspective: the picture is taller the farther away it is.
	height *= projection[3][3] == 0.0 ? abs(view_z) : 1.0;
	return 1.0 - smoothstep(skin_near_pixel, skin_far_pixel, height / viewport_height);
}

float skin_bone_share(uint bone) {
	return skin_bones[min(bone >> 2u, 47u)][bone & 3u];
}

float skin_get_region(uvec4 bones, vec4 weights) {
	vec4 shares = vec4(skin_bone_share(bones.x), skin_bone_share(bones.y), skin_bone_share(bones.z), skin_bone_share(bones.w));
	return dot(shares, weights) / max(dot(weights, vec4(1.0)), 0.001);
}

float skin_get_amount() {
	float quiet = 0.0;
	for (int i = 0; i < 4; i++) {
		float radius = skin_quiet[i].w;
		if (radius > 0.0) {
			quiet = max(quiet, 1.0 - smoothstep(radius * 0.6, radius * 1.5, distance(skin_head_point, skin_quiet[i].xyz)));
		}
	}
	return skin_region * mix(1.0, skin_quiet_share, quiet) * mix(skin_far_share, 1.0, skin_closeness);
}

vec3 skin_pearl(float turned) {
	return mix(vec3(1.0), mix(skin_front_tint, skin_edge_tint, pow(turned, skin_pearl_power)), skin_amount);
}

float skin_schlick(float cosine) {
	float m = 1.0 - cosine;
	float m2 = m * m;
	return m2 * m2 * m;
}

vec3 skin_light(vec3 normal, vec3 view, vec3 to_light, float roughness) {
	float raw = dot(normal, to_light);
	float lit = clamp(raw, 0.0, 1.0);
	float seen = clamp(dot(normal, view), 0.001, 1.0);
	vec3 half_way = normalize(view + to_light);
	float half_light = clamp(dot(half_way, to_light), 0.0, 1.0);
	float half_normal = clamp(dot(normal, half_way), 0.0, 1.0);
	// The engine's own diffuse (Burley), so with every share at 0 the skin is
	// lit as the plain body is.
	float grazing = 2.0 * half_light * half_light * roughness - 0.5;
	float burley = (1.0 + grazing * skin_schlick(seen)) * (1.0 + grazing * skin_schlick(lit));
	float wrap = skin_wrap * skin_amount;
	float soft = pow(clamp((raw + wrap) / (1.0 + wrap), 0.0, 1.0), 1.0 + wrap);
	// Only a little past the edge: farther round, a light that casts shadows
	// has shadowed the skin itself, and its map would show as streaks.
	soft = max(soft * smoothstep(-wrap, wrap + 0.001, raw), lit);
	// The dim side is cooler, not darker: the tint is made hue only.
	vec3 shade = skin_shade_tint / max(dot(skin_shade_tint, vec3(0.2126, 0.7152, 0.0722)), 0.001);
	vec3 body = soft * mix(vec3(1.0), shade, (1.0 - smoothstep(0.0, 0.7, soft)) * skin_amount);
	body *= burley * (1.0 - skin_fuzz_cover * skin_amount * seen) / PI;
	// Charlie distribution, Neubelt visibility; both finite everywhere.
	float inverse = 1.0 / skin_fuzz_roughness;
	float hairs = (2.0 + inverse) * pow(max(1.0 - half_normal * half_normal, 0.0), inverse * 0.5) / TAU;
	float open = soft / max(4.0 * (soft + seen - soft * seen), 0.001);
	vec3 fuzz = skin_fuzz_tint * hairs * open * skin_fuzz;
	float lobe = 2.0 / max(skin_silk_width * skin_silk_width, 0.01);
	vec3 silk = mix(skin_silk_warm, skin_silk_cool, 1.0 - seen) * pow(half_normal, lobe) * soft * skin_silk / PI;
	return body + (fuzz + silk) * skin_amount;
}
