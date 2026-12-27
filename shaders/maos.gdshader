// Mão e arma do jogador: pintura já sombreada, tingida pela luz do lugar, sempre na frente do cenário.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D tex : filter_linear_mipmap;
uniform vec3 luz = vec3(1.0);
uniform vec3 tinta = vec3(1.0); // cor da arma turbinada
uniform bool pele = false;
uniform bool mao = false; // mãos e mangas: na camada da arma saem marcadas de verde
void vertex() { POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0); POSITION.z = mix(POSITION.w, POSITION.z, 0.06); }
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	if (pele) { c *= vec3(0.86, 0.83, 0.90); float m = dot(luz, vec3(0.333)); ALBEDO = c * mix(vec3(m), luz, 0.3); } // tom de pele que a paleta do jogo tem
	else ALBEDO = c * vec3(1.0, 0.97, 1.1) * tinta * luz;
	if (mao && CAMERA_VISIBLE_LAYERS == 2u) ALBEDO = vec3(0.0, 1.0, 0.0);
}
