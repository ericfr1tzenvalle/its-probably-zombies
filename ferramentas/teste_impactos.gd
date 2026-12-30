extends SceneTree
## Teste de regressão do P0: godot --headless --path . --script res://ferramentas/teste_impactos.gd
## Usa o combate real, sem renderizar a partida; dano artificial nos testes de aproximação.
var falhas := 0
var j

func _initialize() -> void:
	call_deferred("testa")

func confere(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error("FALHOU: " + nome)
	else: print("OK: ", nome)

func alvo(tipo: String):
	seed(42)
	j.Z.clear(); j.fx.clear(); j.numeros.clear()
	j.hp = 100; j.protegido = 999; j.onda = 1
	var p: Vector3 = j.P + Vector3(0, 0, -7)
	var e = j.nasce_zumbi(tipo, p)
	e.ent = null; e.p = p; e.spd = e.d.spd; e.cd = 1.0; e.cd2 = 99.0; e.ve_t = 99.0
	e.hp = 10000.0; e.hpm = 10000.0
	return e

func aproxima(tipo: String, modo: int) -> float:
	var e = alvo(tipo)
	var t := 0.0
	var tiro := 0.0
	for i in 180:
		if modo > 0 and t >= tiro:
			j.fere(e, 0.01, modo == 2, "", e.p + Vector3.UP, true)
			tiro += 60.0 / 820.0
		j.passo_zumbi(e, 1.0 / 60.0)
		t += 1.0 / 60.0
	return j.P.distance_to(e.p)

func testa() -> void:
	j = load("res://cenas/jogo.tscn").instantiate()
	root.add_child(j)
	j.set_process(false)
	j.comeca()
	j.auto = false
	j.armas[0] = j.nova_arma(0, "smg", "")
	for i in 30: j.fis.nav_passo(j.P.x, j.P.z, 900)
	var e = alvo("dado")
	j.fere(e, 10.0, false, "", e.p + Vector3.UP, true)
	confere(is_equal_approx(e.hp, 9990.0), "dano inalterado")
	confere(is_equal_approx(e.st, 0.07), "primeiro impacto no corpo mantém atordoamento")
	confere(is_equal_approx(e.v.length(), 1.42), "primeiro impacto mantém empurrão")
	e = alvo("dado")
	j.fere(e, 10.0, true, "", e.p + Vector3.UP, true)
	confere(is_equal_approx(e.st, 0.2), "primeiro impacto na cabeça mantém atordoamento")
	for i in 8: j.fere(e, 0.01, true, "", e.p + Vector3.UP, true)
	confere(is_equal_approx(e.impacto, 1.0), "resistência acumulada tem limite")
	for i in 60: j.passo_zumbi(e, 1.0 / 60.0)
	confere(is_zero_approx(e.impacto), "resistência desaparece em menos de um segundo sem impactos")
	e.v = Vector2.ZERO; e.st = 0.0
	j.fere(e, 0.01, true, "", e.p + Vector3.UP, true)
	confere(is_equal_approx(e.st, 0.2), "reação normal volta depois do descanso")
	for tipo in ["dado", "ficha", "catador", "viralata", "guindaste"]:
		var sem := aproxima(tipo, 0)
		var corpo := aproxima(tipo, 1)
		var testa_ := aproxima(tipo, 2)
		print("DISTÂNCIA ", tipo, ": ", snappedf(sem, 0.01), " / ", snappedf(corpo, 0.01), " / ", snappedf(testa_, 0.01))
		confere(corpo < 6.0 and testa_ < 6.0, tipo + " avança sob rajada contínua")
	j.armas[0] = j.nova_arma(0, "escopeta", "")
	e = alvo("dado")
	for i in 9: j.fere(e, 0.01, false, "", e.p + Vector3.UP, true)
	confere(is_equal_approx(e.impacto, 0.4), "nove chumbinhos equivalem ao acúmulo de um disparo")
	confere(e.v.length() > 3.5, "escopeta conserva impacto de uma salva")
	j.armas[0] = j.nova_arma(0, "smg", "")
	e = alvo("dado"); e.id = 1
	j.rede.ativo = true; j.rede.anfitriao = true
	j.rede.r_alvo = e.p + Vector3(0, 0, -2)
	j.rede._trata({t = "h", i = 1, d = 0.01, v = false, el = "", p = [e.p.x, e.p.y + 1, e.p.z], b = true, arma = "revolver"})
	confere(is_equal_approx(e.v.y, 2.4), "acerto do convidado usa sua arma e posição")
	confere(not j.rede.autor, "autoria do dano remoto restaurada")
	e = alvo("dado"); e.id = 2
	j.rede.r_arma = "escopeta"
	j.rede.r_alvo = e.p + Vector3(0, 0, -2)
	j.rede._trata({t = "h", i = 2, d = 0.01, v = false, el = "", p = [e.p.x, e.p.y + 1, e.p.z], b = true})
	confere(is_equal_approx(e.impacto, 0.4 / 9.0), "mensagem antiga sem arma usa o último estado do parceiro")
	j.rede.ativo = false; j.rede.anfitriao = false
	print("TOTAL DE FALHAS: ", falhas)
	j.queue_free()
	quit(1 if falhas > 0 else 0)
