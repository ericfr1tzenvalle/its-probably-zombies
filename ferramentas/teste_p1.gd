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
	j.fis.monta(portas)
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
				confere(not j.fis.passagem_jogador(a, b, portas), "fronteira fechada zona %d lado %d" % [z, lado])
				var d := Vector2(b.x-a.x, b.z-a.z)
				var p: Vector3 = j.fis.move_jogador(a, d, portas)
				confere(dados.zona(p.x, p.z) == z, "movimento permanece na zona %d" % z)
	for i in portas.size():
		var d: Dictionary = portas[i]; var g: Array = d.g
		var desloc := Vector3(0, 0, 0.12) if g[3] == "x" else Vector3(0.12, 0, 0)
		for y in [0.0, 3.0, 9.0]:
			var centro := Vector3(g[0], y, g[1]); var a := centro - desloc; var b := centro + desloc
			confere(not j.fis.passagem_jogador(a, b, portas), "porta %d fechada altura %s" % [i, y])
			d.open = true; j.fis.monta(portas)
			confere(j.fis.passagem_jogador(a, b, portas) and j.fis.passagem_jogador(b, a, portas), "porta %d aberta nos dois sentidos" % i)
			if y == 0.0:
				var mov := Vector2(b.x-a.x, b.z-a.z)
				var p: Vector3 = j.fis.move_jogador(a, mov, portas)
				confere(dados.zona(p.x,p.z) == dados.zona(b.x,b.z), "porta %d permite andar" % i)
			var lat := Vector3(g[2]/2 + 0.5, 0, 0) if g[3] == "x" else Vector3(0, 0, g[2]/2 + 0.5)
			confere(not j.fis.passagem_jogador(a + lat, b + lat, portas), "porta %d não abre o muro ao lado" % i)
			d.open = false; j.fis.monta(portas)
	# Uma sequência completa, incluindo subpassos de arranco e impulso da Lua.
	for i in portas.size():
		var d: Dictionary = portas[i]; var g: Array = d.g
		var dir := Vector2(0, 1) if g[3] == "x" else Vector2(1, 0)
		var centro := Vector3(g[0], 0, g[1])
		var a := centro - Vector3(dir.x, 0, dir.y) * 1.5
		var inicial: int = dados.zona(a.x, a.z)
		for k in 16: a = j.fis.move_jogador(a, dir * 0.2, portas)
		confere(dados.zona(a.x,a.z) == inicial, "porta %d bloqueia corrida" % i)
		d.open = true; j.fis.monta(portas)
		for k in 16: a = j.fis.move_jogador(a, dir * 0.2, portas)
		confere(dados.zona(a.x,a.z) != inicial, "porta %d permite travessia completa" % i)
		d.open = false; j.fis.monta(portas)
	for y in [3.0, 6.0, 9.0]:
		var p := Vector3(-13.0 * dados.E, y, 15.0 * dados.E)
		for k in 30: p = j.fis.move_jogador(p, Vector2(-0.25,0), portas)
		confere(dados.zona(p.x,p.z) == 0, "Lua + arranco não cruza muro lateral")
	var a0 := Vector3(0, 3, 18 * dados.E)
	confere(j.fis.move_jogador(a0, Vector2(0, 0.2), portas).distance_to(a0) > 0.1, "salto interior livre")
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
	print("TOTAL: ", testes, " | FALHAS: ", falhas)
	j.free()
	quit(1 if falhas else 0)
