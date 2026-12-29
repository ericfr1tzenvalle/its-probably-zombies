shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D tex : filter_nearest_mipmap, repeat_enable;
uniform highp sampler3D vol : filter_linear, repeat_disable;
uniform vec3 vol_o; uniform vec3 vol_s;
uniform float auto_luz = 0.0;
uniform vec4 cor : source_color = vec4(1.0);
uniform float usa_cor = 0.0;
uniform vec4 tiro = vec4(0.0); // clarão da arma: posição e força
varying vec3 wp; varying vec3 wn;
void vertex() { wp = VERTEX; wn = NORMAL; }
void fragment() {
	vec4 t = texture(tex, UV) * cor * mix(vec4(1.0), COLOR, usa_cor); if (t.a < 0.5) discard;
	vec3 b = mix(pow(t.rgb, vec3(0.72)), t.rgb, auto_luz), N = normalize(wn), V = CAMERA_POSITION_WORLD - wp; if (dot(N, V) < 0.0) N = -N;
	float d = dot(N, vec3(-0.49, 0.7, 0.51)), w = fwidth(d) + 0.01;
	float k = smoothstep(0.02 - w, 0.02 + w, d) * 0.62 + smoothstep(0.42 - w, 0.42 + w, d) * 0.38;
	vec3 lit = b * mix(vec3(0.34, 0.29, 0.45), vec3(0.54, 0.46, 0.64), k);
	vec3 soma = texture(vol, (wp + N * 0.7 - vol_o) / vol_s).rgb * 1.3;
	lit += (b * 1.8 + vec3(0.008)) * soma;
	if (tiro.w > 0.0) { vec3 q = tiro.xyz - wp; lit += (b + vec3(0.03)) * vec3(1.0, 0.65, 0.3) * tiro.w * max(0.0, 1.0 - dot(q, q) / 64.0); }
	float alto = max(lit.r, max(lit.g, lit.b)); if (alto > 0.9) lit *= (0.9 + (alto - 0.9) / (1.0 + (alto - 0.9) * 2.6)) / alto;
	lit = mix(lit, max(b, vec3(0.0)) * 1.5, auto_luz);
	float D = length(V); lit = mix(lit, vec3(0.018, 0.010, 0.028), (1.0 - exp(-D * D * 0.00016)) * (1.0 - auto_luz));
	if (auto_luz < 0.1 && wp.z < -44.3 && wp.y > 11.6 && abs(wp.x) < 7.0) lit *= 0.3; // costas do trono
	ALBEDO = lit;
}
