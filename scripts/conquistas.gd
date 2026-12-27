extends Node
## Conquistas: contadores guardados no aparelho. soma("abates") conta; recorde("onda", 10) guarda o maior valor.
signal ganhou(c: Array)
const L := [ # id, nome, o que fazer, contador, meta, ícone do HUD
	["primeira", "Primeiro sangue", "Derrube um zumbi", "abates", 1, "caveira"], ["cem", "Coveiro", "Derrube 100 zumbis", "abates", 100, "caveira"], ["mil", "Extinção", "Derrube 1.000 zumbis", "abates", 1000, "caveira"],
	["testa50", "Bem na testa", "50 tiros na testa que matam", "testa", 50, "b_atirar"], ["testa500", "Decapitador", "500 tiros na testa que matam", "testa", 500, "b_atirar"],
	["onda5", "Aguentou", "Vença a onda 5", "onda", 5, "coracao"], ["onda10", "Teimoso", "Vença a onda 10", "onda", 10, "coracao"], ["onda20", "Imortal", "Vença a onda 20", "onda", 20, "coracao"], ["ileso", "Nem encostou", "Vença uma onda sem levar dano, da 3 em diante", "ileso", 1, "coracao"],
	["chefe", "Caiu o grandão", "Derrube um chefe", "chefes", 1, "caveira"], ["chefe5", "Matador de gigante", "Derrube 5 chefes", "chefes", 5, "caveira"],
	["luz", "Faça-se a luz", "Ligue a energia", "energia", 1, "vantagem3"], ["mapa", "Turista", "Visite as 8 áreas numa partida", "areas", 8, "vantagem2"], ["vant4", "Completo", "Tenha as 4 vantagens de uma vez", "vantagens", 4, "vantagem0"],
	["turbo1", "Turbinado", "Turbine uma arma", "turbinadas", 1, "bala"], ["turbo3", "No talo", "Leve uma arma ao nível 3", "nivel", 3, "bala"], ["arsenal", "Colecionador", "Use as 12 armas", "arsenal", 12, "bala"], ["lendaria", "Dourou", "Pegue uma arma lendária", "lendarias", 1, "bala"],
	["jackpot", "Jackpot", "Tire 7, 7, 7 no caça-níquel", "jackpot", 1, "moeda"], ["verde", "No verde", "Ganhe apostando no verde", "verde", 1, "moeda"], ["rico", "Cofre cheio", "Junte $15.000", "grana", 15000, "moeda"], ["altar", "Doador de sangue", "Aposte 10 vezes no altar", "altar", 10, "coracao"],
	["frito", "Churrasco", "Frite 25 na armadilha elétrica", "frito", 25, "vantagem3"], ["combo", "Boliche", "Derrube 5 com uma explosão", "combo", 5, "b_granada"], ["volta", "Hoje não", "Caia e volte 3 vezes", "voltas", 3, "coracao"]]
var n := {}
var feitas := {}
var _sujo := 0.0
func _ready() -> void:
	var f := ConfigFile.new()
	if f.load("user://conquistas.cfg") == OK: n = f.get_value("c", "n", {}); feitas = f.get_value("c", "feitas", {})
func soma(k: String, q := 1) -> void: n[k] = int(n.get(k, 0)) + q; _ve(k)
func recorde(k: String, v: int) -> void:
	if v > int(n.get(k, 0)): n[k] = v; _ve(k)
func marca(k: String, item: String) -> void: # conta itens diferentes
	var d: Dictionary = n.get(k + "_", {})
	if not d.has(item): d[item] = 1; n[k + "_"] = d; recorde(k, d.size())
func _ve(k: String) -> void:
	_sujo = maxf(_sujo, 2.0)
	for c in L:
		if c[3] == k and not feitas.has(c[0]) and int(n[k]) >= c[4]: feitas[c[0]] = 1; _sujo = 0.1; ganhou.emit(c)
func _process(dt: float) -> void:
	if _sujo > 0:
		_sujo -= dt
		if _sujo <= 0: var f := ConfigFile.new(); f.set_value("c", "n", n); f.set_value("c", "feitas", feitas); f.save("user://conquistas.cfg")
