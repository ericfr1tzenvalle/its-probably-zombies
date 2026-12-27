shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
uniform bool mao = false;
void vertex() { POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX + normalize(NORMAL) * 0.0032, 1.0); POSITION.z = mix(POSITION.w, POSITION.z, 0.06); }
void fragment() { ALBEDO = mao && CAMERA_VISIBLE_LAYERS == 2u ? vec3(0.0, 1.0, 0.0) : vec3(0.07, 0.04, 0.09); }
