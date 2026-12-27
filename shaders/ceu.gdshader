shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 sol = vec3(-0.49, 0.7, 0.51);
uniform vec3 cTop; uniform vec3 cMid; uniform vec3 cHor; uniform vec3 cHill;
varying vec3 dir;
float h1(float x) { return fract(sin(x * 127.1) * 43758.5); }
float ns(float x) { float i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h1(i), h1(i + 1.0), f); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { vec2 q = VERTEX.xy * 2.0; vec4 v = INV_PROJECTION_MATRIX * vec4(q, 0.5, 1.0); dir = mat3(INV_VIEW_MATRIX) * (v.xyz / v.w); POSITION = vec4(q, -0.99999, 1.0); }
void fragment() {
	vec3 d = normalize(dir); float e = d.y, a = atan(d.x, -d.z); vec3 c = mix(cHor, cMid, smoothstep(0.0, 0.22, e)); c = mix(c, cTop, smoothstep(0.2, 0.7, e));
	float s = dot(d, sol); c = mix(c, vec3(0.95, 0.97, 1.0), smoothstep(0.9925, 0.9932, s)); c += vec3(0.05, 0.08, 0.2) * pow(max(s, 0.0), 18.0); c += step(0.9975, h2(floor(vec2(a * 90.0, e * 90.0))));
	if (e > 0.03) { vec2 p = d.xz / (e + 0.18) * 1.1 + vec2(TIME * 0.01, 0.0); float n = n2(p * 1.4) * 0.6 + n2(p * 3.1) * 0.28 + n2(p * 7.0) * 0.12, g = fwidth(n) * 1.6; float m = smoothstep(0.6, 0.6 + g, n), i2 = smoothstep(0.66, 0.66 + g, n);
		vec3 cl = mix(cHor * 1.02, vec3(1.0, 0.97, 0.9), i2 * 0.2); c = mix(c, mix(cl, cMid * 1.4, 0.7), m * 0.85 * smoothstep(0.03, 0.14, e)); }
	for (int i = 0; i < 2; i++) { float q = float(i), x = (a + 3.2) * (3.0 + q * 2.5) + q * 17.0, me = floor(ns(x) * 4.0 + 0.5) / 4.0, H = 0.16 - 0.075 * q + me * (0.09 - 0.03 * q) + ns(x * 7.0) * 0.012;
		if (e < H) { c = mix(cHill, cHor, 0.5 - 0.35 * q) * (0.9 + 0.1 * step(0.5, fract(e * 60.0 + ns(x * 3.0) * 1.5))); if (e > H - 0.0045) c = vec3(0.07, 0.04, 0.09); } }
	ALBEDO = max(c, vec3(0.0));
}
