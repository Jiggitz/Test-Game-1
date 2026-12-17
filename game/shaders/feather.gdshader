shader_type spatial;
render_mode cull_disabled;
// One feather: colour runs from the root to a darker tip, with a pale shaft
// down the middle, fine barbs across it and a soft dark edge.
// UV.x runs across the feather (0.5 is the shaft), UV.y from root (0) to tip (1).

uniform vec3 root_col : source_color = vec3(0.90, 0.48, 0.20);
uniform vec3 tip_col : source_color = vec3(0.40, 0.12, 0.06);
uniform float tip_from = 0.55;
uniform float sheen = 0.35;
uniform float rough = 0.45;
uniform float barbs = 1.0;
uniform float frost : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float t = UV.y;
	float x = abs(UV.x - 0.5) * 2.0;
	vec3 c = mix(root_col, tip_col, smoothstep(tip_from, 1.0, t));
	float barb = 0.5 + 0.5 * sin(t * 70.0 + x * 18.0);
	c *= 1.0 - barbs * 0.12 * barb;
	float shaft = 1.0 - smoothstep(0.03, 0.08, x);
	c = mix(c, root_col * 1.25 + 0.05, shaft * 0.55 * (1.0 - t * 0.7));
	c *= 0.62 + 0.38 * (1.0 - pow(x, 5.0));
	ALBEDO = c;
	METALLIC = sheen;
	ROUGHNESS = clamp(rough + barb * 0.08 * barbs, 0.05, 1.0);
}
