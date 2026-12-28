extends RefCounted
## Mobília do cassino no Salão: caça-níqueis, mesas, lustres, tapete e letreiro, feitos de caixas e cilindros.
const ILHAS := [Vector3(-11.2, 0, -21.0), Vector3(11.2, 0, -21.5), Vector3(-10.8, 0, -7.8), Vector3(10.8, 0, -4.0)]
const MESAS := [Vector3(-3.45, 0, -9.78), Vector3(4.6, 0, -14.95)] # onde já ficavam os dois balcões

static func solidos(D: Node) -> void: # colisão, caminho dos zumbis e luz dos lustres
	for p in ILHAS: _bloco(D, p, 0.95, 1.65, 2.2, 9.0)
	for p in MESAS: _bloco(D, p, 1.75, 1.8, 1.2, 1.2)
	for x in [-6.0, 6.0]:
		for z in [-8.0, -17.5]:
			for lista in [D.t.luz_on, D.t.luz_off]: lista.append([x, 3.2, z, 7.0, 1.0, 0.66, 0.38, 0.0, 0.55])

static func _bloco(D: Node, p: Vector3, mx: float, mz: float, alto: float, nav: float) -> void:
	D.col.append(PackedFloat32Array([p.x - mx, p.x + mx, 0, alto, p.z - mz, p.z + mz]))
	for j in D.NZ:
		for i in D.NX:
			if absf((D.OX + i + 0.5) * D.E - p.x) < mx + 0.35 and absf((D.OZ + j + 0.5) * D.E - p.z) < mz + 0.35: D.nav_h[j * D.NX + i] = maxf(D.nav_h[j * D.NX + i], nav)

var D: Node
var lotes := {}
func peca(m: String, p: Vector3, s: Vector3, cor: Color, lado := "liso", frente := "", z := 0.0, yaw := 0.0) -> void:
	var f: String = lado if frente == "" else frente
	var k := m
	if not lotes.has(k): lotes[k] = []
	lotes[k].append([Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(s / tam[m]), p - Basis(Vector3.UP, yaw) * (centro[m] * s / tam[m])), cor, Color(D.camada[lado], D.camada[f], z, 0)])
var tam := {}; var centro := {}
func cx(p: Vector3, s: Vector3, c: Color, t := "liso", z := 0.0, yaw := 0.0) -> void: peca("caixa", p, s, c, t, "", z, yaw)
func cil(p: Vector3, r: float, h: float, c: Color, t := "liso") -> void: peca("cilindro", p, Vector3(r * 2, h, r * 2), c, t)
func maquina(p: Vector3, yaw: float, i: int) -> void:
	var cores := [Color("#c4202e"), Color("#7a2bbf"), Color("#d8901c")]
	var c: Color = cores[i % 3]; var B := Basis(Vector3.UP, yaw)
	cx(p + Vector3(0, 0.55, 0), Vector3(0.95, 1.1, 0.75), c, "liso", 0, yaw)
	cx(p + B * Vector3(0, 1.5, -0.06), Vector3(0.95, 0.8, 0.62), c.darkened(0.25), "liso", 0, yaw)
	cx(p + B * Vector3(0, 1.52, 0.27), Vector3(0.74, 0.5, 0.06), Color(1, 1, 1, 0.75), "rolos", 0, yaw)
	cx(p + B * Vector3(0, 2.06, -0.02), Vector3(0.8, 0.3, 0.5), Color(1.0, 0.8, 0.25, 0.9), "liso", 0, yaw)
	cx(p + B * Vector3(0, 1.02, 0.42), Vector3(0.9, 0.12, 0.22), Color("#e8c060"), "metal", 0, yaw)
	cx(p + B * Vector3(0, 0.6, 0.39), Vector3(0.6, 0.45, 0.04), Color(0.3, 0.95, 1.0, 0.55), "liso", 0, yaw)
func mesa(p: Vector3) -> void:
	cx(p + Vector3(0, 1.14, 0), Vector3(3.5, 0.14, 2.1), Color("#7a3a18"), "tabua")
	cx(p + Vector3(0, 1.23, 0), Vector3(3.15, 0.06, 1.75), Color(0.1, 0.75, 0.35, 0.3), "feltro")
	for i in 7:
		var a := p + Vector3(-1.3 + i * 0.43, 1.3, 0.35 if i % 2 else -0.4)
		if i % 3 == 0: cx(a, Vector3(0.22, 0.02, 0.32), Color(0.95, 0.93, 0.85, 0.4), "liso", 0, i * 0.4)
		else: cil(a + Vector3(0, 0.05, 0), 0.11, 0.14, [Color(0.9, 0.15, 0.2, 0.4), Color(0.2, 0.5, 1.0, 0.4), Color(1.0, 0.8, 0.2, 0.4)][i % 3])
	for sx in [-1.2, 0.0, 1.2]:
		for sz in [-1.55, 1.55]:
			cil(p + Vector3(sx, 0.4, sz), 0.07, 0.8, Color("#d8a840"), "metal"); cil(p + Vector3(sx, 0.84, sz), 0.34, 0.14, Color("#b01c30"))
func lustre(p: Vector3) -> void:
	cil(p + Vector3(0, 0.9, 0), 0.04, 1.8, Color("#c89838"), "metal")
	cil(p, 0.85, 0.12, Color("#e8b850"), "metal"); cil(p + Vector3(0, 0.35, 0), 0.45, 0.1, Color("#e8b850"), "metal")
	for i in 10:
		var a := TAU * i / 10.0
		cx(p + Vector3(cos(a) * 0.85, -0.14, sin(a) * 0.85), Vector3(0.12, 0.26, 0.12), Color(1.0, 0.86, 0.5, 1.0))
	cx(p + Vector3(0, -0.2, 0), Vector3(0.3, 0.34, 0.3), Color(1.0, 0.9, 0.65, 1.0))
func corda(a: Vector3, b: Vector3) -> void:
	for q in [a, b]:
		cil(q + Vector3(0, 0.5, 0), 0.07, 1.0, Color(1.0, 0.8, 0.3, 0.25), "metal"); cil(q + Vector3(0, 0.03, 0), 0.22, 0.06, Color("#c89838"), "metal"); cil(q + Vector3(0, 1.05, 0), 0.11, 0.1, Color(1.0, 0.85, 0.4, 0.4), "metal")
	var m: Vector3 = (a + b) * 0.5; var d: Vector3 = b - a
	cx(m + Vector3(0, 0.86, 0), Vector3(0.09, 0.11, d.length()), Color(0.85, 0.06, 0.16, 0.35), "liso", 0, atan2(d.x, d.z))
func monta(mapa: Node3D) -> void:
	var malhas := {}
	for n in ["caixa", "cilindro"]:
		malhas[n] = load("res://assets/malhas/%s.res" % n); var bb: AABB = malhas[n].get_aabb(); tam[n] = bb.size; centro[n] = bb.get_center()
	var raiz := Node3D.new(); raiz.name = "Cassino"; raiz.scale = Vector3(1.0 / D.E, 1, 1.0 / D.E); mapa.get_node("Centro").add_child(raiz) # o mapa é alargado; aqui é tudo em medida do jogo
	# tapete: piso inteiro vinho e passadeira vermelha com friso dourado até a roleta
	cx(Vector3(0, 0.052, -13.9), Vector3(32.4, 0.008, 27.7), Color("#7a1c34"), "tapete", 0.45)
	cx(Vector3(0, 0.058, -10.6), Vector3(4.4, 0.008, 21.2), Color(0.85, 0.08, 0.14, 0.12), "liso")
	for x in [-2.3, 2.3]: cx(Vector3(x, 0.062, -10.6), Vector3(0.22, 0.008, 21.2), Color(1.0, 0.78, 0.25, 0.5))
	for z in [-21.4, -19.6]:
		corda(Vector3(-2.9, 0, z), Vector3(-2.9, 0, z + 1.6)); corda(Vector3(2.9, 0, z), Vector3(2.9, 0, z + 1.6))
	var i := 0
	for ilha in ILHAS:
		for k in 3:
			maquina(ilha + Vector3(-0.45, 0, -1.05 + k * 1.05), -PI / 2, i); maquina(ilha + Vector3(0.45, 0, -1.05 + k * 1.05), PI / 2, i + 1); i += 1
	for p in MESAS: mesa(p)
	for x in [-5.0, 5.0]:
		for z in [-8.0, -17.5]: lustre(Vector3(x, 4.3, z))
	# painéis dourados nas colunas
	for x in [-8.05, 8.05]:
		for z in [-5.75, -12.65, -19.55]:
			cx(Vector3(x, 0.35, z), Vector3(1.5, 0.12, 1.5), Color(1.0, 0.75, 0.25, 0.45), "metal"); cil(Vector3(x, 3.3, z), 0.55, 0.12, Color(1.0, 0.75, 0.25, 0.6), "metal")
	for m in lotes:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = malhas[m]; mm.instance_count = lotes[m].size()
		for k in lotes[m].size(): mm.set_instance_transform(k, lotes[m][k][0]); mm.set_instance_color(k, lotes[m][k][1]); mm.set_instance_custom_data(k, lotes[m][k][2])
		var no := MultiMeshInstance3D.new(); no.multimesh = mm; no.material_override = load("res://assets/mundo.tres"); no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; raiz.add_child(no)
	var fonte: Font = load("res://fonte/Jersey10-Regular.ttf")
	for t in [["CASSINO", Vector3(0, 4.55, -13.0), 450, Color("#ff2f6e")], ["★ ★ ★", Vector3(0, 3.85, -13.0), 165, Color("#ffd23a")]]:
		var l := Label3D.new(); l.text = t[0]; l.font = fonte; l.font_size = t[2]; l.pixel_size = 0.0036; l.modulate = t[3]; l.outline_size = 52; l.outline_modulate = Color("#2a0612"); l.position = t[1]; l.double_sided = false; raiz.add_child(l); var v: Label3D = l.duplicate(); v.rotation.y = PI; raiz.add_child(v)
