// Acabamento: ondas de choque, separação de cor, vinheta, e a imagem vira 33 cores com pontilhado.
shader_type canvas_item;
uniform sampler2D cores : filter_nearest, repeat_disable; // a cor da paleta mais perto de cada cor, já calculada
uniform vec2 tam = vec2(467.0, 216.0);
uniform float dor = 0.0;
uniform float racha = 0.0; // separa vermelho e azul em pancada forte
uniform float vinheta = 0.35;
uniform vec4 onda[3]; // x, y, raio, força
uniform float calor = 0.0;
uniform float escuro = 0.0; // onda de blecaute
float b4(ivec2 p) { int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5); return float(m[(p.y & 3) * 4 + (p.x & 3)]) / 16.0 - 0.47; }
void fragment() {
	ivec2 q = ivec2(UV * tam); vec2 u = UV, asp = vec2(tam.x / tam.y, 1.0);
	for (int i = 0; i < 3; i++) if (onda[i].w > 0.001) { vec2 d = (UV - onda[i].xy) * asp; float l = length(d), k = (l - onda[i].z) / 0.09; if (abs(k) < 1.0) u -= d / max(l, 0.001) / asp * (1.0 - k * k) * onda[i].w * 0.05; }
	if (calor > 0.0) u.x += sin(UV.y * 60.0 + TIME * 7.0) * 0.0009 * calor;
	vec3 c = texture(TEXTURE, u).rgb; if (racha > 0.01) { vec2 o = (UV - 0.5) * 0.022 * racha; c.r = texture(TEXTURE, u + o).r; c.b = texture(TEXTURE, u - o).b; }
	float l = dot(c, vec3(0.3, 0.59, 0.11)), v = distance(UV, vec2(0.5)); c *= mix(0.55, 1.18, smoothstep(0.03, 0.42, l)); c *= 1.0 - vinheta * smoothstep(0.38, 0.78, v); c += b4(q) * (0.035 + 0.075 * smoothstep(0.02, 0.3, l));
	c *= mix(vec3(1.0), vec3(0.52, 0.56, 0.8) * (1.0 - 0.8 * smoothstep(0.12, 0.6, v)), escuro);
	c = mix(c, vec3(0.42, 0.06, 0.08), dor * smoothstep(0.35, 0.75, v));
	ivec3 i3 = ivec3(clamp(c, 0.0, 1.0) * 63.0 + 0.5); COLOR = vec4(texelFetch(cores, ivec2((i3.b & 7) * 64 + i3.r, (i3.b >> 3) * 64 + i3.g), 0).rgb, 1.0);
}
