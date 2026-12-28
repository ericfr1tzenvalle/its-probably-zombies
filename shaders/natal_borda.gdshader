// Contorno preto dos enfeites.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
uniform vec3 fogC = vec3(0.0); uniform float fogD = 0.002;
varying float f;
void vertex() { mat3 M = mat3(MODEL_MATRIX); vec3 s = vec3(length(M[0]), length(M[1]), length(M[2])); vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	f = length(CAMERA_POSITION_WORLD - w.xyz); w.xyz += normalize(M * (NORMAL / s)) * clamp(f * 0.0026, 0.008, 0.05); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * w; }
void fragment() { ALBEDO = mix(vec3(0.07, 0.04, 0.09), fogC, (1.0 - exp(-f * f * fogD)) * 0.75); }
