extends SceneTree
## godot --headless --path . --script res://ferramentas/teste_colisao_veiculos.gd
func _initialize() -> void:
	call_deferred("testa")
func testa() -> void:
	var dados = root.get_node("D")
	var fis = load("res://scripts/fisica.gd").new()
	fis.monta(dados.t.DOORS.duplicate(true))
	var falhas := 0
	if dados.col_veiculos.size() != 9:
		push_error("Veículos sem triângulos"); falhas += 1
	var v: Dictionary = dados.col_veiculos[0]
	for caso in [[-0.42, 0.30, false], [0.42, 0.30, false], [-0.42, 0.10, true], [0.42, 0.10, true], [0.0, 0.20, true]]:
		var o: Vector3 = v.t * Vector3(-0.42, caso[1], caso[0])
		var fim: Vector3 = v.t * Vector3(0.42, caso[1], caso[0])
		var d := (fim - o).normalized()
		var h: Array = fis.raio(o, d, o.distance_to(fim))
		var bloqueou: bool = h[1] != null
		print("VIATURA z=", caso[0], " y=", caso[1], " bloqueou=", bloqueou, " esperado=", caso[2])
		if bloqueou != caso[2]: falhas += 1
	# As nove geometrias continuam sólidas onde existe carroceria.
	for carro in dados.col_veiculos:
		var caixa: AABB = carro.aabb
		var a: Vector3 = carro.t * Vector3(caixa.position.x - 0.2, caixa.position.y + caixa.size.y * 0.3, caixa.get_center().z)
		var b: Vector3 = carro.t * Vector3(caixa.end.x + 0.2, caixa.position.y + caixa.size.y * 0.3, caixa.get_center().z)
		var h: Array = dados.VEICULOS.raio(carro, a, (b - a).normalized(), a.distance_to(b))
		print("VEÍCULO ", carro.nome, " bloqueio real ", not h.is_empty())
		if h.is_empty(): falhas += 1
	print("TOTAL DE FALHAS: ", falhas)
	quit(falhas)
