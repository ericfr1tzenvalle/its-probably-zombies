// Líquido dos tubos do laboratório: brilho que ondula e bolhas subindo.
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 cor = vec3(0.35, 1.0, 0.45);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void fragment() {
	float b = 0.0; for (int i = 0; i < 2; i++) { float s = 9.0 + float(i) * 7.0; vec2 q = vec2(UV.x * s, UV.y * s * 0.8 + TIME * (0.9 + float(i) * 0.5)), c = floor(q), f = fract(q) - 0.5; float r = h(c + float(i) * 17.0); if (r > 0.72) { float d = length(f + vec2(sin(TIME * 2.0 + r * 9.0) * 0.15, 0.0)); b += smoothstep(0.3, 0.24, d) - 0.7 * smoothstep(0.2, 0.14, d); } }
	float v = 0.16 + 0.1 * sin(UV.y * 9.0 + TIME * 1.3 + sin(UV.x * 12.0)), a = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0); ALBEDO = cor * (v + a * 0.5 + b * 0.6);
}
