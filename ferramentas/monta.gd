# Refaz as malhas, as texturas e a cena do mapa a partir de res://dados (vindos do jogo web).
# Uso: godot --headless --path . --script res://ferramentas/monta.gd
extends SceneTree
const NOMES := ["Comum", "Centro", "Mata", "Cripta", "Usina", "Laboratorio", "Base"]
func _init() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dados/dados.json"))
	var f := FileAccess.get_file_as_bytes("res://dados/malhas.bin").to_float32_array(); var malha := {}
	for k in j.malhas:
		var nm: String = j.malhas[k][0]; var n := int(j.malhas[k][1]); var o := int(j.malhas[k][2]); var v := PackedVector3Array(); var no := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); var cu := PackedFloat32Array()
		for w in n:
			var q: int = o + (w - w % 3 + [0, 2, 1][w % 3]) * 12; v.append(Vector3(f[q], f[q + 1], f[q + 2])); no.append(Vector3(f[q + 3], f[q + 4], f[q + 5])); uv.append(Vector2(f[q + 9], f[q + 10])); u2.append(Vector2(f[q + 11], 0)); cu.append_array([f[q + 6], f[q + 7], f[q + 8]])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = no; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_TEX_UV2] = u2; a[Mesh.ARRAY_CUSTOM0] = cu
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); m.resource_name = nm; var c := "res://assets/malhas/%s.res" % nm; ResourceSaver.save(m, c, ResourceSaver.FLAG_COMPRESS); m.take_over_path(c); malha[int(k)] = m
	for g in ["texturas", "zumbis"]:
		var p := PackedImages.new()
		for t in j[g]: var im := Image.load_from_file(ProjectSettings.globalize_path("res://fontes/texturas/%s.png" % t)); im.convert(Image.FORMAT_RGBA8); im.generate_mipmaps(); p.imagens.append(im)
		ResourceSaver.save(p, "res://assets/%s.res" % g, ResourceSaver.FLAG_COMPRESS)
	var ef := PackedImages.new()
	for k in j.efeitos:
		var tira := Image.load_from_file(ProjectSettings.globalize_path("res://fontes/efeitos/%s.png" % k)); tira.convert(Image.FORMAT_RGBA8)
		for i in int(j.efeitos[k][1]): var q := tira.get_region(Rect2i(i * 128, 0, 128, 128)); q.generate_mipmaps(); ef.imagens.append(q)
	ResourceSaver.save(ef, "res://assets/efeitos.res", ResourceSaver.FLAG_COMPRESS)
	var sb := PackedImages.new(); for s in j.sombras: var im := Image.load_from_file(ProjectSettings.globalize_path("res://fontes/sombra%d.png" % int(s[0]))); im.convert(Image.FORMAT_RG8); sb.imagens.append(im)
	ResourceSaver.save(sb, "res://assets/sombras.res", ResourceSaver.FLAG_COMPRESS)
	var on := FileAccess.get_file_as_bytes("res://dados/instancias_on.bin").to_float32_array(); var off := FileAccess.get_file_as_bytes("res://dados/instancias_off.bin").to_float32_array()
	var mundo := ShaderMaterial.new(); mundo.shader = load("res://shaders/mundo.gdshader"); var cont := ShaderMaterial.new(); cont.shader = load("res://shaders/contorno.gdshader"); mundo.next_pass = cont; ResourceSaver.save(mundo, "res://assets/mundo.tres"); mundo = load("res://assets/mundo.tres")
	var r := Node3D.new(); r.name = "Mapa"; r.set_script(load("res://scripts/mapa.gd")); var gs := []
	for n in NOMES: var g := Node3D.new(); g.name = n; r.add_child(g); g.owner = r; gs.append(g)
	for e in j.inst_off:
		var n := int(e[2]); var a := int(e[3]) / 24 * 20; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = malha[int(e[1])]; mm.instance_count = n; mm.buffer = off.slice(a, a + n * 20)
		var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.name = j.malhas[str(int(e[1]))][0]; i.material_override = mundo; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var lig := on.slice(a, a + n * 20); if lig != off.slice(a, a + n * 20): i.set_meta("ligado", lig)
		gs[int(e[0])].add_child(i); i.owner = r
	var ps := PackedScene.new(); ps.pack(r); print("mapa: ", ResourceSaver.save(ps, "res://cenas/mapa.scn", ResourceSaver.FLAG_COMPRESS), " malhas: ", malha.size()); quit()
