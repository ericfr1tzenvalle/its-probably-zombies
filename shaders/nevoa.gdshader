// Camada de neblina baixa, com duas ondas de ruído correndo.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 cor = vec3(0.4, 0.6, 0.5);
uniform float forca = 0.4;
uniform float escala = 0.16;
varying vec3 wp;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz * escala; float a = n(p + vec2(TIME * 0.05, TIME * 0.02)) * 0.6 + n(p * 2.7 - vec2(TIME * 0.07, 0.0)) * 0.4; vec2 e = min(UV, 1.0 - UV); float d = distance(wp, CAMERA_POSITION_WORLD);
	ALBEDO = cor; ALPHA = smoothstep(0.42, 0.85, a) * forca * smoothstep(0.0, 0.12, min(e.x, e.y)) * smoothstep(0.8, 4.0, d);
}
