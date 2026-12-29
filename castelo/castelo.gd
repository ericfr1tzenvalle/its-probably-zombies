extends RefCounted
## Carrega o salão, junta as peças por material e acha as velas.
static func monta() -> Dictionary:
	var n: Node3D = load("res://salao.glb").instantiate()
	var junta := {}; var mats := {}; var velas := {}
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if str(mi.name).to_lower().begins_with("dracula"): continue
		var x := mi.transform; var p := mi.get_parent()
		while p != n: x = p.transform * x; p = p.get_parent()
		for s in mi.mesh.get_surface_count():
			var m: BaseMaterial3D = mi.mesh.surface_get_material(s); var nome := str(m.resource_name)
			if not junta.has(nome): var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); junta[nome] = st; mats[nome] = m
			junta[nome].append_from(mi.mesh, s, x)
			if nome.ends_with("cera"):
				if not velas.has(nome): velas[nome] = []
				for v in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					var q: Vector3 = x * v; var achou := false
					for gr in velas[nome]:
						if (gr[0] / gr[1]).distance_to(q) < 1.6: gr[0] += q; gr[1] += 1; gr[2] = maxf(gr[2], q.y); achou = true; break
					if not achou: velas[nome].append([q, 1, q.y])
	var lz: Array[Vector4] = []; var lc: Array[Vector3] = []
	for nome in velas:
		var alc := 22.0 if nome.begins_with("lustre") else 9.5 if nome.begins_with("candelabro") else 9.0
		var forca := 0.55 if nome.begins_with("lustre") else 1.9
		for gr in velas[nome]:
			var c: Vector3 = gr[0] / gr[1]; lz.append(Vector4(c.x, gr[2] + 0.3, c.z, alc)); lc.append(Vector3(1.0, 0.66, 0.42) * forca)
	var chamas := lz.size()
	for i in 7:
		var a := deg_to_rad(-60.0 + i * 20.0); lz.append(Vector4(sin(a) * 23.0, 11.0, -cos(a) * 23.0 - 14.0, 17.0)); lc.append(Vector3(0.05, 0.035, 0.11))
	n.free()
	return {junta = junta, mats = mats, lz = lz, lc = lc, chamas = chamas}
