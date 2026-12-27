extends Node3D
## Mãos e armas em 3D animadas, vistas pelo jogador. Cada .glb traz "maos", "mangas", "arma" e "peca" separadas e as animações parada, tiro e recarga.
const TIPOS := ["pistola", "revolver", "smg", "fuzil", "precisao", "escopeta", "tambor", "lanca", "plasma", "besta", "chamas", "granada", "mao_granada", "mao_refri"]
var _pele: Texture2D # a pintura das mãos é a mesma em todas
var _m := {} # tipo -> {no, anim, mats da arma, mats da pele}
var _t := 0.0
var _n := -1
var _tiro := 9.0

func prepara() -> void:
	for t in TIPOS:
		var no: Node3D = load("res://maos3d/%s.glb" % t).instantiate(); add_child(no); no.visible = false
		var e := {no = no, anim = no.find_child("AnimationPlayer", true, false), arma = [], pele = []}; _m[t] = e
		for mi: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
			mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); var velho: BaseMaterial3D = mi.mesh.surface_get_material(0)
			var m := ShaderMaterial.new(); m.shader = load("res://shaders/maos.gdshader"); m.render_priority = 20
			var b := ShaderMaterial.new(); b.shader = load("res://shaders/maos_borda.gdshader"); b.render_priority = 20; m.next_pass = b
			mi.material_override = m; var da_pele: bool = String(mi.name).begins_with("maos") or String(mi.name).begins_with("mangas"); m.set_shader_parameter("pele", String(mi.name).begins_with("maos"))
			if da_pele and _pele == null: _pele = velho.albedo_texture
			m.set_shader_parameter("tex", _pele if da_pele else velho.albedo_texture); mi.mesh.surface_set_material(0, null); e["pele" if da_pele else "arma"].append(m)

func usa(nome: String, x: Transform3D, quanto: float, luz: Vector3) -> void: # granada e refrigerante; quanto vai de 0 a 1
	for t in _m: _m[t].no.visible = t == nome
	var e: Dictionary = _m[nome]; e.no.global_transform = x; var p: AnimationPlayer = e.anim
	if p.current_animation != "usar": p.play("usar"); p.pause()
	p.seek(clampf(quanto, 0.0, 0.999) * p.get_animation("usar").length, true); _tiro = 9.0
	for m in e.arma + e.pele: m.set_shader_parameter("luz", luz)

func tem(tipo: String) -> bool: return _m.has(tipo)
func esconde() -> void: for t in _m: _m[t].no.visible = false

func mostra(tipo: String, x: Transform3D, dt: float, tiros: int, folga: float, recarga: float, luz: Vector3, tinta: Vector3) -> void:
	if not _m[tipo].anim.has_animation("tiro"): usa(tipo, x, 0.3, luz); return
	_t += dt; _tiro += dt
	if tiros != _n: _tiro = 0.0 if tiros > _n and _n >= 0 else 9.0; _n = tiros
	for t in _m: _m[t].no.visible = t == tipo or dt == 0.0
	var e: Dictionary = _m[tipo]; e.no.global_transform = x; var p: AnimationPlayer = e.anim; var nome := "parada"; var onde := fmod(_t, 2.0)
	var lt: float = p.get_animation("tiro").length; var dura := minf(lt, folga)
	if recarga >= 0.0: nome = "recarga"; onde = recarga * p.get_animation("recarga").length * 0.999; _tiro = 9.0
	elif _tiro < dura: nome = "tiro"; onde = _tiro / dura * lt
	if p.current_animation != nome: p.play(nome); p.pause()
	p.seek(onde, true)
	for m in e.arma: m.set_shader_parameter("luz", luz); m.set_shader_parameter("tinta", tinta)
	for m in e.pele: m.set_shader_parameter("luz", luz)
