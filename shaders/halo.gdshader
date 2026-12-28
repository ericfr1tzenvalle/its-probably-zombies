// Brilho em volta de cada lâmpada acesa.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
varying float fase;
void vertex() { fase = INSTANCE_CUSTOM.x; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { float on = step(0.0, sin(TIME * 3.14159 * 3.0 + fase * 6.28318)); float a = max(0.0, 1.0 - length(UV - 0.5) * 2.0);
	ALBEDO = COLOR.rgb; ALPHA = a * a * 0.85 * on; }
