extends Node3D
## O parceiro do cooperativo: boneco animado, com a arma 3D na mão. Pernas seguem o andar; do tronco para cima, a mira.
const ESCALA := 1.14
var no: Node3D
var sk: Skeleton3D
var ap: AnimationPlayer
var _cima := {} # ossos do tronco para cima
var _armas := {} # tipo -> nó
var _arma := ""
var _cor := Color.WHITE
var _t := 0.0
var _passo := 0.0
var _vel := 0.0
var _antes := Vector3.ZERO
var _tiro := 9.0
var _queda := 0.0
var _maos: Node3D # as texturas das armas vêm das mãos do jogador, que já estão carregadas

func prepara(maos: Node3D) -> void:
	_maos = maos
	no = load("res://assets/parceiro.scn").instantiate(); add_child(no); no.scale = Vector3.ONE * ESCALA
	sk = no.find_children("*", "Skeleton3D", true, false)[0]; ap = no.find_children("*", "AnimationPlayer", true, false)[0]
	for m: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		m.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
		# a cor é rebaixada para o filtro do jogo não deixar a pele amarela
		var mt: BaseMaterial3D = m.mesh.surface_get_material(0).duplicate(); mt.albedo_color = Color(0.76, 0.70, 0.82) if String(m.name) == "Camiseta" else Color(0.68, 0.55, 0.62); m.set_surface_override_material(0, mt)
	for i in sk.get_bone_count():
		var p := i
		while p >= 0:
			if sk.get_bone_name(p) == "spine_01": _cima[i] = true; break
			p = sk.get_bone_parent(p)
	visible = false

func _pose(nome: String, t: float, alto: bool, volta := true) -> void:
	var a := ap.get_animation(nome); var tt := fposmod(t, a.length) if volta else clampf(t, 0.0, a.length)
	for i in a.get_track_count():
		var b := sk.find_bone(a.track_get_path(i).get_concatenated_subnames())
		if b < 0 or _cima.has(b) != alto: continue
		if a.track_get_type(i) == Animation.TYPE_ROTATION_3D: sk.set_bone_pose_rotation(b, a.rotation_track_interpolate(i, tt))
		elif a.track_get_type(i) == Animation.TYPE_POSITION_3D: sk.set_bone_pose_position(b, a.position_track_interpolate(i, tt))

func _pega_arma(tipo: String) -> Node3D:
	if not _armas.has(tipo):
		var caminho: String = _maos.modelo(tipo)
		if not ResourceLoader.exists(caminho): caminho = "res://maos3d/pistola.glb"
		var a: Node3D = load(caminho).instantiate(); add_child(a)
		for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
			if String(m.name).begins_with("maos") or String(m.name).begins_with("mangas"): m.visible = false; continue
			m.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
			var par: MeshInstance3D = _maos._m[tipo].no.find_child(String(m.name), true, false) if _maos.tem(tipo) else null
			var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_texture = par.material_override.get_shader_parameter("tex") if par else null; mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.material_override = mt
			var borda := StandardMaterial3D.new(); borda.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; borda.albedo_color = Color(0.075, 0.04, 0.08); borda.cull_mode = BaseMaterial3D.CULL_FRONT; borda.grow = true; borda.grow_amount = 0.006; m.material_overlay = borda
			mt.set_meta("clareia", _clareia(mt.albedo_texture))
		var p: AnimationPlayer = a.find_child("AnimationPlayer", true, false)
		if p and p.has_animation("parada"): p.play("parada"); p.seek(0.0, true); p.pause()
		_armas[tipo] = a
	return _armas[tipo]

## Quase toda arma é pintada escura e, sem a luz da mão, sumia em preto: quanto clarear cada uma.
func _clareia(tx: Texture2D) -> float:
	if tx == null: return 1.0
	var im := tx.get_image()
	if im.is_compressed(): im.decompress()
	var soma := 0.0
	for x in 24:
		for y in 24: soma += im.get_pixel(x * im.get_width() / 24, y * im.get_height() / 24).get_luminance()
	return clampf(0.5 / maxf(soma / 576.0, 0.05), 1.0, 2.4)

## p: pés; giro: para onde olha; cor: tom da arma (turbinada ou lendária).
func mostra(p: Vector3, giro: float, caido: bool, atirou: bool, tipo: String, cor: Color, dt: float, levantando := false, usando := false) -> void:
	if not visible: _antes = p; _queda = 0.0
	visible = true; _t += dt
	var d := (p - _antes) * Vector3(1, 0, 1); _antes = p
	if dt > 0: _vel = lerpf(_vel, minf(d.length() / dt, 9.0), 1.0 - exp(-dt * 10.0))
	var frente := Vector3(sin(giro), 0, cos(giro))
	_passo += dt * (-1.0 if d.dot(frente) < -0.002 else 1.0) * (clampf(_vel / 4.5, 0.7, 1.5) if _vel > 2.8 else clampf(_vel / 1.6, 0.6, 1.6))
	no.position = p; no.rotation.y = giro
	_tiro = 0.0 if atirou and _tiro > 0.12 else _tiro + dt
	if caido:
		_queda += dt; _pose("Death01", _queda, false, false); _pose("Death01", _queda, true, false)
	elif levantando: # ajoelhado, levantando você
		_queda = 0.0; _pose("Fixing_Kneeling", _t, false); _pose("Fixing_Kneeling", _t, true)
	else:
		_queda = 0.0
		var pernas := "Jog_Fwd_Loop" if _vel > 2.8 else "Walk_Loop" if _vel > 0.4 else "Idle_Loop"
		_pose(pernas, _passo if _vel > 0.4 else _t, false)
		if usando and _vel < 1.0: _pose("Fixing_Kneeling", _t, true) # mãos na máquina
		elif _tiro < ap.get_animation("Pistol_Shoot").length: _pose("Pistol_Shoot", _tiro, true, false)
		else: _pose("Pistol_Idle_Loop", _t, true)
	var a := _pega_arma(tipo)
	for k in _armas: _armas[k].visible = k == tipo and not caido and not levantando and not (usando and _vel < 1.0)
	if tipo != _arma or cor != _cor:
		_arma = tipo; _cor = cor
		for m: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
			if not m.material_override: continue
			var k: float = m.material_override.get_meta("clareia")
			m.material_override.albedo_color = Color(0.82 * k, 0.8 * k, 0.86 * k) * cor
	var osso := func(n: String) -> Transform3D: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n))
	var mao: Transform3D = osso.call("hand_r"); var palma := mao.origin.lerp(osso.call("middle_01_r").origin, 0.75)
	var gira := Basis(Vector3.UP, giro + PI).scaled(Vector3.ONE * 1.15)
	a.global_transform = Transform3D(gira, palma - gira * Vector3(0, -0.047, -0.005))

## Ponta do cano, para o clarão do tiro.
func boca(giro: float) -> Vector3:
	var osso := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_r"))
	return osso.origin + Vector3(sin(giro), 0.05, cos(giro)) * 0.55
