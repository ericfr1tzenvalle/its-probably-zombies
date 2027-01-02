extends RefCounted
# A missão do portal: só monta as linhas da lista a partir do estado da partida.
# Cada peça: 0 no mapa (lugar aleatório), 1 na mão, 3 na máquina.

# cada linha: [texto, feito]
static func linhas(j) -> Array:
	if not j.energia:
		return [["Pegar a bateria" if j.bateria else "Achar a bateria", j.bateria > 0], ["Ligar o gerador no Ferro-velho", false]]
	if not j.doutor: return [["Ligar a energia", true], ["Achar o Doutor no Laboratório", false]]
	if j.portal: return [["Entrar no portal", false]]
	if j.pecas == [3, 3, 3]: return [["Ligar a máquina no Laboratório", false]]
	var achadas := 0
	for p in j.pecas:
		if p > 0: achadas += 1
	var l := [["Achar as peças %d/3" % achadas, achadas == 3]]
	if j.pecas.has(1): l.append(["Levar ao Doutor", false])
	return l
