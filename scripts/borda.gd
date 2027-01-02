extends Control
## Contorno em volta do que dá pra usar: fraco de longe, forte de perto.
const OURO := Color(1.0, 0.84, 0.28)
const TINTA := Color(0.08, 0.03, 0.12)
var j
var _fixos := [] # o que nunca muda de lugar
var _recortes := {} # textura -> polígonos opacos (em pixels)

func _process(_dt: float) -> void: queue_redraw()

func _draw() -> void:
	if j == null or j.estado != "jogo" or j.aquece >= 0: return
	var cam: Camera3D = j.des.cam; var olho := cam.global_position
	var esc: Vector2 = j.mostrador.size / Vector2(j.vp.size); var zero: Vector2 = j.mostrador.position
	var esc_l: float = Vector2(j.vp.size).length() / j.vp.size.y; var pulso := 0.5 + 0.5 * sin(j.T * 4.0)
	for a in _alvos():
		var ponto: Vector3 = a[0]; var d := Vector2(olho.x - ponto.x, olho.z - ponto.z).length()
		if d > 22.0 or not j.des.a_vista(ponto): continue
		var v := ponto - olho; var m := v.length(); var fundo: float = -v.dot(cam.global_basis.z); var meia: float = tan(deg_to_rad(cam.fov) * 0.5) * esc_l
		if fundo < -4.0 or Vector2(v.dot(cam.global_basis.x), v.dot(cam.global_basis.y)).length() > maxf(fundo, 0.0) * meia + 4.0 * sqrt(1.0 + meia * meia): continue # fora da tela
		if j.fis.raio(olho, v / m, m)[0] < m - 1.8: continue # atrás de parede
		var formas := []
		for parte in a[1]:
			if parte is Sprite3D: formas.append_array(_sprite(cam, parte))
			else: formas.append(_solido(cam, parte))
		var k := clampf((8.0 - d) / 4.0, 0.0, 1.0); var alfa := lerpf(0.4, 1.0, k) * clampf((22.0 - d) / 4.0, 0.0, 1.0)
		for f in _une(formas):
			var p := PackedVector2Array()
			for q in f: p.append(zero + q * esc)
			for g in Geometry2D.offset_polygon(p, 3.0, Geometry2D.JOIN_ROUND):
				if Geometry2D.is_polygon_clockwise(g): continue
				g.append(g[0])
				draw_polyline(g, Color(TINTA, alfa * 0.8), 4.0 + k * 3.0)
				draw_polyline(g, Color(OURO.lerp(Color.WHITE, pulso * k * 0.5), alfa), 2.0 + k * 1.5)

func _une(formas: Array) -> Array:
	var prontas := []
	for f in formas:
		if f.size() < 3: continue
		var atual: PackedVector2Array = f; var i := 0
		while i < prontas.size():
			var r := Geometry2D.merge_polygons(atual, prontas[i]); var fora := []
			for g in r: if not Geometry2D.is_polygon_clockwise(g): fora.append(g)
			if fora.size() == 1: atual = fora[0]; prontas.remove_at(i); i = 0
			else: i += 1
		prontas.append(atual)
	return prontas

func _solido(cam: Camera3D, pts: PackedVector3Array) -> PackedVector2Array: # sombra na tela de uma peça convexa
	var perto := cam.global_position - cam.global_basis.z * 0.1; var n := -cam.global_basis.z
	var lado := []; for p in pts: lado.append((p - perto).dot(n))
	var out := PackedVector2Array(); var menor: float = lado.min()
	if menor > 0: for p in pts: out.append(cam.unproject_position(p)) # inteira na frente: não precisa cortar
	elif lado.max() > 0: for i in pts.size():
		if lado[i] > 0: out.append(cam.unproject_position(pts[i]))
		for k in range(i + 1, pts.size()):
			if (lado[i] > 0) != (lado[k] > 0): out.append(cam.unproject_position(pts[i].lerp(pts[k], lado[i] / (lado[i] - lado[k]))))
	if out.size() < 3: return PackedVector2Array()
	var h := Geometry2D.convex_hull(out); h.resize(h.size() - 1); return h

func _sprite(cam: Camera3D, s: Sprite3D) -> Array: # recorte exato do desenho
	var t := s.texture
	if not _recortes.has(t):
		var im := t.get_image()
		if im.is_compressed(): im.decompress()
		var bm := BitMap.new(); bm.create_from_image_alpha(im, 0.5)
		_recortes[t] = bm.opaque_to_polygons(Rect2i(Vector2i.ZERO, bm.get_size()), maxf(2.0, im.get_width() / 80.0))
	var x := s.global_transform; var meio := Vector2(t.get_size()) / 2.0
	var perto := cam.global_position - cam.global_basis.z * 0.1; var n := -cam.global_basis.z
	var out := []
	for pol in _recortes[t]:
		var w := []
		for q in pol: w.append(x * Vector3((q.x - meio.x) * s.pixel_size, (meio.y - q.y) * s.pixel_size, 0))
		var p := PackedVector2Array()
		for i in w.size(): # corta o que passa atrás da câmera
			var a: Vector3 = w[i]; var b: Vector3 = w[(i + 1) % w.size()]; var la := (a - perto).dot(n); var lb := (b - perto).dot(n)
			if la > 0: p.append(cam.unproject_position(a))
			if (la > 0) != (lb > 0): p.append(cam.unproject_position(a.lerp(b, la / (la - lb))))
		if p.size() >= 3: out.append(p)
	return out

static func _caixa(c: Vector3, t: Vector3, yaw := 0.0) -> PackedVector3Array:
	var b := Basis(Vector3.UP, yaw); var p := PackedVector3Array()
	for x in [-0.5, 0.5]: for y in [-0.5, 0.5]: for z in [-0.5, 0.5]: p.append(c + b * Vector3(x * t.x, y * t.y, z * t.z))
	return p

static func _disco(c: Vector3, r: float, yaw: float) -> PackedVector3Array:
	var b := Basis(Vector3.UP, yaw); var p := PackedVector3Array()
	for i in 16: p.append(c + b * Vector3(cos(i * TAU / 16) * r, sin(i * TAU / 16) * r, 0))
	return p

static func _cano(c: Vector3, r: float, alto: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	for i in 10: for y in [0.0, alto]: p.append(c + Vector3(cos(i * TAU / 10) * r, y, sin(i * TAU / 10) * r))
	return p

func _alvos() -> Array: # [ponto para medir distância e visão, [peças]]
	var t: Dictionary = D.t; var E: float = D.E; var pl = j.placas; if _fixos.is_empty(): _monta_fixos()
	var l := _fixos.duplicate(); var q: Vector3
	var B: Array = t.BOXSPOT[j.caixa.spot]
	var mq := Vector3(B[0], 1.6 + (B[4] if B.size() > 4 else 0.0), B[1]) + Basis(Vector3.UP, j.maquina.yaw) * Vector3(0, 0, 0.6)
	if j.caixa.st != "fuga" and Vector2(j.P.x - mq.x, j.P.z - mq.z).length() < 23.0: l.append([mq, j.maquina.contorno()])
	l.append([Vector3(32.6 * E, 1.4, 1.6 * E), [_caixa(Vector3(38.2, 0.9, 1.8), Vector3(1.3, 1.8, 2.3)), _caixa(pl.dado.position, Vector3.ONE * 0.65)]])
	for i in 4:
		if not j.vant[i]: var s: Sprite3D = pl.maquina[i]; l.append([s.position + s.basis.z * 0.3, [s]])
	if j.VIDA_EXTRA and not j.volta_extra: l.append([pl.maq_vida.position + pl.maq_vida.basis.z * 0.3, [pl.maq_vida]])
	if not j.energia:
		q = Vector3(32.4 * E, 0, 4.75 * E); l.append([q + Vector3(0, 1.2, 0), [_caixa(q + Vector3(0.9, 1.1, -0.5), Vector3(0.8, 2.3, 1.4)), _caixa(q + Vector3(0.1, 0.5, 1.3), Vector3(1.5, 0.9, 1.5))]])
	if j.bateria == 0 and Vector2(j.P.x - j.bat_p.x, j.P.z - j.bat_p.y).length() < 4.0: q = Vector3(j.bat_p.x, 0.55, j.bat_p.y); l.append([q, [_caixa(q, Vector3.ONE * 0.7)]])
	for d in j.portas:
		if not d.open:
			var g: Array = d.g; q = Vector3(g[0], g[4] / 2.0 + (g[5] if g.size() > 5 else 0.0), g[1])
			l.append([q, [_caixa(q, Vector3(g[2], g[4], 0.35) if g[3] == "x" else Vector3(0.35, g[4], g[2]))]])
	return l
func _monta_fixos() -> void:
	var l := _fixos; var t: Dictionary = D.t; var E: float = D.E; var pl = j.placas; var H := PI / 2
	for m in t.MUNI:
		var p := Vector3(m[0], 1.4, m[1]); var pecas := [_caixa(p, Vector3(2.5, 1.5, 0.2), m[2])]
		var placa: Sprite3D = pl.placa_perto("muni", p)
		if placa: pecas.append(placa)
		l.append([p + Vector3(sin(m[2]), 0, cos(m[2])) * 0.4, pecas])
	var niq := Vector3(-13.1 * E, 0, 13 * E)
	l.append([niq + Vector3(0.7, 1.2, 0), [_caixa(niq + Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 1.4)), _caixa(niq + Vector3(0, 2.3, 0), Vector3(0.9, 0.6, 1.5))]])
	l.append([Vector3(-13.0 * E, 1.6, -9 * E), [_caixa(Vector3(-15.4, 0.5, -10.4), Vector3(1.0, 1.0, 3.5)), _disco(Vector3(-13.75 * E + 0.26, 2.9, -9 * E), 1.75, H)]])
	l.append([Vector3(0, 2.0, -23.0 * E), [_disco(Vector3(0, 3.4, -23.36 * E + 0.2), 2.08, 0)]])
	var q := Vector3(t.PAPX[0], 0, t.PAPX[1])
	l.append([q + Vector3(0, 1.5, 1.4), [_caixa(q + Vector3(0, 1.2, -0.5), Vector3(2.5, 2.4, 2.0)), _caixa(q + Vector3(0, 3.2, -0.3), Vector3(3.0, 0.7, 0.6))]])
	q = Vector3(t.TELE[0], 0, t.TELE[1]); l.append([q + Vector3(0, 1.5, 0), [_cano(q, 1.5, 3.0)]])
	q = Vector3(t.TORRE[0], 0, t.TORRE[1]); l.append([q + Vector3(0, 1.2, 0), [_cano(q, 0.9, 2.1)]])
	q = Vector3(t.RADIO[0], 0, t.RADIO[1]); l.append([q + Vector3(0, 1.4, 0.2), [_caixa(q + Vector3(0, 1.2, 0.7), Vector3(1.5, 2.4, 0.8))]])
	q = Vector3(t.ALTAR[0], 0, t.ALTAR[1]); l.append([q + Vector3(0, 1.4, 0.4), [_caixa(q + Vector3(0, 0.8, 1.5), Vector3(3.0, 0.8, 2.0)), _caixa(q + Vector3(0, 1.6, 1.4), Vector3.ONE * 0.7)]])
