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
var _quadro := 0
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
var acabou := false # os dois caíram: cena do fim
var _dois := 0.0
var r_resta := 0.0 # quanto falta para o parceiro sair de vez
var r_total := 20.0
var r_el := ""
var r_faz := "" # o que ele está usando agora, para mostrar em cima dele
var r_faz_t := 0.0
var levantando := 0.0 # há quanto tempo eu estou levantando ele
var _balas := [] # meus tiros desde o último envio
var _prox := 1
var voz_mic := "off" # meu microfone: off, pedindo, on, negado, sem (não tem) ou nuvem (ligação sem voz)
var voz_par := 0 # voz do parceiro: 0 desligada, 1 ligada, 2 falando
var _voz_t := 0.0
var _voz_area := Rect2()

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
	fase = ""; ativo = false; acabou = false; anfitriao = false; convidado = false; fora = false; religando = false; voz_mic = "off"; voz_par = 0; _voz_area = Rect2()
func _falha(m: String) -> void: erro = m; fase = "erro"; ativo = false; anfitriao = false; convidado = false
func manda(m: Dictionary) -> void:
	if transporte != null and (fase == "ligado"): transporte.manda(JSON.stringify(m))

func comeca_dupla() -> void: # só o anfitrião
	if fase != "ligado" or not anfitriao: return
	j.comeca(); _zera(); manda({t = "ini", bx = j.bat_p.x, bz = j.bat_p.y})
func _zera() -> void:
	ativo = true; acabou = false; _dois = 0.0; _balas.clear(); r_faz_t = 0.0; levantando = 0.0; fora = false; levanta = 0.0; _prox = 1; r_hp = 1.0; r_caido = false; r_fora = false; r_zona = 0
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
	_voz(dt)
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
	r_passo += Vector2(R.x - r_alvo.x, R.z - r_alvo.z).length() * dt * 14; r_tiro = maxf(0, r_tiro - dt); r_faz_t = maxf(0, r_faz_t - dt)
	if r_caido and not r_fora: r_resta = maxf(0, r_resta - dt)
	if anfitriao:
		if j.Z.size() or j.espera < 2: fis2.nav_passo(r_alvo.x, r_alvo.z, 900, r_alvo.y)
		_novidades()
	_t -= dt
	if _t <= 0: _t = 0.07; _manda_estado()

# ---------- voz por proximidade: a página cuida do som; daqui vai só a distância e o lado do parceiro
func _tem_voz() -> bool: return transporte != null and (transporte is JavaScriptObject or transporte.has_method("voz"))
func _voz(dt: float) -> void:
	_voz_t -= dt
	if _voz_t > 0 or not _tem_voz(): return
	_voz_t = 0.1
	var v := str(transporte.voz()).split(","); var era := voz_mic; voz_mic = v[0]; voz_par = int(v[1])
	if voz_mic != era and j.estado == "jogo":
		if voz_mic == "negado": j.hud.aviso("Microfone negado", "Libere nos ajustes do navegador", Color("#ff6a4a"), 4)
		elif voz_mic == "sem": j.hud.aviso("Microfone não abriu", "", Color("#ff6a4a"), 3)
	var d := 0.0; var lado := 0.0 # na sala, assistindo ou no fim da partida: volume cheio
	if ativo and not fora and not r_fora and j.estado in ["jogo", "pausa"]:
		var q: Vector3 = R - j.P; d = q.length()
		if d > 0.1: lado = Vector3(cos(j.yaw), 0, -sin(j.yaw)).dot(q / d) * 0.6 * minf(1.0, d / 3.0)
	transporte.ouve(snappedf(d, 0.01), snappedf(lado, 0.01))
func voz_botao(r: Rect2) -> void: # onde o botão está na tela, de 0 a 1 (vazio: escondido)
	if r.is_equal_approx(_voz_area) or not _tem_voz(): return
	_voz_area = r; transporte.botao(r.position.x, r.position.y, r.end.x, r.end.y)
func voz_troca() -> void: if _tem_voz(): transporte.mic()

func _caiu_a_linha() -> void:
	var era_convidado := convidado; var jogando := ativo
	sai()
	if era_convidado: j.hud.aba = "junto"; j.menu(); _falha("A sala fechou")
	elif jogando: j.hud.aviso("Parceiro saiu", "Você segue sozinho", Color("#ff6a4a"), 3); _solta_zumbis()
	else: _falha("O parceiro saiu")
func _solta_zumbis() -> void: for e in j.Z: e.segue = false

func _eu() -> Array:
	var a = j.armas[j.ai]
	return [snappedf(j.P.x, 0.01), snappedf(j.P.y, 0.01), snappedf(j.P.z, 0.01), snappedf(j.yaw, 0.01), a.tipo, a.pap, snappedf(j.hp / j.hpm, 0.01), int(j.caido > 0), int(fora), int(j.fogo_t > 0), j.zona, snappedf(levanta, 0.1), a.el, snappedf(j.caido, 0.1)]
func _le_parceiro(v: Array) -> void:
	r_alvo = Vector3(v[0], v[1], v[2]); r_yaw = v[3]; r_arma = v[4]; r_pap = int(v[5]); r_hp = v[6]; r_caido = v[7] == 1; r_fora = v[8] == 1; if v[9] == 1: r_tiro = 0.12
	r_zona = int(v[10]); r_levanta = v[11] if v.size() > 11 else 0.0
	if v.size() > 13:
		r_el = v[12]
		if r_caido: r_total = maxf(r_total, v[13]) if r_resta > 0 else maxf(v[13], 1.0); r_resta = v[13]
		else: r_resta = 0.0
	levantando = r_levanta if r_caido else 0.0

func _manda_estado() -> void:
	var bs := _balas; _balas = []
	if convidado: manda({t = "s", j = _eu(), b = bs}); return
	var zs := []
	for e in j.Z:
		if e.morto: continue
		if e.id == 0: e.id = _prox; _prox += 1
		zs.append([e.id, e.k, e.pele, snappedf(e.p.x, 0.01), snappedf(e.p.y, 0.01), snappedf(e.p.z, 0.01), snappedf(e.v.x, 0.1), snappedf(e.v.y, 0.1), snappedf(e.atk, 0.01), e.act, roundi(e.hp), roundi(e.hpm), snappedf(e.s, 0.01), e.lado,
			int(e.ent != null) + int(e.ar), e.chefe, int(e.fogo > 0) + 2 * int(e.acido > 0) + 4 * int(e.choq > 0) + 8 * int(e.festa > 0), snappedf(e.dash, 0.1), snappedf(e.esp, 0.1), e.fase, roundi(e.mascara), snappedf(e.st, 0.01), int(e.perto)])
	var pt := []
	for d in j.portas: pt.append(int(d.open))
	manda({t = "s", j = _eu(), b = bs, Z = zs, o = j.onda, f = j.faltam, e = snappedf(j.espera, 0.1), ev = j.evento, so = j.sorteio.i if j.sorteio else -1, en = int(j.energia), bt = j.bateria, pt = pt})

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
			m.a = arma_lista(it.a)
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
			_le_parceiro(m.j); _mostra_balas(m.get("b", []))
			if convidado: _aplica(m)
		"h": # convidado acertou um zumbi
			var e = _zumbi(int(m.i))
			if e and not e.morto: autor = true; j.sem_volta = m.get("sv", false); j.fere(e, m.d, m.v, m.el, _v(m.p), m.b, m.get("br", 1.0)); j.sem_volta = false; autor = false
		"m": _morte(m)
		"d": j.apanha(m.d); if m.has("e"): j.empurrao += Vector2(m.e[0], m.e[1])
		"tz":
			var t := {k = m.k, p = _v(m.p), v = _v(m.v), g = m.g, t = 0.0, d = m.d, foe = true, visto = true}
			if m.k == "n": t.n = m.n; t.dono = _zumbi(int(m.z)); t.voltou = false; t.pegou = false
			j.tiros.append(t)
		"gr":
			var t := {k = m.k, p = _v(m.p), v = _v(m.v), g = m.g, t = 0.0, d = 0.0, r = 0.0, el = "", foe = false, dele = true}
			if m.k == "granada_mao": t.pavio = m.f
			j.tiros.append(t)
		"ex": j.so_ver = true; j.explode(_v(m.p), m.r, 0.0, 0.0, m.el); j.so_ver = false
		"ms": var p := _v(m.p); j.fx.append({k = "m", a = p + Vector3(5, 24, -4), b = p, t = 0.0, l = 0.32, dele = true})
		"mq": _maquina(m)
		"it":
			var it := {k = m.k, p = _v(m.p), t = 0.0, visto = true}
			if m.k == "arma":
				it.a = arma_de(m.a)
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
		"fim": _acaba()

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
			if int(m.ev) == 14 and e.k != "banca": e.d.cash *= 2.5 # Gigantes vale mais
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
	if m.e > 0 and j.espera <= 0 and j.onda > 0: j.ganha(75 + j.onda * 25 + (400 if j.ev(3) else 0), true); Con.recorde("onda", j.onda); Con.soma("ileso", 1 if j.onda >= 3 and not j.levou else 0); j.hp = j.hpm; Som.toca("liga", 0.4, 1.4)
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
	so_efeito = true; autor = not m.meu; j.sem_volta = m.get("sv", false); j.mata(e, m.v); j.sem_volta = false; autor = false; so_efeito = false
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
	# os dois no chão: acabou, não importa quantas voltas sobraram (a folga é o tempo de a notícia chegar)
	_dois = _dois + dt if anfitriao and j.caido > 0 and (r_caido or r_fora) and not religando else 0.0
	if _dois > 0.35: manda({t = "fim"}); _acaba()
	return false
func _acaba() -> void:
	if acabou or j.estado == "fim": return
	acabou = true; j.caido = 1.0; j.fim()
func _volta() -> void:
	if not fora or acabou: return
	fora = false; j.caido = 0; j.hp = j.hpm; j.P = R + Vector3(0.8, 0, 0); j.protegido = 4.0; j.hud.aviso("De volta", "")
func onda_nova() -> void: if ativo: _volta()

# ---------- o que é dos dois: tiros, estouros e máquinas do parceiro aparecem aqui, mas só valem no aparelho de quem usou
func arma_lista(a) -> Array: return [a.tipo, a.rar, a.el, a.dano, a.pente, a.bala, a.res, a.nome, a.pap, a.rec, a.lenda, a.lvl]
func arma_de(q: Array):
	var a = j.Arma.new(); a.tipo = q[0]; a.rar = int(q[1]); a.el = q[2]; a.dano = q[3]; a.pente = int(q[4]); a.bala = int(q[5]); a.res = int(q[6]); a.nome = q[7]; a.pap = int(q[8]); a.rec = q[9]; a.lenda = q[10]; a.lvl = int(q[11]); return a
func bala(p: Vector3, pegou: bool) -> void: if _balas.size() < 12: _balas.append([snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1), int(pegou)])
func estouro(p: Vector3, r: float, el: String) -> void: if ativo: manda({t = "ex", p = [p.x, p.y, p.z], r = r, el = el})
func missil(p: Vector3) -> void: if ativo: manda({t = "ms", p = [p.x, p.y, p.z]})
func projetil(p: Dictionary) -> void: if ativo: manda({t = "gr", k = p.k, p = [p.p.x, p.p.y, p.p.z], v = [p.v.x, p.v.y, p.v.z], g = p.g, f = p.get("pavio", 0.0)})
func maq(q: String, texto: String, mais := {}) -> void:
	if not ativo: return
	var m := {t = "mq", q = q, x = texto}; m.merge(mais); manda(m)
func _mostra_balas(l: Array) -> void:
	if l.is_empty() or r_fora: return
	r_tiro = 0.12; Som.tiro(r_arma, clampf(1.0 - j.P.distance_to(R) / 34.0, 0.0, 1.0) * 0.55)
	var de: Vector3 = boneco.boca(r_yaw + PI) if boneco and boneco.visible else R + Vector3(0, 1.3, 0)
	var c: Color = D.cor(D.t.PAPC[r_pap]) if r_pap else D.cor(D.t.ELS[r_el].c) if r_el != "" else D.c("ouro")
	for q in l:
		var p := Vector3(q[0], q[1], q[2]); var tl := de.distance_to(p)
		if r_el == "" and r_pap == 0: var v := clampf(tl / 190.0, 0.035, 0.16); j.fx.append({k = "t0", a = de, b = p, c = c, n = 0, w = 0.046, v = v, t = 0.0, l = v + 0.16})
		else: var v := clampf(tl / 110.0, 0.07, 0.15); j.fx.append({k = "t", a = de, b = p, el = r_el, pap = r_pap, seg = 11, t = 0.0, v = v, l = v + 0.21})
		if int(q[3]): j.gosma(p, 1, 0.4)
		else: j.anim("p_brilho", p, 0.3, 0.13, c, 0.8, 0, randf() * TAU)
func _faz(t: String, dura := 2.6) -> void:
	if t == "": return
	r_faz = t; r_faz_t = dura; if j.P.distance_to(R) > 14: j.hud.avisos.fez(t) # longe: conta no canto; perto dá para ver
func _maquina(m: Dictionary) -> void:
	_faz(m.x)
	match m.q:
		"caixa":
			if j.caixa.st != "fechada" and not j.caixa.get("dele"): # os dois abriram juntos: vale a do anfitrião
				if anfitriao: return
				if j.caixa.st == "girando": j.grana += 950
			j.caixa.st = "girando"; j.caixa.t = 0.0; j.caixa.usos += 1; j.caixa.a = arma_de(m.a); j.caixa.mostra = j.caixa.a; j.caixa.dele = true; j.caixa.saiu = false; Som.toca("porta", 0.35, 1.4)
		"saiu": if j.caixa.get("dele"): j.caixa.saiu = true
		"pegou": if j.caixa.get("dele"): j.caixa.st = "fechada"; j.caixa.dele = false
		"mudou": if j.caixa.get("dele") or j.caixa.st == "fechada": j.caixa.st = "fechada"; j.caixa.usos = 0; j.caixa.spot = int(m.i); j.caixa.dele = false
		"turb": if not j.turb.st: j.turb = {st = true, t = 0.0, a = arma_de(m.a), dele = true}; Som.toca("carga", 0.5)
		"niq": if not j.niq.st: j.niq = {st = 1, t = 0.0, a = j.niq.a, de = j.niq.a.duplicate(), k = m.k.map(func(v): return int(v)), ok = 0, dele = true}
		"rol": if not j.rol.st: j.rol = {st = 1, t = 0.0, b = int(m.b), q = int(m.cor), n = int(m.n), a = m.de, de = m.de, ate = m.ate, dele = true}
		"roda": j.roda = {st = 1, t = 0.0, a = m.de, de = m.de, ate = m.ate}
		"dobro": if not j.dobro.st: j.dobro = {st = 1, t = 0.0, a = null, ok = m.ok, dele = true}; Som.toca("dado_rola", 0.5)
		"trap": j.trap = {t = 18.0, cd = 0.0, k = 0.0, dele = true}; Som.toca("choque", 0.5)
		"torre": j.torre.t = 40.0; j.torre.k = 0.0; j.torre.dele = true; Som.toca("carga", 0.5)
		"radio": j.missil.cd = 90.0; j.hud.aviso("Mísseis a caminho", "O parceiro chamou", Color("#ff6a4a"), 1.6); Som.toca("missil", 0.7)
		"tele": j.anim("p_onda", _v(m.p) + Vector3.UP, 5, 0.5, j.CIA, 0.7); j.anim("p_estouro", Vector3(0, 1, 18 * D.E), 4, 0.5, j.CIA, 0.7); Som.toca("teleporte", 0.5)
		"altar": var p := Vector3(D.t.ALTAR[0], 1.7, D.t.ALTAR[1] - 0.2); j.anim("sangue", p, 4.5, 1.1, Color(2.2, 1.2, 1.4), 0.2); j.anim("p_anomalia", p + Vector3(0, 0.4, 0), 3.4, 0.7, Color(0.9, 0.25, 0.45), 0.6)
func viu_niquel(k: Array, p: Vector3) -> void:
	var a = j.hud.avisos
	if k[0] == k[1] and k[1] == k[2]:
		if k[0] != 4: j.anim("p_estouro", p, 3, 0.5, D.c("ouro"), 0.6)
		a.fez(["Jackpot! $3000", "Ganhou $900", "Ganhou mais vida", "Ganhou balas", "Chamou mais zumbis", "Ganhou turbo"][k[0]], a.VERM if k[0] == 4 else a.OURO)
	elif k[0] == k[1] or k[1] == k[2] or k[0] == k[2]: a.fez("Um par: $200", a.OURO)
	else: a.fez("Não deu nada", a.VERM)

# ---------- parceiro no mundo 3D: boneco animado com a arma na mão
var boneco: Node3D
func desenha() -> void:
	if not ativo or r_fora or religando:
		if boneco: boneco.visible = false
		return
	var des = j.des
	if not boneco: boneco = load("res://scripts/parceiro.gd").new(); des.add_child(boneco); boneco.prepara(j.maos)
	var agora := Time.get_ticks_msec(); var dt := clampf((agora - _quadro) / 1000.0, 0.0, 0.1); _quadro = agora
	var giro := r_yaw + PI
	var cor: Color = Color(1, 1, 1).lerp(D.cor(D.t.PAPC[r_pap]), 0.6) if r_pap else Color.WHITE
	boneco.mostra(R, giro, r_caido, r_tiro > 0, r_arma, cor, dt, (r_levanta > 0.05 or j.caido > 0 and levanta > 0.05) and not r_caido, r_faz_t > 0)
	if j.luzes_on: des.acende(R + Vector3(0, 1.2, 0), 2.6, Color(0.2, 0.85, 1.0), 0.9)
	if r_tiro > 0 and not r_caido: var p: Vector3 = boneco.boca(giro); des.figura(p, 0.9, "brilho", Color(1, 0.75, 0.3), 0.9); des.acende(p, 5, Color(1, 0.72, 0.32), 1.5)
	des.figura(Vector3(R.x, j.fis.chao(R.x, R.z, 0.1, R.y, 0.3) + 0.07, R.z), 1.3, "sombra", Color(0.1, 0.03, 0.12), 0.42, 0, true)
