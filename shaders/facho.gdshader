// Holofote varrendo o céu: feito em pontilhado (sem transparência), mais forte embaixo.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform vec3 cor = vec3(0.6, 0.8, 1.0);
void fragment() {
	int px = int(FRAGCOORD.x) % 4; int py = int(FRAGCOORD.y) % 4;
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	float lado = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float a = mix(0.08, 0.5, smoothstep(0.0, 1.0, UV.y)) * smoothstep(0.15, 0.8, lado) * 1.7;
	if ((float(m[py * 4 + px]) + 0.5) / 16.0 > a) discard;
	ALBEDO = cor * 0.85;
}
