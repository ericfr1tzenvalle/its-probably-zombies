extends Node3D
## Equipamento com pontos móveis nomeados no GLB. Não cria luzes físicas.
@export_enum("capsula", "quebrada", "computador", "reator") var tipo: int = 0
@export var energia := true
@export var distancia_animacao := 28.0
var _pecas: Array[Dictionary] = []
var _t := 0.0
var _fase := 0.0
func _ready() -> void:
	_fase = fposmod(global_position.x * 0.61 + global_position.z * 0.37, TAU)
	for n in find_children("*", "Node3D", true, false):
		var s: String = str(n.name)
		if s.begins_with("bolha_") or s.begins_with("vazamento_") or s.begins_with("led_") or s.begins_with("botao_") or s.begins_with("ponteiro_") or s in ["rotor", "onda_crt", "nucleo", "superficie_liquido"]:
			var item := {"no": n, "nome": s, "pos": n.position, "rot": n.rotation, "esc": n.scale, "indice": _pecas.size()}
			# A tela / LEDs têm material local: desligar uma máquina não apaga a vizinha.
			if n is MeshInstance3D and (s.begins_with("led_") or s.begins_with("botao_") or s in ["onda_crt", "nucleo"]):
				var orig = n.get_active_material(0)
				if orig is StandardMaterial3D:
					var m: StandardMaterial3D = orig.duplicate()
					n.material_override = m
					item["mat"] = m
					item["cor"] = m.albedo_color
					item["em"] = m.emission_energy_multiplier
			_pecas.append(item)
	_atualiza()
func liga(valor: bool) -> void:
	energia = valor
	_atualiza()
func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_squared_to(global_position) > distancia_animacao * distancia_animacao: return
	_t += delta
	_atualiza()
func _atualiza() -> void:
	for p in _pecas:
		var n: Node3D = p.no
		var s: String = p.nome
		var pos: Vector3 = p.pos
		var rot: Vector3 = p.rot
		var esc: Vector3 = p.esc
		var fase: float = _t + _fase + float(p.indice) * 0.79
		if s.begins_with("bolha_"):
			# Tanques ainda podem ter vida residual sem energia.
			var velocidade := 0.40 if energia else 0.13
			var limite := 2.40 if tipo == 3 else 1.98
			var min_y := 0.70 if tipo == 3 else 0.57
			var f := fposmod(pos.y - min_y + _t * velocidade + _fase * 0.1, limite - min_y)
			n.position = Vector3(pos.x + sin(fase * 1.1) * 0.035, min_y + f, pos.z)
			n.scale = esc * (0.75 + 0.25 * sin(fase * 1.5))
		elif s.begins_with("vazamento_"):
			var f := fposmod(fase * 0.6, 1.0)
			n.position = pos - Vector3(0, f * 0.19, 0)
			n.scale = esc * (1.0 - 0.45 * f)
		elif s == "superficie_liquido":
			n.position = pos + Vector3(0, sin(fase * 1.4) * 0.025, 0)
			n.rotation = rot + Vector3(sin(fase * 1.1) * 0.013, 0, cos(fase * 1.1) * 0.013)
		elif s == "rotor":
			if energia: n.rotation.y = rot.y + _t * 0.85
		elif s.begins_with("ponteiro_"):
			if energia: n.rotation.z = rot.z + sin(fase * 1.1) * 0.16
		if p.has("mat"):
			var m: StandardMaterial3D = p.mat
			var brilho := 0.90 + sin(fase * 2.2) * 0.10 if energia else 0.36
			m.albedo_color = p.cor * Color(brilho, brilho, brilho, 1)
			m.emission_energy_multiplier = p.em * brilho if energia else 0.0
			if s == "onda_crt": n.visible = energia
