// Lâmpadas do pisca-pisca: cada uma com sua cor, acendendo em revezamento.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
varying float fase;
void vertex() { fase = INSTANCE_CUSTOM.x; }
void fragment() { float on = step(0.0, sin(TIME * 3.14159 * 3.0 + fase * 6.28318)); ALBEDO = mix(COLOR.rgb * 0.45, mix(COLOR.rgb, vec3(1.0), 0.3), on); }
