class_name LabEnfeites
extends RefCounted
## Enfeites da sala redonda (arte de assets/lab/decor): as pinturas viram uma malha só com um atlas;
## os volumes entram no lote de metal da sala.
# nome: atlas, largura, altura, fundo, animação, cor do volume, tem volume
const PECAS := {
	"cabos_curvos": [0, 1.180000, 0.962935, 0.049, 0, Color(0.188235, 0.149020, 0.215686, 1), true],
	"caixa_eletrica": [1, 0.900000, 0.982143, 0.124, 1, Color(0.203922, 0.282353, 0.207843, 1), true],
	"coto_90": [2, 0.880000, 0.886857, 0.104, 0, Color(0.474510, 0.274510, 0.184314, 1), true],
	"duto_cotovelo": [3, 1.050000, 1.000472, 0.124, 0, Color(0.203922, 0.282353, 0.207843, 1), true],
	"duto_reto": [4, 1.320000, 0.760494, 0.144, 0, Color(0.270588, 0.250980, 0.329412, 1), true],
	"eletrocalha": [5, 1.340000, 0.932056, 0.074, 0, Color(0.270588, 0.250980, 0.329412, 1), true],
	"exaustor_circular": [6, 0.960000, 0.948679, 0.074, 3, Color(0.203922, 0.282353, 0.207843, 1), true],
	"grelha_ventilacao": [7, 1.020000, 0.920438, 0.004, 0, Color(0.2, 0.25, 0.3, 1), false],
	"juncao_t": [8, 1.020000, 0.790557, 0.104, 0, Color(0.203922, 0.282353, 0.207843, 1), true],
	"luminaria_suspensa": [9, 0.740000, 0.784578, 0.124, 4, Color(0.403922, 0.200000, 0.231373, 1), true],
	"medidor_cientifico": [10, 0.860000, 0.915103, 0.104, 8, Color(0.403922, 0.200000, 0.231373, 1), true],
	"monitor_crt": [11, 1.020000, 1.013245, 0.164, 5, Color(0.203922, 0.282353, 0.207843, 1), true],
	"painel_analogico": [12, 1.120000, 0.846987, 0.104, 2, Color(0.203922, 0.282353, 0.207843, 1), true],
	"placa_biorrisco": [13, 0.660000, 0.587727, 0.004, 0, Color(0.2, 0.25, 0.3, 1), false],
	"placa_perigo": [14, 0.660000, 0.592410, 0.004, 0, Color(0.2, 0.25, 0.3, 1), false],
	"placa_saida": [15, 1.040000, 0.667789, 0.004, 0, Color(0.2, 0.25, 0.3, 1), false],
	"suporte_amostras": [16, 1.020000, 0.754182, 0.104, 7, Color(0.270588, 0.250980, 0.329412, 1), true],
	"suporte_x": [17, 0.920000, 0.898147, 0.059, 0, Color(0.203922, 0.282353, 0.207843, 1), true],
	"terminal_acesso": [18, 0.670000, 0.661007, 0.094, 6, Color(0.203922, 0.282353, 0.207843, 1), true],
	"tubo_horizontal": [19, 0.960000, 0.502535, 0.104, 0, Color(0.203922, 0.282353, 0.207843, 1), true],
	"tubo_registro": [20, 1.130000, 0.823058, 0.114, 0, Color(0.474510, 0.274510, 0.184314, 1), true],
	"tubo_u_valvula": [21, 0.950000, 1.094138, 0.099, 0, Color(0.474510, 0.274510, 0.184314, 1), true],
	"tubo_vertical": [22, 0.450000, 1.116486, 0.104, 0, Color(0.474510, 0.274510, 0.184314, 1), true],
	"tubos_manometro": [23, 1.080000, 0.639414, 0.094, 0, Color(0.474510, 0.274510, 0.184314, 1), true],
}
# onde está: nome, graus na sala (90 = lado da Usina), altura do meio, escala, recuo, giro no plano, espelhado
static func lugares() -> Array:
	var l := [
		# controle do portal, em cima
		["monitor_crt", 50.0, 5.05, 1.5, 0.08], ["terminal_acesso", 42.5, 4.95, 1.3, 0.08], ["painel_analogico", 58.0, 5.0, 1.4, 0.08], ["luminaria_suspensa", 50.0, 6.85, 1.2, 0.1],
		# amostras, em cima
		["suporte_amostras", -45.0, 4.95, 1.5, 0.3], ["placa_biorrisco", -38.5, 5.4, 1.1, 0.3], ["luminaria_suspensa", -45.0, 6.5, 1.2, 0.1],
		# quadro de força, embaixo
		["caixa_eletrica", 60.0, 1.55, 1.6, 0.08], ["placa_perigo", 66.5, 1.85, 1.0],
		# placas das saídas
		["placa_saida", -90.0, 7.78, 1.75, 0.35], ["placa_saida", 102.8, 2.95, 1.25, 0.3],
	]
	# força: a eletrocalha sobe do quadro, passa pelo andar de cima e segue por cima do controle até a ponte
	for y in [2.75, 3.95, 5.1]: l.append(["eletrocalha", 60.0, y, 1.0, 0.03, 90.0])
	for i in 5: l.append(["eletrocalha", 58.5 + i * 6.4, 6.05, 1.05, 0.04 + 0.004 * (i % 2)])
	l.append(["cabos_curvos", 52.0, 5.85, 1.1, 0.06])
	# tanques: um cano verde na parede de cada lado, com um T em cima de cada tanque, até as bombas
	for lado in [1.0, -1.0]:
		var graus := func(a: float) -> float: return a if lado > 0 else 180.0 - a
		for t in [-30.0, -11.0, 8.0]:
			l.append(["juncao_t", graus.call(t), 2.75, 1.3, 0.05])
			for d in [6.4, 12.6]: l.append(["tubo_horizontal", graus.call(t + d), 2.85, 1.3, 0.04 + 0.004 * int(d)])
		l.append(["tubo_registro", graus.call(27.5), 2.85, 1.3, 0.06]); l.append(["tubo_horizontal", graus.call(33.8), 2.85, 1.3, 0.04])
		l.append(["tubos_manometro", graus.call(40.5), 2.75, 1.4, 0.07])
		# ventilação no alto: exaustor girando e o duto que sai dele
		l.append(["exaustor_circular", graus.call(0.0), 6.4, 2.1, 0.1])
		l.append(["duto_reto", graus.call(10.2), 6.4, 1.7, 0.06]); l.append(["duto_reto", graus.call(-10.2), 6.4, 1.7, 0.06])
	# amostras: o cano continua, passa num registro e sobe em cobre até a bancada
	for d in [-36.3]: l.append(["tubo_horizontal", d, 2.85, 1.3, 0.04])
	l.append(["tubo_u_valvula", -45.0, 3.0, 1.3, 0.08])
	l.append(["tubo_vertical", -45.0, 3.95, 1.1, 0.05])
	return l

# luz fraca perto do que brilha: graus, altura, raio, cor, força
const LUZES := [[50.0, 5.2, 2.6, Color(0.35, 0.9, 1.0), 0.25], [-45.0, 5.1, 2.4, Color(0.35, 1.0, 0.7), 0.25], [58.0, 1.6, 2.0, Color(1.0, 0.7, 0.35), 0.2]]

static func monta(lab: Lab) -> ShaderMaterial:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var c := PackedColorArray(); var k := 0
	for l in lugares():
		var p: Array = PECAS[l[0]]; var e: float = l[3]; var a := deg_to_rad(l[1]); var rad := Vector3(cos(a), 0, sin(a)); var hw: float = p[1] * e / 2; var hh: float = p[2] * e / 2
		var giro: float = deg_to_rad(l[5]) if l.size() > 5 else 0.0
		if giro != 0.0: var troca := hw; hw = hh; hh = troca
		var t := Transform3D((Basis(Vector3.UP, atan2(-rad.x, -rad.z)) * Basis(Vector3.BACK, giro)).scaled(Vector3.ONE * e), rad * (sqrt(Lab.R * Lab.R - hw * hw) - (l[4] if l.size() > 4 else 0.04)) + Vector3(0, l[2], 0))
		if p[6]: lab.solto(load("res://assets/lab/decor/malhas/%s.obj" % l[0]), t, p[5], 0.0, lab.D.camada.metal)
		var q := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]
		for uv: Vector2 in q:
			v.append(t * Vector3((uv.x - 0.5) * p[1], (0.5 - uv.y) * p[2], p[3])); n.append(-rad); u.append(uv); u2.append(Vector2(p[0] % 6, p[0] / 6)); c.append(Color(p[4] / 10.0, fposmod(k * 0.618, 1.0), 0, 1))
		k += 1
	var pc: Array = PECAS["eletrocalha"] # por baixo da ponte, do controle até o portal
	for i in 5:
		var t := Transform3D(Basis(Vector3.UP, PI / 2) * Basis(Vector3.RIGHT, PI / 2), Vector3(0, Lab.H - 0.32, Lab.R - 0.8 - i * 1.3))
		for uv: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(t * Vector3((uv.x - 0.5) * pc[1], (0.5 - uv.y) * pc[2], 0.0)); n.append(Vector3.DOWN); u.append(uv); u2.append(Vector2(pc[0] % 6, pc[0] / 6)); c.append(Color(0, 0, 0, 1))
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/lab_enfeites.gdshader"); mat.set_shader_parameter("tex", load("res://assets/lab/decor/atlas.png"))
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lab.sala.add_child(mi)
	return mat
