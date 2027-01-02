// O portal do laboratório: a pintura do modelo, clareada, com sombra simples de cima.
shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : filter_nearest_mipmap;
uniform float liga = 1.0;
varying vec3 n;
void vertex() { n = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() { vec3 c = texture(tex, UV).rgb; c = pow(c, vec3(0.72)) * 1.35; ALBEDO = c * (0.55 + 0.45 * smoothstep(-0.2, 0.5, dot(n, normalize(vec3(0.4, 0.7, -0.6))))) * mix(0.22, 1.0, liga); }
