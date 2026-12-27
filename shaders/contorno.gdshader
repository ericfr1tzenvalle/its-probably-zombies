// Contorno preto: a mesma malha, um pouco maior e virada do avesso.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
uniform vec3 fogC = vec3(0.0);
uniform float fogD = 0.002;
uniform float grossura = 0.0051;
uniform bool arma = false;
varying float f;
void vertex() {
	mat3 M = mat3(MODEL_MATRIX); vec3 s = vec3(length(M[0]), length(M[1]), length(M[2])); vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	float D = length(CAMERA_POSITION_WORLD - w.xyz); f = D; w.xyz += normalize(M * (CUSTOM0.xyz / s)) * clamp(D * grossura, 0.0022, 0.09) * 1.4;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * w; if (arma) POSITION.z = mix(POSITION.w, POSITION.z, 0.06);
	if (INSTANCE_CUSTOM.w < 0.0 || INSTANCE_CUSTOM.z < 0.0) POSITION = vec4(2.0, 2.0, 2.0, 1.0);
}
void fragment() { vec3 c = mix(vec3(0.07, 0.04, 0.09), fogC, (1.0 - exp(-f * f * fogD)) * 0.75); ALBEDO = c; }
