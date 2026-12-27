// Mão e arma do jogador: pintura já sombreada, tingida pela luz do lugar, sempre na frente do cenário.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D tex : filter_nearest_mipmap;
uniform vec3 luz = vec3(1.0);
uniform vec3 tinta = vec3(1.0); // cor da arma turbinada
uniform bool pele = false;
void vertex() { POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0); POSITION.z = mix(POSITION.w, POSITION.z, 0.06); }
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	if (pele && c.r > c.g * 1.35 && c.r < 0.5) c = mix(c, vec3(0.62, 0.36, 0.27), 0.75); // a palma vinha quase preta
	if (pele) { c *= vec3(0.80, 0.69, 0.68); float m = dot(luz, vec3(0.333)); ALBEDO = c * mix(vec3(m), luz, 0.3); } // tom de pele que a paleta do jogo tem
	else ALBEDO = c * vec3(1.0, 0.97, 1.1) * tinta * luz;
}
