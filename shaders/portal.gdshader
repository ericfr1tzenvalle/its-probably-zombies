shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 cor = vec3(0.37, 0.9, 0.96);
uniform float forca = 1.0;
void fragment() { vec2 q = UV - 0.5; float r = length(q) * 2.0, a = atan(q.y, q.x), s = sin(a * 3.0 + r * 11.0 - TIME * 5.0) * 0.5 + 0.5, t = sin(a * 5.0 - r * 17.0 + TIME * 3.0) * 0.5 + 0.5; ALBEDO = cor * (step(0.55, s) * 0.7 + step(0.7, t) * 0.5 + smoothstep(0.4, 0.0, r)) * smoothstep(1.0, 0.7, r) * forca; }
