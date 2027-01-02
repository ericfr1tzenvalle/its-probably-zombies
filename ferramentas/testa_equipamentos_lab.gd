extends SceneTree
const N := ["capsula_inteira", "capsula_quebrada", "computador_cientifico", "reator_central"]
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var total := 0
	for i in N.size():
		var nome: String = N[i]
		var a = load("res://assets/lab/equipamentos/cenas/%s.tscn" % nome).instantiate()
		root.add_child(a)
		await process_frame
		assert(a._pecas.size() > 0, "sem peças móveis: "+nome)
		var tri := 0
		for n in a.find_children("*", "MeshInstance3D", true, false):
			for s in n.mesh.get_surface_count():
				var dados: Array = n.mesh.surface_get_arrays(s)
				tri += dados[Mesh.ARRAY_INDEX].size()/3 if dados[Mesh.ARRAY_INDEX] != null else dados[Mesh.ARRAY_VERTEX].size()/3
		assert(tri < 5000)
		a.liga(false)
		assert(not a.energia)
		a.liga(true)
		assert(a.energia)
		for p in a._pecas:
			assert(is_instance_valid(p.no))
		print(nome, ": ", tri, " triângulos; ", a._pecas.size(), " peças animáveis")
		total += tri
		a.queue_free()
		await process_frame
	print("TOTAL ", total)
	quit()
