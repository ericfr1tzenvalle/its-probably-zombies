@tool
class_name Mapa
extends Node3D
## O cenário inteiro. Cada área é um grupo; o jogo mostra só a área atual e as vizinhas abertas.
const LOTES := ["Centro", "Mata", "Cripta", "Usina", "Laboratorio", "Base"]
var _apagado := {}
func _ready() -> void:
	var m: ShaderMaterial = load("res://assets/mundo.tres"); m.set_shader_parameter("tex", load("res://assets/texturas.res").camadas()); m.set_shader_parameter("zum", load("res://assets/zumbis.res").camadas())
func energia(ligada: bool) -> void:
	for g in get_children():
		for i in g.get_children():
			if not i.has_meta("ligado"): continue
			if not _apagado.has(i): _apagado[i] = i.multimesh.buffer
			i.multimesh.buffer = i.get_meta("ligado") if ligada else _apagado[i]
func mostra(lotes: Array) -> void: for k in 6: get_node(LOTES[k]).visible = k in lotes
