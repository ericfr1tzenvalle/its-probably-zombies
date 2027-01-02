## Gera os relevos OBJ e as cenas TSCN (formato 3, compatível com Godot 4.5).
## Após importar os PNGs: godot --headless --path . --script res://ferramentas/gera_decor_lab.gd
## Depois, reimporte os OBJ na IDE antes de abrir o catálogo.
extends SceneTree

const BASE := "res://assets/lab/decor/"
const ANIMADOS := {
	"caixa_eletrica": 1, "painel_analogico": 2, "exaustor_circular": 3,
	"luminaria_suspensa": 4, "monitor_crt": 5, "terminal_acesso": 6,
	"suporte_amostras": 7, "medidor_cientifico": 8,
}
# nome, largura em metros, profundidade em metros, cor lateral, folha
const ITENS := [
	["grelha_ventilacao", 1.02, 0.0, "#344835", 1],
	["caixa_eletrica", 0.90, 0.12, "#344835", 1],
	["tubo_u_valvula", 0.95, 0.095, "#79462f", 1],
	["painel_analogico", 1.12, 0.10, "#344835", 1],
	["cabos_curvos", 1.18, 0.045, "#302637", 1],
	["placa_perigo", 0.66, 0.0, "#55402b", 1],
	["tubo_vertical", 0.45, 0.10, "#79462f", 2],
	["tubo_horizontal", 0.96, 0.10, "#344835", 2],
	["coto_90", 0.88, 0.10, "#79462f", 2],
	["juncao_t", 1.02, 0.10, "#344835", 2],
	["tubo_registro", 1.13, 0.11, "#79462f", 2],
	["tubos_manometro", 1.08, 0.09, "#79462f", 2],
	["exaustor_circular", 0.96, 0.07, "#344835", 3],
	["duto_reto", 1.32, 0.14, "#454054", 3],
	["duto_cotovelo", 1.05, 0.12, "#344835", 3],
	["luminaria_suspensa", 0.74, 0.12, "#67333b", 3],
	["eletrocalha", 1.34, 0.07, "#454054", 3],
	["suporte_x", 0.92, 0.055, "#344835", 3],
	["monitor_crt", 1.02, 0.16, "#344835", 4],
	["terminal_acesso", 0.67, 0.09, "#344835", 4],
	["placa_biorrisco", 0.66, 0.0, "#55402b", 4],
	["placa_saida", 1.04, 0.0, "#344835", 4],
	["suporte_amostras", 1.02, 0.10, "#454054", 4],
	["medidor_cientifico", 0.86, 0.10, "#67333b", 4],
]

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BASE + "malhas"))
	var total := 0
	var ext := ""
	var instancias := ""
	var colunas := 6
	var linhas := ceili(float(ITENS.size()) / colunas)
	for i in ITENS.size():
		var e: Array = ITENS[i]
		var nome: String = e[0]
		var largura: float = e[1]
		var prof: float = e[2]
		var tex := BASE + "texturas/%s.png" % nome
		var img := Image.load_from_file(ProjectSettings.globalize_path(tex))
		if img == null or img.is_empty():
			push_error("PNG inválido: " + tex)
			quit(1)
			return
		var altura := largura * float(img.get_height()) / float(img.get_width())
		var tris := 2
		if prof > 0.0:
			var forma := _relevo(img, Vector2(largura, altura), prof, nome)
			if forma <= 0:
				push_error("Silhueta sem relevo: " + nome)
				quit(1)
				return
			tris += forma
		var cena := BASE + "cenas/%s.tscn" % nome
		if not _salva(cena, _cena(e, largura, altura, tris)):
			quit(1)
			return
		total += tris
		print("%s: %d tri; %.2f x %.2f m" % [nome, tris, largura, altura])
		ext += '[ext_resource type="PackedScene" path="%s" id="%d"]\n' % [cena, i + 1]
		instancias += '\n[node name="%s" parent="." instance=ExtResource("%d")]\nposition = Vector3(%.4f, %.4f, 0)\n' % [nome.to_pascal_case(), i + 1, (i % colunas - (colunas - 1) * 0.5) * 1.83, ((linhas - 1) * 0.5 - floori(float(i) / colunas)) * 1.67]
	var catalogo := ('[gd_scene load_steps=%d format=3]\n\n' % (ITENS.size() + 4)) + ext + '[ext_resource type="Script" path="res://assets/lab/decor/catalogo_controle.gd" id="controle"]\n' + '''
[sub_resource type="StandardMaterial3D" id="ParedeMat"]
shading_mode = 0
albedo_color = Color(0.318, 0.341, 0.275, 1)

[sub_resource type="BoxMesh" id="ParedeMesh"]
size = Vector3(11.7, 5.8, 0.1)

[node name="CatalogoLaboratorio" type="Node3D"]
script = ExtResource("controle")

[node name="Camera" type="Camera3D" parent="."]
position = Vector3(2.35, 1.3, 14.0)
rotation = Vector3(-0.08, 0.16, 0.0)
projection = 1
current = true
size = 6.0

[node name="ParedeDeAmostra" type="MeshInstance3D" parent="."]
position = Vector3(0, 0, -0.068)
material_override = SubResource("ParedeMat")
mesh = SubResource("ParedeMesh")
'''
	# Ajusta o plano de fundo e a câmera quando novos lotes aumentam a galeria.
	var tamanho := maxf(6.0, linhas * 1.67 + 0.75)
	catalogo = catalogo.replace("size = Vector3(11.7, 5.8, 0.1)", "size = Vector3(11.7, %.3f, 0.1)" % maxf(5.8, linhas * 1.67 + 0.35))
	catalogo = catalogo.replace("size = 6.0", "size = %.3f" % tamanho)
	var ok := _salva(BASE + "catalogo.tscn", catalogo + instancias)
	print("Total: %d triângulos (%d peças, excluindo a parede de amostra)" % [total, ITENS.size()])
	quit(0 if ok else 1)

func _cena(e: Array, w: float, h: float, tris: int) -> String:
	var nome: String = e[0]
	var prof: float = e[2]
	var tem := prof > 0.0
	var modo := int(ANIMADOS.get(nome, 0))
	var s := '[gd_scene load_steps=%d format=3]\n\n' % ((6 if tem else 4) + (1 if modo > 0 else 0))
	s += '[ext_resource type="Texture2D" path="%stexturas/%s.png" id="1"]\n' % [BASE, nome]
	if tem:
		s += '[ext_resource type="ArrayMesh" path="%smalhas/%s.obj" id="2"]\n' % [BASE, nome]
	if modo > 0:
		s += '[ext_resource type="Shader" path="res://shaders/lab_decor_animado.gdshader" id="3"]\n'
		s += '''
[sub_resource type="ShaderMaterial" id="FrenteMat"]
resource_local_to_scene = true
shader = ExtResource("3")
shader_parameter/tex = ExtResource("1")
shader_parameter/modo = %d
shader_parameter/energia = 1.0
shader_parameter/velocidade = 1.0
''' % modo
	else:
		s += '''
[sub_resource type="StandardMaterial3D" id="FrenteMat"]
transparency = 2
alpha_scissor_threshold = 0.5
shading_mode = 0
albedo_texture = ExtResource("1")
texture_filter = 2
'''
	s += '''
[sub_resource type="QuadMesh" id="FrenteMesh"]
size = Vector2(%.6f, %.6f)
''' % [w, h]
	if tem:
		var c := Color(e[3])
		s += '''
[sub_resource type="StandardMaterial3D" id="VolumeMat"]
cull_mode = 2
shading_mode = 0
albedo_color = Color(%.6f, %.6f, %.6f, 1)
''' % [c.r, c.g, c.b]
	s += '''
[node name="%s" type="Node3D"]
metadata/folha = %d
metadata/dimensoes_m = Vector3(%.6f, %.6f, %.6f)
metadata/tipo = "%s"
metadata/triangulos = %d%s

[node name="Pintura" type="MeshInstance3D" parent="."]
position = Vector3(0, 0, %.6f)
material_override = SubResource("FrenteMat")
cast_shadow = 0
mesh = SubResource("FrenteMesh")
''' % [nome.to_pascal_case(), e[4], w, h, prof, "relevo raso" if tem else "plano", tris, "\nmetadata/animacao = %d" % modo if modo > 0 else "", prof + 0.004]
	if tem:
		s += '''
[node name="Volume" type="MeshInstance3D" parent="."]
material_override = SubResource("VolumeMat")
cast_shadow = 0
mesh = ExtResource("2")
'''
	return s

func _relevo(img: Image, tam: Vector2, prof: float, nome: String) -> int:
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(img, 0.50)
	# Simplificação grande: a textura preserva os detalhes, a malha só sugere volume.
	var silhuetas := bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO, img.get_size()), 10.0)
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	for pol: PackedVector2Array in silhuetas:
		if pol.size() < 3:
			continue
		for i in pol.size():
			var a := _xy(pol[i], img.get_size(), tam)
			var b := _xy(pol[(i + 1) % pol.size()], img.get_size(), tam)
			if a.is_equal_approx(b):
				continue
			var n := Vector3(b.y - a.y, a.x - b.x, 0.0).normalized()
			var p := Vector3(a.x, a.y, 0)
			var q := Vector3(b.x, b.y, 0)
			var f := Vector3(a.x, a.y, prof)
			var g := Vector3(b.x, b.y, prof)
			for v in [p, q, g, p, g, f]:
				vs.append(v)
				ns.append(n)
	var obj := "# Laterais de relevo; a face visível é a textura quad na cena.\no %s\n" % nome
	for v in vs:
		obj += "v %.6f %.6f %.6f\n" % [v.x, v.y, v.z]
	for n in ns:
		obj += "vn %.6f %.6f %.6f\n" % [n.x, n.y, n.z]
	for i in range(1, vs.size(), 3):
		obj += "f %d//%d %d//%d %d//%d\n" % [i, i, i + 1, i + 1, i + 2, i + 2]
	if not _salva(BASE + "malhas/%s.obj" % nome, obj):
		return 0
	return vs.size() / 3

func _xy(p: Vector2, pixels: Vector2i, tam: Vector2) -> Vector2:
	return Vector2((p.x / pixels.x - 0.5) * tam.x, (0.5 - p.y / pixels.y) * tam.y)

func _salva(caminho: String, texto: String) -> bool:
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	if not f:
		push_error("Falha ao salvar: " + caminho)
		return false
	f.store_string(texto)
	return true
