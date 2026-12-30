extends RefCounted
## O padrão das ondas: esquadrões com respiro entre eles e ondas especiais em número certo (igual para
## todo mundo). A única leitura do jogador é o evento "Adaptar", avisado antes e valendo uma onda só.
const ADAPTAR := 16
const ESQUADROES := [ # [onda em que aparece, quem vem junto]
	[1, ["ficha", "ficha", "dado"]], [1, ["dado", "dado", "ficha"]], [2, ["dado", "ficha", "carta"]], [2, ["viralata", "viralata", "viralata"]],
	[3, ["catador", "ficha", "ficha"]], [3, ["bola8", "bola8", "dado"]], [4, ["garcom", "garcom", "dado"]], [4, ["borracheiro", "carta", "carta"]], [4, ["caca", "ficha"]],
	[5, ["dj", "viralata", "viralata"]], [6, ["soldador", "carta", "carta"]], [7, ["guindaste", "dado", "dado"]]]
const ESPECIAL := {
	matilha = ["Matilha", "Vêm em bando e vêm rápido", [["viralata", "viralata", "viralata"], ["viralata", "viralata", "ficha"]]],
	blecaute = ["Blecaute", "As luzes caíram", []],
	pesados = ["Pesados", "Poucos, mas aguentam muito", [["borracheiro", "carta"], ["soldador", "carta"], ["caca", "ficha"]]]}
const LICAO := { # o que o "Adaptar" aprendeu: [aviso, esquadrões]
	parado = ["Você fica parado: vão te desalojar", [["carta", "carta", "catador"], ["borracheiro", "carta"]]],
	testa = ["Você mira na testa: protegeram a cabeça", []],
	perto = ["Você luta de perto: vão atirar de longe", [["carta", "carta", "garcom"], ["carta", "carta", "ficha"]]],
	correndo = ["Você não para quieto: ficaram mais rápidos", [["viralata", "viralata", "ficha"], ["ficha", "ficha", "dado"]]]}
const MINIMO := {viralata = 2, catador = 3, bola8 = 3, garcom = 4, borracheiro = 4, caca = 4, dj = 5, soldador = 6, guindaste = 7}

var fila := []
var licao := ""
var tempo := 0.0
var andou := 0.0
var abates := 0
var testas := 0
var dist := 0.0

# P2: mantém a introdução acessível; pressão cresce aos poucos depois da onda 3.
static func dano_inimigo(onda: int) -> float:
	var comum := minf(1.4, maxf(0, onda) * 0.045)
	var extra := minf(0.2, maxf(0, onda - 5) * 0.012)
	return 1.56 * (1.0 + comum + extra)

static func atraso_cura(onda: int) -> float:
	return lerpf(4.5, 6.0, clampf((onda - 2) / 10.0, 0, 1))

static func taxa_cura(onda: int) -> float:
	return lerpf(22.0, 12.0, clampf((onda - 2) / 10.0, 0, 1))

# Memória espacial apenas do esquadrão atual, não muda o número ou composição.
var pontos: Array[Vector2] = []
var alvo_remoto := false
func novo_esquadrao() -> void: pontos.clear(); alvo_remoto = false

static func escolhe_entrada(candidatas: Array, alvo: Vector2, usadas: Array, tipo: String) -> Array:
	if candidatas.is_empty(): return []
	var l := candidatas.duplicate()
	l.sort_custom(func(a,b): return a[0] < b[0])
	l = l.slice(0, 7)
	# Mantém a variedade do primeiro inimigo de cada grupo.
	if usadas.is_empty(): return l.pick_random()[1]
	var melhor: Array = []; var nota := -INF
	var longo := tipo in ["carta", "garcom", "borracheiro", "soldador"]
	for c in l:
		var p := Vector2(c[1][3], c[1][4]); var dir := (p - alvo).normalized()
		var separacao := PI; var distancia := INF
		for u: Vector2 in usadas:
			separacao = minf(separacao, absf(dir.angle_to((u - alvo).normalized())))
			distancia = minf(distancia, p.distance_to(u))
		# Prioriza ângulos distintos e entradas não repetidas, sem chamar zumbis de longe demais.
		var score := separacao * 3.0 + minf(distancia, 5.0) * 0.25 - absf(float(c[0]) - (15.0 if longo else 10.0)) * 0.12
		if distancia < 0.5: score -= 10.0
		if score > nota: nota = score; melhor = c[1]
	return melhor

static func especial(onda: int) -> String:
	if onda % 5 == 3: return "matilha"
	if onda % 5 == 4: return "blecaute"
	if onda % 5 == 1 and onda > 5: return "pesados"
	return ""

## Nome do que vem por aí, para avisar antes: chefe, onda especial ou nada.
static func proxima(onda: int) -> String:
	if onda % 5 == 0: return "Chefe"
	var e := especial(onda)
	return ESPECIAL[e][0] if e != "" else ""

func zera() -> void: tempo = 0.0; andou = 0.0; abates = 0; testas = 0; dist = 0.0

func aprende() -> String:
	if tempo > 5 and andou / tempo < 1.6: return "parado"
	if abates >= 5 and float(testas) / abates > 0.45: return "testa"
	if abates >= 5 and dist / abates < 6.0: return "perto"
	return "correndo"

func _grupos(onda: int) -> Array:
	if licao != "" and LICAO[licao][1].size(): return LICAO[licao][1]
	var e := especial(onda)
	if e != "" and ESPECIAL[e][2].size(): return ESPECIAL[e][2]
	return ESQUADROES.filter(func(g): return onda >= g[0]).map(func(g): return g[1])

## Monta a fila da onda; "|" é o respiro entre um esquadrão e outro.
func monta(onda: int, quantos: int, evento: int) -> void:
	licao = aprende() if evento == ADAPTAR else ""
	fila = []; zera(); novo_esquadrao()
	var grupos := _grupos(onda); var n := 0
	if onda % 5 == 0: fila.append_array(["ficha", "carta", "ficha", "|"]); n = 3 # escolta do chefe
	while n < quantos:
		for k in grupos.pick_random():
			fila.append(k if onda >= MINIMO.get(k, 1) else "ficha"); n += 1
		fila.append("|")
