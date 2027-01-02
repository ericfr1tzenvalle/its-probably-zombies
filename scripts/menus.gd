extends RefCounted
## Menus em pixel (Pausa, Opções, Conquistas), no mesmo desenho do HUD. Base de 844x390, centrada.
const K := Color("#0b060d")
const IN := Color("#241a2a")
const ME := Color("#4a3c52")
const V := Color("#8fe02c")
const VE := Color("#4f8a1c")
const VL := Color("#c8f77a")
const CR := Color("#fff3d6")
const OU := Color("#ffc21f")
const VM := Color("#e0442e")
const CZ := Color("#b9a9bd")
const ESC := Color("#120c16")
const IC := {
	"cav": [".#####.", "#######", "#..#..#", "#..#..#", "###.###", ".#####.", ".#.#.#."],
	"mira": ["...##...", "...##...", "........", "##.##.##", "##.##.##", "........", "...##...", "...##..."],
	"cor": [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."],
	"raio": ["...###..", "..###...", ".###....", "#######.", "..####..", ".###....", "##......", "#......."],
	"bota": [".###...", ".###...", ".###...", ".#####.", ".######", ".######", "#######"],
	"bala": [".#.", "###", "###", "###", "###", "###", "###"],
	"sete": ["########", "########", "#...###.", "...###..", "..###...", ".###....", ".###....", ".###...."],
	"chave": ["..####..", ".##..##.", ".#....#.", "########", "###..###", "###..###", "########", "########"],
	"elm": ["..###..", ".#####.", "#######", "#######", "##.#.##", "##...##"],
	"mao": [".#.#.#.", ".#.#.#.", ".#####.", "######.", "######.", ".####..", ".####.."],
	"olho": ["..###..", ".#####.", "##...##", "#..#..#", "##...##", ".#####.", "..###.."],
	"moeda": ["..###..", ".#...#.", "#..#..#", "#..#..#", "#..#..#", ".#...#.", "..###.."],
	"dado": ["..####...", "..####.#.", "...##...#", "..####..#", ".######.#", ".##..##..", ".######..", ".##..##..", ".######..", "..####..."],
	"dedo": ["..##....", "..##....", "..##....", "..#####.", ".#######", "########", ".#######", "..#####."],
	"vel": ["##..##..", ".##..##.", "..##..##", "...##..#", "..##..##", ".##..##.", "##..##..", "........"],
	"num": [".##..##.", "#..##..#", "...#...#", "..#..##.", ".#.....#", "#...#..#", "####.##.", "........"],
	"som": ["...#....", "..##..#.", "####.#.#", "####..##", "####..##", "####.#.#", "..##..#.", "...#...."],
	"tela": ["###..###", "#......#", "#......#", "........", "........", "#......#", "#......#", "###..###"],
	"nota": ["..######", "..######", "..#....#", "..#....#", "..#....#", "###..###", "###..###", "........"],
	"fx": ["...##...", ".#.##.#.", "..####..", "########", "########", "..####..", ".#.##.#.", "...##..."]}
# ícone pedido pelas conquistas -> desenho daqui
const DE := {"caveira": "cav", "b_atirar": "mira", "coracao": "cor", "vantagem3": "raio", "vantagem2": "bota", "vantagem0": "elm", "bala": "bala", "moeda": "moeda", "b_granada": "dado"}
const LINHAS := 5

var h # o HUD
var c: Control
var o := Vector2.ZERO # canto da base de 844 dentro da tela
var esc := 1.0
var base := Vector2.ZERO

func _r(x: float, y: float, w: float, a: float, cor: Color) -> void: c.draw_rect(Rect2(o + Vector2(x, y), Vector2(w, a)), cor)
func _corpo(r: Rect2, cor: Color, corte: int, e := 0) -> void: # cantos em degrau
	var alt := int(r.size.y / 2); var larg := int(r.size.x / 2)
	for y in range(e, alt - e):
		var k := maxi(0, corte - mini(y - e, alt - e - 1 - y))
		_r(r.position.x + (e + k) * 2, r.position.y + y * 2, (larg - 2 * e - 2 * k) * 2, 2, cor)
func _placa(r: Rect2, fundo := IN, sombra := V, corte := 3) -> void:
	_corpo(Rect2(r.position + Vector2(2, 4), r.size), sombra, corte); _corpo(r, K, corte); _corpo(r, fundo, corte, 1)
func _ic(n: String, p: Vector2, cor := V, u := 2) -> void:
	var l: Array = IC[n]
	for y in l.size():
		for x in l[y].length():
			if l[y][x] == "#": _r(p.x + x * u, p.y + y * u, u, u, cor)
func _larg(s: String, t: int) -> float: return h.fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x
func _t(s: String, x: float, y: float, t: int, cor := CR, al := 0) -> void: # y é o topo; al: 0 esquerda, 1 centro, 2 direita
	c.draw_string(h.fonte, o + Vector2(roundf(x - _larg(s, t) * al * 0.5), y + t * 0.78), s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, cor)
func _area(n: String, r: Rect2) -> void: h.bot[n] = Rect2(o + r.position, r.size)
func _bot(n: String, r: Rect2, s: String, t := 22, fundo := IN, sombra := V, letra := CR) -> void:
	_placa(r, fundo, sombra); _t(s, r.position.x + r.size.x / 2, r.position.y + (r.size.y - t) / 2, t, letra, 1); _area(n, r)
func _sep(x: float, y: float, w: float) -> void: _r(x, y, w, 2, Color("#3a2e42"))

func pinta(hud, ctl: Control) -> void:
	h = hud; c = ctl; var j = h.jogo; _cabe()
	var pausado: bool = j.estado == "pausa"
	var abas := [["pausa", "Pausa", 96], ["opcoes", "Opções", 108], ["conquistas", "Conquistas", 142]]
	if not pausado: abas.pop_front()
	var x := 36.0
	for a in abas:
		var on: bool = h.aba == a[0]
		_bot("aba_" + a[0], Rect2(x, 18, a[2], 38), a[1], 23, V if on else IN, VE if on else ESC, K if on else CR); x += a[2] + 8
	_bot("continua" if pausado else "voltar", Rect2(676, 18, 132, 38), "Continuar" if pausado else "Voltar", 23, CR, V, K)
	match h.aba:
		"pausa": _pausa(j)
		"opcoes": _opcoes(j)
		"conquistas": _conquistas(x)
	if h.dica: _dica()
	elif h.aba == "pausa" and j.rede.ativo: _mic(Rect2(352, 338, 456, 36), j.rede)
	_solta()

func junto(hud, ctl: Control) -> void: # sala para jogar em dupla
	h = hud; c = ctl; var rede = h.jogo.rede; _cabe(); _sala(rede); _solta()

func _cabe() -> void: # em tela mais estreita que 844x390 o menu encolhe inteiro e fica no meio
	c.draw_rect(Rect2(0, 0, h.L, h.A), Color(0.03, 0.02, 0.045, 0.9))
	esc = minf(1.0, h.L / 844.0); base = Vector2(roundf((h.L - 844 * esc) / 2.0), roundf((h.A - 390 * esc) / 2.0)); o = Vector2.ZERO
	c.draw_set_transform(base, 0, Vector2(esc, esc))
func _solta() -> void: # devolve a escala e leva as áreas de toque junto
	c.draw_set_transform(Vector2.ZERO)
	for n in h.bot: h.bot[n] = Rect2(base + h.bot[n].position * esc, h.bot[n].size * esc)

func _sala(rede) -> void:
	_t("Jogar junto", 36, 22, 36); _bot("sair", Rect2(676, 18, 132, 38), "Voltar", 23, CR, V, K)
	_placa(Rect2(202, 78, 440, 296), IN, ESC)
	match rede.fase:
		"menu":
			_t("Dois jogadores, cada um no seu aparelho", 422, 102, 22, CZ, 1)
			_bot("criar", Rect2(262, 150, 320, 62), "Criar sala", 34, V, VE, K); _bot("entrar", Rect2(262, 236, 320, 62), "Entrar numa sala", 30)
			_t("Quem cria passa o código de 4 números", 422, 334, 18, CZ, 1)
		"digita":
			for i in 4:
				_placa(Rect2(256 + i * 52, 92, 44, 44), ESC, K, 2); if i < rede.codigo.length(): _t(rede.codigo[i], 278 + i * 52, 98, 36, OU, 1)
			_bot("apaga", Rect2(478, 94, 66, 40), "Apagar", 18); _bot("conecta", Rect2(552, 94, 74, 40), "Entrar", 22, V if rede.codigo.length() == 4 else ME, VE, K)
			for n in 10: _bot("tec_%d" % n, Rect2(238 + (n % 5) * 76, 164 + (n / 5) * 86, 64, 68), str(n), 40)
		"esperando":
			if rede.anfitriao:
				_t("Código da sala", 422, 100, 22, CZ, 1); _t(rede.codigo, 422, 130, 120, OU, 1); _t("Passe para o seu parceiro", 422, 268, 24, CR, 1)
				_t("Esperando ele entrar" + ".".repeat(1 + int(h.jogo.T * 2) % 3), 422, 312, 20, CZ, 1)
			else: _t("Entrando na sala " + rede.codigo + ".".repeat(1 + int(h.jogo.T * 2) % 3), 422, 200, 28, CR, 1)
		"ligado":
			if rede.anfitriao: _t("Parceiro na sala", 422, 104, 36, V, 1); _bot("comecar", Rect2(292, 166, 260, 66), "Começar", 40, V, VE, K)
			else: _t("Você está na sala", 422, 120, 36, V, 1); _t("Esperando o anfitrião começar", 422, 182, 22, CZ, 1)
			_mic(Rect2(272, 268, 300, 44), rede)
			if rede.voz_mic != "nuvem": _t(("Libere nos ajustes do navegador" if rede.voz_mic == "negado" else "Perto se ouve alto, longe se ouve baixo") if rede.voz_par == 0 else "Parceiro falando" if rede.voz_par == 2 else "Microfone do parceiro ligado", 422, 332, 18, V if rede.voz_par == 2 else CZ, 1)
		"erro": _t("Não deu certo", 422, 120, 34, VM, 1); _t(rede.erro, 422, 180, 20, CR, 1); _bot("junto", Rect2(322, 250, 200, 52), "Tentar de novo", 26)

func _mic(r: Rect2, rede) -> void: # botão do microfone, ou o aviso de que esta ligação não tem voz
	if rede.voz_mic == "nuvem": _t("Sem voz nesta conexão", r.get_center().x, r.position.y + 10, 18, CZ, 1); return
	var s: String = {"off": "Ligar microfone", "pedindo": "Permita o microfone", "on": "Microfone ligado", "negado": "Microfone negado"}.get(rede.voz_mic, "Microfone não abriu")
	_placa(r, IN, V if rede.voz_mic == "on" else ESC); _area("mic", r); var x := r.get_center().x - _larg(s, 22) / 2
	_t(s, x + 14, r.position.y + (r.size.y - 22) / 2, 22); h._mic(c, o + Vector2(x - 14, r.get_center().y - 8), rede.voz_mic)

func _pausa(j) -> void:
	_placa(Rect2(36, 78, 300, 296), IN, ESC); _t("Esta partida", 50, 90, 19, OU)
	var y := 120.0
	for q in [["Onda", str(j.onda), CR], ["Abates", str(j.abates), CR], ["Na testa", str(j.na_testa), V], ["Dinheiro", "$" + h._milhar(j.grana), OU]]:
		_t(q[0], 50, y, 22, CZ); _t(q[1], 322, y - 2, 25, q[2], 2); y += 34
	_sep(50, 264, 272); _t("Vantagens", 50, 280, 19, CZ)
	for i in 4: c.draw_texture_rect(h.img["icone%d_%s" % [i, "on" if j.vant[i] else "off"]], Rect2(50 + i * 50, 302, 42, 42), false)
	_placa(Rect2(352, 78, 456, 190), IN, ESC); _t("Suas armas", 366, 90, 19, OU)
	for i in j.armas.size():
		var a = j.armas[(j.ai + i) % j.armas.size()]
		var info: String = D.t.RAR[a.rar] + (", " + D.t.ELS[a.el].n.to_lower() if a.el != "" else "") + (", turbinada nível %d" % a.pap if a.pap else "")
		var balas := "%d balas, %d guardadas" % [a.bala, a.res]
		if i == 0:
			_t(a.nome, 366, 118, 30); _t(info, 366, 152, 18, Color(D.t.ELS[a.el].s) if a.el != "" else Color(D.t.RCS[a.rar])); _t(balas, 366, 174, 18, CZ)
		else:
			_sep(366, 204, 428); _t(a.nome, 366, 214, 24); _t(info + ". " + balas, 366, 242, 18, CZ)
	_bot("cheia", Rect2(352, 284, 220, 44), "Tela cheia"); _bot("menu", Rect2(588, 284, 220, 44), "Sair da partida", 22, IN, VM)

func _dica() -> void: # iPhone não deixa o jogo ligar a tela cheia: ensina o caminho
	h.bot.clear(); _r(-base.x, -base.y, h.L / esc, h.A / esc, Color(0.03, 0.02, 0.045, 0.94)); _placa(Rect2(182, 60, 480, 280), IN, ESC)
	_t("Tela cheia no iPhone", 422, 80, 32, V, 1)
	var p := ["1. Toque em Compartilhar no Safari", "2. Escolha Adicionar à Tela de Início", "3. Abra o jogo pelo ícone novo"]
	for i in 3: _t(p[i], 212, 136 + i * 34, 23)
	_t("O recorde e as conquistas vão junto", 422, 244, 18, CZ, 1)
	_bot("entendi", Rect2(322, 276, 200, 46), "Entendi", 26, V, VE, K)

func _chave(n: String, x: float, y: float, on: bool) -> void:
	_corpo(Rect2(x, y, 56, 28), K, 1); _corpo(Rect2(x, y, 56, 28), V if on else ME, 1, 1); _r(x + 4, y + 20, 48, 4, VE if on else Color("#33283a"))
	var px := x + (30 if on else 4); _r(px - 2, y + 2, 24, 24, K); _r(px, y + 4, 20, 18, CR); _r(px, y + 22, 20, 2, Color("#c9b99a")); _area(n, Rect2(x - 8, y - 10, 72, 48))
func _passos(n: String, ops: Array, at: int, x: float, y: float) -> void:
	for i in ops.size():
		var r := Rect2(x + i * 58, y, 54, 28)
		_placa(r, V if i == at else Color("#33283a"), VE if i == at else ESC, 2); _t(ops[i], r.position.x + 27, y + 5, 18, K if i == at else CZ, 1); _area("%s_%d" % [n, i], r.grow_individual(2, 10, 2, 10))
func _blocos(n: String, val: int, x: float, y: float) -> void: # 8 degraus; val de 0 a 8
	for i in 8:
		var alt := (6 + i) * 2; var bx := x + i * 16; var by := y + 28 - alt
		_r(bx, by - 2, 14, alt + 2, K); _r(bx + 2, by, 10, alt - 2, V if i < val else ME)
		if i < val: _r(bx + 2, by, 10, 2, VL)
		_area("%s_%d" % [n, i], Rect2(bx - 1, y - 12, 16, 52))
func _grupo(x: float, tit: String, linhas: Array) -> void:
	_placa(Rect2(x, 78, 378, 302), IN, ESC); _t(tit, x + 14, 90, 19, OU)
	for i in linhas.size():
		var y := 112.0 + i * 52 if linhas.size() < 6 else 107.0 + i * 44 if linhas.size() < 7 else 103.0 + i * 37; var l: Array = linhas[i]
		if i: _sep(x + 14, y, 350)
		_ic(l[0], Vector2(x + 14, y + 16)); _t(l[1], x + 44, y + 13, 21)
		match l[2]:
			"botao": _bot(l[3], Rect2(x + 232, y + 8, 132, 32), l[4], 20, V, VE, K)
			"chave": _chave(l[3], x + 308, y + 10, l[4])
			"passos": _passos(l[3], l[5], l[4], x + 364 - l[5].size() * 58 + 4, y + 10)
			"blocos": _blocos(l[3], l[4], x + 364 - 128, y + 8)

func _opcoes(j) -> void:
	_grupo(36, "Controle", [["dedo", "Tiro automático", "chave", "auto", j.auto], ["mira", "Ajuda de mira", "passos", "ajuda", j.ajuda, ["Sem", "Leve", "Forte"]], ["vel", "Velocidade da mira", "blocos", "sens", h.sens + 1], ["num", "Números de dano", "chave", "num", j.numeros_on], ["olho", "Luz na mão e nos itens", "chave", "luzes", j.luzes_on], ["tela", "Tela cheia", "botao", "cheia", "Já está" if h.ja_cheia else "Ativar" if h.tela_cheia_ok else "Como fazer"], ["raio", "Contador de FPS", "chave", "fps", h.fps_on]])
	_grupo(430, "Som e imagem", [["som", "Efeitos sonoros", "blocos", "vfx", Som.vol_fx], ["nota", "Música", "blocos", "vmus", Som.vol_mus], ["fx", "Efeitos visuais", "passos", "efeitos", j.amb.nivel, ["Leve", "Médio", "Todos"]], ["raio", "Tremer a tela", "chave", "tremor", j.tremor_on], ["olho", "Campo de visão (FOV)", "blocos", "fov", h.fov + 1], ["mira", "Visual da arma", "passos", "arma", h.visual_arma, ["Padrão", "Nítida", "Forte"]]] + ([["olho", "Qualidade no PC", "passos", "qual", int(h.alta), ["Normal", "Alta"]]] if h.pc else []))

func _conquistas(depois: float) -> void:
	var L: Array = Con.L; var total := int(ceil(L.size() / 2.0)); var ini := clampi(h.rolagem, 0, total - LINHAS); h.rolagem = ini
	_t("%d de %d" % [Con.feitas.size(), L.size()], depois + 8, 28, 20, OU)
	for i in range(ini * 2, mini(L.size(), (ini + LINHAS) * 2)):
		var q: Array = L[i]; var x := 36.0 + (i % 2) * 394; var y := 78.0 + (i / 2 - ini) * 60
		var feita: bool = Con.feitas.has(q[0]); var meta: int = q[4]; var tem: int = mini(int(Con.n.get(q[3], 0)), meta)
		_placa(Rect2(x, y, 378, 52), IN if feita else Color("#17111b"), ESC); _placa(Rect2(x + 6, y + 4, 40, 40), Color("#3a2e42") if feita else Color("#231a28"), K, 2)
		var icn: String = DE.get(q[5], "cav") if feita or tem > 0 else "chave"
		var lado: Array = IC[icn]; _ic(icn, Vector2(x + 26 - lado[0].length(), y + 24 - lado.size()), OU if feita else ME)
		var cabe := 276.0 if feita else 210.0; var td := 16
		while td > 12 and _larg(q[2], td) > cabe: td -= 1
		_t(q[1], x + 58, y + 7, 21, CR if feita else Color("#cbbfd6")); _t(q[2], x + 58, y + 29, td, CZ if feita else Color("#a397a8"))
		if feita:
			for p in [[0, 3], [1, 4], [2, 5], [3, 4], [4, 3], [5, 2], [6, 1]]: _r(x + 344 + p[0] * 2, y + 16 + p[1] * 2, 4, 4, V)
		else:
			_t("%s de %s" % [h._milhar(tem), h._milhar(meta)], x + 364, y + 9, 16, CR, 2); _r(x + 280, y + 30, 84, 8, K); _r(x + 282, y + 32, roundf(80.0 * tem / meta), 4, OU)
	var alt := 296.0 * LINHAS / total; _r(822, 78, 6, 296, IN); _r(822, 78 + (296 - alt) * ini / float(total - LINHAS), 6, alt, V)
