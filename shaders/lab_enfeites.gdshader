// Pinturas dos enfeites do laboratório num atlas só: mesma luz e névoa do mundo, animação por peça.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_disable;
uniform float energia = 1.0;
uniform vec3 sol = vec3(-0.49, 0.7, 0.51);
uniform vec3 sunC = vec3(1.0);
uniform vec3 shC = vec3(0.5);
uniform vec3 fogC = vec3(0.0);
uniform float fogD = 0.002;
uniform vec4 lz[6];
uniform vec3 lc[6];
varying vec3 wp;
varying vec3 wn;
varying flat vec2 casa;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); casa = floor(UV2 + vec2(0.5)); }
vec4 pega(vec2 uv) { return texture(tex, (casa + vec2(4.0 / 256.0) + clamp(uv, 0.0, 1.0) * (248.0 / 256.0)) / vec2(6.0, 4.0)); }
vec2 girar(vec2 v, float a) {
	return vec2(cos(a) * v.x - sin(a) * v.y, sin(a) * v.x + cos(a) * v.y);
}
float brilho(vec3 c) {
	float h = max(c.r, max(c.g, c.b));
	float l = min(c.r, min(c.g, c.b));
	return smoothstep(0.12, 0.36, h - l) * smoothstep(0.25, 0.65, h);
}
float ciano(vec3 c) {
	return smoothstep(0.06, 0.25, min(c.g, c.b) - c.r) * smoothstep(0.28, 0.65, c.g);
}
float amarelo(vec3 c) {
	return smoothstep(0.15, 0.42, min(c.r, c.g) - c.b) * smoothstep(0.25, 0.6, c.r);
}
float circulo(vec2 uv, vec2 centro, vec2 escala, float raio) {
	float d = length((uv - centro) * escala);
	return 1.0 - smoothstep(raio - 0.007, raio + 0.007, d);
}
vec3 vivo(vec3 c, float mascara, float t, float en, float intensidade, float escuro) {
	float pulsacao = 1.0 + intensidade * sin(t);
	return mix(c, c * mix(escuro, pulsacao, en), clamp(mascara, 0.0, 1.0));
}

void fragment() {
	vec2 uv = UV;
	vec4 original = pega(uv);
	if (original.a < 0.5) discard;
	vec3 cor = original.rgb;
	int modo = int(COLOR.r * 10.0 + 0.5);
	float en = clamp(energia, 0.0, 1.0);
	float fase_objeto = COLOR.g;
	float t = TIME;
	float fase = fase_objeto * 6.283185;
	if (modo == 3) { // exaustor: pás giram dentro do aro, moldura permanece imóvel.
		vec2 centro = vec2(0.498, 0.514);
		vec2 escala = vec2(1.0, 419.0 / 424.0);
		vec2 p = (uv - centro) * escala;
		float interior = 1.0 - smoothstep(0.305, 0.332, length(p));
		vec2 q = centro + girar(p, -(t * 2.6 + fase) * en) / escala;
		cor = mix(cor, pega(q).rgb, interior * en);
	} else if (modo == 7) { // amostras: vidro preso no suporte; líquido ondula e bolhas sobem.
		float tubo = uv.x < 0.365 ? 0.0 : (uv.x < 0.63 ? 1.0 : 2.0);
		float cx = 0.236 + tubo * 0.26;
		float lateral = 1.0 - smoothstep(0.058, 0.078, abs(uv.x - cx));
		// O suporte central e as tampas nunca se movem.
		float superior = smoothstep(0.275, 0.31, uv.y) * (1.0 - smoothstep(0.452, 0.47, uv.y));
		float inferior = smoothstep(0.614, 0.64, uv.y) * (1.0 - smoothstep(0.92, 0.956, uv.y));
		float vidro = lateral * max(superior, inferior) * brilho(cor);
		vec2 q = uv + vec2(sin(t * 1.6 + tubo + uv.y * 18.0) * 0.004, sin(t * 2.0 + tubo * 1.7 + uv.x * 35.0) * 0.007) * en * vidro;
		cor = mix(cor, pega(q).rgb, vidro);
		float bolhas = 0.0;
		for (int k = 0; k < 3; k++) {
			float fk = float(k);
			float sobe = fract(t * (0.16 + fk * 0.035) + fk * 0.36 + tubo * 0.19 + fase_objeto);
			vec2 b = vec2(cx + sin(fk * 2.27 + t * 0.85 + tubo) * 0.035, 0.945 - sobe * 0.64);
			float d = length((uv - b) * vec2(1.0, 366.0 / 495.0));
			float r = 0.009 + fk * 0.0025;
			bolhas += (1.0 - smoothstep(r - 0.004, r + 0.003, d)) * (1.0 - smoothstep(0.90, 1.0, sobe));
		}
		cor = mix(cor, min(cor * 1.12 + vec3(0.18), vec3(1.0)), clamp(bolhas * vidro * en * 0.65, 0.0, 1.0));
		cor = vivo(cor, vidro * 0.65, t * 1.3 + tubo + fase, en, 0.065, 0.72);
	} else if (modo == 5) { // CRT: onda oscila dentro do vidro, sem mover a moldura.
		float tela = smoothstep(0.205, 0.23, uv.x) * (1.0 - smoothstep(0.79, 0.82, uv.x));
		tela *= smoothstep(0.21, 0.24, uv.y) * (1.0 - smoothstep(0.61, 0.64, uv.y));
		vec2 q = uv + vec2(sin(t * 1.7 + uv.y * 9.0) * 0.011, sin(t * 2.4 + uv.x * 8.0) * 0.004) * tela * en;
		cor = mix(cor, pega(q).rgb, tela);
		cor = vivo(cor, ciano(cor), t * 2.1 + fase, en, 0.09, 0.07);
	} else if (modo == 6) { // terminal de acesso: cadeado/pixel de status pulsa discretamente.
		cor = vivo(cor, ciano(cor), t * 2.0 + fase, en, 0.12, 0.08);
	} else if (modo == 4) { // lâmpada: variação leve, sem piscadas estroboscópicas.
		float m = amarelo(cor) * smoothstep(0.64, 0.71, uv.y);
		cor = vivo(cor, m, t * 1.8 + fase, en, 0.08, 0.16);
	} else if (modo == 1) { // caixa: dois indicadores, sem mover alavanca nem fusível.
		float m = circulo(uv, vec2(0.610, 0.300), vec2(1.0, 550.0 / 504.0), 0.082);
		m += circulo(uv, vec2(0.80, 0.305), vec2(1.0, 550.0 / 504.0), 0.082);
		cor = vivo(cor, (ciano(cor) + amarelo(cor)) * m, t * 2.4 + fase, en, 0.13, 0.12);
	} else if (modo == 2) { // painel: somente os indicadores à direita.
		float m = smoothstep(0.80, 0.83, uv.x) * (1.0 - smoothstep(0.94, 0.96, uv.x));
		m *= smoothstep(0.075, 0.10, uv.y) * (1.0 - smoothstep(0.58, 0.61, uv.y));
		cor = vivo(cor, brilho(cor) * m, t * 2.5 + fase + uv.y * 5.0, en, 0.12, 0.1);
	} else if (modo == 8) { // medidor: indicadores inferiores, ponteiro original preservado.
		float m = smoothstep(0.68, 0.71, uv.y) * (1.0 - smoothstep(0.48, 0.50, uv.x));
		cor = vivo(cor, (ciano(cor) + amarelo(cor)) * m, t * 2.1 + fase, en, 0.11, 0.1);
	}
	vec3 N = normalize(wn);
	float L = smoothstep(-0.2, 0.7, dot(N, sol));
	vec3 lit = cor * mix(shC, sunC, 0.5 + 0.5 * L);
	for (int i = 0; i < 6; i++) { vec3 q2 = lz[i].xyz - wp; float r2 = dot(q2, q2) / max(lz[i].w * lz[i].w, 0.001); if (r2 < 1.0) { float a = 1.0 - r2; lit += cor * lc[i] * a * a * (0.3 + 0.7 * max(0.0, dot(N, normalize(q2)))); } }
	// o que é tela, vidro ou lâmpada continua aceso enquanto há energia
	float aceso = (modo >= 3 ? 1.0 : 0.0) * max(ciano(cor), modo == 4 ? amarelo(cor) : 0.0) * en;
	if (modo == 7) aceso = brilho(cor) * mix(0.75, 1.0, en);
	lit = mix(lit, cor * 1.15, aceso);
	float D = length(CAMERA_POSITION_WORLD - wp);
	lit = mix(lit, fogC, (1.0 - exp(-D * D * fogD)) * (1.0 - aceso * 0.6));
	ALBEDO = clamp(lit, vec3(0.0), vec3(1.0));
}
