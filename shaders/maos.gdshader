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
uniform float extra = 0.0; uniform vec4 lz[6]; uniform vec3 lc[6]; uniform vec4 sir = vec4(0.0); uniform float sir_ang = 0.0;
float h(vec3 p){ return fract(sin(dot(p, vec3(127.1,311.7,74.7)))*43758.5453); }
float ru(vec3 p){ vec3 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z); }
float faixa(float d){ d = abs(d); return (1.0 - smoothstep(0.03, 0.045, d)) * 0.65 + (1.0 - smoothstep(0.045, 0.12, d)) * 0.45; }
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
	if (extra > 0.0) { // reflexo: uma faixa fina da cor da luz que corre por cima da mão e da arma
		vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 N = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 soma = vec3(0.0);
		float u = SCREEN_UV.x + SCREEN_UV.y * 0.22;
		for (int i = 0; i < 6; i++) { vec3 q = lz[i].xyz - wp; float r2 = dot(q * vec3(1.0, 0.4, 1.0), q * vec3(1.0, 0.4, 1.0)) / max(lz[i].w * lz[i].w * 1.6, 0.001); // altura pesa menos: poste alto também pega
			if (r2 < 1.0) { vec3 lv = (VIEW_MATRIX * vec4(lz[i].xyz, 1.0)).xyz; // anda conforme você passa ou vira
				float x = lv.x / max(length(lv.xz), 0.001);
				soma += lc[i] * faixa(u - 0.93 - x * 0.24) * min(1.0, (1.0 - r2) * 1.6) * (0.6 + 0.4 * max(0.0, dot(N, normalize(q)))); } }
		if (sir.w > 0.0) { vec3 v = sir.xyz - wp; float r = length(v.xz) / sir.w;
			if (r < 1.0) { float a = sir_ang - atan(-v.z, -v.x); float f = (1.0 - r) * (1.0 - smoothstep(3.0, 6.0, abs(v.y))) * 2.0;
				soma += vec3(1.3, 0.03, 0.08) * faixa(u - 0.93 - sin(a) * 0.27) * smoothstep(0.0, 0.5, cos(a)) * f;
				soma += vec3(0.02, 0.4, 1.5) * faixa(u - 0.93 + sin(a) * 0.27) * smoothstep(0.0, 0.5, -cos(a)) * f; } }
		float forca = clamp(max(soma.r, max(soma.g, soma.b)), 0.0, 1.0) * extra;
		ALBEDO = mix(ALBEDO, soma / max(max(soma.r, max(soma.g, soma.b)), 0.001) * (0.6 + dot(c, vec3(0.33)) * 0.6), forca * 0.36); } // bem de leve
	if (mao && CAMERA_VISIBLE_LAYERS == 2u) ALBEDO = vec3(0.0, 1.0, 0.0);
}
