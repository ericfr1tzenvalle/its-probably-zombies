extends SceneTree
## godot --headless --path . --script res://ferramentas/teste_p1.gd
var falhas := 0
var testes := 0

func _initialize() -> void: call_deferred("testa")

func confere(ok: bool, nome: String) -> void:
	testes += 1
	if not ok: falhas += 1; push_error("FALHOU: " + nome)

func testa() -> void:
	var j = load("res://scripts/jogo.gd").new()
	var dados = root.get_node("D")
	j.fis = load("res://scripts/fisica.gd").new()
	var portas: Array = dados.t.DOORS.duplicate(true)
	j.portas = portas; j.fis.monta(portas)
	# Cada lado de cada zona, ao longo da fronteira, em altura superior aos muros.
	for z in dados.t.ZR.size():
		var r: Array = dados.t.ZR[z]
		for lado in 4:
			var eixo := 0 if lado < 2 else 2
			var sinal := -1.0 if lado % 2 == 0 else 1.0
			var limite: float = r[lado]
			var lo: float = r[2 if eixo == 0 else 0]
			var hi: float = r[3 if eixo == 0 else 1]
			for i in range(1, ceili(hi - lo)):
				var a := Vector3(0, 9, 0)
				a[eixo] = limite - sinal * 0.12
				a[2 if eixo == 0 else 0] = lo + i
				var b := a; b[eixo] += sinal * 0.24
				if dados.zona(a.x, a.z) != z or dados.zona(b.x, b.z) == z: continue
				var interno: bool = dados.zona(b.x, b.z) >= 0
				confere(j.fis.passagem_jogador(b) == interno, "fronteira zona %d lado %d" % [z, lado])
				var d := Vector2(b.x-a.x, b.z-a.z)
				var p: Vector3 = j.fis.move_jogador(a, d)
				confere(dados.zona(p.x, p.z) == (dados.zona(b.x, b.z) if interno else z), "fronteira respeita apenas limite exterior %d" % z)
	for i in portas.size():
		var d: Dictionary = portas[i]; var g: Array = d.g
		var desloc := Vector3(0, 0, 0.12) if g[3] == "x" else Vector3(0.12, 0, 0)
		for y in [0.0, 3.0, 9.0]:
			var centro := Vector3(g[0], y, g[1]); var a := centro - desloc; var b := centro + desloc
			confere(j.fis.pulou_portao(a, b, portas) == (y >= g[4] - 0.5), "porta %d conquista altura %s" % [i, y])
			confere(j.fis.pulou_portao(b, a, portas) == (y >= g[4] - 0.5), "porta %d conquista sentido inverso" % i)
			d.open = true; j.fis.monta(portas)
			confere(not j.fis.pulou_portao(a, b, portas), "porta %d aberta não premia" % i)
			if y == 0.0:
				var mov := Vector2(b.x-a.x, b.z-a.z)
				var p: Vector3 = j.fis.move_jogador(a, mov)
				confere(dados.zona(p.x,p.z) == dados.zona(b.x,b.z), "porta %d permite andar" % i)
			var lat := Vector3(g[2]/2 + 0.5, 0, 0) if g[3] == "x" else Vector3(0, 0, g[2]/2 + 0.5)
			confere(not j.fis.pulou_portao(a + lat, b + lat, portas), "porta %d não conta muro ao lado" % i)
			d.open = false; j.fis.monta(portas)
	# Uma sequência completa, incluindo subpassos de arranco e impulso da Lua.
	for i in portas.size():
		var d: Dictionary = portas[i]; var g: Array = d.g
		var dir := Vector2(0, 1) if g[3] == "x" else Vector2(1, 0)
		var centro := Vector3(g[0], 0, g[1])
		var a := centro - Vector3(dir.x, 0, dir.y) * 1.5
		var inicial: int = dados.zona(a.x, a.z)
		for k in 16: a = j.fis.move_jogador(a, dir * 0.2)
		confere(dados.zona(a.x,a.z) == inicial, "porta %d bloqueia corrida" % i)
		var alto := centro - Vector3(dir.x, -15, dir.y) * 1.0
		var saltou := false
		for k in 12:
			var de := alto
			alto = j.fis.move_jogador(alto, dir * 0.2)
			saltou = saltou or j.fis.pulou_portao(de, alto, portas)
		confere(dados.zona(alto.x, alto.z) != inicial and saltou, "porta %d pode ser pulada e reconhecida" % i)
		d.open = true; j.fis.monta(portas)
		for k in 16: a = j.fis.move_jogador(a, dir * 0.2)
		confere(dados.zona(a.x,a.z) != inicial, "porta %d permite travessia completa" % i)
		d.open = false; j.fis.monta(portas)
	for y in [3.0, 6.0, 9.0]:
		var p := Vector3(-13.0 * dados.E, y, 15.0 * dados.E)
		for k in 30: p = j.fis.move_jogador(p, Vector2(-0.25,0))
		confere(dados.zona(p.x,p.z) >= 0, "Lua + arranco não cruza o limite externo")
	var a0 := Vector3(0, 3, 18 * dados.E)
	confere(j.fis.move_jogador(a0, Vector2(0, 0.2)).distance_to(a0) > 0.1, "salto interior livre")
	# Salto real da Gravidade de Lua, do chão, no portão do ferro-velho.
	var lua_g: Array = portas[1].g
	var lua_p := Vector3(lua_g[0] - 0.7, 0, lua_g[1])
	var lua_v := 6.0
	var lua_pulou := false
	for k in 150:
		var de_lua := lua_p
		lua_p = j.fis.move_jogador(lua_p, Vector2(5.3 / 60.0, 0))
		lua_pulou = lua_pulou or j.fis.pulou_portao(de_lua, lua_p, portas)
		var fl: float = j.fis.chao(lua_p.x, lua_p.z, 0.22, lua_p.y, 0.5)
		lua_v -= 6.0 / 60.0; lua_p.y += lua_v / 60.0
		if lua_p.y <= fl: lua_p.y = fl; lua_v = 0.0
	confere(lua_pulou and dados.zona(lua_p.x, lua_p.z) == 2, "salto real da Lua alcança o ferro-velho sem pagar")
	var con = root.get_node("Con")
	var n_ant: Dictionary = con.n.duplicate(true); var feitas_ant: Dictionary = con.feitas.duplicate(true); var sujo_ant: float = con._sujo
	con.n.erase("pulo_portao"); con.feitas.erase("vip_sem_ingresso")
	var g0: Array = portas[0].g
	var de := Vector3(g0[0], 7, g0[1] + 0.12); var para := Vector3(g0[0], 7, g0[1] - 0.12)
	j.registra_pulo_portao(de, de); confere(not con.feitas.has("vip_sem_ingresso"), "pular no lugar não conquista")
	portas[0].open = true
	j.registra_pulo_portao(de, para); confere(not con.feitas.has("vip_sem_ingresso"), "portão aberto não conquista")
	portas[0].open = false
	j.registra_pulo_portao(de, para)
	confere(con.feitas.has("vip_sem_ingresso") and con.n.get("pulo_portao") == 1, "VIP sem ingresso desbloqueia")
	j.registra_pulo_portao(para, de); confere(con.n.get("pulo_portao") == 1, "conquista única")
	con.n = n_ant; con.feitas = feitas_ant; con._sujo = sujo_ant
	confere(not j.setores_ligados(0, 1), "setores separados por portão fechado")
	portas[0].open = true; confere(j.setores_ligados(0, 1), "setores conectados quando abre")
	portas[0].open = false
	var arma = j.Arma.new(); arma.tipo = "pistola"; arma.dano = 24.0
	confere(j.dps(arma) == 132, "DPS base")
	arma.pap = 3; confere(j.dps(arma) == 792, "DPS turbinado")
	arma.lvl = 2; confere(j.dps(arma) == 1742, "DPS nível")
	j.vant[3] = 1; confere(j.dps(arma) == 2091, "DPS vantagem")
	arma.lenda = true; confere(j.dps(arma) == 4182, "DPS pistola lendária")
	arma.tipo = "revolver"; arma.dano = 60; arma.pap = 0; arma.lvl = 0; j.vant[3] = 0
	confere(j.dps(arma) == 248, "DPS revólver lendário médio")
	j.rede = j.REDE.new(j)
	j.P = Vector3(0, 0, 20 * dados.E); j.vel_real = Vector2(4, 0)
	var e = j.Zumbi.new(); e.k = "viralata"; e.d = {r = 0.42}; e.p = Vector3(0, 0, 15 * dados.E); e.hp = 100; e.hpm = 100
	var rumo: Vector2 = j.N.intercepta(j, e, e.p.distance_to(j.P))
	confere(rumo.x > 0.1, "vira-lata antecipa corrida lateral")
	j.vel_real = Vector2.ZERO; confere(j.N.intercepta(j, e, e.p.distance_to(j.P)) == Vector2.ZERO, "alvo parado usa navegação")
	j.vel_real = Vector2(4, 0); e.k = "catador"; confere(j.N.intercepta(j, e, e.p.distance_to(j.P)) == Vector2.ZERO, "catador com carrinho não intercepta")
	e.hp = 40; confere(j.N.intercepta(j, e, e.p.distance_to(j.P)).x > 0.1, "catador ferido intercepta")
	e.k = "viralata"; j.rede.mirando = true; j.rede.r_vel = Vector2(-4, 0)
	confere(j.N.intercepta(j, e, e.p.distance_to(j.P)).x < -0.1, "coop usa movimento do convidado")
	j.rede.mirando = false; j.P = Vector3(0, 0, 2); e.p = Vector3(0, 0, -3)
	confere(j.N.intercepta(j, e, e.p.distance_to(j.P)) == Vector2.ZERO, "não intercepta atravessando porta fechada")
	# O jogador já pousou em outro setor fechado: inimigo sem rota e sem visão
	# retorna por uma entrada existente do setor invadido, sem morrer nem abrir porta.
	j.P = Vector3(lua_g[0] + 3, 0, lua_g[1]); j.zona = 2
	e.p = Vector3(lua_g[0] - 3, 0, lua_g[1]); e.d = {h = 1.6, r = 0.42}; e.longe = 0; e.hp = 40
	j.fis.monta(portas); j.fis.dist.fill(1e9)
	j.passo_zumbi(e, 0.02)
	confere(e.ent != null and e.hp == 40 and not portas[1].open, "inimigo sem rota segue pela entrada existente")
	if e.ent != null: confere(dados.zona(e.ent[3], e.ent[4]) == 2, "inimigo entra no setor invadido")
	print("TOTAL: ", testes, " | FALHAS: ", falhas)
	j.free()
	quit(1 if falhas else 0)
