class_name Desenho
extends Node3D
## Tudo o que se mexe é redesenhado a cada quadro em lotes (MultiMesh): poe() para objetos, figura() para brilhos.
class Item:
	var mm: MultiMesh
	var no: MultiMeshInstance3D
	var cheio := true
	var b := PackedFloat32Array()
	var cap := 0
class Lote:
	var malhas := {}
	var pai: Node3D
	var mat: Material
	func _init(p: Node3D, m: Material) -> void: pai = p; mat = m
	func poe(malha: String, x: Transform3D, c: Color, em := 0.0, l := 0, f := -1, t := 0.0, w := 0.0) -> void:
		var e: Item
		if malhas.has(malha): e = malhas[malha]
		else:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = load("res://assets/malhas/%s.res" % malha)
			var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = mat; i.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 100, 400)); pai.add_child(i); e = Item.new(); e.mm = mm; e.no = i; malhas[malha] = e
		var b := x.basis; var o := x.origin
		e.b.append_array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, em, l, f, t, w])
	func envia() -> void:
		for k in malhas:
			var e: Item = malhas[k]; var n := e.b.size() / 20; if n == 0 and not e.cheio: continue
			if e.cheio != (n > 0): e.cheio = n > 0; e.no.visible = e.cheio # vazio nem entra na conta da placa
			if n > e.cap: e.cap = maxi(4, nearest_po2(n)); e.mm.instance_count = e.cap
			if n > 0: e.b.resize(e.cap * 20); e.mm.buffer = e.b
			if e.cap > 0: e.mm.visible_instance_count = n
			e.b = PackedFloat32Array()
var cam: Camera3D
var mapa: Mapa
var coisas: Lote
var mao: Lote
var figuras: MultiMesh
var _fb := PackedFloat32Array()
var _fn := 0
const MAXF := 640
var vivas := [] # luzes que nascem no jogo: tiro, explosão, fogo
var efeitos := {}
var mundo: ShaderMaterial
var mat_mao: ShaderMaterial
var ceu: ShaderMaterial
var pal := {}
var luzes := []
var breu_lab := 0.0 # laboratório sem energia
var _somb := []
var clarao := Color(0, 0, 0)
func prepara() -> void:
	mapa = load("res://cenas/mapa.scn").instantiate(); add_child(mapa); mapa.scale = Vector3(D.E, 1, D.E); mundo = load("res://assets/mundo.tres"); mat_mao = mundo.duplicate(); mat_mao.next_pass = mundo.next_pass.duplicate(); mat_mao.set_shader_parameter("arma", true); mat_mao.next_pass.set_shader_parameter("arma", true); mat_mao.render_priority = 20; mat_mao.next_pass.render_priority = 20
	coisas = Lote.new(self, mundo); mao = Lote.new(self, mat_mao); cam = Camera3D.new(); cam.near = 0.05; cam.far = 220; cam.keep_aspect = Camera3D.KEEP_HEIGHT; add_child(cam); cam.make_current()
	figuras = MultiMesh.new(); figuras.transform_format = MultiMesh.TRANSFORM_3D; figuras.use_colors = true; var q := QuadMesh.new(); figuras.mesh = q; figuras.instance_count = MAXF
	var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/brilho.gdshader"); fm.set_shader_parameter("tex", mundo.get_shader_parameter("tex")); fm.set_shader_parameter("efx", load("res://assets/efeitos.res").camadas()); efeitos = D.t.efeitos; fm.render_priority = 5; var fi := MultiMeshInstance3D.new(); fi.multimesh = figuras; fi.material_override = fm; fi.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 100, 400)); add_child(fi)
	ceu = ShaderMaterial.new(); ceu.shader = load("res://shaders/ceu.gdshader"); var c := MeshInstance3D.new(); c.mesh = QuadMesh.new(); c.material_override = ceu; c.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 100, 400)); add_child(c)
	for i in load("res://assets/sombras.res").todas(): _somb.append(ImageTexture.create_from_image(i))
	_somb[4] = ImageTexture.create_from_image(load("res://assets/lab/sombra.res")) # a sala redonda
	_somb[2] = ImageTexture.create_from_image(load("res://assets/lab/sombra_cripta.res")) # teto mais alto
	var s := Vector3(D.t.SUN[0], D.t.SUN[1], D.t.SUN[2]); mundo.set_shader_parameter("sol", s); ceu.set_shader_parameter("sol", s)
static func trs(p: Vector3, r := Vector3.ZERO, s := Vector3.ONE) -> Transform3D: var b := Basis.from_euler(r); return Transform3D(b.x * s.x, b.y * s.y, b.z * s.z, p)
func poe(malha: String, x: Transform3D, c: Color, em := 0.0, l := 0, f := -1, t := 0.0, w := 0.0) -> void: coisas.poe(malha, x, c, em, l, f, t, w)
func figura(p: Vector3, tam: float, tex: String, c: Color, a := 1.0, giro := 0.0, deitado := false, prop := 1.0) -> void:
	if _fn >= MAXF: return
	_fn += 1; _fb.append_array([tam, 1.0 if deitado else 0.0, 0, p.x, giro, prop, 0, p.y, D.camada[tex], 0, 1, p.z, c.r, c.g, c.b, a])
func quadro(p: Vector3, tam: float, nome: String, n: int, c := Color.WHITE, a := 1.0, giro := 0.0, soma := 0.0, deitado := false, prop := 1.0) -> void:
	if _fn >= MAXF: return
	var e: Array = efeitos[nome]; _fn += 1; _fb.append_array([tam, 1.0 if deitado else 0.0, soma, p.x, giro, prop, 0, p.y, e[0] + clampi(n, 0, int(e[1]) - 1), 2.0 if nome.begins_with("p_") else 1.0, 1, p.z, c.r, c.g, c.b, a])
func laco(p: Vector3, tam: float, nome: String, t: float, qps := 14.0, c := Color.WHITE, a := 1.0, soma := 0.0, giro := 0.0, prop := 1.0) -> void: quadro(p, tam, nome, int(t * qps) % int(efeitos[nome][1]), c, a, giro, soma, false, prop)
func acende(p: Vector3, raio: float, c: Color, f: float) -> void: vivas.append([p, raio, c, f])
func raio(a: Vector3, b: Vector3, c: Color, larg := 0.05, n := 7, solto := 0.35) -> void: # relâmpago quebrado
	var ant := a; var l := a.distance_to(b)
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n); if i < n: p += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * solto * minf(1, l * 0.4)
		var d := p - ant; var k := maxf(d.length(), 0.01); poe("caixa", trs((ant + p) / 2, Vector3(-asin(clampf(d.y / k, -1, 1)), atan2(d.x, d.z), 0), Vector3(larg, larg, k)), c, 1, 0, -1, 0, -1); ant = p
		if i % 3 == 1 and i < n: var g := p + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * solto; var e := g - p; var m := maxf(e.length(), 0.01); poe("caixa", trs((g + p) / 2, Vector3(-asin(clampf(e.y / m, -1, 1)), atan2(e.x, e.z), 0), Vector3(larg * 0.6, larg * 0.6, m)), c, 1, 0, -1, 0, -1)
func zona(z: int, abertas: Array) -> void:
	var s := {}; for i in abertas: s[int(D.t.LOTE[i])] = 1
	if z <= 3: s[0] = 1; if z != 2: s[1] = 1
	mapa.lotes = s.keys(); ve = -1; var k := 0 if z < 3 else z - 2; mundo.set_shader_parameter("sombra", _somb[k]); var m: Array = D.t.sombras[k][1].duplicate()
	for i in [0, 1, 2, 3, 8, 9, 10, 11]: m[i] /= D.E
	mundo.set_shader_parameter("svp", Projection(Vector4(m[0], m[1], m[2], m[3]), Vector4(m[4], m[5], m[6], m[7]), Vector4(m[8], m[9], m[10], m[11]), Vector4(m[12], m[13], m[14], m[15])))
# ---------- o que dá para ver: de outra zona só aparece o que passa pela abertura da porta
const FORA := 0b10101101 # Pátio, Ferro-velho, Mata, Usina e Base têm céu aberto: uma se vê por cima do muro da outra
var ve := -1 # bit de cada zona à vista; -1 refaz
func a_vista(p: Vector3) -> bool: var z := D.zona(p.x, p.z); return z < 0 or ve >> z & 1
func olha(z: int, portas: Array) -> void:
	var c := cam.global_position; var m := 255
	if c.y < 30 and D.zona(c.x, c.z) == z: # câmera fora da zona mostrada (parceiro, aquecimento): não esconde nada
		var t := tan(deg_to_rad(cam.fov) * 0.5) * 1.05; var v := cam.get_viewport().get_visible_rect().size; var q := Vector2(t * v.x / v.y, t); m = _passa(z, Rect2(-q, q * 2), 0, portas, cam.global_transform.affine_inverse())
	if m == ve: return
	ve = m; mapa.olha(m); for n in get_children(): if n != mapa and n.has_method("olha"): n.olha(m)
func _passa(z: int, r: Rect2, foi: int, portas: Array, inv: Transform3D) -> int: # r: pedaço da tela por onde se vê esta zona
	var aqui := FORA if FORA >> z & 1 else 1 << z; foi |= aqui; var m := aqui
	for d in portas:
		var a := int(d.z[0]); var b := int(d.z[1]); if not aqui >> a & 1: var q := a; a = b; b = q
		if not d.open or not aqui >> a & 1 or foi >> b & 1: continue
		var v := _vao(inv, d.g, r); if v.has_area(): m |= _passa(b, v, foi, portas, inv)
	return m
func _vao(inv: Transform3D, g: Array, r: Rect2) -> Rect2: # a abertura na tela, com folga, cortada pela anterior
	var h: float = g[2] * 0.5 + 1.0; var y: float = (g[5] if g.size() > 5 else 0.0) + g[4] * 0.5 + 0.25; var X := inv.basis.x; var Z := inv.basis.z; var Y: Vector3 = inv.basis.y * (g[4] * 0.5 + 0.55)
	if g[3] == "x": X *= h
	else: Z *= h
	var c := inv * Vector3(g[0], y, g[1]); if c.z > absf(X.z) + absf(Y.z) + absf(Z.z) - 0.1: return Rect2() # atrás da câmera
	if c.z > -0.1 - absf(X.z) - absf(Y.z) - absf(Z.z): return r # a câmera está quase nela
	var a := Vector2.INF; var b := -a
	for p: Vector3 in [c - X - Y - Z, c + X - Y - Z, c - X + Y - Z, c + X + Y - Z, c - X - Y + Z, c + X - Y + Z, c - X + Y + Z, c + X + Y + Z]: var q := Vector2(p.x, p.y) / -p.z; a = a.min(q); b = b.max(q)
	return Rect2(a, b - a).intersection(r)
func clima(z: int, k: float) -> void:
	var a: Dictionary = D.t.PAL.noite if z == -2 else D.t.PAL[D.t.PZ[maxi(z, 0)]]; for i in a: pal[i] = lerpf(pal.get(i, a[i]), a[i], k) if a[i] is float else (pal.get(i, D.cor(a[i])) as Color).lerp(D.cor(a[i]), k)
func _v3(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b)
var lz_agora := []; var lc_agora := []
func mostra_luzes(t: float, lotes_ok: Callable) -> void:
	var lz := []; var lc := []; var o0 := cam.global_position; vivas.sort_custom(func(a, b): return a[0].distance_to(o0) - a[1] < b[0].distance_to(o0) - b[1])
	for v in vivas.slice(0, 3): lz.append(Vector4(v[0].x, v[0].y, v[0].z, v[1])); lc.append(_v3(v[2]) * v[3])
	vivas.clear(); var l := []; var f := -cam.global_basis.z; var o := cam.global_position
	for q in luzes:
		var dx: float = q[0] - o.x; var dz: float = q[2] - o.z; var d := Vector2(dx, dz).length(); if d > 34 or not lotes_ok.call(q): continue
		var fr := dx * f.x + dz * f.z; l.append([d - (6.0 if fr > 0 else 0.0) - q[3] * 0.5, q, d, fr])
	l.sort_custom(func(a, b): return a[0] < b[0])
	for i in l.size():
		var q: Array = l[i][1]; var fl := 1.0 - float(q[7]) * (0.18 + 0.18 * sin(t * 11 + q[0] * 7) * sin(t * 7.3 + q[2])); var k: float = q[8] * fl * clampf((34 - l[i][2]) / 8, 0, 1) * 1.15; var p := Vector3(q[0], q[1], q[2])
		if lz.size() < 6: lz.append(Vector4(p.x, p.y, p.z, q[3])); lc.append(Vector3(q[4], q[5], q[6]) * k)
		if i < 18 and l[i][3] > 0: figura(p, 1.5 * fl, "brilho", Color(q[4], q[5], q[6]), 0.5); if q[7] == 1: var g := 2.6 if q[8] > 1.45 and q[3] == 9 else 0.85; laco(p + Vector3(0, g * 0.3 - 0.1, 0), g, "chama", t + q[0], 11, Color.WHITE, 1, 0.25)
	while lz.size() < 6: lz.append(Vector4()); lc.append(Vector3())
	for m in [mundo, mat_mao]: m.set_shader_parameter("lz", lz); m.set_shader_parameter("lc", lc)
	lz_agora = lz; lc_agora = lc
func fecha() -> void: # manda tudo do quadro para a placa de vídeo
	coisas.envia(); mao.envia(); _fb.resize(MAXF * 16); figuras.buffer = _fb; figuras.visible_instance_count = _fn; _fb = PackedFloat32Array(); _fn = 0; var sh := _v3(pal.shC) + _v3(clarao)
	for m in [mundo, mat_mao]: m.set_shader_parameter("fogC", _v3(pal.fogC)); m.set_shader_parameter("fogD", pal.fogD); m.next_pass.set_shader_parameter("fogC", _v3(pal.fogC)); m.next_pass.set_shader_parameter("fogD", pal.fogD)
	var claro := 1.0 - 0.52 * breu_lab; sh *= claro
	mundo.set_shader_parameter("sunC", _v3(pal.sunC) * claro); mundo.set_shader_parameter("shC", sh); var b := cam.global_basis; mat_mao.set_shader_parameter("sol", (b.x * -0.2 + b.y * 0.86 + b.z * 0.36).normalized()); mat_mao.set_shader_parameter("sunC", _v3(pal.sunC) * 1.12); mat_mao.set_shader_parameter("shC", Vector3(0.36, 0.28, 0.27) + _v3(clarao))
	for i in ["cTop", "cMid", "cHor", "cHill"]: ceu.set_shader_parameter(i, _v3(pal[i]))
