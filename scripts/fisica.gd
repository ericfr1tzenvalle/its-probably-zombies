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
var _h: PackedFloat32Array # chão e andar de cima já com as portas fechadas
var _h2: PackedFloat32Array
var _s := -1; var _de := -1 # de onde saiu esta conta e a última pronta: parado no mesmo quadrado não refaz
func _init() -> void: dist.resize(D.NX * D.NZ * 2); dist.fill(1e9)
func monta(portas: Array) -> void:
	col = D.col.duplicate(); bloq.clear(); _g.clear()
	for d in portas:
		if d.open: continue
		var g: Array = d.g; var y0: float = g[5] if g.size() > 5 else 0.0; var cima := D.NX * D.NZ if y0 > 2 else 0; var h: float = g[2] / 2.0; var x: bool = g[3] == "x"; col.append(PackedFloat32Array([g[0] - (h if x else 0.18), g[0] + (h if x else 0.18), y0, y0 + g[4], g[1] - (0.18 if x else h), g[1] + (0.18 if x else h)]))
		for i in range(-3, 4):
			for w in [-0.45, 0.0, 0.45]:
				if absf(i * 0.7) <= h: bloq[cel(g[0] + (i * 0.7 if x else w), g[1] + (w if x else i * 0.7)) + cima] = 1
	for c in extra: # os zumbis também dão a volta
		col.append(c)
		for z in range(floori(c[4] / D.E - D.OZ), floori(c[5] / D.E - D.OZ) + 1):
			for x in range(floori(c[0] / D.E - D.OX), floori(c[1] / D.E - D.OX) + 1):
				var mx := (D.OX + x + 0.5) * D.E; var mz := (D.OZ + z + 0.5) * D.E
				if mx > c[0] - 0.15 and mx < c[1] + 0.15 and mz > c[4] - 0.15 and mz < c[5] + 0.15: bloq[cel(mx, mz) + (D.NX * D.NZ if c[2] > 2 else 0)] = 1
	_s = -1; _de = -1; _h = D.nav_h.duplicate(); _h2 = D.nav2.duplicate(); for c in bloq: if c < _h.size(): _h[c] = 9.0
	for c in bloq: if c >= _h.size(): _h2[c - _h.size()] = 0.0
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
	return maxf(h, Lab.chao(x, z, y, passo)) if Lab.perto(x, z) else h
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
	return Lab.empurra(p, r, passo, alt) if Lab.perto(p.x, p.z) else p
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
	var lab := Lab.raio(o, d, t); return lab if lab.size() else [t, n]
func cel(x: float, z: float) -> int: return clampi(floori(z / D.E - D.OZ), 0, D.NZ - 1) * D.NX + clampi(floori(x / D.E - D.OX), 0, D.NX - 1)
func _alt(c: int) -> float: return 9.0 if bloq.has(c) else D.nav_h[c]
# a grade tem dois andares: os primeiros NX * NZ são o chão e os seguintes o andar de cima
func no_de(x: float, z: float, y: float) -> int:
	var c := cel(x, z); return c + D.NX * D.NZ if D.nav2[c] > 0 and y > D.nav2[c] - 1.0 else c
func nav_passo(x: float, z: float, n: int, y := 0.0) -> void: # espalha a distância até o jogador, um pouco por quadro
	var nx := D.NX; var nz := D.NZ; var N := nx * nz
	if _fila.is_empty():
		var s := no_de(x, z, y)
		if s < N and _alt(s) > 2:
			for o in [1, -1, nx, -nx]:
				if _alt(s + o) < 2:
					s += o
					break
		if s == _de: return
		_s = s; _d2 = PackedFloat32Array(); _d2.resize(N * 2); _d2.fill(1e9); _d2[s] = 0; _fila = PackedInt32Array([s]); _a = 0
	var h := D.nav_h; var h2 := D.nav2; var b := _h; var b2 := _h2; var d2 := _d2; var fila := _fila; _d2 = PackedFloat32Array(); _fila = PackedInt32Array(); var a := _a; var lados := PackedInt32Array([1, -1, nx, -nx]) # em variáveis locais é mais rápido
	while n > 0 and a < fila.size():
		n -= 1; var q := fila[a]; a += 1; var c := q % N; var i := c % nx; var hc := h2[c] if q >= N else h[c]; var dc := d2[q]; var sobe := q >= N or h2[c] == 0
		for l in lados:
			var m := c + l; if m < 0 or m >= N or (i == 0 and l == -1) or (i == nx - 1 and l == 1): continue
			var hn := b[m]
			if hn <= 3 and hc - hn <= 1.3:
				var d := dc + (4.0 if hc - hn > 0.5 else 1.0); if d < d2[m]: d2[m] = d; fila.append(m)
			hn = b2[m]
			if hn > 0 and sobe and hc - hn <= 1.3: # não se cai através da laje
				m += N; var d := dc + (3.0 if hn - hc > 1.3 else 1.0); if d < d2[m]: d2[m] = d; fila.append(m)
	_a = a
	if a >= fila.size(): dist = d2; _de = _s
	else: _d2 = d2; _fila = fila
func _d_em(m: int, y: float) -> float: # menor distância na coluna que dá para alcançar desta altura
	var d := dist[m] if D.nav_h[m] <= y + 1.35 else 1e9; var N := D.NX * D.NZ
	if D.nav2[m] < 0 and y > 2.0: return 1e9 # parede alta, porta só embaixo
	if D.nav2[m] > 0 and D.nav2[m] <= y + 1.35: return dist[m + N] if D.nav2[m] > y - 1.5 else d
	return d
func nav_dir(x: float, z: float, y := 0.0) -> Vector2:
	var c := cel(x, z); var i := c % D.NX; var j := c / D.NX; var m := dist[no_de(x, z, y)]; var b := Vector2.ZERO
	if D.nav2[c] < 0 and y > 2.0: m = 1e9 # em cima, rente a um objeto: volta para o caminho de cima
	for q in 9:
		var dx := q % 3 - 1; var dz := q / 3 - 1; var a := i + dx; var e := j + dz; if (dx == 0 and dz == 0) or a < 0 or e < 0 or a >= D.NX or e >= D.NZ: continue
		if dx != 0 and dz != 0 and (_d_em(j * D.NX + a, y) > 1e8 or _d_em(e * D.NX + i, y) > 1e8): continue
		var d := _d_em(e * D.NX + a, y) + (0.41 if dx != 0 and dz != 0 else 0.0); if d < m: m = d; b = Vector2((D.OX + a + 0.5) * D.E - x, (D.OZ + e + 0.5) * D.E - z)
	if b == Vector2.ZERO and y > 2.0 and D.nav2[c] == 0 and D.nav_h[c] < y - 2.0: return Vector2((D.OX + i + 0.5) * D.E - x, (D.OZ + j + 0.5) * D.E - z).normalized() # na beirada: pula para fora
	return b.normalized()
