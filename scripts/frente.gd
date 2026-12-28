extends TextureRect
## Desenha a arma numa camada própria, com mais definição que o cenário. As mãos saem daqui
## marcadas e são descartadas: fica a versão filtrada que o cenário já desenhou.
var j
var tela: SubViewport
var cam: Camera3D

func _ready() -> void:
	tela = SubViewport.new(); tela.transparent_bg = true; tela.size = j.vp.size * 2; tela.positional_shadow_atlas_size = 0
	tela.world_3d = j.vp.find_world_3d(); tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(tela)
	cam = Camera3D.new(); cam.cull_mask = 2; var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; cam.environment = env; tela.add_child(cam); cam.current = true
	texture = tela.get_texture(); texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stretch_mode = TextureRect.STRETCH_SCALE; mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/arma_frente.gdshader"); m.set_shader_parameter("cores", load("res://hud/cores.png")); material = m

func _process(_dt: float) -> void:
	var c: Camera3D = j.des.cam; var v: Vector2i = j.vp.size * 2
	if tela.size != v: tela.size = v
	size = j.mostrador.size
	cam.global_transform = c.global_transform; cam.fov = c.fov; cam.near = c.near; cam.far = c.far; cam.keep_aspect = c.keep_aspect
	var m := material as ShaderMaterial; var f := j.tela3d.material as ShaderMaterial
	m.set_shader_parameter("mistura", [0.45, 0.0, 1.0][clampi(j.hud.visual_arma, 0, 2)])
	for n in ["dor", "escuro"]:
		var q = f.get_shader_parameter(n); m.set_shader_parameter(n, 0.0 if q == null else q)
