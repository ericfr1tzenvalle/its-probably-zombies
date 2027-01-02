extends Control
## HUD em pixel e toque. Tudo é desenhado numa tela de 390 de altura; de pé, a tela inteira gira.
var jogo
var golpe := 9.0; var antes := 1.0; var enchendo := 0.0; var cheio := 9.0; var vida := 1.0; var rastro := 1.0; var sangue := 0.0; var espera_rastro := 0.0; var borda_dano: ImageTexture
var k := 1.0
var L := 844.0
var A := 390.0 # altura da base: 390 no celular; no PC cresce com a tela, então tudo fica menor
var pc := false # tem mouse
var app := false # rodando fora do navegador
var sem_placa := false # navegador desenhando sem a placa de vídeo
var fps_on := false # contador de quadros na tela
var alta := false # qualidade alta (540 linhas), só no PC
var quadros := 60.0 # média de quadros por segundo
var lento_t := 0.0
var avisa_t := 0.0
var avisou := false
var instalar := false
var gira := false
var novo := false
var fonte: Font = load("res://fonte/Jersey10-Regular.ttf")
var img := {}
var av := ["", "", Color.WHITE, 0.0]
var dedos := {}
var pau := Vector2.ZERO
var pau_d := Vector2.ZERO
var pau_on := false
const VERDE := Color("#8fe02c")
const CREME := Color("#fff3d6")
const TINTA := Color("#0b060d")
var bot := {} # nome -> Rect2
var teclado := true
var conq := [] # fila de conquistas para mostrar
var conq_t := 0.0
var sens := 3
var fov := 2
var visual_arma := 0 # 0 meio-termo (padrão), 1 nítida, 2 filtro forte
const FOVS := [56.0, 60.0, 64.0, 68.0, 72.0, 76.0, 80.0, 84.0] # vertical, em graus
const VEL := [0.45, 0.65, 0.8, 1.0, 1.2, 1.35, 1.5, 1.75]
var pad := "" # "" toque ou teclado; "x" controle Xbox; "p" controle PlayStation
var foco := ""
var gatilho := false
var travado := false
var eixo_t := 0.0
var menus = preload("res://scripts/menus.gd").new()
var passe = preload("res://scripts/passe.gd").new()
var avisos = preload("res://scripts/avisos.gd").new()
var aba := "" # "", "pausa", "opcoes" ou "conquistas"
var rolagem := 0
var arrasto := 0.0
var tela_cheia_ok := true
var ja_cheia := false # aberto pelo ícone da Tela de Início
var dica := false
const MISSAO := preload("res://scripts/missao.gd")

var tarefa_fim := 68.0
func _ready() -> void:
	avisos.h = self
	Con.ganhou.connect(func(c): conq.append(c); if conq.size() == 1: conq_t = 4.0; Som.toca("moedas", 0.8); Som.toca("liga", 0.4, 1.8))
	mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_NEAREST
	for n in ["barra", "vida_cheia", "vida_baixa", "vida_fundo", "coracao", "coracao_ouro", "coracao_gasto", "moeda", "vantagem0", "vantagem1", "vantagem2", "vantagem3", "b_atirar", "b_pular", "b_trocar", "b_granada", "b_dash", "b_pausa", "caveira", "bala", "bala_vazia", "direcional", "direcional_dedo"]: img[n] = load("res://hud/%s.png" % n)
	for n in 4: for e in ["on", "off"]: img["icone%d_%s" % [n, e]] = load("res://arte/icone%d_%s.png" % [n, e])
	for q in ["x_a", "x_b", "x_x", "x_y", "x_lb", "x_rb", "x_start", "p_a", "p_b", "p_x", "p_y", "p_lb", "p_rb", "p_start", "k_e", "k_2", "k_3"]: img[q] = load("res://hud/ctrl/%s.png" % q)
	Input.joy_connection_changed.connect(_ligou)
	var d := Control.new(); d.name = "Desenho"; d.mouse_filter = MOUSE_FILTER_IGNORE; d.texture_filter = TEXTURE_FILTER_NEAREST; add_child(d); d.draw.connect(func(): _pinta(d); _area_mic(); _marca(d); _fps(d)); app = not OS.has_feature("web"); avisos.monta(); cortina = load("res://scripts/cortina.gd").new(); add_child(cortina); pc = not DisplayServer.is_touchscreen_available() or OS.has_feature("windows"); if not app: pc = pc or bool(JavaScriptBridge.eval("matchMedia('(pointer: fine)').matches", true))
	teclado = pc
	if OS.has_feature("web"): var doc = JavaScriptBridge.get_interface("document"); tela_cheia_ok = doc != null and bool(doc.fullscreenEnabled); ja_cheia = bool(JavaScriptBridge.eval("navigator.standalone === true", true)); dica = not ja_cheia and not FileAccess.file_exists("user://dica.cfg") and bool(JavaScriptBridge.eval("/iPhone|iPod/.test(navigator.userAgent)", true)); if dica: FileAccess.open("user://dica.cfg", FileAccess.WRITE).store_string("visto") # só na primeira vez, mesmo que feche sem tocar em Entendi
	if not app and bool(JavaScriptBridge.eval("!!window.semPlaca", true)): sem_placa = true; jogo.amb.nivel = 0; jogo.amb.resol = 0
	carrega()
func _process(dt: float) -> void: # barra de vida animada (apanhando e enchendo) e vermelho nas laterais
	var j = jogo
	if j == null or j.estado == "menu" or j.estado == "fim": vida = 1.0; rastro = 1.0; antes = 1.0; sangue = 0.0; enchendo = 0.0; cheio = 9.0; golpe = 9.0; return
	if j.estado == "pausa": return
	avisos.passo(dt)
	var f: float = clampf(j.hp / j.hpm, 0, 1)
	golpe += dt; cheio += dt; espera_rastro -= dt
	if f < antes - 0.002: # apanhou
		if sangue < 0.85: sangue = 1.0
		if golpe > 0.08: golpe = 0.0
		if espera_rastro <= 0: espera_rastro = 0.3
		rastro = maxf(rastro, vida); vida = minf(vida, f); enchendo = 0.0
	antes = f
	if f > vida: # enchendo: sobe suave, mesmo quando a vida volta de uma vez
		vida = move_toward(vida, f, dt * maxf(0.3, (f - vida) * 2.5)); enchendo = 1.0
		if vida >= 1.0: cheio = 0.0
	else:
		vida = f; enchendo = maxf(0.0, enchendo - dt * 4.0)
	if rastro < vida: rastro = vida
	elif espera_rastro <= 0: rastro = move_toward(rastro, vida, dt * 0.55)
	sangue = maxf(0.0, sangue - dt * 1.3)

func _borda_dano() -> ImageTexture: # vermelho pontilhado que some para o centro
	var w := 48; var h := 195; var im := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var M := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	for x in w:
		for y in h:
			var beira := absf(y - h * 0.5) / (h * 0.5) # mais forte em cima e embaixo, faz uma curva
			var a := clampf(1.0 - float(x) / (w * (0.55 + 0.45 * beira * beira)), 0.0, 1.0)
			var v := a * a * 4.0; var passo := floorf(v) + (1.0 if v - floorf(v) > (M[(x % 4) + (y % 4) * 4] + 0.5) / 16.0 else 0.0)
			if passo > 0: im.set_pixel(x, y, Color(0.8 - passo * 0.04, 0.02, 0.06, minf(1.0, passo * 0.3)))
	return ImageTexture.create_from_image(im)

func carrega() -> void:
	var f := ConfigFile.new()
	if f.load("user://opcoes.cfg") != OK: return
	var j = jogo
	j.auto = f.get_value("o", "auto", j.auto); j.ajuda = f.get_value("o", "ajuda", j.ajuda); j.numeros_on = f.get_value("o", "num", j.numeros_on); j.tremor_on = f.get_value("o", "tremor", true); j.luzes_on = f.get_value("o", "luzes", true)
	sens = f.get_value("o", "sens", sens); fov = clampi(f.get_value("o", "fov", fov), 0, 7); visual_arma = f.get_value("o", "arma", 1 if f.get_value("o", "nitida", false) else 0); Som.vol_fx = f.get_value("o", "vfx", 8); Som.vol_mus = f.get_value("o", "vmus", 8); fps_on = f.get_value("o", "fps", false); alta = f.get_value("o", "alta", false)
	var n: int = f.get_value("o", "efeitos", -1)
	if n >= 0: j.amb.auto = false; j.amb.nivel = n
func salva() -> void:
	var f := ConfigFile.new(); var j = jogo
	for q in [["auto", j.auto], ["ajuda", j.ajuda], ["num", j.numeros_on], ["tremor", j.tremor_on], ["luzes", j.luzes_on], ["sens", sens], ["fov", fov], ["arma", visual_arma], ["vfx", Som.vol_fx], ["vmus", Som.vol_mus], ["fps", fps_on], ["alta", alta], ["efeitos", -1 if j.amb.auto else j.amb.nivel]]: f.set_value("o", q[0], q[1])
	f.save("user://opcoes.cfg")
var cortina: Control
func _muda_tela(n: String) -> bool: # o que troca a tela inteira; a pausa fica instantânea
	var j = jogo; var p := n.get_slice("_", 0)
	if p == "menu": return true
	if j.estado == "pausa": return false
	if p == "denovo": return j.estado != "fim" or passe.pronto
	return n in ["junto", "comecar", "sair", "voltar"] or p == "jogar" or (p == "aba" and aba == "")
func _no_menu(n: String) -> void:
	if cortina.ocupada(): return
	if _muda_tela(n): cortina.troca(_no_menu_ja.bind(n))
	else: _no_menu_ja(n)
func _no_menu_ja(n: String) -> void:
	var j = jogo
	match n:
		"junto": aba = "junto"; j.rede.sai(); j.rede.abre_menu(); return
		"criar": j.rede.cria(); return
		"entrar": j.rede.fase = "digita"; return
		"mic": return # a página ouve o toque nele (ver docs/index.html)
		"apaga": j.rede.digita(-1); return
		"conecta": j.rede.conecta(); return
		"comecar": aba = ""; j.rede.comeca_dupla(); return
		"sair": aba = ""; if j.estado == "fim": j.menu()
		else: j.rede.sai()
	if n == "sair": return
	if n.begins_with("aba_"): aba = n.substr(4); rolagem = 0; return
	var parte := n.get_slice("_", 0); var i := int(n.get_slice("_", 1))
	match parte:
		"tec": j.rede.digita(i)
		"jogar": aba = ""; j.comeca()
		"denovo":
			if j.estado == "fim" and not passe.pronto: passe.pula(); return
			aba = ""
			if j.rede.fase == "ligado": j.rede.comeca_dupla()
			else: j.comeca()
		"menu": aba = ""; j.menu()
		"continua": j.estado = "jogo"; if teclado: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		"voltar": aba = ""
		"entendi": dica = false
		"instala": JavaScriptBridge.eval("instala()", true)
		"fechar": get_tree().quit()
		"cheia":
			if ja_cheia: return
			if not tela_cheia_ok: dica = true
			else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"auto": j.auto = not j.auto; salva()
		"num": j.numeros_on = not j.numeros_on; salva()
		"tremor": j.tremor_on = not j.tremor_on; salva()
		"luzes": j.luzes_on = not j.luzes_on; salva()
		"ajuda": j.ajuda = i; salva()
		"sens": sens = i; salva()
		"fov": fov = i; salva()
		"arma": visual_arma = i; salva()
		"fps": fps_on = not fps_on; salva()
		"qual": alta = i == 1; salva()
		"vfx": Som.vol_fx = 0 if i == 0 and Som.vol_fx == 1 else i + 1; Som.atualiza(j.zona); Som.toca("moeda", 0.8); salva()
		"vmus": Som.vol_mus = 0 if i == 0 and Som.vol_mus == 1 else i + 1; salva()
		"efeitos": j.amb.auto = false; j.amb.nivel = i; j.refaz_ambiente(); salva()
func arruma() -> void:
	if jogo.estado == "fim": passe.passo(get_process_delta_time())
	if pc and not app and not avisou and jogo.estado == "jogo": # só avisa se estiver mesmo travando por alguns segundos
		quadros = lerpf(quadros, 1.0 / maxf(get_process_delta_time(), 0.001), 0.05); lento_t = lento_t + get_process_delta_time() if quadros < 26 else 0.0
		if lento_t > 5: avisou = true; avisa_t = 9.0
	avisa_t = maxf(0, avisa_t - get_process_delta_time())
	if pc and not app and Engine.get_process_frames() % 60 == 0: instalar = bool(JavaScriptBridge.eval("!!window.podeInstalar", true))
	var w := get_window().size; gira = w.y > w.x and (DisplayServer.is_touchscreen_available() or not teclado); var W := float(maxi(w.x, w.y) if gira else w.x); var H := float(mini(w.x, w.y) if gira else w.y); get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; A = 390.0 if not pc or (not teclado and pad == "") else maxf(390, H / maxf(1, roundf(H / 1080 * 5.2) / 4)); k = H / A; L = W / k; scale = Vector2(k, k); size = Vector2(L, A); rotation = PI / 2 if gira else 0.0; position = Vector2(w.x, 0) if gira else Vector2.ZERO
	jogo.mostrador.size = size; var li: int = 540 if alta and pc and jogo.amb.resol == 2 else jogo.amb.LINHAS[jogo.amb.resol]; var v := Vector2i(int(li * W / H), li); if jogo.vp.size != v: jogo.vp.size = v; jogo.vp2.size = v
	jogo.tela3d.size = v
	jogo.tela3d.material.set_shader_parameter("tam", Vector2(v))
	get_node("Desenho").size = size
	if teclado and jogo.estado == "jogo": jogo.mover = Vector2(Input.get_axis("ui_left", "ui_right") + float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), Input.get_axis("ui_down", "ui_up") + float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S)))
	_controle(get_process_delta_time())
	var preso := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if travado and not preso and teclado and pad == "" and jogo.estado == "jogo" and not jogo.foto: pausa() # o navegador soltou o mouse (Esc)
	travado = preso
	av[3] = maxf(0, av[3] - get_process_delta_time()); if conq.size(): conq_t -= get_process_delta_time(); if conq_t <= 0: conq.pop_front(); conq_t = 4.0
	avisos.rolo.visible = jogo.estado == "jogo" and jogo.morte_t < 0.0
	get_node("Desenho").queue_redraw()
func aviso(a: String, b := "", c := VERDE, t := 2.4) -> void: av = [a, b, c, t]
var mouse_ant := 0.0
func _p(v: Vector2) -> Vector2: return get_global_transform().affine_inverse() * v
func _input(e: InputEvent) -> void:
	if jogo.cena.ativa() and jogo.estado == "jogo":
		if (e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed(): jogo.cena.pula()
		return
	if e is InputEventJoypadButton:
		if e.pressed: _usa(e.device); _aperta(e.button_index)
	elif e is InputEventJoypadMotion:
		if absf(e.axis_value) > 0.5: _usa(e.device)
	elif e is InputEventScreenTouch:
		pad = ""; teclado = false; var p := _p(e.position)
		if e.pressed: _desce(e.index, p)
		else: _sobe(e.index)
	elif e is InputEventScreenDrag:
		if jogo.estado != "jogo":
			if aba == "conquistas":
				arrasto += _p(e.position).y - _p(e.position - e.relative).y
				while absf(arrasto) >= 40: rolagem -= int(signf(arrasto)); arrasto -= 40 * signf(arrasto)
			return
		var d: Dictionary = dedos.get(e.index, {}); if d.is_empty(): return
		var p := _p(e.position)
		if d.k == "anda": pau_d = (p - pau).limit_length(38); jogo.mover = Vector2(pau_d.x, -pau_d.y) / 38
		else: jogo.olhar += (p - d.p) * 0.0062 * VEL[sens]; d.p = p
	elif e is InputEventMouseButton and teclado:
		var p := _p(e.position)
		if jogo.estado != "jogo" and e.button_index > 3:
			if e.pressed and aba == "conquistas": rolagem += 1 if e.button_index == 5 else -1
			return
		if e.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if e.button_index == 1: jogo.atirando = true
		elif e.pressed: _desce(99, p); _sobe(99)
		else: jogo.atirando = false
		if e.pressed and e.button_index > 3: jogo.troca()
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# o navegador às vezes entrega um salto enorme do nada com o mouse preso: descarta
		var n: float = e.relative.length(); var salto: bool = n > 300.0 and n > mouse_ant * 4.0 + 100.0
		mouse_ant = n
		if not salto: jogo.olhar += e.relative * 0.0023 * VEL[sens]
	elif e is InputEventKey and e.pressed and not e.echo:
		if pad != "" or e.keycode in [KEY_W, KEY_A, KEY_S, KEY_D]: pad = ""; teclado = true
		if e.keycode == KEY_ENTER and jogo.estado in ["menu", "fim"] and aba == "": _no_menu("jogar" if jogo.estado == "menu" else "denovo")
		if jogo.estado == "menu" and aba == "" and e.keycode == KEY_J: _no_menu("junto")
		elif aba == "junto" and jogo.rede.fase == "menu" and e.keycode == KEY_C: _no_menu("criar")
		elif aba == "junto" and jogo.rede.fase == "menu" and e.keycode == KEY_E: _no_menu("entrar")
		elif aba == "junto" and jogo.rede.fase == "ligado" and jogo.rede.anfitriao and e.keycode == KEY_ENTER: _no_menu("comecar")
		elif aba == "junto" and jogo.rede.fase == "digita":
			if e.unicode >= 48 and e.unicode <= 57: jogo.rede.digita(e.unicode - 48)
			elif e.keycode == KEY_BACKSPACE: jogo.rede.digita(-1)
			elif e.keycode == KEY_ENTER: jogo.rede.conecta()
		if jogo.estado != "jogo":
			if e.keycode == KEY_ESCAPE and jogo.estado == "pausa": jogo.estado = "jogo"
			elif e.keycode == KEY_ESCAPE: aba = ""
			return
		match e.keycode:
			KEY_SPACE: jogo.pular = true
			KEY_R: jogo.recarrega()
			KEY_Q: jogo.troca()
			KEY_G: jogo.granada()
			KEY_SHIFT: jogo.dash()
			KEY_E, KEY_1: _faz()
			KEY_2: _faz(1)
			KEY_3: _faz(2)
			KEY_ESCAPE, KEY_P: pausa()
func pausa() -> void: aba = "pausa"; jogo.estado = "pausa"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; dedos.clear(); pau_on = false; jogo.atirando = false; jogo.mover = Vector2.ZERO
func _notification(o: int) -> void: if o == NOTIFICATION_APPLICATION_FOCUS_OUT and jogo and jogo.estado == "jogo" and not jogo.foto: pausa()
func _faz(i := 0) -> void: var o: Dictionary = jogo.opcao; if o and o.o.size() > i: o.o[i][2].call(); jogo.opcao = {}
func _desce(i: int, p: Vector2) -> void:
	if jogo.estado != "jogo":
		if jogo.estado == "fim" and aba == "" and not passe.pronto: passe.pula(); return
		for n in bot: if bot[n].has_point(p): _no_menu(n); return
		return
	if _bt("mic", p): return
	for o in 3: if _bt("op%d" % o, p): _faz(o); return
	if teclado: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _bt("pausa", p): pausa(); return
	if _bt("recarrega", p): jogo.recarrega(); return
	if teclado: return
	var d := {k = "olha", p = p}
	if _bt("atirar", p): jogo.atirando = true; d.f = 1
	elif _bt("pular", p): jogo.pular = true
	elif _bt("trocar", p): jogo.troca()
	elif _bt("granada", p): jogo.granada()
	elif _bt("dash", p): jogo.dash()
	elif p.x < L * 0.42 and not pau_on: d.k = "anda"; pau = p; pau_d = Vector2.ZERO; pau_on = true
	dedos[i] = d
func _sobe(i: int) -> void:
	var d: Dictionary = dedos.get(i, {}); dedos.erase(i); if d.get("k") == "anda": pau_on = false; jogo.mover = Vector2.ZERO
	if d.has("f"): jogo.atirando = false
func _bt(n: String, p: Vector2) -> bool: return bot.has(n) and bot[n].has_point(p)
func _voltas(c: Control, j, bx: float) -> void: # quantas vezes ainda dá para levantar
	var total: int = 2 + j.volta_extra; var w := total * 26 + 8; var q := Rect2(bx - w - 6, A - 33, w, 32)
	c.draw_rect(q, Color("#17121d"))
	for i in total: _px(c, "coracao_gasto" if i >= j.voltas() else "coracao_ouro" if j.volta_extra and i == j.voltas() - 1 else "coracao", Vector2(q.position.x + 6 + i * 26, q.position.y + 5))
func _px(c: Control, n: String, p: Vector2, a := 1.0) -> void: c.draw_texture_rect(img[n], Rect2(p, img[n].get_size() * 2), false, Color(1, 1, 1, a))
func _tx(c: Control, s: String, p: Vector2, t: int, cor := CREME, al := 0) -> float: # al: 0 esquerda, 1 centro, 2 direita; p.y é o topo
	var w := fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x; var q := Vector2(roundf(p.x - w * al * 0.5), p.y + t * 0.75)
	for o in [Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2), Vector2(2, 2), Vector2(-2, 2), Vector2(2, -2), Vector2(-2, -2)]: c.draw_string(fonte, q + o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, TINTA)
	c.draw_string(fonte, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, cor); return w
func _botao(c: Control, n: String, r: Rect2, s: String, t := 22, forte := true, preco := 0) -> void:
	bot[n] = r; if forte: c.draw_rect(Rect2(r.position + Vector2(2, 4), r.size).grow(-2), VERDE); c.draw_rect(r.grow_individual(0, -2, 0, -2), VERDE if preco < 0 else CREME); c.draw_rect(r.grow_individual(-2, 0, -2, 0), VERDE if preco < 0 else CREME)
	var w := fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x; var pw := fonte.get_string_size("$%d" % preco, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 14 if preco > 0 else 0.0; var x := r.position.x + (r.size.x - w - (pw + 10 if preco > 0 else 0.0)) / 2; var y := r.position.y + r.size.y / 2 + t * 0.28
	if forte: c.draw_string(fonte, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, TINTA)
	else: _tx(c, s, Vector2(r.position.x, r.position.y + 6), t)
	if preco > 0: c.draw_rect(Rect2(x + w + 10, r.position.y + 9, pw, r.size.y - 18), TINTA); c.draw_string(fonte, Vector2(x + w + 17, y), "$%d" % preco, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#ffc21f"))
func _milhar(n: int) -> String: var s := str(n); return s if n < 1000 else s.left(-3) + "." + s.right(3)
func _pinta(c: Control) -> void:
	bot.clear(); var j = jogo
	if j.estado == "pausa" and aba == "": aba = "pausa"
	if j.estado != "jogo" and aba == "junto": menus.junto(self, c); return
	if j.estado == "pausa" or (j.estado != "jogo" and aba != ""): menus.pinta(self, c); return
	if j.estado == "fim": passe.pinta(self, c); return
	if j.estado == "menu":
		var meio := minf(L * 0.5, 460.0 if A > 390 else L); var dy := roundf((A - 390) / 2); c.draw_rect(Rect2(0, 0, meio, A), Color(0.03, 0.02, 0.04, 0.8)); for i in 20: c.draw_rect(Rect2(meio + i * 8, 0, 8, A), Color(0.03, 0.02, 0.04, 0.8 * (1 - i / 20.0)))
		c.draw_set_transform(Vector2(0, dy))
		if true:
			_tx(c, "It's Probably", Vector2(36, 34), 72); _tx(c, "Zombies", Vector2(36, 93), 72, VERDE); _botao(c, "jogar", Rect2(36, 196, 190, 56), "Jogar", 42, true, -1); _botao(c, "junto", Rect2(242, 202, 170, 44), "Jogar junto", 26, false); if j.recorde: _tx(c, "Recorde: %d ondas vencidas" % j.recorde, Vector2(36, 264), 20, Color(CREME, 0.8))
			menus.h = self; menus.c = c; menus.o = Vector2.ZERO; menus._bot("aba_opcoes", Rect2(36, 310, 130, 40), "Opções"); menus._bot("aba_conquistas", Rect2(178, 310, 160, 40), "Conquistas")
			if pc and app: menus._bot("fechar", Rect2(350, 310, 110, 40), "Fechar")
			elif pc and teclado and A >= 440:
				if instalar: menus._bot("instala", Rect2(36, 366, 194, 40), "Instalar como app")
			if dica: menus._cabe(); menus._dica(); menus._solta(); return
		c.draw_set_transform(Vector2.ZERO); for n in bot: bot[n] = Rect2(bot[n].position + Vector2(0, dy), bot[n].size)
		return
	if j.ofusca > 0: c.draw_rect(Rect2(0, 0, L, A), Color(1, 0.97, 0.85, clampf(j.ofusca * 0.75, 0, 0.82)))
	var verm := maxf(sangue, 0.3 + 0.15 * sin(j.T * 5.0) if vida < 0.35 and j.hp > 0 else 0.0)
	if verm > 0.01:
		if borda_dano == null: borda_dano = _borda_dano()
		c.draw_texture_rect(borda_dano, Rect2(0, 0, 130, A), false, Color(1, 1, 1, verm)); c.draw_texture_rect(borda_dano, Rect2(L - 130, 0, -130, A), false, Color(1, 1, 1, verm))
	var a = j.armas[j.ai]
	# cantos
	avisos.pinta(c); var x := 12.0
	for i in 4: if j.vant[i]: c.draw_texture_rect(img["icone%d_on" % i], Rect2(x, 36, 28, 28), false); x += 31
	tarefa_fim = 68.0
	if j.onda > 0 and (not j.energia or j.missao_ativa): _tarefa(c, j)
	if j.onda: _tx(c, str(j.onda), Vector2(L / 2, 4), 42, CREME, 1)
	var vem: bool = av[3] > 0 and j.espera > 0 and str(av[0]).begins_with("Vem aí")
	if vem: _tx(c, "%s  %ds" % [av[0], ceili(j.espera)], Vector2(L / 2, 44), 19, av[2], 1)
	else:
		_tx(c, (j.EV[j.sorteio.i][0] if j.sorteio else ("%s em %d" % [j.EV[j.evento][0], ceili(j.espera)] if j.evento >= 0 else "%s em %d" % [j.ONDAS.proxima(j.onda + 1), ceili(j.espera)] if j.ONDAS.proxima(j.onda + 1) != "" else "Começa em %d" % ceili(j.espera))) if j.espera > 0 else "Faltam %d" % (j.faltam + j.Z.size()), Vector2(L / 2, 42 if j.onda else 10), 17, CREME, 1)
	if j.chefe: _px(c, "caveira", Vector2(L / 2 - 134, 62)); c.draw_rect(Rect2(L / 2 - 112, 64, 236, 18), TINTA); c.draw_rect(Rect2(L / 2 - 108, 68, 228 * clampf(j.chefe.hp / j.chefe.hpm, 0, 1), 10), Color("#e0442e")); c.draw_rect(Rect2(L / 2 - 108, 68, 228 * clampf(j.chefe.hp / j.chefe.hpm, 0, 1), 2), Color("#ff8a6a"))
	bot.pausa = Rect2(L - 46, 2, 44, 44); _px(c, "b_pausa", Vector2(L - 35, 13))
	if j.rede.ativo and j.rede.voz_mic != "nuvem": bot.mic = Rect2(L - 46, 46, 44, 40); _mic(c, Vector2(L - 31, 54), j.rede.voz_mic); if teclado and pad == "": _tx(c, "V", Vector2(L - 42, 54), 15, Color(CREME, 0.7))
	# barra de vida e munição
	var bx := roundf(L / 2 - 150)
	var treme := Vector2.ZERO # pancada: o painel da vida sacode
	if golpe < 0.3: treme = Vector2(sin(golpe * 90.0) * 5.0, cos(golpe * 71.0) * 3.0) * (1.0 - golpe / 0.3)
	_px(c, "barra", Vector2(bx, A - 40)); _px(c, "vida_fundo", Vector2(bx + 8, A - 30) + treme); var f: float = clampf(j.hp / j.hpm, 0, 1); var t: Texture2D = img.vida_baixa if f < 0.35 else img.vida_cheia
	var x0 := bx + 24 + treme.x; var y0 := A - 26 + treme.y; var n := ceili(vida * 58); c.draw_texture_rect_region(t, Rect2(x0, y0, n * 2, 18), Rect2(0, 0, n, 9))
	var nr := ceili(rastro * 58) # o pedaço perdido estoura branco, fica vermelho e encolhe
	if nr > n: c.draw_rect(Rect2(x0 + n * 2, y0, (nr - n) * 2, 18), Color.WHITE if golpe < 0.12 else Color("#e0442e")); c.draw_rect(Rect2(x0 + n * 2, y0 + 14, (nr - n) * 2, 4), Color.WHITE if golpe < 0.12 else Color("#90030c"))
	if enchendo > 0.0 and n > 3: # enchendo: ponta acesa e um brilho correndo pela barra
		c.draw_rect(Rect2(x0 + n * 2 - 6, y0, 6, 18), Color(1, 1, 0.85, enchendo)); c.draw_rect(Rect2(x0 + n * 2 - 12, y0, 6, 18), Color(1, 1, 0.85, enchendo * 0.45))
		var onde := fmod(j.T * 1.6, 1.0) * (n * 2 + 24) - 12
		for lin in 9:
			var px := roundf((onde - lin * 2) / 2.0) * 2.0; var de_x := clampf(px, 0, n * 2); var ate := clampf(px + 10, 0, n * 2)
			if ate > de_x: c.draw_rect(Rect2(x0 + de_x, y0 + lin * 2, ate - de_x, 2), Color(1, 1, 1, 0.55 * enchendo))
	if cheio < 0.4: c.draw_rect(Rect2(x0, y0, n * 2, 18), Color(1, 1, 1, 0.9 * (1.0 - cheio / 0.4))) # completou: pisca
	if j.apostado > 0: var preso: float = roundf(clampf(j.apostado / j.hpm, 0, 1) * 116); c.draw_rect(Rect2(bx + 140 - preso, A - 26, preso, 18), Color("#5c0f1c"))
	var bate := maxf(0.0, sin(j.T * 11.0)) * 3.0 * enchendo; c.draw_texture_rect(img.coracao, Rect2(Vector2(bx + 8, A - 28) + treme - Vector2(bate, bate), img.coracao.get_size() * 2 + Vector2(bate, bate) * 2), false)
	_tx(c, str(a.bala), Vector2(bx + 197, A - 33), 32, Color("#ff6a4a") if a.bala < a.pente * 0.25 else CREME, 2); _tx(c, str(a.res), Vector2(bx + 226, A - 22), 17, Color("#b9a9bd"), 2); var nb := mini(a.pente, 8); for i in nb: _px(c, "bala" if i < ceili(float(a.bala) / a.pente * nb) else "bala_vazia", Vector2(bx + 231 + i * 8, A - 23)); bot.recarrega = Rect2(bx + 150, A - 46, 150, 46)
	if j.nome_t > 0:
		var fx := bx - 12
		if a.el != "": fx -= _tx(c, D.t.ELS[a.el].n.to_lower(), Vector2(fx, A - 26), 17, Color(D.t.ELS[a.el].s), 2) + 5
		_tx(c, a.nome, Vector2(fx, A - 26), 17, CREME, 2)
	# botões
	if not teclado and pad == "":
		for q in [["atirar", 22, 32, 76, 70], ["granada", 104, 26, 46, 42], ["trocar", 92, 80, 46, 42], ["pular", 40, 111, 46, 42], ["dash", 150, 80, 46, 42]]: var r := Rect2(L - q[1] - q[3], A - q[2] - q[3], q[3], q[3]); bot[q[0]] = r; _px(c, "b_" + q[0], r.position + Vector2.ONE * (q[3] - q[4]) / 2, 0.45 if (q[0] == "granada" and j.gran > 0) or (q[0] == "dash" and j.dash_cd > 0) else 1.0)
		if j.dash_cd > 0: var cd: Vector2 = bot.dash.get_center(); c.draw_arc(cd, 24, -PI / 2, -PI / 2 + TAU * (1 - j.dash_cd / j.DASH_CD), 32, VERDE, 4); _tx(c, str(ceili(j.dash_cd)), cd - Vector2(0, 14), 26, CREME, 1)
		if pau_on: _px(c, "direcional", pau - Vector2(42, 42), 0.55); _px(c, "direcional_dedo", pau + pau_d - Vector2(17, 17))
	# mira
	var W: Dictionary = D.t.WT[a.tipo]; var g: float = roundf((6 + W.sp * 260 + j.rec * 9) / 2) * 2; var o := Vector2(roundf(L / 4) * 2, roundf(A / 4) * 2 - 1); var rs := [Rect2(g, 0, 8, 2), Rect2(-g - 6, 0, 8, 2), Rect2(0, g, 2, 8), Rect2(0, -g - 6, 2, 8), Rect2(0, 0, 2, 2)]
	for r in rs: c.draw_rect(Rect2(r.position + o, r.size).grow(2), TINTA)
	for r in rs: c.draw_rect(Rect2(r.position + o, r.size), Color("#ff6a4a") if f < 0.35 else VERDE if j.na_mira else CREME)
	if j.acerto > 0 or j.acerto_k > 0: for i in 4: var d := Vector2(-1 if i % 2 else 1, -1 if i > 1 else 1); for m in (5 if j.acerto_k > 0 else 3): c.draw_rect(Rect2(o + d * (8 + m * 2), Vector2(2, 2)), VERDE if j.acerto_k > 0 else CREME)
	if j.rel > 0: c.draw_rect(Rect2(o + Vector2(-20, 26), Vector2(42, 8)), TINTA); c.draw_rect(Rect2(o + Vector2(-18, 28), Vector2(38 * (1 - j.rel / j.relm), 4)), VERDE)
	if (teclado or pad != "") and j.dash_cd > 0: c.draw_rect(Rect2(o + Vector2(-20, 38), Vector2(42, 8)), TINTA); c.draw_rect(Rect2(o + Vector2(-18, 40), Vector2(38 * (1 - j.dash_cd / j.DASH_CD), 4)), Color("#7fc6d8"))
	# números de dano
	var cam: Camera3D = j.des.cam; if j.numeros_on: for m in j.numeros: var q: Vector3 = m.p + Vector3(m.x * m.t * 0.5, m.t * 1.2, 0); if not cam.is_position_behind(q): var s := cam.unproject_position(q) / Vector2(j.vp.size) * Vector2(L, A); _tx(c, str(m.v), s, int((26 if m.g else 17) * (1 + maxf(0, 1 - m.t / 0.13) * 0.5)), Color(m.c, clampf(1 - (m.t - 0.5) * 4, 0, 1)), 1)
	# máquina ao alcance
	var op: Dictionary = j.opcao
	if op and op.o.size() and op.o[0][0] == "Chamar a onda": _chamar(c)
	elif op:
		var y := A - 102 if op.o.size() else A - 74
		if op.t != "": _tx(c, op.t, Vector2(L / 2, y - 22 - op.get("sobe", 0)), 18, CREME, 1)
		var ws := []; var tot := 0.0
		for b in op.o: var w := fonte.get_string_size(b[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 40 + (fonte.get_string_size("$%d" % b[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 24 if b[1] else 0.0); ws.append(w); tot += w + 14
		var ox: float = roundf(L / 2 - (tot - 14) / 2) + op.get("lado", 0) # sai da frente da bandeja da máquina de armas
		for i in op.o.size():
			var b: Array = op.o[i]; _botao(c, "op%d" % i, Rect2(ox, y, ws[i], 44), b[0], 22, true, b[1]); ox += ws[i] + 14; if b.size() > 3: c.draw_rect(Rect2(ox - ws[i] - 14 + 6, y + 6, 6, 32), b[3])
			if pad != "" or teclado: _icone(c, pad + ["_x", "_b", "_lb"][i] if pad != "" else ["k_e", "k_2", "k_3"][i], Vector2(ox - ws[i] - 18, y - 2))
	if avisa_t > 0: _tx(c, "Lento? Ligue a aceleração gráfica do navegador", Vector2(12, A - 24), 14, Color(CREME, minf(1, avisa_t) * 0.75))
	if av[3] > 0 and not vem:
		var ya := 88 if j.chefe else (64 if j.onda else 32)
		_tx(c, av[0], Vector2(L / 2, ya), 19, av[2], 1); if av[1] != "": _tx(c, av[1], Vector2(L / 2, ya + 21), 14, CREME, 1)
	if j.protegido > 0: # escudo de quem acabou de nascer ou voltar
		var pq: float = j.protegido; if pq > 0.8 or fmod(pq, 0.2) > 0.1: for m in 3: c.draw_rect(Rect2(m * 2, m * 2, L - m * 4, A - m * 4), Color(0.37, 0.9, 0.96, 0.75 - m * 0.22), false, 2)
		_tx(c, "Protegido %d" % ceili(pq), Vector2(bx + 6, A - 60), 17, Color("#7fc6d8"))
	if conq.size(): # aviso de conquista: desce, espera e sobe
		var q: Array = conq[0]; var des := clampf(minf((4.0 - conq_t) / 0.18, conq_t / 0.18), 0, 1); var w := maxf(fonte.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x, 96) + 56; var r := Rect2(L - 58 - w, -46 + roundf(des * 27) * 2, w, 42); c.draw_rect(Rect2(r.position + Vector2(2, 4), r.size).grow(-2), Color("#ffc21f")); c.draw_rect(r.grow_individual(0, -2, 0, -2), TINTA); c.draw_rect(r.grow_individual(-2, 0, -2, 0), TINTA)
		var im: Texture2D = img[q[5]]; var t2 := minf(28.0 / im.get_width(), 28.0 / im.get_height()); t2 = 2.0 if t2 >= 2 else 1.0 if t2 >= 1 else t2; var ts := im.get_size() * t2; c.draw_texture_rect(im, Rect2(r.position + Vector2(24, 21) - ts / 2, ts), false); _tx(c, "Conquista", r.position + Vector2(46, 4), 15, Color("#ffc21f")); _tx(c, q[1], r.position + Vector2(46, 18), 20)
	if j.rede.ativo: avisos.parceiro(c)
	if j.caido > 0 and j.rede.ativo and j.rede.fora and j.morte_t < 0.0: _tx(c, "Assistindo o parceiro. Você volta na próxima onda", Vector2(L / 2, A / 2 - 35), 26, CREME, 1)
	elif j.morte_t >= 0.0:
		var m: float = j.morte_t; var fecha := smoothstep(0.3, 2.1, m); c.draw_rect(Rect2(0, 0, L, A), Color(0.22 * (1.0 - fecha), 0.0, 0.015, 0.25 + 0.6 * fecha))
		var borda := A * 0.35 * smoothstep(0.9, 2.3, m); c.draw_rect(Rect2(0, 0, L, borda), Color.BLACK); c.draw_rect(Rect2(0, A - borda, L, borda), Color.BLACK)
		if m > 0.7: var al := smoothstep(0.7, 1.2, m); _tx(c, "Os dois caíram" if j.rede.acabou else "Você morreu", Vector2(L / 2, A / 2 - 30), 52, Color(1.0, 0.27, 0.2, al), 1)
	elif j.caido > 0: _tx(c, "Derrube um zumbi para voltar" if j.voltas() > 0 else "Sem voltas: espere o parceiro" if j.rede.ativo else "Sem voltas", Vector2(L / 2, A / 2 - 45), 24, CREME, 1); _tx(c, str(ceili(j.caido)), Vector2(L / 2, A / 2 - 17), 48, VERDE, 1); if j.rede.ativo: _tx(c, "Se os dois caírem, acaba", Vector2(L / 2, A / 2 + 32), 16, Color("#ff6a4a"), 1)

# ---------- microfone
const MIC := ["..###..", "..###..", "#.###.#", "#.###.#", "#..#..#", ".#####.", "...#...", ".#####."]
func _mic(c: Control, p: Vector2, e: String) -> void: # e: estado do meu microfone, ou "par" e "fala" para o parceiro
	var cor: Color = {"on": VERDE, "fala": VERDE, "pedindo": Color("#ffc21f"), "par": Color("#7fc6d8"), "off": Color("#b9a9bd")}.get(e, Color("#e0442e"))
	var px := []
	for y in MIC.size(): for x in 7: if MIC[y][x] == "#": px.append(Rect2(p + Vector2(x, y) * 2, Vector2(2, 2)))
	for r in px: c.draw_rect(r.grow(2), TINTA)
	for r in px: c.draw_rect(r, cor)
	if e == "fala": # ondinhas ao lado, pulando
		for i in 2: var a := 4 + 4 * (int(jogo.T * 8 + i) % 2) + i * 2; var q := Rect2(p + Vector2(18 + i * 6, 8 - a / 2), Vector2(2, a)); c.draw_rect(q.grow(2), TINTA); c.draw_rect(q, VERDE)
	elif not e in ["on", "par", "pedindo"]: # desligado: risco; negado: o microfone inteiro fica vermelho
		for i in 9: c.draw_rect(Rect2(p + Vector2(-2 + i * 2, 16 - i * 2), Vector2(2, 2)).grow(2), TINTA)
		for i in 9: c.draw_rect(Rect2(p + Vector2(-2 + i * 2, 16 - i * 2), Vector2(4, 2)), Color("#ff6a4a") if e == "off" else CREME)
func _area_mic() -> void: # conta para a página onde o botão está
	if not bot.has("mic"): jogo.rede.voz_botao(Rect2()); return
	var w := Vector2(get_window().size); var r: Rect2 = get_global_transform() * bot.mic; jogo.rede.voz_botao(Rect2(r.position / w, r.size / w))

# ---------- controle
func _ligou(dev: int, on: bool) -> void:
	if on: return
	if pad != "" and Input.get_connected_joypads().is_empty():
		pad = ""; teclado = pc
		if jogo.estado == "jogo": pausa()
func _usa(dev: int) -> void:
	var n := Input.get_joy_name(dev).to_lower()
	var novo_ := "p" if ["playstation", "sony", "054c", "dualshock", "dualsense", "ps3", "ps4", "ps5"].any(func(x): return x in n) else "x"
	if pad == "": dedos.clear(); pau_on = false; jogo.mover = Vector2.ZERO; jogo.atirando = false
	pad = novo_
func _morto(v: Vector2) -> Vector2:
	var q := v.length()
	return Vector2.ZERO if q < 0.18 else v / q * minf(1.0, (q - 0.18) / 0.77)
func _controle(dt: float) -> void:
	eixo_t = maxf(0, eixo_t - dt)
	if pad == "" or Input.get_connected_joypads().is_empty(): return
	var dev: int = Input.get_connected_joypads()[0]
	var a := _morto(Vector2(Input.get_joy_axis(dev, JOY_AXIS_LEFT_X), Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y)))
	var m := _morto(Vector2(Input.get_joy_axis(dev, JOY_AXIS_RIGHT_X), Input.get_joy_axis(dev, JOY_AXIS_RIGHT_Y)))
	var rt := Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_RIGHT)
	if jogo.estado == "jogo":
		jogo.mover = Vector2(a.x, -a.y)
		jogo.olhar += Vector2(m.x, m.y * 0.65) * m.length() * 3.4 * VEL[sens] * dt
		if rt > 0.35 and not gatilho: gatilho = true; jogo.atirando = true
		elif rt < 0.25 and gatilho: gatilho = false; jogo.atirando = false
	else:
		gatilho = false
		if a.length() > 0.6 and eixo_t <= 0: eixo_t = 0.22; _anda_foco(Vector2(signf(a.x), 0) if absf(a.x) > absf(a.y) else Vector2(0, signf(a.y)))
func _aperta(b: int) -> void:
	if (jogo.estado == "jogo" and jogo.rede.ativo and b == JOY_BUTTON_DPAD_UP) or (jogo.estado != "jogo" and foco == "mic" and bot.has("mic") and b == JOY_BUTTON_A): jogo.rede.voz_troca(); return
	if jogo.estado == "jogo":
		var op: Dictionary = jogo.opcao
		var n: int = op.o.size() if op else 0
		match b:
			JOY_BUTTON_A: jogo.pular = true
			JOY_BUTTON_X:
				if n: _faz(0)
				else: jogo.recarrega()
			JOY_BUTTON_B:
				if n > 1: _faz(1)
				else: jogo.dash()
			JOY_BUTTON_LEFT_STICK: jogo.dash()
			JOY_BUTTON_LEFT_SHOULDER:
				if n > 2: _faz(2)
				else: jogo.recarrega()
			JOY_BUTTON_Y: jogo.troca()
			JOY_BUTTON_RIGHT_SHOULDER: jogo.granada()
			JOY_BUTTON_START: pausa()
		return
	match b:
		JOY_BUTTON_DPAD_LEFT: _anda_foco(Vector2.LEFT)
		JOY_BUTTON_DPAD_RIGHT: _anda_foco(Vector2.RIGHT)
		JOY_BUTTON_DPAD_UP: _anda_foco(Vector2.UP)
		JOY_BUTTON_DPAD_DOWN: _anda_foco(Vector2.DOWN)
		JOY_BUTTON_A:
			if jogo.estado == "fim" and not passe.pronto: passe.pula()
			elif bot.has(foco): _no_menu(foco)
		JOY_BUTTON_B:
			if jogo.estado == "pausa":
				if aba == "pausa": jogo.estado = "jogo"
				else: aba = "pausa"
			else: aba = ""
			foco = ""
		JOY_BUTTON_START:
			if jogo.estado == "pausa": jogo.estado = "jogo"
			elif aba == "": _no_menu("jogar" if jogo.estado == "menu" else "denovo")
		JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
			if aba == "": return
			var abas := ["pausa", "opcoes", "conquistas"] if jogo.estado == "pausa" else ["opcoes", "conquistas"]
			aba = abas[posmod(abas.find(aba) + (1 if b == JOY_BUTTON_RIGHT_SHOULDER else -1), abas.size())]; rolagem = 0; foco = "aba_" + aba
func _anda_foco(d: Vector2) -> void:
	if aba == "conquistas" and d.y != 0: rolagem += int(d.y); return
	if not bot.has(foco): return
	var de: Vector2 = bot[foco].get_center()
	var melhor := ""
	var nota := 1e9
	for n in bot:
		var v: Vector2 = bot[n].get_center() - de
		var frente := v.dot(d)
		if n == foco or frente < 4: continue
		var q := frente + absf(v.dot(d.orthogonal())) * 2.5
		if q < nota: nota = q; melhor = n
	if melhor != "": foco = melhor; Som.toca("gira", 0.5)
func _icone(c: Control, n: String, centro: Vector2, t := 26.0) -> void:
	c.draw_circle(centro, t * 0.52, TINTA)
	c.draw_texture_rect(img[n], Rect2(centro - Vector2(t, t) / 2, Vector2(t, t)), false)
func _fps(c: Control) -> void:
	if fps_on: _tx(c, "%d FPS" % Engine.get_frames_per_second(), Vector2(L - 16, 92 if bot.has("mic") and jogo.estado == "jogo" else 58), 18, CREME, 2)
func _marca(c: Control) -> void: # no menu com controle: moldura no botão escolhido e os ícones
	if pad == "" or jogo.estado == "jogo" or bot.is_empty(): return
	if not bot.has(foco):
		foco = ""
		for n in ["jogar", "denovo", "continua", "voltar"]:
			if bot.has(n): foco = n; break
		if foco == "": foco = bot.keys()[0]
	c.draw_rect(bot[foco].grow(5), TINTA, false, 7)
	c.draw_rect(bot[foco].grow(5), Color("#ffc21f"), false, 3)
	_icone(c, pad + "_a", bot[foco].end)
	if bot.has("continua"): _icone(c, pad + "_b", bot.continua.position)
	if bot.has("voltar"): _icone(c, pad + "_b", bot.voltar.position)
	if aba != "" and bot.has("aba_opcoes"):
		var primeira: Rect2 = bot.get("aba_pausa", bot.aba_opcoes)
		_icone(c, pad + "_lb", primeira.position + Vector2(-4, 0), 24)
		_icone(c, pad + "_rb", bot.aba_conquistas.position + Vector2(bot.aba_conquistas.size.x + 4, 0), 24)
func _larg(t: String, n: int) -> float: return fonte.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x
func _chamar(c: Control) -> void: # botão pequeno, com área de toque maior que o desenho
	var r := Rect2(L / 2 - 66, A - 82, 132, 28); bot.op0 = r.grow(8)
	c.draw_rect(Rect2(r.position + Vector2(2, 3), r.size), VERDE); c.draw_rect(r.grow_individual(0, -2, 0, -2), CREME); c.draw_rect(r.grow_individual(-2, 0, -2, 0), CREME)
	c.draw_string(fonte, Vector2(r.position.x + (r.size.x - _larg("Chamar onda", 16)) / 2, r.position.y + 19), "Chamar onda", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, TINTA)
	if pad != "" or teclado: _icone(c, pad + "_x" if pad != "" else "k_e", r.position - Vector2(4, 2))
func _tarefa(c: Control, j) -> void: # missão: lista com caixinhas e, embaixo, as peças já guardadas
	var lista: Array = MISSAO.linhas(j)
	var larg := 0.0
	for l in lista: larg = maxf(larg, _larg(l[0], 15))
	c.draw_rect(Rect2(10, 68, larg + 36, 6 + lista.size() * 20), Color(TINTA, 0.8))
	for i in lista.size():
		var y := 73 + i * 20; var feito: bool = lista[i][1]
		c.draw_rect(Rect2(16, y, 14, 14), VERDE if feito else CREME)
		if feito: c.draw_polyline(PackedVector2Array([Vector2(18, y + 7), Vector2(22, y + 11), Vector2(28, y + 3)]), TINTA, 3)
		else: c.draw_rect(Rect2(18, y + 2, 10, 10), TINTA)
		_tx(c, lista[i][0], Vector2(38, y - 2), 15, Color("#b9a9bd") if feito else CREME)
		if feito: c.draw_rect(Rect2(38, y + 7, _larg(lista[i][0], 15), 2), CREME)
	tarefa_fim = 74.0 + lista.size() * 20
	if not j.doutor or j.portal: return
	for i in 3: _peca_icone(c, i, Vector2(10 + i * 30, tarefa_fim + 4), j.pecas[i] > 0)
	tarefa_fim += 32
func _peca_icone(c: Control, i: int, p: Vector2, tem: bool) -> void: # desenho provisório até ter a arte
	c.draw_rect(Rect2(p, Vector2(26, 26)), Color(TINTA, 0.8))
	var cor := Color.WHITE if tem else Color(1, 1, 1, 0.18)
	if i == 0:
		c.draw_rect(Rect2(p + Vector2(5, 19), Vector2(16, 4)), Color("#6b7686") * cor)
		for k in 3: c.draw_rect(Rect2(p + Vector2(7, 5 + k * 5), Vector2(12, 3)), Color("#e08a3c") * cor)
	elif i == 1:
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(13, 3), p + Vector2(20, 11), p + Vector2(13, 23), p + Vector2(6, 11)]), Color("#d8324a") * cor)
	else:
		c.draw_arc(p + Vector2(11, 12), 8, 0.6, 3.75, 12, Color("#efe2c4") * cor, 4)
		c.draw_line(p + Vector2(11, 12), p + Vector2(20, 5), Color("#7fc6d8") * cor, 2)
		c.draw_rect(Rect2(p + Vector2(9, 18), Vector2(4, 6)), Color("#6b7686") * cor)
