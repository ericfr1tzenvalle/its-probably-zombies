extends Node3D
# Viatura: troca a camada de textura do carro e faz a lâmpada do teto piscar (sem jogar luz no cenário).
var D; var lamp: Array[StandardMaterial3D] = []; var ang := 0.0; var pos := Vector3.ZERO
const COR := [Color(1.0, 0.06, 0.1), Color(0.1, 0.6, 1.0)]
func monta(mapa: Node3D) -> void:
	var camada: int = load("res://assets/texturas.res").imagens.size() - 1
	for no: MultiMeshInstance3D in mapa.find_children("*", "MultiMeshInstance3D", true, false):
		if not no.multimesh.mesh.resource_path.ends_with("/police.res"): continue
		var mm: MultiMesh = no.multimesh.duplicate(); no.multimesh = mm
		for k in mm.instance_count: mm.set_instance_custom_data(k, Color(camada, -1, 0, 0))
		var x: Transform3D = mm.get_instance_transform(0)
		var t := x; var p: Node = no
		while p != mapa: t = (p as Node3D).transform * t; p = p.get_parent()
		pos = t.origin
		for lado in 2: # metade vermelha e metade azul em cima do giroflex do modelo
			var mi := MeshInstance3D.new(); var cx := BoxMesh.new(); cx.size = Vector3(0.11, 0.026, 0.042); mi.mesh = cx
			var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mi.material_override = m; lamp.append(m)
			mi.transform = x * Transform3D(Basis.IDENTITY, Vector3(-0.058 if lado == 0 else 0.058, 0.306, -0.045))
			no.add_child(mi)
		break
	mapa.add_child(self)
func _process(dt: float) -> void:
	ang = fmod(ang + dt * 8.0, TAU)
	for i in lamp.size(): lamp[i].albedo_color = COR[i] if (cos(ang) >= 0) == (i == 0) else COR[i].darkened(0.7)
