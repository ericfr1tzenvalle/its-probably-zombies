class_name Lab
extends RefCounted
## Laboratório redondo de dois andares. Medidas da planta em metros a partir do centro: +z é o lado da Usina, -z o da Cripta.
## No mundo a planta está girada meia volta: mundo = C - planta.
const C := Vector2(-32.4, 15.95)
const R := 11.5 # parede
const H := 3.6 # andar de cima
const V := 7.1 # vão do meio
const E0 := 9.1 # escada, por dentro
const E1 := 11.3 # escada, por fora
const PL := 3.6 # plataforma do portal
const PO := 0.95 # meia largura das pontes
const TETO := 8.8
const CRIPTA := 8.0 # teto da Cripta (era 6)
const VAO := 7.0 # alto da passagem de cima (era 5,9)
const AFASTA := 1.3 # a coluna ao lado do escadão sai para o lado
const ND := 18 # degraus
const AE := 0.8203 # 47 graus: a escada vai de +AE (Usina) até -AE (Cripta)
const PORTA1 := [-4.6, -0.4] # abertura de baixo, em x da planta
const PORTA2 := 1.9 # meia largura da abertura de cima
const TANQUES := [-30.0, -11.0, 8.0] # graus, dos dois lados
const DEGRAUS_PORTAL := [[1.17, 1.62, 0.25], [0.45, 1.17, 0.5], [-0.02, 0.45, 0.83], [-0.86, -0.02, 1.15], [-1.30, -0.86, 0.86], [-1.74, -1.30, 0.57], [-2.18, -1.74, 0.28]] # z0 z1 altura, a partir do portal
const GZ := 0.4 # o anel do portal fica um pouco atrás do meio do modelo
const ESCADA2 := [2.0, 32.25, 5.5, 14] # escadão da Cripta: meia largura, z de cima, comprimento, degraus

static var _solidos := [] # cilindros em pé: x z raio y0 y1
static func pl(x: float, z: float) -> Vector2: return Vector2(C.x - x, C.y - z)
static func mundo(x: float, y: float, z: float) -> Vector3: return Vector3(C.x - x, y, C.y - z)
static func pol(r: float, a: float) -> Vector2: return Vector2(cos(a) * r, sin(a) * r)
static func perto(x: float, z: float) -> bool: return absf(x - C.x) < 12.6 and absf(z - C.y) < 12.6
static func _ang(q: Vector2) -> float: return atan2(q.y, absf(q.x)) # ângulo da escada, igual nos dois lados
static func _monta_solidos() -> void:
	_solidos = [[0.0, 0.0, 2.55, 0.0, H]]
	for a in TANQUES: for l in [1, -1]: var p := pol(8.3, deg_to_rad(a)); _solidos.append([p.x * l, p.y, 0.92, 0.0, H])
	for a in [-20.5, -1.5]: for l in [1, -1]: var p := pol(8.5, deg_to_rad(a)); _solidos.append([p.x * l, p.y, 0.7, 0.0, H]) # fecha o vão entre os tanques: zumbi ficava entalado
	for a in [27.0, 153.0, -64.0, -116.0]: var p := pol(V + 0.5, deg_to_rad(a)); _solidos.append([p.x, p.y, 0.34, 0.0, H])
	for k in [-1.0, 1.0]: # máquina do canto e braço mecânico
		var p := pol(9.7, -PI / 2 + k * 0.62); _solidos.append([p.x, p.y, 1.2, 0.0, 2.2])
		p = pol(8.1, -PI / 2 + k * 0.40); _solidos.append([p.x, p.y, 0.62, 0.0, 2.6])
	for x in [-3.9, -2.9, -0.5, 0.5, 2.9, 3.9]: _solidos.append([x, -9.9 + absf(x) * 0.18, 0.85, 0.0, 1.8]) # computadores
	for e in CIMA: var p := pol(10.4, deg_to_rad(e[0])); _solidos.append([p.x, p.y, e[3], H, H + 1.5])
const CIMA := []

# ---------- forma
static func degrau(q: Vector2) -> float: # altura da escada neste ponto, ou -1
	var r := q.length(); var a := _ang(q); if absf(a) > AE or r > E1 + 0.2: return -1.0
	var i := int((AE - a) / (2 * AE) * ND); return -1.0 if r < E0 - ([1.5, 1.0, 0.5][i] if i < 3 else 0.0) else H * minf(1.0, (i + 1.0) / ND)
static func andar(q: Vector2) -> bool: # tem laje do andar de cima aqui?
	var r := q.length(); return r < PL or (absf(q.x) < PO and absf(q.y) < V + 0.1) or (r > V and (r < E0 - 0.05 or absf(_ang(q)) > AE) and r < R + 0.2)
static func chao(x: float, z: float, y: float, passo: float) -> float:
	var q := pl(x, z); if q.length() > R + 0.2: return 0.0
	var b := 0.0; var d := degrau(q); if d >= 0 and d <= y + passo: b = d
	if andar(q) and H <= y + passo:
		b = maxf(b, H)
		if absf(q.x) < 0.95: for e in DEGRAUS_PORTAL: if q.y - GZ >= e[0] and q.y - GZ < e[1] and H + e[2] <= y + passo: b = maxf(b, H + e[2])
	return b
static func _abre(q: Vector2, y: float, r: float) -> bool: return (q.y > 0 and y < H - 1.0 and q.x > PORTA1[0] + r and q.x < PORTA1[1] - r) or (q.y < 0 and y > H - 0.6 and absf(q.x) < PORTA2 - r)
static func empurra(p: Vector3, raio_: float, passo: float, alt: float) -> Vector3:
	var q := pl(p.x, p.z); var r := q.length(); if r > R + 0.9: return p
	var y := p.y; var gente := passo < 1.0 # a grade só barra o jogador: zumbi pula por cima
	for volta in 2:
		r = q.length()
		# corpo da escada, para quem está embaixo
		var a := _ang(q); var i := clampi(int((AE - a) / (2 * AE) * ND), 0, ND - 1); var h := H * (i + 1.0) / ND
		if r > E0 - raio_ and a < AE and a > -AE - raio_ / r and h > y + passo:
			var pr := r - (E0 - raio_); var pa := (a + AE) * r + raio_
			if pr <= pa or r < E0: q *= (E0 - raio_) / r
			else: var na := -AE - raio_ / r; var l := signf(q.x) if q.x != 0 else 1.0; q = Vector2(cos(na) * r * l, sin(na) * r)
			r = q.length()
		if gente and y + passo < H + 1.0 and y > H - 0.35: # grades do andar de cima
			if absf(r - V - 0.08) < raio_ and absf(q.x) > PO - 0.3: q *= (V + 0.08 + raio_ * (1.0 if r > V + 0.08 else -1.0)) / r
			elif absf(r - PL + 0.1) < raio_ and absf(q.x) > PO - 0.3: q *= (PL - 0.1 + raio_ * (1.0 if r > PL - 0.1 else -1.0)) / r
			if absf(q.y) > PL - 0.3 and absf(q.y) < V + 0.2 and absf(q.x) < PO + 0.1: q.x = clampf(q.x, -PO + 0.05 + raio_, PO - 0.05 - raio_)
			r = q.length(); a = _ang(q)
			if a < AE and a > -AE + 0.02 and absf(r - E0 + 0.1) < raio_: q *= (E0 - 0.1 + raio_ * (1.0 if r > E0 - 0.1 else -1.0)) / r
			if r > E0 - 0.1 and a > AE - 0.25 and a < AE + raio_ / r: var na := AE + raio_ / r; var l := signf(q.x); q = Vector2(cos(na) * r * l, sin(na) * r)
		r = q.length(); a = _ang(q); h = degrau(q)
		if gente and h > 0.75 and y > h - 0.7 and r < E0 + 0.05 + raio_ and a < AE * 0.5: q *= (E0 + 0.05 + raio_) / r # corrimão da escada
		for s in _solidos:
			if s[4] <= y + passo or s[3] >= y + alt: continue
			var dx: float = q.x - s[0]; var dz: float = q.y - s[1]; var m: float = s[2] + raio_; var d2 := dx * dx + dz * dz
			if d2 < m * m: var d := maxf(sqrt(d2), 0.001); q = Vector2(s[0] + dx / d * m, s[1] + dz / d * m)
		if y > H - 0.6 and absf(q.x) < 2.25 + raio_ and absf(q.y) < 1.25 + raio_: # portal: dá para atravessar o buraco; o aro e os pés barram
			if absf(q.x) < 1.05: q.x = clampf(q.x, -maxf(0.3, 1.05 - raio_), maxf(0.3, 1.05 - raio_))
			elif 2.25 + raio_ - absf(q.x) < 1.25 + raio_ - absf(q.y): q.x = (2.25 + raio_) * signf(q.x)
			else: q.y = (1.25 + raio_) * (1.0 if q.y >= 0 else -1.0)
		r = q.length()
		if r > R - raio_ and q.y < 0 and y > H - 0.6 and absf(q.x) >= PORTA2 - raio_ and absf(q.x) < PORTA2: q.x = (PORTA2 - raio_ - 0.02) * signf(q.x); r = q.length() # no batente da porta de cima, desliza para dentro do vão
		if r > R - raio_ and not _abre(q, y, raio_ if r < R else 0.0): q *= (R - raio_) / r
	p.x = C.x - q.x; p.z = C.y - q.y; return p

# ---------- tiro e visão: devolve [distância, normal] ou vazio
static func raio(o: Vector3, d: Vector3, t: float) -> Array:
	var ox := C.x - o.x; var oz := C.y - o.z; var dx := -d.x; var dz := -d.z; var a := dx * dx + dz * dz; var n = null; var t0 := t
	if a > 1e-9:
		var b := ox * dx + oz * dz; var c := ox * ox + oz * oz - R * R; var D2 := b * b - a * c
		if D2 <= 0: return []
		D2 = sqrt(D2); var ta := (-b - D2) / a; var tb := (-b + D2) / a; if tb < 0 or ta > t: return []
		for k in 2:
			var s := ta if k == 0 else tb; if s < 0.001 or s > t: continue
			var q := Vector2(ox + dx * s, oz + dz * s); var y := o.y + d.y * s
			if y < 0 or y > TETO or (q.y > 0 and y < 3.3 and q.x > PORTA1[0] and q.x < PORTA1[1]) or (q.y < 0 and y > H and y < VAO and absf(q.x) < PORTA2): continue
			t = s; n = Vector3(-q.x, 0, -q.y) / R * (-1.0 if k else 1.0); break
		for s in _solidos:
			var ex: float = ox - s[0]; var ez: float = oz - s[1]; var bb := ex * dx + ez * dz; var cc: float = ex * ex + ez * ez - s[2] * s[2]; var q2 := bb * bb - a * cc
			if q2 <= 0 or cc < 0: continue
			var h := (-bb - sqrt(q2)) / a; var y := o.y + d.y * h
			if h > 0 and h < t and y > s[3] and y < s[4]: t = h; n = Vector3(-(ex + dx * h), 0, -(ez + dz * h)) / s[2]
		if absf(dz) > 1e-6: # anel do portal, com o buraco
			var h := ((0.0 if oz > 0 else -0.1) - oz) / dz
			if h > 0 and h < t: var x := ox + dx * h; var y := o.y + d.y * h - H; var f := Vector2(x, y - 2.17).length(); if (f > 1.0 and f < 2.1) or (y < 1.1 and y > 0 and absf(x) < 2.1): t = h; n = Vector3(0, 0, -signf(oz))
	for y in [H, H - 0.3, TETO]:
		if absf(d.y) < 1e-6 or (y == H and d.y > 0) or (y != H and d.y < 0): continue
		var h: float = (y - o.y) / d.y; if h <= 0 or h >= t: continue
		var q := Vector2(ox + dx * h, oz + dz * h); if q.length() < R and (y == TETO or andar(q)): t = h; n = Vector3(0, -signf(d.y), 0)
	if minf(o.y, o.y + d.y * t) < H: # escadas: passo curto só na faixa delas
		var s := 0.15
		while s < t:
			var q := Vector2(ox + dx * s, oz + dz * s); var rr := q.length_squared()
			if rr > 57.0 and rr < 132.0: var h := degrau(q); if h > 0 and o.y + d.y * s < h: t = s; n = Vector3.UP; break
			s += 0.3
	return [t, n] if t < t0 and n != null else []

# ---------- dados do mapa: colisão, caminho dos zumbis, luzes e lugares
static func solidos(D: Node) -> void:
	_monta_solidos()
	for i in D.col.size(): # Cripta mais alta
		var c: PackedFloat32Array = D.col[i]
		if c[4] > 28.3 and c[5] < 60.0 and c[0] > -54 and c[1] < -18 and (absf(c[3] - 6.0) < 0.05 or absf(c[3] - 5.6) < 0.05): c[3] += CRIPTA - 6.0; D.col[i] = c
		if c[0] > -30.8 and c[1] < -28.1 and c[4] > 33.0 and c[5] < 35.8: c[0] += AFASTA; c[1] += AFASTA; D.col[i] = c
	for i in range(D.col.size() - 1, -1, -1): # sai a mobília antiga
		var c: PackedFloat32Array = D.col[i]; var x := (c[0] + c[1]) / 2; var z := (c[4] + c[5]) / 2
		if x > -52.8 and x < -20.9 and z > 3.6 and z < 28.3 and c[1] - c[0] < 20: D.col.remove_at(i)
		elif absf(c[0] + 43.7) < 0.1 and absf(c[1] + 39.1) < 0.1 and c[4] > 28 and c[5] < 30: D.col.remove_at(i) # verga da porta antiga
		elif z > 28.3 and z < 29.6 and c[0] < -35 and c[1] > -30 and c[3] > 5: # parede da Cripta: abre em cima
			D.col.remove_at(i); _cb(D, c[0], c[1], 0, H, c[4], c[5]); _cb(D, c[0], C.x - PORTA2, H, c[3], c[4], c[5]); _cb(D, C.x + PORTA2, c[1], H, c[3], c[4], c[5])
	_cb(D, -44.2, -38.6, 0, CRIPTA, 28.4, 30.0) # porta antiga fechada
	_cb(D, C.x - PORTA2, C.x + PORTA2, VAO, CRIPTA, 28.4, 29.1) # em cima do vão
	_cb(D, -32.9, -32.2, 0, 3.4, 3.4, 4.5); _cb(D, -27.6, -26.9, 0, 3.4, 3.4, 5.6) # batentes da porta da Usina
	for l in [-1, 1]: _cb(D, C.x + l * (PORTA2 + 0.35) - 0.35, C.x + l * (PORTA2 + 0.35) + 0.35, H, CRIPTA, 26.9, 30.0) # corredor de cima
	_cb(D, C.x - PORTA2, C.x + PORTA2, H - 0.3, H, 27.0, 30.1)
	# sacada e escadão da Cripta
	_cb(D, C.x - 4.6, C.x + 4.6, H - 0.3, H, 30.0, 32.25)
	for x in [-4.55, 4.55]: _cb(D, C.x + x - 0.05, C.x + x + 0.05, H, H + 1, 30.0, 32.25)
	for x in [-4.2, 4.2]: _cb(D, C.x + x - 0.22, C.x + x + 0.22, 0, H, 31.7, 32.15)
	var n: int = ESCADA2[3]
	for i in n: _cb(D, C.x - ESCADA2[0], C.x + ESCADA2[0], 0, H * (n - i) / (n + 1), ESCADA2[1] + ESCADA2[2] * i / n, ESCADA2[1] + ESCADA2[2] * (i + 1) / n)
	_caminho(D)
	var e := []
	for a in [25.0, 155.0, 205.0, 335.0]: var p := pol(5.3, deg_to_rad(a)); var m := mundo(p.x, 0, p.y); e.append(["queda", m.x, m.z, m.x, m.z])
	for x in [-5.0, 5.0]: var m := mundo(x, 0, 8.6); e.append(["queda", m.x, m.z, m.x, m.z, H + 0.3])
	D.t.ENTR[6] = e
	D.t.DOORS[8].g = [C.x, 28.75, PORTA2 * 2, "x", VAO - H, H]
	D.t.DOORS[7].erase("en"); D.t.DOORS[8].erase("en") # dá para entrar no escuro
	var m := Vector3.ZERO # a máquina de armas não vai para o laboratório (jogo.gd tira o ponto 6 do sorteio)
	D.t.TELE[0] = 9999.0; D.t.TELE[1] = 9999.0 # o teleporte saiu do laboratório
	var p := Vector2.ZERO
	p = pol(11.1, deg_to_rad(-128)); m = mundo(p.x, 0, p.y); D.t.MUNI[3] = [m.x, m.z, atan2(C.x - m.x, C.y - m.z)]
	for lista in [D.t.luz_on, D.t.luz_off]:
		var on: bool = lista == D.t.luz_on
		if on: for f in LabEnfeites.LUZES: var q := pol(10.6, deg_to_rad(f[0])); var w := mundo(q.x, f[1], q.y); var k: Color = f[3]; lista.append([w.x, w.y, w.z, f[2], k.r, k.g, k.b, 0.0, f[4]])
		for i in range(lista.size() - 1, -1, -1): var l: Array = lista[i]; if l[0] > -53 and l[0] < -20 and l[2] > 3.6 and l[2] < 28.4: lista.remove_at(i)
		if on:
			for q in [[6.3, 2.4, 7.5, 5.5, 0.95, 0.66, 0.25], [-6.3, 2.4, 7.5, 5.5, 0.95, 0.66, 0.25], [0, 2.3, -8.6, 6.0, 0.95, 0.55, 0.25], [5, 6.4, -4.5, 10.5, 0.5, 0.36, 0.2], [-5, 6.4, 4.5, 10.5, 0.5, 0.36, 0.2], [0, 5.2, -13.0, 5.0, 0.5, 0.35, 0.14]]:
				var w := mundo(q[0], q[1], q[2]); lista.append([w.x, w.y, w.z, q[3], q[4], q[5], q[6], 0.12, 1.0])
		else:
			var i := 0
			for a in TANQUES:
				for l in [1, -1]:
					var t := pol(7.6, deg_to_rad(a)); var w := mundo(t.x * l, 1.5, t.y)
					if i != 4: lista.append([w.x, w.y, w.z, 6.5, 0.25, 0.95, 0.4, 0.06, 1.0])
					i += 1
			for q in [[0, 5.4, -11.0, 3.5, 0.9, 0.1, 0.08], [-2.5, 2.6, 10.8, 3.5, 0.9, 0.1, 0.08]]:
				var w := mundo(q[0], q[1], q[2]); lista.append([w.x, w.y, w.z, q[3], q[4], q[5], q[6], 0.1, 0.6])
	for q in [[0, 1.4, 0, 8.5, 0.1, 0.5, 0.54], [0, H + 2.0, 0, 6.0, 0.06, 0.28, 0.31]]: var w := mundo(q[0], q[1], q[2]); D.t.luz_on.append([w.x, w.y, w.z, q[3], q[4], q[5], q[6], 0.15, 1.0])
static func _cb(D: Node, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void: D.col.append(PackedFloat32Array([x0, x1, y0, y1, z0, z1]))
static func _caminho(D: Node) -> void: # a grade tem dois andares: nav_h é o chão, nav2 é escada e andar de cima
	D.nav2.resize(D.nav_h.size()); D.nav2.fill(0.0)
	for j in D.NZ:
		for i in D.NX:
			var x: float = (D.OX + i + 0.5) * D.E; var z: float = (D.OZ + j + 0.5) * D.E; var k: int = j * D.NX + i
			if x < -52.9 or x > -20 or z < 3.0 or z > 39: continue
			if z < 30.0: D.nav_h[k] = 9.0
			if z < 5.0 and x > -31.9 and x < -27.9: D.nav_h[k] = 0.0 # porta da Usina
			var q := pl(x, z); var r := q.length()
			if z > 26.8 and z < 32.25 and absf(q.x) < (PORTA2 - 0.3 if z < 30.0 else 4.3): D.nav2[k] = H
			if z >= ESCADA2[1] and z < ESCADA2[1] + ESCADA2[2] and absf(q.x) < ESCADA2[0] + 0.3: D.nav_h[k] = 9.0; if absf(q.x) < ESCADA2[0]: D.nav2[k] = maxf(0.2, H * (1 - (z - ESCADA2[1]) / ESCADA2[2]))
			if r > R - 0.35: continue
			var livre := func(y0: float) -> bool:
				for s in _solidos: if s[3] <= y0 and s[4] > y0 + 0.5 and Vector2(q.x - s[0], q.y - s[1]).length() < s[2] + 0.3: return false
				return true
			var d := degrau(q)
			if d >= 0: D.nav2[k] = d
			elif andar(q) and livre.call(H) and not (absf(q.y) < 1.7 and absf(q.x) > 0.75 and absf(q.x) < 3.6): D.nav2[k] = H
			elif andar(q): D.nav2[k] = -1.0 # tem laje mas tem objeto em cima: o zumbi do andar de cima não trata como queda
			if d < 0 and livre.call(0.0) and not (r > E0 - 0.3 and absf(_ang(q)) < AE): D.nav_h[k] = 0.0
	for j in D.NZ: # parede em cima da porta da Usina: do andar de cima não se cai para esses quadrados (zumbi empacava nela)
		for i in D.NX:
			var x: float = (D.OX + i + 0.5) * D.E; var z: float = (D.OZ + j + 0.5) * D.E; var k: int = j * D.NX + i
			if z > 2.0 and z < 5.0 and x > -33.1 and x < -26.7 and D.nav_h[k] < 3.0 and D.nav2[k] == 0.0: D.nav2[k] = -1.0

# ---------- cenário
var D: Node
var j # o jogo, para as peças que mexem
var lotes := {} # camada -> triângulos já prontos: uma chamada de desenho por textura
var sala: Node3D
var moveis := []
var enfeites: ShaderMaterial
var lampadas: MultiMesh
var portal_mat: ShaderMaterial
var fios := [] # caminhos dos cabos, para os pulsos de energia
const LAMPADA := -100
const FE := Color(0.55, 0.52, 0.66)
const COBRE := Color("#c97d48")
const AGUA := Color("#2fe0e0")
const ACO := Color("#9292b4")
func _tri(l: int, v: Array, n: Vector3, u: Array, c := Color(1, 1, 1, 0)) -> void:
	if not lotes.has(l): lotes[l] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
	if (v[1] - v[0]).cross(v[2] - v[0]).dot(n) > 0: v = [v[0], v[2], v[1]]; u = [u[0], u[2], u[1]]
	for k in 3: lotes[l][0].append(v[k]); lotes[l][1].append(n); lotes[l][2].append(u[k]); lotes[l][3].append(c)
func q4(l: int, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, u0: Vector2, u1: Vector2, cor := Color(1, 1, 1, 0)) -> void: _tri(l, [a, b, c], n, [u0, Vector2(u1.x, u0.y), u1], cor); _tri(l, [a, c, d], n, [u0, u1, Vector2(u0.x, u1.y)], cor)
static func p3(r: float, a: float, y: float) -> Vector3: return Vector3(cos(a) * r, y, sin(a) * r)
func anel(l: int, r0: float, r1: float, a0: float, a1: float, y: float, cima: bool, e := 0.5) -> void:
	var n := maxi(1, int(ceil((a1 - a0) / 0.12))); var N := Vector3.UP if cima else Vector3.DOWN
	for i in n:
		var a := lerpf(a0, a1, float(i) / n); var b := lerpf(a0, a1, float(i + 1) / n); var P := [p3(r0, a, y), p3(r1, a, y), p3(r1, b, y), p3(r0, b, y)]; var U := P.map(func(s): return Vector2(s.x, s.z) * e)
		_tri(l, [P[0], P[1], P[2]], N, [U[0], U[1], U[2]]); if r0 > 0: _tri(l, [P[0], P[2], P[3]], N, [U[0], U[2], U[3]])
func curva(l: int, r: float, a0: float, a1: float, y0: float, y1: float, fora: bool, e := 0.5, alt := 0.0) -> void:
	var n := maxi(1, int(ceil((a1 - a0) / 0.12)))
	for i in n:
		var a := lerpf(a0, a1, float(i) / n); var b := lerpf(a0, a1, float(i + 1) / n); var N := p3(1, (a + b) * 0.5, 0) * (1 if fora else -1); var v1 := (y1 - y0) / alt if alt > 0 else (y1 - y0) * e
		q4(l, p3(r, a, y0), p3(r, b, y0), p3(r, b, y1), p3(r, a, y1), N, Vector2(a * r * e, 0), Vector2(b * r * e, v1))
func caixa(l: int, c: Vector3, t: Vector3, giro := 0.0, e := 0.5, cor := Color(1, 1, 1, 0)) -> void:
	var B := Basis(Vector3.UP, giro)
	for d: int in 3:
		for s: int in [-1, 1]:
			var n := Vector3.ZERO; n[d] = s; var u := Vector3.ZERO; u[(d + 1) % 3] = t[(d + 1) % 3] * 0.5; var v := Vector3.ZERO; v[(d + 2) % 3] = t[(d + 2) % 3] * 0.5; var o: Vector3 = n * t[d] * 0.5
			if d == 0: var z := u; u = v; v = z
			q4(l, c + B * (o - u - v), c + B * (o + u - v), c + B * (o + u + v), c + B * (o - u + v), B * n, Vector2.ZERO, Vector2(u.length(), v.length()) * 2 * e, cor)
func barra(a: Vector3, b: Vector3, g := 0.07) -> void:
	var d := b - a; var L := d.length(); var X := Basis.looking_at(d / L, Vector3.UP if absf(d.y) < L * 0.95 else Vector3.RIGHT); var l: int = D.camada.metal
	for k in 4:
		var n: Vector3 = X * [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT][k]; var s: Vector3 = X * [Vector3.RIGHT, Vector3.RIGHT, Vector3.UP, Vector3.UP][k] * g * 0.5; var m := n * g * 0.5
		q4(l, a + m - s, b + m - s, b + m + s, a + m + s, n, Vector2.ZERO, Vector2(L * 0.5, 0.1))
func grade(ps: Array) -> void:
	for i in ps.size():
		barra(ps[i], ps[i] + Vector3(0, 1, 0), 0.09)
		if i: for h in [1.0, 0.5]: barra(ps[i - 1] + Vector3(0, h, 0), ps[i] + Vector3(0, h, 0), 0.07 if h == 1.0 else 0.045)
func arco(r: float, a0: float, a1: float, y0: float, n: int, y1 := -1.0) -> Array:
	var l := []; for i in n + 1: l.append(p3(r, lerpf(a0, a1, float(i) / n), y0 if y1 < 0 else lerpf(y0, y1, float(i) / n)))
	return l
func solto(g: Mesh, t: Transform3D, c: Color, em: float, l: int) -> void: # junta qualquer malha no lote da textura
	var a := g.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var u = a[Mesh.ARRAY_TEX_UV]; var ix = a[Mesh.ARRAY_INDEX]; var nb := t.basis.inverse().transposed(); var cor := Color(c.r, c.g, c.b, em)
	if not lotes.has(l): lotes[l] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
	for k in (ix.size() if ix else v.size()): var i: int = ix[k] if ix else k; lotes[l][0].append(t * v[i]); lotes[l][1].append((nb * n[i]).normalized()); lotes[l][2].append(u[i] if u else Vector2.ZERO); lotes[l][3].append(cor)
func cil(r: float, y0: float, y1: float, c: Color, em: float, p := Vector3.ZERO, l := 0) -> void: var g := CylinderMesh.new(); g.top_radius = r; g.bottom_radius = r; g.height = y1 - y0; g.radial_segments = 18; g.rings = 0; solto(g, Transform3D(Basis.IDENTITY, p + Vector3(0, (y0 + y1) / 2, 0)), c, em, l)
func coisa(n: String, p: Vector3, tam: float, giro := 0.0, c := Color.WHITE) -> void: solto(load("res://assets/malhas/%s.res" % n), Transform3D(Basis(Vector3.UP, giro).scaled(Vector3.ONE * tam), p), c, 0.0, _pal(n))
func _pal(n: String) -> int: return 7 if n.begins_with("l_") or n.begins_with("u_") or n.begins_with("c_") else 26
func movel(n: String, p: Vector3, tam: float, c: Color) -> MultiMesh: # peça que mexe
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = load("res://assets/malhas/%s.res" % n); mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * tam), p)); mm.set_instance_color(0, Color(c.r, c.g, c.b, 0)); mm.set_instance_custom_data(0, Color(_pal(n), -1, 0, 0)); _no(mm); return mm
func _no(mm: MultiMesh) -> void: var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = load("res://assets/mundo.tres"); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(mm.get_instance_transform(0).origin, Vector3.ZERO).grow(3.5) if mm.mesh.resource_path else AABB(); sala.add_child(i)
static func olha(p: Vector3) -> float: return atan2(-p.x, -p.z)

func monta(mapa: Node3D) -> void:
	_antigo(mapa); _alta(mapa)
	sala = Node3D.new(); sala.name = "Redondo"; sala.transform = Transform3D(Basis.from_scale(Vector3(1.0 / D.E, 1, 1.0 / D.E)) * Basis(Vector3.UP, PI), Vector3(C.x / D.E, 0, C.y / D.E)); mapa.get_node("Laboratorio").add_child(sala)
	_casca(); _escadas(); _passarela(); _objetos(); enfeites = LabEnfeites.monta(self); _cabos(); _portas(); _fecha()
	var dentro := sala; sala = Node3D.new(); sala.name = "Saidas"; sala.transform = dentro.transform; mapa.get_node("Comum").add_child(sala); _saidas(); _fecha(); sala = dentro # as saídas aparecem dos dois lados
	_portal()
func _fecha() -> void:
	for l in lotes:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = lotes[l][0]; a[Mesh.ARRAY_NORMAL] = lotes[l][1]; a[Mesh.ARRAY_TEX_UV] = lotes[l][2]; a[Mesh.ARRAY_COLOR] = lotes[l][3]; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = m; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D.IDENTITY); mm.set_instance_color(0, Color.WHITE); mm.set_instance_custom_data(0, Color(maxi(l, 0), -1, 0, 0)); _no(mm)
		if l == LAMPADA: lampadas = mm
	lotes.clear()
func _portal() -> void:
	var g: Node3D = load("res://assets/lab/portal.glb").instantiate(); g.scale = Vector3.ONE * 4.6; g.position = Vector3(0, H, GZ); sala.add_child(g); portal_mat = ShaderMaterial.new(); var nm := portal_mat; nm.shader = load("res://shaders/portal_maquina.gdshader"); var bo := ShaderMaterial.new(); bo.shader = load("res://shaders/natal_borda.gdshader"); nm.next_pass = bo
	for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false): nm.set_shader_parameter("tex", (mi.mesh.surface_get_material(0) as BaseMaterial3D).albedo_texture); mi.material_override = nm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _mexe(no: MultiMeshInstance3D, i: int, f: Callable) -> void: # muda uma peça já assada, apagada e acesa
	var mm: MultiMesh = no.multimesh; var passo: int = mm.buffer.size() / mm.instance_count; var b := mm.buffer; f.call(b, i * passo); mm.buffer = b
	if no.has_meta("ligado"): b = no.get_meta("ligado"); f.call(b, i * passo); no.set_meta("ligado", b)
func _antigo(mapa: Node3D) -> void: # tira a sala velha; sobe a laje; abre a parede da Cripta
	var some := func(b, o): b[o + 7] = -60.0
	var ver := func(no): return range(no.multimesh.instance_count).map(func(i): return no.multimesh.get_instance_transform(i) * no.multimesh.mesh.get_aabb())
	for no in mapa.get_node("Laboratorio").get_children(): if no is MultiMeshInstance3D: no.visible = false
	for no in mapa.get_node("Comum").get_children():
		if not no is MultiMeshInstance3D: continue
		var l: Array = ver.call(no)
		for i in l.size():
			var c: AABB = l[i]; var x0: float = c.position.x * D.E; var x1: float = c.end.x * D.E; var z0: float = c.position.z * D.E; var y1 := c.end.y
			if x0 < -53 and x1 > -20 and x1 < -18.5 and z0 > 3 and z0 < 3.5 and c.position.y > 5: _mexe(no, i, func(b, o): b[o + 7] += 3.2)
			elif x0 < -38 and x1 > -38 and z0 > 28.2 and z0 < 28.7 and y1 < 4 and y1 > 3: _mexe(no, i, some) # batente e verga da porta antiga
			elif x0 < -44 and x0 > -45 and z0 > 28.2 and z0 < 28.7: _mexe(no, i, some)
			elif x0 > -39.3 and x0 < -38.9 and x1 > -19.5 and z0 > 28.2 and z0 < 28.7: _mexe(no, i, func(b, o): b[o + 5] *= H / 6.0; b[o + 7] *= H / 6.0)
			elif x0 > -40 and x1 < -38 and z0 > 28.2 and z0 < 28.7: _mexe(no, i, some)
	for no in mapa.get_node("Cripta").get_children():
		if not str(no.name).begins_with("c_wall"): continue
		var l: Array = ver.call(no)
		for i in l.size(): var c: AABB = l[i]; if c.position.z * D.E < 29.5 and c.end.x * D.E > -34 and c.position.x * D.E < -30.6 and c.size.x > 3: _mexe(no, i, func(b, o): b[o + 5] *= 0.83)

func _alta(mapa: Node3D) -> void: # sobe o teto, as paredes, as vigas e as colunas da Cripta
	var sobe := CRIPTA - 6.0
	for grupo in ["Comum", "Cripta"]:
		for no in mapa.get_node(grupo).get_children():
			if not no is MultiMeshInstance3D: continue
			for i in no.multimesh.instance_count:
				var c: AABB = no.multimesh.get_instance_transform(i) * no.multimesh.mesh.get_aabb(); var y0 := c.position.y; var y1 := c.end.y
				if c.end.z * D.E < 28.9 or c.position.z * D.E < 28.3 or c.position.x * D.E < -54 or c.position.x * D.E > -20: continue
				var m := Vector2(c.get_center().x * D.E, c.get_center().z * D.E)
				if grupo == "Cripta" and m.distance_to(Vector2(-30, 34.5)) < 1.8 and (str(no.name) == "c_pillar_decorated" or str(no.name) == "c_torch_mounted"): _mexe(no, i, func(b, o): b[o + 3] += AFASTA / D.E)
				if y0 > 5.2 and y1 < 6.3: _mexe(no, i, func(b, o): b[o + 7] += sobe) # teto e vigas
				elif grupo == "Comum" and absf(y1 - 6.0) < 0.1: var k := (y1 + sobe - y0) / (y1 - y0); _mexe(no, i, func(b, o): b[o + 5] *= k; b[o + 7] = (y0 + y1 + sobe) / 2)
				elif str(no.name) == "c_pillar_decorated": _mexe(no, i, func(b, o): for n in [4, 5, 6]: b[o + n] *= (5.6 + sobe) / 5.6)
func _casca() -> void:
	var T := TAU; var me: int = D.camada.metal; var ti: int = D.camada.tijolo; var ve: int = D.camada.telhado; var ze: int = D.camada.zebra; var pi_: int = D.camada.tapete
	anel(pi_, 0, R, 0, T, 0.01, true, 0.33); anel(me, 0, R, 0, T, TETO, false, 0.25)
	var a1 := acos(PORTA1[1] / R); var a2 := acos(PORTA1[0] / R); var b := asin(PORTA2 / R)
	curva(ti, R, a2, T + a1, 0, H - 0.3, false, 0.45); curva(ve, R, -PI / 2 + b, T - PI / 2 - b, H, TETO, false, 0.4, 2.6); curva(ve, R, -PI / 2 - b, -PI / 2 + b, VAO, TETO, false, 0.4, 2.6)
	curva(me, R - 0.03, 0, T, H - 0.3, H, false, 0.9)
	for i in 12:
		var a := i * T / 12 + T / 24; var longe := absf(cos(a)) < 0.66 and i != 3; if longe and absf(a - 1.83) < 0.2: continue
		caixa(me, p3(R - 0.12, a, TETO * 0.5) if longe else p3(R - 0.12, a, H + (TETO - H) / 2 + 0.4), Vector3(0.35, TETO if longe else TETO - H - 0.8, 0.5), -a)
func _escadas() -> void:
	var me: int = D.camada.metal; var ze: int = D.camada.zebra
	for lado: int in [1, -1]:
		for i: int in ND:
			var a := AE - 2 * AE * i / ND; var b := AE - 2 * AE * (i + 1) / ND; var A := b; var B := a
			if lado < 0: A = PI - a; B = PI - b
			var y := H * (i + 1) / ND; var e0: float = E0 - [1.5, 1.0, 0.5][i] if i < 3 else E0; anel(me, e0, E1 + 0.2, A, B, y, true, 0.7)
			var bo := a if lado > 0 else PI - a; var u := p3(e0, bo, 0); var w := p3(E1 + 0.2, bo, 0)
			q4(ze if i < 3 or i == ND - 1 else me, u + Vector3(0, y - 0.2, 0), w + Vector3(0, y - 0.2, 0), w + Vector3(0, y, 0), u + Vector3(0, y, 0), Vector3(-sin(bo), 0, cos(bo)) * lado, Vector2.ZERO, Vector2(2.2, 0.2)); curva(me, e0, A, B, 0, y, false)
		var fim := -AE if lado > 0 else PI + AE; var u := p3(E0, fim, 0); var w := p3(E1 + 0.2, fim, 0); q4(me, u, w, w + Vector3(0, H - 0.3, 0), u + Vector3(0, H - 0.3, 0), Vector3(sin(fim), 0, -cos(fim)) * lado, Vector2.ZERO, Vector2(1.2, 1.6))
		var r0 := AE if lado > 0 else PI - AE; var r1 := -AE if lado > 0 else PI + AE
		grade(arco(E0 + 0.05, r0 + (r1 - r0) * 4.0 / ND, r1, H * 4 / ND, 9, H)); grade(arco(E0 - 0.1, r0, r1, H, 12)); grade([p3(E0 - 0.1, r0, H), p3(E1 + 0.1, r0, H)])
func _passarela() -> void:
	var T := TAU; var me: int = D.camada.metal; var ze: int = D.camada.zebra
	for z in [[V, E0, 0.0, T], [E0, R, AE, PI - AE], [E0, R, PI + AE, T - AE], [0.0, PL, 0.0, T]]: anel(D.camada.tapete if z[0] == 0.0 else me, z[0], z[1], z[2], z[3], H, true, 0.45); anel(me, z[0], z[1], z[2], z[3], H - 0.3, false, 0.45)
	curva(ze, V, 0, T, H - 0.3, H, false, 1.6); curva(me, E0, 0, T, H - 0.3, H - 0.001, true); curva(ze, PL, 0, T, H - 0.3, H, true, 1.6)
	for s: int in [1, -1]:
		caixa(me, Vector3(0, H - 0.15, s * (PL + V) / 2), Vector3(PO * 2, 0.29, V - PL + 0.2))
		for x in [PO - 0.05, 0.05 - PO]: grade([Vector3(x, H, s * (PL - 0.1)), Vector3(x, H, s * (PL + 1.2)), Vector3(x, H, s * (PL + 2.4)), Vector3(x, H, s * (V + 0.1))])
	var b2 := asin((PO + 0.02) / V); var bp := asin((PO + 0.02) / PL)
	for k in 2: grade(arco(V + 0.08, -PI / 2 + b2 + k * PI, PI / 2 - b2 + k * PI, H, 20)); grade(arco(PL - 0.1, -PI / 2 + bp + k * PI, PI / 2 - bp + k * PI, H, 9))
	for a in [-20.5, -1.5]: for l in [1, -1]: var p := pol(8.5, deg_to_rad(a)); _solidos.append([p.x * l, p.y, 0.7, 0.0, H]) # fecha o vão entre os tanques: zumbi ficava entalado
	for a in [27.0, 153.0, -64.0, -116.0]: caixa(me, p3(V + 0.5, deg_to_rad(a), (H - 0.3) / 2), Vector3(0.5, H - 0.3, 0.5), -deg_to_rad(a))
	for e in DEGRAUS_PORTAL: # o de meio metro já vem no modelo do portal
		if e[2] == 0.5 or e[2] == 1.15: continue
		var y0 := 0.5 if e[2] == 0.83 else 0.0; var frente: float = e[1] if e[0] > -0.5 else e[0]
		caixa(me, Vector3(0, H + (y0 + e[2]) / 2, GZ + (e[0] + e[1]) / 2), Vector3(1.9, e[2] - y0, e[1] - e[0]), 0.0, 0.5, Color(FE.r, FE.g, FE.b, 0)); caixa(me, Vector3(0, H + e[2] - 0.03, GZ + frente), Vector3(1.96, 0.09, 0.09), 0.0, 0.5, Color(COBRE.r, COBRE.g, COBRE.b, 0))
func _toro(r: float, g: float, y: float, c: Color) -> void: var m := TorusMesh.new(); m.inner_radius = r - g; m.outer_radius = r + g; m.rings = 40; m.ring_segments = 6; solto(m, Transform3D(Basis.IDENTITY, Vector3(0, y, 0)), c, 0.0, D.camada.metal)
var tanques := [] # [posição, zumbi]
func _objetos() -> void:
	var T := TAU; var me: int = D.camada.metal
	# reator
	curva(D.camada.zebra, 2.55, 0, T, 0, 0.35, true, 1.6); anel(me, 0, 2.55, 0, T, 0.35, true); curva(me, 2.1, 0, T, 2.45, H - 0.3, true); anel(me, 1.7, 2.1, 0, T, 2.45, false); cil(1.72, 0.35, 2.45, AGUA, 0.85)
	for i in 6: var a := i * T / 6; caixa(me, p3(1.95, a, 1.4), Vector3(0.28, 2.2, 0.3), -a)
	# tanques
	var PE: Array = D.t.PELE.keys(); var i := 0
	for a in TANQUES:
		for l in [1, -1]:
			var q := pol(8.3, deg_to_rad(a)); var p := Vector3(q.x * l, 0, q.y); var vazio := i == 4; cil(0.92, 0.0, 0.32, ACO, 0.0, p); cil(0.92, 2.5, 2.85, ACO, 0.0, p); cil(0.3, 2.85, H - 0.3, COBRE, 0.0, p); cil(0.8, 0.32, 2.5, Color("#241c3a") if vazio else Color("#3f8f4a"), 0.0 if vazio else 0.55, p)
			for k in 3: cil(0.07, 0.32, 2.5, ACO, 0.0, p + p3(0.86, k * T / 3 + 0.5, 0))
			tanques.append([p, "" if vazio else PE[(i * 3) % PE.size()]]); i += 1
	# computadores, telas, máquinas e braços
	for x in [-3.3, 0.0, 3.3]: var p := Vector3(x, 0, -9.9 + absf(x) * 0.18); coisa("l_computer_system", p, 2.5, olha(p)); var d := Vector3(x * 1.05, 1.75, -10.75 + absf(x) * 0.2); coisa("l_display_wall_wide", d, 1.9, olha(d))
	for k in [-1.0, 1.0]:
		var p := p3(9.7, -PI / 2 + k * 0.62, 0); coisa("u_machine_window" if k > 0 else "u_machine", p, 2.3, olha(p) + PI / 2)
		var b := p3(8.1, -PI / 2 + k * 0.40, 0); coisa("u_box_large", b, 1.2, olha(b)); moveis.append([movel("u_robot_arm_b", b + Vector3(0, 0.58, 0), 2.1, Color.WHITE), b + Vector3(0, 0.58, 0), 2.1, 0.0])
	pass
	for e in CIMA: var p := p3(10.4, deg_to_rad(e[0]), H); coisa(e[1], p, e[2], olha(p))
	moveis.append([movel("u_cog_a", Vector3(0, TETO - 0.9, 0), 4.6, Color(1.5, 1.05, 0.8)), Vector3(0, TETO - 0.9, 0), 4.6, 0.5]); moveis.append([movel("u_cog_a", Vector3(3.55, TETO - 0.8, 0), 2.6, Color(1.3, 1.2, 1.5)), Vector3(3.55, TETO - 0.8, 0), 2.6, -0.88])
	for x in [-0.63, 0.63]: barra(Vector3(x, H + 4.2, 0), Vector3(x, TETO, 0), 0.12)
	for a in [45.0, 135.0, 225.0, 315.0]: var p := p3(6.6, deg_to_rad(a), 0); barra(p + Vector3(0, TETO - 1.5, 0), p + Vector3(0, TETO, 0), 0.06); cil(0.42, TETO - 1.72, TETO - 1.5, Color("#8f2d3c"), 0.0, p); cil(0.34, TETO - 1.8, TETO - 1.72, Color("#fdf4a2"), 1.0, p, LAMPADA)
	for a in [50.0, 130.0]: cil(0.13, 2.25, 2.5, Color("#fdf4a2"), 1.0, p3(R - 0.12, deg_to_rad(a), 0), LAMPADA)
func _saidas() -> void:
	var me: int = D.camada.metal; var ze: int = D.camada.zebra; var re: int = D.camada.reboco; var pi_: int = D.camada.tapete; var ta: int = D.camada.tabua
	# corredor da Usina (planta: +z)
	caixa(me, Vector3(-2.5, 3.45, 11.6), Vector3(5.4, 0.3, 2.6)); caixa(me, Vector3(0.15, 1.7, 12.0), Vector3(0.7, 3.4, 1.1)); caixa(me, Vector3(-5.15, 1.7, 11.5), Vector3(0.7, 3.4, 2.2)); caixa(pi_, Vector3(-2.5, -0.04, 11.8), Vector3(5.0, 0.1, 2.4), 0.0, 0.33)
	# corredor de cima e parede da Cripta (planta: -z)
	var zc := -13.2; for l in [-1, 1]: caixa(re, Vector3(l * (PORTA2 + 0.35), (H + VAO) / 2, -12.6), Vector3(0.7, VAO - H + 0.1, 3.1))
	caixa(me, Vector3(0, H - 0.15, -12.6), Vector3(PORTA2 * 2, 0.3, 3.2)); caixa(re, Vector3(0, VAO + 0.15, -12.5), Vector3(PORTA2 * 2 + 1.2, 0.3, 2.9))
	var x0 := C.x + 19.1; var x1 := C.x + 39.1 # parede acima de 3,6 m, dos dois lados do vão
	x0 = C.x - (-19.1); x1 = C.x - (-39.1)
	caixa(re, Vector3((x0 - PORTA2) / 2, (H + CRIPTA) / 2, -12.8), Vector3(absf(x0) - PORTA2, CRIPTA - H, 0.69)); caixa(re, Vector3((x1 + PORTA2) / 2, (H + CRIPTA) / 2, -12.8), Vector3(absf(x1) - PORTA2, CRIPTA - H, 0.69))
	caixa(re, Vector3(0, (VAO + CRIPTA) / 2, -12.8), Vector3(PORTA2 * 2, CRIPTA - VAO, 0.69))
	for l in [-1, 1]: caixa(ze, Vector3(l * (PORTA2 - 0.06), (H + VAO) / 2, -14.1), Vector3(0.2, VAO - H, 0.16), 0.0, 0.9); caixa(ze, Vector3(l * (PORTA2 - 0.06), (H + VAO) / 2, -11.3), Vector3(0.2, VAO - H, 0.2), 0.0, 0.9)
	var px := C.x - (-41.4); caixa(re, Vector3(px, 1.65, -12.8), Vector3(4.7, 3.3, 0.69)); for k in 4: caixa(ta, Vector3(px, 0.6 + k * 0.75, -13.25), Vector3(5.0, 0.5, 0.14), 0.0, 0.5) # porta antiga, com tábuas
	# sacada e escadão
	caixa(me, Vector3(0, H - 0.15, -15.17), Vector3(9.2, 0.3, 2.26)); caixa(ze, Vector3(0, H - 0.15, -16.3), Vector3(9.2, 0.3, 0.05), 0.0, 1.6)
	for x in [-4.2, 4.2]: caixa(me, Vector3(x, (H - 0.3) / 2, -15.97), Vector3(0.44, H - 0.3, 0.44))
	var n: int = ESCADA2[3]; var f: float = ESCADA2[2] / n
	for i in n: var h := H * (n - i) / (n + 1); var z := -(ESCADA2[1] - C.y) - (i + 0.5) * f; caixa(me, Vector3(0, h / 2, z), Vector3(ESCADA2[0] * 2, h, f), 0.0, 0.5); caixa(ze if i == n - 1 or i == 0 else me, Vector3(0, h - 0.06, z - f / 2), Vector3(ESCADA2[0] * 2 + 0.04, 0.12, 0.05), 0.0, 1.2)
	for x in [-4.5, 4.5]: grade([Vector3(x, H, -14.1), Vector3(x, H, -15.2), Vector3(x, H, -16.25)])
	for x in [-ESCADA2[0], ESCADA2[0]]: grade([Vector3(x, H, -16.3), Vector3(x, H * 0.52, -19.0), Vector3(x, 0.25, -21.6)])

func _fio(a: Vector3, b: Vector3, g: float, cor: Color) -> void:
	var d := b - a; var L := d.length(); if L < 0.01: return
	var X := Basis.looking_at(d / L, Vector3.UP if absf(d.y) < L * 0.95 else Vector3.RIGHT); var l: int = D.camada.metal
	for k in 4:
		var n: Vector3 = X * [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT][k]; var s: Vector3 = X * [Vector3.RIGHT, Vector3.RIGHT, Vector3.UP, Vector3.UP][k] * g * 0.5; var m := n * g * 0.5
		q4(l, a + m - s, b + m - s, b + m + s, a + m + s, n, Vector2.ZERO, Vector2(L * 0.5, 0.1), Color(cor.r, cor.g, cor.b, 0))
func _cabo(ps: Array, g: float, cor: Color, abracos := true) -> void:
	for i in ps.size() - 1:
		_fio(ps[i], ps[i + 1], g, cor)
		if abracos and i % 2 == 0: caixa(D.camada.metal, ps[i], Vector3.ONE * g * 1.7, 0.0, 0.5, Color(0.45, 0.45, 0.55, 0))
	fios.append(ps)
func _curva_(r: float, a0: float, a1: float, y: float) -> Array: # graus
	var n := maxi(2, int(absf(a1 - a0) / 7.0)); var ps := []
	for i in n + 1: ps.append(p3(r, deg_to_rad(lerpf(a0, a1, float(i) / n)), y))
	return ps
func _desce(a: float, y0: float, y1: float, r := 11.38) -> Array: return [p3(r, deg_to_rad(a), y0), p3(r, deg_to_rad(a), (y0 + y1) / 2), p3(r, deg_to_rad(a), y1)]
## Os cabos e canos são as peças pintadas (LabEnfeites). Aqui só a descida curta do cano até cada tanque, a bancada e o caminho dos pulsos.
func _cabos() -> void:
	var COB := COBRE
	for ts in [[-30.0, -11.0, 8.0], [210.0, 191.0, 172.0]]:
		for a in ts: _cabo([p3(11.3, deg_to_rad(a), 2.72), p3(8.3, deg_to_rad(a), 3.12), p3(8.3, deg_to_rad(a), 2.86)], 0.24, COB, false)
	fios.clear()
	for e in [[-45.0, 1.9], [50.0, 3.6]]:
		var a := deg_to_rad(e[0]); caixa(D.camada.metal, p3(11.05, a, 4.4), Vector3(0.7, 0.12, e[1]), -a); caixa(D.camada.metal, p3(11.2, a, 4.0), Vector3(0.4, 0.7, e[1] * 0.85), -a, 0.5, Color(0.5, 0.5, 0.62, 0))
	var forca := [p3(11.25, deg_to_rad(60), 2.2), p3(11.25, deg_to_rad(60), 6.0)]; for i in 5: forca.append(p3(11.25, deg_to_rad(58.5 + i * 6.4), 5.85))
	fios.append(forca); fios.append([p3(11.25, deg_to_rad(-45), 3.0), p3(11.25, deg_to_rad(-45), 4.5)])
	for lado in [1.0, -1.0]:
		var c := []; for i in 12: var g := -30.0 + i * 6.4; c.append(p3(11.25, deg_to_rad(g if lado > 0 else 180.0 - g), 2.85))
		fios.append(c)
## As duas saídas ganham batente com faixa de aviso.
func _portas() -> void:
	var me: int = D.camada.metal; var ze: int = D.camada.zebra; var b := asin(PORTA2 / R)
	for s in [-1.0, 1.0]:
		var a: float = -PI / 2 + s * (b + 0.02)
		caixa(me, p3(R - 0.2, a, (H + VAO) / 2), Vector3(0.45, VAO - H, 0.5), -a); caixa(ze, p3(R - 0.44, a, (H + VAO) / 2), Vector3(0.05, VAO - H, 0.34), -a, 0.9)
	caixa(me, Vector3(0, VAO + 0.22, -(R * cos(b)) + 0.2), Vector3(PORTA2 * 2 + 0.6, 0.44, 0.5)); caixa(ze, Vector3(0, VAO + 0.22, -(R * cos(b)) + 0.47), Vector3(PORTA2 * 2 + 0.6, 0.3, 0.05), 0.0, 1.4)
	for x in [PORTA1[0], PORTA1[1]]:
		var a := acos(x / R)
		caixa(me, p3(R - 0.2, a, 1.65), Vector3(0.45, 3.3, 0.45), -a); caixa(ze, p3(R - 0.44, a, 1.65), Vector3(0.05, 3.3, 0.3), -a, 0.9)
func _saida_luzes(T: float, liga: bool) -> void: # verde com energia, vermelho sem
	var des = j.des; var cor := Color(0.35, 1.0, 0.45) if liga else Color(1.0, 0.15, 0.1); var forca := 1.0 if liga else 0.55 + 0.45 * absf(sin(T * 2.2))
	var zs := -(R * cos(asin(PORTA2 / R))) + 0.55
	for q in [[-PORTA2 - 0.05, 6.75, zs], [PORTA2 + 0.05, 6.75, zs]]: des.figura(mundo(q[0], q[1], q[2]), 0.55, "brilho", cor, forca)
	for x in [PORTA1[0], PORTA1[1]]: var a := acos(x / R); var p := p3(R - 0.6, a, 2.9); des.figura(mundo(p.x, p.y, p.z), 0.5, "brilho", cor, forca)

func anima(T: float) -> void: # só roda com o jogador na sala ou vendo ela
	var des = j.des; var cam: Vector3 = des.cam.global_position; var liga: bool = j.energia
	for u in ["sol", "sunC", "shC", "fogC", "fogD", "lz", "lc"]: var val = des.mundo.get_shader_parameter(u); if val != null: enfeites.set_shader_parameter(u, val)
	enfeites.set_shader_parameter("energia", 1.0 if liga else 0.0)
	lampadas.set_instance_color(0, Color.WHITE if liga else Color(0.22, 0.22, 0.3, 0.0))
	portal_mat.set_shader_parameter("liga", 1.0 if liga else 0.0)
	_saida_luzes(T, liga)
	if liga:
		for i in fios.size():
			var ps: Array = fios[i]; var f := fposmod(T * 0.45 + i * 0.137, 1.0) * (ps.size() - 1); var k := int(f); var q: Vector3 = (ps[k] as Vector3).lerp(ps[k + 1], f - k)
			des.figura(mundo(q.x, q.y, q.z), 0.38, "brilho", Color(0.35, 0.95, 1.0), 0.9)
	if Vector2(cam.x - C.x, cam.z - C.y).length() > 14.5: return
	for i in tanques.size():
		var w := mundo(tanques[i][0].x, 0, tanques[i][0].z); if tanques[i][1] == "": continue
		var d := ((cam - w) * Vector3(1, 0, 1)).normalized(); var ya := atan2(d.x, d.z); var so := sin(T * 1.1 + i * 1.7)
		if cam.y < H + 0.5: j.placa(j.base(tanques[i][1]) + [0, 7, 2, 9, 6][i % 5], des.trs(w + d * 0.83 + Vector3(0, 1.38 + so * 0.1, 0), Vector3(0, ya, so * 0.12), Vector3(1.75, 1.75, 0.004)), Color(0.62, 1.05, 0.72), 0.5, 1 if i % 2 else -1, 0.0)
		for k in 3: var f := fposmod(T * 0.45 + k * 0.33 + i * 0.13, 1.0); des.figura(w + d * 0.9 + Vector3(d.z, 0, -d.x) * (sin(k * 2.3 + i) * 0.45) + Vector3(0, 0.5 + f * 1.8, 0), 0.10 + 0.05 * k, "anel", Color(0.9, 1.0, 0.8), 0.9 * (1 - f))
	for e in moveis:
		if not liga: break
		var b := Basis(Vector3.UP, T * e[3] if e[3] != 0 else sin(T * 0.9 + e[1].x) * 1.1); e[0].set_instance_transform(0, Transform3D(b.scaled(Vector3.ONE * e[2]), e[1]))
		if e[3] == 0 and int(T * 3.0) % 5 == 0: var q: Vector3 = e[1] + b * Vector3(0, 0.15, 0.9); des.laco(mundo(q.x, q.y, q.z), 0.7, "p_faisca", T, 18, Color(1, 0.85, 0.5))
	for k in 3: var a: float = [0.95, -1.9, -1.2][k]; var f := fposmod(T * 0.35 + k * 0.33, 1.0); if f < 0.55: var q := p3(R - 0.9 - f, a, 2.9 - f * 0.8); des.figura(mundo(q.x, q.y, q.z), 0.4 + f * 1.6, "fumaca", Color(0.85, 0.85, 0.95), 0.55 * (1 - f / 0.55), k + f)
	if liga and fposmod(T, 1.7) < 0.45: des.laco(mundo((1.0 if int(T / 1.7) % 2 else -1.0) * 2.2, H + 2.05, 0.1), 1.5, "p_raio", T, 20, Color(0.3, 0.95, 1.0), 1, 0.4)
	if liga: for k in 4: var f := fposmod(T * 0.5 + k * 0.25, 1.0); des.figura(mundo(0, 0.5 + f * 1.9, 0) + ((cam - mundo(0, 0, 0)) * Vector3(1, 0, 1)).normalized() * 1.8, 0.9, "brilho", Color(0.75, 1, 1), 0.35 * sin(f * PI))
	var t4 := tanques[4][0] as Vector3; des.figura(mundo(t4.x * 0.78, 0.06, t4.z + 1.2), 2.3, "mancha", Color.WHITE, 1, 0.4, true); des.figura(mundo(t4.x * 0.63, 0.06, t4.z + 2.1), 1.0, "mancha", Color.WHITE, 1, 2.1, true)
