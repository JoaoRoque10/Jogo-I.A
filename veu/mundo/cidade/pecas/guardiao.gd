@tool
extends StaticBody3D
## Guardião de pedra. Origem no piso, frente em +Z e altura de 4,20 m.

const BASE := Color("524f51")
const SOMBRA := Color("363640")
const PEDRA := Color("727174")
const BORDA := Color("929091")
const OURO := Color("b48a50")
const ESCURO := Color("202127")

var _malha := SurfaceTool.new()


func _ready() -> void:
	_malha.begin(Mesh.PRIMITIVE_TRIANGLES)
	_pedestal()
	_armadura()
	_elmo()
	_martelo()
	for lado: int in [-1, 1]:
		_braco(lado)
	_malha.index()
	var acabamento := StandardMaterial3D.new()
	acabamento.vertex_color_use_as_albedo = true
	acabamento.vertex_color_is_srgb = true
	acabamento.roughness = 0.93
	var escultura := MeshInstance3D.new()
	escultura.name = "Escultura"
	escultura.mesh = _malha.commit()
	escultura.material_override = acabamento
	add_child(escultura)
	_malha.clear()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(2.32, 4.2, 2.06)
	var limite := CollisionShape3D.new()
	limite.position.y = 2.1
	limite.shape = caixa
	add_child(limite)


func _pedestal() -> void:
	_bloco(Vector3(0, 0.08, 0), Vector3(2.32, 0.16, 2.06), BASE)
	_bloco(Vector3(0, 0.21, 0), Vector3(2.22, 0.10, 1.96), BORDA, 0.91)
	_bloco(Vector3(0, 0.41, 0), Vector3(2.00, 0.30, 1.78), PEDRA)
	_bloco(Vector3(0, 0.58, 0), Vector3(2.10, 0.04, 1.88), OURO)
	_bloco(Vector3(0, 0.675, 0), Vector3(2.30, 0.15, 2.04), BORDA)
	_bloco(Vector3(0, 0.41, 0.90), Vector3(0.23, 0.23, 0.04), BASE, 1, PI/4)
	_bloco(Vector3(0, 0.41, 0.93), Vector3(0.14, 0.14, 0.035), OURO, 1, PI/4)


func _armadura() -> void:
	# Manto, couraça e saiote de placas sobrepostas.
	_bloco(Vector3(0, 1.99, -0.43), Vector3(1.77, 2.42, 0.68), SOMBRA, 0.84)
	_bloco(Vector3(0, 2.70, 0), Vector3(1.13, 1.12, 0.91), PEDRA, 1.37)
	_bloco(Vector3(0, 1.80, 0), Vector3(1.61, 0.69, 1.14), BASE, 0.81)
	_bloco(Vector3(0, 2.15, 0), Vector3(1.37, 0.18, 1.14), SOMBRA)
	_bloco(Vector3(0, 2.16, 0.576), Vector3(0.24, 0.24, 0.06), OURO, 1, PI/4)
	for lado: int in [-1, 1]:
		_bloco(Vector3(0.51*lado, 0.92, 0.08), Vector3(0.61, 0.34, 1.04), BASE, 0.83)
		_bloco(Vector3(0.49*lado, 1.27, 0), Vector3(0.46, 0.59, 0.58), PEDRA, 1.15)
		_bloco(Vector3(0.49*lado, 1.19, 0), Vector3(0.54, 0.07, 0.68), BORDA)
		for i in 3:
			_bloco(Vector3(0.52*lado, 1.59+0.18*i, 0.39), Vector3(0.57, 0.22, 0.35), PEDRA, 0.87, 0.11*lado)


func _elmo() -> void:
	_bloco(Vector3(0, 3.44, 0.045), Vector3(0.93, 0.73, 0.86), BASE, 0.90)
	_bloco(Vector3(0, 3.58, 0.38), Vector3(0.75, 0.23, 0.28), ESCURO)
	_bloco(Vector3(0, 3.73, 0.065), Vector3(0.99, 0.19, 1.0), PEDRA, 0.96)
	_bloco(Vector3(0, 3.675, 0.07), Vector3(1.02, 0.047, 1.01), OURO)
	_bloco(Vector3(0, 3.96, 0.06), Vector3(0.95, 0.28, 0.94), PEDRA, 0.70)
	_bloco(Vector3(0, 4.15, 0.06), Vector3(0.67, 0.10, 0.66), BORDA, 0.42)
	_bloco(Vector3(0, 3.81, 0.36), Vector3(0.11, 0.56, 0.49), OURO, 0.66)
	_bloco(Vector3(0, 3.47, 0.48), Vector3(0.21, 0.29, 0.29), BORDA, 0.56)
	for lado: int in [-1, 1]:
		_bloco(Vector3(0.36*lado, 3.43, 0.32), Vector3(0.25, 0.46, 0.44), PEDRA, 0.94, -0.14*lado)
		_bloco(Vector3(0.25*lado, 3.06, 0.53), Vector3(0.10, 0.58, 0.18), BASE, 2.9, -0.21*lado)
		_bloco(Vector3(0.18*lado, 3.29, 0.62), Vector3(0.39, 0.14, 0.16), BORDA, 1, -0.39*lado)
	_bloco(Vector3(0, 3.01, 0.61), Vector3(0.10, 0.63, 0.22), PEDRA, 2.8)
	_bloco(Vector3(0, 2.89, 0.62), Vector3(0.21, 0.07, 0.26), OURO)


func _martelo() -> void:
	_bloco(Vector3(0, 1.05, 0.757), Vector3(0.86, 0.60, 0.46), BASE)
	for lado: int in [-1, 1]:
		_bloco(Vector3(lado*0.4, 1.05, 0.76), Vector3(0.16, 0.60, 0.51), BORDA)
	_bloco(Vector3(0, 1.05, 0.99), Vector3(0.24, 0.24, 0.05), OURO, 1, PI/4)
	_bloco(Vector3(0, 1.92, 0.76), Vector3(0.20, 1.22, 0.20), SOMBRA)
	for y in [1.4, 2.29]:
		_bloco(Vector3(0, y, 0.76), Vector3(0.27, 0.09, 0.27), OURO)


func _braco(lado: int) -> void:
	_bloco(Vector3(0.84*lado, 2.75, 0), Vector3(0.48, 0.76, 0.64), BASE)
	_bloco(Vector3(0.78*lado, 3.00, 0), Vector3(0.74, 0.32, 0.99), PEDRA, 0.83)
	_bloco(Vector3(0.78*lado, 3.15, 0), Vector3(0.70, 0.07, 0.94), OURO)
	_bloco(Vector3(0.78*lado, 3.29, 0), Vector3(0.71, 0.24, 0.97), BORDA, 0.46)
	_bloco(Vector3(0.79*lado, 2.57, 0.36), Vector3(0.46, 0.47, 0.78), PEDRA, 1, 0.13*lado)
	_bloco(Vector3(0.53*lado, 2.56, 0.66), Vector3(0.56, 0.43, 0.43), BASE)
	_bloco(Vector3(0.42*lado, 2.56, 0.67), Vector3(0.11, 0.48, 0.47), BORDA)
	_bloco(Vector3(0.19*lado, 2.56, 0.76), Vector3(0.37, 0.35, 0.38), PEDRA)
	for i in 3:
		_bloco(Vector3((0.07+0.11*i)*lado, 2.56, 0.93), Vector3(0.10, 0.24, 0.10), BORDA)


# Prisma chanfrado com estreitamento opcional no topo. Uma só superfície por estátua.
func _bloco(p: Vector3, tam: Vector3, cor: Color, topo := 1.0, giro := 0.0) -> void:
	var perfil := [Vector2(-0.64,-1),Vector2(0.64,-1),Vector2(1,-0.64),Vector2(1,0.64),
		Vector2(0.64,1),Vector2(-0.64,1),Vector2(-1,0.64),Vector2(-1,-0.64)]
	var rot := Basis(Vector3.BACK, giro)
	var altura := rot * Vector3.UP * tam.y * 0.5
	var vertices := PackedVector3Array()
	for v: Vector2 in perfil:
		vertices.append(rot * Vector3(v.x*tam.x, 0, v.y*tam.z) * 0.5)
	_malha.set_color(cor)
	for i in 8:
		var a := vertices[i]
		var b := vertices[(i+1)%8]
		var baixo := p - altura
		var alto := p + altura
		_face(baixo, baixo+b, baixo+a)
		_face(alto, alto+a*topo, alto+b*topo)
		_face(baixo+a, baixo+b, alto+b*topo)
		_face(baixo+a, alto+b*topo, alto+a*topo)


func _face(a: Vector3, b: Vector3, c: Vector3) -> void:
	_malha.set_normal((c-a).cross(b-a).normalized())
	_malha.add_vertex(a)
	_malha.add_vertex(b)
	_malha.add_vertex(c)
