// Luz de desenho animado do jogo: sol em dois tons, sombra pronta, até 6 luzes e neblina.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2DArray tex : filter_nearest_mipmap, repeat_enable;
uniform sampler2DArray zum : filter_nearest_mipmap, repeat_disable;
uniform sampler2D sombra : filter_nearest, repeat_disable;
uniform mat4 svp;
uniform vec3 sol = vec3(-0.49, 0.7, 0.51);
uniform vec3 sunC = vec3(1.0);
uniform vec3 shC = vec3(0.5);
uniform vec3 fogC = vec3(0.0);
uniform float fogD = 0.002;
uniform bool arma = false; // arma na mão: sem sombra e sempre na frente
uniform vec4 sir = vec4(0.0); // sirene: xyz e alcance
uniform float sir_ang = 0.0;
uniform vec4 lz[6];
uniform vec3 lc[6];
varying flat vec4 prm;
varying flat vec4 cor;
varying vec3 wp;
varying vec3 wn;
varying vec2 tc;
varying float frente;
void vertex() {
	prm = INSTANCE_CUSTOM; cor = COLOR; mat3 M = mat3(MODEL_MATRIX);
	vec3 s = vec3(length(M[0]), length(M[1]), length(M[2])); vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	wp = w.xyz; wn = normalize(M * (NORMAL / (s * s))); vec2 t = UV;
	if (prm.z > 0.0) { vec3 a = abs(NORMAL); vec2 d = a.x > 0.6 ? s.zy : a.y > 0.6 ? s.xz : s.xy; t = UV * d * prm.z; }
	if (prm.z < -1.5 && prm.z > -5.0) t.x = 1.0 - t.x;
	if (prm.z < -5.0) { // quadro da folha de zumbis, 3 por 3
		float c = mod(-prm.z, 20.0) - 10.0; if (prm.z < -25.0) t.x = 1.0 - t.x; const float k = 170.0 / 512.0;
		t = vec2((mod(c + 0.1, 3.0) - 0.1 + t.x) * k, 1.0 - (floor((c + 0.1) / 3.0) + 1.0 - t.y) * k);
	}
	tc = vec2(t.x, 1.0 - t.y); frente = UV2.x;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * w; if (arma) POSITION.z = mix(POSITION.w, POSITION.z, 0.06);
}
float prof(vec2 u) { vec2 r = texture(sombra, u).rg; return (floor(r.r * 255.0 + 0.5) * 256.0 + floor(r.g * 255.0 + 0.5)) / 65535.0; }
float toca(vec2 u, float z) { // média de 4 vizinhos
	vec2 p = u * 1024.0 - 0.5, f = fract(p), b = (floor(p) + 0.5) / 1024.0; const float e = 1.0 / 1024.0;
	return mix(mix(step(z, prof(b)), step(z, prof(b + vec2(e, 0.0))), f.x), mix(step(z, prof(b + vec2(0.0, e))), step(z, prof(b + vec2(e, e))), f.x), f.y);
}
#include "res://shaders/natal_luz.gdshaderinc"
void fragment() {
	if (prm.z > -1.0 && prm.z <= 0.01 && (abs(prm.y - 10.0) < 0.5 || abs(prm.y - 13.0) < 0.5 || (prm.y > 14.5 && prm.y < 18.5))) discard; // placas antigas
	bool ff = frente > 0.5 && prm.y >= 0.0; vec4 t;
	if (prm.z < -5.0) t = texture(zum, vec3(tc, prm.y)); else t = texture(tex, vec3(tc, ff ? prm.y : prm.x));
	if (t.a < 0.5 || (prm.z < -5.0 && frente < 0.5)) discard;
	float borda = 0.0; vec3 bcor = vec3(0.6, 1.0, 0.2);
	if (prm.z < -5.0 && prm.x > 0.5) { // zumbi se desfazendo: 10 + fração = gosma, 20 = fogo, 30 = choque
		float qt = fract(prm.x) * 1.12, m = fract(sin(dot(floor(tc * 256.0), vec2(127.1, 311.7))) * 43758.5) * 0.45 + fract(sin(dot(floor(tc * 48.0), vec2(269.5, 183.3))) * 43758.5) * 0.55;
		if (m < qt) discard; borda = step(m, qt + 0.1) * step(0.02, qt); if (prm.x > 29.5) bcor = vec3(0.35, 0.95, 1.0); else if (prm.x > 19.5) bcor = vec3(1.0, 0.55, 0.1);
	}
	vec3 b = cor.rgb * t.rgb, N = normalize(wn), eye = CAMERA_POSITION_WORLD; float d = dot(N, sol), s = 1.0;
	if (!arma) { vec4 sc = svp * vec4(wp, 1.0); vec3 q = sc.xyz * 0.5 + 0.5; if (all(greaterThan(q, vec3(0.0))) && all(lessThan(q, vec3(1.0)))) s = toca(q.xy, q.z - 0.0012 - 0.002 * (1.0 - clamp(d, 0.0, 1.0))); }
	float L = d * smoothstep(0.35, 0.65, s), w = fwidth(L) + 0.01;
	float k = smoothstep(0.02 - w, 0.02 + w, L) * 0.62 + smoothstep(0.42 - w, 0.42 + w, L) * 0.38;
	float h = step(0.62, fract((FRAGCOORD.x + FRAGCOORD.y) * 0.11));
	vec3 lit = b * mix(shC, sunC, k); lit *= 1.0 - 0.13 * h * (1.0 - smoothstep(0.0, 0.8, k)); lit *= 0.92 + 0.08 * N.y;
	for (int i = 0; i < 6; i++) { vec3 q2 = lz[i].xyz - wp; float r2 = dot(q2, q2) / max(lz[i].w * lz[i].w, 0.001); if (r2 < 1.0) { float a = 1.0 - r2; lit += b * lc[i] * a * a * (0.3 + 0.7 * max(0.0, dot(N, normalize(q2)))); } }
	if (sir.w > 0.0) { vec3 v = sir.xyz - wp; float r = length(v.xz) / sir.w; if (r < 1.0) { float c = dot(-v.xz / max(length(v.xz), 0.001), vec2(cos(sir_ang), sin(sir_ang)));
		vec3 f = vec3(1.0, 0.04, 0.08) * pow(max(c, 0.0), 3.0) + vec3(0.05, 0.55, 1.7) * pow(max(-c, 0.0), 3.0);
		lit += f * (1.0 - r) * (1.0 - smoothstep(3.0, 6.0, abs(v.y))) * (0.35 + 0.65 * max(0.0, dot(N, normalize(v)))) * (b * 2.2 + 0.3); } }
	lit += (b * 1.5 + 0.05) * natal_luz(wp, TIME);
	float alto = max(lit.r, max(lit.g, lit.b)); if (alto > 0.9) lit *= (0.9 + (alto - 0.9) / (1.0 + (alto - 0.9) * 2.6)) / alto; // luz forte não vira branco chapado
	lit = mix(lit, b * 1.25, cor.a); if (prm.w > 0.0) lit = mix(lit, vec3(1.0, 0.95, 0.85), prm.w);
	lit = mix(lit, bcor * 1.4, borda);
	float D = length(eye - wp); lit = mix(lit, fogC, (1.0 - exp(-D * D * fogD)) * (1.0 - cor.a * 0.6)); ALBEDO = lit;
}
