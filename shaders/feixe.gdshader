// Feixe de luz descendo de um buraco ou lâmpada, com poeira.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 cor = vec3(0.6, 0.7, 1.0);
uniform float forca = 0.22;
varying vec3 wp;
varying float lado;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 v = normalize(CAMERA_POSITION_WORLD - wp); vec3 no = normalize(mat3(MODEL_MATRIX) * vec3(NORMAL.x, 0.0, NORMAL.z) + vec3(0.0001)); lado = abs(dot(normalize(vec3(v.x, 0.0, v.z)), no)); }
void fragment() { float a = smoothstep(0.1, 0.95, lado) * (1.0 - UV.y * 0.75) * (0.65 + 0.35 * n(vec2(wp.x * 1.4 + wp.z, wp.y * 0.7 - TIME * 0.25))); ALBEDO = cor * a * forca * smoothstep(0.4, 2.5, distance(wp, CAMERA_POSITION_WORLD)); }
