class_name Fisica
## Colisão por caixas e navegação em grade, iguais às do jogo web.
var col: Array[PackedFloat32Array] = []
var col_raio: Array[PackedFloat32Array] = []
var _g := {}
var bloq := {}
var dist: PackedFloat32Array
var _d2: PackedFloat32Array
var _fila: PackedInt32Array
var _a := 0
func _init() -> void: dist.resize(D.NX * D.NZ); dist.fill(1e9)
func monta(portas: Array) -> void:
	col = D.col.duplicate(); bloq.clear(); _g.clear()
	for d in portas:
		if d.open: continue
		var g: Array = d.g; var h: float = g[2] / 2.0; var x: bool = g[3] == "x"; col.append(PackedFloat32Array([g[0] - (h if x else 0.18), g[0] + (h if x else 0.18), 0, g[4], g[1] - (0.18 if x else h), g[1] + (0.18 if x else h)]))
		for i in range(-3, 4):
			for w in [-0.45, 0.0, 0.45]:
				if absf(i * 0.7) <= h: bloq[cel(g[0] + (i * 0.7 if x else w), g[1] + (w if x else i * 0.7))] = 1
	# Só os raios usam a silhueta real dos veículos. Movimento mantém os sólidos da navegação.
	var substituidas := {}
	for v in D.col_veiculos:
		if v.caixa >= 0: substituidas[v.caixa] = true
	col_raio.clear()
	for i in col.size():
		if not substituidas.has(i): col_raio.append(col[i])
	for i in col.size():
		var c := col[i]
		for a in range(floori((c[0] - 1.4) / 4), floori((c[1] + 1.4) / 4) + 1):
			for b in range(floori((c[4] - 1.4) / 4), floori((c[5] + 1.4) / 4) + 1):
				var k := a * 1000 + b
				if not _g.has(k): _g[k] = []
				_g[k].append(c)
func perto(x: float, z: float) -> Array: return _g.get(floori(x / 4) * 1000 + floori(z / 4), [])
func chao(x: float, z: float, r: float, y: float, passo: float) -> float:
	var h := 0.0
	for c in perto(x, z):
		if c[3] <= y + passo and c[3] > h and x > c[0] - r and x < c[1] + r and z > c[4] - r and z < c[5] + r: h = c[3]
	return h
func empurra(p: Vector3, r: float, passo: float, alt: float) -> Vector3:
	for c in perto(p.x, p.z) + perto(p.x, p.z):
		if c[3] <= p.y + passo or c[2] >= p.y + alt: continue
		var nx := clampf(p.x, c[0], c[1]); var nz := clampf(p.z, c[4], c[5]); var dx := p.x - nx; var dz := p.z - nz; var d := dx * dx + dz * dz
		if d >= r * r: continue
		if d > 1e-6: var q := sqrt(d); p.x = nx + dx / q * r; p.z = nz + dz / q * r
		else:
			var a := [p.x - c[0], c[1] - p.x, p.z - c[4], c[5] - p.z]; var k := a.find(a.min())
			if k == 0: p.x = c[0] - r
			elif k == 1: p.x = c[1] + r
			elif k == 2: p.z = c[4] - r
			else: p.z = c[5] + r
	return p
# Apenas a fronteira externa é intransponível, mesmo acima dos muros.
# A colisão física normal decide se o jogador consegue pular os portões internos.
func passagem_jogador(b: Vector3) -> bool:
	return D.zona(b.x, b.z) >= 0

func move_jogador(a: Vector3, d: Vector2) -> Vector3:
	var b := empurra(a + Vector3(d.x, 0, d.y), 0.38, 0.5, 1.6)
	if passagem_jogador(b): return b
	# Desliza ao longo do limite, em vez de prender o movimento diagonal.
	if absf(d.x) > 0.00001:
		b = empurra(a + Vector3(d.x, 0, 0), 0.38, 0.5, 1.6)
		if passagem_jogador(b): return b
	if absf(d.y) > 0.00001:
		b = empurra(a + Vector3(0, 0, d.y), 0.38, 0.5, 1.6)
		if passagem_jogador(b): return b
	return a

# Só conta uma travessia efetiva por cima de um portão ainda fechado.
# Não conta teleporte, reviver, andar por uma passagem aberta ou pular no lugar.
func pulou_portao(a: Vector3, b: Vector3, portas: Array) -> bool:
	var za := D.zona(a.x, a.z); var zb := D.zona(b.x, b.z)
	if za < 0 or zb < 0 or za == zb: return false
	for d in portas:
		if d.open or not ((za == int(d.z[0]) and zb == int(d.z[1])) or (za == int(d.z[1]) and zb == int(d.z[0]))): continue
		var g: Array = d.g
		var eixo := 2 if g[3] == "x" else 0
		var lateral := 0 if eixo == 2 else 2
		var delta: float = b[eixo] - a[eixo]
		if absf(delta) < 0.00001: continue
		var t: float = (g[1 if eixo == 2 else 0] - a[eixo]) / delta
		if t < -0.001 or t > 1.001: continue
		var centro: float = g[0 if eixo == 2 else 1]
		if lerpf(a.y, b.y, t) >= g[4] - 0.5 and absf(lerpf(a[lateral], b[lateral], t) - centro) <= g[2] * 0.5: return true
	return false

# Atalhos da IA precisam caber no chão e na colisão de movimento, não só na linha de tiro.
func caminho_intercepta(a: Vector3, b: Vector3, r: float) -> bool:
	var n := maxi(1, ceili(Vector2(b.x - a.x, b.z - a.z).length() / 0.45))
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		if D.zona(p.x, p.z) < 0 or _alt(cel(p.x, p.z)) > 1.35: return false
		if empurra(p, r, 0.5, 1.8).distance_squared_to(p) > 0.001: return false
	return true

static func caixa(o: Vector3, d: Vector3, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, maxi: float) -> Array:
	var a := 0.0; var b := maxi; var ax := -1; var sg := 0.0
	for i in 3:
		var lo := x0 if i == 0 else y0 if i == 1 else z0; var hi := x1 if i == 0 else y1 if i == 1 else z1
		if absf(d[i]) < 1e-7:
			if o[i] < lo or o[i] > hi: return []
			continue
		var t0 := (lo - o[i]) / d[i]; var t1 := (hi - o[i]) / d[i]; var s := -1.0
		if t0 > t1: var q := t0; t0 = t1; t1 = q; s = 1.0
		if t0 > a: a = t0; ax = i; sg = s
		b = minf(b, t1); if a > b: return []
	return [] if ax < 0 else [a, ax, sg]
func raio(o: Vector3, d: Vector3, m: float) -> Array: # [distância, normal ou null]
	var t := m; var n = null
	if d.y < 0 and -o.y / d.y < t: t = -o.y / d.y; n = Vector3.UP
	var ix := 1.0 / d.x if absf(d.x) > 1e-7 else 1e9; var iz := 1.0 / d.z if absf(d.z) > 1e-7 else 1e9
	for c in col_raio:
		var ta := (c[0] - o.x) * ix; var tb := (c[1] - o.x) * ix; var tc := (c[4] - o.z) * iz; var td := (c[5] - o.z) * iz; if maxf(minf(ta, tb), minf(tc, td)) > minf(maxf(ta, tb), minf(maxf(tc, td), t)): continue
		var h := caixa(o, d, c[0], c[1], c[2], c[3], c[4], c[5], t); if h.size() and h[0] < t: t = h[0]; n = Vector3.ZERO; n[h[1]] = h[2]
	for v in D.col_veiculos:
		var h := D.VEICULOS.raio(v, o, d, t)
		if h.size() and h[0] >= 0.0 and h[0] < t: t = h[0]; n = h[1]
	return [t, n]
func cel(x: float, z: float) -> int: return clampi(floori(z / D.E - D.OZ), 0, D.NZ - 1) * D.NX + clampi(floori(x / D.E - D.OX), 0, D.NX - 1)
func _alt(c: int) -> float: return 9.0 if bloq.has(c) else D.nav_h[c]
func nav_passo(x: float, z: float, n: int) -> void: # espalha a distância até o jogador, um pouco por quadro
	if _fila.is_empty():
		_d2 = PackedFloat32Array(); _d2.resize(D.NX * D.NZ); _d2.fill(1e9); var s := cel(x, z)
		if _alt(s) > 2:
			for o in [1, -1, D.NX, -D.NX]:
				if _alt(s + o) < 2:
					s += o
					break
		_d2[s] = 0; _fila = PackedInt32Array([s]); _a = 0
	var nx := D.NX; var nz := D.NZ; var h := D.nav_h; var tb := not bloq.is_empty()
	while n > 0 and _a < _fila.size():
		n -= 1; var c := _fila[_a]; _a += 1; var i := c % nx; var j := c / nx; var hc := h[c]; var dc := _d2[c]
		for k in 4:
			if (k == 0 and i + 1 >= nx) or (k == 1 and i < 1) or (k == 2 and j + 1 >= nz) or (k == 3 and j < 1): continue
			var m := c + (1 if k == 0 else -1 if k == 1 else nx if k == 2 else -nx)
			var hn := h[m]; if hn > 3 or hc - hn > 1.3 or (tb and bloq.has(m)): continue
			var d := dc + 1 + (3.0 if hc - hn > 0.5 else 0.0); if d < _d2[m]: _d2[m] = d; _fila.append(m)
	if _a >= _fila.size(): dist = _d2; _fila = PackedInt32Array()
func nav_dir(x: float, z: float) -> Vector2:
	var c := cel(x, z); var i := c % D.NX; var j := c / D.NX; var m := dist[c]; var b := Vector2.ZERO
	for q in 9:
		var dx := q % 3 - 1; var dz := q / 3 - 1; var a := i + dx; var e := j + dz; if (dx == 0 and dz == 0) or a < 0 or e < 0 or a >= D.NX or e >= D.NZ: continue
		if dx != 0 and dz != 0 and (dist[j * D.NX + a] > 1e8 or dist[e * D.NX + i] > 1e8): continue
		var d := dist[e * D.NX + a] + (0.41 if dx != 0 and dz != 0 else 0.0); if d < m: m = d; b = Vector2((D.OX + a + 0.5) * D.E - x, (D.OZ + e + 0.5) * D.E - z)
	return b.normalized()
