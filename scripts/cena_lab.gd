extends RefCounted
## Cutscene: o laboratório ligando. Só para quem já viu ele no escuro.
const DURA := 4.0
const C := Vector2(-32.4, 15.95)
# planta: pé x, andar, z; olhar x, y, z
const PLANO := [-2.5, 0, 9.6, 1.5, 2.4, -2]
var t := -1.0
var j
var tela: Control
var ligado := true
func ativa() -> bool: return t >= 0.0

func comeca(jogo) -> void:
	j = jogo; t = 0.0; ligado = true; _hud(false)
	j.clar = 0.0; j.treme = 0.0; j.racha = 0.0; j.ondas_choque.clear(); j.atirando = false
	tela = Control.new(); tela.mouse_filter = Control.MOUSE_FILTER_IGNORE; tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	j.hud.add_child(tela); tela.draw.connect(_pinta)

func _hud(v: bool) -> void:
	for n in j.hud.get_children():
		if n != j.mostrador and n != tela and n != j.hud.cortina and n is CanvasItem: n.visible = v
	j.maos.visible = v

func _acesa(b: bool) -> void:
	if b == ligado: return
	ligado = b
	j.des.mapa.energia(b); j.des.luzes = D.t.luz_on if b else D.t.luz_off
	j.amb.muda(6, j.vizinhas(6), b)
	Som.toca("faisca", 0.6)

func passo(dt: float) -> void:
	if not ativa(): return
	t += dt
	if t >= DURA: fim(); return
	j.mover = Vector2.ZERO; j.olhar = Vector2.ZERO; j.protegido = maxf(j.protegido, 2.0); j.clar = maxf(0.0, j.clar - dt * 2.5)
	j.maos.visible = false; j.hud.avisos.rolo.visible = false
	# escuro, pisca duas vezes e acende
	var b := t > 1.75 or (t > 1.1 and t < 1.2) or (t > 1.42 and t < 1.56)
	var antes := ligado; _acesa(b)
	if b and not antes and t > 1.7: Som.toca("liga", 1.0); j.clar = 1.2; j.clar_c = Color(0.5, 0.9, 1)
	j.des.zona(6, j.vizinhas(6)); j.des.breu_lab = 0.0 if b else 1.0
	tela.queue_redraw()

func camera(c: Camera3D) -> void:
	var k := t / DURA; var f: Array = PLANO
	var p := Vector3(C.x - f[0], f[1] + 1.6, C.y - f[2]); var q := Vector3(C.x - f[3], f[4], C.y - f[5])
	var d := (q - p).normalized(); var lado := d.cross(Vector3.UP).normalized()
	var de := p + d * (k * 1.6 - 0.5) + lado * (k - 0.5) * 0.9 + Vector3(0, (k - 0.5) * 0.3, 0)
	c.fov = 62.0; c.transform = Transform3D(Basis.IDENTITY, de).looking_at(q, Vector3.UP)

func _pinta() -> void:
	var s := tela.size; var barra := s.y * 0.11 * smoothstep(0.0, 0.35, t) * smoothstep(0.0, 0.35, DURA - t)
	tela.draw_rect(Rect2(0, 0, s.x, barra), Color.BLACK); tela.draw_rect(Rect2(0, s.y - barra, s.x, barra), Color.BLACK)
	var corte := maxf(1.0 - t / 0.3, 1.0 - (DURA - t) / 0.3)
	if corte > 0: tela.draw_rect(Rect2(Vector2.ZERO, s), Color(0, 0, 0, clampf(corte, 0, 1)))
	var e := s.y / 390.0; var fonte: Font = j.hud.fonte
	var a := smoothstep(2.0, 2.4, t) * smoothstep(0.0, 0.4, DURA - t)
	if a > 0: tela.draw_string(fonte, Vector2(0, s.y - barra - 22 * e), "LABORATÓRIO LIGADO", HORIZONTAL_ALIGNMENT_CENTER, s.x, int(34 * e), Color(0.55, 0.95, 1.0, a))
	if t > 0.6: tela.draw_string(fonte, Vector2(0, s.y - barra * 0.35), "toque para pular", HORIZONTAL_ALIGNMENT_RIGHT, s.x - 20 * e, int(15 * e), Color(1, 1, 1, 0.55))

func pula() -> void:
	if t > 0.6 and t < DURA - 0.3: t = DURA - 0.3

func fim() -> void:
	_acesa(true); t = -1.0; _hud(true)
	tela.queue_free(); tela = null
	j.des.zona(j.zona, j.vizinhas(j.zona)); j.amb.muda(j.zona, j.vizinhas(j.zona), j.energia)
