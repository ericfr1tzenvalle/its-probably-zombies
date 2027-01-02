extends RefCounted
## Avisos que se mexem no HUD: dinheiro rolando, evento da onda no canto, parceiro caído e o que ele está fazendo.
const OURO := Color("#ffc21f")
const VERM := Color("#ff5a3c")
const AZUL := Color("#7fc6d8")
var h # o HUD
var mostra := 500.0 # o número que aparece no canto, rolando até o dinheiro de verdade
var de_ := 500.0 # de onde ele começou a rolar
var rola_t := 9.0
const ROLA := 0.75
var rolo: Control # janelinha que corta os algarismos
var ganho := 0
var ganho_t := 0.0
var gasto := 0
var gasto_t := 0.0
var antes := 500
var ev_nome := ""
var ev_t := 0.0
var caiu_t := -1.0 # há quanto tempo o parceiro está no chão
var feitos := [] # o que o parceiro fez: [texto, tempo, cor]

func zera() -> void: mostra = h.jogo.grana; de_ = mostra; rola_t = 9.0; antes = h.jogo.grana; ganho_t = 0.0; gasto_t = 0.0; ev_nome = ""; caiu_t = -1.0; feitos.clear()
func dinheiro(v: int) -> void: ganho = (ganho if ganho_t > 0 else 0) + v; ganho_t = 1.5; antes += v; _gira()
func _gira() -> void: de_ = mostra; rola_t = 0.0
func monta() -> void:
	rolo = Control.new(); rolo.clip_contents = true; rolo.mouse_filter = Control.MOUSE_FILTER_IGNORE; rolo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; rolo.position = Vector2(32, 8); h.add_child(rolo); rolo.draw.connect(_algarismos)
func _casas() -> int: return maxi(1, str(int(maxf(mostra, h.jogo.grana if rola_t < ROLA and h.jogo.grana < mostra else mostra))).length())
func _largura() -> float: var n := _casas(); return h._larg("$", 21) + n * (h._larg("0", 21) + 1) + (h._larg(".", 21) + 1 if n > 3 else 0.0)
func _algarismos() -> void: # cada casa gira como um rolo; a de cima só vira quando a de baixo passa do 9
	var n := _casas(); var lg: float = h._larg("0", 21) + 1; var cor := OURO.lerp(Color.WHITE, 0.45 * (1.0 - clampf(rola_t / ROLA, 0, 1))); var x: float = 4 + h._larg("$", 21); h._tx(rolo, "$", Vector2(4, 3), 21, cor)
	for p in range(n - 1, -1, -1):
		var v := mostra / pow(10, p); var f := fmod(v, 1.0)
		if p > 0: f = maxf(0.0, f * 10 - 9) if p == 1 else maxf(0.0, f * pow(10, p) - pow(10, p) + 1)
		var a := int(v) % 10; var y := roundf(f * 24)
		h._tx(rolo, str(a), Vector2(x + lg / 2, 3 - y), 21, cor, 1)
		if y > 0: h._tx(rolo, str((a + 1) % 10), Vector2(x + lg / 2, 27 - y), 21, cor, 1)
		x += lg
		if p == 3: h._tx(rolo, ".", Vector2(x, 3), 21, cor); x += h._larg(".", 21) + 1
func fez(t: String, cor := AZUL) -> void: feitos.append([t, 3.2, cor]); if feitos.size() > 3: feitos.pop_front()
func parceiro_caiu() -> void: caiu_t = 0.0; Som.toca("caiu", 1.0); Input.vibrate_handheld(160)

func passo(dt: float) -> void:
	var j = h.jogo
	if j.grana < antes: gasto = (gasto if gasto_t > 0 else 0) + antes - j.grana; gasto_t = 1.3; ganho_t = 0.0; _gira()
	antes = j.grana
	rola_t += dt; mostra = float(j.grana) if rola_t >= ROLA else lerpf(de_, j.grana, 1.0 - pow(1.0 - rola_t / ROLA, 3))
	ganho_t = maxf(0.0, ganho_t - dt); gasto_t = maxf(0.0, gasto_t - dt)
	for f in feitos: f[1] -= dt
	feitos = feitos.filter(func(f): return f[1] > 0)
	var n: String = evento()[0]
	if n != ev_nome: ev_nome = n; ev_t = 0.0
	else: ev_t += dt
	var r = j.rede
	if not r.ativo or not r.r_caido or r.r_fora:
		if caiu_t > 0 and r.ativo and not r.r_fora and not r.acabou: Som.toca("voltou", 0.8)
		caiu_t = -1.0
	elif caiu_t < 0: parceiro_caiu()
	else: caiu_t += dt
func evento() -> Array: # o que vale nesta onda: nome e explicação
	var j = h.jogo
	if j.onda <= 0 or j.espera > 0: return ["", "", 0]
	if j.evento >= 0: return j.EV[j.evento] + [j.evento]
	var e: String = j.ONDAS.especial(j.onda)
	return [j.ONDAS.ESPECIAL[e][0], j.ONDAS.ESPECIAL[e][1], e] if e != "" else ["", "", 0]

func pinta(c: Control) -> void:
	var j = h.jogo
	# dinheiro na borda esquerda, no meio da altura; desce se a missão ou o parceiro ocuparem o lugar
	var gy := maxf(roundf(h.A / 2) - 13.0, h.tarefa_fim + 8)
	if j.rede.ativo: gy = maxf(gy, maxf(92.0, h.tarefa_fim + 6) + 42 + feitos.size() * 17)
	rolo.position.y = gy - 2
	# dinheiro: os algarismos rolam até o valor novo
	var gm := 18.0 * (maxf(0.25, absf(cos(rola_t * 13.0))) if rola_t < ROLA else 1.0); c.draw_texture_rect(h.img.moeda, Rect2(21 - gm / 2, gy, gm, 18), false)
	var w := _largura(); rolo.size = Vector2(w + 10, 26); rolo.queue_redraw()
	if ganho_t > 0 and ganho > 0: h._tx(c, "+$%d" % ganho, Vector2(44 + w, gy + 2 - 3.0 * clampf((ganho_t - 1.35) / 0.15, 0, 1)), 18, Color(h.VERDE, clampf(ganho_t * 3, 0, 1)) if ganho_t > 0.33 else h.VERDE)
	elif gasto_t > 0: h._tx(c, "-$%d" % gasto, Vector2(44 + w, gy + 2), 18, VERM)
	if ev_nome != "": _ficha(c)
## O evento é uma ficha de cassino ao lado da pausa: cada um tem cor e desenho. Cai girando, explica por 5 s e fica só com o nome.
func _ficha(c: Control) -> void:
	var v: Array = VISUAL[evento()[2]]; var cor := Color(v[0]); var cai := clampf(ev_t / 0.55, 0, 1); var quica := 1.0 - pow(1.0 - cai, 3)
	var o := Vector2(h.L - 72, lerpf(-26, 24, quica)); var gira := absf(cos(ev_t * 17.0)) if cai < 1 else 1.0; var R := 19.0
	c.draw_set_transform(o, 0, Vector2(maxf(gira, 0.12), 1))
	c.draw_circle(Vector2(0, 2), R + 2, h.TINTA); c.draw_circle(Vector2.ZERO, R + 1, h.TINTA); c.draw_circle(Vector2.ZERO, R - 1, cor)
	for i in 6: # os gomos claros da borda andam devagar
		var a := i * TAU / 6 + ev_t * 0.35; c.draw_arc(Vector2.ZERO, R - 3, a, a + 0.42, 4, h.CREME, 4)
	c.draw_circle(Vector2.ZERO, R - 6, h.TINTA)
	var d: Array = v[1]
	for y in 11: for x in 11: if d[y][x] == "#": c.draw_rect(Rect2(x * 2 - 11, y * 2 - 11, 2, 2), cor.lerp(Color.WHITE, 0.25))
	c.draw_set_transform(Vector2.ZERO)
	if cai < 1: return
	var al := clampf((ev_t - 0.55) * 5, 0, 1); var fim := clampf((ev_t - 4.7) * 3, 0, 1); var x: float = h.L - 98 + (1 - al) * 14
	h._tx(c, ev_nome, Vector2(x, lerpf(7, 15, fim)), 18, Color(cor.lerp(Color.WHITE, 0.15), al) if al < 1 else cor.lerp(Color.WHITE, 0.15), 2)
	if fim < 1: h._tx(c, evento()[1], Vector2(x, 27), 13, Color(h.CREME, al * (1 - fim)), 2)
const _PATA := ["..##...##..", "..##...##..", "##.#...#.##", "##.......##", "...#####...", "..#######..", ".#########.", ".#########.", "..###.###..", "...........", "..........."]
const VISUAL := { # cor e desenho 11x11
	0: ["#ffc21f", ["....###....", "...#####...", "....###....", "...........", ".###...###.", "#####.#####", ".###...###.", "...........", "....###....", "...#####...", "....###...."]],
	1: ["#9fb4ff", ["....####...", "..####.....", ".####......", ".###.....#.", "####.......", "####.......", "####.......", ".###.....#.", ".####......", "..####.....", "....####..."]],
	2: ["#b6e34b", [".#########.", "###########", "###########", "#...###...#", "#...###...#", "#...###...#", "#####.#####", ".#########.", "..#.#.#.#..", "..#.#.#.#..", "..........."]],
	3: ["#ff8f3d", ["....###....", "....###....", "...#####...", "...#####...", ".##.....##.", ".##.....##.", "####...####", "####...####", "...........", "###########", "..........."]],
	4: ["#ff4a4a", [".....#.....", ".....#.....", "....###....", "....###....", "...#####...", "..#######..", "..#######..", ".####.####.", ".###..####.", "..#######..", "...#####..."]],
	5: ["#ffd75a", [".....#.....", "....###....", "...#####...", "...#####...", "...#####...", "...........", "...#####...", "...#####...", "...#####...", "...#####...", "..#######.."]],
	6: ["#d58cff", ["...........", "...........", "##.......##", "####...####", "#####.#####", "###########", "#####.#####", "####...####", "##.......##", "...........", "..........."]],
	7: ["#ff5fa8", ["##.......##", "####...####", "##.......##", "..#.....#..", "..#.....#..", "....###....", "....###....", "#...###...#", "##.......##", ".#########.", "..#######.."]],
	8: ["#e0a868", _PATA],
	9: ["#7fe8ff", [".....#.....", "..#..#..#..", "...#.#.#...", "....###....", "###########", "....###....", "...#.#.#...", "..#..#..#..", ".....#.....", "...........", "..........."]],
	10: ["#ff7a1f", ["#....#....#", ".#...#...#.", "..#.###.#..", "...#####...", "..#######..", "###########", "..#######..", "...#####...", "..#.###.#..", ".#...#...#.", "#....#....#"]],
	11: ["#ff6a4a", ["........##.", ".......#..#", "......#....", "...#####...", "..#######..", ".##.######.", ".#.#######.", ".#########.", ".#########.", "..#######..", "...#####..."]],
	12: ["#8fe02c", ["...........", "...........", ".###...###.", "#####.#####", "##..###..##", "##...#...##", "##..###..##", "#####.#####", ".###...###.", "...........", "..........."]],
	13: ["#ff5a3c", [".....#.....", "...#####...", "..#..#..#..", ".#...#...#.", ".#.......#.", "####.#.####", ".#.......#.", ".#...#...#.", "..#..#..#..", "...#####...", ".....#....."]],
	14: ["#c98cff", [".....#.....", "....###....", "...#####...", "..#######..", ".#########.", "....###....", "....###....", "....###....", "...........", "....###....", "....###...."]],
	15: ["#ffe14a", ["###########", "#.........#", "#.##...##.#", "#.##...##.#", "#....#....#", "#...###...#", "#....#....#", "#.##...##.#", "#.##...##.#", "#.........#", "###########"]],
	16: ["#5fe6c8", ["...........", "...#####...", "..#.....#..", ".#..###..#.", "#..#####..#", "#..#####..#", "#..#####..#", ".#..###..#.", "..#.....#..", "...#####...", "..........."]],
	"matilha": ["#e0a868", _PATA],
	"blecaute": ["#8d7bff", ["......###..", ".....###...", "....###....", "...###.....", "..#######..", ".....###...", "....###....", "...###.....", "..###......", "..#........", "..........."]],
	"pesados": ["#b9c0cc", ["....###....", "...#...#...", "...#...#...", "..#######..", ".#########.", ".#########.", "###########", "###########", "###########", "###########", "..........."]]}
func parceiro(c: Control) -> void:
	var j = h.jogo; var r = j.rede; var y := maxf(92.0, h.tarefa_fim + 6); var caido: bool = r.r_caido and not r.r_fora; var pisca := caido and fmod(j.T, 0.7) < 0.35
	var cor := VERM if caido or r.r_fora else AZUL; var resta: float = clampf(r.r_resta / maxf(r.r_total, 1.0), 0, 1) if caido else 0.0 if r.r_fora else clampf(r.r_hp, 0, 1)
	if caido and caiu_t < 2.6: _queda(c, y, resta)
	else:
		if caido: c.draw_rect(Rect2(6, y - 3, 112, 39), Color(0.35, 0.02, 0.05, 0.75 if pisca else 0.45))
		var wp: float = h._tx(c, "Parceiro caiu" if caido else "Parceiro fora" if r.r_fora else "Parceiro", Vector2(12, y), 17, cor)
		if r.voz_par > 0: h._mic(c, Vector2(20 + wp, y - 1), "fala" if r.voz_par == 2 else "par")
		c.draw_rect(Rect2(12, y + 20, 98, 10), h.TINTA); c.draw_rect(Rect2(14, y + 22, 94 * resta, 6), VERM if caido else h.VERDE)
	for i in feitos.size(): h._tx(c, feitos[i][0], Vector2(12, y + 36 + i * 17), 14, Color(feitos[i][2], clampf(feitos[i][1] * 2, 0, 1)))
	if r.r_fora: return
	var alvo: Vector3 = r.R + Vector3(0, 1.1 if caido else 2.15, 0); var cam: Camera3D = j.des.cam; var u := cam.unproject_position(alvo) / Vector2(j.vp.size) * Vector2(h.L, h.A); var atras := cam.is_position_behind(alvo); var borda := 0
	if atras or u.x < 90 or u.x > h.L - 90: borda = -1 if (cam.global_transform.affine_inverse() * alvo).x < 0 else 1; u.x = 90.0 if borda < 0 else h.L - 90; u.y = h.A / 2 - 5
	u.y = clampf(u.y, 80, h.A - 90); var m := roundi(j.P.distance_to(r.R))
	if not caido:
		var wt: float = h._tx(c, r.r_faz if r.r_faz_t > 0 else "Parceiro %dm" % m, u - Vector2(0, 18), 17, cor, 1)
		if r.voz_par == 2: h._mic(c, u + Vector2(wt / 2 + 8, -19), "fala")
		return
	# caído: uma cruz pequena em cima dele; fora da tela, só uma seta na borda
	var b := u - Vector2(0, 10); var al := 0.75 + 0.25 * absf(sin(j.T * 3.0))
	if borda:
		var px: float = 16.0 if borda < 0 else h.L - 16
		for q in [[9, h.TINTA], [5, h.CREME]]: c.draw_colored_polygon(PackedVector2Array([Vector2(px + borda * q[0], b.y), Vector2(px - borda * q[0] * 0.6, b.y - q[0]), Vector2(px - borda * q[0] * 0.6, b.y + q[0])]), Color(q[1], al))
		return
	for q in [[2, h.TINTA], [0, VERM]]: c.draw_rect(Rect2(b - Vector2(1, 4), Vector2(3, 9)).grow(q[0]), Color(q[1], al)); c.draw_rect(Rect2(b - Vector2(4, 1), Vector2(9, 3)).grow(q[0]), Color(q[1], al))
	if r.levantando > 0.0: var f := clampf(r.levantando / 3.0, 0, 1); c.draw_rect(Rect2(u.x - 24, u.y, 48, 6), h.TINTA); c.draw_rect(Rect2(u.x - 23, u.y + 1, 46 * f, 4), h.VERDE)
	else: h._tx(c, "%dm" % m, Vector2(u.x, u.y - 1), 13, Color(h.CREME, 0.85), 1)
## A queda acontece na barra dele, sem mudar de tamanho: pisca em branco, treme, o coração racha e a barra vira a contagem.
func _queda(c: Control, y: float, resta: float) -> void:
	var t := caiu_t; var bate := 1.0 - clampf(t / 0.5, 0, 1); var tr := Vector2(roundf(sin(t * 88) * 5 * bate), roundf(cos(t * 71) * 3 * bate)); var r := Rect2(Vector2(6, y - 3) + tr, Vector2(112, 39))
	for i in 3: # ondas que saem do painel
		var q := (t - 0.1 - i * 0.55) / 0.5
		if q > 0 and q < 1: c.draw_rect(r.grow(roundf(q * 9)), Color(VERM, (1 - q) * 0.8), false, 2)
	c.draw_rect(r, Color.WHITE if t < 0.1 else Color("#6e0f1c").lerp(Color("#a81c2b"), 0.5 + 0.5 * sin(t * 11)))
	if t < 0.1: return
	var im: Texture2D = h.img.coracao; var ab := roundf(clampf((t - 0.22) / 0.16, 0, 1) * 2.0); var some := 1.0 - smoothstep(2.2, 2.5, t); var p := r.position + Vector2(6, 5); var d := 20.0 * some # coração rachando; no fim o texto toma o lugar dele
	c.draw_texture_rect_region(im, Rect2(p - Vector2(ab, 0), Vector2(6, 11)), Rect2(0, 0, 6, 11), Color(1, 1, 1, some)); c.draw_texture_rect_region(im, Rect2(p + Vector2(6 + ab, ab), Vector2(5, 11)), Rect2(6, 0, 5, 11), Color(1, 1, 1, some))
	h._tx(c, "Caiu!" if t < 2.35 else "Parceiro caiu", r.position + Vector2(6 + d, 3), 17, h.CREME)
	c.draw_rect(Rect2(r.position + Vector2(6, 23), Vector2(98, 10)), h.TINTA); c.draw_rect(Rect2(r.position + Vector2(8, 25), Vector2(94 * resta * clampf((t - 0.3) / 0.35, 0, 1), 6)), VERM)
