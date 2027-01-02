extends Node
## Última Ficha no Godot. Regras portadas do jogo web; os números vêm de dados/dados.json.
class Zumbi:
	var k: String; var pele: String; var d: Dictionary; var p := Vector3.ZERO; var vy := 0.0; var v := Vector2.ZERO; var hp := 0.0; var hpm := 0.0; var t := 0.0; var atk := 0.0; var cd := 0.0; var fl := 0.0; var fln := 0.0; var st := 0.0; var fogo := 0.0; var fogo_d := 0.0; var fogo_t := 0.0; var fogo_fora := false; var fogo_autor := false; var acido := 0.0
	var trava := 0.0; var desvia := 0.0 # preso numa quina: escorrega para o lado
	var s := 1.0; var spd := 1.0; var lado := 1.0; var wk := 0.0; var pos := 0.0; var pousa := 0.0; var longe := 1.0; var ent = null; var ent_t := 0.0; var ent_T := 1.0; var ar := false; var morto := false; var sem_cabeca := false; var q := -1.0; var em := Vector2.ZERO; var chefe := ""; var ve := true; var ve_t := 0.0; var pf := false; var perto := false; var num = null; var choq := 0.0; var fim_el := 1
	var id := 0; var segue := false; var alvo_p := Vector3.ZERO
	var novo := ""; var fora_t := 0.0; var ho := 0.0; var act := 0; var feito := false; var cd2 := 3.0; var esp := 0.0; var festa := 0.0; var dash := 0.0; var dir := Vector2.ZERO; var fase := 0; var mascara := 0.0
class Arma:
	var tipo: String; var rar := 0; var el := ""; var dano := 0.0; var pente := 1; var bala := 1; var res := 1; var nome := ""; var pap := 0; var n := 0; var rec := 1.0; var lenda := false; var lvl := 0
const CAIXA := "caixa"
const PAL_NEON := [[253,244,162],[253,198,55],[97,224,217],[249,161,30],[246,123,32],[201,125,72],[23,130,174],[225,72,43],[229,30,47],[143,45,60],[20,68,117],[31,39,93],[43,23,77],[203,6,54],[204,4,9],[142,4,61],[144,3,12],[87,6,92],[90,3,25],[38,5,98],[34,4,63],[28,4,44],[36,2,20],[6,2,15],[10,6,24],[20,11,51],[38,24,72],[58,42,96],[92,74,130],[36,87,214],[47,224,224],[127,176,105],[224,32,47],[146,146,180],[218,150,104]]
const REDE := preload("res://scripts/rede.gd")
var rede
const N := preload("res://scripts/novos.gd")
const ONDAS := preload("res://scripts/ondas.gd")
var plano := ONDAS.new()
var breu := 0.0
var avisada := -1 # última onda cujo "vem aí" já foi mostrado
var empurrao := Vector2.ZERO; var dash_cd := 0.0; const DASH_CD := 2.5; const DASH_V := 16.0; const PANCADA_R := 4.5; const PANCADA_M := 1.1; var ofusca := 0.0; var raio_ima := []; var bomba_t := 0.0; var bombas := []; var sem_volta := false # dano de míssil, bombardeio, torre ou armadilha não levanta
const EV := [["Chuva de Fichas", "Dinheiro em dobro"], ["Gravidade de Lua", "Todo mundo pula alto"], ["Cabeçudos", "Cabeças enormes, tiro na testa vale mais"], ["Casa Cheia", "Mais inimigos, prêmio no fim da onda"], ["Sangue Quente", "Inimigos rápidos; cada abate cura"], ["Bala de Ouro", "Seu dano dobra nesta onda"], ["Noite de Gala", "Escurece, mas os prêmios são melhores"], ["Palhaçada", "Só palhaço, e eles explodem em cadeia"], ["Matilha", "Uma onda de cachorros"], ["Chão de Gelo", "Você e eles escorregam"], ["Tudo Explode", "Cada morte explode e leva os vizinhos"], ["Bombardeio", "Saia dos círculos no chão"], ["Munição Infinita", "Atire sem gastar bala"], ["Só na Cabeça", "Tiro no corpo quase não faz nada"], ["Gigantes", "Poucos, enormes e valem mais"], ["Tudo ou Nada", "Você e eles batem o dobro"], ["Adaptar", "Os zumbis aprendem com a sua última onda"]]
const FORCA := [1.0, 1.25, 1.55, 1.9, 2.4] # dano por raridade
const TURB := [1.0, 2.0, 3.6, 6.0] # dano por nível da Turbinadora
const RESERVA := {pistola = 6, revolver = 6, smg = 5.5, escopeta = 5.5, fuzil = 5, precisao = 5.5, lanca = 3, tambor = 4, plasma = 5, besta = 6, chamas = 3, granada = 3} # pentes guardados
const CIA := Color(0.37, 0.9, 0.96)
const ROXO := Color(0.69, 0.31, 1)
const VERDE := Color(0.56, 0.88, 0.17)
var amb: Ambiente
var placas
var maquina # a máquina de armas
var aquece := 0
var esquenta := 0 # quadros do menu desenhados ainda atrás da tela de carregamento
var evento := -1; var sorteio := {}; var niq := {st = 0, t = 0.0, a = [0.0, 0.0, 0.0], de = [0.0, 0.0, 0.0], k = [0, 0, 0], ok = 0}; var rol := {st = 0, a = 0.0, t = 0.0}; var roda := {st = 0, a = 0.0, t = 0.0}; var dobro := {st = 0, t = 0.0}; var trap := {t = 0.0, cd = 0.0, k = 0.0}; var torre := {t = 0.0, cd = 0.0, k = 0.0, yaw = 0.0, rc = 0.0}; var missil := {n = 0, k = 0.0, cd = 0.0}; var altar := 0; var apostado := 0.0; var aposta_onda := -1 # vida presa no altar até essa onda acabar
var protegido := 0.0; var levou := false; var na_partida := {}; var ondas_choque := []; var racha := 0.0; var numeros_on := true; var tique := 0
var des: Desenho
var fis: Fisica
var hud: Control
var vp: SubViewport
var uso := {} # granada ou refrigerante na mão: n, t (0 a 1), v (por segundo), solta
var vp2: SubViewport # aplica o filtro de cores no tamanho do pixel, e não no da tela
var mostrador: TextureRect
var tela3d: TextureRect
var estado := "menu"
var T := 0.0
# jogador
var P := Vector3(0, 0, 21); var vel := Vector2.ZERO; var vy := 0.0; var yaw := 0.0; var pitch := 0.04; var hp := 100.0; var hpm := 100.0; var ferido := 9.0; var grana := 500; var armas: Array[Arma] = []; var ai := 0
@onready var VIDA_EXTRA: bool = D.VIDA_EXTRA
var cool := 0.0; var rel := 0.0; var relm := 1.0; var swap := 0.0; var rec := 0.0; var bob := 0.0; var chao := true; var treme := 0.0; var coice := 0.0; var clar := 0.0; var clar_c := Color(1, 0.7, 0.3); var fogo_t := 0.0; var fk := 0.0; var rr := 0.0; var dor := 0.0; var gran := 0.0; var turbo := 0.0; var vant := [0, 0, 0, 0]; var caido := 0.0; var quedas := 0; var voltas_usadas := 0; var volta_extra := 0; const VOLTA_VIDA := [0.6, 0.4, 0.3]; const VOLTA_PRECO := 4000; var acerto := 0.0; var acerto_k := 0.0; var na_mira := false; var sway := Vector2.ZERO; var alvo: Zumbi; var alvo_t := 0.0; var alvo_ve := false; var nome_t := 0.0; var vm := Transform3D.IDENTITY; var vm2 := Transform3D.IDENTITY; var maos
# partida
var onda := 0; var faltam := 0; var espera := 8.0; var nasce := 0.0; var abates := 0; var na_testa := 0; var chefes_p := 0; var energia := false; var bateria := 0; var bat_p := Vector2.ZERO; var portas := []; var zona := 0; var vistas := {}; var chefe: Zumbi; var congela := 0.0; var gemido := 1.0; var recorde := 0; var tele_cd := 0.0
var missao_ativa := false; var doutor := false; var pecas := [0, 0, 0]; var portal := false # missão do portal
var caixa := {spot = 0, st = "fechada", t = 0.0, usos = 0, k = 0, tampa = 0.0}; var turb := {st = false, t = 0.0}
var Z: Array[Zumbi] = []; var fx: Array[Dictionary] = []; var tiros: Array[Dictionary] = []; var itens: Array[Dictionary] = []; var manchas: Array[Dictionary] = []; var numeros: Array[Dictionary] = []; var marcas: Array[Dictionary] = []
var mover := Vector2.ZERO; var olhar := Vector2.ZERO; var atirando := false; var pular := false; var tremor_on := true; var luzes_on := true; var auto := true; var ajuda := 1; var opcao := {}; var foto := ""
func _ready() -> void:
	DisplayServer.window_set_title("It's Probably Zombies")
	N.prepara(); rede = REDE.new(self); randomize(); vp = SubViewport.new(); vp.size = Vector2i(467, 216); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; vp.positional_shadow_atlas_size = 0; vp2 = SubViewport.new(); vp2.disable_3d = true; vp2.size = vp.size; vp2.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp2); vp2.add_child(vp)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color.BLACK; vp.add_child(e); des = Desenho.new(); vp.add_child(des); des.prepara(); maos = load("res://scripts/maos.gd").new(); des.add_child(maos); maos.prepara(); amb = Ambiente.new(); des.add_child(amb); amb.prepara(e.environment, des); placas = load("res://scripts/placas.gd").new(); des.add_child(placas); placas.monta(des); des.add_child(load("res://scripts/natal.gd").new()); des.get_child(des.get_child_count() - 1).monta(des); maquina = load("res://scripts/maquina.gd").new(); des.add_child(maquina); maquina.monta(); fis = Fisica.new()
	tela3d = TextureRect.new(); tela3d.texture = vp.get_texture(); tela3d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; tela3d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tela3d.stretch_mode = TextureRect.STRETCH_SCALE; tela3d.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/pixel.gdshader")
	mostrador = TextureRect.new(); mostrador.texture = vp2.get_texture(); mostrador.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; mostrador.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; mostrador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.set_shader_parameter("cores", load("res://hud/cores.png")); tela3d.material = m; hud = load("res://scripts/hud.gd").new(); hud.jogo = self; add_child(hud); vp2.add_child(tela3d); hud.add_child(mostrador); hud.move_child(mostrador, 0); var bd = load("res://scripts/borda.gd").new(); bd.j = self; bd.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(bd); hud.move_child(bd, 1)
	var fr = load("res://scripts/frente.gd").new(); fr.j = self; hud.add_child(fr); hud.move_child(fr, 1)
	var cf := ConfigFile.new(); if cf.load("user://recorde.cfg") == OK: recorde = cf.get_value("r", "ondas", 0)
	recorde = Con.traz(recorde); Con.leva()
	menu()
func menu() -> void:
	rede.sai()
	estado = "menu"; limpa(); energia = true; zona = 0; portas = D.t.DOORS.duplicate(true); portas[0].open = true; mundo()
	for q in [["cozinheiro", 5.4, 13.6], ["carteiro", 8.6, 9.6], ["palhaco", 3.4, 16.2], ["mecanico", 1.6, 8], ["atleta", 10.6, 13]]: var z := Zumbi.new(); z.pele = q[0]; z.k = "dado"; z.d = D.t.ED.dado; z.p = Vector3(q[1], 0, q[2]) * D.E; z.v = Vector2(2, 0); z.wk = q[1] * 3; Z.append(z)
var sorteio_em := 0.0 # segundos até a roda girar sozinha depois da onda
func limpa() -> void: sorteio_em = 0.0; uso = {}; dash_cd = 0.0; empurrao = Vector2.ZERO; ofusca = 0; raio_ima = []; bombas = []; bomba_t = 3.0; evento = -1; sorteio = {}; niq.st = 0; rol.st = 0; roda.st = 0; dobro.st = 0; trap.t = 0.0; trap.cd = 0.0; torre.t = 0.0; torre.cd = 0.0; missil.n = 0; missil.cd = 0.0; altar = 0; apostado = 0.0; aposta_onda = -1; turbo = 0; ondas_choque.clear(); racha = 0; Z.clear(); fx.clear(); tiros.clear(); itens.clear(); manchas.clear(); numeros.clear(); marcas.clear(); chefe = null; alvo = null; turb.st = false; caixa = {spot = 0, st = "fechada", t = 0.0, usos = 0, k = 0, tampa = 0.0}
func comeca() -> void:
	if rede.fase != "ligado": rede.sai()
	if cena.ativa(): cena.fim()
	limpa(); estado = "jogo"; morte_t = -1.0; doutor = false; pecas = [0, 0, 0]; portal = false; energia = false; bateria = 0; zona = 0; vistas = {0: 1}; portas = D.t.DOORS.duplicate(true); P = Vector3(0, 0, 21 * D.E); vel = Vector2.ZERO; vy = 0; yaw = 0; pitch = 0.04; hp = 100; hpm = 100; grana = 500; vant = [0, 0, 0, 0]; caido = 0; quedas = 0; voltas_usadas = 0; volta_extra = 0; onda = 0; faltam = 0; espera = 8; abates = 0; na_testa = 0; chefes_p = 0; gran = 0; dor = 0; clar = 0; swap = 0; rel = 0; tele_cd = 0; protegido = 4.0; levou = false; na_partida = {}
	armas = [nova_arma(0, "pistola", "")]; ai = 0; var b: Array = [[32.4, 17], [17.3, -10.6], [-12.2, -21.4], [12.2, -22.2], [31.8, -9.4], [-4.6, -3.2]].pick_random(); bat_p = Vector2(b[0], b[1]) * D.E; caixa.spot = [1, 2, 3].pick_random() # máquina: um lugar só, sorteado, a uma porta do começo
	caixa.st = "fechada"; caixa.usos = 0; maquina.encerra(self); mundo(); hud.avisos.zera(); hud.aviso("Prepare-se", "Ache a bateria para ligar as máquinas")
var cena = preload("res://scripts/cena_lab.gd").new()
func mundo() -> void: rede.portas_mudaram(); fis.monta(portas); des.mapa.energia(energia); des.luzes = D.t.luz_on if energia else D.t.luz_off; refaz_ambiente()
func refaz_ambiente() -> void: des.zona(zona, vizinhas(zona)); amb.muda(zona, vizinhas(zona), energia); Som.ambiente(zona)
func ev(i: int) -> bool: return evento == i
func choca(p: Vector3, f := 1.0) -> void: ondas_choque.append([p, 0.0, f]); if ondas_choque.size() > 3: ondas_choque.pop_front()
func anim(nome: String, p: Vector3, tam: float, l: float, c := Color.WHITE, soma := 0.0, sobe := 0.0, giro := 0.0, deitado := false) -> void: fx.append({k = "a", n = nome, p = p, s = tam, t = 0.0, l = l, c = c, m = soma, v = sobe, r = giro, f = deitado})
func vizinhas(z: int) -> Array:
	var r := [z]
	for d in portas:
		if d.open and (int(d.z[0]) == z or int(d.z[1]) == z): r.append(int(d.z[1]) if int(d.z[0]) == z else int(d.z[0]))
	return r
# ---------- armas
func sorteia_rar(s := 0.0) -> int:
	var w := [46 - s * 4, 28.0, 15 + s, 8 + s * 1.2, 3 + s * 0.8]; var tot := 0.0
	for i in 5: w[i] = maxf(w[i], 3); tot += w[i]
	var r := randf() * tot
	for i in 5:
		r -= w[i]
		if r < 0: return i
	return 0
func nova_arma(rar: int, tipo := "", el := "?") -> Arma:
	var W: Dictionary = D.t.WT
	if tipo == "":
		var tot := 0.0
		for k in W: tot += W[k].w
		var r := randf() * tot; tipo = "smg"
		for k in W:
			r -= W[k].w
			if r < 0: tipo = k; break
	if tipo == "chamas": el = "fogo"
	if el == "?": el = ["fogo", "choque", "acido"].pick_random() if randf() < [0.05, 0.25, 0.45, 0.6, 0.7][rar] else ""
	var b: Dictionary = W[tipo]; var a := Arma.new(); a.tipo = tipo; a.rar = rar; a.el = el; a.lenda = rar == 4; a.dano = b.dmg * FORCA[rar] * randf_range(0.94, 1.08); a.pente = roundi(b.mag * (1 + rar * 0.1)); a.rec = b.rel * (1 - rar * 0.05); if a.lenda and tipo == "tambor": a.pente = roundi(a.pente * 1.5)
	if a.lenda and tipo == "plasma": a.dano *= 1.35
	a.nome = D.t.LEG[tipo][0] if a.lenda else "%s %s" % [b.n, D.t.ADJ.pick_random()]; a.bala = a.pente; a.res = int(a.pente * RESERVA[tipo]); return a
func mult(a: Arma) -> float: return (1 + a.lvl * 0.6) * TURB[a.pap] * (1.2 if vant[3] else 1.0) # Dobro ou Nada, Turbinadora e Olho Morto
func dps(a: Arma) -> int:
	var b: Dictionary = D.t.WT[a.tipo]; var l: float = {pistola = 2.0, granada = 3.0, lanca = 1.8}.get(a.tipo, 1.0) if a.lenda else 1.0 # balas a mais das lendárias
	return maxi(10, roundi(a.dano * mult(a) * l * b.pel * b.rpm / 600.0) * 10)
func cor_arma(a: Arma) -> Color: return D.cor(D.t.PAPC[a.pap]) if a.pap else D.cor(D.t.ELS[a.el].c) if a.el != "" else D.c("ouro")
func pega_arma(a: Arma, onde = null) -> void:
	if a.lenda: Con.soma("lendarias")
	if armas.size() < 2: armas.append(a); ai = armas.size() - 1
	else:
		var o := armas[ai]; armas[ai] = a
		if onde != null: itens.append({k = "arma", a = o, p = onde, t = 0.0, visto = true})
	swap = 0.35; rel = 0; nome_t = 2.4; Som.recarga(a.tipo); hud.aviso(a.nome, D.t.RAR[a.rar] + (" " + D.t.ELS[a.el].n if a.el != "" else ""), Color(D.t.RCS[a.rar]), 2.0)
func recarrega() -> void:
	var a := armas[ai]; if rel > 0 or a.bala >= a.pente or a.res <= 0 or swap > 0: return
	relm = a.rec * (0.55 if vant[1] else 1.0); rel = relm; Som.recarga(a.tipo)
func troca() -> void:
	if armas.size() < 2: return
	ai = 1 - ai; swap = 0.35; rel = 0; nome_t = 2.4; Som.recarga("pistola")
func enche() -> void:
	for a in armas: a.res = int(a.pente * RESERVA[a.tipo]); a.bala = a.pente
func granada() -> void:
	if gran > 0 or caido > 0 or not uso.is_empty(): return
	gran = 11; uso = {n = "mao_granada", t = 0.0, v = 1.43, solta = 0.6}; Som.toca("r_pistola", 0.4, 1.7)
func solta_granada() -> void:
	var f := -des.cam.global_basis.z; tiros.append({k = "granada_mao", p = des.cam.global_position + f * 0.6, v = f * 15 + Vector3(0, 4, 0), g = 16.0, t = 0.0, pavio = 1.1, r = 4.4, d = 150 * pow(1.13, onda), foe = false}); rede.projetil(tiros[-1]); Som.toca("r_pistola", 0.5, 1.4)
func raio_zumbi(o: Vector3, d: Vector3, m: float, larg := 0.0, pula := []) -> Array: # [zumbi, distância, testa]
	var b := []
	for e: Zumbi in Z:
		if e.morto or e in pula: continue
		var s := e.s; var r: float = e.d.r * s + larg; var cr: float = e.d.cr * s * (1.6 if ev(2) else 1.0) + larg * 0.5; var ho: float = 0.0 if e.k == "banca" else e.ho * s * e.lado if e.novo != "" else -0.05 * e.d.h * s * e.lado; var ya := atan2(o.x - e.p.x, o.z - e.p.z)
		var oc := Vector3(e.p.x + cos(ya) * ho, e.p.y + e.d.cy * s, e.p.z - sin(ya) * ho) - o; var tc := oc.dot(d); var hit := []
		if tc > 0 and oc.length_squared() - tc * tc < cr * cr: hit = [e, tc - sqrt(cr * cr - oc.length_squared() + tc * tc), true]
		else:
			var h := Fisica.caixa(o, d, e.p.x - r, e.p.x + r, e.p.y, e.p.y + e.d.h * s + larg, e.p.z - r, e.p.z + r, m)
			if h.size(): hit = [e, h[0], false]
		if hit.size() and hit[1] < m and (b.is_empty() or hit[1] < b[1]): b = hit
	return b
func atira() -> void:
	var a := armas[ai]; var b: Dictionary = D.t.WT[a.tipo]; a.bala -= 0 if ev(12) else 1; a.n += 1; if a.n == 1: Con.marca("arsenal", a.tipo)
	cool += 60.0 / b.rpm; rec = minf(1.6, rec + b.rec * 0.7); coice += b.rec * 0.012; yaw += randf_range(-1, 1) * b.rec * 0.0032; clar = minf(0.6, 0.2 + b.rec * 0.16); clar_c = cor_arma(a) if a.pap or a.el != "" else Color(1, 0.72, 0.32); fk = minf(1.4, fk + b.rec * 0.5); rr = randf_range(-1, 1) * minf(1, b.rec); treme = maxf(treme, b.rec * 0.065); fogo_t = 0.055; Som.tiro(a.tipo)
	var cam := des.cam.global_transform; var o := cam.origin; var F := -cam.basis.z; var boca := (vm2 if duas(a.tipo) and a.n % 2 else vm) * Vector3(0, D.t.MUZ[a.tipo][1], D.t.MUZ[a.tipo][0]); var c := cor_arma(a); var mu := mult(a)
	if a.lenda and a.tipo == "precisao" and grana >= 50: grana -= 50; mu *= 2
	des.acende(boca, 7.5 + b.rec * 2, clar_c, 1.6 + b.rec)
	if b.rec > 1.2: Input.vibrate_handheld(15); racha = maxf(racha, 0.35)
	if a.n % (3 if b.rpm > 400 else 1) == 0: anim("fumaca_p", boca + F * 0.12, 0.16 + b.rec * 0.1, 0.5, Color(0.8, 0.8, 0.85), 0, 0.5, randf() * TAU)
	if not (a.tipo in ["revolver", "lanca"]): var ej := vm * Vector3(0.05, 0.06, -0.08); fx.append({k = "d", p = ej, v = cam.basis.x * randf_range(1.6, 2.6) + Vector3(vel.x, randf_range(1.8, 2.8), vel.y), s = 0.055 if a.tipo == "escopeta" else 0.035, c = D.c("verm") if a.tipo == "escopeta" else D.c("ouro"), t = 0.0, l = 0.8, r = randf() * TAU})
	if a.lenda and a.tipo == "revolver" and randf() < 1.0 / 6: mu *= 6; hud.aviso("×6", "", Color("#ffae45"), 0.5)
	if b.has("proj"):
		for i in (3 if a.lenda else 1): var d := F + cam.basis.x * ((i - 1) * 0.13 if a.lenda else 0.0); tiros.append({k = "granada", p = boca, v = d * 24 + Vector3(0, 2.5, 0), g = 13.0, t = 0.0, d = a.dano * mu * (0.6 if a.lenda else 1.0), el = a.el, r = 3.2, foe = false}); rede.projetil(tiros[-1])
		return
	for i in int(b.pel) * (2 if a.lenda and a.tipo == "pistola" else 1):
		var sp: float = b.sp * (0.6 if vant[3] else 1.0); var an := randf() * TAU; var r := sqrt(randf()) * sp; var d := (F + (cam.basis.x * cos(an) + cam.basis.y * sin(an)) * r).normalized(); var w := fis.raio(o, d, 90); var fim: float = w[0]; var feitos := []
		while feitos.size() < ((8 if a.lenda and a.tipo == "besta" else 4) if b.has("pierce") else 1):
			var h := raio_zumbi(o, d, w[0], 0.06 + ajuda * 0.05 if ajuda else 0.03, feitos); if h.is_empty(): break
			feitos.append(h[0]); var p: Vector3 = o + d * h[1]; if not b.has("pierce"): fim = h[1]
			fere(h[0], a.dano * mu * ((3.0 if ev(2) else 2.0) if h[2] else 1.0), h[2], a.el, p, true, 2.0 if a.lenda and a.tipo == "chamas" else 1.0)
			if i < 3:
				gosma(p, 2, 0.45); var wb := fis.raio(p, d, 4.5)
				if wb[1] != null and wb[0] < 4 and randf() < 0.8: marca(p + d * wb[0], wb[1], randf_range(0.7, 1.3), Color.WHITE, 14)
			if a.pap == 3 and i == 0 and a.n % 4 == 0: explode(p, 2.6, a.dano * mu * 1.5, 0, a.el); rede.estouro(p, 2.6, a.el)
			if h[2]: anim("p_estouro", p, 1.5, 0.22, Color(0.75, 1, 0.3), 0.6)
			else: anim("p_brilho", p, 0.55, 0.14, c, 0.7, 0, randf() * TAU)
			acerto = 0.12
			if a.lenda and a.tipo == "smg":
				for q: Zumbi in Z:
					if not q.morto and q != h[0] and q.p.distance_to(p) < 7 and sem_parede(p, q.p + Vector3.UP): var qp := q.p + Vector3.UP; fx.append({k = "b", a = p, b = qp, c = D.c("ouro"), w = 0.03, t = 0.0, l = 0.07}); fere(q, a.dano * mu * 0.7, false, a.el, qp); break
			if a.lenda and a.tipo == "fuzil" and a.n % 5 == 0: explode(p, 2.4, a.dano * mu * 2, 0, a.el); rede.estouro(p, 2.4, a.el)
		var pf := o + d * fim
		if rede.ativo and i < 5: rede.bala(pf, not feitos.is_empty())
		if i < 6:
			var tl := boca.distance_to(pf)
			if a.el == "" and a.pap == 0: fx.append({k = "t0", a = boca, b = pf, c = c, n = a.pap, w = (0.05 if b.rec > 1.5 else 0.034) * (1.0 + a.pap * 0.35) * (0.6 if b.pel > 1 else 1.0), v = clampf(tl / 190.0, 0.035, 0.16), t = 0.0, l = clampf(tl / 190.0, 0.035, 0.16) + (0.1 + a.pap * 0.09)}) # arma normal: risco reto
			else: fx.append({k = "t", a = boca, b = pf, el = a.el, pap = a.pap, seg = 11 if b.pel > 1 else 29, t = 0.0, v = clampf(tl / 110.0, 0.07, 0.15), l = clampf(tl / 110.0, 0.07, 0.15) + 0.21})
		if feitos.is_empty() and w[1] != null and w[0] < 80:
			if i < 6: marca(pf, w[1], randf_range(0.07, 0.12), D.c("preto"), 9)
			anim("p_brilho", pf + w[1] * 0.06, minf(0.42, 0.06 + w[0] * 0.07), 0.13, c, 0.8, 0, randf() * TAU);
			if i < 2: anim("fumaca_p", pf + w[1] * 0.12, minf(0.45, 0.08 + w[0] * 0.07), 0.45, Color(0.75, 0.7, 0.62), 0, 0.4, randf() * TAU)
			if i < 3: fx.append({k = "d", p = pf, v = w[1] * 2 + Vector3(randf_range(-1, 1), randf_range(1, 3), randf_range(-1, 1)), s = 0.07, c = D.c("areia"), t = 0.0, l = 0.4, r = 0.0})
func fere(e: Zumbi, d: float, testa: bool, el: String, p: Vector3, bala := false, brasa := 1.0) -> void:
	if e.morto: return
	var puro := d # antes dos multiplicadores: é o que segue para o choque em cadeia e a queimadura
	var com: String = rede.r_arma if rede.autor else armas[ai].tipo
	if rede.convidado:
		if rede.so_efeito: return
		rede.manda({t = "h", i = e.id, d = d, v = testa, el = el, p = [p.x, p.y, p.z], b = bala, br = brasa, sv = sem_volta})
	if e.acido > 0: d *= 1.3
	if ev(5) or ev(15): d *= 2
	if ev(13) and bala and not testa: d *= 0.25
	if plano.licao == "testa" and testa and espera <= 0: d *= 0.5
	if e.novo != "":
		d = N.recebe(self, e, d, testa, bala, p)
		if d <= 0: return
	e.hp -= d; e.fl = 1; if e.k != "banca" and e.k != "caca" and e.k != "guindaste": e.st = maxf(e.st, 0.07)
	if rede.autor: pass # o número é só de quem atirou
	elif e.num != null and e.num.t < 0.05 and bala:
		e.num.v += roundi(d)
		if testa: e.num.g = true; e.num.c = Color("#8fe02c")
	else: e.num = {p = p + Vector3(randf_range(-0.15, 0.15), 0.2, 0), v = roundi(d), g = testa, c = Color("#8fe02c") if testa else Color(D.t.ELS[el].s) if el != "" else Color.WHITE, t = 0.0, x = randf_range(-1.2, 1.2)}; numeros.append(e.num)
	if bala:
		var b: Dictionary = D.t.WT[com]; var hv := 0.04 if e.k == "banca" else 0.18 if e.k == "caca" else 1.0; var dr := Vector2(e.p.x - P.x, e.p.z - P.z).normalized(); e.v += dr * (0.55 if b.pel > 1 else 1.1 + b.rec) * hv * (1.4 if testa else 1.0); e.fln = minf(1, e.fln + (0.8 if testa else 0.3) * hv * (0.4 if b.pel > 1 else 1.0)); if testa and hv == 1 and e.k != "guindaste": e.st = maxf(e.st, 0.2)
	if el == "fogo" and e.pele != "bombeiro": e.fogo_d = maxf(e.fogo_d if e.fogo > 0 else 0.0, puro * 0.22 * brasa); e.fogo = 3; e.fogo_fora = sem_volta; e.fogo_autor = rede.autor
	if el == "acido": e.acido = 4
	if el == "choque": e.choq = 0.35
	if el != "": e.fim_el = {fogo = 2, choque = 3, acido = 1}[el]
	if el == "choque" and bala and not rede.convidado:
		var n := 0
		for q: Zumbi in Z:
			if n < 2 and q != e and not q.morto and q.p.distance_to(e.p) < 4.5 and sem_parede(p, q.p + Vector3.UP): n += 1; fx.append({k = "z", a = p, b = q.p + Vector3(0, q.d.h * 0.6, 0), c = CIA, w = 0.045, t = 0.0, l = 0.18}); fere(q, puro * 0.4, false, "choque", q.p + Vector3.UP)
	if e.hp <= 0:
		if rede.convidado: e.hp = 1
		else: mata(e, testa)
func mata(e: Zumbi, testa: bool) -> void:
	if e.morto: return
	e.morto = true; var meu: bool = not rede.autor
	if rede.ativo and rede.anfitriao: rede.manda({t = "m", i = e.id, v = testa, meu = rede.autor, sv = sem_volta})
	if meu:
		abates += 1; Con.soma("abates"); if e.k == "banca": Con.soma("chefes"); chefes_p += 1
		plano.abates += 1; plano.testas += int(testa); plano.dist += Vector2(e.p.x - P.x, e.p.z - P.z).length()
		ganha(roundi(e.d.cash * 0.5 * (1.3 if testa else 1.0) / 5) * 5)
	Som.toca("g%d" % (randi() % 3), 0.8); if randf() < 0.55: Som.toca("m%d" % (randi() % 3), 0.5)
	var hy: Vector3 = e.p + Vector3(0, e.d.cy * e.s, 0); var meio: Vector3 = e.p + Vector3(0, e.d.h * 0.55, 0)
	if testa and e.novo != "" and e.k != "viralata": var nf: Dictionary = D.t.NOVOS[e.k]; fx.append({k = "h", p = hy, v = Vector3(randf_range(-2.5, 2.5), randf_range(6, 8.5), randf_range(-2.5, 2.5)), s = nf.cab * e.s, q = int(nf.b) + 21, f = e.lado, t = 0.0, l = 1.15, r = randf_range(-9, 9)})
	if e.k == "viralata": e.sem_cabeca = false
	if testa:
		if meu: na_testa += 1; Con.soma("testa")
		if meu: acerto_k = 0.3; congela = maxf(congela, 0.045); treme = maxf(treme, 0.3); racha = maxf(racha, 0.5); Som.toca("o%d" % (randi() % 3), 0.95); Input.vibrate_handheld(25)
		anim("p_onda", hy, 2.6, 0.3, VERDE, 0.7); fx.append({k = "r", p = hy, s = 2.4, t = 0.0, l = 0.22, c = D.c("ouro")}); gosma(hy, 13, 1)
		if e.pele == "carteiro": fx.append({k = "h", p = hy + Vector3(0, 0.35, 0), v = Vector3(randf_range(-1.5, 1.5), randf_range(8, 10), randf_range(-1.5, 1.5)), s = 0.8, q = 146, f = e.lado, t = 0.0, l = 1.7, r = randf_range(-7, 7)})
		if e.pele != "": fx.append({k = "h", p = hy, v = Vector3(randf_range(-2.5, 2.5), randf_range(6, 8.5), randf_range(-2.5, 2.5)), s = e.d.h * e.s * 0.56, q = base(e.pele) + 13, f = e.lado, t = 0.0, l = 1.15, r = randf_range(-9, 9)})
	elif meu: acerto_k = 0.18
	if e.k != "bola8": e.sem_cabeca = testa and (e.pele != "" or e.novo != ""); e.q = 0; e.ent = null; e.atk = 0; e.em = Vector2(e.p.x - P.x, e.p.z - P.z).normalized() * (0.2 if e.k == "banca" else 1.2 if e.k == "caca" or e.k == "guindaste" else 3 + D.t.WT[rede.r_arma if rede.autor else armas[ai].tipo].rec * 1.4); fx.append({k = "c", e = e, t = 0.0, l = 1.5}); gosma(meio, 44 if e.k == "banca" else 16 if e.k == "caca" else 6, 1.5 if e.k == "banca" else 0.8); mancha(e.p, 5.0 if e.k == "banca" else randf_range(1.3, 2))
	else: cacos(meio, 14, ["roxo", "ouro", "rosa", "verde"]); explode(meio, 3.4, 90 * pow(1.10, onda - 1), 26 if ev(7) else 14); for i in 26: fx.append({k = "d", p = meio, v = Vector3(randf_range(-4, 4), randf_range(4, 10), randf_range(-4, 4)), s = 0.09, c = Color.from_hsv(randf(), 0.75, 1), t = 0.0, l = 1.6, r = randf() * TAU})
	if ev(4): hp = minf(hpm, hp + 12)
	if ev(10) and e.k != "bola8" and e.k != "banca": explode(meio, 2.8, 60 * pow(1.10, onda - 1))
	var am := armas[ai]
	if meu and am.lenda and am.tipo == "escopeta": am.bala = mini(am.pente, am.bala + 3)
	if meu and not sem_volta and caido > 0 and morte_t < 0.0 and not rede.fora and voltas() > 0: caido = 0; hp = hpm * VOLTA_VIDA[voltas_usadas]; voltas_usadas += 1; protegido = 3.0; Con.soma("voltas"); hud.aviso("De volta ao jogo", ""); Som.toca("liga", 0.6)
	if rede.convidado:
		if e.k == "banca": chefe = null; choca(meio, 1.6)
		return
	var r := randf(); var sorte := 5.0 if ev(6) else 0.0
	if e.k == "banca":
		choca(meio, 1.6); racha = 1; for i in 3: anim("bola_fogo", meio + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)), 4, 0.7)
		larga(e.p, nova_arma(4 if randf() < clampf(0.1 + onda * 0.02, 0.2, 0.5) else 3)) # uma arma só: lendária 20% na onda 5, até 50% da 20 em diante
		item("municao", e.p + Vector3(0, 0, 1.4)); item("vida", e.p - Vector3(0, 0, 1.4)); hud.aviso("Grandão no chão", "Pegue o que ele deixou"); chefe = null
	elif (e.k == "caca" or e.k == "guindaste") and r < 0.3: larga(e.p, nova_arma(clampi(sorteia_rar(onda * 0.3 + sorte) + 1, 0, 4)))
	elif r < (0.05 if ev(6) else 0.012): larga(e.p, nova_arma(sorteia_rar(onda * 0.3 + sorte)))
	elif r < 0.09: item("municao", e.p)
	elif r < 0.12: item("vida", e.p)
func ganha(n: int, premio := false) -> void: var v := n * (2 if ev(0) and not premio else 1); grana += v; hud.avisos.dinheiro(v); Con.recorde("grana", grana)
func paga(n: int) -> bool:
	if grana < n: hud.aviso("Sem grana", "", Color("#ff6a4a"), 0.9); return false
	grana -= n; Som.toca("faisca", 0.3, 1.6); return true
func item(k: String, p: Vector3) -> void: itens.append({k = k, p = Vector3(p.x, fis.chao(p.x, p.z, 0.1, maxf(3, p.y + 0.6), 0) + 0.5, p.z), t = 0.0})
func larga(p: Vector3, a: Arma) -> void: itens.append({k = "arma", a = a, p = Vector3(p.x, fis.chao(p.x, p.z, 0.1, maxf(3, p.y + 0.6), 0) + 0.7, p.z), t = 0.0})
var area: MeshInstance3D
func area_chefe(liga: bool) -> void:
	if area == null:
		if not liga: return
		var m := CylinderMesh.new(); m.top_radius = PANCADA_R; m.bottom_radius = PANCADA_R; m.height = 0.02; m.radial_segments = 48; m.cap_bottom = false
		var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color = Color(0.95, 0.04, 0.04, 0.55)
		area = MeshInstance3D.new(); area.mesh = m; area.material_override = mt; area.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vp.add_child(area)
	area.visible = liga
	if liga: area.position = Vector3(chefe.p.x, fis.chao(chefe.p.x, chefe.p.z, 0.1, chefe.p.y, 0.3) + 0.1, chefe.p.z)
func dash() -> void: # arranco curto para onde está andando; parado, pula para trás
	if estado != "jogo" or caido > 0 or dash_cd > 0: return
	var m := mover if mover.length() > 0.2 else Vector2(0, -1); m = m.normalized(); var sn := sin(yaw); var cs := cos(yaw)
	empurrao += Vector2(m.x * cs - m.y * sn, -m.x * sn - m.y * cs) * DASH_V; dash_cd = DASH_CD; Som.toca("carta", 0.8, 0.55); fumaca(P + Vector3(0, 0.15, 0), 5, D.c("areia"), 1.0)
func voltas() -> int: return maxi(0, 2 + volta_extra - voltas_usadas) # quantas vezes ainda levanta matando
func apanha(d: float) -> void:
	if rede.mirando:
		if d > 0: rede.manda({t = "d", d = d})
		return
	if ev(15): d *= 2
	if (estado != "jogo" and not (rede.ativo and estado == "pausa")) or caido > 0 or d <= 0: return
	if protegido > 0: Som.toca("faisca", 0.25, 1.5); return
	levou = true
	hp -= d; ferido = 0; dor = minf(1, dor + 0.5); racha = maxf(racha, 0.7); treme = maxf(treme, 0.25); Som.toca("g1", 0.6, 0.7); Input.vibrate_handheld(30)
	if hp <= 0: hp = 0; quedas += 1; caido = maxf(12.0, 20.0 - quedas * 2.0) if rede.ativo else maxf(4, 11 - quedas * 1.6); if armas[ai].bala + armas[ai].res < 3: armas[ai].bala = armas[ai].pente
	if hp <= 0 and voltas() == 0 and not rede.ativo: caido = 0.001 # sem volta sozinho: acabou
var morte_t := -1.0 # sozinho: a queda aparece antes da tela de fim
const MORTE_DURA := 2.4
func tombo() -> float: var q := clampf(morte_t / 0.8, 0.0, 1.0); return q * q
func fim() -> void:
	if estado == "fim": return
	if (not rede.ativo or rede.acabou) and estado == "jogo":
		if morte_t < 0.0: morte_t = 0.0; caido = 1.0; atirando = false; dor = 1.0; racha = 1.0; treme = 0.6; uso = {}; Som.toca("g1", 1.0, 0.45); Input.vibrate_handheld(220)
		if morte_t < MORTE_DURA: return
		morte_t = -1.0
	hud.passe.comeca(self); hud.cortina.abre(); rede.fora = false; estado = "fim"; hud.aba = ""; hud.novo = onda - 1 > recorde; if onda - 1 > recorde: recorde = onda - 1; var cf := ConfigFile.new(); cf.set_value("r", "ondas", recorde); cf.save("user://recorde.cfg"); Con.leva()
# ---------- efeitos
func estrela(p: Vector3, s: float, c: Color, l := 0.08) -> void: fx.append({k = "s", p = p, s = s, c = c, t = 0.0, l = l, r = randf() * TAU})
func fumaca(p: Vector3, n: int, c: Color, s: float) -> void:
	for i in n: fx.append({k = "p", p = p + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3)) * s, v = Vector3(randf_range(-1, 1) * s, randf_range(0.4, 1.4), randf_range(-1, 1) * s), s = randf_range(0.5, 0.9) * s, c = c, t = 0.0, l = randf_range(0.4, 0.75), r = randf() * TAU})
func cacos(p: Vector3, n: int, cs: Array) -> void:
	for i in n: fx.append({k = "d", p = p, v = Vector3(randf_range(-4, 4), randf_range(1.5, 7), randf_range(-4, 4)), s = randf_range(0.09, 0.26), c = D.c(cs.pick_random()), t = 0.0, l = randf_range(0.7, 1.3), r = randf() * TAU})
func gosma(p: Vector3, n: int, v: float) -> void:
	for i in n: var l: String = ["gGos", "gGos", "gCer", "osso", "gDente", "gGos", "gOlho"][i % 7] if n > 2 else "gGos"; var a := randf() * TAU; var s := randf_range(1.5, 5) * v; fx.append({k = "g", p = p, v = Vector3(cos(a) * s, randf_range(2.5, 7.5) * v, sin(a) * s), s = randf_range(0.45, 0.7) if l == "osso" else randf_range(0.18, 0.42), tx = l, t = 0.0, l = randf_range(1, 1.9), r = randf() * TAU, w = randf_range(-11, 11)})
	if fx.size() > 200: fx = fx.slice(fx.size() - 200)
func mancha(p: Vector3, s: float) -> void: manchas.append({p = Vector3(p.x, fis.chao(p.x, p.z, 0.05, maxf(3, p.y + 0.3), 0) + 0.1 + manchas.size() % 9 * 0.004, p.z), s = s, r = randf() * TAU, t = 0.0}); if manchas.size() > 30: manchas.pop_front()
func marca(p: Vector3, n: Vector3, s: float, c: Color, l: float) -> void:
	if absf(n.y) > 0.5: return
	marcas.append({p = p + n * (0.012 + marcas.size() % 7 * 0.003), a = atan2(n.x, n.z), s = s, c = c, r = randf() * TAU, t = 0.0, l = l}); if marcas.size() > 40: marcas.pop_front()
func sem_parede(a: Vector3, b: Vector3) -> bool: var d := b - a; var l := d.length(); return l < 0.1 or fis.raio(a, d / l, l)[0] >= l - 0.1
func exposto(p: Vector3, pes: Vector3, alt: float) -> bool: var o := p + Vector3(0, 0.6, 0); return sem_parede(o, pes + Vector3(0, alt * 0.5, 0)) or sem_parede(o, pes + Vector3(0, alt * 0.9, 0)) # a explosão alcança o tronco ou a cabeça
var so_ver := false # estouro do parceiro: aparece aqui, o dano é de quem atirou
func explode(p: Vector3, r: float, d: float, em_mim := 0.0, el := "") -> void:
	Som.toca("boom", 1); var c: Color = {choque = CIA, acido = Color(0.6, 1, 0.2)}.get(el, Color(1, 0.6, 0.25)); clar = maxf(clar, 0.5); clar_c = c; fx.append({k = "l", p = p + Vector3(0, 0.6, 0), r = r * 4, c = c, f = 3.4, t = 0.0, l = 0.45}); choca(p, r / 3.0); var q := Vector2(p.x - P.x, p.z - P.z).length(); var perto_ := clampf(1 - q / 14, 0, 1); treme = maxf(treme, perto_ * 0.8); racha = maxf(racha, perto_ * 0.9)
	if el == "choque": anim("p_estouro", p, r * 2.4, 0.4, c, 0.7); for i in 5: fx.append({k = "z", a = p, b = p + Vector3(randf_range(-1, 1), randf_range(0, 1), randf_range(-1, 1)) * r, c = c, w = 0.05, t = 0.0, l = 0.25})
	else:
		anim("bola_fogo" if randf() < 0.5 else "explosao", p + Vector3(0, r * 0.2, 0), r * 2.1, 0.5, Color(0.7, 1.1, 0.4) if el == "acido" else Color.WHITE, 0.15)
		for i in 3: anim("oleo", p + Vector3(randf_range(-1, 1), randf_range(0, 0.7), randf_range(-1, 1)) * r * 0.5, r * randf_range(0.7, 1.1), randf_range(0.6, 0.95), Color(0.7, 1.1, 0.4) if el == "acido" else Color.WHITE, 0, 1.0, randf() * TAU); fx[-1].t = -0.1 * i
	for i in 3: anim("fumaca_g", p + Vector3(randf_range(-1, 1) * r * 0.4, randf_range(0.2, 0.8), randf_range(-1, 1) * r * 0.4), r * randf_range(0.9, 1.4), randf_range(1.0, 1.5), Color(0.5, 0.46, 0.46), 0, 1.3, randf() * TAU); fx[-1].t = randf_range(-0.42, -0.26)
	anim("p_onda", p + Vector3(0, 0.08, 0), r * 2.8, 0.42, c, 0.6, 0, 0, true); cacos(p, 9, ["laranja", "preto", "ouro"]); manchas.append({p = Vector3(p.x, fis.chao(p.x, p.z, 0.05, p.y + 0.2, 0.3) + 0.09, p.z), s = r * 0.9, r = randf() * TAU, t = 2.0, c = Color(0.09, 0.07, 0.07)})
	if so_ver: return
	var ab := abates
	for e: Zumbi in Z.duplicate(): var x: float = e.p.distance_to(p - Vector3(0, e.d.h * 0.4, 0)) - e.d.r; if x < r and not e.morto and exposto(p, e.p, e.d.h * e.s): fere(e, d * (1 - maxf(0, x) / r * 0.6), false, el, e.p + Vector3(0, e.d.h * 0.7, 0))
	Con.recorde("combo", abates - ab)
	if em_mim > 0 and q < r * 0.9 and absf(P.y + 0.8 - p.y) < 2.5 and exposto(p, P, 1.6): apanha(em_mim * (1 - q / r * 0.5))
# ---------- inimigos
func entrada(minimo := 6.5) -> Array:
	var l := []; var areas := vizinhas(zona); var quem := P
	if rede.ativo and not rede.mirando:
		for z in vizinhas(rede.r_zona): if not z in areas: areas.append(z)
		if randf() < 0.5: quem = rede.R
	for z in areas:
		for b in D.t.ENTR[z]: var d := Vector2(b[3] - quem.x, b[4] - quem.z).length(); if d > minimo: l.append([d, b])
	l.sort_custom(func(a, b): return a[0] < b[0]); return l.slice(0, 7).pick_random()[1] if l.size() else D.t.ENTR[zona][0]
func entra(e: Zumbi, b: Array) -> void: e.ent = b; e.ent_t = 0; e.ent_T = {cerca = 1.7, janela = 1.25, bueiro = 1.15, queda = 0.85, cova = 1.15}[b[0]]; e.pf = false; e.p = Vector3(b[1], -3, b[2])
func nasce_zumbi(k: String, p = null) -> Zumbi:
	if rede.convidado: # quem cria zumbi é o anfitrião
		rede.manda({t = "nz", k = k}); var z := Zumbi.new(); z.k = k; z.d = D.t.ED[k].duplicate(); return z
	var e := Zumbi.new(); e.k = k; e.d = D.t.ED[k].duplicate(); var ps: Array = D.t.PKS.get(k, []); 
	if ps.size(): e.pele = ps.pick_random()
	if e.pele != "": var pl: Dictionary = D.t.PELE[e.pele]; for q in ["hp", "spd", "dmg", "cash"]: e.d[q] *= pl.get(q, 1.0)
	e.hp = e.d.hp * 1.1 * pow(1.10, onda - 1); e.s = randf_range(0.94, 1.07); e.spd = e.d.spd * minf(1.45, 1 + onda * 0.02) * randf_range(0.9, 1.1); e.lado = [-1.0, 1.0].pick_random(); e.cd = randf_range(0.6, 1.8); e.t = randf() * 9; e.wk = randf() * 6
	if ev(14) and k != "banca": e.s *= 1.3; e.hp *= 1.8; e.d.cash *= 2.5
	if N.ST.has(k): N.nasce(self, e)
	if k == "banca": e.hp = e.d.hp * 1.5 * pow(1.8, onda / 5.0 - 1); e.chefe = "bruto" if (onda / 5) % 2 else "cobra"; chefe = e; Som.toca("chefe", 1)
	e.hpm = e.hp; entra(e, entrada() if p == null else ["queda", p.x, p.z, p.x, p.z, maxf(2.4, p.y + 0.6)]); Z.append(e); return e
func ent_passo(e: Zumbi, dt: float) -> void:
	e.ent_t += dt; var q := minf(1, e.ent_t / e.ent_T); var k: String = e.ent[0]; var a := Vector2(e.ent[1], e.ent[2]); var b := Vector2(e.ent[3], e.ent[4]); var ty := fis.chao(b.x, b.y, 0.2, e.ent[5] if e.ent.size() > 5 else 2.4, 0)
	if k == "cerca" or k == "janela":
		var i := 0.5 if k == "cerca" else 0.28; var y0 := 3.3 if k == "cerca" else 3.2; e.ar = q > i
		if q < i: e.p = Vector3(a.x, (-0.6 + q / i * 3.9) if k == "cerca" else y0, a.y)
		else: var c := (q - i) / (1 - i); var g := a.lerp(b, c); e.p = Vector3(g.x, lerpf(y0, ty, c * c) + sin(c * PI) * 1.1, g.y)
	elif k == "queda": e.ar = true; e.p = Vector3(b.x, ty + 11 * (1 - q * q), b.y)
	else:
		e.ar = q > 0.3; e.p = Vector3(b.x, -2.3 if q < 0.3 else -2.3 * (1 - minf(1, (q - 0.3) / 0.25)) + sin(clampf((q - 0.3) / 0.7, 0, 1) * PI) * 1.5, b.y); if not e.pf and q > 0.28: e.pf = true; anim("fumaca_g", Vector3(b.x, 0.5, b.y), 2.6, 0.8, Color(0.75, 0.5, 0.32)); anim("p_onda", Vector3(b.x, 0.12, b.y), 2.4, 0.4, VERDE, 0.5, 0, 0, true); cacos(Vector3(b.x, 0.3, b.y), 7, ["mad2", "preto"])
	if q >= 1: e.ent = null; e.p = Vector3(b.x, ty, b.y); e.pousa = 1; fumaca(e.p + Vector3(0, 0.15, 0), 12 if e.k == "banca" else 4, D.c("areia"), 3.0 if e.k == "banca" else 1.2); if e.k == "banca": treme = 0.9; racha = 0.8; choca(e.p, 1.6); Som.toca("boom", 1); anim("p_onda", e.p + Vector3(0, 0.1, 0), 12, 0.6, D.c("laranja"), 0.5, 0, 0, true)
func ve(e: Zumbi) -> bool: var o: Vector3 = e.p + Vector3(0, e.d.h * 0.7, 0); var d := P + Vector3(0, 1.3, 0) - o; var l := d.length(); return fis.raio(o, d / l, l)[0] >= l - 0.1
func passo_zumbis(dt: float) -> void:
	for e: Zumbi in Z.duplicate():
		if e.morto: continue
		if rede.ativo and rede.escolhe(e): rede.troca_para_parceiro(); passo_zumbi(e, dt); rede.volta_para_mim()
		else: passo_zumbi(e, dt)
	Z = Z.filter(func(e): return not e.morto)
func passo_zumbi(e: Zumbi, dt: float) -> void:
	if true:
		e.t += dt; e.choq = maxf(0, e.choq - dt); e.fl = maxf(0, e.fl - dt * 9); e.fln *= exp(-dt * 9); e.pousa = maxf(0, e.pousa - dt * 4.5)
		if e.ent != null: ent_passo(e, dt); return
		var dx := P.x - e.p.x; var dz := P.z - e.p.z; var dist := sqrt(dx * dx + dz * dz); var gr := e.k == "banca"; e.longe -= dt
		if e.longe < 0 and D.zona(e.p.x, e.p.z) < 0: entra(e, entrada()); return
		if e.longe < 0: e.longe = 1.2; if dist > (34.0 if gr else 24.0) and fis.dist[fis.no_de(e.p.x, e.p.z, e.p.y)] > 34 and not ve(e): entra(e, entrada()); return
		e.st -= dt; e.cd -= dt; e.acido -= dt
		if e.fogo > 0: e.fogo -= dt; e.fogo_t += dt; if e.fogo_t > 0.4: e.fogo_t = 0; sem_volta = e.fogo_fora; rede.autor = e.fogo_autor and rede.ativo; fere(e, e.fogo_d, false, "", e.p + Vector3(0, e.d.h * 0.8, 0)); sem_volta = false; rede.autor = false; fx.append({k = "p", p = e.p + Vector3(randf_range(-0.3, 0.3), 1, 0), v = Vector3(0, 2, 0), s = 0.5, c = D.c("laranja"), t = 0.0, l = 0.4, r = 0.0}); if e.morto: return
		var quer := Vector2.ZERO; var rumo := Vector2(dx, dz) / maxf(dist, 0.01); var spd := e.spd * (0.7 if e.acido > 0 else 1.0) * (1.35 if ev(4) else 1.0); var M := (PANCADA_M if e.perto else 0.7) if gr else 0.6 if e.k == "caca" else 0.5 if e.k == "bola8" else 0.45
		if e.ent == null and D.zona(e.p.x, e.p.z) < 0: # ficou preso fora do mapa: volta por uma entrada
			e.fora_t += dt
			if e.fora_t > 4: var b := entrada(zona); e.p = Vector3(b[3], 0, b[4]); e.fora_t = 0
		else: e.fora_t = 0
		if e.novo != "":
			if e.atk > 0: e.atk = maxf(0, e.atk - dt)
			quer = N.pensa(self, e, dt, dist, rumo, spd)
			if e.morto: return
		elif e.atk > 0:
			var a := e.atk; e.atk -= dt; if a > M * 0.35 and e.atk <= M * 0.35: golpe(e, dist); if e.morto: return
			if (e.k == "dado" or e.k == "ficha") and dist > 1.1: quer = rumo * spd * 0.5
		elif e.st <= 0:
			if e.k == "carta" or gr: e.ve_t -= dt; if e.ve_t < 0: e.ve_t = 0.3; e.ve = ve(e)
			var tiro := e.k == "carta" and e.ve and dist < 16
			if tiro: quer = rumo * spd * (-0.8 if dist < 6 else 0.8 if dist > 11 else 0.0) + Vector2(rumo.y, -rumo.x) * e.lado * spd * 0.55
			else: var n := Vector2.ZERO if dist < 1.8 and absf(P.y - e.p.y) < 1 else fis.nav_dir(e.p.x, e.p.z, e.p.y); quer = (n if n != Vector2.ZERO else rumo if dist > 1 else Vector2.ZERO) * spd
			if e.cd <= 0 and (tiro or (dist < e.d.rg * (1.0 if gr else e.s) and absf(P.y - e.p.y) < 2) or (gr and e.ve and dist < 26)): e.perto = dist < e.d.rg; e.atk = (PANCADA_M if e.perto else 0.7) if gr else M; e.cd = randf_range(1.6, 2.6) if gr or e.k == "carta" else randf_range(0.9, 1.4)
		if e.desvia > 0: e.desvia -= dt; quer = quer.rotated(1.3 * e.lado)
		e.v = e.v.lerp(quer, 1 - exp(-dt * (1.4 if ev(9) else 7.0))); e.p.x += e.v.x * dt; e.p.z += e.v.y * dt
		for q: Zumbi in Z:
			if q != e and not q.morto and q.ent == null: var ax := e.p.x - q.p.x; var az := e.p.z - q.p.z; var m: float = (e.d.r + q.d.r) * 0.95; var d2 := ax * ax + az * az; if d2 < m * m and d2 > 1e-5: var l := sqrt(d2); var k: float = (m - l) * 0.5 * (q.d.r / (e.d.r + q.d.r)); e.p.x += ax / l * k; e.p.z += az / l * k
		var pm: float = e.d.r + (0.9 if gr else 0.82); if dist < pm and absf(P.y - e.p.y) < 1.5: e.p.x = P.x - rumo.x * pm; e.p.z = P.z - rumo.y * pm
		var livre := e.p; e.p = fis.empurra(e.p, minf(0.6, e.d.r), 1.35, 1.8)
		var andou := Vector2(e.p.x - livre.x, e.p.z - livre.z) + e.v * dt
		if dist > 2.0 and e.desvia <= 0 and quer != Vector2.ZERO and andou.length() < quer.length() * dt * 0.3: e.trava += dt
		else: e.trava = maxf(0, e.trava - dt * 2)
		if e.trava > 0.2: e.trava = 0; e.desvia = randf_range(0.4, 1.3); e.lado = -e.lado
		var f := fis.chao(e.p.x, e.p.z, 0.2, e.p.y, 1.35); if f > e.p.y + 0.55 and e.vy <= 0: e.vy = 6
		if ev(1) and e.p.y <= f + 0.01 and randf() < dt * 0.9: e.vy = 4.5
		e.vy -= (6 if ev(1) else 19) * dt; e.p.y += e.vy * dt; if e.p.y < f: e.p.y = e.p.y + dt * 6 if f - e.p.y > 0.5 else f; e.vy = maxf(0, e.vy)
func golpe(e: Zumbi, dist: float) -> void:
	e.pos = e.t + 0.22; var d: float = e.d.dmg * 1.56 * (1 + minf(1.4, onda * 0.045))
	if e.k == "bola8": rede.autor = rede.mirando; mata(e, false); rede.autor = false; apanha(d if dist < 2.6 else 0.0); return
	if e.k == "carta": joga(e, 13 + onda * 0.2, d, "carta", 0); Som.toca("carta", 0.7); if onda > 7: joga(e, 13, d, "carta", 0.16)
	if e.k == "carta": return
	if e.k == "banca" and not e.perto:
		if randf() < 0.65: for i in range(-2, 3): joga(e, 12, d * 0.5, "moeda", i * 0.13)
		else: for i in 2: nasce_zumbi("ficha", e.p + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)))
		return
	if e.k == "banca" or e.k == "caca":
		var r := PANCADA_R if e.k == "banca" else 3.0; if e.k != "banca": anim("p_onda", e.p + Vector3(0, 0.1, 0), r * 2.4, 0.4, D.c("laranja"), 0.6, 0, 0, true)
		choca(e.p, 0.6); for i in 4: anim("fumaca_g", e.p + Vector3(randf_range(-1, 1), 0.3, randf_range(-1, 1)), 1.6, 0.8, Color(0.7, 0.62, 0.52), 0, 0.6, randf() * TAU)
		treme = maxf(treme, 0.4); apanha(d if dist < r and P.y - e.p.y < 0.7 and (e.k == "banca" or ve(e)) else 0.0)
	elif dist < e.d.rg + 0.35 and absf(P.y - e.p.y) < 1.6 and ve(e): apanha(d)
func joga(e: Zumbi, v: float, d: float, k: String, a: float) -> void: var o: Vector3 = e.p + Vector3(0, e.d.h * 0.65 * e.s, 0); var r := (P + Vector3(0, 1.15, 0) - o).normalized().rotated(Vector3.UP, a); tiros.append({k = k, p = o + r * 0.8, v = r * v, g = 0.0, t = 0.0, d = d, foe = true})
func passo_tiros(dt: float) -> void:
	for p in tiros:
		p.t += dt; p.v.y -= p.g * dt; var sp: float = p.v.length(); var d: Vector3 = p.v / sp; var h := fis.raio(p.p, d, sp * dt + 0.15); var bateu: bool = h[1] != null and h[0] < sp * dt + 0.1
		if p.k == "n": N.passo_tiro(self, p, dt, bateu); continue
		if p.foe:
			p.p += p.v * dt; if Vector2(p.p.x - P.x, p.p.z - P.z).length() < 0.5 and p.p.y > P.y and p.p.y < P.y + 1.8: p.t = 99; apanha(p.d)
			elif bateu or p.t > 5: p.t = 99
			continue
		if p.k == "granada": if raio_zumbi(p.p, d, sp * dt + 0.2, 0.1).size() or bateu or p.t > 4: p.t = 99; if not p.has("dele"): explode(p.p, p.r, p.d, 18, p.el); rede.estouro(p.p, p.r, p.el)
		if p.k == "granada": continue
		if p.k == "granada_mao":
			if bateu: p.v = p.v.bounce(h[1]) * 0.55
			p.pavio -= dt; if p.pavio <= 0: p.t = 99; if not p.has("dele"): explode(p.p + Vector3(0, 0.2, 0), p.r, p.d); rede.estouro(p.p + Vector3(0, 0.2, 0), p.r, "")
		if p.t < 50: p.p += p.v * dt; p.p.y = maxf(0.12, p.p.y)
	tiros = tiros.filter(func(p): return p.t < 50)
	for p in itens:
		p.t += dt; var q := Vector2(p.p.x - P.x, p.p.z - P.z).length()
		if p.k != "arma" and caido <= 0:
			if q < 3.2: p.p.x = lerpf(p.p.x, P.x, dt * 6); p.p.z = lerpf(p.p.z, P.z, dt * 6)
			if q < 1.1:
				p.t = 999; Som.toca("r_pistola", 0.5, 1.3); if p.k == "vida": hp = minf(hpm, hp + 50)
				else: var a := armas[ai]; a.res = mini(int(a.pente * RESERVA[a.tipo]), a.res + a.pente)
	itens = itens.filter(func(p): return p.t < (60 if p.k == "arma" else 30))
func passo_fx(dt: float) -> void:
	for f in fx:
		f.t += dt
		match f.k:
			"c": var e: Zumbi = f.e; e.q = f.t / f.l; e.p.x += e.em.x * dt; e.p.z += e.em.y * dt; e.em *= exp(-dt * 4); e.p = fis.empurra(e.p, 0.4, 1.35, 1.8); e.vy -= 20 * dt; e.p.y = maxf(fis.chao(e.p.x, e.p.z, 0.2, e.p.y, 0.4), e.p.y + e.vy * dt)
			"a": f.p.y += f.v * dt
			"p": f.p += f.v * dt; f.v.x *= 0.96; f.v.z *= 0.96
			"g": f.v.y -= 17 * dt; f.p += f.v * dt; f.r += f.w * dt; if f.p.y < f.s * 0.4 and f.v.y < 0: if f.tx == "gGos": f.t = f.l; if randf() < 0.3: mancha(f.p, f.s * randf_range(1.6, 2.6))
			"d", "h": f.v.y -= 17 * dt; f.p += f.v * dt; if f.p.y < f.s / 2: f.p.y = f.s / 2; f.v *= Vector3(0.6, -0.35, 0.6)
	for f in fx.duplicate(): if f.k == "m" and f.t >= f.l and not f.has("ja"): f.ja = 1; Som.toca("missil", 0.4, 1.5); sem_volta = true; so_ver = f.has("dele"); explode(f.b + Vector3(0, 0.5, 0), 3.4, 130 * pow(1.10, onda - 1), 0, "fogo"); sem_volta = false; so_ver = false
	fx = fx.filter(func(f): return f.t < f.l)
	for l in [manchas, marcas, numeros]: for m in l: m.t += dt
	manchas = manchas.filter(func(m): return m.t < 16); marcas = marcas.filter(func(m): return m.t < m.l); numeros = numeros.filter(func(n): return n.t < 0.75)
	clar = maxf(0, clar - dt * 11); racha = maxf(0, racha - dt * 3.4)
	for o in ondas_choque: o[1] += dt
	ondas_choque = ondas_choque.filter(func(o): return o[1] < 0.5)
# ---------- máquinas e portas: o que dá para fazer aqui agora
func perto(a, r := 2.4, y := 0.0) -> bool: return absf(P.y - y) < 3.0 and Vector2(P.x - a[0], P.z - a[1]).length() < r
func opcoes() -> Dictionary: # {id, t: texto, o: [[botão, preço, função]]}
	if caido > 0: return {}
	var bw := {}; var bd := 1.9
	for p in itens: if p.k == "arma": var q := Vector2(p.p.x - P.x, p.p.z - P.z).length(); if q < bd: bd = q; bw = p
	if bw: var a: Arma = bw.a; return {t = "%s, %s, dano/s %d (a sua: %d)" % [a.nome, D.t.RAR[a.rar], dps(a), dps(armas[ai])], o = [["Pegar" if armas.size() < 2 else "Trocar", 0, func(): itens.erase(bw); pega_arma(a, bw.p)]]}
	if bateria == 0 and perto([bat_p.x, bat_p.y], 1.9): return {t = "", o = [["Pegar a bateria", 0, func(): bateria = 1; rede.manda({t = "bt"}); Som.toca("faisca", 0.7); hud.aviso("Bateria", "Leve ao gerador, no Ferro-velho")]]}
	if not energia and perto([D.GERADOR.Q.x * D.E, D.GERADOR.Q.y * D.E], 2.7): return {t = "", o = [["Ligar a energia", 0, func(): liga(); rede.manda({t = "lg"})]]} if bateria else {t = "Gerador: falta a bateria", o = []}
	var px: Array = D.t.PAPX
	if perto([px[0], px[1] + 1.2], 2.5):
		if not energia: return {t = "Turbinadora: sem energia", o = []}
		if turb.st: return {}
		var a := armas[ai]; if a.pap > 2: return {t = "%s está no máximo" % a.nome, o = []}
		var c := int(D.t.PAPP[a.pap]); return {t = "%s: dano ×%s, pente maior" % [a.nome, str(snappedf(TURB[a.pap + 1] / TURB[a.pap], 0.1)).replace(".", ",").trim_suffix(",0")], o = [["Turbinar", c, func(): if paga(c): turb = {st = true, t = 0.0, a = a}; swap = 2.7; rel = 0; Som.toca("carga", 0.9); rede.maq("turb", "Turbinando " + a.nome, {a = rede.arma_lista(a)})]]}
	for d in portas:
		if not d.open and perto(d.g, 2.9, d.g[5] if d.g.size() > 5 else 0.0):
			if d.has("en") and not energia: return {t = "Porta elétrica: sem energia", o = []}
			return {t = "", o = [[d.n, int(d.c), func(): if paga(int(d.c)): abre(d); rede.manda({t = "pt", i = portas.find(d)})]]}
	var bx: Array = D.t.BOXSPOT[caixa.spot]
	if caixa.st != "fuga" and perto(bx, 3.0, bx[4] if bx.size() > 4 else 0.0):
		if caixa.st == "fechada": return {lado = 96, t = "Máquina de armas: sai uma qualquer", o = [["Abrir", 950, func(): if paga(950): caixa.st = "girando"; caixa.t = 0.0; caixa.usos += 1; caixa.a = nova_arma(sorteia_rar(1 + onda * 0.35 + (5.0 if ev(6) else 0.0))); caixa.mostra = caixa.a; caixa.dele = false; Som.toca("porta", 0.6, 1.4); rede.maq("caixa", "Abriu a máquina de armas", {a = rede.arma_lista(caixa.a)})]]}
		if caixa.get("dele"): return {lado = 96, t = "%s do parceiro" % caixa.a.nome if caixa.st == "pronta" else "O parceiro está girando", o = []}
		if caixa.st == "pronta": return {sobe = 34, lado = 96, t = "%s, %s, dano/s %d (a sua: %d)" % [caixa.a.nome, D.t.RAR[caixa.a.rar], dps(caixa.a), dps(armas[ai])], o = [["Pegar", 0, func(): pega_arma(caixa.a); caixa.st = "fechada"; rede.maq("pegou", "Pegou: " + caixa.a.nome)]]}
		return {}
	for m in D.t.MUNI: if perto(m, 2.2): return {t = "", o = [["Encher munição", 400, func(): if paga(400): enche(); rede.maq("usa", "Encheu a munição"); Som.toca("r_fuzil", 0.8)]]}
	if perto(D.t.TELE, 2.2): return {t = "Teleporte: sem energia", o = []} if not energia else {t = "Teleporte recarregando", o = []} if tele_cd > 0 else {t = "Leva você para o Pátio", o = [["Teleportar", 0, func(): tele_cd = 40; rede.maq("tele", "Teleportou", {p = [P.x, P.y, P.z]}); clar = 2.4; clar_c = Color(0.37, 0.9, 0.96); Som.toca("teleporte", 1); anim("p_onda", P + Vector3.UP, 5, 0.5, CIA, 0.7); P = Vector3(0, 0, 19 * D.E); yaw = 0; protegido = 2.0; racha = 1; choca(P + Vector3(0, 1, -4), 1.6); anim("p_estouro", P + Vector3(0, 1, -3), 4, 0.5, CIA, 0.7)]]}
	if perto([-13.1 * D.E, 13 * D.E]):
		if niq.st: return {}
		return {t = "Três iguais pagam. Caveiras cobram.", o = [["Girar", 200, func(): if paga(200): gira_niquel()]]}
	if perto([-12.9 * D.E, -9 * D.E], 2.8):
		if rol.st: return {}
		var ap := clampi(roundi(grana * 0.25 / 50) * 50, 100, 2500); var pe := func(q: int): if paga(ap): rol = {st = 1, t = 0.0, b = ap, q = q, n = randi() % 15, a = rol.a, de = fmod(rol.a, TAU), ate = 0.0}; rol.ate = TAU * 5 + rol.n * TAU / 15 + randf_range(-0.12, 0.12); rede.maq("rol", "Apostou $%d na roleta" % ap, {b = ap, cor = q, n = rol.n, de = rol.de, ate = rol.ate})
		return {t = "Vermelho e preto pagam 2×, verde paga 14×", o = [["Vermelho", ap, pe.bind(1), Color("#ff6a4a")], ["Preto", ap, pe.bind(2), Color("#cbbfd6")], ["Verde", ap, pe.bind(0), Color("#5fe08f")]]}
	if perto([0 * D.E, -22.4 * D.E], 2.8):
		if roda.st or espera <= 0: return {}
		return {t = "Sorteia o evento da próxima onda" if evento < 0 else "Próxima onda: %s" % EV[evento][0], o = [["Girar de novo", 500, func(): if paga(500): gira_evento()]]}
	if perto([33 * D.E, 1.6 * D.E], 2.8):
		if dobro.st: return {}
		var ad := armas[ai]; var pd := 1500 + ad.lvl * 1500; return {t = "%s%s: 65%% de subir o dano em 60%%, 35%% de cair um nível" % [ad.nome, " +%d" % ad.lvl if ad.lvl else ""], o = [["Dobro ou nada", pd, func(): if paga(pd): dobro = {st = 1, t = 0.0, a = ad, ok = randf() < 0.65}; rede.maq("dobro", "Foi no dobro ou nada", {ok = dobro.ok}); Som.toca("dado_rola", 1)]]}
	if portas[0].open and perto([3.35 * D.E, 1.9 * D.E], 1.9):
		if not energia: return {t = "Armadilha elétrica: sem energia", o = []}
		if trap.t > 0 or trap.cd > 0: return {t = "Ligada" if trap.t > 0 else "Recarregando", o = []}
		return {t = "Frita quem passar pela porta por 18 segundos", o = [["Ligar armadilha", 800, func(): if paga(800): trap = {t = 18.0, cd = 0.0, k = 0.0}; rede.maq("trap", "Ligou a armadilha"); Som.toca("choque", 1); racha = 0.5]]}
	if perto(D.t.TORRE, 2.5):
		if not energia: return {t = "Torre de tiro: sem energia", o = []}
		if torre.t > 0 or torre.cd > 0: return {t = "Atirando" if torre.t > 0 else "Esfriando", o = []}
		return {t = "Atira sozinha por 40 segundos", o = [["Ligar a torre", 1500, func(): if paga(1500): torre.t = 40.0; torre.k = 0.0; torre.dele = false; rede.maq("torre", "Ligou a torre"); Som.toca("carga", 0.9)]]}
	if perto(D.t.RADIO, 2.6):
		if not energia: return {t = "Rádio: sem energia", o = []}
		if missil.cd > 0: return {t = "Mísseis recarregando", o = []}
		return {t = "Bombardeia todos os zumbis vivos", o = [["Chamar mísseis", 2000, func(): if paga(2000): missil = {n = 14, k = 1.2, cd = 90.0}; rede.maq("radio", "Chamou os mísseis"); Som.toca("missil", 1); hud.aviso("Mísseis a caminho", "", Color("#ff6a4a"), 1.6)]]}
	if perto([D.t.ALTAR[0], D.t.ALTAR[1] - 0.6], 3):
		if apostado > 0: return {t = "Altar: uma aposta por onda", o = []}
		var ca := 40 + altar * 5; if hp <= ca + 5: return {t = "Altar: você precisa de mais de %d de vida" % (ca + 5), o = []}
		return {t = "Paga com sangue. Pode vir dinheiro, arma rara, vantagem ou zumbi", o = [["Apostar %d de vida" % ca, 0, func(): aposta(ca)]]}
	for i in 4:
		if not vant[i] and perto(D.t.PPOS[i], 2): var k: Array = D.t.PKN[i]; return {t = "%s: sem energia" % k[0], o = []} if i and not energia else {t = k[1], o = [[k[0], int(k[2]), func(): if paga(int(k[2])): vant[i] = 1; rede.maq("usa", "Comprou " + k[0]); uso = {n = "mao_refri", t = 0.0, v = 0.625, solta = 2.0}; hud.aviso(k[0], k[1]); Som.toca("liga", 0.6, 1.3); if i == 0: hpm += 70; hp = hpm]]}
	if VIDA_EXTRA and not volta_extra and perto(D.vida, 2): return {t = "Vida extra: sem energia", o = []} if not energia else {t = "Uma volta a mais quando cair", o = [["Vida extra", VOLTA_PRECO, func(): if paga(VOLTA_PRECO): volta_extra = 1; rede.maq("usa", "Comprou uma vida extra"); uso = {n = "mao_refri", t = 0.0, v = 0.625, solta = 2.0}; hud.aviso("Vida extra", "Uma volta a mais"); Som.toca("liga", 0.6, 1.3)]]}
	if espera > 1.5 and onda > 0 and not roda.st: return {t = "", o = [["Chamar a onda", 0, chama_onda]]}
	return {}
func liga() -> void:
	_liga()
	if estado == "jogo" and vistas.has(6): cena.comeca(self) # já viu o laboratório escuro: mostra ele ligando
func _liga() -> void: energia = true; bateria = 2; Con.soma("energia"); Som.toca("liga", 1); mundo(); clar = 2.2; clar_c = Color(0.5, 0.9, 1); treme = 0.5; racha = 1; choca(Vector3(32.6 * D.E, 1.6, 4.55 * D.E), 1.5); anim("p_estouro", Vector3(32.4 * D.E, 1.8, 4.75 * D.E), 5, 0.6, CIA, 0.7); for i in 9: fx.append({k = "z", a = Vector3(33.4 * D.E, randf_range(0.6, 3), 4.55 * D.E), b = Vector3(randf_range(29, 33) * D.E, randf_range(0.2, 5), randf_range(2, 8) * D.E), c = CIA, w = 0.06, t = 0.0, l = randf_range(0.3, 0.9)}); hud.aviso("Energia ligada", "Máquinas e Turbinadora funcionando")
func abre(d: Dictionary) -> void: d.open = true; Som.toca("porta", 1); var p := Vector3(d.g[0], 1.3 + (d.g[5] if d.g.size() > 5 else 0.0), d.g[1]); fumaca(p, 12, D.c("areia"), 2.4); cacos(p, 18, ["madeira", "mad2"]); mundo(); var o := int(d.z[1]) if int(d.z[0]) == zona else int(d.z[0]); hud.aviso(D.t.ZN8[o], "Aberto")
func gira_niquel() -> void:
	var r := randf(); var k := []
	if r < 0.24: var q: int = [0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5].pick_random(); k = [q, q, q]
	elif r < 0.52: var q := randi() % 6; var o := (q + 1 + randi() % 5) % 6; k = [[q, q, o], [q, o, q], [o, q, q]].pick_random()
	else: var l := [0, 1, 2, 3, 4, 5]; l.shuffle(); k = l.slice(0, 3)
	niq = {st = 1, t = 0.0, a = niq.a, de = niq.a.duplicate(), k = k, ok = 0}; rede.maq("niq", "Girando o caça-níquel", {k = k})
func premia_niquel() -> void:
	var k: Array = niq.k; var p := Vector3(-12.3, 1.6, 13)
	if niq.get("dele"): rede.viu_niquel(k, p); return
	if k[0] == k[1] and k[1] == k[2]:
		if k[0] != 4: Som.toca("moedas", 1); Som.toca("liga", 0.5, 1.6); anim("p_estouro", p, 3, 0.5, D.c("ouro"), 0.6); for i in 30: fx.append({k = "d", p = p, v = Vector3(randf_range(1, 5), randf_range(3, 8), randf_range(-3, 3)), s = 0.14, c = D.c("ouro"), t = 0.0, l = 1.5, r = randf() * TAU})
		match k[0]:
			0: Con.soma("jackpot"); ganha(3000, true); hud.aviso("Jackpot", "+$3000", Color("#ffc21f"), 3.4)
			1: ganha(900, true); hud.aviso("Moedas", "+$900", Color("#ffc21f"))
			2: hpm += 20; hp = hpm; hud.aviso("Corações", "+20 de vida máxima")
			3: enche(); hud.aviso("Balas", "Munição cheia")
			5: turbo = 25; hud.aviso("Turbo", "Cadência maior por 25 segundos", CIA)
			4: Som.toca("chefe", 0.7); hud.aviso("Caveiras", "Chamou mais zumbis", Color("#ff6a4a")); for i in 3: nasce_zumbi("ficha" if i else "caca" if onda > 2 else "dado", Vector3(-8 + i * 1.5, 0, 12 + i * 1.6))
	elif k[0] == k[1] or k[1] == k[2] or k[0] == k[2]: ganha(200, true); Som.toca("moeda", 0.8); hud.aviso("Um par", "+$200", Color("#ffc21f"), 1.6)
	else: hud.aviso("Nada", "", Color("#fff3d6"), 1)
func premia_roleta() -> void:
	var n: int = rol.n; var q := 0 if n == 0 else 1 if n % 2 else 2; var nm: String = ["Verde", "Vermelho", "Preto"][q]
	if rol.get("dele"): hud.avisos.fez("Ganhou $%d na roleta" % (rol.b * (2 if q else 14)) if q == rol.q else "Perdeu $%d na roleta" % rol.b, hud.avisos.OURO if q == rol.q else hud.avisos.VERM)
	elif q == rol.q: Con.soma("verde", 0 if q else 1); var v: int = rol.b * (2 if q else 14); ganha(v, true); Som.toca("moedas", 1); hud.aviso("%s %d" % [nm, n], "+$%d" % v, Color("#ffc21f")); anim("p_estouro", Vector3(-12.9, 2.9, -9), 4, 0.5, D.c("ouro"), 0.6)
	else: hud.aviso("%s %d" % [nm, n], "Perdeu $%d" % rol.b, Color("#ff6a4a"), 1.8)
func sorteia_evento(n := -1) -> void: var q := n if n >= 0 else ONDAS.ADAPTAR if onda >= 2 and randf() < 0.15 else randi() % ONDAS.ADAPTAR; sorteio = {t = 0.0, r = q, k = 0.0, i = 0}; roda = {st = 1, t = 0.0, a = roda.a, de = fmod(roda.a, TAU), ate = TAU * 4 + (q % 8) * TAU / 8 + randf_range(-0.25, 0.25)}; rede.maq("roda", "", {de = roda.de, ate = roda.ate})
func chama_onda() -> void:
	if rede.convidado: rede.manda({t = "vem"})
	else: espera = 0.01
func gira_evento() -> void:
	if rede.convidado: rede.manda({t = "ev"})
	else: sorteia_evento()
func aposta(c: int) -> void:
	rede.maq("altar", "Apostou sangue no altar"); hp -= c; apostado = c; aposta_onda = onda if espera <= 0 else onda + 1; ferido = 0; dor = 0.7; racha = 1; altar += 1; Con.soma("altar"); var p := Vector3(D.t.ALTAR[0], 1.7, D.t.ALTAR[1] - 0.2); Som.toca("g1", 1, 0.5); anim("sangue", p, 4.5, 1.1, Color(2.2, 1.2, 1.4), 0.2); anim("p_anomalia", p + Vector3(0, 0.4, 0), 3.4, 0.7, Color(0.9, 0.25, 0.45), 0.6); choca(p, 1.2); fx.append({k = "l", p = p, r = 11.0, c = Color(1, 0.2, 0.4), f = 1.6, t = 0.0, l = 1.0}); var r := randf(); var falta := range(4).filter(func(i): return not vant[i])
	if r < 0.35: var v := 1000 + onda * 120; ganha(v, true); Som.toca("moedas", 1); hud.aviso("O altar paga", "+$%d" % v, Color("#ffc21f"))
	elif r < 0.53: var a := nova_arma(4 if randf() < 0.35 else 3); larga(Vector3(p.x + randf_range(-1, 1), 0, p.z - 1.4), a); hud.aviso("O altar entrega", a.nome, Color("#d58cff")); itens[-1].visto = true
	elif r < 0.63 and falta.size(): var i: int = falta.pick_random(); vant[i] = 1; hud.aviso(D.t.PKN[i][0], D.t.PKN[i][1]); hpm += 70 if i == 0 else 0
	else: Som.toca("chefe", 1); hud.aviso("O altar cobra", "Acordou os mortos", Color("#ff6a4a")); for i in 4: entra(nasce_zumbi("dado" if i else "caca"), D.t.ENTR[4][i])
func passo_apostas(dt: float) -> void:
	turbo = maxf(0, turbo - dt); tique -= 1
	if niq.st:
		niq.t += dt
		for i in 3:
			var t1 := 1 + i * 0.6; var ate: float = -(niq.k[i] + 0.5) * TAU / 6 - TAU * (4 + i * 2); var p := minf(1, niq.t / t1); var de: float = fmod(niq.de[i], TAU); niq.a[i] = de + (ate - de) * (1 - pow(1 - p, 2.4)); if p >= 1 and niq.ok == i: niq.ok += 1; Som.toca("dado_cai", 0.7)
		if niq.ok < 3 and randf() < dt * 14: Som.toca("gira", 0.5)
		if niq.t > 2.6: niq.st = 0; premia_niquel()
	for q in [rol, roda]:
		if not q.st: continue
		var fat := TAU / (15 if q == rol else 8); q.t += dt; var p := minf(1, q.t / (3.6 if q == rol else 3.0)); var o: float = q.a; q.a = q.de + (q.ate - q.de) * (1 - pow(1 - p, 3)); if floori(o / fat) != floori(q.a / fat) and tique < 0: tique = 2; Som.toca("gira", 0.7)
		if p >= 1: q.st = 0; if q == rol: premia_roleta()
	if sorteio and not rede.convidado:
		sorteio.t += dt; sorteio.k -= dt
		if sorteio.t < 2.9:
			if sorteio.k <= 0: sorteio.i = (sorteio.i + 1) % EV.size(); sorteio.k = 0.05 + sorteio.t * 0.09
		else: evento = sorteio.r; sorteio = {}; hud.aviso(EV[evento][0], EV[evento][1], Color("#ffc21f"), 3); Som.toca("liga", 0.5, 1.5)
	if dobro.st:
		dobro.t += dt
		if dobro.t > 2:
			dobro.st = 0; var a = dobro.a; var p := Vector3(32.6 * D.E, 2.4, 1.6 * D.E); Som.toca("dado_cai", 1)
			if dobro.get("dele"): hud.avisos.fez("Dobrou a arma" if dobro.ok else "Perdeu no dobro", hud.avisos.OURO if dobro.ok else hud.avisos.VERM); anim("p_estouro" if dobro.ok else "fumaca_g", p, 3, 0.6, D.c("ouro") if dobro.ok else Color.WHITE)
			elif dobro.ok: a.lvl += 1; hud.aviso("%s +%d" % [a.nome, a.lvl], "Dano subiu 60%", Color("#ffc21f")); Som.toca("moedas", 1); anim("p_estouro", p, 4, 0.5, D.c("ouro"), 0.6)
			else: a.lvl = maxi(0, a.lvl - 1); hud.aviso("Nada", "Caiu para +%d" % a.lvl if a.lvl else "Mais sorte na próxima", Color("#ff6a4a")); anim("fumaca_g", p, 2, 0.9)
	if trap.t > 0:
		trap.t -= dt; trap.k -= dt
		if trap.k <= 0:
			trap.k = 0.22; if Vector2(P.x, P.z).length() < 12 and randf() < 0.4: Som.toca("faisca", 0.5)
			if not trap.get("dele"): for e: Zumbi in Z.duplicate(): if absf(e.p.x) < 2.6 * D.E and absf(e.p.z - 0.1 * D.E) < 1.3 * D.E and e.ent == null and not e.morto: sem_volta = true; fere(e, e.hpm * (0.012 if e.k == "banca" else 0.4), false, "choque", e.p + Vector3(0, e.d.h * 0.7, 0)); sem_volta = false; Con.soma("frito", 1 if e.morto else 0); Som.toca("choque", 0.8); anim("p_raio", e.p + Vector3.UP, 1.8, 0.25, CIA, 0.4)
		if trap.t <= 0: trap.cd = 25.0
	else: trap.cd = maxf(0, trap.cd - dt)
	if torre.t > 0:
		torre.t -= dt; torre.k -= dt; torre.rc = maxf(0, torre.rc - dt * 9); var o := Vector3(D.t.TORRE[0], 1.45, D.t.TORRE[1]); var b: Zumbi = null; var bd := 17.0
		for e: Zumbi in Z:
			if e.ent != null or e.morto or e.p.distance_to(o) > bd: continue
			var d := e.p + Vector3(0, e.d.h * 0.6, 0) - o; var l := d.length(); d /= l; if fis.raio(o + Vector3(d.x, 0, d.z) * 1.1, d, l)[0] >= l - 1.6: bd = e.p.distance_to(o); b = e
		if b:
			var q := wrapf(atan2(b.p.x - o.x, b.p.z - o.z) - torre.yaw, -PI, PI); torre.yaw += q * minf(1, dt * 12)
			if torre.k <= 0 and absf(q) < 0.3: torre.k = 0.13; torre.rc = 1.0; var bo: Vector3 = o + Vector3(sin(torre.yaw), 0, cos(torre.yaw)) * 1.1; var al: Vector3 = b.p + Vector3(0, b.d.h * 0.6, 0); fx.append({k = "b", a = bo, b = al, c = D.c("ouro"), w = 0.04, t = 0.0, l = 0.06}); anim("cano", bo, 0.9, 0.06, Color.WHITE, 0.5, 0, randf() * TAU); fx.append({k = "l", p = bo, r = 6.0, c = Color(1, 0.7, 0.3), f = 2.0, t = 0.0, l = 0.07}); Som.toca("smg", 0.35); sem_volta = true; if not torre.get("dele"): fere(b, b.hpm * (0.006 if b.k == "banca" else 0.13), false, "", al); sem_volta = false
		else: torre.yaw += dt * 0.6
		if torre.t <= 0: torre.cd = 45.0
	else: torre.cd = maxf(0, torre.cd - dt)
	missil.cd = maxf(0, missil.cd - dt)
	if missil.n > 0:
		missil.k -= dt
		if missil.k < 0:
			missil.k = 0.24; missil.n -= 1; var l := Z.filter(func(e): return e.ent == null and not e.morto); var p: Vector3 = l.pick_random().p if l.size() else P + Vector3(randf_range(-14, 14), 0, randf_range(-14, 14)); if p.distance_to(P) > 3: fx.append({k = "m", a = p + Vector3(5, 24, -4), b = p, t = 0.0, l = 0.32}); rede.missil(p)
func passo_maquinas(dt: float) -> void:
	passo_apostas(dt)
	Con.recorde("vantagens", vant.count(1)); tele_cd = maxf(0, tele_cd - dt); if perto(D.t.FOGO, 3.2) and caido <= 0: hp = minf(hpm, hp + dt * 14)
	if turb.st:
		turb.t += dt; var px: Array = D.t.PAPX; if randf() < dt * 9: Som.toca("faisca", 0.5); for s in [-1.75, 1.75]: fx.append({k = "z", a = Vector3(px[0] + s, 3.2, px[1]), b = Vector3(px[0] + randf_range(-0.6, 0.6), 1.7, px[1] + 0.9), c = CIA if s < 0 else ROXO, w = 0.05, t = 0.0, l = 0.2})
		if turb.t > 2.6:
			turb.st = false; var a: Arma = turb.a; a.pap += 1; var dele: bool = turb.get("dele", false); if not dele: Con.soma("turbinadas"); Con.recorde("nivel", a.pap)
			a.nome = D.t.PAPN[a.tipo] + ["", "", " II", " III"][a.pap]; a.pente = roundi(a.pente * 1.35); if a.pap == 2 and a.el == "": a.el = ["choque", "fogo", "acido"].pick_random()
			a.bala = a.pente; a.res = int(a.pente * RESERVA[a.tipo]); racha = 1; var pq := Vector3(px[0], 1.8, px[1] + 0.9); choca(pq, 1.4); anim("p_estouro", pq, 5, 0.6, cor_arma(a), 0.7); anim("p_onda", pq, 7, 0.6, cor_arma(a), 0.7); fx.append({k = "l", p = pq, r = 12.0, c = cor_arma(a), f = 3.5, t = 0.0, l = 0.8}); Som.toca("choque", 1); if not dele: nome_t = 3; hud.aviso(a.nome, "Dano ×%s" % str(TURB[a.pap]).replace(".", ","))
	caixa.t += dt; caixa.tampa = lerpf(caixa.tampa, 0.0 if caixa.st == "fechada" else 1.0, 1 - exp(-dt * 9))
	if caixa.st == "girando":
		var n := int(18 * (1 - pow(1 - minf(1, caixa.t / 3.2), 2))); if n != caixa.k: caixa.k = n; Som.toca("r_pistola", 0.2, 1.8)
		var dele: bool = caixa.get("dele", false)
		if dele and not caixa.get("saiu", false) and caixa.t > 7: caixa.st = "fechada"
		elif caixa.t > 3.3 and (not dele or caixa.get("saiu", false)):
			var l := range(8).filter(func(i): return i != caixa.spot and i != 6 and (i == 0 or portas.any(func(d): return d.open and D.t.BOXSPOT[i][3] in d.z)))
			caixa.t = 0.0
			if not dele and caixa.usos > 3 and l.size() and randf() < 0.22: var novo: int = l.pick_random(); foge(novo); grana += 950; rede.maq("mudou", "A máquina mudou de lugar", {i = novo}); hud.aviso("Coringa", "A máquina mudou de lugar. Dinheiro devolvido")
			else: caixa.st = "pronta"; caixa.mostra = caixa.a; if not dele: rede.maq("saiu", "")
			if caixa.st == "pronta": Som.toca("liga", 0.5, 1.5); if caixa.a.rar > 2: var cp := Vector3(D.t.BOXSPOT[caixa.spot][0], 1.7, D.t.BOXSPOT[caixa.spot][1]); anim("p_onda", cp, 6, 0.6, D.cor(D.t.RC[caixa.a.rar]), 0.7); choca(cp, 1); Som.toca("moedas", 1)
	if caixa.st == "pronta" and caixa.t > 10: caixa.st = "fechada"
	if caixa.st == "fuga":
		maquina.fuga = caixa.t
		if caixa.t >= maquina._fuga.dura: maquina.encerra(self); caixa.spot = caixa.prox; caixa.st = "fechada"
func foge(novo: int) -> void: # coringa: a máquina passa mal, corre e entra no chão antes de ir para o ponto novo
	if caixa.st == "fuga": return
	caixa.st = "fuga"; caixa.t = 0.0; caixa.usos = 0; caixa.dele = false; caixa.prox = novo; maquina._fuga.prepara(self, maquina); maquina.fuga = 0.0
# ---------- quadro a quadro
func _js(c: String) -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval(c, true)

func aquece_passo() -> void:
	var todas := [0, 1, 2, 3, 4, 5, 6, 7]; var malhas := ResourceLoader.list_directory("res://assets/malhas"); var n := 8
	tela3d.modulate = Color.BLACK; amb.muda(0, todas, true); des.zona(0, todas); des.clima(0, 1.0)
	for q in [amb.chuva, amb.poeira, amb.brasas, amb.folhas, amb.vagalumes]: q.global_position = Vector3(0, 2, 5); q.visible = true; q.emitting = true
	des.cam.global_position = Vector3(0, 125, 5); des.cam.rotation = Vector3(-PI / 2, 0, 0)
	desenha(0.0)
	for i in malhas.size():
		if i % n <= aquece: des.poe(malhas[i].get_basename(), Desenho.trs(Vector3((i % 16) - 8, 1, (i / 16) - 4), Vector3.ZERO, Vector3.ONE * 0.2), Color.WHITE)
	for t in maos.TIPOS: maos.mostra(t, Transform3D(Basis.IDENTITY, Vector3(0, 120, 5)), 0.0, 0, 1.0, 0.3, Vector3.ONE, Vector3.ONE)
	for t in ["anel", "estrela", "brilho", "sombra"]: des.figura(Vector3(0, 3, 5), 3.0, t, Color.WHITE, 0.5)
	des.fecha(); hud.queue_redraw()
	aquece += 1
	_js("window.carga && carga(%f)" % (0.75 * aquece / (n + 1)))
	if aquece > n:
		aquece = -1; tela3d.modulate = Color.WHITE
		for q in [amb.chuva, amb.poeira, amb.brasas, amb.folhas, amb.vagalumes]: q.visible = false; q.emitting = false
		refaz_ambiente(); esquenta = 30

func _process(dt_real: float) -> void:
	if aquece >= 0: hud.arruma(); aquece_passo(); return
	if esquenta > 0:
		esquenta -= 1
		_js("window.carga && carga(%f)" % (1.0 - esquenta / 120.0))
		if esquenta == 0: _js("window.pronto && pronto()")
	var dt := minf(dt_real, 0.05); T += dt; hud.arruma(); rede.passo(dt)
	if estado == "jogo" or (estado == "pausa" and rede.ativo):
		if congela > 0: congela -= dt; if not rede.ativo: dt *= 0.1
		if not cena.ativa() or rede.ativo: passo(dt) # sozinho, o jogo para na cutscene
	elif estado == "menu":
		for z: Zumbi in Z: z.t += dt * 0.5; z.wk += dt * 4
	var tr := amb.passo(dt, dt_real); des.clima(-2 if ev(6) and zona < 3 else zona, minf(1, dt_real * 2.6)); camera()
	des.clarao = clar_c * (clar * 0.75) + Color(0.55, 0.65, 1.0) * tr; var m := tela3d.material as ShaderMaterial; m.set_shader_parameter("racha", racha); var od := []
	for q in ondas_choque:
		var c := des.cam; var v := Vector4()
		if not c.is_position_behind(q[0]): var u := c.unproject_position(q[0]) / Vector2(vp.size); var di := maxf(1.5, c.global_position.distance_to(q[0])); v = Vector4(u.x, u.y, q[1] * 9.0 * q[2] / di, (1 - q[1] / 0.5) * clampf(q[2] * 5 / di, 0, 1.6))
		od.append(v)
	while od.size() < 3: od.append(Vector4())
	m.set_shader_parameter("onda", od); m.set_shader_parameter("calor", clampf(1.5 - Vector2(P.x + 32 * D.E, P.z + 10.8 * D.E).length() / (9 * D.E), 0, 1) if energia and zona == 5 else 0.0); Som.musica("m_chefe" if chefe != null and estado == "jogo" else "m_onda" if estado == "jogo" and espera <= 0 else "m_calma", 0.42 if estado == "jogo" else 0.6)
	var escuro := estado != "menu" and onda > 0 and espera <= 0 and ONDAS.especial(onda) == "blecaute"; breu = lerpf(breu, 1.0 if escuro else 0.0, minf(1, dt_real * 3)); tela3d.material.set_shader_parameter("escuro", breu); des.breu_lab = lerpf(des.breu_lab, 1.0 if not energia and zona == 6 and estado != "menu" else 0.0, minf(1, dt_real * 3))
	if estado == "jogo": cena.passo(dt_real)
	desenha(dt); des.fecha(); hud.queue_redraw(); tela3d.material.set_shader_parameter("dor", 0.8 if caido > 0 else maxf(dor * 0.7, 0.5 if hp / hpm < 0.35 and estado == "jogo" else 0.0))
func comeca_onda() -> void:
	onda += 1; espera = 0; levou = false; rede.onda_nova(); var ch := onda % 5 == 0; faltam = roundi(minf(46, 5 + onda * 2.6) * (1.5 if ev(3) else 1.4 if ev(8) else 0.6 if ev(14) else 1.0)); nasce = 0.6; if rede.ativo: faltam = roundi(faltam * 1.5)
	var esp := ONDAS.especial(onda)
	if esp == "matilha": faltam = roundi(faltam * 1.2)
	elif esp == "pesados": faltam = roundi(faltam * 0.6)
	plano.monta(onda, faltam, evento)
	hud.aviso("O grandão chegou" if ch else ONDAS.ESPECIAL[esp][0] if esp != "" else "Onda %d" % onda, "Derrube todos"); Som.toca("porta", 0.4, 0.6) # o evento fica explicado no canto
	if plano.licao != "": hud.aviso("Eles se adaptaram", ONDAS.LICAO[plano.licao][0], Color("#ff6a4a"), 4)
	if ch: faltam = roundi(faltam * 0.6); var b := entrada(8); nasce_zumbi("banca", Vector3(b[3], 0, b[4]))
func nasce_do_plano() -> void:
	var ritmo := maxf(0.35, 1.45 - onda * 0.08)
	if not plano.fila.is_empty() and plano.fila[0] == "|": # respiro; no fim da onda ele encurta (o pico)
		plano.fila.pop_front(); nasce = (ritmo * 2.2 + 1.2) * (0.5 if faltam <= 7 else 1.0); return
	var k: String = plano.fila.pop_front() if not plano.fila.is_empty() else sorteia_zumbi()
	if ev(7) or ev(8): k = sorteia_zumbi() # o evento manda em quem vem
	var e := nasce_zumbi(k); faltam -= 1; nasce = ritmo * randf_range(0.3, 0.5)
	if plano.licao == "correndo": e.spd *= 1.2
func sorteia_zumbi() -> String:
	if ev(8) and randf() < 0.85: return "viralata"
	if ev(7) and randf() < 0.75: return "bola8"
	var l := [["ficha", 5.0], ["dado", 5.0], ["carta", 1.2 if onda > 1 else 0.0], ["bola8", 1.6 if onda > 2 else 0.0], ["caca", 0.5 + onda * 0.06 if onda > 3 else 0.0]] + N.sorteio(self); var tot := 0.0
	for i in l: tot += i[1]
	var r := randf() * tot
	for i in l:
		r -= i[1]
		if r < 0: return i[0]
	return "dado"
func passo(dt: float) -> void:
	protegido = maxf(0, protegido - (dt if espera <= 0 or onda > 0 else 0.0)); ferido += dt; gran = maxf(0, gran - dt); dor = maxf(0, dor - dt * 1.4); treme = maxf(0, treme - dt * 1.8); acerto = maxf(0, acerto - dt); acerto_k = maxf(0, acerto_k - dt); fogo_t = maxf(0, fogo_t - dt); nome_t -= dt
	# mira e ajuda
	var cam := des.cam.global_transform; var F := -cam.basis.z; var w := fis.raio(cam.origin, F, 70); var em := raio_zumbi(cam.origin, F, w[0], 0.08); na_mira = em.size() > 0; var lento := 0.6 if ajuda and na_mira else 1.0; var puxa := olhar.length()
	yaw -= olhar.x * lento; pitch = clampf(pitch - olhar.y * lento, -1.45, 1.45); sway = sway.lerp(Vector2(clampf(olhar.x * 4, -0.12, 0.12), clampf(olhar.y * 4, -0.12, 0.12)), 0.2); olhar = Vector2.ZERO
	if ajuda and caido <= 0:
		var forte := ajuda == 2; var bs := 0.3 if forte else 0.13; var b: Zumbi = null; var bq := 0.0; var bu := 0.0
		for e: Zumbi in Z:
			if e.ent != null and not e.ar: continue
			var dx := e.p.x - P.x; var dz := e.p.z - P.z; var q := sqrt(dx * dx + dz * dz); if q < 0.6 or q > (34.0 if forte else 24.0): continue
			var y := wrapf(atan2(-dx, -dz) - yaw, -PI, PI); var u: float = atan2(e.p.y + e.d.h * 0.62 * e.s - cam.origin.y, q) - pitch; var a: float = Vector2(y, u * 0.7 * minf(1, q / 4)).length() - minf(0.12, e.d.r / q) * 0.6 - (0.04 if alvo == e else 0.0); if a < bs: bs = a; b = e; bq = y; bu = u
		alvo_t -= dt
		if b != alvo or alvo_t < 0: alvo_t = 0.15; alvo_ve = b != null and ve(b)
		alvo = b
		if b != null and alvo_ve: var k := minf(1, dt * (8.0 if forte else 3.0) * (0.25 if puxa > 0.012 else 1.0)); yaw += bq * k * (0.35 if na_mira else 1.0); if not na_mira: pitch += bu * k
	# andar
	var m := mover; if m.length() > 1: m = m.normalized()
	var sp := 5.3 * (1.25 if vant[2] else 1.0) * (0.0 if caido > 0 else 1.0); var sn := sin(yaw); var cs := cos(yaw); vel = vel.lerp(Vector2(m.x * cs - m.y * sn, -m.x * sn - m.y * cs) * sp, 1 - exp(-dt * (1.8 if ev(9) else 14.0 if chao else 4.0)))
	var anda := (vel + empurrao) * dt; var passos := maxi(1, ceili(anda.length() / 0.25)); dash_cd = maxf(0, dash_cd - dt); empurrao *= exp(-dt * 4.5)
	for i in passos: P.x += anda.x / passos; P.z += anda.y / passos; P = fis.empurra(P, 0.38, 0.5, 1.6) # em passos curtos, para o arranco não atravessar parede
	var fl := fis.chao(P.x, P.z, 0.22, P.y, 0.5); vy -= (6 if ev(1) else 19) * dt; P.y += vy * dt
	if P.y <= fl: P.y = lerpf(P.y, fl, 0.5) if fl - P.y > 0.05 and chao else fl; vy = 0; chao = true
	elif P.y > fl + 0.1: chao = false
	if pular and chao and caido <= 0: vy = 6 if ev(1) else 7; chao = false
	pular = false; var v := vel.length(); if chao: bob += v * dt * 1.7
	if caido > 0:
		if rede.ativo and not rede.acabou:
			if rede.caido_passo(dt): fim(); return
			if not rede.fora and caido > 0: caido = maxf(0.001, caido - dt) # levantado agora mesmo: não volta a cair
		elif morte_t >= 0.0:
			morte_t += dt; caido = 1.0
			if morte_t >= MORTE_DURA and not hud.cortina.ocupada(): hud.cortina.troca(fim)
		else:
			caido -= dt; if caido <= 0: fim()
	elif ferido > 4.5: hp = minf(hpm, hp + dt * 22)
	if apostado > 0:
		if onda > aposta_onda or (onda == aposta_onda and espera > 0): apostado = 0.0 # acabou a onda: a vida volta a subir
		else: hp = minf(hp, hpm - apostado)
	if not uso.is_empty():
		var antes: float = uso.t; uso.t += uso.v * dt
		if antes < uso.solta and uso.t >= uso.solta: solta_granada()
		if uso.t >= 1.0 or caido > 0: uso = {}; swap = maxf(swap, 0.2)
	# arma
	var recarga_tiro := cool > 0; cool -= dt * (1.6 if turbo > 0 else 1.0); if not recarga_tiro: cool = 0.0 # a sobra do quadro vale só para o tiro emendado
	swap = maxf(0, swap - dt); rec *= exp(-dt * 11); fk *= exp(-dt * 13); var kk := coice * minf(1, dt * 14); pitch = minf(1.45, pitch + kk); coice -= kk; var a := armas[ai]
	if rel > 0:
		rel -= dt; if rel <= 0: var n := mini(a.pente - a.bala, a.res); a.bala += n; a.res -= n
	if (atirando or (auto and na_mira and em[1] < (11 if a.tipo == "escopeta" else 45))) and cool <= 0 and swap <= 0 and rel <= 0 and uso.is_empty() and not (rede.ativo and rede.fora):
		if a.bala > 0: atira()
		elif a.res > 0: recarrega()
		elif armas.size() > 1 and armas[1 - ai].bala + armas[1 - ai].res > 0: troca()
		else: cool = 0.4; hud.aviso("Sem munição", "Compre numa placa de munição", Color("#ff6a4a"), 1.6)
	if a.bala <= 0 and rel <= 0: recarrega()
	if espera > 1 and onda > 0 and avisada != onda:
		avisada = onda; var vem := ONDAS.proxima(onda + 1)
		if vem != "": hud.aviso("Vem aí: %s" % vem, "Onda %d. Prepare-se" % (onda + 1), Color("#ff6a4a"), 4); Som.toca("chefe", 0.5)
	if onda == 0: avisada = -1
	if espera <= 0 and onda > 0 and caido <= 0: plano.tempo += dt; plano.andou += vel.length() * dt
	if sorteio_em > 0:
		sorteio_em -= dt
		if sorteio_em <= 0 and espera > 0 and not sorteio and evento < 0: sorteia_evento()
	# ondas
	if rede.convidado: pass
	elif espera > 0:
		espera -= dt
		if espera <= 0 and sorteio: espera = 0.1
		elif espera <= 0: comeca_onda()
	else:
		nasce -= dt; if faltam > 0 and nasce <= 0 and Z.size() < mini(16, 7 + int(onda * 1.2)): nasce_do_plano()
		if faltam == 0 and Z.is_empty() and nasce < -1: ganha(75 + onda * 25 + (400 if ev(3) else 0), true); Con.recorde("onda", onda); Con.soma("ileso", 1 if onda >= 3 and not levou else 0); evento = -1; espera = 20; sorteio_em = 4.0; hp = hpm; Som.toca("liga", 0.4, 1.4)
	var onde: Vector3 = rede.R if rede.ativo and rede.fora else P # morto: o cenário acompanha o parceiro
	var z := D.zona(onde.x, onde.z)
	if z >= 0 and z != zona: zona = z; refaz_ambiente(); if not vistas.has(z): vistas[z] = 1; Con.recorde("areas", vistas.size()); hud.aviso(D.t.ZN8[z], ["", "", "", "A fogueira cura", "O altar aceita apostas de sangue", "Tem uma torre de tiro", "O portal fica lá em cima", "O rádio chama mísseis"][z])
	if not rede.convidado and (Z.size() or espera < 2): fis.nav_passo(P.x, P.z, 900, P.y) # quem pensa pelos zumbis é o anfitrião; sem zumbi não precisa
	gemido -= dt
	if gemido < 0: gemido = randf_range(0.9, 2.6); if Z.size(): var q: float = Z.pick_random().p.distance_to(P); if q < 18: Som.toca("z%d" % (randi() % 6), clampf(1.1 - q / 18, 0.15, 0.8))
	passo_novos(dt); passo_maquinas(dt)
	if rede.convidado: rede.segue(dt)
	else: passo_zumbis(dt)
	passo_tiros(dt); passo_fx(dt); opcao = opcoes()
var olho_yaw := 0.0
func camera() -> void:
	var c := des.cam
	if cena.ativa(): cena.camera(c); return
	if estado != "menu" and rede.ativo and rede.fora and not rede.r_fora: # morreu: assiste o parceiro por trás
		olho_yaw = lerp_angle(olho_yaw, rede.r_yaw, 1.0 - exp(-get_process_delta_time() * 8.0))
		var frente := Vector3(-sin(olho_yaw), 0, -cos(olho_yaw)); var base: Vector3 = rede.R + Vector3(0, 1.6, 0); var tras := (-frente * 3.0 + Vector3(0, 0.9, 0)).normalized()
		var q: Array = fis.raio(base, tras, 3.4); var de := base + tras * maxf(0.5, q[0] - 0.25)
		c.fov = hud.FOVS[hud.fov]; c.transform = Transform3D(Basis.IDENTITY, de).looking_at(base + frente * 3.0, Vector3.UP); return
	olho_yaw = yaw
	if estado == "menu": var a := sin(T * 0.22) * 0.14; c.fov = rad_to_deg(0.8); c.transform = Transform3D(Basis.from_euler(Vector3(0.15, a + 0.06, 0)), Vector3((2.8 + sin(a) * 8) * D.E, 1.35, (14 + cos(a) * 8) * D.E))
	else: c.fov = hud.FOVS[hud.fov] + rad_to_deg(fk * 0.045); c.transform = Transform3D(Basis.from_euler(Vector3(pitch + randf_range(-1, 1) * treme * 0.02 * float(tremor_on), yaw + randf_range(-1, 1) * treme * 0.02 * float(tremor_on), lerpf(0.14, 0.95, tombo()) if caido > 0 else 0.0)) * Basis(Vector3.RIGHT, 0.3 * tombo()), P + Vector3(0, (lerpf(0.55, 0.16, tombo()) if caido > 0 else 1.62) + absf(cos(bob)) * 0.035, 0))
func passo_novos(dt: float) -> void:
	ofusca = maxf(0, ofusca - dt)
	if raio_ima.size():
		raio_ima[1] -= dt; var e = raio_ima[0]
		if raio_ima[1] <= 0 or e.morto: raio_ima = []
		else: fx.append({k = "z", a = e.p + Vector3(0, e.d.h * 0.5, 0), b = P + Vector3(0, 0.9, 0), c = CIA, w = 0.05, t = 0.0, l = 0.05})
	if ev(11) and espera <= 0 and not rede.convidado:
		bomba_t -= dt
		if bomba_t <= 0:
			bomba_t = randf_range(0.8, 1.5); var alvo_ := P + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
			if Z.size() and randf() < 0.45: alvo_ = Z.pick_random().p
			alvo_.y = fis.chao(alvo_.x, alvo_.z, 0.1, P.y + 1.0, 0.3); bombas.append([alvo_, 1.3])
	for b in bombas:
		b[1] -= dt; var p: Vector3 = b[0]
		if b[1] <= 0: sem_volta = true; rede.so_efeito = rede.convidado; explode(p + Vector3(0, 0.4, 0), 2.6, 80 * pow(1.10, onda - 1), 30); rede.so_efeito = false; sem_volta = false
	bombas = bombas.filter(func(b): return b[1] > 0)
# ---------- desenho
func desenha_arma(a: Arma, x: Transform3D, l: Desenho.Lote) -> void: l.poe(a.tipo, x, Color(1, 1, 1) * 0.45 + D.cor(D.t.PAPC[a.pap]) * (0.75 + sin(T * 6) * 0.1) if a.pap else D.hexa(0xffc63b) if a.lenda else D.hexa(D.t.TINTA[a.tipo]), 0.22 if a.pap else 0.0, D.camada.gpal, -1)
func base(p: String) -> int: var e: Dictionary = D.t.PELE[p]; return int(e.b) if e.has("b") else int(e.i) * 14
func placa(n: int, x: Transform3D, c: Color, em: float, lado: float, br: float, some := 0.0) -> void: des.poe(CAIXA, x, c, em, some, n / 9, -(30 if lado < 0 else 10) - n % 9, br)
func desenha_zumbi(e: Zumbi, dt: float) -> void:
	if e.novo != "": N.desenha(self, e, dt); return
	var o := des.cam.global_position; var ya := atan2(o.x - e.p.x, o.z - e.p.z); var M := (PANCADA_M if e.perto else 0.7) if e.k == "banca" else 0.6 if e.k == "caca" else 0.5 if e.k == "bola8" else 0.45; var a := 1 - e.atk / M if e.atk > 0 else 0.0; var pisca := (sin(e.t * 40) * 0.5 + 0.5) * 0.28 if a > 0 and a < 0.65 else 0.0
	if e.k == "banca":
		var H: float = e.d.h * e.s; var s := Vector2(1, 1 + sin(e.t * 5) * 0.015)
		# 20 quadros: 0 parado, 1-4 andando, 8 rugido, 9 agachando, 10 pancada no chão, 12 armando, 13-14 arremesso, 16-19 morte
		var n: int = [1, 2, 3, 4][int(e.t * (2 + e.v.length() * 1.6)) % 4] if e.v.length() > 0.3 else 0
		var pt: bool = e.perto
		if e.ent != null: n = 8
		elif e.pousa > 0: n = 10
		if a > 0: n = (8 if a < 0.4 else 9 if a < 0.65 else 10) if pt else (12 if a < 0.65 else 13 if a < 0.85 else 14)
		elif e.pos > e.t: n = 10 if pt else 14
		if e.q >= 0: n = 16 + mini(3, int(e.q * 7))
		placa(int(D.t.ZINI[e.chefe]) + n, Desenho.trs(e.p + Vector3(0, 0.485 * H * 1.06 * s.y, 0), Vector3(0, ya, 0), Vector3(H * 1.06 * s.x, H * 1.06 * s.y, 0.004)), Color.WHITE, 0.55, 1, maxf(e.fl * 0.7, pisca), e.fim_el * 10 + clampf((e.q - 0.62) / 0.36, 0, 0.99) if e.q > 0.62 else 0.0); estados(e); des.figura(Vector3(e.p.x, fis.chao(e.p.x, e.p.z, 0.1, e.p.y, 0.3) + 0.07, e.p.z), H * 0.8, "sombra", Color(0.1, 0.03, 0.12), 0.5, 0, true); return
	var H: float = D.t.PELE[e.pele].h; var S := H * e.s * 440 / 340; e.wk += dt * clampf(e.v.length(), 0.35, 6) * 2.7; var n := int(e.wk) % 6; var rz := 0.0; var sx := 1.0; var sy := 1.0; var dy := 0.0
	if a > 0 and a < 0.65: n = 9; sx = 0.95; sy = 1.06; rz = -0.09 * a
	elif a >= 0.65 or e.pos > e.t: n = 10; sx = 1.1; sy = 0.97
	elif e.fln > 0.2: n = 6 if e.fln > 0.45 else 7; sx = 1 + e.fln * 0.1; sy = 1 - e.fln * 0.1; rz = -0.16 * e.fln
	if e.ent != null:
		n = 2 if e.ar else 9
		if e.ar: sx = 0.92; sy = 1.1
	elif e.pousa > 0 and e.q < 0: sx = 1 + e.pousa * 0.25; sy = 1 - e.pousa * 0.28
	if e.q >= 0: var c := clampf((e.q - 0.06) / 0.26, 0, 1); var k := c * c * (3 - 2 * c); var b := maxf(0, 1 - absf(e.q - 0.36) / 0.1); n = 12 if e.sem_cabeca else 6; rz = -1.5 * k; dy = k * H * 0.17 * e.s ; sx = 1 + b * 0.1; sy = 1 - b * 0.16
	var r := Desenho.trs(e.p + Vector3(0, dy, 0), Vector3(0, ya, rz * e.lado), Vector3(S * sx, S * sy, 1)); placa(base(e.pele) + n, r * Desenho.trs(Vector3(0, 0.468, 0), Vector3.ZERO, Vector3(1, 1, 0.004)), Color(0.95, 1.5, 0.7) if e.acido > 0 else Color(1.02, 1.02, 1), 0.66, e.lado, maxf(e.fl * 0.85, pisca), e.fim_el * 10 + clampf((e.q - 0.5) / 0.48, 0, 0.99) if e.q > 0.5 else 0.0)
	if ev(2) and not e.sem_cabeca and e.q < 0: placa(base(e.pele) + 13, Desenho.trs(e.p + Vector3(0, e.d.cy * e.s + 0.18, 0), Vector3(0, ya, rz * e.lado), Vector3.ONE * H * 0.92) * Desenho.trs(Vector3(0, 0, 0.05), Vector3.ZERO, Vector3(1, 1, 0.004)), Color(1.02, 1.02, 1), 0.66, e.lado, maxf(e.fl * 0.85, pisca))
	estados(e)
	des.figura(Vector3(e.p.x, fis.chao(e.p.x, e.p.z, 0.1, e.p.y, 0.3) + 0.07, e.p.z), H * 0.72, "sombra", Color(0.1, 0.03, 0.12), 0.42, 0, true)
func estados(e: Zumbi) -> void: # fogo, ácido e choque por cima do corpo
	var h: float = e.d.h * e.s; var f := (des.cam.global_position - e.p) * Vector3(1, 0, 1); f = f.normalized() * 0.25
	if e.fogo > 0 and e.q < 0:
		for i in 3: des.laco(e.p + f + Vector3(sin(i * 2.4 + e.t) * 0.22, h * (0.3 + i * 0.24), cos(i * 2.4) * 0.1), h * (0.52 - i * 0.07), "chama", e.t + i * 0.37, 13, Color.WHITE, 1, 0.3)
		des.acende(e.p + Vector3(0, h * 0.6, 0), 5, Color(1, 0.5, 0.15), 1.3 + sin(e.t * 23) * 0.2)
	if e.acido > 0 and e.q < 0: des.laco(e.p + f + Vector3(0, h * 0.62, 0), h * 0.85, "gas", e.t, 12, Color(0.6, 1.5, 0.3), 0.9)
	if e.choq > 0: des.laco(e.p + f + Vector3(0, h * 0.6, 0), h * 0.95, "p_raio", e.t, 22, CIA, 1, 0.45)
func luva(x: Transform3D, p: Vector3, r: Vector3) -> void:
	var j := x * Desenho.trs(p, r); var c := Color(0.416, 0.275, 0.188); var pe := func(m: String, q: Vector3, s: Vector3, k: Color, rx := 0.0): des.mao.poe(m, j * Desenho.trs(q, Vector3(rx, 0, 0), s), k)
	pe.call(CAIXA, Vector3.ZERO, Vector3(0.1, 0.085, 0.12), c); for i in 4: pe.call(CAIXA, Vector3(-0.055, 0.03 - i * 0.026, -0.045), Vector3(0.055, 0.024, 0.055), c)
	pe.call(CAIXA, Vector3(0.045, 0.045, -0.03), Vector3(0.035, 0.035, 0.09), c); pe.call("cilindro", Vector3(0.005, -0.02, 0.13), Vector3(0.1, 0.16, 0.1), D.c("preto"), 1.57); pe.call("cilindro", Vector3(0.01, -0.03, 0.32), Vector3(0.125, 0.3, 0.125), Color(0.29, 0.227, 0.188), 1.57)
func desenha_mao() -> void:
	var a := armas[ai]; var b := sin(bob); var b2 := absf(cos(bob)); var mv := clampf(vel.length() / 5, 0, 1); var r := sin((1 - rel / relm) * PI) if rel > 0 and not maos.tem(a.tipo) else 0.0
	# abaixa a arma: recarga sem animação, granada e refrigerante
	if rel > 0 and maos.tem(a.tipo) and not maos.recarrega_na_mao(a.tipo): r = desce(1.0 - rel / relm)
	if not uso.is_empty() and not maos.tem(uso.n): r = maxf(r, desce(uso.t))
	var fundo := r if maos.tem(a.tipo) else 0.0; var sw := swap / 0.35; var du: bool = duas(a.tipo); var L: float = D.t.MUZ[a.tipo][0]; var SC := 0.98 if du else 0.8; var y := -0.25 - b2 * 0.012 * mv - r * 0.2 - fundo * 0.16 - minf(sw, 3) * 0.35; var x := (0.34 if du else 0.31) + b * 0.012 * mv; var cam := des.cam.global_transform
	var lado := func(sg: float, rc: float) -> Transform3D: return cam * Desenho.trs(Vector3(sg * x - sway.x * 0.25, y + sway.y * 0.2, -0.52 + rc * 0.115), Vector3(0.1 + rc * 0.24 - r * 0.5 - sw * 0.8 + sway.y * 0.4, sg * 0.3 + sway.x * 0.6 + r * 0.25 * sg, sg * (r * 0.5 - 0.06) + rr * rc * 0.09 + b * 0.015 * mv), Vector3.ONE * SC)
	if maos.tem(a.tipo):
		var qr := 1.0 - rel / relm if rel > 0 else 0.0; var er := desce(qr, 0.16) if maos.recarrega_na_mao(a.tipo) else 0.0 # na recarga a arma sobe para o pente aparecer
		vm = lado.call(1.0, minf(rec, 0.7) * 0.25); vm.origin += cam.basis * Vector3(-0.02 - er * 0.05, 0.045 + er * 0.06, -0.05 - er * 0.16) # a animação já traz o coice e a recarga
		var k: Vector3 = Vector3(des.pal.shC.r, des.pal.shC.g, des.pal.shC.b).lerp(Vector3(des.pal.sunC.r, des.pal.sunC.g, des.pal.sunC.b), 0.62); k = Vector3.ONE * 0.5 + k * 0.5 + Vector3(des.clarao.r, des.clarao.g, des.clarao.b) * 0.5
		var tc := D.cor(D.t.PAPC[a.pap]) if a.pap else D.c("ouro") if a.lenda else Color.WHITE; var tv := Vector3.ONE.lerp(Vector3(tc.r, tc.g, tc.b) * 1.5, 0.7 if a.pap or a.lenda else 0.0)
		if not uso.is_empty() and maos.tem(uso.n): maos.usa(uso.n, vm, uso.t, k); maos.ilumina(des.lz_agora, des.lc_agora, des.mundo.get_shader_parameter("sir"), des.mundo.get_shader_parameter("sir_ang"), 1.0 if luzes_on else 0.0); return # a mão troca a arma pela granada ou garrafa
		maos.elemento(a.tipo, ("pap" if a.el == "" else a.el + "_pap") if a.pap else a.el); maos.mostra(a.tipo, vm, get_process_delta_time(), a.n, 60.0 / D.t.WT[a.tipo].rpm, 1.0 - rel / relm if rel > 0 else -1.0, k, tv); clarao_cano(a, cam, L, false); maos.ilumina(des.lz_agora, des.lc_agora, des.mundo.get_shader_parameter("sir"), des.mundo.get_shader_parameter("sir_ang"), 1.0 if luzes_on else 0.0); return
	var im := a.n % 2; vm = lado.call(1.0, rec * 0.25 if du and im else rec); desenha_arma(a, vm, des.mao); luva(vm, Vector3(0, -0.06, 0.02), Vector3(0.1, 0, 0))
	if du: vm2 = lado.call(-1.0, rec if im else rec * 0.25); desenha_arma(a, vm2, des.mao); luva(vm2, Vector3(0, -0.06, 0.02), Vector3(0.1, 0, 0))
	else: luva(vm, Vector3(-0.02, -0.05 - r * 0.22, L * 0.55), Vector3(0.15, 0, -0.35))
	clarao_cano(a, cam, L, du and im == 1)
static func desce(q: float, borda := 0.25) -> float: return smoothstep(0.0, 1.0, clampf(minf(q, 1.0 - q) / borda, 0.0, 1.0))
func duas(t: String) -> bool: return D.t.DUAS.has(t) and not maos.tem(t)
func clarao_cano(a: Arma, cam: Transform3D, L: float, segunda: bool) -> void:
	if fogo_t > 0: var p := (vm2 if segunda else vm) * Vector3(0, D.t.MUZ[a.tipo][1], L); var s: float = (0.28 + D.t.WT[a.tipo].rec * 0.09) * randf_range(0.85, 1.2); var F := -cam.basis.z; var io := a.el == "choque" or a.tipo == "plasma" or a.pap == 2; des.figura(p + F * 0.12, s * 1.5, "brilho", cor_arma(a), 0.6); des.quadro(p + F * 0.1, s * (1.0 if D.t.WT[a.tipo].rec > 1 else 0.8), "cano_ion" if io else "cano_g" if D.t.WT[a.tipo].rec > 1.5 else "cano", a.n % 3, Color(0.7, 1.2, 0.4) if a.el == "acido" else Color(1.1, 0.6, 1.2) if a.pap == 1 else Color.WHITE, 1, a.n * 1.9, 0.35)
func desenha(dt: float) -> void:
	maos.esconde(); des.olha(zona, portas); var atras := des.cam.global_basis.z
	var o := des.cam.global_position; var vis := vizinhas(zona); if zona < 3: vis += [0, 1, 2]
	if zona < 2: vis.append(3)
	if zona == 3: vis += [0, 1, 2]
	des.mostra_luzes(T, func(q): return maxi(0, D.zona(q[0], q[2])) in vis); var T_ := D.camada; var br := Color.WHITE
	for d in portas:
		if d.open: continue
		var g: Array = d.g; var yb: float = g[5] if g.size() > 5 else 0.0; var ex: bool = g[3] == "x"; des.poe(CAIXA, Desenho.trs(Vector3(g[0], yb + g[4] / 2.0, g[1]), Vector3.ZERO, Vector3(g[2], g[4], 0.35) if ex else Vector3(0.35, g[4], g[2])), D.c("madeira"), 0, T_.tabua, -1, 0.5)
		for y in [0.5, g[4] - 0.8]: des.poe(CAIXA, Desenho.trs(Vector3(g[0], yb + y, g[1]), Vector3.ZERO, Vector3(g[2] + 0.1, 0.4, 0.5) if ex else Vector3(0.5, 0.4, g[2] + 0.1)), br, 0, T_.zebra)
	if 6 in vis: des.mapa.lab.j = self; des.mapa.lab.anima(T)
	rede.desenha()
	placas.luzes(des, o)
	placas.vantagens(des, vant, energia, o, dt)
	for e: Zumbi in Z: if e.fogo > 0 or ((e.p - o).dot(atras) < 4 and des.a_vista(e.p)): desenha_zumbi(e, dt if estado == "jogo" else 0.0) # em chamas ilumina mesmo fora da tela
	var B: Array = D.t.BOXSPOT[caixa.spot]; var bp := Vector3(B[0], B[4] if B.size() > 4 else 0.0, B[1]); var cz := Color(0.216, 0.94, 0.784)
	maquina.atualiza(self, get_process_delta_time()); placas.facho_caixa.position = bp + Vector3(0, 16.7, 0)
	for k in 6: var h := fmod(T * 0.7 + k * 0.5, 3.0); des.figura(bp + Vector3(sin(k * 2.1 + T) * 0.9, 0.3 + h, cos(k * 2.1 + T) * 0.9), 0.3, "estrela", cz, 1.0 - h / 3.0)
	if caixa.st == "pronta": var ml: Transform3D = maquina.lugar(caixa.t, T, caixa.a.tipo); des.poe(caixa.a.tipo, ml, maquina.COR[caixa.a.rar], 0.35, D.camada.gpal); des.figura(ml.origin + Vector3(0, 0.1, 0), 1.3, "brilho", D.cor(D.t.RC[caixa.mostra.rar]), 0.55)
	if estado == "menu": return
	if bateria == 0: var y := 0.55 + sin(T * 3) * 0.07; des.poe("battery_big", Desenho.trs(Vector3(bat_p.x, y - 0.3, bat_p.y), Vector3(0, T * 1.4, 0), Vector3.ONE * 0.8), br, 0.3, T_.gpal); des.figura(Vector3(bat_p.x, y, bat_p.y), 1.7, "brilho", Color(0.56, 0.88, 0.17), 0.7)
	if turb.st: var q: float = turb.t / 2.6; var c := Vector3(D.t.PAPX[0], 1.5 + sin(q * PI) * 0.5, D.t.PAPX[1] + 1); desenha_arma(turb.a, Desenho.trs(c, Vector3(0, 1.57 + q * q * 25, 0), Vector3.ONE * 1.9), des.coisas); des.figura(c, 2.5 + q * 2, "brilho", Color(0.69, 0.31, 1), 0.4 + q * 0.5)
	# apostas e máquinas
	var H := PI / 2; var mq := Desenho.trs(Vector3(-13.1 * D.E, 0, 13 * D.E), Vector3(0, H, 0))
	for i in 3: des.poe("cilindro", mq * Desenho.trs(Vector3((i - 1) * 0.33, 1.38, 0.47), Vector3(0, 0, H)) * Desenho.trs(Vector3.ZERO, Vector3(0, niq.a[i], 0), Vector3(0.5, 0.3, 0.5)), br, 0.35, T_.rolos)
	placas.maquinas(rol, roda)
	var gd := 14.0 if dobro.st else 0.8; placas.dado.position = Vector3(32.9 * D.E, 2.45 + sin(T * 2) * 0.06, 1.6 * D.E); placas.dado.rotation = Vector3(T * gd * 0.7, T * gd, 0)
	if zona in [5, 1, 6]: des.poe("u_turret_gundouble", Desenho.trs(Vector3(D.t.TORRE[0] - sin(torre.yaw) * torre.rc * 0.1, 1, D.t.TORRE[1] - cos(torre.yaw) * torre.rc * 0.1), Vector3(0, torre.yaw, 0), Vector3.ONE * 1.7), Color(1.25, 1.15, 0.9) if torre.t > 0 else br, 0, T_.gpal2)
	if trap.t > 0:
		for i in 3: var y := randf_range(0.3, 3.1); des.raio(Vector3(-2.05 * D.E, y, 0.1 * D.E), Vector3(2.05 * D.E, clampf(y + randf_range(-0.9, 0.9), 0.2, 3.2), 0.1 * D.E), CIA, 0.035, 9, 0.5)
		des.acende(Vector3(0 * D.E, 1.6, 0.6 * D.E), 8, CIA, randf_range(1.2, 2.4))
	if turb.st: des.laco(Vector3(D.t.PAPX[0], 1.8, D.t.PAPX[1] + 0.9), 1.6 + turb.t, "p_carga", T, 16, cor_arma(turb.a) if turb.a.pap else ROXO, 1, 0.7); des.acende(Vector3(D.t.PAPX[0], 2, D.t.PAPX[1] + 2), 8, ROXO, 0.6 + turb.t * 0.35)
	if caixa.st == "girando": var bl := bp + Basis(Vector3.UP, maquina.yaw) * Vector3(0, 1.5, 1.7); des.acende(bl, 6, Color(1.0, 0.72, 0.3), 1.0 + sin(T * 24) * 0.4)
	elif caixa.st == "pronta": des.acende(maquina.position + Vector3(0, 1.1, 0), 6, D.cor(D.t.RC[caixa.mostra.rar]), 1.5)
	if niq.st or rol.st: des.acende(Vector3(-11.6 * D.E, 2.2, (13 if niq.st else -9) * D.E), 6, D.c("ouro"), 1.2 + sin(T * 20) * 0.4)
	for p in itens:
		if p.t > (52 if p.k == "arma" else 24) and sin(T * 16) > 0: continue
		var m := Desenho.trs(p.p + Vector3(0, sin(T * 3 + p.p.x) * 0.07, 0), Vector3(0, T * 1.6, 0))
		if p.k == "arma": desenha_arma(p.a, m * Desenho.trs(Vector3(0, 0, 0.2), Vector3.ZERO, Vector3.ONE * 1.7), des.coisas); des.figura(p.p, 1.9, "brilho", D.cor(D.t.RC[p.a.rar]), 0.6); if p.a.rar > 1: des.laco(p.p + Vector3(sin(p.t * 2) * 0.4, fmod(p.t * 0.7, 1.6), cos(p.t * 2) * 0.4), 0.4, "p_brilho", p.t, 10, D.cor(D.t.RC[p.a.rar]), 1, 0.8)
		if p.k == "arma" and p.a.rar > 0 and luzes_on: des.acende(p.p, 2.6, D.cor(D.t.RC[p.a.rar]), 1.3 + sin(p.t * 4) * 0.2) # luz da raridade em volta
		if p.k == "arma": for k in 6: var h := fmod(p.t * 1.1 + k * 0.5, 3.0); des.figura(p.p + Vector3(sin(k * 2.4) * 0.25, h, cos(k * 2.4) * 0.25), 0.34, "estrela", D.cor(D.t.RC[p.a.rar]), 1.0 - h / 3.0)
		elif p.k == "municao": des.poe(CAIXA, m * Desenho.trs(Vector3.ZERO, Vector3.ZERO, Vector3(0.55, 0.36, 0.36)), D.c("ouro"), 0, T_.metal, T_.zebra)
		else: des.poe(CAIXA, m * Desenho.trs(Vector3.ZERO, Vector3.ZERO, Vector3(0.5, 0.16, 0.16)), D.c("verm"), 0.4); des.poe(CAIXA, m * Desenho.trs(Vector3.ZERO, Vector3.ZERO, Vector3(0.165, 0.5, 0.165)), D.c("verm"), 0.4)
	for p in tiros:
		if p.k == "n": N.desenha_tiro(self, p); continue
		var a: float = p.t * 14; if not p.foe: des.acende(p.p, 5, Color(1, 0.5, 0.2), 1.2); if int(p.t * 60) % 2 == 0: anim("fumaca_p", p.p, 0.5, 0.4, Color(0.7, 0.68, 0.66), 0, 0.3)
		if p.foe: des.poe(CAIXA, Desenho.trs(p.p, Vector3(0, atan2(o.x - p.p.x, o.z - p.p.z), -a), Vector3(0.7, 0.7, 0.01)), br, 0.6, T_.vazio, T_.osso, -1); des.figura(p.p, 0.9, "brilho", D.c("rosa"), 0.7); des.acende(p.p, 3.5, D.c("rosa"), 1.0)
		else: des.poe("esfera", Desenho.trs(p.p, Vector3(a, a * 0.4, 0), Vector3(0.22, 0.28, 0.22)), D.c("verde") if p.k == "granada_mao" else D.c("verm"), 0.2)
	for m in marcas: var q := minf(1, minf((m.l - m.t) / 1.5, 0.4 + m.t * 9)); des.poe(CAIXA, Desenho.trs(m.p, Vector3(0, m.a, m.r), Vector3(m.s * q, m.s * q, 0.006)), m.c, 0.3 if m.c == Color.WHITE else 0.0, T_.vazio, T_.mancha, -1)
	area_chefe(chefe != null and chefe.perto and not chefe.morto and chefe.atk > PANCADA_M * 0.35) # onde a pancada vai pegar
	for b in bombas: var p: Vector3 = b[0]; des.figura(p + Vector3(0, 0.1, 0), 5.2, "anel", Color(1, 0.25, 0.15), 0.85, 0, true); des.figura(p + Vector3(0, 0.12, 0), 5.2 * clampf((1.3 - b[1]) / 1.3, 0, 1), "brilho", Color(1, 0.3, 0.1), 0.6, 0, true)
	for s in manchas: des.figura(s.p, s.s * minf(1, 0.3 + s.t * 7), "mancha", s.get("c", br), minf(1, (16 - s.t) / 3), s.r, true)
	for m in D.t.MANH: des.poe("cilindro", Desenho.trs(Vector3(m[0], 0.11, m[1]), Vector3.ZERO, Vector3(1.38, 0.1, 1.38)), D.c("ferro"), 0, T_.metal, T_.zebra)
	for f in fx:
		var q: float = f.t / f.l
		match f.k:
			"c": desenha_zumbi(f.e, 0)
			"nv": placa(int(D.t.NOVOS._ef.caco), Desenho.trs(f.p, Vector3(0, atan2(o.x - f.p.x, o.z - f.p.z), 0), Vector3.ONE * (0.6 + q) * Vector3(1, 1, 0.01)), Color.WHITE, 0.8, 1, 0.0)
			"g": var k := 1 - maxf(0, q - 0.75) * 4; des.poe(CAIXA, Desenho.trs(f.p, Vector3(0, atan2(o.x - f.p.x, o.z - f.p.z), f.r), Vector3(f.s * k, f.s * k, 0.01)), br, 0.6, T_.vazio, T_[f.tx], -1)
			"h": placa(f.q, Desenho.trs(f.p, Vector3(0, atan2(o.x - f.p.x, o.z - f.p.z), f.r * f.t), Vector3(f.s, f.s, 0.01)), br, 0.62, f.f, 0)
			"s": des.figura(f.p, f.s * (0.7 + q * 0.5), "estrela", f.c, 1, f.r)
			"p": des.figura(f.p, f.s * (0.5 + q * 0.9), "fumaca", f.c, 1 - q * q, f.r + q)
			"r": des.figura(f.p, f.s * (0.2 + q * 0.8), "anel", f.c, 1 - q, 0, true)
			"a": if q >= 0: des.quadro(f.p, f.s, f.n, int(q * int(D.t.efeitos[f.n][1])), f.c, 1, f.r, f.m, f.f)
			"z": des.raio(f.a, f.b, f.c, f.w * (1.3 - q))
			"l": des.acende(f.p, f.r, f.c, f.f * (1 - q))
			"m": var p: Vector3 = f.a.lerp(f.b, q); var di: Vector3 = (f.b - f.a).normalized(); des.poe("cilindro", Desenho.trs(p, Vector3(-asin(di.y) + PI / 2, atan2(di.x, di.z), 0), Vector3(0.22, 1.1, 0.22)), D.c("br"), 0.3); des.quadro(p - di * 0.8, 1.3, "chama", int(T * 20) % 8, Color.WHITE, 1, 0, 0.4); des.acende(p, 8, Color(1, 0.6, 0.25), 1.5)
			"d": des.poe(CAIXA, Desenho.trs(f.p, Vector3(f.r + f.t * 9, f.r * 2 + f.t * 7, 0), Vector3.ONE * f.s * (1 - q * q)), f.c)
			"t": # traçante fino ondulando, ponta brilhante e estouro na cor do elemento
				var d: Vector3 = f.b - f.a; var l := maxf(d.length(), 0.01); d /= l; var fr := minf(1, f.t / f.v); var ca: float = l * fr; var cau: float = l * clampf(f.t / f.v - 0.55, 0.0, 1.0)
				var el: String = f.el; var c: Color = {fogo = Color(1.0, 0.45, 0.02), choque = Color(0.15, 0.9, 1.0), acido = Color(0.25, 1.0, 0.0)}.get(el, Color(1.0, 0.75, 0.3))
				var lx := d.cross(Vector3.UP).normalized(); var ly := lx.cross(d).normalized(); var some := 1.0
				var pp: int = f.pap
				if pp > 0:
					if el == "": c = Color(0.55, 0.4, 1.0)
					for fio in 2:
						var ant2 := Vector3.ZERO
						for i in (f.seg if ca - cau > 0.05 else 0):
							var u: float = i / float(f.seg - 1); var z: float = lerpf(cau, ca, u); var fase: float = z * 2.4 - f.t * 45.0 + fio * PI
							var pt: Vector3 = f.a + d * z + (lx * sin(fase) + ly * cos(fase)) * (0.05 + 0.012 * pp) * minf(1.0, z / 2.5)
							if i > 0:
								var s3: Vector3 = pt - ant2; var ls3: float = maxf(s3.length(), 0.001); var k3: float = o.distance_to(pt) * 0.0065 * (0.4 + u)
								des.poe(CAIXA, Desenho.trs((pt + ant2) / 2, Vector3(-asin(s3.y / ls3), atan2(s3.x, s3.z), 0), Vector3(k3, k3, ls3 + 0.01)), Color(0.42, 0.22, 1.0), 1, 0, -1, 0, -1)
							if i % 6 == 0: des.figura(pt, o.distance_to(pt) * 0.04, "brilho", Color(0.4, 0.2, 1.0), 0.7)
							ant2 = pt
					if fr >= 1:
						var q3: float = clampf((f.t - f.v) / 0.19, 0.0, 1.0); des.figura(f.b - d * 0.25, o.distance_to(f.b) * 0.24 * (1.0 - q3), "brilho", Color(0.4, 0.2, 1.0), 0.8)
				var fios := 2 if el == "acido" else 1
				for fio in fios:
					var ant := Vector3.ZERO
					for i in (f.seg if ca - cau > 0.05 else 0):
						var u: float = i / float(f.seg - 1); var z: float = lerpf(cau, ca, u); var amp: float = 0.03 * sin(PI * u) * minf(1.0, z / 3.0); var fase: float = z * 1.9 - f.t * 30.0 + fio * PI
						var off: Vector3 = lx * sin(fase) * amp + ly * cos(fase * 0.8) * amp * 0.6
						if el == "choque": off = (lx * (fmod(i * 7.31 + floor(f.t * 30.0) * 3.7, 2.0) - 1.0) + ly * (fmod(i * 3.17 + floor(f.t * 30.0) * 5.3, 2.0) - 1.0)) * amp * 0.9
						if el == "gelo": off = Vector3.ZERO
						var pt: Vector3 = f.a + d * z + off
						if i > 0:
							var s2: Vector3 = pt - ant; var ls: float = maxf(s2.length(), 0.001); var k: float = o.distance_to(pt) * 0.012 * (0.25 + u) * some
							des.poe(CAIXA, Desenho.trs((pt + ant) / 2, Vector3(-asin(s2.y / ls), atan2(s2.x, s2.z), 0), Vector3(k, k, ls + 0.01)), c.lerp(Color.WHITE, u * u * 0.6), 1, 0, -1, 0, -1)
						ant = pt
						if i % 5 == 0: des.figura(pt, o.distance_to(pt) * 0.035 * (0.3 + u) * some, "brilho", c, 0.45)
				for i in 3:
					var u: float = fmod(i * 0.618 + 0.05, 1.0); var z: float = lerpf(cau, ca, u); var sol := Vector3(sin(i * 5.1), cos(i * 3.7), sin(i * 2.3)) * 0.13
					if el == "fogo": sol.y -= (1.0 - u) * 0.3
					if el == "acido": sol.y -= (1.0 - u) * 0.55
					var m: Vector3 = f.a + d * z + sol; var tm: float = o.distance_to(m) * (0.024 if el == "gelo" else 0.018) * some
					des.poe(CAIXA, Desenho.trs(m, Vector3(i, i * 2 + f.t * 9, i), Vector3(tm, tm * (2.2 if el == "gelo" else 1.0), tm)), c.lerp(Color.WHITE, 0.3), 1, 0, -1, 0, -1)
				var ph: Vector3 = f.a + d * ca
				if fr < 1:
					var tm: float = o.distance_to(ph) * 0.02; des.poe(CAIXA, Desenho.trs(ph, Vector3(-asin(d.y) + 0.78, atan2(d.x, d.z) + 0.78, 0), Vector3.ONE * tm), c.lerp(Color.WHITE, 0.7), 1, 0, -1, 0, -1)
					des.figura(ph, o.distance_to(ph) * 0.085, "brilho", c, 0.9); des.acende(ph, 4.0, c, 1.0)
				else:
					var q2: float = clampf((f.t - f.v) / 0.19, 0.0, 1.0)
					for i in 9:
						var dir: Vector3 = Vector3(sin(i * 2.4), cos(i * 1.7), sin(i * 3.1)).normalized(); var m: Vector3 = f.b - d * 0.25 + dir * q2 * 0.6
						if el == "acido": m.y -= q2 * q2 * 0.7
						var tm: float = o.distance_to(m) * 0.018 * (1.0 - q2)
						des.poe(CAIXA, Desenho.trs(m, Vector3(i + q2 * 4, i * 2, 0), Vector3(tm, tm * (2.5 if el == "gelo" else 1.0), tm)), c.lerp(Color.WHITE, 0.25), 1, 0, -1, 0, -1)
					des.figura(f.b - d * 0.2, o.distance_to(f.b) * 0.16 * (1.0 - q2), "brilho", c, 0.8); des.acende(f.b - d * 0.3, 4.0, c, 1.0 - q2)
			"t0": # arma sem elemento e sem turbinar: risco reto com cauda
				var d: Vector3 = f.b - f.a; var l := maxf(d.length(), 0.01); d /= l; var fr := minf(1, f.t / f.v); var ca: float = l * fr; var cau := maxf(0, ca - 5.0 - f.n * 2.0); var g := Vector3(-asin(d.y), atan2(d.x, d.z), 0); var some := 1 - q
				var larg: float = (0.0085 + f.n * 0.0035) * (0.75 if f.w < 0.03 else 1.0) # em pontos da tela, para não sumir de longe
				if fr < 1:
					for i in 4: var z0 := lerpf(cau, ca, i / 4.0); var z1 := lerpf(cau, ca, (i + 1) / 4.0); var m := f.a + d * (z0 + z1) / 2 as Vector3; var k := maxf(0.012, o.distance_to(m) * larg * (0.5 + i * 0.22)); des.poe(CAIXA, Desenho.trs(m, g, Vector3(k, k, z1 - z0 + 0.02)), f.c.lerp(Color.WHITE, i * 0.25), 1, 0, -1, 0, -1)
					var ph: Vector3 = f.a + d * ca; des.figura(ph, o.distance_to(ph) * larg * 7, "brilho", f.c, 0.9)
					if f.n: des.acende(ph, 4.0 + f.n, f.c, 0.9)
				if f.n > 0 or q < 0.45:
					for i in 5: var z0 := lerpf(0.5, ca, i / 5.0); var z1 := lerpf(0.5, ca, (i + 1) / 5.0); var m := f.a + d * (z0 + z1) / 2 as Vector3; var k := o.distance_to(m) * larg * 0.55 * some; des.poe(CAIXA, Desenho.trs(m, g, Vector3(k, k, maxf(0.02, z1 - z0 + 0.02))), f.c, 1, 0, -1, 0, -1)
				if f.n > 0:
					for i in 4 + f.n * 2: var z := 3.0 + fmod(i * 0.618, 1.0) * maxf(0, ca - 3.0); var m := f.a + d * z as Vector3; if z < ca: des.quadro(m + Vector3(sin(i * 5.1), cos(i * 3.7), sin(i * 2.3)) * 0.1 * (1 + q * 3), o.distance_to(m) * (0.03 + 0.008 * f.n), "p_brilho", int(q * 7), f.c, some, i, 0.5)
				if f.n == 3 and ca > 3: des.raio(f.a + d * 1.5, f.a + d * ca, f.c, 0.03 * some, 9, 0.25)
			"b": var d: Vector3 = f.b - f.a; var l := maxf(d.length(), 0.01); des.poe(CAIXA, Desenho.trs((f.a + f.b) / 2, Vector3(-asin(d.y / l), atan2(d.x, d.z), 0), Vector3(f.w * (1 - q), f.w * (1 - q), l)), f.c.lerp(Color.WHITE, 0.35), 1, 0, -1, 0, -1)
	if rede.ativo and rede.fora: maos.esconde()
	if estado != "fim" and not (rede.ativo and rede.fora): desenha_mao()
