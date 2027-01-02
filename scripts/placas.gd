extends Node3D
## Placas em neon: halo, piscada, luz na parede e holofotes no céu.
const AUMENTO := 1.35
var maquina: Array[Sprite3D] = []
var _tex_maq := []
var _saindo := [0.0, 0.0, 0.0, 0.0]
var _tinha := [0, 0, 0, 0]
var _placas := []
var _fachos := []
var _t := 0.0
var _roleta: Node3D
var _eventos: Node3D
var _bola: Sprite3D
var dado := Node3D.new()
var facho_caixa: MeshInstance3D
var _halo: GradientTexture2D

func _mat(cor: Color, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = cor; m.albedo_texture = tex; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; return m

func _placa(n: String, p: Vector3, yaw: float, larg: float) -> Sprite3D:
	var s := Sprite3D.new(); s.texture = load("res://arte/%s.png" % n); s.pixel_size = larg / s.texture.get_width(); s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD; s.shaded = false; s.position = p; s.rotation.y = yaw; add_child(s); return s

func monta(des) -> void:
	# centro, largura e altura medidos nas placas antigas
	var H := PI / 2
	_halo = GradientTexture2D.new(); var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); _halo.gradient = g; _halo.fill = GradientTexture2D.FILL_RADIAL; _halo.fill_from = Vector2(0.5, 0.5); _halo.fill_to = Vector2(1, 0.5)
	_sobre("letreiro", Vector3(0, 8.6, 0.56), 0, 12.6, 3.7, Color(1.0, 0.4, 0.15))
	for z in [-18.86, -20.7, -22.54, -24.38]: _sobre("caca", Vector3(-14.7, 2.3, z), H, 1.55, 1.15, Color(1.0, 0.25, 0.3))
	_sobre("caca", Vector3(-14.58, 2.3, 14.95), H, 1.55, 1.15, Color(1.0, 0.25, 0.3))
	_sobre("roleta", Vector3(-15.57, 5.0, -10.35), H, 2.9, 1.7, Color(1.0, 0.2, 0.25))
	_sobre("roda", Vector3(0, 6.0, -26.78), 0, 3.3, 1.7, Color(1.0, 0.3, 0.6))
	_sobre("dobro", Vector3(38.4, 3.1, 1.84), -H, 3.0, 1.5, Color(0.2, 0.8, 1.0))
	for m in [[7.13, 0.82, 0.0], [-10.35, 29.62, 0.0], [-51.79, 49.45, H], [-34.5, -26.72, 0.0], [-20.31, 20.7, -H], [66.7, 22.24, PI]]: _sobre("muni", Vector3(m[0], 2.5, m[1]), m[2], 2.7, 0.85, Color(1.0, 0.75, 0.2))
	_holofotes()
	_vantagens(des)
	_texturas(des.mundo.get_shader_parameter("tex"))
	var E := D.E
	_roleta = _placa("roleta_disco", Vector3(-13.75 * E + 0.26, 2.9, -9 * E), H, 3.4)
	_placa("seta", Vector3(-13.75 * E + 0.34, 4.45, -9 * E), H, 0.42)
	_bola = _placa("bola", Vector3.ZERO, H, 0.24)
	_eventos = _placa("roda_disco", Vector3(0, 3.4, -23.36 * E + 0.18), 0, 4.1)
	_placa("seta", Vector3(0, 5.3, -23.36 * E + 0.28), 0, 0.5)
	add_child(dado)
	var faces := [[Vector3(0, 0, 1), Vector3.ZERO], [Vector3(0, 0, -1), Vector3(0, PI, 0)], [Vector3(1, 0, 0), Vector3(0, H, 0)], [Vector3(-1, 0, 0), Vector3(0, -H, 0)], [Vector3(0, 1, 0), Vector3(-H, 0, 0)], [Vector3(0, -1, 0), Vector3(H, 0, 0)]]
	for i in 6:
		var f := _placa("dado%d" % (i + 1), Vector3.ZERO, 0, 0.62); remove_child(f); dado.add_child(f); f.position = faces[i][0] * 0.3; f.rotation = faces[i][1]; f.double_sided = false
	facho_caixa = _cone(0.3, 1.5, 26.0, Color(0.3, 1.0, 0.85)); add_child(facho_caixa)
	for n in get_children(): if n != facho_caixa and not n in _fachos: n.set_meta("zona", D.zona(n.position.x, n.position.z))
func olha(m: int) -> void: for n in get_children(): var z: int = n.get_meta("zona", -1); n.visible = z < 0 or m >> z & 1

func _texturas(ta: Texture2DArray) -> void:
	_troca(ta, "rolos", load("res://arte/rolos.png").get_image()); _troca(ta, "pip3", load("res://arte/dado3.png").get_image()); _troca(ta, "pip5", load("res://arte/dado5.png").get_image())
	var liso := Image.create(256, 256, false, Image.FORMAT_RGBA8); liso.fill(Color(0.2, 0.05, 0.24)); _troca(ta, "feltro", liso)

func _troca(ta: Texture2DArray, nome: String, im: Image) -> void:
	var i: int = D.camada[nome]; var velha := ta.get_layer_data(i); im = im.duplicate()
	if im.is_compressed(): im.decompress()
	im.clear_mipmaps(); im.resize(velha.get_width(), velha.get_height()); if velha.has_mipmaps(): im.generate_mipmaps()
	im.convert(velha.get_format()); ta.update_layer(im, i)

func _cone(base: float, topo: float, alto: float, cor: Color) -> MeshInstance3D:
	var c := CylinderMesh.new(); c.top_radius = topo; c.bottom_radius = base; c.height = alto; c.radial_segments = 12; c.cap_top = false; c.cap_bottom = false
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/facho.gdshader"); m.set_shader_parameter("cor", Vector3(cor.r, cor.g, cor.b))
	var f := MeshInstance3D.new(); f.mesh = c; f.material_override = m; return f

func maquinas(rol: Dictionary, roda: Dictionary) -> void:
	_roleta.basis = Basis(Vector3.UP, PI / 2) * Basis(Vector3.BACK, rol.a)
	_eventos.basis = Basis(Vector3.BACK, roda.a)
	# a bola corre ao contrário e para em cima, onde a seta marca o número
	var a: float = -rol.a * 2.0 if rol.st else 0.0; var r := 1.2
	_bola.position = _roleta.position + Vector3(0.06, cos(a) * r, sin(a) * r)

func _sobre(n: String, centro: Vector3, yaw: float, lmax: float, alt: float, cor: Color) -> void:
	var t: Texture2D = load("res://arte/%s.png" % n); var larg := minf(lmax, alt * t.get_width() / t.get_height()) * AUMENTO; var h := larg * t.get_height() / t.get_width()
	var p := centro + Vector3(0, maxf(0.0, (h - alt * 0.6) / 2.0), 0); var frente := Vector3(sin(yaw), 0, cos(yaw))
	var s := _placa(n, p, yaw, larg)
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(larg * 1.7, h * 2.1); q.mesh = m; q.material_override = _mat(Color(cor, 0.42), _halo); q.position = p - frente * 0.03; q.rotation.y = yaw; add_child(q)
	_placas.append({s = s, on = t, off = load("res://arte/%s_off.png" % n), halo = q.material_override, cor = cor, p = p + frente * 1.2, r = maxf(4.0, larg * 1.3), fase = randf() * 20.0})

func _holofotes() -> void:
	var cores := [Color(0.6, 0.8, 1.0), Color(1.0, 0.4, 0.8), Color(1.0, 0.85, 0.45), Color(0.3, 0.95, 0.95)]
	var onde := [Vector3(-34, 0, -44), Vector3(30, 0, -48), Vector3(-66, 0, 36), Vector3(74, 0, 40)]
	for i in 4:
		var pe := Node3D.new(); pe.position = onde[i]; add_child(pe)
		var c := CylinderMesh.new(); c.top_radius = 3.6; c.bottom_radius = 0.5; c.height = 80; c.radial_segments = 12; c.cap_top = false; c.cap_bottom = false
		var f := MeshInstance3D.new(); f.mesh = c; var mf := ShaderMaterial.new(); mf.shader = load("res://shaders/facho.gdshader"); mf.set_shader_parameter("cor", Vector3(cores[i].r, cores[i].g, cores[i].b)); f.material_override = mf; f.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100)); f.position.y = 40; pe.add_child(f); _fachos.append(pe)

func _process(dt: float) -> void:
	_t += dt
	for i in _fachos.size(): _fachos[i].rotation = Vector3(sin(_t * 0.23 + i * 1.7) * 0.38, 0, sin(_t * 0.31 + i * 2.9) * 0.45)
	for q in _placas:
		var f := fmod(_t + q.fase, 7.0)
		var apaga := (f < 0.09) or (f > 0.2 and f < 0.27) # duas piscadas a cada 7 s
		q.s.texture = q.off if apaga else q.on
		q.halo.albedo_color = Color(q.cor, 0.05 if apaga else 0.4 + 0.12 * sin(_t * 3.0 + q.fase))

func luzes(des, olho: Vector3) -> void:
	var perto := _placas.filter(func(q): return olho.distance_to(q.p) < 22.0)
	perto.sort_custom(func(a, b): return olho.distance_squared_to(a.p) < olho.distance_squared_to(b.p))
	for i in mini(2, perto.size()):
		var q = perto[i]
		if q.s.texture == q.on: des.acende(q.p, q.r, q.cor, 0.9)

func placa_perto(n: String, p: Vector3) -> Sprite3D:
	for s in _placas:
		var sp: Sprite3D = s.s
		if sp.texture == s.on or sp.texture == s.off:
			if s.on.resource_path.ends_with("/%s.png" % n) and Vector2(sp.position.x - p.x, sp.position.z - p.z).length() < 1.5: return sp
	return null

var maq_vida: Sprite3D
var _tex_vida := []
func _vantagens(des) -> void: # máquinas desenhadas no lugar das de blocos
	var onde: Array = D.t.PPOS; var yaws := [0.0, -PI / 2, PI, PI / 2]
	var corpos := [Color(0.28, 0.02, 0.05), Color(0.02, 0.16, 0.12), Color(0.45, 0.24, 0.03), Color(0.07, 0.05, 0.32)]
	var pilha: Array = [des.mapa]
	while pilha:
		var n: Node = pilha.pop_back(); pilha.append_array(n.get_children())
		if not n is MultiMeshInstance3D: continue
		var mm: MultiMesh = n.multimesh
		for i in mm.instance_count:
			var x: Transform3D = n.global_transform * mm.get_instance_transform(i); var bb: AABB = x * mm.mesh.get_aabb(); var c := bb.get_center()
			if maxf(bb.size.x, bb.size.z) > 1.7 or c.y > 3.3: continue
			for q in onde:
				if Vector2(c.x - q[0], c.z - q[1]).length() < 0.8: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0)))
	for i in 4:
		var t := []
		for e in ["off", "on", "saindo"]: t.append(load("res://arte/perk%d_%s.png" % [i, e]))
		_tex_maq.append(t)
		var yaw: float = yaws[i]; var frente := Vector3(sin(yaw), 0, cos(yaw)); var meio := Vector3(onde[i][0], 1.6, onde[i][1])
		var s := _placa("perk%d_on" % i, meio + frente * 0.52, yaw, 1.0); s.pixel_size = 3.2 / s.texture.get_height(); maquina.append(s)
		var cx := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(s.texture.get_width() * s.pixel_size * 0.68, 2.2, 0.9); cx.mesh = bm
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = corpos[i]; cx.material_override = m; cx.position = Vector3(meio.x, 1.1, meio.z); cx.rotation.y = yaw; add_child(cx)
	if D.VIDA_EXTRA: _vida_extra()

func _vida_extra() -> void:
	for e in ["off", "on"]: _tex_vida.append(load("res://arte/vida_%s.png" % e))
	var meio := Vector3(D.vida.x, 1.6, D.vida.y); maq_vida = _placa("vida_on", meio + Vector3(0, 0, -0.52), PI, 1.0); maq_vida.pixel_size = 3.2 / maq_vida.texture.get_height()
	var cx := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(maq_vida.texture.get_width() * maq_vida.pixel_size * 0.68, 2.2, 0.9); cx.mesh = bm
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.02, 0.14, 0.17); cx.material_override = m; cx.position = Vector3(meio.x, 1.1, meio.z); add_child(cx)

func vantagens(des, vant: Array, energia: bool, olho: Vector3, dt: float) -> void:
	if maq_vida: maq_vida.texture = _tex_vida[1 if energia else 0]
	if maq_vida and energia and maq_vida.position.distance_to(olho) < 14.0: des.acende(maq_vida.position + maq_vida.basis.z * 1.2, 4.5, Color(0.2, 0.9, 0.9), 0.9)
	var cores := [Color(1.0, 0.25, 0.2), Color(0.3, 1.0, 0.45), Color(1.0, 0.75, 0.2), Color(0.3, 0.75, 1.0)]
	for i in 4:
		if vant[i] and not _tinha[i]: _saindo[i] = 3.0
		_tinha[i] = int(vant[i]); _saindo[i] = maxf(0.0, _saindo[i] - dt)
		var ligada: bool = i == 0 or energia or vant[i] > 0
		var s := maquina[i]; s.texture = _tex_maq[i][2 if _saindo[i] > 0 else 1 if ligada else 0]
		if ligada and s.position.distance_to(olho) < 14.0: des.acende(s.position + s.basis.z * 1.2, 4.5, cores[i], 0.9)
