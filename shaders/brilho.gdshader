// Figuras que encaram a câmera: fumaça, brilho, mancha e as animações quadro a quadro.
// Eixo x: tamanho, giro, camada. Eixo y: deitado, proporção, tipo (0 textura, 1 animação, 2 animação tingida). Eixo z: soma de luz.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2DArray tex : filter_nearest_mipmap, repeat_disable;
uniform sampler2DArray efx : filter_nearest_mipmap, repeat_disable;
varying flat vec3 info;
varying flat vec4 cor;
varying vec2 u;
void vertex() {
	vec3 a = MODEL_MATRIX[0].xyz, b = MODEL_MATRIX[1].xyz, p = MODEL_MATRIX[3].xyz; float cs = cos(a.y), sn = sin(a.y);
	vec2 q = VERTEX.xy; q.y *= b.y; vec2 d = vec2(q.x * cs - q.y * sn, q.x * sn + q.y * cs) * a.x; info = vec3(a.z, b.z, MODEL_MATRIX[2].x); cor = COLOR; u = vec2(VERTEX.x + 0.5, 0.5 - VERTEX.y);
	vec3 w = p + (b.x > 0.5 ? vec3(d.x, 0.0, d.y) : INV_VIEW_MATRIX[0].xyz * d.x + INV_VIEW_MATRIX[1].xyz * d.y); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	vec4 c; if (info.y < 0.5) c = texture(tex, vec3(u, info.x)) * cor;
	else { c = texture(efx, vec3(u, info.x)); if (info.y > 1.5) c.rgb = mix(cor.rgb * c.r * 1.25, vec3(1.0), smoothstep(0.9, 1.0, c.r) * 0.8); else c.rgb *= cor.rgb; c.a *= cor.a; }
	c.a = min(c.a, 1.0); if (c.a < 0.01) discard; ALBEDO = max(c.rgb, vec3(0.0)) * c.a; ALPHA = c.a * (1.0 - info.z);
}
