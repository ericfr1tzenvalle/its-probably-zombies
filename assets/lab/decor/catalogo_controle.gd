extends Node3D

const DECOR = preload("res://scripts/laboratorio_decor.gd")
var ligada := true
var estado: Label

func _ready() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	estado = Label.new()
	estado.position = Vector2(14, 10)
	estado.add_theme_font_size_override("font_size", 16)
	estado.add_theme_color_override("font_color", Color("#fdf4a2"))
	camada.add_child(estado)
	_atualiza()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
		ligada = not ligada
		_atualiza()

func _atualiza() -> void:
	for no in get_children():
		if no is Node3D and no.has_meta("animacao"):
			DECOR.energia(no, ligada)
	estado.text = "Energia: %s  |  E para alternar" % ("LIGADA" if ligada else "DESLIGADA")
