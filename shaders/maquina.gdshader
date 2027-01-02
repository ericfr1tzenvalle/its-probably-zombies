// Modelo pintado (máquina de armas): mais escuro e com a cor mais forte que os enfeites, senão a paleta do jogo lava tudo.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D tex : filter_linear_mipmap;
uniform float palco = 0.0; // clareia ela na hora da cena
uniform float fixo = 0.0; // 1 = cor chapada, sem a luz do lugar (a bandeja tem que ficar cinza sempre)
uniform vec3 sol = vec3(-0.49, 0.7, 0.51); uniform vec3 sunC = vec3(1.0); uniform vec3 shC = vec3(0.5);
uniform vec3 fogC = vec3(0.0); uniform float fogD = 0.002; uniform vec4 lz[6]; uniform vec3 lc[6];
varying vec3 wp; varying vec3 wn;
#include "res://shaders/natal_luz.gdshaderinc"
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 b = texture(tex, UV).rgb; vec3 cru = b; b = clamp(mix(vec3(dot(b, vec3(0.33))), b, 1.45), 0.0, 1.0); b = b * b * 0.35 + b * 0.33; vec3 N = normalize(wn);
	vec3 lit = b * mix(shC, sunC, smoothstep(0.0, 0.5, dot(N, normalize(sol)))) * 0.95;
	for (int i = 0; i < 6; i++) { vec3 q = lz[i].xyz - wp; float r2 = dot(q, q) / max(lz[i].w * lz[i].w, 0.001);
		if (r2 < 1.0) { float a = 1.0 - r2; lit += (b * 0.7 + 0.08) * lc[i] * a * a * (0.3 + 0.7 * max(0.0, dot(N, normalize(q)))) * 0.6; } }
	lit += (b * 0.9 + 0.03) * natal_luz(wp, TIME);
	lit = mix(lit, cru, fixo);
	lit += (b * 0.9 + 0.02) * palco * (1.0 - fixo);
	float D = length(CAMERA_POSITION_WORLD - wp); ALBEDO = mix(lit, fogC, 1.0 - exp(-D * D * fogD)); }
