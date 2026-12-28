// Mão e arma do jogador: pintura já sombreada, tingida pela luz do lugar, sempre na frente do cenário.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D tex : filter_linear_mipmap;
uniform vec3 luz = vec3(1.0);
uniform vec3 tinta = vec3(1.0); // cor da arma turbinada
uniform bool pele = false;
uniform bool mao = false; // mãos e mangas: na camada da arma saem marcadas de verde
uniform int elem = 0; uniform float tempo = 0.0; uniform float esc = 1.0;
varying vec3 lp;
float h(vec3 p){ return fract(sin(dot(p, vec3(127.1,311.7,74.7)))*43758.5453); }
float ru(vec3 p){ vec3 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z); }
void vertex() {
	lp = VERTEX * esc; POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0); POSITION.z = mix(POSITION.w, POSITION.z, 0.06); }
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	if (pele) { c *= vec3(0.86, 0.83, 0.90); float m = dot(luz, vec3(0.333)); ALBEDO = c * mix(vec3(m), luz, 0.3); } // tom de pele que a paleta do jogo tem
	else ALBEDO = c * vec3(1.0, 0.97, 1.1) * tinta * luz;
	if (!pele && !mao && elem > 0) { // por cima da skin: só os veios andando
		vec3 q = floor(lp * 64.0) / 64.0;
		if (elem >= 6) { // elemento + pack-a-punch: veio na cor do elemento, borda roxa
			float n = ru(q*7.0 + vec3(tempo*0.6, -tempo*1.6, tempo*1.1)); float d = abs(n-0.5);
			float v = 1.0 - smoothstep(0.018, 0.062, d); float halo = 1.0 - smoothstep(0.06, 0.13, d);
			vec3 c1 = elem == 6 ? vec3(1.0,0.32,0.0) : elem == 7 ? vec3(0.10,0.80,1.0) : vec3(0.25,0.95,0.05);
			vec3 c2 = elem == 6 ? vec3(1.0,0.92,0.35) : elem == 7 ? vec3(0.90,1.0,1.0) : vec3(0.85,1.0,0.20);
			ALBEDO = mix(ALBEDO, vec3(0.55,0.03,0.75), halo*0.85);
			ALBEDO = mix(ALBEDO, mix(c1, c2, smoothstep(0.42,0.60, ru(q*11.0 - tempo))), v); }
		else if (elem == 5) { // pack-a-punch por cima de skin: veios fortes, a skin aparece no meio
			float n = ru(q*7.0 + vec3(tempo*0.6, -tempo*1.6, tempo*1.1)); float d = abs(n-0.5);
			float v = 1.0 - smoothstep(0.018, 0.062, d); float halo = 1.0 - smoothstep(0.05, 0.11, d);
			ALBEDO = mix(ALBEDO, vec3(0.35,0.02,0.55), halo*0.6);
			ALBEDO = mix(ALBEDO, mix(vec3(1.0,0.02,0.75), vec3(0.10,0.95,1.0), smoothstep(0.42,0.60, ru(q*11.0 - tempo))), v); }
		else if (elem == 4) { // pack-a-punch: camuflagem de energia se mexendo
			float n = ru(q*6.0 + vec3(tempo*0.5, -tempo*0.8, tempo*0.4)); float n2 = ru(q*12.0 - vec3(tempo*1.2, 0.0, tempo*0.7)); float g = dot(c, vec3(0.33));
			vec3 cam = mix(vec3(0.16,0.03,0.38), vec3(0.95,0.12,0.75), smoothstep(0.35, 0.68, n));
			cam = mix(cam, vec3(0.30,0.95,1.0), 1.0 - smoothstep(0.015, 0.06, abs(n2-0.5)));
			ALBEDO = mix(ALBEDO, cam * (0.45 + g*1.3) * (0.92 + 0.16*sin(tempo*5.0)), 0.82); }
		else if (elem == 1) { float n = ru(q*9.0 + vec3(0.0, -tempo*1.4, tempo*0.9)); float v = 1.0 - smoothstep(0.015, 0.075, abs(n-0.5));
			ALBEDO = mix(ALBEDO * vec3(1.12, 0.93, 0.85), mix(vec3(1.0,0.30,0.02), vec3(1.0,0.88,0.30), ru(q*14.0+tempo*3.0)), v); }
		else if (elem == 2) { float n = ru(q*7.0 + vec3(tempo*0.7, -tempo*2.2, tempo*1.6)); float v = 1.0 - smoothstep(0.008, 0.045, abs(n-0.5));
			ALBEDO = mix(ALBEDO * vec3(0.88, 0.98, 1.14), vec3(0.45,0.90,1.0), v); }
		else { float n = ru(q*vec3(9.0,6.0,9.0) + vec3(0.0, tempo*1.3, tempo*0.3)); float v = 1.0 - smoothstep(0.03, 0.10, abs(n-0.5));
			ALBEDO = mix(ALBEDO * vec3(0.90, 1.08, 0.86), mix(vec3(0.18,0.70,0.05), vec3(0.70,1.0,0.15), ru(q*16.0)), v); }
	}
	if (mao && CAMERA_VISIBLE_LAYERS == 2u) ALBEDO = vec3(0.0, 1.0, 0.0);
}
