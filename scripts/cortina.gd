extends Control
## Transição entre telas: a tela se desfaz em quadradinhos, troca por baixo e volta.
const COR := Color("#0b060d")
var t := -1.0
var acao := Callable()
var ruido := PackedFloat32Array()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 4096: ruido.append(randf())
func ocupada() -> bool: return t >= 0.0
func troca(f: Callable) -> void: acao = f; t = 0.0 # cobre, faz a troca, descobre
func abre() -> void: # a tela já trocou sozinha (fim de jogo, convidado): só descobre
	if t < 0.0: t = 0.42; queue_redraw()
func _process(dt: float) -> void:
	if t < 0.0: return
	t += minf(dt, 0.05) # montar o mapa demora um quadro: não pula a animação
	if t >= 0.42 and acao.is_valid(): var f := acao; acao = Callable(); f.call()
	if t > 0.85: t = -1.0
	queue_redraw()
func _draw() -> void:
	if t < 0.0: return
	var q := t / 0.35 if t < 0.35 else 1.0 if t < 0.5 else 1.0 - (t - 0.5) / 0.35
	var lado := ceilf(size.y / 30.0); var nx := int(ceilf(size.x / lado)); var ny := int(ceilf(size.y / lado))
	for y in ny:
		for x in nx:
			if ruido[(y * nx + x) % ruido.size()] * 0.55 + float(x) / nx * 0.45 < q * 1.001: draw_rect(Rect2(x * lado, y * lado, lado, lado), COR)
