extends RefCounted
## Indigestão: incha, arrota, cospe tralha e sai disparada pela porta aberta mais perto, desviando do jogador.
## t em segundos desde o começo; dura `dura`. No fim ela entra no chão, como os zumbis nascem ao contrário.
const ENTRA := 1.2 # tempo afundando
var dura := 7.4
var chega := 1.5 # segundos correndo até o ponto onde afunda
const SAI := 4.5 # quando arranca
var rota := PackedVector3Array()
const CHAO := 0.043 # altura (no modelo) onde as pernas saem do corpo
var pernas := [] # nós com o pivô no quadril
var tralha := [] # [nó, hora que sai, alvo local, giro]
var sons := {}

func monta(m) -> void:
	var corpo: Node3D = m._partes.corpo
	for mi in corpo.get_children():
		if not (mi is MeshInstance3D) or mi.mesh is CylinderMesh or mi.material_override != m._mat: continue
		var a: Array = mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ids: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] else PackedInt32Array(range(v.size()))
		var grupos := [[], [], [], [], []]; var lo := Vector3(INF, INF, INF); var hi := -lo; var w := []
		for p in v: var q: Vector3 = mi.transform * p; w.append(q); lo = lo.min(q); hi = hi.max(q)
		var meio := (lo + hi) / 2
		for i in range(0, ids.size(), 3):
			var c: Vector3 = (w[ids[i]] + w[ids[i + 1]] + w[ids[i + 2]]) / 3.0
			var g := 4 if c.y >= CHAO else (1 if c.x > meio.x else 0) + (2 if c.z > meio.z else 0)
			grupos[g].append_array([ids[i], ids[i + 1], ids[i + 2]])
		for g in 5:
			if grupos[g].is_empty(): continue
			var nv := PackedVector3Array(); var nn := PackedVector3Array(); var nu := PackedVector2Array(); var soma := Vector3.ZERO
			for i in grupos[g]: nv.append(w[i]); nn.append((mi.transform.basis * a[Mesh.ARRAY_NORMAL][i]).normalized()); nu.append(a[Mesh.ARRAY_TEX_UV][i]); soma += w[i]
			var pivo := Vector3.ZERO
			if g < 4: soma /= nv.size(); pivo = Vector3(soma.x, CHAO, soma.z); for k in nv.size(): nv[k] -= pivo
			var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = nv; l[Mesh.ARRAY_NORMAL] = nn; l[Mesh.ARRAY_TEX_UV] = nu
			var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); var no := MeshInstance3D.new(); no.mesh = me; no.material_override = m._mat; no.position = pivo; corpo.add_child(no)
			if g < 4: pernas.append(no)
		mi.queue_free(); corpo.remove_child(mi)

func _bola(pai: Node3D, p: Vector3, s: Vector3, c: Color, mesh: Mesh = null) -> void:
	var mi := MeshInstance3D.new(); if mesh == null: var e := SphereMesh.new(); e.radius = 0.5; e.height = 1.0; e.radial_segments = 10; e.rings = 6; mesh = e
	var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.albedo_color = c; mi.mesh = mesh; mi.material_override = mat; mi.position = p; mi.scale = s; pai.add_child(mi)
func _pato() -> Node3D:
	var n := Node3D.new(); var am := Color(1.0, 0.82, 0.05); var la := Color(1.0, 0.42, 0.0)
	_bola(n, Vector3.ZERO, Vector3(0.44, 0.3, 0.34), am); _bola(n, Vector3(0.13, 0.22, 0), Vector3.ONE * 0.25, am); _bola(n, Vector3(0.28, 0.2, 0), Vector3(0.16, 0.07, 0.14), la); _bola(n, Vector3(-0.2, 0.08, 0), Vector3(0.18, 0.14, 0.14), am)
	for z in [-0.09, 0.09]: _bola(n, Vector3(0.21, 0.28, z), Vector3.ONE * 0.055, Color(0.05, 0.02, 0.08))
	return n
func _meia(faixa: Color) -> Node3D:
	var n := Node3D.new(); var b := Color(0.92, 0.9, 0.82)
	var cano := CylinderMesh.new(); cano.top_radius = 0.5; cano.bottom_radius = 0.5; cano.height = 1.0; cano.radial_segments = 10
	_bola(n, Vector3(0, 0.14, 0), Vector3(0.17, 0.34, 0.12), b, cano); _bola(n, Vector3(0.09, -0.06, 0), Vector3(0.34, 0.16, 0.12), b)
	for y in [0.27, 0.2]: _bola(n, Vector3(0, y, 0), Vector3(0.185, 0.035, 0.135), faixa, cano)
	_bola(n, Vector3(0.22, -0.06, 0), Vector3(0.09, 0.165, 0.125), faixa)
	return n
func _arminha() -> Node3D:
	var n := Node3D.new(); var v := Color(0.1, 0.85, 0.35); var a := Color(1.0, 0.45, 0.05)
	var cx := BoxMesh.new(); _bola(n, Vector3.ZERO, Vector3(0.46, 0.15, 0.1), v, cx); _bola(n, Vector3(-0.12, -0.16, 0), Vector3(0.12, 0.22, 0.09), v, cx); _bola(n, Vector3(0.27, 0, 0), Vector3(0.1, 0.17, 0.12), a, cx); _bola(n, Vector3(-0.02, -0.12, 0), Vector3(0.05, 0.08, 0.05), a, cx)
	return n

func _rota(j, m) -> void: # frente, porta aberta mais perto da zona dela, e para fora
	var base: Vector3 = m.get_meta("casa"); var frente: Vector3 = Basis(Vector3.UP, m.yaw).z; var zona: int = D.t.BOXSPOT[j.caixa.spot][3]
	var a := base + frente * 1.5; var melhor = null; var dm := INF
	for d in j.portas:
		if d.open and (float(zona) in d.z or zona in d.z):
			var q := Vector3(d.g[0], base.y, d.g[1]); if q.distance_to(a) < dm: dm = q.distance_to(a); melhor = d
	rota = PackedVector3Array([base, a])
	if melhor == null: rota.append(a + frente * 5.0); return
	var q := Vector3(melhor.g[0], base.y, melhor.g[1])
	var n := Vector3(signf(q.x - a.x), 0, 0) if melhor.g[3] == "z" else Vector3(0, 0, signf(q.z - a.z))
	rota.append_array([q - n * 2.0, q, q + n * 2.5])
func _em(s: float) -> Vector3: # ponto da rota a s metros do começo
	for i in rota.size() - 1:
		var l := rota[i].distance_to(rota[i + 1])
		if s <= l: return rota[i].lerp(rota[i + 1], s / maxf(l, 0.001))
		s -= l
	return rota[rota.size() - 1]

func prepara(j, m) -> void:
	_rota(j, m)
	var total := 0.0; for i in rota.size() - 1: total += rota[i].distance_to(rota[i + 1])
	chega = (sqrt(4.0 + 12.8 * total) - 2.0) / 6.4; dura = SAI + chega + ENTRA + 0.4; j.fis.extra.clear(); j.fis.monta(j.portas) # correndo, ela não barra ninguém
	for e in tralha: e[0].queue_free()
	tralha.clear(); sons.clear()
	var lista := [[_meia(Color(0.9, 0.1, 0.15)), 2.15, Vector3(-1.5, 0.12, 2.3)], [_pato(), 2.4, Vector3(0.9, 0.22, 2.4)], [_arminha(), 2.65, Vector3(-0.6, 0.1, 2.9)], [_meia(Color(0.15, 0.4, 0.95)), 2.9, Vector3(1.7, 0.12, 1.8)], [_meia(Color(0.1, 0.7, 0.3)), 3.35, Vector3.ZERO]]
	for i in lista.size():
		var e: Array = lista[i]; e[0].visible = false; e[0].top_level = true; m.add_child(e[0]); e.append(i * 1.7 + 0.5); tralha.append(e)

func _som(nome: String, quando: float, t: float, vol: float, tom: float) -> void:
	var k := "%s%.2f" % [nome, quando]
	if t >= quando and not sons.has(k): sons[k] = true; Som.toca(nome, vol, tom)

func anima(j, m, t: float) -> void:
	var B := Basis(Vector3.UP, m.yaw); var base: Vector3 = m.get_meta("casa"); var alt: float = m.ALT
	var incha := smoothstep(0.5, 1.75, t) * (1.0 - smoothstep(1.85, 2.0, t))
	var treme := smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(1.8, 1.95, t)) * (0.01 + 0.04 * incha)
	var e := Vector3(1 + 0.16 * incha, 1 - 0.05 * incha, 1 + 0.2 * incha)
	if t > 1.85: var d := t - 1.85; var q := exp(-d * 6) * cos(d * 24); e.y -= 0.2 * q; e.x += 0.12 * q; e.z += 0.12 * q # o arroto
	for item in tralha: var d: float = t - item[1]; if d > 0 and d < 0.4: var q := exp(-d * 10) * sin(d * 28); e.y -= 0.09 * q; e.z += 0.08 * q # cada cuspida
	var arma := smoothstep(3.8, 4.15, t) * (1.0 - smoothstep(SAI - 0.05, SAI + 0.1, t)) # toma impulso
	var corre := smoothstep(SAI, SAI + 0.15, t)
	var u := maxf(0.0, t - SAI); var s := 2.0 * u + 3.2 * u * u
	var aqui := _em(s); var rumo := _em(s + 0.9) - _em(maxf(0.0, s - 0.2)); rumo.y = 0
	var total := 0.0; for i in rota.size() - 1: total += rota[i].distance_to(rota[i + 1])
	var lado := Vector3(rumo.z, 0, -rumo.x).normalized(); var ate: Vector3 = j.P - aqui; ate.y = 0
	var perto := smoothstep(0.0, 1.0, 1.0 - absf(ate.dot(rumo.normalized())) / 3.0) * corre; var falta := maxf(0.0, 2.0 - absf(ate.dot(lado)))
	aqui -= lado * (1.0 if ate.dot(lado) >= 0 else -1.0) * falta * perto # desvia do jogador
	var porta := 0.0
	if rota.size() > 4: porta = maxf(0.0, 1.0 - _em(s).distance_to(rota[3]) / 2.0) * corre # abaixa e tromba no batente
	var passo := (t - 3.8) * (30.0 if t < SAI else 22.0) if t > 3.8 else 0.0
	var vai := signf(passo)
	e.y *= 1.0 - 0.1 * arma - 0.16 * porta + absf(sin(passo)) * 0.04 * corre
	m._corpo.scale = e * alt
	m._corpo.rotation = Vector3(-0.28 * arma + 0.24 * corre + 0.25 * porta, 0, sin(t * 47) * treme + sin(passo * 0.5) * 0.09 * corre + sin(t * 40) * 0.12 * porta)
	var cer := 1.0 + 0.55 * incha + 0.04 * incha * sin(t * 30) 
	m._partes.cerebro.scale = Vector3.ONE * cer
	m._partes.olho.scale = Vector3.ONE * (1.0 + 0.55 * incha + (0.3 * exp(-(t - 1.85) * 5) if t > 1.85 else 0.0))
	m._partes.braco.rotation.x = sin(t * 22) * 0.35 * incha + sin(passo) * 1.1 * vai
	var aberta: float = m.FECHADA
	if t > 1.85 and t < 3.75: aberta = m.ABERTA + 0.25 * sin(t * 26) * exp(-fposmod(t - 2.15, 0.25) * 12)
	elif t >= 3.75: aberta = lerpf(m.ABERTA, m.FECHADA, smoothstep(3.75, 3.95, t))
	m._partes.bandeja.rotation.x = aberta; m._bandeja = aberta
	m._mat.set_shader_parameter("palco", smoothstep(0.0, 0.4, t) * 0.8)
	for i in pernas.size():
		var fase := passo + (PI if i in [1, 2] else 0.0)
		pernas[i].rotation = Vector3(sin(fase) * 0.9 * vai, 0, 0)
		pernas[i].position.y = CHAO + maxf(0.0, cos(fase)) * 0.03 * vai
	if u > 0.0 and rumo.length() > 0.1: m.rotation.y = lerp_angle(m.yaw, atan2(rumo.x, rumo.z), smoothstep(0.0, 0.35, u))
	else: m.rotation.y = m.yaw
	m.position = aqui + Vector3(0, absf(sin(passo)) * 0.16 * corre, 0)
	var afunda := clampf((u - chega) / ENTRA, 0.0, 1.0)
	m.visible = afunda < 1.0
	if afunda > 0.0: # cava e entra no chão
		m.position = rota[rota.size() - 1] + Vector3(sin(t * 41) * 0.07, -3.6 * afunda * afunda, cos(t * 37) * 0.07)
		m.rotation.y += afunda * afunda * 5.0
		m._corpo.rotation = Vector3(0, 0, sin(t * 26) * 0.16)
		for i in pernas.size(): pernas[i].rotation = Vector3(sin(t * 34 + i * 1.6) * 1.0, 0, 0)
		j.treme = maxf(j.treme, 0.2)
	if u > chega and afunda < 1.0 or (u > chega and u < chega + ENTRA + 0.35): # terra voando
		var chao: Vector3 = rota[rota.size() - 1]; var some := 1.0 - clampf((u - chega - ENTRA) / 0.35, 0.0, 1.0)
		for i in 12:
			var k := fposmod(t * 2.4 + i * 0.083, 1.0); var ang := i * TAU / 12.0
			j.des.figura(chao + Vector3(cos(ang) * (0.7 + k * 0.9), 0.15 + sin(k * PI) * (0.5 + 0.4 * (i % 3)), sin(ang) * (0.7 + k * 0.9)), 0.7 + k * 0.8, "fumaca", Color(0.42, 0.28, 0.18) if i % 2 == 0 else Color(0.7, 0.56, 0.38), some * (1.0 - 0.5 * k))
	_som("porta", SAI + chega, t, 0.9, 0.5); _som("gemido", SAI + chega + 0.35, t, 0.9, 0.7)
	if t > 3.9 and u < chega: # poeira nos pés
		var tras: Vector3 = -m.basis.z
		for i in 5:
			var k := fposmod(t * 3.0 + i * 0.2, 1.0); j.des.figura(aqui + tras * (0.5 + k * 1.6) + Vector3(sin(i * 2.6) * 0.5, 0.2 + k * 0.5, cos(i * 3.1) * 0.4), 0.4 + k * 0.9, "fumaca", Color(0.9, 0.84, 0.75), 0.8 * (1.0 - k))
	if porta > 0.3: j.treme = maxf(j.treme, 0.35); _som("faisca", SAI + 0.9, t, 0.9, 0.5)
	# a tralha
	var boca: Vector3 = base + B * Vector3(-0.15, 0.75, 0.75)
	var cam: Camera3D = j.des.cam
	for i in tralha.size():
		var item: Array = tralha[i]; var no: Node3D = item[0]; var d: float = t - item[1]
		no.visible = d > 0
		if d <= 0: continue
		if i == tralha.size() - 1: # a última meia vai na cara e escorrega
			var k := clampf(d / 0.45, 0, 1); var cara := cam.global_position - cam.global_basis.z * 0.75
			var desce := maxf(0.0, d - 0.75)
			no.position = boca.lerp(cara, k) + Vector3(0, sin(k * PI) * 0.35 - desce * desce * 1.6, 0)
			no.basis = cam.global_basis * Basis(Vector3.BACK, 2.6 + d * 14.0 * (1.0 - k)) ; no.scale = Vector3.ONE * lerpf(0.5, 1.0, k)
			_som("passo", item[1] + 0.45, t, 1.0, 0.6)
		else:
			var alvo: Vector3 = base + B * item[2]; var k := clampf(d / 0.6, 0, 1)
			no.position = boca.lerp(alvo, k) + Vector3(0, sin(k * PI) * 0.8 + (absf(sin((d - 0.6) * 11)) * exp(-(d - 0.6) * 6) * 0.25 if d > 0.6 else 0.0), 0)
			no.basis = B * Basis(Vector3(1, 0.4, 0.3).normalized(), (1.0 - k) * 9.0) * Basis(Vector3.UP, item[3])
			_som("r_pistola", item[1], t, 0.4, 0.5 + 0.12 * i)
	_som("gemido", 0.4, t, 0.8, 0.6); _som("o1", 1.85, t, 1.0, 0.45); _som("gemido", 4.0, t, 0.9, 1.3)
	for i in 14: _som("passo", SAI + i * 0.13, t, 0.8, 0.8)
