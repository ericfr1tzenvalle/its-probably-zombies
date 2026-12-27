class_name Ambiente
extends Node3D
## Clima de cada área: brilho (glow) do Environment, chuva, neblina, poeira, brasas, feixes de luz, lava e trovão.
var env: Environment
var des: Desenho
var chuva: GPUParticles3D
var poeira: GPUParticles3D
var brasas: GPUParticles3D
var folhas: GPUParticles3D
var vagalumes: GPUParticles3D
var grupos := {} # área -> nós que só aparecem nela
var com_energia: Array[Node3D] = []
var nivel := 2 # 2 tudo, 1 sem partículas pesadas, 0 o mínimo
var zona := 0
var raio_t := 12.0
var raio_f := 0.0
var _lento := 0.0
var auto := true
const MOLHADAS := [0, 2, 7]
func prepara(e: Environment, d: Desenho) -> void:
	env = e; des = d; env.glow_enabled = true; env.glow_intensity = 0.5; env.glow_strength = 1.0; env.glow_bloom = 0.0; env.glow_hdr_threshold = 0.92; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	for i in 7: env.set_glow_level(i, [0.7, 0.9, 0.7, 0.35, 0.0, 0.0, 0.0][i])
	env.adjustment_enabled = true
	chuva = _part(420, 0.85, Vector3(13, 0.2, 13), Vector3(0.6, -17, 0.3), 0, Color(0.55, 0.65, 0.85, 0.5), Vector2(0.022, 0.75), true); poeira = _part(90, 7, Vector3(9, 2.2, 9), Vector3(0.1, 0.05, 0.1), 0.25, Color(1, 0.85, 0.6, 0.65), Vector2(0.035, 0.035))
	brasas = _part(70, 4, Vector3(10, 1, 10), Vector3(0.2, 1.1, 0.1), 0.5, Color(1, 0.5, 0.12, 1), Vector2(0.05, 0.05)); folhas = _part(40, 6, Vector3(11, 1, 11), Vector3(1.3, -0.9, 0.5), 0.6, Color(0.55, 0.42, 0.2, 1), Vector2(0.1, 0.07)); vagalumes = _part(26, 5, Vector3(10, 1, 10), Vector3(0, 0.1, 0), 0.5, Color(0.7, 1, 0.3, 1), Vector2(0.06, 0.06))
	_monta()
func _part(n: int, vida: float, cx: Vector3, v: Vector3, solto: float, c: Color, t: Vector2, risco := false) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = n; p.lifetime = vida; p.preprocess = vida; p.local_coords = false; p.visibility_aabb = AABB(Vector3(-20, -20, -20), Vector3(40, 40, 40)); p.emitting = false; p.visible = false
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = cx; m.direction = v.normalized(); m.spread = 4.0 if risco else 60.0; m.initial_velocity_min = v.length() * 0.8; m.initial_velocity_max = v.length() * 1.2; m.gravity = Vector3.ZERO
	if solto > 0: m.turbulence_enabled = true; m.turbulence_noise_strength = solto; m.turbulence_noise_scale = 3.0; m.turbulence_influence_min = 0.05; m.turbulence_influence_max = 0.2
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.2, Color.WHITE); g.add_point(0.75, Color.WHITE); var gt := GradientTexture1D.new(); gt.gradient = g
	if not risco: m.color_ramp = gt
	p.process_material = m; var q := QuadMesh.new(); q.size = t; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.vertex_color_use_as_albedo = true; s.albedo_color = c; s.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y if risco else BaseMaterial3D.BILLBOARD_PARTICLES; s.disable_fog = true; q.material = s; p.draw_pass_1 = q; add_child(p); return p
func _no(z: int, malha: Mesh, sh: String, p: Vector3, par := {}, energia := false) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = malha; var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.render_priority = 3
	for k in par: m.set_shader_parameter(k, par[k])
	i.material_override = m; i.position = p; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); if not grupos.has(z): grupos[z] = []
	grupos[z].append(i); if energia: com_energia.append(i)
	return i
func _monta() -> void:
	# neblina baixa em três alturas
	for h in 3:
		for q in [[3, Rect2(-20, 24.6, 39, 27), Vector3(0.42, 0.62, 0.5), 0.6], [4, Rect2(-45, 26, 24, 24), Vector3(0.45, 0.32, 0.55), 0.42], [0, Rect2(-14, 0.5, 28, 23.4), Vector3(0.45, 0.42, 0.45), 0.13], [7, Rect2(35, -12, 31, 32), Vector3(0.4, 0.45, 0.65), 0.16]]:
			var pm := PlaneMesh.new(); pm.size = q[1].size * D.E; _no(q[0], pm, "nevoa", Vector3(q[1].get_center().x * D.E, 0.22 + h * 0.33, q[1].get_center().y * D.E), {cor = q[2], forca = q[3] * (1 - h * 0.22), escala = 0.15 + h * 0.04})
	# feixes: buracos do teto e lâmpadas
	for z in [5, 6]:
		for b in D.t.ENTR[z]: var c := CylinderMesh.new(); c.top_radius = 0.75; c.bottom_radius = 1.7; c.height = 6.4 if z == 5 else 5.5; c.radial_segments = 20; c.cap_top = false; c.cap_bottom = false; _no(z, c, "feixe", Vector3(b[3], c.height / 2, b[4]), {cor = Vector3(0.5, 0.62, 1.0), forca = 0.3})
	for q in [[-33, 38, 4, Vector3(0.6, 1.0, 0.4), 0.2, 3.0], [-33, 47.6, 4, Vector3(0.7, 0.35, 1.0), 0.34, 5.6], [0, -8, 0, Vector3(1.0, 0.8, 0.45), 0.2, 4.4], [0, -16, 0, Vector3(1.0, 0.8, 0.45), 0.2, 4.4]]: var c := CylinderMesh.new(); c.top_radius = 0.6; c.bottom_radius = 2.4; c.height = q[5]; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 20; _no(q[2], c, "feixe", Vector3(q[0] * D.E, q[5] / 2, q[1] * D.E), {cor = q[3], forca = q[4]}, q[2] == 0)
	var pl := PlaneMesh.new(); pl.size = Vector2(4.75, 4.75); _no(5, pl, "lava", Vector3(-32 * D.E, 1.55, -10.8 * D.E), {}, true)
	for p in [[-43, 9.6], [-43, 13.4], [-43, 17.2], [-28.4, 22.4], [-24.8, 22.4]]: var c := CylinderMesh.new(); c.top_radius = 0.7; c.bottom_radius = 0.7; c.height = 2.5; c.radial_segments = 20; c.cap_top = false; c.cap_bottom = false; _no(6, c, "liquido", Vector3(p[0] * D.E, 1.7, p[1] * D.E))
	var po := PlaneMesh.new(); po.size = Vector2(2.2, 2.2); _no(6, po, "portal", Vector3(D.t.TELE[0], 0.35, D.t.TELE[1]), {}, true); var al := PlaneMesh.new(); al.size = Vector2(3.4, 3.4); _no(4, al, "portal", Vector3(D.t.ALTAR[0], 0.47, D.t.ALTAR[1] + 0.4), {cor = Vector3(0.75, 0.15, 0.3), forca = 0.5})
func muda(z: int, vis: Array, energia: bool) -> void:
	zona = z
	for g in grupos: for n in grupos[g]: n.visible = (g in vis or (g == 0 and (1 in vis or 2 in vis))) and (energia or not n in com_energia) and (nivel > 0 or not "nevoa" in n.material_override.shader.resource_path)
	var ch := z in MOLHADAS and nivel > 0
	for q in [[chuva, ch], [poeira, z in [1, 4, 6] and nivel > 0], [brasas, z == 5 and nivel > 0], [folhas, z == 3 and nivel > 0], [vagalumes, z == 3 and nivel > 0]]: if q[0].visible != q[1]: q[0].visible = q[1]; q[0].emitting = q[1]; if q[1]: q[0].restart()
	env.glow_enabled = nivel > 0; var a: Array = [[1.0, 1.06, 1.08], [1.02, 1.05, 1.1], [1.0, 1.06, 1.05], [1.0, 1.08, 1.12], [1.02, 1.08, 1.1], [1.0, 1.08, 1.12], [1.02, 1.06, 1.08], [1.0, 1.08, 1.12]][maxi(z, 0)]; env.adjustment_brightness = a[0]; env.adjustment_contrast = a[1]; env.adjustment_saturation = a[2]
var resol := 2 # 360 linhas; 216 só quando o navegador está sem a placa de vídeo
const LINHAS := [216, 288, 360]
func passo(dt: float, dt_real: float) -> float: # devolve o clarão do relâmpago
	var c := des.cam.global_position; var f := -des.cam.global_basis.z; var fr := c + Vector3(f.x, 0, f.z) * 6; chuva.global_position = Vector3(fr.x, 9, fr.z); poeira.global_position = Vector3(fr.x, 2.2, fr.z); brasas.global_position = Vector3(fr.x, 0.8, fr.z); folhas.global_position = Vector3(fr.x, 6, fr.z); vagalumes.global_position = Vector3(fr.x, 1.2, fr.z)
	if auto and nivel > 0: # aparelho fraco: abaixa os efeitos sozinho; a imagem fica na mesma resolução
		_lento = maxf(0, _lento + (dt_real if dt_real > 0.031 else -dt_real * 0.7)); if _lento > 3:
			_lento = 0; nivel -= 1; get_parent().get_parent().get_parent().get_parent().refaz_ambiente()
	raio_f = maxf(0, raio_f - dt); raio_t -= dt
	if raio_t < 0: raio_t = randf_range(16, 42); if zona in MOLHADAS or zona == 3: raio_f = 0.42; get_tree().create_timer(randf_range(0.5, 1.6)).timeout.connect(func(): Som.toca("trovao", 0.7))
	return (1.0 if raio_f > 0.34 or (raio_f > 0.1 and raio_f < 0.22) else 0.25) * (0.9 if raio_f > 0 else 0.0)
