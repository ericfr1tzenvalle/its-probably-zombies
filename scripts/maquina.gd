extends Node3D
## Máquina de armas: a cara de zumbi puxa a alavanca, gira os dentes como rolos e cospe a arma na bandeja.
const ALT := 3.5 # altura em metros
const ORDEM := ["pistola", "revolver", "smg", "escopeta", "fuzil", "precisao", "lanca", "tambor", "plasma", "besta", "chamas", "granada"]
const COR := [Color(0.42, 0.42, 0.50), Color(0.17, 0.50, 0.08), Color(0.25, 0.42, 0.95), Color(0.60, 0.02, 0.62), Color(0.78, 0.48, 0.02)] # cor de cada raridade (o tom que a paleta do filtro mantém)
const PARA := [2.0, 2.55, 3.1] # quando cada rolo trava
const DOBRA := Vector3(-0.052, 0.137, 0.124) # dobradiça da bandeja
const FECHADA := -1.66
const ABERTA := 0.16
const VOA := 0.42 # segundos no ar
const PIVO := Vector3(0.19, 0.386, -0.07) # ombro da alavanca
var _mat: ShaderMaterial
var _mat2: ShaderMaterial
var _cinzas: Array = []
var _corpo: Node3D
var _partes := {} # nome -> nó que gira em volta do próprio meio
var _rolos: Array = []
var _pos := [0.0, 0.0, 0.0]
var _alvo := [0.0, 0.0, 0.0]
var _ini := [0.0, 0.0, 0.0]
var _st := ""
var _spot := -1
var _bate := [false, false, false]
var yaw := 0.0
var fuga := -1.0 # segundos da animação de fuga; -1 parada
var _fuga := preload("res://scripts/maquina_fuga.gd").new()
var _bandeja := FECHADA
var _caiu := false
var _meio := {} # tipo -> [meio da malha, tamanho]

func monta() -> void:
	var g: Node3D = load("res://assets/maquina/maquina.glb").instantiate(); _corpo = Node3D.new(); _corpo.scale = Vector3.ONE * ALT; add_child(_corpo)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/maquina.gdshader"); var b := ShaderMaterial.new(); b.shader = load("res://shaders/natal_borda.gdshader"); _mat.next_pass = b
	add_child(g)
	for par in [["corpo", Vector3.ZERO], ["cerebro", Vector3(-0.046, 0.68, -0.05)], ["olho", Vector3(-0.153, 0.583, 0.07)], ["braco", PIVO], ["bandeja", DOBRA]]:
		var eixo := Node3D.new(); eixo.position = par[1]; _corpo.add_child(eixo); _partes[par[0]] = eixo; var grupo: Node3D = g.find_child(par[0], true, false)
		for mi: MeshInstance3D in grupo.find_children("*", "MeshInstance3D", true, false):
			var x := g.global_transform.affine_inverse() * mi.global_transform; mi.get_parent().remove_child(mi); mi.owner = null; eixo.add_child(mi); mi.transform = Transform3D(Basis.IDENTITY, -par[1]) * x
			_mat.set_shader_parameter("tex", (mi.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture); mi.material_override = _mat
	g.queue_free()
	_tampa()
	for r in [[-0.150, 0.090], [-0.049, 0.094], [0.046, 0.080]]:
		var c := CylinderMesh.new(); c.top_radius = 0.5; c.bottom_radius = 0.5; c.height = 1.0; c.radial_segments = 28; c.cap_top = false; c.cap_bottom = false; c.rings = 1
		var mi := MeshInstance3D.new(); mi.mesh = c; var m := ShaderMaterial.new(); m.shader = load("res://shaders/maquina_rolo.gdshader"); m.set_shader_parameter("faixa", load("res://assets/maquina/rolos.png")); mi.material_override = m; m.set_shader_parameter("cores", PackedVector3Array(COR.map(func(k): return Vector3(k.r, k.g, k.b))))
		mi.transform = Transform3D(Basis(Vector3(0, 0.135, 0), Vector3(-r[1], 0, 0), Vector3(0, 0, 0.135)), Vector3(r[0], 0.403, 0.012)); _partes.corpo.add_child(mi); _rolos.append(m)
	_fuga.monta(self)

func _tampa() -> void: # o modelo não tem pintura por baixo da bandeja nem atrás dela: duas chapas pintadas cobrem isso
	var m: ShaderMaterial = _mat.duplicate(); m.set_shader_parameter("tex", load("res://assets/maquina/smoking.png")); m.next_pass = null; _mat2 = m
	var v := PackedVector3Array(); var u := PackedVector2Array(); var n := PackedVector3Array(); var q := Basis(Vector3.RIGHT, 0.21)
	for i in 32:
		for a in [-1.0, float(i), float(i + 1)]:
			var x := 0.0 if a < 0 else cos(a * TAU / 32); var z := 0.0 if a < 0 else sin(a * TAU / 32)
			v.append(Vector3(0, -0.026, 0) + q * Vector3(x * 0.163, 0, 0.082 + z * 0.088)); u.append(Vector2(0.5 + x * 0.49, 0.333 - z * 0.327)); n.append(q * Vector3.DOWN)
	var f: ShaderMaterial = m.duplicate(); f.set_shader_parameter("tex", load("res://assets/maquina/bandeja.png")); f.set_shader_parameter("fixo", 1.0)
	var fora: ShaderMaterial = f.duplicate(); fora.set_shader_parameter("tex", load("res://assets/maquina/smoking.png")); _cinzas.append(fora)
	_chapa(v, u, n, fora, _partes.bandeja)
	var w := PackedVector3Array(); var c := PackedVector3Array() # a mesma chapa lisa por cima, cobrindo o escrito do modelo
	for k in v.size(): w.append(v[k] + q * Vector3(0, 0.0345, 0)); c.append(q * Vector3.UP)
	_chapa(w, u, c, f, _partes.bandeja)
	var g: ShaderMaterial = _mat.duplicate(); g.set_shader_parameter("tex", load("res://assets/maquina/cinza.png")); g.set_shader_parameter("fixo", 1.0); _cinzas.append_array([f, g])
	for mi in _partes.bandeja.get_children(): if mi.material_override == _mat: mi.material_override = g
	v = PackedVector3Array(); u = PackedVector2Array(); n = PackedVector3Array()
	for p in [[0, 0], [0, 1], [1, 1], [0, 0], [1, 1], [1, 0]]: v.append(Vector3(lerpf(-0.222, 0.118, p[0]), lerpf(0.045, 0.142, p[1]), 0.139)); u.append(Vector2(p[0], lerpf(1.0, 0.668, p[1]))); n.append(Vector3.BACK)
	_chapa(v, u, n, fora, _partes.corpo)
func _chapa(v: PackedVector3Array, u: PackedVector2Array, n: PackedVector3Array, m: ShaderMaterial, pai: Node3D) -> void:
	var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_TEX_UV] = u; l[Mesh.ARRAY_NORMAL] = n
	var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = m; pai.add_child(mi)

const CORPO := [-1.05, 0.70, -0.85, 0.50] # largura e fundo do corpo, em metros, sem a bandeja
## O corpo barra jogador, zumbi e tiro.
func _solida(j) -> void:
	var f: Fisica = j.fis; var b := Basis(Vector3.UP, yaw); var p := b * Vector3(CORPO[0], 0, CORPO[2]); var q := b * Vector3(CORPO[1], 0, CORPO[3])
	f.extra.assign([_cx(minf(p.x, q.x), maxf(p.x, q.x), minf(p.z, q.z), maxf(p.z, q.z))])
	f.monta(j.portas)
	var d: Vector3 = b.inverse() * (j.P - position) # quem estava onde ela apareceu sai pela frente
	if absf(d.y) < ALT and d.x > CORPO[0] - 0.4 and d.x < CORPO[1] + 0.4 and d.z > CORPO[2] - 0.4 and d.z < CORPO[3] + 0.4: var n := position + b * Vector3(-0.15, 0, 1.3); j.P.x = n.x; j.P.z = n.z
func _cx(x0: float, x1: float, z0: float, z1: float) -> PackedFloat32Array: return PackedFloat32Array([position.x + x0, position.x + x1, position.y, position.y + ALT, position.z + z0, position.z + z1])

## Onde a arma aparece: voa de dentro, gira, bate na bandeja e fica sempre deitada nela.
func lugar(t: float, _T: float, tipo := "pistola") -> Transform3D:
	if not _meio.has(tipo): var cx: AABB = load("res://assets/malhas/%s.res" % tipo).get_aabb(); _meio[tipo] = [cx.get_center(), clampf(1.0 / maxf(cx.size.z, cx.size.x), 1.0, 2.1), minf(cx.size.x, cx.size.z)]
	var b := Basis(Vector3.UP, yaw); var k := clampf((t - 0.06) / VOA, 0, 1); var r := Basis(Vector3.RIGHT, _bandeja); var gordo: float = _meio[tipo][2] * _meio[tipo][1] / ALT * 0.5
	var fim := DOBRA + r * Vector3(0, 0.006 + gordo, 0.082); var quica := 0.0
	if k >= 1: var d := t - 0.06 - VOA; quica = absf(sin(d * 15)) * exp(-d * 9) * 0.035
	var p := Vector3(-0.05, 0.19, 0.02).lerp(fim, k) + Vector3(0, sin(k * PI) * 0.10 + quica, sin(k * PI) * 0.05)
	var m: Basis = (b * Basis(Vector3.RIGHT, _bandeja + 0.21 - 1.57 + (1 - k) * 2.6) * Basis(Vector3.UP, 1.57 + (1 - k) * 5.0 + quica * 3.0)).scaled(Vector3.ONE * _meio[tipo][1] * lerpf(0.45, 1.0, minf(1, k * 1.6)))
	return Transform3D(m, position + b * (p * ALT) - m * _meio[tipo][0])

## Recorte dela para o contorno de uso: cada parte vira fatias convexas, que o contorno junta na tela.
var _fatias := [] # [nó, pontos]
func contorno() -> Array:
	if _fatias.is_empty():
		for n in _partes:
			var eixo: Node3D = _partes[n]; var cortes: Array = [-0.01, 0.04, 0.16, 0.30, 0.42, 0.54, 0.64, 1.1] if n == "corpo" else [-9.0, 9.0]; var tri := PackedVector3Array()
			for mi: MeshInstance3D in eixo.get_children():
				if mi.mesh is CylinderMesh: continue
				for v in mi.mesh.get_faces(): tri.append(mi.transform * v)
			for c in cortes.size() - 1:
				var lo: float = cortes[c]; var hi: float = cortes[c + 1]; var ps := PackedVector3Array()
				for i in range(0, tri.size(), 3):
					for k in 3:
						var a := tri[i + k]; var b := tri[i + (k + 1) % 3]
						if a.y >= lo and a.y <= hi: ps.append(a)
						for h in [lo, hi]:
							if (a.y < h) != (b.y < h): ps.append(a.lerp(b, (h - a.y) / (b.y - a.y)))
				if ps.size() < 4: continue
				var fica := {} # só os pontos mais para fora, em 64 direções
				for i in 64:
					var y := 1.0 - 2.0 * (i + 0.5) / 64.0; var r := sqrt(1.0 - y * y); var d := Vector3(cos(i * 2.39996) * r, y, sin(i * 2.39996) * r); var m := -INF; var q := Vector3.ZERO
					for v in ps:
						var t := v.dot(d)
						if t > m: m = t; q = v
					fica[q] = true
				_fatias.append([eixo, PackedVector3Array(fica.keys())])
	var l := []
	for f in _fatias: l.append((f[0] as Node3D).global_transform * (f[1] as PackedVector3Array))
	return l

func atualiza(j, dt: float) -> void:
	var cx: Dictionary = j.caixa; var B: Array = D.t.BOXSPOT[cx.spot]; var t: float = cx.t; var T: float = j.T
	if _spot != cx.spot: _spot = cx.spot; position = Vector3(B[0], B[4] if B.size() > 4 else 0.0, B[1]); yaw = deg_to_rad(B[2]); _solida(j); set_meta("casa", position) # BOXSPOT: x, z, giro, zona; as costas encostam na parede
	visible = position.distance_to(j.des.cam.global_position) < 60 and j.des.a_vista(position) or j.des.cam.global_position.y > 100
	for n in ["sunC", "shC", "fogC", "fogD", "lz", "lc", "sol"]:
		var v = j.des.mundo.get_shader_parameter(n)
		if v != null: _mat.set_shader_parameter(n, v); _mat2.set_shader_parameter(n, v); if n.begins_with("fog"): for c in _cinzas: c.set_shader_parameter(n, v)
		if v != null and n.begins_with("fog"): _mat.next_pass.set_shader_parameter(n, v)
	if cx.st != _st:
		if cx.st == "girando":
			for i in 3: _ini[i] = fposmod(_pos[i], 13.0); _alvo[i] = 13.0 * (2 + i) + 1.0 + ORDEM.find(cx.a.tipo); _bate[i] = false; _rolos[i].set_shader_parameter("fim", _alvo[i]); _rolos[i].set_shader_parameter("cor_fim", Vector3(COR[cx.a.rar].r, COR[cx.a.rar].g, COR[cx.a.rar].b))
		elif cx.st == "fechada": for i in 3: _ini[i] = fposmod(_pos[i], 13.0); _alvo[i] = 13.0
		elif cx.st == "pronta": var boca := position + Basis(Vector3.UP, yaw) * Vector3(-0.15, 0.75, 0.75); j.gosma(boca, 7, 0.42); Som.toca(["o0", "o1", "o2"].pick_random(), 0.8, 0.7); _caiu = false
		_st = cx.st
	var e := Vector3.ONE; var torce := 0.0; var braco := 0.0; var olho := 1.0 + 0.03 * sin(T * 3); var cer := 1.0 + 0.012 * sin(T * 2.2)
	for i in 3:
		var borra := 0.0
		if _st == "girando":
			var k := clampf((t - 0.25) / (PARA[i] - 0.25), 0, 1); _pos[i] = lerpf(_ini[i], _alvo[i], 1 - pow(1 - k, 2.2)); borra = 1.0 - k
			if k >= 1 and not _bate[i]: _bate[i] = true; Som.toca("liga", 0.35, 1.0 + 0.2 * i)
			if k >= 1: _pos[i] = _alvo[i] + 0.22 * sin((t - PARA[i]) * 26) * exp(-(t - PARA[i]) * 9)
		elif _st == "fechada": _pos[i] = lerpf(_ini[i], _alvo[i], clampf(t / 0.6, 0, 1)) if _alvo[i] == 13.0 else 0.0
		else: _pos[i] = _alvo[i]
		_rolos[i].set_shader_parameter("pos", _pos[i]); _rolos[i].set_shader_parameter("borra", borra)
	if _st == "girando":
		braco = sin(clampf(t / 0.55, 0, 1) * PI) * 1.25; var f := smoothstep(0.3, 3.1, t)
		torce = sin(T * 31) * (0.003 + 0.006 * f); cer += 0.03 * f * sin(T * 24); olho += 0.2 * f; e.y = 1 + 0.005 * sin(T * 22) * f
		for i in 3: if t > PARA[i]: var q: float = exp(-(t - PARA[i]) * 10) * 0.012; e.y -= q; e.x += q
	var tampa := FECHADA
	if _st == "girando": # treme a tampa e enche a barriga antes de cuspir
		tampa += absf(sin(T * 19)) * 0.10 * smoothstep(0.3, 2.6, t); var ch := smoothstep(3.0, 3.28, t); e.x += 0.025 * ch; e.z += 0.025 * ch; e.y -= 0.018 * ch
	elif _st == "pronta": # abre de uma vez, cospe, e a bandeja cede com o peso da arma
		var ab := clampf(t / 0.13, 0, 1); var d := maxf(0, t - 0.06 - VOA); tampa = lerpf(FECHADA, ABERTA, ab) + 0.35 * sin(t * 24) * exp(-t * 9) * ab + (0.22 * sin(d * 24) * exp(-d * 8) if d > 0 else 0.0)
	_bandeja = tampa if _st != "fechada" else lerpf(_bandeja, FECHADA, 1 - exp(-dt * 12)); _partes.bandeja.rotation.x = _bandeja
	if _st == "pronta":
		if not _caiu and t > 0.06 + VOA: _caiu = true; Som.toca("r_escopeta", 0.6, 0.8)
		var q := -exp(-t * 7) * cos(t * 19) * 0.035; e.y -= q; e.x += q * 0.6; e.z += q * 0.6; torce = sin(t * 30) * exp(-t * 6) * 0.01; olho += 0.2 * exp(-t * 1.2); cer += 0.1 * exp(-t * 5) * cos(t * 22)
	var br := 1.0 + (0.25 * sin(T * 12) if _st == "pronta" and t < 1.6 else 0.0)
	for m in _rolos: m.set_shader_parameter("luz", Vector3.ONE * br * (0.9 if _st != "fechada" else 0.62))
	_corpo.scale = e * ALT; _corpo.rotation = Vector3(0, 0, torce); rotation.y = yaw
	_partes.braco.rotation.x = braco; _partes.cerebro.scale = Vector3(cer, 2 - cer, cer) if _st != "fechada" else Vector3.ONE * cer; _partes.olho.scale = Vector3.ONE * olho
	if fuga >= 0: _fuga.anima(j, self, fuga)

func encerra(j) -> void: # acabou (ou a partida recomeçou): volta ao normal no ponto novo
	fuga = -1.0; _spot = -1
	for e in _fuga.tralha: e[0].queue_free()
	_fuga.tralha.clear(); _fuga.sons.clear()
	for p in _fuga.pernas: p.rotation = Vector3.ZERO; p.position.y = _fuga.CHAO
	_mat.set_shader_parameter("palco", 0.0); visible = true; j.fis.extra.clear()
