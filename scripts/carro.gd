extends Node3D
# Viatura com a sirene ligada: troca a camada de textura do carro e gira a luz vermelha e azul em volta.
var D; var mat: ShaderMaterial; var lamp: Array[MeshInstance3D] = []; var ang := 0.0; var pos := Vector3.ZERO
var carro: MultiMeshInstance3D; var inst := Transform3D.IDENTITY
func monta(mapa: Node3D) -> void:
	mat = load("res://assets/mundo.tres")
	var camada: int = load("res://assets/texturas.res").imagens.size() - 1
	for no: MultiMeshInstance3D in mapa.find_children("*", "MultiMeshInstance3D", true, false):
		if not no.multimesh.mesh.resource_path.ends_with("/police.res"): continue
		var mm: MultiMesh = no.multimesh.duplicate(); no.multimesh = mm
		for k in mm.instance_count: mm.set_instance_custom_data(k, Color(camada, -1, 0, 0))
		carro = no; inst = mm.get_instance_transform(0)
		break
	mapa.add_child(self)
func _liga() -> void: # posição no mundo, já com a escala do mapa
	pos = carro.global_transform * inst.origin
	var yaw := inst.basis.get_euler().y
	for lado in [-1, 1]:
		var mi := MeshInstance3D.new(); var cx := BoxMesh.new(); cx.size = Vector3(0.28, 0.12, 0.18); mi.mesh = cx
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1, 0.1, 0.15) if lado < 0 else Color(0.15, 0.45, 1); mi.material_override = m
		carro.get_parent().add_child(mi); lamp.append(mi)
		mi.global_position = pos + Vector3(cos(yaw), 0, -sin(yaw)) * 0.22 * lado + Vector3(0, 1.36, 0); mi.rotation.y = yaw
func gira(a: float) -> void:
	ang = a
	mat.set_shader_parameter("sir", Vector4(pos.x, 2.2, pos.z, 11.0)); mat.set_shader_parameter("sir_ang", ang)
	lamp[0].visible = cos(ang) >= 0; lamp[1].visible = not lamp[0].visible
func _process(dt: float) -> void:
	if carro == null or not carro.is_inside_tree(): return
	if lamp.is_empty(): _liga()
	gira(fmod(ang + dt * 6.0, TAU))
