extends RefCounted
## As caixas antigas continuam no movimento/navegação, mas não bloqueiam tiros no vazio.
## Transformações das instâncias em dados/instancias_off.bin (mesmas da cena mapa.scn).
## O índice é o da caixa em dados/dados.json; -1 indica veículo sem caixa própria.
const INSTANCIAS := [
	["police", 18, Transform3D(Basis(Vector3(3.7736051, 0, -2.0615299), Vector3(0, 4.3000002, 0), Vector3(2.0615299, -0, 3.7736051)), Vector3(8, 0, 17.200001))],
	["ambulance", 19, Transform3D(Basis(Vector3(1.4189507, 0, -4.2704306), Vector3(0, 4.5, 0), Vector3(4.2704306, -0, 1.4189507)), Vector3(-10.9, 0, 18))],
	["taxi", 20, Transform3D(Basis(Vector3(-1.2608293, 0, -3.6905704), Vector3(0, 3.9000001, 0), Vector3(3.6905704, -0, -1.2608293)), Vector3(-4.5999999, 0, 5.9000001))],
	["sedan", -1, Transform3D(Basis(Vector3(-0.69390869, 0.23385963, -3.8306396), Vector3(0.041684557, 3.892982, 0.23011458), Vector3(3.8375452, -0, -0.69515961)), Vector3(21.6, 2.45, 5.0999999))],
	["van", 62, Transform3D(Basis(Vector3(3.8684561, 0, -1.6355571), Vector3(0, 4.1999998, 0), Vector3(1.6355571, -0, 3.8684561)), Vector3(19.5, 0, 13.5))],
	["hatchback_sports", 63, Transform3D(Basis(Vector3(3.6858468, 0, 2.0135872), Vector3(-0, 4.1999998, 0), Vector3(-2.0135872, -0, 3.6858468)), Vector3(22, 0, -7.5))],
	["garbage_truck", 56, Transform3D(Basis(Vector3(0.0042205318, 0, -5.2999983), Vector3(0, 5.3000002, 0), Vector3(5.2999983, -0, 0.0042205318)), Vector3(20.5, 0, 5))],
	["firetruck", 57, Transform3D(Basis(Vector3(5.689743, 0, -0.34179485), Vector3(0, 5.6999998, 0), Vector3(0.34179485, -0, 5.689743)), Vector3(29.5, 0, 12.5))],
	["delivery", 58, Transform3D(Basis(Vector3(-0.25575587, 0, 5.1937065), Vector3(0, 5.1999998, -0), Vector3(-5.1937065, -0, -0.25575587)), Vector3(27, 0, -2.5))],
]
static func prepara(escala: float) -> Array:
	var lista := []
	var mundo := Transform3D(Basis.from_scale(Vector3(escala, 1.0, escala)), Vector3.ZERO)
	for v in INSTANCIAS:
		var malha: Mesh = load("res://assets/malhas/%s.res" % v[0])
		var t: Transform3D = mundo * v[2]
		var inv := t.affine_inverse()
		var tri: TriangleMesh = malha.generate_triangle_mesh()
		if tri == null: continue # caixa antiga mantém o bloqueio se não houver geometria
		lista.append({nome = v[0], caixa = v[1], tri = tri, t = t, inv = inv, aabb = malha.get_aabb()})
	return lista

static func raio(v: Dictionary, o: Vector3, d: Vector3, alcance: float) -> Array:
	var a: Vector3 = v.inv * o
	var b: Vector3 = v.inv * (o + d * alcance)
	if v.aabb.intersects_segment(a, b) == null: return []
	var hit: Dictionary = v.tri.intersect_segment(a, b)
	if hit.is_empty(): return []
	var p: Vector3 = v.t * hit.position
	var n: Vector3 = (v.inv.basis.transposed() * hit.normal).normalized()
	if n.dot(d) > 0: n = -n
	return [(p - o).dot(d), n]
