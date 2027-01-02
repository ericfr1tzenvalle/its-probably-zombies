extends Node3D
## Enfeites de Natal na área inicial (KayKit Holiday Bits). Só visual: nada tem colisão,
## e o que fica no chão está encostado em parede ou em cima do monumento.
const LIGADO := true # Natal: trocar para false desliga todos os enfeites e luzes
const PASTA := "res://assets/natal/"
const CORES := [Color(1, 0.18, 0.2), Color(1, 0.82, 0.25), Color(0.25, 1, 0.4), Color(0.3, 0.6, 1)]
var des
var _mat: ShaderMaterial
var _malhas := {}
var _aquecendo := false
var _fios: Array = [] # [posição, cor, fase]

func monta(d) -> void:
	if not LIGADO: return # des fica nulo, o pilar da fonte continua e o shader fica com natal = 0
	des = d
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/natal.gdshader"); _mat.set_shader_parameter("tex", load(PASTA + "holiday_bits_texture.png"))
	var borda := ShaderMaterial.new(); borda.shader = load("res://shaders/natal_borda.gdshader"); _mat.next_pass = borda
	var E: float = D.E
	# a árvore no alto da fonte, no lugar do pilar, e dois pinheiros no portão de trás
	for no in d.get_parent().find_children("cross_column*", "MultiMeshInstance3D", true, false): no.visible = false
	_poe("christmas_tree_decorated", Vector3(0, 0.6, 14.375), 3.8, 0.0)
	for x in [-3.6, 3.6]:
		_poe("christmas_tree_decorated", Vector3(x * 1.05, 0, 26.3), 3.0, PI)
	# presentes em volta do monumento (em cima da base, onde ninguém anda)
	var centro := Vector3(0, 0, 14.375)
	var caixas := ["present_A_red", "present_B_white", "present_C_yellow", "present_D_red", "present_E_green", "present_F_blue", "present_A_green", "present_B_blue", "present_sphere_A_red"]
	var cubos := caixas.filter(func(n): var t := _malha(n).get_aabb().size; return maxf(t.x, t.z) <= t.y * 1.3) # sem as caixas compridas e finas
	print("presentes da fonte: ", cubos)
	for anel in [[1.78, 18, 0.34, 0.08], [1.42, 14, 0.48, 0.14]]: # pequenos na frente, médios atrás
		for i in anel[1]:
			var a: float = TAU * i / anel[1] + anel[0]; var r: float = anel[0] + 0.1 * sin(i * 2.7)
			_poe(cubos[(i * 2 + int(anel[1])) % cubos.size()], centro + Vector3(sin(a) * r, 0.48, cos(a) * r), anel[2] + anel[3] * absf(sin(i * 1.9)), a + i * 0.7)
	_junta(centro)
	# montinhos encostados nas paredes perto da largada
	for m in [[-3.1, 26.4], [3.1, 26.4], [-4.4, 1.0], [4.5, 1.0]]:
		for k in 4:
			var nome: String = caixas[(k * 3 + int(m[0] + 9)) % caixas.size()]
			if nome == "present_F_blue": continue
			_poe(nome, Vector3(m[0] + (k - 1.5) * 0.42 * signf(m[0]), 0, m[1] + (0.12 if k % 2 else -0.12)), 0.4 + 0.12 * (k % 3), k * 1.3)
	_poe("snowman_A", Vector3(-6.4, 0, 26.35), 1.7, PI - 0.3); _poe("snowman_B", Vector3(6.4, 0, 26.35), 1.6, PI + 0.3)
	for x in [-2.55, 2.55]: _poe("candycane_small", Vector3(x, 0, 0.85), 1.5, 0.0 if x < 0 else PI)
	_poe("wreath", Vector3(-10.5, 2.5, 0.72), 1.1, 0.0); _poe("wreath", Vector3(0, 3.55, 0.75), 1.0, 0.0) # longe dos letreiros
	# pisca-pisca: na frente do cassino, no muro de trás e do topo do monumento até a fachada
	for x in range(-15, 15, 5): _fio(Vector3(x, 4.1, 0.75), Vector3(x + 5, 4.1, 0.75), 0.45, 14)
	for x in [-14.0, -8.0, 2.6, 8.0]: _fio(Vector3(x, 3.1, 26.55), Vector3(x + 5.4, 3.1, 26.55), 0.4, 14)
	for x in [-9.0, 9.0]: _fio(Vector3(0, 5.2, 14.375), Vector3(x, 4.2, 0.8), 0.7, 30); _fio(Vector3(0, 5.2, 14.375), Vector3(x * 1.3, 3.4, 26.5), 0.8, 30)
	# cordão em volta da fonte, caído em gomos
	for g in 8:
		var a0 := TAU * g / 8.0; var a1 := TAU * (g + 1) / 8.0
		for i in 8:
			var t := (i + 0.5) / 8.0; var ang := lerpf(a0, a1, t)
			_fios.append([Vector3(sin(ang) * 2.5, 0.68 - sin(t * PI) * 0.24, 14.375 + cos(ang) * 2.5), CORES[_fios.size() % 4], _fios.size() % 4])
	# cordão em espiral na árvore
	var copa := _malha("christmas_tree_decorated").get_aabb(); var raio := 3.8 / copa.size.y * maxf(copa.size.x, copa.size.z) * 0.5
	var fio := ImmediateMesh.new(); var preto := StandardMaterial3D.new(); preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; preto.albedo_color = Color("#0d1f14")
	fio.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, preto)
	for i in 193:
		var t := i / 192.0; var ang := t * TAU * 5.0; var r := lerpf(raio * 1.12, 0.3, t)
		var q := Vector3(sin(ang) * r, lerpf(1.3, 4.15, t), 14.375 + cos(ang) * r); fio.surface_add_vertex(q)
		if i % 2 == 0: _fios.append([q + Vector3(0, -0.04, 0), CORES[_fios.size() % 4], _fios.size() % 4])
	fio.surface_end()
	var nf := MeshInstance3D.new(); nf.mesh = fio; add_child(nf)
	d.mundo.set_shader_parameter("natal", 1.0); _mat.set_shader_parameter("natal", 1.0)
	_lampadas()

func _junta(centro: Vector3) -> void: # os presentes iguais da fonte viram um desenho só
	var g := {}
	for c in get_children(): if c is MeshInstance3D and c.material_override == _mat and c.position.y > 0.3 and Vector2(c.position.x, c.position.z - centro.z).length() < 2.2 and c.mesh != _malha("christmas_tree_decorated"): g.get_or_add(c.mesh, []).append(c)
	for m in g:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m; mm.instance_count = g[m].size(); for i in g[m].size(): mm.set_instance_transform(i, g[m][i].transform); g[m][i].free()
		var no := MultiMeshInstance3D.new(); no.multimesh = mm; no.material_override = _mat; no.visibility_range_end = 45.0; add_child(no)

func _malha(nome: String) -> Mesh:
	if not _malhas.has(nome):
		var no: Node = load(PASTA + nome + ".gltf").instantiate()
		var achados := no.find_children("*", "MeshInstance3D", true, false)
		if no is MeshInstance3D: achados.push_front(no)
		_malhas[nome] = achados[0].mesh
		no.free()
	return _malhas[nome]

## altura em unidades do mundo; o modelo assenta a base em p
func _poe(nome: String, p: Vector3, altura: float, giro: float) -> void:
	var m := _malha(nome); var bb := m.get_aabb(); var s := altura / bb.size.y
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = _mat
	var base := Basis(Vector3.UP, giro).scaled(Vector3.ONE * s); var c := bb.get_center()
	mi.transform = Transform3D(base, p - base * Vector3(c.x, bb.position.y, c.z))
	mi.visibility_range_end = 45.0; add_child(mi)

func _fio(a: Vector3, b: Vector3, barriga: float, n: int) -> void:
	for i in n:
		var t := (i + 0.5) / n
		_fios.append([a.lerp(b, t) - Vector3(0, sin(t * PI) * barriga, 0), CORES[_fios.size() % 4], _fios.size() % 4])

func _lampadas() -> void:
	var bola := SphereMesh.new(); bola.radius = 0.065; bola.height = 0.13; bola.radial_segments = 6; bola.rings = 3
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = bola; mm.instance_count = _fios.size()
	for i in _fios.size():
		mm.set_instance_transform(i, Transform3D(Basis(), _fios[i][0])); mm.set_instance_color(i, _fios[i][1]); mm.set_instance_custom_data(i, Color(_fios[i][2] * 0.5, 0, 0, 0))
	var no := MultiMeshInstance3D.new(); no.multimesh = mm; var m := ShaderMaterial.new(); m.shader = load("res://shaders/pisca.gdshader"); no.material_override = m; add_child(no)
	var q := QuadMesh.new(); q.size = Vector2(0.4, 0.4)
	var h: MultiMesh = mm.duplicate(); h.mesh = q
	var nh := MultiMeshInstance3D.new(); nh.multimesh = h; var mh := ShaderMaterial.new(); mh.shader = load("res://shaders/halo.gdshader"); nh.material_override = mh; add_child(nh)

func _process(_dt: float) -> void:
	if des == null: return
	var aq: bool = des.cam.global_position.y > 100.0 # no aquecimento a câmera olha de muito alto: nada pode sumir por distância
	if aq != _aquecendo:
		_aquecendo = aq
		for c in get_children():
			if c is GeometryInstance3D and c.material_override == _mat: c.visibility_range_end = 0.0 if aq else 45.0
	for k in ["sunC", "shC", "fogC", "fogD", "lz", "lc", "sol"]:
		var v = des.mundo.get_shader_parameter(k)
		if v != null: _mat.set_shader_parameter(k, v); if k.begins_with("fog"): _mat.next_pass.set_shader_parameter(k, v)
	# as luzes dos pinheiros clareiam o que está perto (e refletem na arma)
	var o: Vector3 = des.cam.global_position; var t := Time.get_ticks_msec() * 0.001
	if o.distance_to(Vector3(0, 1.4, 14.375)) < 9.0: des.acende(Vector3(0, 1.0, 14.375) + (o - Vector3(0, 1.4, 14.375)).normalized() * 2.5, 2.6, CORES[int(t * 2.2) % 4], 0.18)
	for p in [Vector3(-3.8, 1.8, 25.9), Vector3(3.8, 1.8, 25.9)]:
		if o.distance_to(p) < 9.0: des.acende(p, 3.6, CORES[int(t + p.x + p.z) % 4], 0.8)
