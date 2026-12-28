extends RefCounted
## Casa de força no Ferro-velho: leva o quadro (máquina, alavanca, painel e luzes) do Salão para a parede leste.
const OFF := Vector3(20.0, 0, 23.95) # quanto o quadro andou, em medida do mapa
const Q := Vector2(32.4, 4.75) # onde se liga a energia, em medida do mapa
const PAREDE := 33.95 # face da parede leste, em medida do mapa
static func solidos(D: Node) -> void:
	var E: float = D.E
	var velho := Vector2(12.893, -20.175) * E
	for i in range(D.col.size() - 1, -1, -1):
		var c: PackedFloat32Array = D.col[i]
		if absf(c[0] - velho.x) < 0.02 and absf(c[4] - velho.y) < 0.02: D.col.remove_at(i)
	for j in D.NZ: # o canto do Salão volta a ser caminho
		for i in D.NX:
			var x: float = (D.OX + i + 0.5) * E; var z: float = (D.OZ + j + 0.5) * E
			if x > 12.893 * E - 0.35 and x < 13.507 * E + 0.35 and z > -20.175 * E - 0.35 and z < -19.025 * E + 0.35: D.nav_h[j * D.NX + i] = 0.0
	var xw := PAREDE * E
	D.CASSINO._bloco(D, Vector3(xw - 0.62, 0, 4.35 * E), 0.62, 0.68, 2.3, 9.0) # a máquina do quadro
	D.t.luz_on.append([xw - 2.2, 3.0, 6.5, 8.0, 0.45, 0.75, 1.0, 0.0, 0.7])
	D.t.luz_off.append([xw - 2.2, 3.0, 6.5, 7.0, 1.0, 0.68, 0.4, 0.0, 0.5])

var D: Node
func monta(mapa: Node3D) -> void:
	_muda_quadro(mapa.get_node("Centro"))
	_tira_pneus(mapa.get_node("Centro/debris_tire"))

func _tira_pneus(no: MultiMeshInstance3D) -> void: # a pilha de pneus do Ferro-velho tapava o quadro
	var mm: MultiMesh = no.multimesh; var passo: int = mm.buffer.size() / mm.instance_count; var quais := []
	for i in mm.instance_count:
		var p := mm.get_instance_transform(i).origin
		if p.x > 14.2 and p.x < 34.2 and p.z > -12.2 and p.z < 20.2: quais.append(i)
	var buf := mm.buffer; _some(buf, quais, passo); mm.buffer = buf
	if no.has_meta("ligado"):
		var lig: PackedFloat32Array = no.get_meta("ligado"); _some(lig, quais, passo); no.set_meta("ligado", lig)

func _some(buf: PackedFloat32Array, quais: Array, passo: int) -> void: # escala zero: não desenha
	for i in quais:
		for k in [0, 1, 2, 4, 5, 6, 8, 9, 10]: buf[i * passo + k] = 0.0

func _muda_quadro(centro: Node3D) -> void: # anda com as instâncias já assadas no mapa, apagado e ligado
	var area := AABB(Vector3(10.5, -0.5, -21.6), Vector3(4.1, 4.2, 5.1))
	for no in centro.get_children():
		if not no is MultiMeshInstance3D: continue
		var mm: MultiMesh = no.multimesh; var bb := mm.mesh.get_aabb(); var quais := []
		for i in mm.instance_count:
			var c: AABB = mm.get_instance_transform(i) * bb
			if area.encloses(c) and c.size.x < 1.4 and c.size.z < 1.7: quais.append(i)
		if quais.is_empty(): continue
		var passo: int = mm.buffer.size() / mm.instance_count
		var buf := mm.buffer; _anda(buf, quais, passo); mm.buffer = buf
		if no.has_meta("ligado"):
			var lig: PackedFloat32Array = no.get_meta("ligado"); _anda(lig, quais, passo); no.set_meta("ligado", lig)

func _anda(buf: PackedFloat32Array, quais: Array, passo: int) -> void:
	for i in quais: buf[i * passo + 3] += OFF.x; buf[i * passo + 11] += OFF.z
