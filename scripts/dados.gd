extends Node
## Tabelas do jogo (armas, inimigos, portas, colisão, navegação), lidas de dados/dados.json.
const CASSINO := preload("res://scripts/cassino.gd")
const GERADOR := preload("res://scripts/gerador.gd")
const LAB = preload("res://scripts/laboratorio.gd")
const CARRO = preload("res://scripts/carro.gd")
const E := 1.15 # quanto o mundo é mais largo que o desenho original (só na horizontal)
var t: Dictionary
var col: Array[PackedFloat32Array] = []
var vida := Vector2(-6.5 * E, 23.2) # máquina de Vida extra, no Pátio # x0 x1 y0 y1 z0 z1
const VIDA_EXTRA := false # máquina de vida extra desativada por enquanto
var camada := {}
var nav_h: PackedFloat32Array
var nav2: PackedFloat32Array # altura do andar de cima, onde existe
var NX := 0
var NZ := 0
var OX := 0.0
var OZ := 0.0
func _ready() -> void:
	t = JSON.parse_string(FileAccess.get_file_as_string("res://dados/dados.json"))
	_alarga()
	for c in t.COL: col.append(PackedFloat32Array(c))
	if VIDA_EXTRA: col.append(PackedFloat32Array([vida.x - 0.6, vida.x + 0.6, 0, 2.2, vida.y - 0.45, vida.y + 0.45]))
	for i in t.texturas.size(): camada[t.texturas[i]] = i
	nav_h = PackedFloat32Array(t.NAV.h); NX = int(t.NAV.NX); NZ = int(t.NAV.NZ); OX = t.NAV.N0X; OZ = t.NAV.N0Z
	CASSINO.solidos(self)
	GERADOR.solidos(self)
	LAB.solidos(self)
	for p in [Vector2(2.5, 40.8), Vector2(3.6, 40.8)]: # cemitério: vão de 70 cm entre túmulos, o zumbi entalava
		nav_h[clampi(floori(p.y / E - OZ), 0, NZ - 1) * NX + clampi(floori(p.x / E - OX), 0, NX - 1)] = 2.0
func _esc(a: Array, idx: Array) -> void: for i in idx: a[i] *= E
func _alarga() -> void:
	for c in t.COL: _esc(c, [0, 1, 4, 5])
	for r in t.ZR: _esc(r, [0, 1, 2, 3])
	for d in t.DOORS: _esc(d.g, [0, 1, 2])
	for q in t.BOXSPOT + t.MUNI + t.PPOS + t.MANH: _esc(q, [0, 1])
	for q in [t.PAPX, t.FOGO, t.TELE, t.TORRE, t.ALTAR, t.RADIO]: _esc(q, [0, 1])
	for z in t.ENTR: for b in z: _esc(b, [1, 2, 3, 4])
	for l in t.luz_on + t.luz_off: _esc(l, [0, 2, 3])
func cor(a: Array) -> Color: return Color(a[0], a[1], a[2])
func c(n: String) -> Color: return cor(t.C[n])
func hexa(n) -> Color: return Color.hex((int(n) << 8) | 255)
func zona(x: float, z: float) -> int:
	for i in 8: var r: Array = t.ZR[i]; if x >= r[0] and x < r[1] and z >= r[2] and z < r[3]: return i
	return -1
