extends RefCounted
## Cooperativo para 2. Quem cria a sala (anfitrião) manda nos zumbis e nas ondas; o convidado anda,
## atira no próprio aparelho e avisa os acertos. Cada um tem o seu dinheiro, armas e itens do chão.
var j # o jogo
var transporte = null # window.ipz no navegador (ver web/pagina.html); os testes põem outro
var fase := "" # "", "menu", "digita", "esperando", "ligado", "erro"
var codigo := ""
var erro := ""
var ativo := false # partida em dupla rolando
var anfitriao := false
var convidado := false
var R := Vector3.ZERO # parceiro: posição mostrada
var r_alvo := Vector3.ZERO
var r_yaw := 0.0
var r_arma := "pistola"
var r_pap := 0
var r_hp := 1.0
var r_caido := false
var r_levanta := 0.0
var r_fora := false
var r_passo := 0.0
var r_tiro := 0.0
var r_zona := 0
var religando := false
var fora := false # caí e não levantei: volta na próxima onda
var levanta := 0.0
var autor := false # o dano que está sendo aplicado veio do parceiro
var mirando := false # o zumbi da vez está atrás do parceiro
var so_efeito := false
var fis2: Fisica
var _t := 0.0
var _prox := 1

func _init(jogo) -> void:
	j = jogo
	if OS.has_feature("web"): transporte = JavaScriptBridge.get_interface("ipz")

# ---------- sala
func abre_menu() -> void: fase = "menu"; codigo = ""; erro = ""
func cria() -> void:
	if transporte == null: _falha("Jogar junto só funciona no navegador"); return
	codigo = "%04d" % (randi() % 10000); anfitriao = true; convidado = false; fase = "esperando"; transporte.sala(codigo)
func digita(n: int) -> void:
	if n < 0: codigo = codigo.left(-1)
	elif codigo.length() < 4: codigo += str(n)
func conecta() -> void:
	if codigo.length() < 4: return
	if transporte == null: _falha("Jogar junto só funciona no navegador"); return
	anfitriao = false; convidado = true; fase = "esperando"; transporte.entra(codigo)
func sai() -> void:
	if transporte != null and fase != "": transporte.fecha()
	fase = ""; ativo = false; anfitriao = false; convidado = false; fora = false; religando = false
func _falha(m: String) -> void: erro = m; fase = "erro"; ativo = false; anfitriao = false; convidado = false
func manda(m: Dictionary) -> void:
	if transporte != null and (fase == "ligado"): transporte.manda(JSON.stringify(m))

func comeca_dupla() -> void: # só o anfitrião
	if fase != "ligado" or not anfitriao: return
	j.comeca(); _zera(); manda({t = "ini", bx = j.bat_p.x, bz = j.bat_p.y})
func _zera() -> void:
	ativo = true; fora = false; levanta = 0.0; _prox = 1; r_hp = 1.0; r_caido = false; r_fora = false; r_zona = 0
	R = Vector3(1.4 if anfitriao else -1.4, 0, 21 * D.E); r_alvo = R; j.P.x = -1.4 if anfitriao else 1.4
	fis2 = Fisica.new(); fis2.monta(j.portas)
func portas_mudaram() -> void: if fis2: fis2.monta(j.portas)

# ---------- quadro a quadro
func passo(dt: float) -> void:
	if fase == "" or fase == "menu" or fase == "digita" or fase == "erro": return
	var est: String = str(transporte.estado())
	if fase == "esperando":
		if est == "ligado": fase = "ligado"
		elif est.begins_with("erro"): _falha(est.substr(5))
		return
	if est == "religando": # a página está tentando religar; enquanto isso ninguém te machuca
		if not religando: religando = true; _solta_zumbis(); j.hud.aviso("Reconectando", "A conexão caiu, segura aí", Color("#ffc21f"), 4)
		j.protegido = maxf(j.protegido, 2.0); return
	if est != "ligado": _caiu_a_linha(); return
	if religando: religando = false; j.hud.aviso("Reconectado", "")
	var bruto: String = str(transporte.recebe())
	if bruto != "":
		for s in JSON.parse_string(bruto): var m = JSON.parse_string(s); if m is Dictionary: _trata(m)
	if not ativo: return
	R = R.lerp(r_alvo, 1 - exp(-dt * 14)) if R.distance_to(r_alvo) < 6 else r_alvo
	r_passo += Vector2(R.x - r_alvo.x, R.z - r_alvo.z).length() * dt * 14; r_tiro = maxf(0, r_tiro - dt)
	if anfitriao: fis2.nav_passo(r_alvo.x, r_alvo.z, 900); _novidades()
	_t -= dt
	if _t <= 0: _t = 0.07; _manda_estado()

func _caiu_a_linha() -> void:
	var era_convidado := convidado; var jogando := ativo
	sai()
	if era_convidado: j.hud.aba = "junto"; j.menu(); _falha("A sala fechou")
	elif jogando: j.hud.aviso("Parceiro saiu", "Você segue sozinho", Color("#ff6a4a"), 3); _solta_zumbis()
	else: _falha("O parceiro saiu")
func _solta_zumbis() -> void: for e in j.Z: e.segue = false

func _eu() -> Array:
	var a = j.armas[j.ai]
	return [snappedf(j.P.x, 0.01), snappedf(j.P.y, 0.01), snappedf(j.P.z, 0.01), snappedf(j.yaw, 0.01), a.tipo, a.pap, snappedf(j.hp / j.hpm, 0.01), int(j.caido > 0), int(fora), int(j.fogo_t > 0), j.zona, snappedf(levanta, 0.1)]
func _le_parceiro(v: Array) -> void:
	r_alvo = Vector3(v[0], v[1], v[2]); r_yaw = v[3]; r_arma = v[4]; r_pap = int(v[5]); r_hp = v[6]; r_caido = v[7] == 1; r_fora = v[8] == 1; if v[9] == 1: r_tiro = 0.12
	r_zona = int(v[10]); r_levanta = v[11] if v.size() > 11 else 0.0

func _manda_estado() -> void:
	if convidado: manda({t = "s", j = _eu()}); return
	var zs := []
	for e in j.Z:
		if e.morto: continue
		if e.id == 0: e.id = _prox; _prox += 1
		zs.append([e.id, e.k, e.pele, snappedf(e.p.x, 0.01), snappedf(e.p.y, 0.01), snappedf(e.p.z, 0.01), snappedf(e.v.x, 0.1), snappedf(e.v.y, 0.1), snappedf(e.atk, 0.01), e.act, roundi(e.hp), roundi(e.hpm), snappedf(e.s, 0.01), e.lado,
			int(e.ent != null) + int(e.ar), e.chefe, int(e.fogo > 0) + 2 * int(e.acido > 0) + 4 * int(e.choq > 0) + 8 * int(e.festa > 0), snappedf(e.dash, 0.1), snappedf(e.esp, 0.1), e.fase, roundi(e.mascara), snappedf(e.st, 0.01), int(e.perto)])
	var pt := []
	for d in j.portas: pt.append(int(d.open))
	manda({t = "s", j = _eu(), Z = zs, o = j.onda, f = j.faltam, e = snappedf(j.espera, 0.1), ev = j.evento, so = j.sorteio.i if j.sorteio else -1, en = int(j.energia), bt = j.bateria, pt = pt})

func _novidades() -> void: # o que nasceu neste quadro: tiros de inimigo, itens no chão, bombas
	for p in j.tiros:
		if not p.foe or p.has("visto"): continue
		p.visto = true
		var m := {t = "tz", k = p.k, p = [p.p.x, p.p.y, p.p.z], v = [p.v.x, p.v.y, p.v.z], g = p.g, d = p.d}
		if p.k == "n": m.n = p.n; m.z = p.dono.id if p.dono else 0
		manda(m)
	for it in j.itens:
		if it.has("visto"): continue
		it.visto = true
		var m := {t = "it", k = it.k, p = [it.p.x, it.p.y, it.p.z]}
		if it.k == "arma":
			var a = it.a; m.a = [a.tipo, a.rar, a.el, a.dano, a.pente, a.bala, a.res, a.nome, a.pap, a.rec, a.lenda, a.lvl]
		manda(m)
	for b in j.bombas:
		if b.size() > 2: continue
		b.append(true); manda({t = "bb", p = [b[0].x, b[0].y, b[0].z], q = b[1]})

func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func _zumbi(id: int):
	for e in j.Z: if e.id == id: return e
	return null

func _trata(m: Dictionary) -> void:
	match m.t:
		"ini":
			if convidado: j.hud.aba = ""; j.hud.cortina.abre(); j.comeca(); _zera(); j.bat_p = Vector2(m.bx, m.bz)
			return
	if not ativo: return
	match m.t:
		"s":
			_le_parceiro(m.j)
			if convidado: _aplica(m)
		"h": # convidado acertou um zumbi
			var e = _zumbi(int(m.i))
			if e and not e.morto: autor = true; j.fere(e, m.d, m.v, m.el, _v(m.p), m.b); autor = false
		"m": _morte(m)
		"d": j.apanha(m.d); if m.has("e"): j.empurrao += Vector2(m.e[0], m.e[1])
		"tz":
			var t := {k = m.k, p = _v(m.p), v = _v(m.v), g = m.g, t = 0.0, d = m.d, foe = true, visto = true}
			if m.k == "n": t.n = m.n; t.dono = _zumbi(int(m.z)); t.voltou = false; t.pegou = false
			j.tiros.append(t)
		"it":
			var it := {k = m.k, p = _v(m.p), t = 0.0, visto = true}
			if m.k == "arma":
				var a = j.Arma.new(); var q: Array = m.a; a.tipo = q[0]; a.rar = int(q[1]); a.el = q[2]; a.dano = q[3]; a.pente = int(q[4]); a.bala = int(q[5]); a.res = int(q[6]); a.nome = q[7]; a.pap = int(q[8]); a.rec = q[9]; a.lenda = q[10]; a.lvl = int(q[11]); it.a = a
			j.itens.append(it)
		"bb": j.bombas.append([_v(m.p), m.q, true])
		"pt":
			var d: Dictionary = j.portas[int(m.i)]
			if not d.open: j.abre(d)
		"lg": if not j.energia: j.liga()
		"bt": j.bateria = maxi(j.bateria, 1)
		"ev": if anfitriao and not j.roda.st: j.sorteia_evento()
		"nz": if anfitriao and j.Z.size() < 24: j.nasce_zumbi(m.k)
		"vem": if anfitriao and j.espera > 1.5: j.espera = 0.01
		"fim": j.fim()

# ---------- convidado: copia o estado do anfitrião
func _aplica(m: Dictionary) -> void:
	var antes := {}
	for e in j.Z: antes[e.id] = e
	var novos = j.Z.duplicate(); novos.clear()
	for q in m.Z:
		var id := int(q[0]); var e = antes.get(id)
		if e == null:
			e = j.Zumbi.new(); e.id = id; e.k = q[1]; e.pele = q[2]; e.d = D.t.ED[e.k].duplicate(); e.s = q[12]; e.lado = q[13]; e.chefe = q[15]
			if e.pele != "": var pl: Dictionary = D.t.PELE[e.pele]; for n in ["hp", "spd", "dmg", "cash"]: e.d[n] *= pl.get(n, 1.0)
			if j.N.ST.has(e.k): j.N.nasce(j, e)
			e.s = q[12]; e.lado = q[13]; e.p = Vector3(q[3], q[4], q[5])
		e.alvo_p = Vector3(q[3], q[4], q[5]); e.v = Vector2(q[6], q[7])
		if q[8] > e.atk: e.t = maxf(e.t, 0.0)
		e.atk = q[8]; e.act = int(q[9]); e.hp = q[10]; e.hpm = q[11]
		var ent := int(q[14]); e.ent = [""] if ent > 0 else null; e.ar = ent > 1
		var f := int(q[16]); e.fogo = 1.0 if f & 1 else 0.0; e.acido = 1.0 if f & 2 else 0.0; e.choq = 0.2 if f & 4 else 0.0; e.festa = 1.0 if f & 8 else 0.0
		e.dash = q[17]; e.esp = q[18]; e.fase = int(q[19]); e.mascara = q[20]; e.st = q[21]; e.perto = q.size() > 22 and int(q[22]) == 1
		novos.append(e)
		if e.chefe != "": j.chefe = e
	j.Z = novos
	if j.chefe != null and not j.Z.has(j.chefe): j.chefe = null
	var o := int(m.o)
	if o > j.onda:
		j.onda = o; j.levou = false; j.hud.aviso("O grandão chegou" if o % 5 == 0 else "Onda %d" % o, "Derrube todos"); Som.toca("porta", 0.4, 0.6); _volta()
	if m.e > 0 and j.espera <= 0 and j.onda > 0: j.ganha(75 + j.onda * 25, true); Con.recorde("onda", j.onda); j.hp = j.hpm; Som.toca("liga", 0.4, 1.4)
	j.espera = m.e; j.faltam = int(m.f)
	var ev := int(m.ev)
	if ev != j.evento and ev >= 0: j.hud.aviso(j.EV[ev][0], j.EV[ev][1], Color("#ffc21f"), 3)
	j.evento = ev; j.sorteio = {i = int(m.so)} if m.so >= 0 else {}
	if m.en == 1 and not j.energia: j.liga()
	j.bateria = maxi(j.bateria, int(m.bt))
	for i in j.portas.size(): if m.pt[i] == 1 and not j.portas[i].open: j.abre(j.portas[i])

func segue(dt: float) -> void: # no lugar de passo_zumbis, do lado do convidado
	for e in j.Z:
		e.t += dt; e.fl = maxf(0, e.fl - dt * 9); e.fln *= exp(-dt * 9); e.pousa = maxf(0, e.pousa - dt * 4.5); e.atk = maxf(0, e.atk - dt)
		e.p = e.p.lerp(e.alvo_p, 1 - exp(-dt * 14)) if e.p.distance_to(e.alvo_p) < 5 else e.alvo_p

func _morte(m: Dictionary) -> void:
	var e = _zumbi(int(m.i))
	if e == null: return
	so_efeito = true; autor = not m.meu; j.mata(e, m.v); autor = false; so_efeito = false
	j.Z.erase(e)

# ---------- anfitrião: cada zumbi vai atrás de quem está mais perto
func escolhe(e) -> bool:
	var eu: bool = j.caido <= 0 and not fora; var ele: bool = not r_caido and not r_fora and not religando
	if not ele: e.segue = false
	elif not eu: e.segue = true
	else:
		var a: float = e.p.distance_to(j.P); var b: float = e.p.distance_to(r_alvo)
		if e.segue and a < b - 1: e.segue = false
		elif not e.segue and b < a - 1: e.segue = true
	return e.segue
var _guarda := []
func troca_para_parceiro() -> void:
	mirando = true; _guarda = [j.P, j.fis.dist, j.empurrao]; j.P = r_alvo; j.fis.dist = fis2.dist; j.empurrao = Vector2.ZERO
func volta_para_mim() -> void:
	if j.empurrao != Vector2.ZERO: manda({t = "d", d = 0, e = [j.empurrao.x, j.empurrao.y]})
	mirando = false; j.P = _guarda[0]; j.fis.dist = _guarda[1]; j.empurrao = _guarda[2]

# ---------- queda
func caido_passo(dt: float) -> bool: # devolve true se o jogo acabou para os dois
	if not ativo: return true
	if not fora:
		if j.caido > 0 and not r_caido and not r_fora and Vector2(j.P.x - R.x, j.P.z - R.z).length() < 3.0:
			levanta += dt; j.caido += dt
			if levanta > 3: levanta = 0; j.caido = 0; j.hp = j.hpm * 0.5; j.protegido = 3.0; j.hud.aviso("Levantado", "Valeu, parceiro"); Som.toca("liga", 0.6)
		else: levanta = maxf(0.0, levanta - dt * 2.0)
		if j.caido > 0 and j.caido <= dt: fora = true; j.caido = 1.0
	else: j.caido = 1.0
	if anfitriao and fora and r_fora: manda({t = "fim"}); return true
	return false
func _volta() -> void:
	if not fora: return
	fora = false; j.caido = 0; j.hp = j.hpm; j.P = R + Vector3(0.8, 0, 0); j.protegido = 4.0; j.hud.aviso("De volta", "")
func onda_nova() -> void: if ativo: _volta()

# ---------- parceiro no mundo 3D: boneco em blocos com a arma na mão
func desenha() -> void:
	if not ativo or r_fora or religando: return
	var des = j.des; var base := Desenho.trs(R, Vector3(0, r_yaw + PI, -1.45 if r_caido else 0.0), Vector3.ONE)
	var pele := Color(0.93, 0.68, 0.5); var roupa := Color(0.13, 0.55, 0.95); var calca := Color(0.12, 0.12, 0.2)
	var cx := func(p: Vector3, s: Vector3, c: Color, em := 0.25, rx := 0.0): des.poe(j.CAIXA, base * Desenho.trs(p, Vector3(rx, 0, 0), s), c, em)
	var bal := sin(r_passo * 6) * 0.5
	for s in [-1, 1]: cx.call(Vector3(s * 0.14, 0.38, 0), Vector3(0.2, 0.76, 0.24), calca, 0.2, bal * s)
	cx.call(Vector3(0, 1.08, 0), Vector3(0.56, 0.66, 0.34), roupa, 0.35)
	cx.call(Vector3(0, 1.62, 0), Vector3(0.4, 0.4, 0.4), pele, 0.35)
	cx.call(Vector3(0, 1.82, 0.02), Vector3(0.44, 0.12, 0.44), Color(1, 0.76, 0.12), 0.45)
	for s in [-1, 1]: cx.call(Vector3(s * 0.09, 1.65, 0.205), Vector3(0.07, 0.07, 0.02), Color(0.05, 0.03, 0.08), 0.0); cx.call(Vector3(s * 0.32, 1.15, 0.18), Vector3(0.14, 0.14, 0.52), roupa, 0.3)
	var am = j.Arma.new(); am.tipo = r_arma; am.pap = r_pap
	var mao: Transform3D = base * Desenho.trs(Vector3(0.2, 1.14, 0.55), Vector3(0, PI, 0), Vector3.ONE * 1.15)
	j.desenha_arma(am, mao, des.coisas)
	if j.luzes_on: des.acende(R + Vector3(0, 1.2, 0), 2.6, Color(0.2, 0.85, 1.0), 0.9)
	if r_tiro > 0: var p: Vector3 = base * Vector3(0.2, 1.2, 1.15); des.figura(p, 0.9, "brilho", Color(1, 0.75, 0.3), 0.9); des.acende(p, 5, Color(1, 0.72, 0.32), 1.5)
	des.figura(Vector3(R.x, j.fis.chao(R.x, R.z, 0.1, R.y, 0.3) + 0.07, R.z), 1.3, "sombra", Color(0.1, 0.03, 0.12), 0.42, 0, true)
