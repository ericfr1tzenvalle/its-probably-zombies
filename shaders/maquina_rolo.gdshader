// Rolo nos dentes da máquina de armas: a faixa de desenhos gira em volta do cilindro.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D faixa : filter_linear_mipmap, repeat_enable;
uniform float pos = 0.0; uniform float borra = 0.0; uniform vec3 luz = vec3(1.0);
uniform vec3 cores[5]; uniform vec3 cor_fim = vec3(1.0); uniform float fim = -1.0; // cor da raridade: sorteada em cada casa, e a certa na casa em que para
varying vec3 q;
void vertex() { q = VERTEX; }
void fragment() {
	float a = atan(q.x, q.z) / 1.75; float s = pos + a + 0.5; float n = mod(floor(s), 13.0); float f = fract(s);
	vec2 uv = vec2(q.y + 0.5, (n + 1.0 - f) / 13.0); vec2 m = vec2(0.0);
	for (int i = -2; i <= 2; i++) m += textureLod(faixa, uv + vec2(0.0, float(i) * borra * 0.010), 0.0).rg * 0.2;
	float casa = floor(s); vec3 cr = abs(casa - fim) < 0.5 ? cor_fim : cores[int(mod(casa * 3.0 + floor(casa / 5.0), 5.0))];
	vec3 c = mix(vec3(0.97, 0.90, 0.74), vec3(0.06, 0.03, 0.08), m.g); c = mix(c, cr, m.r);
	c *= mix(1.0, 0.45, smoothstep(0.25, 0.6, abs(a))); if (abs(q.y) > 0.46) c *= 0.35;
	ALBEDO = mix(c * luz, cr, m.r * (1.0 - smoothstep(0.35, 0.6, abs(a))) * step(abs(casa - fim), 0.5)); }
