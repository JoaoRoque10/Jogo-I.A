@tool
extends StaticBody3D
## Portão fechado. Origem na soleira, frente em +Z e largura de 15 m.

const PEDRA := Color("545763")
const BORDA := Color("777680")
const FUNDO := Color("282733")
const FERRO := Color("33343e")
const BRONZE := Color("a57441")
const FRISO := Color("d6a55a")

var _formas: Array[Transform3D] = []
var _cores := PackedColorArray()


func _ready() -> void:
	_bloco(Vector3(0, 3.8, -0.23), Vector3(6.4, 7.6, 0.3), FUNDO)
	for lado in [-1, 1]:
		_folha(lado)
		_pilar(lado)
		_braseiro(lado * 4.1)
	_coroa()
	_montar_blocos()


func _folha(lado: int) -> void:
	var madeiras := [Color("633c30"), Color("583127"), Color("744632")]
	for i in 8:
		_bloco(Vector3(lado * (0.2 + 0.4*i), 3.8, -0.045), Vector3(0.38, 7.6, 0.15), madeiras[i%3])
	for x in [0.17, 2.95]:
		_bloco(Vector3(lado*x, 3.8, 0.07), Vector3(0.26, 7.6, 0.12), FERRO)
		_bloco(Vector3(lado*x, 3.8, 0.14), Vector3(0.065, 7.6, 0.04), BRONZE)
	for y in [0.4, 1.36, 6.24, 7.2]:
		_bloco(Vector3(1.58*lado, y, 0.11), Vector3(3.06, 0.34, 0.14), FERRO)
		for x in [0.57, 1.64, 2.69]:
			_bloco(Vector3(lado*x, y, 0.2), Vector3(0.16, 0.16, 0.08), FRISO, 45)
	# Losango bipartido que se separa com as duas folhas.
	for sinal in [-1, 1]:
		var centro := Vector3(lado*1.37, 3.8 + sinal*1.2, 0.14)
		var angulo: float = -45.0 * sinal * lado
		_bloco(centro, Vector3(3.52, 0.4, 0.14), BRONZE, angulo)
		_bloco(centro + Vector3(0, 0, 0.075), Vector3(3.5, 0.09, 0.04), FRISO, angulo)
	for i in 3:
		var largura := 1.05 - i*0.33
		_bloco(Vector3(0.87*lado, 3.8, 0.14 + i*0.045), Vector3(largura, largura, 0.08), [BRONZE, FERRO, FRISO][i], 45)


func _pilar(lado: int) -> void:
	var x := lado * 4.1
	# Muro recuado. As fiadas se prolongam atrás dos pilares.
	for i in 8:
		_bloco(Vector3(lado*6.15, 0.4 + 0.8*i, -0.37), Vector3(2.7, 0.78, 1.55), PEDRA if i%2 else PEDRA.darkened(0.1))
	_bloco(Vector3(lado*6.15, 6.48, -0.37), Vector3(2.7, 0.24, 1.73), BORDA)
	_bloco(Vector3(x, 0.6, 0), Vector3(2.3, 1.2, 2.25), PEDRA)
	_bloco(Vector3(x, 1.3, 0), Vector3(2.37, 0.26, 2.32), BORDA)
	_bloco(Vector3(x, 4.85, 0), Vector3(1.91, 7, 1.77), PEDRA)
	_bloco(Vector3(x, 5.06, 0.9), Vector3(1.18, 6.8, 0.1), FUNDO)
	for dx in [-0.66, 0.66]:
		_bloco(Vector3(x+dx, 4.85, 0.93), Vector3(0.17, 7, 0.21), BORDA)
	_bloco(Vector3(x, 5.13, 0.99), Vector3(0.13, 4.4, 0.12), BRONZE)
	for y in [4.55, 6.85]:
		_bloco(Vector3(x, y, 1.05), Vector3(0.84, 0.84, 0.17), BRONZE, 45)
		_bloco(Vector3(x, y, 1.14), Vector3(0.59, 0.59, 0.12), FERRO, 45)
		_bloco(Vector3(x, y, 1.21), Vector3(0.28, 0.28, 0.1), FRISO, 45)
	for i in 4:
		var largura := 2.34 - i*0.31
		_bloco(Vector3(x, 8.25 + i*0.39, 0), Vector3(largura, 0.39, largura), BORDA if i%2 == 0 else PEDRA)


func _coroa() -> void:
	_bloco(Vector3(0, 8.01, 0), Vector3(6.44, 0.94, 1.62), PEDRA)
	_bloco(Vector3(0, 7.54, 0.15), Vector3(6.46, 0.2, 1.66), BRONZE)
	for i in 4:
		_bloco(Vector3(0, 8.72 + 0.5*i, 0), Vector3(6.65 - 1.65*i, 0.5, 1.52), PEDRA if i%2 else BORDA)
	_bloco(Vector3(0, 9.0, 0.89), Vector3(2.61, 2.61, 0.49), FERRO, 45)
	_bloco(Vector3(0, 9.0, 1.16), Vector3(2.11, 2.11, 0.16), BRONZE, 45)
	_bloco(Vector3(0, 9.0, 1.28), Vector3(1.64, 1.64, 0.16), FUNDO, 45)
	_bloco(Vector3(0, 9.0, 1.38), Vector3(0.86, 0.86, 0.16), FRISO, 45)


func _braseiro(x: float) -> void:
	_bloco(Vector3(x, 0.18, 1.76), Vector3(1.13, 0.43, 1.13), PEDRA)
	_bloco(Vector3(x, 0.97, 1.76), Vector3(0.72, 1.32, 0.72), FERRO)
	_bloco(Vector3(x, 1.42, 1.76), Vector3(0.84, 0.2, 0.84), BRONZE)
	_cone(Vector3(x, 1.77, 1.79), 0.46, 0.68, 0.54, FERRO)
	_cone(Vector3(x, 2.05, 1.79), 0.68, 0.67, 0.13, BRONZE)
	for i in 5:
		var pos := Vector3(x + (i-2)*0.195, 2.34, 1.8 + 0.22*(i%2))
		_cone(pos, 0.25, 0.01, [0.65, 0.85, 1.34, 0.73, 0.92][i], Color("ffed9d") if i%2 else Color("ff7729"), true)
	var luz := OmniLight3D.new()
	luz.light_color = Color("ffa54a")
	luz.light_energy = 2.6
	luz.omni_range = 5.3
	luz.position = Vector3(x, 2.73, 2.18)
	add_child(luz)


func _cone(pos: Vector3, base: float, topo: float, altura: float, cor: Color, chama := false) -> void:
	var forma := CylinderMesh.new()
	forma.radial_segments = 7
	forma.rings = 0
	forma.bottom_radius = base
	forma.top_radius = topo
	forma.height = altura
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	if chama:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	forma.material = mat
	var peca := MeshInstance3D.new()
	peca.mesh = forma
	peca.position = pos
	add_child(peca)


func _bloco(pos: Vector3, tamanho: Vector3, tinta: Color, graus := 0.0) -> void:
	var base := Basis(Vector3.BACK, deg_to_rad(graus)) * Basis.from_scale(tamanho)
	_formas.append(Transform3D(base, pos))
	_cores.append(tinta)


func _montar_blocos() -> void:
	# Uma única malha instanciada para a alvenaria, as tábuas e a ferragem.
	var tinta := StandardMaterial3D.new()
	tinta.vertex_color_use_as_albedo = true
	tinta.vertex_color_is_srgb = true
	var bloco := BoxMesh.new()
	bloco.material = tinta
	var lotes := MultiMesh.new()
	lotes.transform_format = MultiMesh.TRANSFORM_3D
	lotes.use_colors = true
	lotes.mesh = bloco
	lotes.instance_count = _formas.size()
	for i in _formas.size():
		lotes.set_instance_transform(i, _formas[i])
		lotes.set_instance_color(i, _cores[i])
	var conjunto := MultiMeshInstance3D.new()
	conjunto.multimesh = lotes
	add_child(conjunto)
