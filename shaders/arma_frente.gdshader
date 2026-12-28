// Camada da arma: meio-termo (pixel do cenário + um pouco da paleta), nítida ou filtro forte (só a paleta).
shader_type canvas_item;
uniform sampler2D cores : filter_nearest, repeat_disable;
uniform float mistura = 0.45; // 0 = nítida
uniform float dor = 0.0;
uniform float escuro = 0.0;
float b4(ivec2 p) { int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5); return float(m[(p.y & 3) * 4 + (p.x & 3)]) / 16.0 - 0.47; }
bool vale(vec4 t) { return t.a > 0.5 && !(t.g > 0.97 && t.r < 0.03 && t.b < 0.03); } // verde puro = mão
void fragment() {
	ivec2 s = textureSize(TEXTURE, 0); vec3 c = vec3(0.0); ivec2 q = ivec2(UV * vec2(s) * 0.5);
	if (mistura > 0.0) {
		float n = 0.0;
		for (int i = 0; i < 4; i++) { vec4 t = texelFetch(TEXTURE, q * 2 + ivec2(i & 1, i >> 1), 0); if (vale(t)) { c += t.rgb; n += 1.0; } }
		if (n < 2.0) discard;
		c /= n;
		float l = dot(c, vec3(0.3, 0.59, 0.11)); vec3 c2 = c * mix(0.55, 1.18, smoothstep(0.03, 0.42, l));
		vec3 d = c2 + b4(q) * (0.035 + 0.075 * smoothstep(0.02, 0.3, l));
		ivec3 i3 = ivec3(clamp(d, 0.0, 1.0) * 63.0 + 0.5);
		vec3 pal = texelFetch(cores, ivec2((i3.b & 7) * 64 + i3.r, (i3.b >> 3) * 64 + i3.g), 0).rgb;
		c = mistura > 0.9 ? pal : mix(mix(c, clamp(c2, 0.0, 1.0), 0.5), pal, mistura);
	} else {
		vec4 t = texelFetch(TEXTURE, ivec2(UV * vec2(s)), 0);
		if (!vale(t)) discard;
		c = t.rgb;
	}
	float v = distance(UV, vec2(0.5));
	c *= mix(vec3(1.0), vec3(0.52, 0.56, 0.8) * (1.0 - 0.8 * smoothstep(0.12, 0.6, v)), escuro);
	c = mix(c, vec3(0.42, 0.06, 0.08), dor * smoothstep(0.35, 0.75, v));
	COLOR = vec4(c, 1.0);
}
