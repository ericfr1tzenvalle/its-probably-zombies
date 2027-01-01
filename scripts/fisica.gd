class_name Fisica
## Colisão por caixas e navegação em grade, iguais às do jogo web.
var col: Array[PackedFloat32Array] = []
var _g := {}
var bloq := {}
var extra: Array[PackedFloat32Array] = [] # caixas de coisas que mudam de lugar (a máquina de armas)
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
	for c in extra: # os zumbis também dão a volta
		col.append(c)
		for z in range(floori(c[4] / D.E - D.OZ), floori(c[5] / D.E - D.OZ) + 1):
			for x in range(floori(c[0] / D.E - D.OX), floori(c[1] / D.E - D.OX) + 1):
				var mx := (D.OX + x + 0.5) * D.E; var mz := (D.OZ + z + 0.5) * D.E
				if mx > c[0] - 0.15 and mx < c[1] + 0.15 and mz > c[4] - 0.15 and mz < c[5] + 0.15: bloq[cel(mx, mz)] = 1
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
	# anda pelos quadrados de 4 m que o raio cruza e só testa as caixas de cada um
	var i := floori(o.x / 4); var j := floori(o.z / 4); var si := 1 if d.x > 0 else -1; var sj := 1 if d.z > 0 else -1
	var px := absf(ix) * 4.0; var pz := absf(iz) * 4.0
	var fx := ((i + (1 if d.x > 0 else 0)) * 4.0 - o.x) * ix if absf(d.x) > 1e-7 else INF; var fz := ((j + (1 if d.z > 0 else 0)) * 4.0 - o.z) * iz if absf(d.z) > 1e-7 else INF
	while true:
		for c in _g.get(i * 1000 + j, []):
			var ta: float = (c[0] - o.x) * ix; var tb: float = (c[1] - o.x) * ix; var tc: float = (c[4] - o.z) * iz; var td: float = (c[5] - o.z) * iz; if maxf(minf(ta, tb), minf(tc, td)) > minf(maxf(ta, tb), minf(maxf(tc, td), t)): continue
			var h := caixa(o, d, c[0], c[1], c[2], c[3], c[4], c[5], t); if h.size() and h[0] < t: t = h[0]; n = Vector3.ZERO; n[h[1]] = h[2]
		if minf(fx, fz) >= t: break
		if fx < fz: i += si; fx += px
		else: j += sj; fz += pz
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
