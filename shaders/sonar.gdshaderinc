// Shared by every shader the sonar touches (room surfaces, the ripple pass,
// the marine snow). The Sonar node sets these uniforms on every registered
// material. A pulse is a cylinder growing from its origin (distance measured
// on the floor plane), each with its own speed and reach. occlusion_map
// holds, per pulse (row) and per direction (column), how far the pulse gets
// before a rock stops it.
// The look is a wave of light (sonar_light): a soft bright band that lights
// the surfaces it passes, shaded towards a point above its origin, with soft
// shadows behind rock (a penumbra that widens with distance, never pure
// black), then the lit surfaces fade slowly back into the dark.

const int PULSE_SLOTS = 4;

uniform vec3 pulse_origin[4];
// Seconds since the pulse was sent; below 0 = unused slot.
uniform float pulse_age[4];
// World units per second, and how far the pulse reaches.
uniform float pulse_speed[4];
uniform float pulse_radius[4];
uniform float occlusion_bias = 0.3;
// Radial softness of a shadow's start behind a rock (units).
uniform float occlusion_soft = 0.35;
// The top of a rock the pulse hits is shown this far back from its front edge
// (points above top_reach_height only), so its outline closes.
uniform float top_reach = 2.6;
uniform float top_reach_height = 0.5;
uniform sampler2D occlusion_map : filter_linear, repeat_enable;
// Penumbra: its angle (radians) per unit behind the rock, relative to the
// distance from the origin, and its widest angle.
uniform float penumbra_rate = 0.35;
uniform float penumbra_max = 0.22;
// Light left in a shadow right behind the rock / far behind it (never black),
// and the distance (units) over which it goes from one to the other.
uniform float shadow_light_near = 0.08;
uniform float shadow_light_far = 0.25;
uniform float shadow_fade = 8.0;
// The wave's light: colour, strength, the light's height above the origin,
// seconds until the lit surfaces are dark again, fall-off with distance.
uniform vec3 wave_color : source_color = vec3(0.65, 0.82, 0.95);
uniform float wave_energy = 14.0;
uniform float wave_height = 1.5;
uniform float wave_fade = 3.6;
uniform float wave_falloff = 0.05;
// The front band: its peak, the soft lead ahead of it and the length of its
// tail (units); how much its light wraps round surfaces that face away (0 =
// plain facing, 1 = lights everything evenly); the light it leaves behind
// (then fading over wave_fade).
uniform float wave_peak = 3.0;
uniform float wave_lead = 0.5;
uniform float wave_tail = 1.3;
uniform float wave_wrap = 0.55;
uniform float wave_rest = 0.7;
// AtmosphereLook (all off by default): the hue the light turns into as it
// ages and with the distance from the origin; the water glowing in it (the
// silt haze) and the small life answering it (moss, glints in the sand).
uniform vec3 wave_rest_color : source_color = vec3(0.65, 0.82, 0.95);
uniform float wave_rest_by_age = 0.0;
uniform float wave_rest_by_distance = 0.0;
uniform vec3 mist_color : source_color = vec3(0.0);
uniform float mist_glow = 0.0;
uniform float mist_linger = 0.5;
// Units the glow in the haze keeps away from a rock's shadow.
uniform float mist_margin = 0.7;
uniform vec3 life_color : source_color = vec3(0.0);
uniform float life_glow = 0.0;
// Share of the sand's polished grains (they glint in every light and twinkle
// as the camera moves; 1 = all of them).
uniform float grain_share = 1.0;
// Marine snow: how far the front pushes a particle outward (units) and the
// seconds it takes to drift back.
uniform float push_distance = 0.5;
uniform float push_settle = 1.4;

float sonar_blocker(float angle, float row, float height) {
	return texture(occlusion_map, vec2(angle, row)).r + occlusion_bias
		+ top_reach * smoothstep(top_reach_height, top_reach_height + 0.3, height);
}

// The terms of pulse slot i at a world point; false for an unused slot.
// visible = inside its reach and not behind rock (soft: a penumbra that
// widens with distance behind the rock), behind = distance (units) past the
// nearest rock in that direction, since = seconds since its front passed
// (below 0 = not yet), along = units behind the front (below 0 = ahead).
bool sonar_pulse(int i, vec3 world, out float visible, out float behind, out float since, out float along) {
	visible = 0.0;
	behind = 0.0;
	since = -1.0;
	along = -1.0;
	float age = pulse_age[i];
	if (age < 0.0) {
		return false;
	}
	float speed = max(pulse_speed[i], 0.01);
	float reach = pulse_radius[i];
	vec3 offset = world - pulse_origin[i];
	float dist = length(offset.xz);
	float angle = atan(offset.z, offset.x) / TAU + 0.5;
	float row = (float(i) + 0.5) / float(PULSE_SLOTS);
	float widest = penumbra_max / TAU;
	float nearest = min(sonar_blocker(angle, row, world.y),
		min(sonar_blocker(angle - widest, row, world.y), sonar_blocker(angle + widest, row, world.y)));
	behind = max(dist - nearest, 0.0);
	float spread = min(penumbra_rate * behind / max(dist, 0.5), penumbra_max) / TAU;
	// The taps are shifted by a noise fixed to the world (a different shift
	// for every point), so the penumbra is a smooth gradient with a fine grain
	// instead of seven copies of the shadow's edge (radial streaks).
	float jitter = fract(sin(dot(world.xz, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	float seen = 0.0;
	for (int k = -3; k <= 3; k++) {
		float blocker = sonar_blocker(angle + (float(k) + jitter) * spread / 3.0, row, world.y);
		seen += 1.0 - smoothstep(blocker, blocker + occlusion_soft, dist);
	}
	seen /= 7.0;
	float rim = 1.0 - smoothstep(reach * 0.8, reach, dist);
	visible = seen * rim;
	since = age - dist / speed;
	along = since * speed;
	return true;
}

// The wave front passing right now (0-1), for the marine snow's flash.
float sonar_front(vec3 world) {
	float result = 0.0;
	for (int i = 0; i < PULSE_SLOTS; i++) {
		float visible;
		float behind;
		float since;
		float along;
		if (!sonar_pulse(i, world, visible, behind, since, along)) {
			continue;
		}
		float band = along < 0.0 ? exp(along / wave_lead) : exp(-along / wave_tail);
		result = max(result, band * visible);
	}
	return result;
}

// How much of the pulses' light falls here (times albedo, sonar_hue and
// wave_energy; turned = how far its hue has gone from wave_color to
// wave_rest_color, clear = in the pulse's own sight, not in a rock's shadow;
// both 0-1): the soft bright front band, then the light it leaves behind
// fading slowly; shaded by the surface's facing towards a point above the
// origin; soft shadows behind rock.
float sonar_light(vec3 world, vec3 normal, out float turned, out float clear) {
	float result = 0.0;
	turned = 0.0;
	clear = 0.0;
	for (int i = 0; i < PULSE_SLOTS; i++) {
		float visible;
		float behind;
		float since;
		float along;
		if (!sonar_pulse(i, world, visible, behind, since, along)) {
			continue;
		}
		float rim = 1.0 - smoothstep(pulse_radius[i] * 0.8, pulse_radius[i], length((world - pulse_origin[i]).xz));
		float shadow_light = mix(shadow_light_near, shadow_light_far, smoothstep(0.0, shadow_fade, behind));
		float seen = visible / max(rim, 0.0001);
		float light = rim * mix(shadow_light, 1.0, seen);
		vec3 to_light = pulse_origin[i] + vec3(0.0, wave_height, 0.0) - world;
		float lambert = max(dot(normal, normalize(to_light)), 0.0);
		float wrapped = mix(lambert, 1.0, wave_wrap);
		float band;
		float rest = 0.0;
		float aged = 0.0;
		if (along < 0.0) {
			band = exp(along / wave_lead);
		} else {
			float t = clamp(since / max(wave_fade, 0.01), 0.0, 1.0);
			band = exp(-along / wave_tail);
			rest = (1.0 - band) * (1.0 - t) * (1.0 - t);
			aged = (1.0 - band) * smoothstep(0.0, 0.5, t);
		}
		float falloff = 1.0 / (1.0 + dot(to_light, to_light) * wave_falloff);
		float amount = light * falloff * (wave_peak * band * wrapped + wave_rest * rest * lambert);
		if (amount > result) {
			result = amount;
			clear = visible;
			float far = clamp(length((world - pulse_origin[i]).xz) / max(pulse_radius[i], 0.01), 0.0, 1.0);
			turned = clamp(aged * wave_rest_by_age + far * wave_rest_by_distance, 0.0, 1.0);
		}
	}
	return result;
}

// How strongly the small life answers this much of the pulse's light: it wakes
// quickly, never flares with the front, and only in the pulse's own full
// sight (nothing in a rock's shadow or its soft edge).
float sonar_life(float lit, float clear) {
	return lit / (1.0 + 2.5 * lit) * smoothstep(0.6, 1.0, clear);
}

vec3 sonar_hue(float turned) {
	return mix(wave_color, wave_rest_color, turned);
}

// The light of the pulses in the water itself (the silt haze): the front,
// then a glow fading with the lit surfaces. The haze is far too coarse to show
// a penumbra, and its blocks reach past a rock's shadow line: it takes the
// nearest rock of five directions round its own and stops a little before it,
// so nothing glows in front of what the rock hides.
float sonar_mist(vec3 world) {
	float result = 0.0;
	for (int i = 0; i < PULSE_SLOTS; i++) {
		float age = pulse_age[i];
		if (age < 0.0) {
			continue;
		}
		vec3 offset = world - pulse_origin[i];
		float dist = length(offset.xz);
		float since = age - dist / max(pulse_speed[i], 0.01);
		if (since < 0.0 || dist > pulse_radius[i]) {
			continue;
		}
		float angle = atan(offset.z, offset.x) / TAU + 0.5;
		float row = (float(i) + 0.5) / float(PULSE_SLOTS);
		float aside = mist_margin / max(dist, mist_margin) / TAU;
		float blocker = textureLod(occlusion_map, vec2(angle, row), 0.0).r;
		for (int k = 1; k <= 2; k++) {
			float turn = aside * float(k) * 0.5;
			blocker = min(blocker, min(textureLod(occlusion_map, vec2(angle - turn, row), 0.0).r,
				textureLod(occlusion_map, vec2(angle + turn, row), 0.0).r));
		}
		float visible = (1.0 - smoothstep(blocker - mist_margin, blocker, dist))
			* (1.0 - smoothstep(pulse_radius[i] * 0.6, pulse_radius[i], dist));
		float t = clamp(since / max(wave_fade, 0.01), 0.0, 1.0);
		float band = exp(-since * pulse_speed[i] / wave_tail);
		result = max(result, visible * (band + mist_linger * (1.0 - band) * (1.0 - t) * (1.0 - t)) / (1.0 + dist * dist * wave_falloff));
	}
	return result;
}

// How far the fronts have pushed a point outward (marine snow): out with the
// front, then drifting back over push_settle seconds.
vec3 sonar_push(vec3 world) {
	vec3 result = vec3(0.0);
	for (int i = 0; i < PULSE_SLOTS; i++) {
		float visible;
		float behind;
		float since;
		float along;
		if (!sonar_pulse(i, world, visible, behind, since, along)) {
			continue;
		}
		vec2 out_dir = normalize((world - pulse_origin[i]).xz + vec2(0.0001));
		float amount = smoothstep(-wave_lead, wave_tail * 0.5, along) * exp(-max(since, 0.0) / max(push_settle, 0.01));
		result += vec3(out_dir.x, 0.0, out_dir.y) * amount * push_distance * visible;
	}
	return result;
}
