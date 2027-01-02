extends Node3D
## Mostruário dos quatro novos modelos: 1–4, E para energia, rotação contínua.
const NOMES := ["capsula_inteira", "capsula_quebrada", "computador_cientifico", "reator_central"]
const ALTURAS := [2.90, 2.90, 2.10, 3.25]
const TAMANHOS := [3.6, 3.6, 3.0, 5.8]
var objeto: Node3D
var cam: Camera3D
var id := 0
var ang := 0.23
var ligado := true
var texto: Label
func _ready() -> void:
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_COLOR
	e.environment.background_color = Color("#d7d2c8")
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color("#f5e8d5")
	e.environment.ambient_light_energy = 0.75
	add_child(e)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38,-36,0)
	sun.light_energy = 0.75
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25,140,0)
	fill.light_energy = 0.26
	add_child(fill)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(cam); cam.make_current()
	var layer := CanvasLayer.new(); add_child(layer)
	texto = Label.new(); texto.position = Vector2(14, 12); layer.add_child(texto)
	texto.add_theme_color_override("font_color", Color("#201920"))
	_muda(0)
func _muda(i: int) -> void:
	if is_instance_valid(objeto): remove_child(objeto); objeto.queue_free()
	id = i; ang = 0.23
	objeto = load("res://assets/lab/equipamentos/cenas/%s.tscn" % NOMES[id]).instantiate()
	add_child(objeto); objeto.liga(ligado)
	cam.size = TAMANHOS[id]
	_texto()
	_camera()
func _texto() -> void:
	texto.text = "%s  |  1–4: equipamento  |  E: %s" % [NOMES[id].replace("_"," ").capitalize(), "energia ligada" if ligado else "energia desligada"]
func _camera() -> void:
	cam.position = Vector3(sin(ang)*7,ALTURAS[id]*0.5+2.1,cos(ang)*7)
	cam.look_at(Vector3(0,ALTURAS[id]*0.5,0), Vector3.UP)
func _process(delta: float) -> void:
	ang += delta*0.65; _camera()
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4: _muda(event.keycode - KEY_1)
		if event.keycode == KEY_E: ligado = not ligado; objeto.liga(ligado); _texto()
