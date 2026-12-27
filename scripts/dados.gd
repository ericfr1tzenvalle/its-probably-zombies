extends Node
## Tabelas do jogo (armas, inimigos, portas, colisão, navegação), lidas de dados/dados.json.
var t: Dictionary
var col: Array[PackedFloat32Array] = [] # x0 x1 y0 y1 z0 z1
var camada := {}
var nav_h: PackedFloat32Array
var NX := 0
var NZ := 0
var OX := 0.0
var OZ := 0.0
func _ready() -> void:
	t = JSON.parse_string(FileAccess.get_file_as_string("res://dados/dados.json"))
	for c in t.COL: col.append(PackedFloat32Array(c))
	for i in t.texturas.size(): camada[t.texturas[i]] = i
	nav_h = PackedFloat32Array(t.NAV.h); NX = int(t.NAV.NX); NZ = int(t.NAV.NZ); OX = t.NAV.N0X; OZ = t.NAV.N0Z
func cor(a: Array) -> Color: return Color(a[0], a[1], a[2])
func c(n: String) -> Color: return cor(t.C[n])
func hexa(n) -> Color: return Color.hex((int(n) << 8) | 255)
func zona(x: float, z: float) -> int:
	for i in 8: var r: Array = t.ZR[i]; if x >= r[0] and x < r[1] and z >= r[2] and z < r[3]: return i
	return -1
