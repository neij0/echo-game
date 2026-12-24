// A soft skin: pearl white under extremely short, fine fuzz. No hairs: it is
// only how the surface answers the lights that reach it, so in the dark it adds
// nothing.
// - fuzz: light caught by the tips of the hairs where the surface turns away
//   from the eye (the Charlie sheen of cloth shading), broad and light-lit;
// - a soft terminator: light creeps a little past the edge of the shadow and
//   the dim side turns cooler, so shadows stay but never cut hard or go grey;
// - pearl: warm white facing the eye, a cooler white turned away, and a broad
//   silky highlight that shifts the same way.
// - strands (close-ups only, off by default): tiny strokes that lie the way
//   the fur runs and bend the light, never the colour. They are looked up with
//   the vertex's own place at rest (a table the model fills from its mesh, by
//   VERTEX_ID), so they are fixed to the skin however it bends; their mipmaps
//   fade to nothing, so strokes too small to see vanish instead of sparkling.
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

// Pearl light on the outline in a close-up, in place of the rim that yields.
uniform float skin_outline = 0.0;
uniform float skin_outline_power = 3.0;
uniform vec3 skin_outline_tint : source_color = vec3(1.0);
// Strands: how much they catch or lose of the sheen (0 = off), how far they
// lean the surface, and how much of that lean the body's shading takes.
uniform float skin_strand_light = 0.0;
uniform float skin_strand_lean = 0.0;
uniform float skin_strand_body = 0.3;
// Stronger within these places (rest space: centre, radius), by this much.
uniform float skin_strand_gain = 0.0;
uniform vec4 skin_strand_places[6];
uniform sampler2D skin_strand_map : filter_linear_mipmap_anisotropic, repeat_enable;
// Size of one tile of the map, across and along the strands (model units).
uniform vec2 skin_strand_tile = vec2(0.034, 0.068);
// Per vertex two texels: its place at rest, and its share of each flow.
uniform sampler2D skin_rest : filter_nearest, repeat_disable;
// A flow: the fur runs along an axis (w = 0: neck, arms) or away from the pole
// the axis points at (w = 1: the face), round an origin (xyz, rest space).
uniform vec4 skin_flow_origins[4];
uniform vec3 skin_flow_axes[4];

varying vec3 skin_rest_point;
varying vec4 skin_flow;
// The strands here: lean of the surface (view space) and light (w), -1 to 1.
varying vec4 skin_strands;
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

vec4 skin_fetch_rest(int texel) {
	int width = textureSize(skin_rest, 0).x;
	return texelFetch(skin_rest, ivec2(texel % width, texel / width), 0);
}

vec3 skin_get_rest(int vertex) {
	return skin_fetch_rest(vertex * 2).xyz;
}

vec4 skin_get_flow(int vertex) {
	return skin_fetch_rest(vertex * 2 + 1);
}

float skin_get_strand_gain(vec3 rest) {
	float most = 0.0;
	for (int i = 0; i < 6; i++) {
		float radius = skin_strand_places[i].w;
		if (radius > 0.0) {
			most = max(most, 1.0 - smoothstep(radius * 0.4, radius, distance(rest, skin_strand_places[i].xyz)));
		}
	}
	return 1.0 + skin_strand_gain * most;
}

// The strands at a point of the skin at rest: every flow lays the map round its
// axis (u = the turn round it, v = the way along the fur). The slopes are given
// in closed form, so the seam where a turn ends leaves no line.
vec4 skin_get_strands(vec3 rest, vec4 flow, vec3 rest_x, vec3 rest_y, vec3 view_x, vec3 view_y) {
	vec3 lean = vec3(0.0);
	float light = 0.0;
	for (int i = 0; i < 4; i++) {
		if (flow[i] < 0.01) {
			continue;
		}
		vec3 axis = skin_flow_axes[i];
		vec3 from = rest - skin_flow_origins[i].xyz;
		float along = dot(from, axis);
		vec3 radial = from - axis * along;
		float radius = max(length(radial), 0.0001);
		radial /= radius;
		vec3 side = normalize(cross(axis, abs(axis.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		vec3 across = cross(axis, radial);
		float turn = atan(dot(radial, cross(axis, side)), dot(radial, side)) / TAU;
		float way = along + radius;
		vec3 fur = axis + radial;
		if (skin_flow_origins[i].w > 0.5) {
			float reach = max(length(from), 0.0001);
			way = reach * acos(clamp(along / reach, -1.0, 1.0));
			fur = (radial * along - axis * radius) / reach;
		}
		// Tiles round the axis: always a whole number, doubled as the way round
		// gets longer, the two sizes fading into each other.
		float around = radius * TAU / skin_strand_tile.x;
		float level = log2(max(around, 1.0));
		float tiles = exp2(floor(level));
		float finer = fract(level);
		vec2 turn_slope = vec2(dot(rest_x, across), dot(rest_y, across)) / (radius * TAU);
		vec2 way_slope = vec2(dot(rest_x, fur), dot(rest_y, fur)) / skin_strand_tile.y;
		way /= skin_strand_tile.y;
		vec2 wide = textureGrad(skin_strand_map, vec2(turn * tiles, way),
			vec2(turn_slope.x * tiles, way_slope.x), vec2(turn_slope.y * tiles, way_slope.y)).rg;
		vec2 fine = textureGrad(skin_strand_map, vec2(turn * tiles * 2.0 + 0.37, way),
			vec2(turn_slope.x * tiles * 2.0, way_slope.x), vec2(turn_slope.y * tiles * 2.0, way_slope.y)).rg;
		vec2 strand = (mix(wide, fine, finer) * 255.0 - 128.0) / 127.0;
		strand /= sqrt(finer * finer + (1.0 - finer) * (1.0 - finer));
		// At the pole itself the strands would crowd into a point.
		strand *= flow[i] * smoothstep(0.3, 1.2, around);
		light += strand.x;
		lean += across * strand.y + normalize(fur) * strand.x * 0.6;
	}
	// The same direction on the skin as it is bent now: what the picture's own
	// slopes make of it.
	float xx = dot(rest_x, rest_x);
	float xy = dot(rest_x, rest_y);
	float yy = dot(rest_y, rest_y);
	float both = xx * yy - xy * xy;
	float to_x = dot(lean, rest_x);
	float to_y = dot(lean, rest_y);
	vec3 bent = both > xx * yy * 0.0001 ? (view_x * (to_x * yy - to_y * xy) + view_y * (to_y * xx - to_x * xy)) / both : vec3(0.0);
	float size = length(bent);
	bent = size > 0.0 ? bent / size * min(length(lean), 1.0) : vec3(0.0);
	return vec4(bent, light);
}

float skin_schlick(float cosine) {
	float m = 1.0 - cosine;
	float m2 = m * m;
	return m2 * m2 * m;
}

vec3 skin_light(vec3 normal, vec3 view, vec3 to_light, float roughness, vec4 strands) {
	vec3 hair = normalize(normal + strands.xyz * skin_strand_lean);
	float raw = mix(dot(normal, to_light), dot(hair, to_light), skin_strand_body);
	float lit = clamp(raw, 0.0, 1.0);
	float seen = clamp(dot(normal, view), 0.001, 1.0);
	vec3 half_way = normalize(view + to_light);
	float half_light = clamp(dot(half_way, to_light), 0.0, 1.0);
	float half_normal = clamp(dot(hair, half_way), 0.0, 1.0);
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
	return body + (fuzz + silk) * (skin_amount * max(1.0 + strands.w * skin_strand_light, 0.0));
}
