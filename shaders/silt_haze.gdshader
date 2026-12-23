shader_type fog;
// Silt haze (natural look): a layer of drifting haze over the sea floor that
// the lights shine into (the Echo's pulse and both players' own lights): it
// barely shows on its own (no ambient is injected into it, Darkness sets
// volumetric_fog_ambient_inject 0), but scatters visibly wherever a real
// light reaches it, and its accumulated depth along the view ray fades
// distant parts of a room into the dark on its own (built into Godot's
// volumetric fog), so it reads as depth without hiding anything close.
// `base_share` keeps a floor under the cloud pattern, so the haze never
// drops to nothing between clouds (that was why it read as too faint).
// Densest at the floor, gone at `height`, in slow clouds that drift with
// `drift` (world units per second).
// With an AtmosphereLook the haze can also glow by itself where a pulse has
// just passed (mist_glow; 0 = never, the default).

#include "res://shaders/sonar.gdshaderinc"

uniform float density = 0.16;
uniform float height = 1.8;
uniform float cloud_size = 7.0;
uniform vec2 drift = vec2(0.12, 0.05);
uniform vec3 color : source_color = vec3(0.5, 0.68, 0.85);
uniform float base_share : hint_range(0.0, 1.0) = 0.55;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i), hash(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash(i + vec3(0.0, 1.0, 0.0)), hash(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash(i + vec3(0.0, 0.0, 1.0)), hash(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash(i + vec3(0.0, 1.0, 1.0)), hash(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z);
}

void fog() {
	float layer = 1.0 - smoothstep(0.0, height, WORLD_POSITION.y);
	vec3 p = vec3((WORLD_POSITION.xz - drift * TIME) / cloud_size, TIME * 0.02);
	float cloud = noise(p) * 0.65 + noise(p * 2.3 + 4.0) * 0.35;
	float pattern = mix(base_share, 1.0, smoothstep(0.25, 0.8, cloud));
	DENSITY = density * layer * pattern;
	ALBEDO = color;
	if (mist_glow > 0.0 && layer > 0.0) {
		EMISSION = mist_color * mist_glow * layer * pattern * sonar_mist(WORLD_POSITION);
	}
}
