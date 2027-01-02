## Valida a carga das 24 cenas, texturas, recortes e relevos importados.
## godot --headless --path . --script res://ferramentas/testa_decor_lab.gd
extends SceneTree

const BASE := "res://assets/lab/decor/"

func _init() -> void:
	var cena := load(BASE + "catalogo.tscn") as PackedScene
	if not cena:
		push_error("Catálogo não encontrado")
		quit(1)
		return
	var catalogo := cena.instantiate()
	var total := 0
	var pecas := 0
	var planos := 0
	var relevos := 0
	var animadas := 0
	var decor = load("res://scripts/laboratorio_decor.gd")
	for no in catalogo.get_children():
		if not no.has_meta("triangulos"):
			continue
		pecas += 1
		var frente := no.get_node_or_null("Pintura") as MeshInstance3D
		if not frente or not frente.mesh or not frente.material_override:
			falha(catalogo, "%s está sem pintura" % no.name)
			return
		if no.has_meta("animacao"):
			var mat := frente.material_override as ShaderMaterial
			if not mat or not mat.shader or not mat.get_shader_parameter("tex") or not mat.resource_local_to_scene:
				falha(catalogo, "%s está sem shader animado e textura local" % no.name)
				return
			if int(mat.get_shader_parameter("modo")) != int(no.get_meta("animacao")):
				falha(catalogo, "%s: modo de animação incorreto" % no.name)
				return
			# O estado de energia deve ser reversível e independente por instância.
			if not decor.energia(no, false) or float(mat.get_shader_parameter("energia")) != 0.0 or not decor.energia(no, true) or float(mat.get_shader_parameter("energia")) != 1.0:
				falha(catalogo, "%s: alternância de energia falhou" % no.name)
				return
			animadas += 1
		else:
			var mat := frente.material_override as StandardMaterial3D
			if not mat or not mat.albedo_texture or mat.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
				falha(catalogo, "%s está sem recorte alfa" % no.name)
				return
		var medida: Vector3 = no.get_meta("dimensoes_m")
		var tri := frente.mesh.get_faces().size() / 3
		var lado := no.get_node_or_null("Volume") as MeshInstance3D
		if medida.z > 0.0:
			if not lado or not lado.mesh:
				falha(catalogo, "%s está sem volume" % no.name)
				return
			var aabb := lado.mesh.get_aabb()
			if absf(aabb.size.z - medida.z) > 0.002 or absf(aabb.position.z) > 0.002:
				falha(catalogo, "%s: dimensão do relevo inválida %s" % [no.name, aabb])
				return
			tri += lado.mesh.get_faces().size() / 3
			relevos += 1
		else:
			planos += 1
		if tri != int(no.get_meta("triangulos")):
			falha(catalogo, "%s: contagem inválida (%d)" % [no.name, tri])
			return
		total += tri
		print("OK %s: %d tri" % [no.name, tri])
	var sala := Node3D.new()
	var teste: Node3D = decor.parede(sala, "caixa_eletrica", 30.0, 5.1)
	if not teste or not is_equal_approx(teste.position.y, 5.1) or teste.position.length() < 11.0:
		sala.free()
		falha(catalogo, "Falha no auxiliar de posicionamento na parede")
		return
	var teste_teto: Node3D = decor.teto(sala, "exaustor_circular", 1.0, 2.0, 8.8, 30.0)
	if not teste_teto or teste_teto.basis.z.normalized().dot(Vector3.DOWN) < 0.999 or not is_equal_approx(teste_teto.position.y, 8.788):
		sala.free()
		falha(catalogo, "Falha no auxiliar de posicionamento no teto")
		return
	var outro: Node3D = decor.parede(sala, "caixa_eletrica", 60.0, 5.1)
	decor.energia(teste, false)
	var outro_mat := (outro.get_node("Pintura") as MeshInstance3D).material_override as ShaderMaterial
	if float(outro_mat.get_shader_parameter("energia")) != 1.0:
		sala.free()
		falha(catalogo, "Material animado compartilhando energia entre instâncias")
		return
	sala.free()
	catalogo.free()
	if pecas != 24 or planos != 4 or relevos != 20 or animadas != 8 or total > 2500:
		push_error("Catálogo inválido: %d peças, %d planos, %d relevos, %d tri" % [pecas, planos, relevos, total])
		quit(1)
		return
	print("OK: %d peças (%d planos, %d relevos), %d animadas, %d triângulos" % [pecas, planos, relevos, animadas, total])
	quit(0)

func falha(no: Node, mensagem: String) -> void:
	no.free()
	push_error(mensagem)
	quit(1)
