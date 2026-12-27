// Metal derretido: placas escuras boiando no brilho.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
varying vec2 p;
vec2 h2(vec2 q) { return fract(sin(vec2(dot(q, vec2(127.1, 311.7)), dot(q, vec2(269.5, 183.3)))) * 43758.5); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	if (distance(UV, vec2(0.5)) > 0.5) discard;
	vec2 q = p * 1.5 + vec2(sin(TIME * 0.3 + p.y), cos(TIME * 0.27 + p.x)) * 0.35, i = floor(q), f = fract(q); float a = 9.0, b = 9.0;
	for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) { vec2 g = vec2(float(x), float(y)), o = h2(i + g); o = 0.5 + 0.42 * sin(TIME * 0.6 + 6.28 * o); float d = length(g + o - f); if (d < a) { b = a; a = d; } else if (d < b) b = d; }
	float e = b - a, k = 1.0 - smoothstep(0.02, 0.3, e); ALBEDO = mix(vec3(0.5, 0.09, 0.03), mix(vec3(1.0, 0.45, 0.08), vec3(1.0, 0.95, 0.55), smoothstep(0.6, 1.0, k)), smoothstep(0.1, 0.7, k)) * (0.9 + 0.12 * sin(TIME * 2.0 + p.x));
}
