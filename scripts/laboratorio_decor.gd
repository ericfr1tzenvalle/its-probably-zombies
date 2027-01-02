class_name LabDecor
extends RefCounted
## Cenas decorativas para a sala redonda procedural. O pivô coincide com a
## parede; a face pintada aponta em +Z local. Não altera colisão nem navegação.
const PASTA := "res://assets/lab/decor/cenas/"

## A sala usa ângulo de pol(): 0 aponta +X, 90 aponta +Z. Altura é o centro em metros.
## Retorna a instância para ajuste fino. O recuo mantém a peça dentro da parede
## curva, inclusive nas pontas de uma face plana relativamente larga.
static func parede(sala: Node3D, nome: String, graus: float, altura: float, raio := 11.5, escala := 1.0) -> Node3D:
	if sala == null or raio <= 0.0 or escala <= 0.0:
		push_warning("LabDecor: sala, raio ou escala inválidos")
		return null
	var caminho := PASTA + nome + ".tscn"
	if not ResourceLoader.exists(caminho):
		push_warning("LabDecor: asset inexistente: " + nome)
		return null
	var cena: PackedScene = load(caminho)
	var no: Node3D = cena.instantiate()
	var medida: Vector3 = no.get_meta("dimensoes_m", Vector3.ONE)
	var meia_largura := medida.x * escala * 0.5
	if meia_largura >= raio:
		no.free()
		push_warning("LabDecor: asset maior que o raio da sala")
		return null
	var ang := deg_to_rad(graus)
	var radial := Vector3(cos(ang), 0, sin(ang))
	var r := sqrt(raio * raio - meia_largura * meia_largura) - 0.012
	no.position = radial * r + Vector3.UP * altura
	no.rotation.y = atan2(-radial.x, -radial.z)
	no.scale = Vector3.ONE * escala
	sala.add_child(no)
	return no

## Placa/relevo no teto: face +Z local volta para baixo, sem colisão.
## x,z são coordenadas locais da sala; altura é a superfície do teto.
static func teto(sala: Node3D, nome: String, x: float, z: float, altura: float, graus := 0.0, escala := 1.0) -> Node3D:
	if sala == null or escala <= 0.0:
		return null
	var caminho := PASTA + nome + ".tscn"
	if not ResourceLoader.exists(caminho):
		push_warning("LabDecor: asset inexistente: " + nome)
		return null
	var cena: PackedScene = load(caminho)
	var no: Node3D = cena.instantiate()
	no.position = Vector3(x, altura - 0.012, z)
	no.basis = (Basis(Vector3.UP, deg_to_rad(graus)) * Basis(Vector3.RIGHT, PI / 2.0)).scaled(Vector3.ONE * escala)
	sala.add_child(no)
	return no
