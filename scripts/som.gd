extends Node
## Sons gravados. toca("fuzil", volume, tom).
var _s := {}
var _v: Array[AudioStreamPlayer] = []
var _i := 0
var ligado := true
var vol_fx := 8
var vol_mus := 8
func _ready() -> void:
	for n in ["pistola", "revolver", "smg", "escopeta", "fuzil", "precisao", "tambor", "r_pistola", "r_fuzil", "r_escopeta", "boom", "porta", "liga", "carga", "choque", "faisca", "chefe", "z0", "z1", "z2", "z3", "z4", "z5", "m0", "m1", "m2", "g0", "g1", "g2", "o0", "o1", "o2", "moeda", "moedas", "gira", "dado_rola", "dado_cai", "carta", "teleporte", "missil", "trovao", "caiu", "voltou"]: _s[n] = load("res://sons/%s.mp3" % n)
	for n in ["a_chuva", "a_vento", "a_mata", "a_cripta", "a_fogo", "a_lab", "m_calma", "m_onda", "m_chefe"]: var o: AudioStreamOggVorbis = load("res://sons/%s.ogg" % n); o.loop = true; _s[n] = o
	for i in 14: var p := AudioStreamPlayer.new(); add_child(p); _v.append(p)
func toca(n: String, vol := 1.0, tom := 1.0) -> void:
	if not ligado or vol_fx == 0 or not _s.has(n): return
	var p := _v[_i]; _i = (_i + 1) % _v.size(); p.stream = _s[n]; p.volume_db = linear_to_db(maxf(vol * vol_fx / 8.0, 0.01)); p.pitch_scale = tom * randf_range(0.96, 1.04); p.play()
func tiro(tipo: String, perto := 1.0) -> void: toca({"lanca": "escopeta", "granada": "escopeta", "plasma": "choque", "besta": "r_escopeta", "chamas": "faisca"}.get(tipo, tipo), (0.75 if tipo == "smg" else 0.95) * perto)
func recarga(tipo: String) -> void: toca("r_escopeta" if tipo in ["escopeta", "tambor"] else "r_fuzil" if tipo in ["fuzil", "precisao", "smg", "plasma"] else "r_pistola", 0.8)
# ---------- laços: ambiente da área e música
const AMB := ["a_chuva", "a_vento", "a_chuva", "a_mata", "a_cripta", "a_fogo", "a_lab", "a_chuva"]
var _amb: AudioStreamPlayer
var _mus: AudioStreamPlayer
var _an := ""
var _mn := ""
var _vm := 0.0
var musica_on := true
func _laco(p: AudioStreamPlayer, n: String) -> void:
	if not _s.has(n): var a: AudioStreamOggVorbis = load("res://sons/%s.ogg" % n); a.loop = true; _s[n] = a
	p.stream = _s[n]; p.play()
func ambiente(z: int) -> void:
	if not _amb: _amb = AudioStreamPlayer.new(); add_child(_amb)
	var n: String = AMB[maxi(z, 0)] if ligado and vol_fx > 0 and z >= 0 else ""
	if n != _an: _an = n; _amb.stop(); if n != "": _laco(_amb, n)
	if _amb.playing: _amb.volume_db = -6 + linear_to_db(maxf(0.01, vol_fx / 8.0))
func musica(n: String, vol := 0.5) -> void:
	if not _mus: _mus = AudioStreamPlayer.new(); add_child(_mus)
	if not (ligado and musica_on and vol_mus > 0): n = ""
	if n != _mn: _mn = n; _mus.stop(); if n != "": _laco(_mus, n)
	_mus.volume_db = linear_to_db(maxf(0.01, vol * vol_mus / 8.0))
func atualiza(z: int) -> void: ambiente(z)
