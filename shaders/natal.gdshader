// Enfeites de Natal: textura do pacote, com o mesmo sol, sombra, luzes e névoa do cenário.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D tex : filter_nearest_mipmap;
uniform vec3 sol = vec3(-0.49, 0.7, 0.51); uniform vec3 sunC = vec3(1.0); uniform vec3 shC = vec3(0.5);
uniform vec3 fogC = vec3(0.0); uniform float fogD = 0.002; uniform vec4 lz[6]; uniform vec3 lc[6];
varying vec3 wp; varying vec3 wn;
#include "res://shaders/natal_luz.gdshaderinc"
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 b = texture(tex, UV).rgb; vec3 N = normalize(wn);
	vec3 lit = b * mix(shC, sunC, smoothstep(0.0, 0.5, dot(N, normalize(sol)))) * 0.95;
	for (int i = 0; i < 6; i++) { vec3 q = lz[i].xyz - wp; float r2 = dot(q, q) / max(lz[i].w * lz[i].w, 0.001);
		if (r2 < 1.0) { float a = 1.0 - r2; lit += (b * 0.7 + 0.08) * lc[i] * a * a * (0.3 + 0.7 * max(0.0, dot(N, normalize(q)))) * 0.6; } }
	lit += (b * 0.9 + 0.03) * natal_luz(wp, TIME);
	float D = length(CAMERA_POSITION_WORLD - wp); ALBEDO = mix(lit, fogC, 1.0 - exp(-D * D * fogD)); }
