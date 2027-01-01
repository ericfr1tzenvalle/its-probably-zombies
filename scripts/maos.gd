extends Node3D
## Mãos e armas em 3D animadas, vistas pelo jogador. Cada .glb traz "maos", "mangas", "arma" e "peca" separadas e as animações parada, tiro e recarga.
const TIPOS := ["pistola", "revolver", "smg", "fuzil", "precisao", "escopeta", "tambor", "lanca", "plasma", "besta", "chamas", "granada", "mao_granada", "mao_refri"]
## Recarga ainda sem animação boa: o jogo só abaixa a arma (tirar da lista quando o modelo refeito chegar).
const SEM_RECARGA := []
const NOVAS := ["pistola", "revolver", "smg"] # no traço cartoon: modelo .scn e pintura à parte
var _pele: Texture2D # a pintura das mãos é a mesma em todas
var _m := {} # tipo -> {no, anim, mats da arma, mats da pele}
var _t := 0.0
var _n := -1
var _tiro := 9.0
## Quanto do coice desenhado em cada modelo aparece no jogo (1 = como veio).
const COICE := {"pistola": 0.55, "revolver": 0.6, "smg": 0.6, "fuzil": 0.6, "precisao": 0.4, "escopeta": 0.55, "tambor": 0.6, "lanca": 0.6, "plasma": 0.6, "besta": 0.6, "chamas": 0.45, "granada": 0.6}

static func modelo(t: String) -> String: return "res://maos3d/%s.%s" % [t, "scn" if t in NOVAS else "glb"]

func prepara() -> void:
	for t in TIPOS:
		var no: Node3D = load(modelo(t)).instantiate(); add_child(no); no.visible = false
		var e := {no = no, anim = no.find_child("AnimationPlayer", true, false), arma = [], pele = []}; _m[t] = e
		if COICE.has(t):
			var esq: Skeleton3D = no.find_child("Skeleton3D", true, false); var s := Transform3D.IDENTITY; var q: Node3D = esq
			while q != no: s = q.transform * s; q = q.get_parent()
			e.esq = esq; e.s = s; e.osso = esq.find_bone("arma_ctrl"); e.anim.play("tiro"); e.anim.seek(0.0, true); e.r0 = esq.get_bone_global_pose(e.osso); e.anim.stop()
		for mi: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
			mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); var velho: BaseMaterial3D = mi.mesh.surface_get_material(0)
			var m := ShaderMaterial.new(); m.shader = load("res://shaders/maos.gdshader"); m.render_priority = 20
			var b := ShaderMaterial.new(); b.shader = load("res://shaders/maos_borda.gdshader"); b.render_priority = 20; m.next_pass = b
			mi.material_override = m; var da_pele: bool = String(mi.name).begins_with("maos") or String(mi.name).begins_with("mangas"); m.set_shader_parameter("pele", da_pele)
			mi.layers = 3; m.set_shader_parameter("mao", da_pele); b.set_shader_parameter("mao", da_pele) # camada 2: a da arma nítida (frente.gd)
			if da_pele and _pele == null: _pele = load("res://maos3d/maos_personagem.png") # luva sem dedos, manga escura e antebraço de fora do personagem
			m.set_shader_parameter("tex", _pele if da_pele else load("res://maos3d/%s_skin_base.png" % t) if t in NOVAS else velho.albedo_texture); mi.mesh.surface_set_material(0, null); e["pele" if da_pele else "arma"].append(m)

func usa(nome: String, x: Transform3D, quanto: float, luz: Vector3) -> void: # granada e refrigerante; quanto vai de 0 a 1
	for t in _m: _m[t].no.visible = t == nome
	var e: Dictionary = _m[nome]; e.no.global_transform = x; var p: AnimationPlayer = e.anim
	if p.current_animation != "usar": p.play("usar"); p.pause()
	p.seek(clampf(quanto, 0.0, 0.999) * p.get_animation("usar").length, true); _tiro = 9.0
	for m in e.arma + e.pele: m.set_shader_parameter("luz", luz)

const ELEM := {"fogo": 1, "choque": 2, "acido": 3, "pap": 4, "fogo_pap": 6, "choque_pap": 7, "acido_pap": 8}
func elemento(tipo: String, el: String) -> void: # veios do elemento correndo por cima da skin
	var cx := AABB(); var prim := true
	for mi: MeshInstance3D in _m[tipo].no.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override in _m[tipo].arma: cx = mi.mesh.get_aabb() if prim else cx.merge(mi.mesh.get_aabb()); prim = false
	for m in _m[tipo].arma: m.set_shader_parameter("elem", ELEM.get(el, 0)); m.set_shader_parameter("tempo", _t); m.set_shader_parameter("esc", 1.0 / maxf(0.001, cx.get_longest_axis_size()))

func tem(tipo: String) -> bool: return _m.has(tipo)
func recarrega_na_mao(tipo: String) -> bool: return _m.has(tipo) and not tipo in SEM_RECARGA
func ilumina(lz: Array, lc: Array, sir, sir_ang, forca: float) -> void: # luzes de perto (e a sirene) pegando na luva e na arma
	for t in _m:
		if not _m[t].no.visible: continue
		for m in _m[t].pele + _m[t].arma:
			m.set_shader_parameter("extra", forca); m.set_shader_parameter("lz", lz); m.set_shader_parameter("lc", lc)
			m.set_shader_parameter("sir", sir if sir != null else Vector4()); m.set_shader_parameter("sir_ang", sir_ang if sir_ang != null else 0.0)
func esconde() -> void: for t in _m: _m[t].no.visible = false

func mostra(tipo: String, x: Transform3D, dt: float, tiros: int, folga: float, recarga: float, luz: Vector3, tinta: Vector3) -> void:
	if not _m[tipo].anim.has_animation("tiro"): usa(tipo, x, 0.3, luz); return
	_t += dt; _tiro += dt
	if tiros != _n: _tiro = 0.0 if tiros > _n and _n >= 0 else 9.0; _n = tiros
	for t in _m: _m[t].no.visible = t == tipo or dt == 0.0
	var e: Dictionary = _m[tipo]; e.no.global_transform = x; var p: AnimationPlayer = e.anim; var nome := "parada"; var onde := fmod(_t, 2.0)
	var lt: float = p.get_animation("tiro").length; var dura := minf(lt, folga)
	if recarga >= 0.0:
		_tiro = 9.0
		if not tipo in SEM_RECARGA: nome = "recarga"; onde = recarga * p.get_animation("recarga").length * 0.999
	elif _tiro < dura: nome = "tiro"; onde = _tiro / dura * lt
	if p.current_animation != nome: p.play(nome); p.pause()
	p.seek(onde, true)
	if nome == "tiro": # amacia o coice: o mesmo giro e recuo, em todos os ossos, só que menor
		var r: Transform3D = e.esq.get_bone_global_pose(e.osso) * e.r0.affine_inverse()
		e.no.global_transform = x * e.s * Transform3D.IDENTITY.interpolate_with(r, COICE[tipo]) * r.affine_inverse() * e.s.affine_inverse()
	for m in e.arma: m.set_shader_parameter("luz", luz); m.set_shader_parameter("tinta", tinta)
	for m in e.pele: m.set_shader_parameter("luz", luz)
