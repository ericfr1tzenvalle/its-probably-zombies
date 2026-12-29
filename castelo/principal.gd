extends Control
## Teste do castelo: andar, olhar, pular e atirar. Sem inimigos.
const ARMAS := [{t = "pistola", cad = 0.2, auto = false, coice = 0.6}, {t = "fuzil", cad = 0.1, auto = true, coice = 0.45}, {t = "escopeta", cad = 0.85, auto = false, coice = 1.0}]
var vp: SubViewport; var vp2: SubViewport; var tela: SubViewport; var cam: Camera3D; var cam2: Camera3D
var corpo: CharacterBody3D; var maos; var mats: Array[ShaderMaterial] = []
var palco: Control; var em_pe := false
var yaw := 0.0; var pitch := 0.12; var vy := 0.0; var bob := 0.0; var T := 0.0
var ai := 0; var cool := 0.0; var rec := 0.0; var n_tiros := 0; var clarao := 0.0
var dedo_anda := -1; var origem := Vector2.ZERO; var mover := Vector2.ZERO; var dedo_olha := -1; var dedo_fogo := -1; var pulou := false; var segura := false
var sons := []; var t3d: TextureRect; var mostra: TextureRect; var frente: TextureRect; var mira: Control; var clarao3d: MeshInstance3D; var rato := false

func _ready() -> void:
	var w := Vector2(get_window().size); var alt := 270; var larg := int(alt * clampf(maxf(w.x, w.y) / maxf(minf(w.x, w.y), 1.0), 1.2, 2.3))
	vp = SubViewport.new(); vp.size = Vector2i(larg, alt); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.positional_shadow_atlas_size = 0
	vp2 = SubViewport.new(); vp2.disable_3d = true; vp2.size = vp.size; vp2.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp2); vp2.add_child(vp)
	palco = Control.new(); palco.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(palco)
	_cenario()
	var sh: Shader = load("res://shaders/pixel.gdshader")
	t3d = _quadro(vp.get_texture()); var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("cores", load("res://cores_salao.png")); m.set_shader_parameter("tam", Vector2(vp.size)); t3d.material = m; t3d.size = Vector2(vp.size); vp2.add_child(t3d)
	mostra = _quadro(vp2.get_texture()); palco.add_child(mostra)
	tela = SubViewport.new(); tela.transparent_bg = true; tela.size = vp.size * 2; tela.world_3d = vp.find_world_3d(); tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(tela)
	cam2 = Camera3D.new(); cam2.cull_mask = 2; cam2.near = 0.05; cam2.fov = cam.fov; var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; cam2.environment = env; tela.add_child(cam2); cam2.current = true
	frente = _quadro(tela.get_texture()); var f := ShaderMaterial.new(); f.shader = load("res://shaders/arma_frente.gdshader"); f.set_shader_parameter("cores", load("res://cores.png")); frente.material = f; palco.add_child(frente)
	mira = Control.new(); mira.mouse_filter = Control.MOUSE_FILTER_IGNORE; palco.add_child(mira); mira.draw.connect(_hud)
	for a in ARMAS: var p := AudioStreamPlayer.new(); p.stream = load("res://sons/%s.mp3" % a.t); p.max_polyphony = 6; add_child(p); sons.append(p)
	if OS.has_feature("web"): JavaScriptBridge.eval("window.pronto && window.pronto()")

func _quadro(tx: Texture2D) -> TextureRect:
	var t := TextureRect.new(); t.texture = tx; t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_SCALE; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t

func _cenario() -> void:
	var c: Dictionary = load("res://castelo.gd").monta()
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://luz.json"))
	var d := Vector3i(info.d[0], info.d[1], info.d[2]); var buf := FileAccess.get_file_as_bytes("res://luz.bytes"); var fatias: Array[Image] = []; var passo := d.x * d.y * 3
	for z in d.z: fatias.append(Image.create_from_data(d.x, d.y, false, Image.FORMAT_RGB8, buf.slice(z * passo, (z + 1) * passo)))
	var vol := ImageTexture3D.new(); vol.create(Image.FORMAT_RGB8, d.x, d.y, d.z, false, fatias)
	var sh: Shader = load("res://luz.gdshader")
	for nome in c.junta:
		var bm: BaseMaterial3D = c.mats[nome]; var sm := ShaderMaterial.new(); sm.shader = sh
		sm.set_shader_parameter("tex", bm.albedo_texture); sm.set_shader_parameter("cor", bm.albedo_color); sm.set_shader_parameter("usa_cor", 1.0 if bm.vertex_color_use_as_albedo else 0.0)
		sm.set_shader_parameter("vol", vol); sm.set_shader_parameter("vol_o", Vector3(info.o[0], info.o[1], info.o[2])); sm.set_shader_parameter("vol_s", Vector3(info.s[0], info.s[1], info.s[2]))
		if nome.begins_with("vitral"): sm.set_shader_parameter("auto_luz", 0.22)
		if nome.ends_with("cera"): sm.set_shader_parameter("auto_luz", 1.0)
		mats.append(sm)
		var mi := MeshInstance3D.new(); mi.mesh = c.junta[nome].commit(); mi.material_override = sm; vp.add_child(mi)
	# halo em cada chama, tudo num desenho só
	var gt := GradientTexture2D.new(); var g := Gradient.new(); g.set_color(0, Color(1, 0.62, 0.22, 0.55)); g.set_color(1, Color(1, 0.4, 0.1, 0.0)); gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5)
	var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hm.billboard_keep_scale = true; hm.albedo_texture = gt
	var qm := QuadMesh.new(); qm.material = hm; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = qm; mm.instance_count = c.chamas
	for i in c.chamas:
		var l: Vector4 = c.lz[i]; var s := 2.6 if l.w > 15 else 1.4
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), Vector3(l.x, l.y - 0.1, l.z)))
	var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; vp.add_child(mmi)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; we.environment = e; vp.add_child(we)
	var chao := StaticBody3D.new(); vp.add_child(chao)
	var fc := FileAccess.open("res://colisao.bytes", FileAccess.READ)
	while fc.get_position() < fc.get_length():
		var n := fc.get_32(); var fl := fc.get_buffer(n * 4).to_float32_array(); var pts := PackedVector3Array(); pts.resize(n / 3)
		for i in n / 3: pts[i] = Vector3(fl[i * 3], fl[i * 3 + 1], fl[i * 3 + 2])
		var forma := ConcavePolygonShape3D.new(); forma.backface_collision = true; forma.set_faces(pts); var cs := CollisionShape3D.new(); cs.shape = forma; chao.add_child(cs)
	# trava atrás do trono: não tem nada lá para ver
	var trava := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(30, 8, 0.6); trava.shape = bx; trava.position = Vector3(0, 15, -43.4); chao.add_child(trava)
	corpo = CharacterBody3D.new(); var cs2 := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.35; cap.height = 1.8; cs2.shape = cap; cs2.position.y = 0.9; corpo.add_child(cs2); corpo.floor_max_angle = deg_to_rad(52); corpo.floor_snap_length = 0.5; corpo.position = Vector3(0, 0.3, 14); vp.add_child(corpo)
	cam = Camera3D.new(); cam.fov = 70; cam.near = 0.05; cam.far = 200; vp.add_child(cam); cam.current = true
	maos = load("res://maos.gd").new(); vp.add_child(maos); maos.prepara()
	var gt2 := GradientTexture2D.new(); var g2 := Gradient.new(); g2.set_color(0, Color(1, 0.95, 0.7, 1)); g2.set_color(1, Color(1, 0.45, 0.1, 0)); gt2.gradient = g2; gt2.fill = GradientTexture2D.FILL_RADIAL; gt2.fill_from = Vector2(0.5, 0.5); gt2.fill_to = Vector2(1.0, 0.5)
	var fm := StandardMaterial3D.new(); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; fm.no_depth_test = true; fm.render_priority = 40; fm.albedo_texture = gt2
	var fq := QuadMesh.new(); fq.size = Vector2(0.28, 0.28); fq.material = fm; clarao3d = MeshInstance3D.new(); clarao3d.mesh = fq; clarao3d.layers = 3; clarao3d.visible = false; vp.add_child(clarao3d)

func _physics_process(dt: float) -> void:
	var m := mover
	if Input.is_physical_key_pressed(KEY_W): m.y -= 1
	if Input.is_physical_key_pressed(KEY_S): m.y += 1
	if Input.is_physical_key_pressed(KEY_A): m.x -= 1
	if Input.is_physical_key_pressed(KEY_D): m.x += 1
	m = m.limit_length(1.0)
	var dir := Basis(Vector3.UP, yaw) * Vector3(m.x, 0, m.y) * 6.0
	if corpo.is_on_floor():
		vy = 6.0 if pulou or Input.is_physical_key_pressed(KEY_SPACE) else 0.0
	else: vy -= 18.0 * dt
	pulou = false
	corpo.velocity = Vector3(dir.x, vy, dir.z); corpo.move_and_slide()
	if corpo.position.y < -6.0: corpo.position = Vector3(0, 0.3, 14); vy = 0.0
	bob += dt * 9.0 * m.length()

func _process(dt: float) -> void:
	var w := Vector2(get_window().size); var base := Vector2i(390, 844) if w.y > w.x * 1.05 else Vector2i(844, 390)
	if get_window().content_scale_size != base: get_window().content_scale_size = base
	T += dt; cool -= dt; clarao = maxf(0.0, clarao - dt * 9.0); rec = maxf(0.0, rec - dt * 4.0)
	var a: Dictionary = ARMAS[ai]
	if segura and cool <= 0.0 and (a.auto or n_tiros == 0 or not _seguro): _atira()
	_seguro = segura
	cam.position = corpo.position + Vector3(0, 1.62 + absf(cos(bob)) * 0.03, 0); cam.rotation = Vector3(pitch, yaw, 0)
	var x := cam.global_transform
	var vm := x * Transform3D(Basis.from_euler(Vector3(0.1 + rec * 0.12, 0.3, -0.06)).scaled(Vector3.ONE * 0.8), Vector3(0.31 + sin(bob) * 0.012, -0.25, -0.52 + rec * 0.05))
	vm.origin += x.basis * Vector3(-0.02, 0.045, -0.05)
	var luz := Vector3(0.82, 0.70, 0.72) + Vector3(1.0, 0.6, 0.25) * clarao * 0.6
	maos.mostra(a.t, vm, dt, n_tiros, a.cad, -1.0, luz, Vector3.ONE)
	var boca := x * Vector3(0.2, -0.1, -1.2)
	clarao3d.visible = clarao > 0.45; clarao3d.position = vm * Vector3(0, 0.09, [-0.5, -0.85, -0.85][ai]); clarao3d.scale = Vector3.ONE * (1.0 + 0.6 * a.coice)
	for s in mats: s.set_shader_parameter("tiro", Vector4(boca.x, boca.y, boca.z, clarao * 1.6))
	cam2.global_transform = x
	em_pe = size.y > size.x * 1.05 # celular em pé ou app travado: a tela gira sozinha
	palco.size = Vector2(size.y, size.x) if em_pe else size; palco.rotation = PI / 2 if em_pe else 0.0; palco.position = Vector2(size.x, 0) if em_pe else Vector2.ZERO
	mostra.size = palco.size; frente.size = palco.size; mira.size = palco.size; mira.queue_redraw()
var _seguro := false

func _atira() -> void:
	var a: Dictionary = ARMAS[ai]; cool = a.cad; n_tiros += 1; rec = minf(1.4, rec + a.coice); clarao = 1.0; sons[ai].play()
	pitch = minf(1.3, pitch + a.coice * 0.008)

func _botoes() -> Dictionary:
	return {fogo = [Vector2(palco.size.x - 92, palco.size.y - 100), 46.0], pula = [Vector2(palco.size.x - 188, palco.size.y - 56), 30.0], troca = [Vector2(palco.size.x - 62, palco.size.y - 204), 30.0]}

func _hud() -> void:
	var c := palco.size / 2; var creme := Color(1, 0.95, 0.84, 0.85)
	mira.draw_circle(c, 2.0, creme)
	var b := _botoes(); var fonte := get_theme_default_font()
	for k in b:
		var p: Vector2 = b[k][0]; var r: float = b[k][1]
		mira.draw_circle(p, r, Color(0.08, 0.04, 0.12, 0.45)); mira.draw_arc(p, r, 0, TAU, 40, creme, 2.0, true)
		var nome: String = {fogo = "Atirar", pula = "Pular", troca = "Arma"}[k]
		mira.draw_string(fonte, p + Vector2(-r, 5), nome, HORIZONTAL_ALIGNMENT_CENTER, r * 2, 13, creme)
	if dedo_anda >= 0:
		mira.draw_arc(origem, 52, 0, TAU, 40, Color(1, 0.95, 0.84, 0.4), 2.0, true); mira.draw_circle(origem + mover * 52, 22, Color(1, 0.95, 0.84, 0.35))
	if T < 6.0: mira.draw_string(fonte, Vector2(0, 34), "Esquerda anda, direita olha", HORIZONTAL_ALIGNMENT_CENTER, palco.size.x, 15, creme)

func _toca(i: int, p: Vector2, desce: bool) -> void:
	if desce:
		var b := _botoes()
		if p.distance_to(b.fogo[0]) < b.fogo[1] + 10:
			dedo_fogo = i; segura = true
		elif p.distance_to(b.pula[0]) < b.pula[1] + 10: pulou = true
		elif p.distance_to(b.troca[0]) < b.troca[1] + 10: ai = (ai + 1) % ARMAS.size()
		elif p.x < palco.size.x * 0.42 and dedo_anda < 0: dedo_anda = i; origem = p; mover = Vector2.ZERO
		elif dedo_olha < 0: dedo_olha = i
	else:
		if i == dedo_anda: dedo_anda = -1; mover = Vector2.ZERO
		if i == dedo_olha: dedo_olha = -1
		if i == dedo_fogo: dedo_fogo = -1; segura = false

func _olha(d: Vector2) -> void: yaw -= d.x * 0.006; pitch = clampf(pitch - d.y * 0.005, -1.3, 1.3)

func _ponto(p: Vector2) -> Vector2: return Vector2(p.y, size.x - p.x) if em_pe else p
func _passo(d: Vector2) -> Vector2: return Vector2(d.y, -d.x) if em_pe else d

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch: _toca(e.index, _ponto(e.position), e.pressed)
	elif e is InputEventScreenDrag:
		if e.index == dedo_anda: mover = ((_ponto(e.position) - origem) / 52.0).limit_length(1.0)
		elif e.index == dedo_olha or e.index == dedo_fogo: _olha(_passo(e.relative))
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION:
		rato = e.pressed; _toca(99, _ponto(e.position), e.pressed)
	elif e is InputEventMouseMotion and rato and e.device != InputEvent.DEVICE_ID_EMULATION:
		if dedo_anda == 99: mover = ((_ponto(e.position) - origem) / 52.0).limit_length(1.0)
		else: _olha(_passo(e.relative))
	elif e is InputEventKey and e.pressed and e.physical_keycode == KEY_Q: ai = (ai + 1) % ARMAS.size()
