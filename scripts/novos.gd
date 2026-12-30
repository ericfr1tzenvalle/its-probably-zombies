extends RefCounted
## Os 8 inimigos do Lote 1: números, ataques e desenho. Quadros da folha:
## 0-5 andando, 6 levou tiro, 7 cambaleando, 8-11 ataque 1, 12-15 ataque 2, 16-18 morrendo, 19 pose especial; 20 sem cabeça, 21 cabeça.
const ST := {
	vigia = {hp = 100, spd = 2.5, dmg = 18, r = 0.55, cash = 100, rg = 1.9},
	catador = {hp = 85, spd = 2.3, dmg = 17, r = 0.6, cash = 100, rg = 1.7},
	viralata = {hp = 34, spd = 7.2, dmg = 8, r = 0.42, cash = 40, rg = 1.3},
	garcom = {hp = 80, spd = 3.5, dmg = 15, r = 0.45, cash = 120, rg = 2.6},
	dj = {hp = 90, spd = 2.9, dmg = 13, r = 0.5, cash = 130, rg = 1.7},
	soldador = {hp = 150, spd = 1.9, dmg = 20, r = 0.6, cash = 160, rg = 2.0},
	borracheiro = {hp = 170, spd = 2.4, dmg = 20, r = 0.62, cash = 150, rg = 1.9},
	guindaste = {hp = 620, spd = 1.8, dmg = 32, r = 0.95, cash = 420, rg = 3.0}}
const PESO := {viralata = [2, 0.8], catador = [3, 1.1], garcom = [4, 1.1], borracheiro = [4, 1.0], dj = [5, 0.8], soldador = [6, 0.8], guindaste = [7, 0.45]} # [onda em que aparece, peso]
const DUR := [0.95, 1.15] # tempo de cada ataque; o golpe sai a 62%

static func prepara() -> void:
	for n in ST:
		var d: Dictionary = ST[n].duplicate(); var f: Dictionary = D.t.NOVOS[n]
		d.h = f.alt; d.cy = f.cy; d.cr = f.cr; D.t.ED[n] = d
static func sorteio(j) -> Array:
	var l := []
	for n in PESO:
		if j.onda >= PESO[n][0] and not (n == "guindaste" and j.Z.any(func(e): return e.k == "guindaste")): l.append([n, PESO[n][1]])
	return l
static func nasce(j, e) -> void:
	e.novo = e.k; e.ho = D.t.NOVOS[e.k].ho; e.cd2 = randf_range(2.0, 4.5)
	if e.k == "soldador": e.mascara = e.hp * 0.45
	if e.k == "viralata": e.ve_t = randf_range(5, 9)

# ---------- cabeça de cada um: devolve o ataque a começar (0 nenhum) e o quanto quer andar
# Só os perseguidores rápidos antecipam a rota; a navegação normal é o fallback.
static func intercepta(j, e, dist: float) -> Vector2:
	if not (e.k == "viralata" or (e.k == "catador" and e.hp < e.hpm * 0.45)): return Vector2.ZERO
	if dist < 3.0 or dist > 12.0 or absf(j.P.y - e.p.y) > 1.5: return Vector2.ZERO
	var v: Vector2 = j.rede.r_vel if j.rede.mirando else j.vel_real
	if v.length() < 1.0: return Vector2.ZERO
	var prev := v.limit_length(6.5) * clampf(dist / 12.0, 0.25, 0.5)
	var p: Vector3 = j.P + Vector3(prev.x, 0, prev.y)
	if D.zona(p.x, p.z) != D.zona(j.P.x, j.P.z): return Vector2.ZERO
	if not j.fis.caminho_intercepta(e.p, p, minf(0.6, e.d.r)): return Vector2.ZERO
	return Vector2(p.x - e.p.x, p.z - e.p.z).normalized()

static func pensa(j, e, dt: float, dist: float, rumo: Vector2, spd: float) -> Vector2:
	e.cd2 -= dt; e.esp = maxf(0, e.esp - dt); e.festa = maxf(0, e.festa - dt)
	if e.festa > 0: spd *= 1.4
	var alto: bool = absf(j.P.y - e.p.y) < 2.0
	var n: Vector2 = Vector2.ZERO if dist < 1.8 and alto else j.fis.nav_dir(e.p.x, e.p.z)
	var vai: Vector2 = (n if n != Vector2.ZERO else rumo if dist > 1 else Vector2.ZERO) * spd
	if e.atk > 0: return andando_no_golpe(j, e, rumo)
	if e.dash > 0: # investida: carrinho, pneu
		e.dash -= dt
		if dist < e.d.r + 0.95 and alto: j.apanha(dano_de(j, e)); j.empurrao = rumo * -9.0; e.dash = 0
		return e.dir * (11.0 if e.k == "catador" else 8.5)
	if e.st > 0 or (e.k == "guindaste" and e.esp > 0): return Vector2.ZERO
	var atalho := intercepta(j, e, dist)
	if atalho != Vector2.ZERO: vai = atalho * spd
	if e.k == "catador" and e.hp < e.hpm * 0.45: # perdeu o carrinho: corre
		if not e.fase: e.fase = 1; j.cacos(e.p + Vector3(0, 0.6, 0), 10, ["ferro", "mad2"])
		vai *= 1.8
	if e.k == "viralata":
		e.ve_t -= dt
		if e.ve_t < 0 and not e.fase and dist > 5: # uiva e chama o bando, uma vez
			e.fase = 1; e.esp = 1.1; Som.toca("m1", 0.8, 1.7)
			for i in 2:
				if j.Z.size() < 18: var c = j.nasce_zumbi("viralata"); c.fase = 1
		if e.esp > 0: return Vector2.ZERO
	var v: bool = e.cd2 <= 0 and j.ve(e)
	var perto_: bool = dist < e.d.rg and alto
	if e.cd <= 0 and perto_ and not (e.k == "catador" and e.fase): comeca(e, 1); return Vector2.ZERO
	if e.k == "catador" and e.fase and e.cd <= 0 and dist < 1.6 and alto: comeca(e, 1); return Vector2.ZERO
	if v:
		match e.k:
			"vigia": if dist > 3 and dist < 13 and e.hp > e.hpm * 0.4: comeca(e, 2)
			"catador": if not e.fase and dist > 4 and dist < 15: comeca(e, 2)
			"viralata": if dist > 2.5 and dist < 7: comeca(e, 2)
			"garcom": if dist > 4 and dist < 15: comeca(e, 2)
			"dj":
				if dist < 6.5: comeca(e, 1)
				elif dist < 17: comeca(e, 2)
			"soldador": if dist > 2.5 and dist < 9: comeca(e, 2)
			"borracheiro": if dist > 4 and dist < 16: comeca(e, 2)
			"guindaste": if dist > 4 and dist < 14: comeca(e, 2)
		if e.atk > 0: return Vector2.ZERO
	if e.k == "catador" and not e.fase and e.cd <= 0 and dist > 3.5 and dist < 9 and alto and j.ve(e): e.dir = rumo; e.dash = 0.75; e.cd = 4.0; Som.toca("porta", 0.5, 1.6)
	if e.k == "borracheiro" and e.cd <= 0 and e.hp < e.hpm * 0.6 and dist > 3.5 and dist < 11 and alto and j.ve(e): e.dir = rumo; e.dash = 1.1; e.cd = 6.0; Som.toca("m0", 0.6, 0.7)
	if e.k == "garcom" and not e.esp and randf() < dt * 0.22 and dist > 4: e.esp = 1.6 # esconde atrás da bandeja
	if e.k == "dj" and e.cd <= 0 and randf() < dt * 0.25: # anima a galera
		e.esp = 1.2; e.cd = 3.0; j.anim("p_onda", e.p + Vector3(0, 0.1, 0), 12, 0.6, j.ROXO, 0.7, 0, 0, true)
		for q in j.Z: if q != e and q.p.distance_to(e.p) < 6: q.festa = 4.0
	if e.k == "dj" and e.esp > 0: return Vector2.ZERO
	return vai
static func comeca(e, q: int) -> void:
	e.act = q; e.atk = DUR[q - 1]; e.feito = false; e.cd = randf_range(1.1, 1.7); if q == 2: e.cd2 = randf_range(8.0, 12.0) if e.novo == "vigia" else randf_range(3.5, 6.0)
static func andando_no_golpe(j, e, rumo: Vector2) -> Vector2:
	var passou: float = 1 - e.atk / DUR[e.act - 1]
	if not e.feito and passou >= 0.62: e.feito = true; golpe(j, e)
	if e.k == "viralata" and e.act == 2 and passou > 0.45 and passou < 0.85: return rumo * 12.5
	if e.k == "garcom" and e.act == 1 and passou > 0.45 and passou < 0.7: return rumo * 5.0
	return Vector2.ZERO
static func dano_de(j, e) -> float: return e.d.dmg * 1.56 * (1 + minf(1.4, j.onda * 0.045))

static func tiro(j, e, tipo: String, vel_: float, d: float, ang := 0.0, alto := 0.65) -> void:
	var o: Vector3 = e.p + Vector3(0, e.d.h * alto, 0); var alvo_: Vector3 = j.P + Vector3(0, 1.15, 0); var r := (alvo_ - o).normalized().rotated(Vector3.UP, ang)
	var t := {k = "n", n = tipo, p = o + r * 0.8, v = r * vel_, g = 0.0, t = 0.0, d = d, foe = true, dono = e, voltou = false, pegou = false}
	if tipo == "garrafa": var tv := maxf(0.35, o.distance_to(alvo_) / vel_); t.g = 12.0; t.v.y += 12.0 * tv / 2
	if tipo == "pneu" or tipo == "fagulha": var h := Vector3(alvo_.x - o.x, 0, alvo_.z - o.z).normalized().rotated(Vector3.UP, ang); t.v = h * vel_; t.p = Vector3(e.p.x, e.p.y + (0.5 if tipo == "pneu" else 0.2), e.p.z) + h * 0.9
	j.tiros.append(t)
static func onda_de(j, e, raio: float, d: float, cor: Color, empurra := 0.0, pula := true) -> void:
	j.anim("p_onda", e.p + Vector3(0, 0.1, 0), raio * 2.3, 0.45, cor, 0.7, 0, 0, true); j.choca(e.p, raio / 5.0); j.treme = maxf(j.treme, 0.35)
	var dx: float = j.P.x - e.p.x; var dz: float = j.P.z - e.p.z; var q := sqrt(dx * dx + dz * dz)
	if q < raio and (not pula or j.P.y - e.p.y < 0.6): j.apanha(d); j.empurrao += Vector2(dx, dz) / maxf(q, 0.1) * empurra
static func golpe(j, e) -> void:
	var d := dano_de(j, e); var dx: float = j.P.x - e.p.x; var dz: float = j.P.z - e.p.z; var dist := sqrt(dx * dx + dz * dz); var alto: bool = absf(j.P.y - e.p.y) < 1.7
	var perto_: bool = dist < e.d.rg + 0.45 and alto
	match [e.k, e.act]:
		["vigia", 2]:
			if j.ve(e): j.ofusca = 1.6; Som.toca("faisca", 0.9, 0.7)
		["catador", 2]: tiro(j, e, "garrafa", 12, d * 0.8); Som.toca("carta", 0.8)
		["viralata", 2]:
			e.vy = 6.0
			if dist < 3.0 and alto: j.apanha(d)
		["garcom", 2]: tiro(j, e, "bandeja", 13, d * 0.6); Som.toca("carta", 0.9, 0.7)
		["dj", 1]: onda_de(j, e, 6.5, d, j.ROXO, 11.0, false); Som.toca("boom", 0.6, 1.6)
		["dj", 2]:
			for a in [-0.04, 0.09]: tiro(j, e, "vinil", 12, d * 0.6, a)
			Som.toca("carta", 0.8, 1.3)
		["soldador", 1]:
			Som.toca("faisca", 1, 0.5)
			for i in 6: j.tiros.append({k = "n", n = "fogo", p = e.p + Vector3(0, 1.1, 0), v = (j.P + Vector3(randf_range(-0.5, 0.5), 1.0 + randf_range(-0.3, 0.3), randf_range(-0.5, 0.5)) - e.p - Vector3(0, 1.1, 0)).normalized() * randf_range(6, 8), g = 0.0, t = -0.0, d = d * 0.2, foe = true, dono = e, voltou = false, pegou = false})
		["soldador", 2]:
			for a in [-0.4, -0.2, 0.0, 0.2, 0.4]: tiro(j, e, "fagulha", 9, d * 0.6, a)
			Som.toca("choque", 0.6, 1.4)
		["borracheiro", 2]: tiro(j, e, "pneu", 8.5, d); Som.toca("porta", 0.8, 0.8)
		["guindaste", 1]: onda_de(j, e, 4.8, d, D.c("laranja"), 7.0); Som.toca("boom", 1, 0.8)
		["guindaste", 2]: # ímã: puxa e depois fica aberto
			if dist < 15 and j.ve(e):
				j.empurrao = Vector2(-dx, -dz) / maxf(dist, 0.1) * minf(19.0, (dist - 2.0) * 4.0)
				j.raio_ima = [e, 0.45]; Som.toca("choque", 1, 0.6)
			e.esp = 2.6
		_:
			if perto_: j.apanha(d); if e.k == "borracheiro": j.empurrao += Vector2(dx, dz) / maxf(dist, 0.1) * 6.0

static func passo_tiro(j, p: Dictionary, dt: float, bateu: bool) -> void:
	p.p += p.v * dt # a gravidade já foi aplicada em passo_tiros
	var dx: float = p.p.x - j.P.x; var dz: float = p.p.z - j.P.z; var q := sqrt(dx * dx + dz * dz)
	var raio := 0.75 if p.n == "pneu" else 0.55
	var pega: bool = q < raio and p.p.y > j.P.y - 0.2 and p.p.y < j.P.y + 1.9
	if p.n == "pneu" or p.n == "fagulha": pega = q < raio and j.P.y - (p.p.y - 0.3) < 0.55 # dá para pular por cima
	if pega and not p.pegou: p.pegou = true; j.apanha(p.d); if p.n != "bandeja": p.t = 99
	match p.n:
		"bandeja":
			if not p.voltou and p.t > 0.9: p.voltou = true; p.pegou = false
			if p.voltou and is_instance_valid(p.dono) and not p.dono.morto:
				var volta: Vector3 = p.dono.p + Vector3(0, p.dono.d.h * 0.6, 0) - p.p; p.v = p.v.lerp(volta.normalized() * 13.0, 1 - exp(-dt * 8)); if volta.length() < 0.7: p.t = 99
			if p.t > 4: p.t = 99
		"fogo": if p.t > 0.65 or bateu: p.t = 99
		"garrafa":
			if bateu or p.p.y <= j.fis.chao(p.p.x, p.p.z, 0.1, p.p.y + 0.4, 0.3) + 0.12: p.t = 99; j.cacos(p.p, 8, ["verde"]); j.fx.append({k = "nv", p = p.p + Vector3(0, 0.2, 0), t = 0.0, l = 0.25}); Som.toca("o0", 0.4, 1.6); if q < 1.3 and not p.pegou: j.apanha(p.d * 0.6)
		_: if bateu or p.t > (3.0 if p.n != "fagulha" else 1.1): p.t = 99

# ---------- dano recebido: bandeja, máscara, peito aberto
static func recebe(j, e, d: float, testa: bool, bala: bool, p: Vector3) -> float:
	if e.k == "garcom" and e.esp > 0 and not testa and bala:
		j.anim("p_brilho", p, 0.8, 0.14, Color.WHITE, 0.8); Som.toca("o0", 0.3, 2.0); return 0.0
	if e.k == "soldador" and e.mascara > 0 and testa:
		e.mascara -= d; if e.mascara <= 0: j.cacos(p, 12, ["ferro", "preto"]); Som.toca("o1", 1, 0.8)
		return d * 0.3
	if e.k == "guindaste": d *= 2.0 if e.esp > 0 else 0.85
	if e.k == "borracheiro" and e.dash > 0: d *= 0.4
	return d

static func quadro(j, e) -> int:
	if e.q >= 0: return 20 if e.sem_cabeca and e.q < 0.14 else 16 if e.q < 0.14 else 17 if e.q < 0.3 else 18
	if e.atk > 0:
		var passou: float = 1 - e.atk / DUR[e.act - 1]
		return (4 + e.act * 4) + (0 if passou < 0.42 else 1 if passou < 0.62 else 2 if passou < 0.85 else 3)
	if e.dash > 0: return 19 if e.k == "borracheiro" else 9 + int(e.t * 12) % 2
	if e.esp > 0: return 19
	if e.fln > 0.2 and e.k != "guindaste": return 6 if e.fln > 0.45 else 7
	if (e.k == "catador" and e.fase) or (e.k == "soldador" and e.mascara <= 0): return 19
	if e.k == "vigia" and e.hp <= e.hpm * 0.4: return 19
	return int(e.wk) % 6
static func desenha(j, e, dt: float) -> void:
	var f: Dictionary = D.t.NOVOS[e.k]; var o: Vector3 = j.des.cam.global_position; var ya := atan2(o.x - e.p.x, o.z - e.p.z)
	var S: float = f.h * e.s; e.wk += dt * clampf(e.v.length(), 0.35, 6) * 2.7
	var n := quadro(j, e); var sx := 1.0; var sy := 1.0; var rz := 0.0
	if e.q < 0:
		if e.atk > 0 and 1 - e.atk / DUR[e.act - 1] < 0.42: sx = 0.97; sy = 1.04
		if e.pousa > 0: sx = 1 + e.pousa * 0.22; sy = 1 - e.pousa * 0.25
		if e.ent != null: n = 2 if e.ar else 8
		if n == 19 and (e.k in ["catador", "vigia", "soldador"]): sy = 1 + sin(e.wk * 2.4) * 0.035; rz = sin(e.wk * 1.2) * 0.06
	var atacando: bool = e.atk > 0 and 1 - e.atk / DUR[e.act - 1] < 0.62
	var pisca: float = (sin(e.t * 40) * 0.5 + 0.5) * 0.28 if atacando else 0.0
	var cor := Color(0.95, 1.5, 0.7) if e.acido > 0 else Color(1.3, 0.85, 1.25) if e.festa > 0 else Color(1.02, 1.02, 1)
	var r := Desenho.trs(e.p, Vector3(0, ya, rz), Vector3(S * sx, S * sy, 1))
	j.placa(int(f.b) + n, r * Desenho.trs(Vector3(0, 0.468, 0), Vector3.ZERO, Vector3(1, 1, 0.004)), cor, 0.66, e.lado, maxf(e.fl * 0.85, pisca), e.fim_el * 10 + clampf((e.q - 0.55) / 0.43, 0, 0.99) if e.q > 0.55 else 0.0)
	j.estados(e)
	j.des.figura(Vector3(e.p.x, j.fis.chao(e.p.x, e.p.z, 0.1, e.p.y, 0.3) + 0.07, e.p.z), f.alt * 0.78, "sombra", Color(0.1, 0.03, 0.12), 0.42, 0, true)

static func desenha_tiro(j, p: Dictionary) -> void:
	var ef: Dictionary = D.t.NOVOS._ef; var o: Vector3 = j.des.cam.global_position; var ya := atan2(o.x - p.p.x, o.z - p.p.z)
	var tam: float = {garrafa = 0.75, bandeja = 0.95, vinil = 0.8, fogo = 0.45 + p.t * 1.6, fagulha = 0.7, pneu = 1.15}[p.n]
	var giro: float = 0.0 if p.n == "fogo" else p.t * (4.0 if p.n == "bandeja" else 11.0)
	var nome: String = "fogo" if p.n == "fogo" else p.n
	j.placa(int(ef[nome]), Desenho.trs(p.p, Vector3(0, ya, -giro), Vector3(tam, tam * (0.55 if p.n == "bandeja" else 1.0), 0.01)), Color.WHITE, 0.8, 1, 0.0)
	if p.n in ["fogo", "fagulha"]: j.des.acende(p.p, 4.0, Color(1, 0.55, 0.15), 1.2)
