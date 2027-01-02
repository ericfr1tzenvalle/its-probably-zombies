// Luz que os cordões de Natal jogam no cenário: fachada, muro de trás e volta da fonte, piscando.
uniform float natal = 0.0;
vec3 natal_cor(float s, float t) {
	int i = int(mod(floor(s) + floor(t * 2.2), 4.0));
	vec3 c = i == 0 ? vec3(1.0, 0.1, 0.12) : i == 1 ? vec3(1.0, 0.72, 0.15) : i == 2 ? vec3(0.1, 1.0, 0.25) : vec3(0.15, 0.45, 1.0);
	return c * (mod(floor(s) + floor(t * 3.0), 2.0) < 0.5 ? 1.0 : 0.3);
}
vec3 natal_fio(vec3 p, vec3 q, float alcance, float s, float t) { float a = max(0.0, 1.0 - length(q - p) / alcance); return natal_cor(s, t) * a * a; }
vec3 natal_luz(vec3 p, float t) {
	if (natal <= 0.0 || abs(p.x) > 18.5 || p.z < -2.8 || p.z > 29.9) return vec3(0.0);
	vec3 o = vec3(0.0);
	o += natal_fio(p, vec3(clamp(p.x, -15.0, 15.0), 3.8, 0.75), 3.4, p.x / 1.4, t);
	o += natal_fio(p, vec3(clamp(p.x, -14.0, 13.4), 2.8, 26.55), 3.2, p.x / 1.4, t);
	vec2 v = p.xz - vec2(0.0, 14.375); float r = max(length(v), 0.001);
	o += natal_fio(p, vec3(v.x / r * 2.75, 0.4, 14.375 + v.y / r * 2.75), 1.1, atan(v.y, v.x) * 2.55, t) * 0.55;
	o += natal_fio(p, vec3(v.x / r * 0.9, clamp(p.y, 0.9, 3.8), 14.375 + v.y / r * 0.9), 0.9, p.y * 3.0 + atan(v.y, v.x), t) * 0.45;
	return o * natal * 0.6;
}
