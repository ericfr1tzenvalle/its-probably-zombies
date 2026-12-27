extends RefCounted
## Fim de partida: XP do passe. Os bônus entram um por um, a barra enche e sobe de nível. O XP fica em Con.n.xp.
const NIVEL := 1000
const MAXIMO := 30
const PREMIOS := { # nível -> [imagem, nome, é premium]; os itens ainda não dá para usar no jogo
	2: [["pistola_jackpot", "Pistola Jackpot", true]], 3: [["pistola_verde", "Pistola Verde", false], ["cartola", "Cartola", true]],
	4: [["traje", "Traje de Crupiê", true]], 5: [["revolver_neon", "Revólver Neon", false], ["fuzil_neon", "Fuzil Neon", true]], 30: [["royal", "Fuzil Royal Flush", true]]}
const OURO := Color("#ffc43d")
const CINZA := Color("#b7a3c4")
const VERDE := Color("#8fe22c")
const CREME := Color("#fff3d6")
const TINTA := Color("#0b060d")
var linhas := [] # [texto, xp]
var antes := 0
var total := 0
var mostra := 0.0 # XP que a barra mostra agora
var alvo := 0
var vistas := 0
var relogio := 0.0
var vida := 0.0
var subiu := 0 # último nível alcançado nesta partida
var festa := 9.0 # segundos desde a subida
var parado := 0.0
var pronto := true
var img := {}
var onda := 0

func comeca(j) -> void:
	var v: int = maxi(0, j.onda - 1); onda = v; linhas.clear()
	if v: linhas.append(["Sobreviveu %d %s" % [v, "onda" if v == 1 else "ondas"], v * 40])
	if j.abates: linhas.append(["%d %s" % [j.abates, "zumbi abatido" if j.abates == 1 else "zumbis abatidos"], j.abates * 2])
	if j.na_testa: linhas.append(["%d %s na cabeça" % [j.na_testa, "tiro" if j.na_testa == 1 else "tiros"], j.na_testa * 4])
	if j.chefes_p: linhas.append(["Chefe derrubado" if j.chefes_p == 1 else "%d chefes derrubados" % j.chefes_p, j.chefes_p * 150])
	if j.onda >= 8: linhas.append(["Marco: chegou à onda 8", 200])
	antes = int(Con.n.get("xp", 0)); total = antes
	for l in linhas: total += l[1]
	if total > antes: Con.soma("xp", total - antes); Con._sujo = 0.01
	mostra = antes; alvo = antes; vistas = 0; relogio = 0.0; vida = 0.0; subiu = 0; festa = 9.0; parado = 0.0; pronto = false

static func nivel(xp: float) -> int: return mini(MAXIMO, 1 + int(xp) / NIVEL)

func passo(dt: float) -> void:
	vida += dt; festa += dt
	if pronto: return
	if parado > 0: parado -= dt; return
	relogio += dt
	if mostra < alvo:
		var n := nivel(mostra); mostra = minf(alvo, mostra + 800 * dt)
		if nivel(mostra) > n: mostra = (nivel(mostra) - 1) * NIVEL; subiu = nivel(mostra); festa = 0.0; parado = 1.3; Som.toca("moedas", 0.9); Som.toca("liga", 0.5, 1.6)
	elif vistas < linhas.size():
		if relogio >= 0.45: alvo += linhas[vistas][1]; vistas += 1; relogio = 0.0; Som.toca("moeda", 0.7, 1.0 + vistas * 0.08)
	elif relogio >= 0.35: pronto = true

func pula() -> void:
	if pronto or vida < 0.6: return # o dedo que ainda atirava não pula sem querer
	if nivel(total) > nivel(mostra): subiu = nivel(total); festa = 0.0; Som.toca("moedas", 0.9)
	vistas = linhas.size(); alvo = total; mostra = total; parado = 0.0; pronto = true

func _arte(n: String) -> Texture2D:
	if not img.has(n): img[n] = load("res://arte/passe/%s.png" % n)
	return img[n]

func pinta(h, c: Control) -> void:
	var j = h.jogo; var e := minf(1.0, minf(h.L / 844.0, h.A / 390.0)); var o := Vector2(roundf((h.L - 844 * e) / 2), roundf((h.A - 390 * e) / 2))
	c.draw_rect(Rect2(0, 0, h.L, h.A), Color(0.09, 0.03, 0.13, 0.9))
	c.draw_set_transform(o, 0, Vector2(e, e))
	h._tx(c, "Partida encerrada", Vector2(24, 8), 36)
	h._tx(c, "Novo recorde de ondas" if h.novo else "Onda %d. Seu recorde: %d" % [j.onda, j.recorde], Vector2(24, 48), 18, OURO if h.novo else CINZA)
	for i in vistas:
		var y := 78.0 + i * 40
		c.draw_rect(Rect2(24, y, 380, 34), Color(1, 1, 1, 0.08))
		h._tx(c, linhas[i][0], Vector2(36, y + 5), 20); h._tx(c, "+%d XP" % linhas[i][1], Vector2(392, y + 4), 22, OURO, 2)
	if linhas.is_empty(): h._tx(c, "Nenhum XP desta vez", Vector2(24, 82), 20, CINZA)
	# prêmios do nível
	if subiu:
		var cresce := 1.0 + maxf(0, 1 - festa / 0.25) * 0.5
		h._tx(c, "Subiu de nível!", Vector2(622, 70 - (cresce - 1) * 20), int(34 * cresce), OURO, 1)
		var p: Array = PREMIOS.get(subiu, [])
		if p.is_empty(): h._tx(c, "Nível %d" % subiu, Vector2(622, 150), 60, CREME, 1)
		for i in p.size():
			var x: float = 622 - p.size() * 81 + i * 162 + 10; var r := Rect2(x, 116 + maxf(0, 1 - (festa - 0.2 - i * 0.15) / 0.2) * 24, 142, 150); var cor: Color = OURO if p[i][2] else VERDE
			if festa < 0.2 + i * 0.15: continue
			c.draw_rect(r.grow(3), cor); c.draw_rect(r, Color("#6a1f8f") if p[i][2] else Color("#3b2b4d"))
			var t := _arte(p[i][0]); var q := t.get_size() * minf(120.0 / t.get_width(), 72.0 / t.get_height()); c.draw_texture_rect(t, Rect2(r.position + Vector2(71, 48) - q / 2, q), false)
			h._tx(c, p[i][1], r.position + Vector2(71, 90), 18 if str(p[i][1]).length() < 16 else 15, CREME, 1)
			c.draw_rect(Rect2(r.position + Vector2(8, 118), Vector2(126, 24)), Color("#140a1e")); h._tx(c, ("Premium" if p[i][2] else "Grátis") + ", em breve", r.position + Vector2(71, 120), 16, cor, 1)
	else:
		c.draw_rect(Rect2(424, 78, 396, 190), Color(1, 1, 1, 0.12), false, 2)
		h._tx(c, "Passe completo" if nivel(mostra) >= MAXIMO else "Próximo: nível %d" % (nivel(mostra) + 1), Vector2(622, 160), 20, CINZA, 1)
	# barra, com a ficha do nível na ponta
	var cheio := nivel(mostra) >= MAXIMO; var dentro := NIVEL if cheio else int(mostra) % NIVEL
	h._tx(c, "%d / %d XP" % [dentro, NIVEL], Vector2(24, 316), 20)
	h._tx(c, "+%d XP nesta partida" % maxi(0, int(mostra) - antes), Vector2(540, 316), 20, VERDE, 2)
	c.draw_rect(Rect2(21, 341, 536, 28), Color("#7a5a14")); c.draw_rect(Rect2(23, 343, 532, 24), TINTA)
	var w := roundf(528.0 * dentro / NIVEL); c.draw_rect(Rect2(25, 345, w, 20), Color("#ffb020")); c.draw_rect(Rect2(25, 345, w, 7), Color("#ffe27a")); c.draw_rect(Rect2(25, 359, w, 6), Color("#e07a10"))
	var centro := Vector2(562, 355); var rf := 25.0 * (1.0 + maxf(0, 1 - festa / 0.5) * 0.5); var giro := maxf(0, 1 - festa / 0.5) * TAU
	c.draw_circle(centro, rf + 3, TINTA); c.draw_circle(centro, rf, Color("#e8a012") if subiu else Color("#d9314f"))
	for i in 8: c.draw_arc(centro, rf - 4, giro + i * TAU / 8, giro + i * TAU / 8 + 0.3, 4, CREME, 8)
	c.draw_circle(centro, rf * 0.66, Color("#241233")); h._tx(c, str(nivel(mostra)), centro - Vector2(0, 13), 24, CREME, 1)
	# fichas voando e clarão na subida
	if festa < 1.4:
		for i in 22:
			var a := -PI * (0.1 + 0.8 * fmod(i * 0.618, 1.0)); var v := 260.0 + fmod(i * 97.0, 260.0); var p2 := centro + Vector2(cos(a) * v * 1.4, sin(a) * v) * festa + Vector2(0, 260 * festa * festa)
			var cor: Color = [Color("#d9314f"), Color("#e8a012"), Color("#2fb34a"), Color("#3a78e0")][i % 4]; c.draw_circle(p2, 6 + i % 4, Color(cor, 1 - festa / 1.4)); c.draw_circle(p2, 3, Color(CREME, 1 - festa / 1.4))
		if festa < 0.45: c.draw_rect(Rect2(-o / e, Vector2(h.L, h.A) / e), Color(1, 0.91, 0.66, 0.7 * (1 - festa / 0.45)))
	# botões
	if pronto:
		if j.rede.convidado and j.rede.fase == "ligado": h._tx(c, "Esperando o anfitrião", Vector2(738, 326), 20, CREME, 1)
		else: h._botao(c, "denovo", Rect2(656, 330, 164, 46), "Jogar de novo", 24, true, -1)
		c.draw_rect(Rect2(656, 278, 164, 42), OURO, false, 2); h.bot.menu = Rect2(656, 278, 164, 42); h._tx(c, "Menu", Vector2(738, 285), 24, OURO, 1)
	else: h._tx(c, "Toque para pular", Vector2(738, 346), 18, CINZA, 1)
	c.draw_set_transform(Vector2.ZERO)
	for n in h.bot: h.bot[n] = Rect2(o + h.bot[n].position * e, h.bot[n].size * e)
