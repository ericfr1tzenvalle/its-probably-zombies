extends SceneTree
## godot --headless --path . --script res://ferramentas/teste_p2.gd
var falhas := 0
var testes := 0
func _initialize() -> void: call_deferred("testa")
func confere(ok: bool, nome: String) -> void:
	testes += 1
	if not ok: falhas += 1; push_error("FALHOU: " + nome)
func testa() -> void:
	seed(42)
	var j = load("res://scripts/jogo.gd").new()
	var dados = root.get_node("D")
	var plano = j.plano
	j.rede = j.REDE.new(j)
	j.portas = dados.t.DOORS.duplicate(true); j.fis = load("res://scripts/fisica.gd").new(); j.fis.monta(j.portas)
	for onda in range(1, 6):
		confere(is_equal_approx(j.ONDAS.dano_inimigo(onda), 1.56 * (1 + onda * 0.045)), "dano inicial preservado")
	for onda in range(1, 100):
		confere(j.ONDAS.dano_inimigo(onda + 1) >= j.ONDAS.dano_inimigo(onda), "dano monotônico")
		confere(j.ONDAS.atraso_cura(onda + 1) >= j.ONDAS.atraso_cura(onda), "atraso monotônico")
		confere(j.ONDAS.taxa_cura(onda + 1) <= j.ONDAS.taxa_cura(onda), "cura monotônica")
	confere(is_equal_approx(j.ONDAS.dano_inimigo(100), 1.56 * 2.6), "dano limitado")
	confere(is_equal_approx(j.ONDAS.atraso_cura(100), 6.0) and is_equal_approx(j.ONDAS.taxa_cura(100), 12.0), "cura limitada")
	j.onda = 1; j.espera = 0; j.hp = 40; j.hpm = 100; j.ferido = 5.5; j.cura_passiva(1)
	confere(is_equal_approx(j.hp, 62.0), "primeiras ondas curam como antes")
	j.onda = 12; j.hp = 40; j.ferido = 5.5; j.cura_passiva(1)
	confere(is_equal_approx(j.hp, 40.0), "onda avançada não cura cedo")
	j.ferido = 7; j.cura_passiva(1); confere(is_equal_approx(j.hp, 52.0), "onda avançada cura 12 por segundo")
	j.espera = 8; j.hp = 40; j.ferido = 7; j.cura_passiva(1); confere(is_equal_approx(j.hp, 62.0), "entre ondas cura normal")
	j.hp = 95; j.cura_passiva(1); confere(is_equal_approx(j.hp, 100.0), "vida máxima respeitada")
	var e = j.Zumbi.new(); e.d = {dmg = 17}
	confere(is_equal_approx(j.N.dano_de(j, e), 17 * j.ONDAS.dano_inimigo(j.onda)), "especiais usam a mesma progressão")
	var candidatas := [[10.0, ["queda", 10, 0, 10, 0]], [10.0, ["queda", -10, 0, -10, 0]], [10.0, ["queda", 0, 10, 0, 10]], [10.0, ["queda", 0, -10, 0, -10]]]
	var b: Array = j.ONDAS.escolhe_entrada(candidatas, Vector2.ZERO, [Vector2(10,0)], "viralata")
	confere(b[3] == -10, "segundo inimigo vem pelo lado oposto")
	b = j.ONDAS.escolhe_entrada(candidatas, Vector2.ZERO, [Vector2(10,0), Vector2(-10,0)], "carta")
	confere(b[3] == 0, "terceiro ocupa outro ângulo")
	confere(j.ONDAS.escolhe_entrada([], Vector2.ZERO, [], "ficha").is_empty(), "fallback vazio")
	j.onda = 4; j.zona = 0; j.P = Vector3(0,0,15)
	for i in range(3): j.entrada_esquadrao("viralata")
	confere(plano.pontos.size() == 3, "histórico de entradas acompanha grupo")
	confere(plano.pontos[0] != plano.pontos[1] and plano.pontos[1] != plano.pontos[2] and plano.pontos[0] != plano.pontos[2], "evita entradas repetidas no mapa real")
	for p in plano.pontos: confere(p.distance_to(Vector2(j.P.x,j.P.z)) >= 6.5, "distância segura")
	plano.novo_esquadrao(); confere(plano.pontos.is_empty(), "respiro limpa histórico")
	j.rede.ativo = true; j.rede.r_alvo = Vector3(0,0,8); j.rede.r_zona = 0
	for i in range(3): j.entrada_esquadrao("carta")
	for p in plano.pontos: confere(p.distance_to(Vector2(0,15)) >= 6.5 and p.distance_to(Vector2(0,8)) >= 6.5, "coop: não nasce perto de nenhum dos dois")
	j.rede.ativo = false; j.N.prepara()
	plano.monta(4, 12, -1); var antes: int = plano.fila.size()
	j.faltam = 12; j.nasce_do_plano()
	confere(j.Z.size() == 1 and j.faltam == 11 and plano.fila.size() == antes - 1, "spawn real conserva fila, quantidade e ritmo")
	confere(is_equal_approx(j.Z[0].ent[3], plano.pontos[0].x) and is_equal_approx(j.Z[0].ent[4], plano.pontos[0].y), "spawn real usa entrada escolhida")
	plano.fila = ["|"]; j.nasce_do_plano()
	confere(j.faltam == 11 and plano.pontos.is_empty() and j.Z.size() == 1, "respiro não cria zumbi extra")
	var con = root.get_node("Con")
	var ach: Array = con.L.filter(func(c): return c[0] == "vip_sem_ingresso")[0]
	var fonte: Font = load("res://fonte/Jersey10-Regular.ttf")
	confere(fonte.get_string_size(ach[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x <= 210, "descrição cabe no menu")
	for linha in ach[6]: confere(fonte.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x <= 400, "fala cabe no aviso")
	confere(ach[3] == "pulo_portao" and ach[4] == 1, "conquista preserva progresso anterior")
	print("TOTAL: ", testes, " | FALHAS: ", falhas)
	j.free()
	quit(1 if falhas else 0)
