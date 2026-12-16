shader_type spatial;
render_mode cull_disabled;
// Polished metal with worn patches. The Stillness covers it in pale rime.

uniform vec3 tint : source_color = vec3(0.83, 0.64, 0.26);
uniform float rough = 0.3;
uniform float metal = 1.0;
uniform float wear = 0.5;
uniform float detail = 1.0;
uniform float frost : hint_range(0.0, 1.0) = 0.0;
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_power = 0.0;

varying vec3 wp;
varying vec3 wn;

float hash(vec3 p) {
	p = fract(p * 0.3183 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float big = noise(wp * 3.5 * detail);
	float fine = noise(wp * 22.0 * detail);
	float patina = smoothstep(0.45, 0.9, big * 0.7 + fine * 0.3) * wear;
	vec3 col = mix(tint, tint * vec3(0.42, 0.36, 0.34), patina);
	float r = clamp(rough + patina * 0.28 + (fine - 0.5) * 0.12, 0.08, 1.0);
	float rime = smoothstep(1.02 - frost * 1.15, 1.25 - frost * 1.15, big * 0.55 + fine * 0.3 + max(wn.y, 0.0) * 0.25);
	rime *= step(0.01, frost);
	ALBEDO = mix(col, vec3(0.72, 0.82, 0.92) * (0.8 + fine * 0.3), rime);
	METALLIC = metal * (1.0 - rime * 0.9);
	ROUGHNESS = mix(r, 0.75, rime);
	EMISSION = glow * glow_power * (1.0 - rime) + vec3(0.10, 0.16, 0.24) * rime * 0.5;
}
