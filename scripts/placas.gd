extends Node3D
## Placas em neon: halo, piscada, luz na parede e holofotes no céu.
const AUMENTO := 1.35
var caixa: Sprite3D
var _placas := []
var _fachos := []
var _t := 0.0
var _halo: GradientTexture2D

func _mat(cor: Color, tex: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = cor; m.albedo_texture = tex; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; return m

func _placa(n: String, p: Vector3, yaw: float, larg: float) -> Sprite3D:
	var s := Sprite3D.new(); s.texture = load("res://arte/%s.png" % n); s.pixel_size = larg / s.texture.get_width(); s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD; s.shaded = false; s.position = p; s.rotation.y = yaw; add_child(s); return s

func monta() -> void:
	# centro, largura e altura medidos nas placas antigas
	var H := PI / 2
	_halo = GradientTexture2D.new(); var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); _halo.gradient = g; _halo.fill = GradientTexture2D.FILL_RADIAL; _halo.fill_from = Vector2(0.5, 0.5); _halo.fill_to = Vector2(1, 0.5)
	_sobre("letreiro", Vector3(0, 8.6, 0.56), 0, 12.6, 3.7, Color(1.0, 0.4, 0.15))
	for z in [-18.86, -20.7, -22.54, -24.38]: _sobre("caca", Vector3(-14.7, 2.3, z), H, 1.55, 1.15, Color(1.0, 0.25, 0.3))
	_sobre("caca", Vector3(-14.58, 2.3, 14.95), H, 1.55, 1.15, Color(1.0, 0.25, 0.3))
	_sobre("roleta", Vector3(-15.57, 5.0, -10.35), H, 2.9, 1.7, Color(1.0, 0.2, 0.25))
	_sobre("roda", Vector3(0, 6.0, -26.78), 0, 3.3, 1.7, Color(1.0, 0.3, 0.6))
	_sobre("dobro", Vector3(38.4, 3.1, 1.84), -H, 3.0, 1.5, Color(0.2, 0.8, 1.0))
	for m in [[7.13, 0.82, 0.0], [-10.35, 29.62, 0.0], [-51.79, 49.45, H], [-34.5, -26.72, 0.0], [-20.31, 20.7, -H], [66.7, 22.24, PI]]: _sobre("muni", Vector3(m[0], 2.5, m[1]), m[2], 2.7, 0.85, Color(1.0, 0.75, 0.2))
	caixa = _placa("caixa", Vector3.ZERO, 0, 2.0)
	_holofotes()

func _sobre(n: String, centro: Vector3, yaw: float, lmax: float, alt: float, cor: Color) -> void:
	var t: Texture2D = load("res://arte/%s.png" % n); var larg := minf(lmax, alt * t.get_width() / t.get_height()) * AUMENTO; var h := larg * t.get_height() / t.get_width()
	var p := centro + Vector3(0, maxf(0.0, (h - alt * 0.6) / 2.0), 0); var frente := Vector3(sin(yaw), 0, cos(yaw))
	var s := _placa(n, p, yaw, larg)
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(larg * 1.7, h * 2.1); q.mesh = m; q.material_override = _mat(Color(cor, 0.42), _halo); q.position = p - frente * 0.03; q.rotation.y = yaw; add_child(q)
	_placas.append({s = s, on = t, off = load("res://arte/%s_off.png" % n), halo = q.material_override, cor = cor, p = p + frente * 1.2, r = maxf(4.0, larg * 1.3), fase = randf() * 20.0})

func _holofotes() -> void:
	var cores := [Color(0.6, 0.8, 1.0), Color(1.0, 0.4, 0.8), Color(1.0, 0.85, 0.45), Color(0.3, 0.95, 0.95)]
	var onde := [Vector3(-34, 0, -44), Vector3(30, 0, -48), Vector3(-66, 0, 36), Vector3(74, 0, 40)]
	for i in 4:
		var pe := Node3D.new(); pe.position = onde[i]; add_child(pe)
		var c := CylinderMesh.new(); c.top_radius = 3.6; c.bottom_radius = 0.5; c.height = 80; c.radial_segments = 12; c.cap_top = false; c.cap_bottom = false
		var f := MeshInstance3D.new(); f.mesh = c; var mf := ShaderMaterial.new(); mf.shader = load("res://shaders/facho.gdshader"); mf.set_shader_parameter("cor", Vector3(cores[i].r, cores[i].g, cores[i].b)); f.material_override = mf; f.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100)); f.position.y = 40; pe.add_child(f); _fachos.append(pe)

func _process(dt: float) -> void:
	_t += dt
	for i in _fachos.size(): _fachos[i].rotation = Vector3(sin(_t * 0.23 + i * 1.7) * 0.38, 0, sin(_t * 0.31 + i * 2.9) * 0.45)
	for q in _placas:
		var f := fmod(_t + q.fase, 7.0)
		var apaga := (f < 0.09) or (f > 0.2 and f < 0.27) # duas piscadas a cada 7 s
		q.s.texture = q.off if apaga else q.on
		q.halo.albedo_color = Color(q.cor, 0.05 if apaga else 0.4 + 0.12 * sin(_t * 3.0 + q.fase))

func luzes(des, olho: Vector3) -> void:
	var perto := _placas.filter(func(q): return olho.distance_to(q.p) < 22.0)
	perto.sort_custom(func(a, b): return olho.distance_squared_to(a.p) < olho.distance_squared_to(b.p))
	for i in mini(2, perto.size()):
		var q = perto[i]
		if q.s.texture == q.on: des.acende(q.p, q.r, q.cor, 0.9)
