@tool
class_name Mapa
extends Node3D
## O cenário inteiro. Cada área é um grupo; o jogo mostra só a área atual e as vizinhas abertas.
const LOTES := ["Centro", "Mata", "Cripta", "Usina", "Laboratorio", "Base"]
var _apagado := {}
var lab
func _ready() -> void:
	var m: ShaderMaterial = load("res://assets/mundo.tres"); m.set_shader_parameter("tex", load("res://assets/texturas.res").camadas()); m.set_shader_parameter("zum", load("res://assets/zumbis.res").camadas())
	if not Engine.is_editor_hint(): var c = D.CASSINO.new(); c.D = D; c.monta(self)
	if not Engine.is_editor_hint(): lab = D.LAB.new(); lab.D = D; lab.monta(self)
	if not Engine.is_editor_hint(): var g = D.GERADOR.new(); g.D = D; g.monta(self)
	if not Engine.is_editor_hint(): var v = D.CARRO.new(); v.D = D; v.monta(self)
func energia(ligada: bool) -> void:
	for g in get_children():
		for i in g.get_children():
			if not i.has_meta("ligado"): continue
			if not _apagado.has(i): _apagado[i] = i.multimesh.buffer
			i.multimesh.buffer = i.get_meta("ligado") if ligada else _apagado[i]
const ZONAS := [0b111, 1 << 3, 1 << 4, 1 << 5, 1 << 6, 1 << 7] # zonas de cada grupo
var lotes := []
func olha(m: int) -> void: # m: zonas à vista
	for k in 6: get_node(LOTES[k]).visible = k in lotes and m & ZONAS[k] != 0
	$Centro/Cassino.visible = m & 2 != 0; $Comum/Saidas.visible = m & 0b1110000 != 0
