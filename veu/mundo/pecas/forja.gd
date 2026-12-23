@tool
extends StaticBody3D
## Casa de empena alta e forja de pátio. +Z aponta para a porta.
## Colisões e pontos de luz permanecem editáveis na cena.

const VIGA := "42271e"
const TABUA := "825032"
const FERRO := "292936"
const COBRE := "bc8044"
const PEDRA := ["706566", "625b5a", "86766a", "716963", "625958"]
const ARDOSIA := ["364252", "4b5464", "414858", "353d4b", "3e4553"]

var _lote := SurfaceTool.new()
var _aceso := SurfaceTool.new()
var _formas := {}


func _ready() -> void:
	_formas["bloco"] = BoxMesh.new().get_mesh_arrays()
	_formas["empena"] = PrismMesh.new().get_mesh_arrays()
	for tipo in ["tora", "ponta"]:
		var forma := CylinderMesh.new()
		forma.radial_segments = 9
		forma.rings = 0
		forma.top_radius = 0.055 if tipo == "ponta" else 0.5
		_formas[tipo] = forma.get_mesh_arrays()
	_lote.begin(Mesh.PRIMITIVE_TRIANGLES)
	_aceso.begin(Mesh.PRIMITIVE_TRIANGLES)
	_alvenaria()
	_fachada()
	_concluir("Abrigo", _lote)
	_telhado()
	_concluir("Cobertura", _lote)
	_oficina()
	_concluir("Oficina", _lote)
	_concluir("Incandescencia", _aceso, true)
	_formas.clear()


# Agrupa as primitivas numa malha por conjunto, sem um nó por telha ou pedra.
func _peca(pos: Vector3, tam: Vector3, tom: String, giro := Vector3.ZERO, forma := "bloco", acesa := false) -> void:
	var dados: Array = _formas[forma]
	var vertices: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var normais: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
	var lote := _aceso if acesa else _lote
	var rot := Basis.from_euler(giro)
	var cor := Color(tom)
	for indice in indices:
		lote.set_color(cor)
		lote.set_normal(rot * (normais[indice] / tam).normalized())
		lote.add_vertex(pos + rot * (vertices[indice] * tam))


func _concluir(rotulo: String, lote: SurfaceTool, acesa := false) -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.95
	if acesa:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var parte := MeshInstance3D.new()
	parte.name = rotulo
	lote.index()
	parte.mesh = lote.commit()
	parte.material_override = mat
	add_child(parte)
	lote.clear()
	lote.begin(Mesh.PRIMITIVE_TRIANGLES)


func _alvenaria() -> void:
	_peca(Vector3(0, 1.5, 0), Vector3(8, 3, 6), "9d8262")
	_peca(Vector3(0, 4.4, 0), Vector3(8, 2.8, 6), "6b4630", Vector3.ZERO, "empena")
	for lado in [-1, 1]:
		for i in 3:
			for j in 8:
				_peca(Vector3(j-3.5, 0.13+i*0.26, lado*3), Vector3(0.98, 0.25, 0.2), PEDRA[(i+j*3)%5])
			for j in 6:
				_peca(Vector3(lado*4, 0.13+i*0.26, j-2.5), Vector3(0.2, 0.25, 0.98), PEDRA[(i*2+j)%5])
		for altura in [0.84, 2.86]:
			_peca(Vector3(0, altura, lado*3), Vector3(8.2, 0.19, 0.26), VIGA)
			_peca(Vector3(lado*4, altura, 0), Vector3(0.24, 0.19, 6), VIGA)
		for x in [-3.93, -1.14, 1.14, 3.93]:
			_peca(Vector3(x, 1.5, lado*3), Vector3(0.26, 3, 0.27), VIGA)
			_peca(Vector3(x, 0.94, lado*3), Vector3(0.29, 0.19, 0.31), FERRO)
		_peca(Vector3(0, 4.27, lado*3.05), Vector3(0.23, 2.76, 0.21), VIGA)
		for sinal in [-1, 1]:
			_peca(Vector3(sinal*1.07, 3.64, lado*3.05), Vector3(2.57, 0.2, 0.2), VIGA, Vector3(0, 0, sinal*0.59))
			_peca(Vector3(lado*4, 1.52, sinal*1.18), Vector3(0.23, 3.05, 0.2), TABUA)


func _fachada() -> void:
	_peca(Vector3(0, 1.28, 3.13), Vector3(1.99, 2.56, 0.1), "221b1d")
	for i in 7:
		_peca(Vector3((i-3)*0.252, 1.21, 3.19), Vector3(0.241, 2.42, 0.08), TABUA)
	for y in [0.38, 2.03]:
		_peca(Vector3(0, y, 3.25), Vector3(1.78, 0.145, 0.07), FERRO)
		for x in [-0.71, 0.71]:
			_peca(Vector3(x, y, 3.3), Vector3.ONE*0.075, COBRE)
	_peca(Vector3(0.55, 1.18, 3.3), Vector3(0.16, 0.19, 0.16), COBRE)
	_peca(Vector3(0, 2.59, 3.17), Vector3(2.58, 0.25, 0.36), VIGA)
	# Losango de cobre na empena.
	for i in 4:
		var ang := PI/4 + i*PI/2
		var pos := Vector3(0, 4.17, 3.21) + Vector3(-sin(ang), cos(ang), 0)*0.47
		_peca(pos, Vector3(1.04, 0.1, 0.1), COBRE, Vector3(0, 0, ang))
	for x in [-2.54, 2.54]:
		_peca(Vector3(x, 1.82, 3.06), Vector3(1.54, 1.51, 0.18), VIGA)
		for a in [-1, 1]:
			for b in [-1, 1]:
				_peca(Vector3(x+a*0.31, 1.82+b*0.31, 3.16), Vector3(0.52, 0.53, 0.03), "ffbd63", Vector3.ZERO, "bloco", true)
			_peca(Vector3(x, 1.82+a*0.76, 3.13), Vector3(1.83, 0.13, 0.36), TABUA)
	_peca(Vector3(1.24, 2.55, 3.39), Vector3(0.1, 0.09, 0.83), FERRO)
	_peca(Vector3(1.24, 2.13, 3.68), Vector3(0.31, 0.47, 0.31), "ffda83", Vector3.ZERO, "bloco", true)
	for y in [1.86, 2.4]:
		_peca(Vector3(1.24, y, 3.68), Vector3(0.46, 0.14, 0.46), FERRO)
	for fileira in 4:
		for i in (7-fileira):
			var x := -2.8 + (i-3+0.5*fileira)*0.31
			var y := 0.16+fileira*0.277
			_peca(Vector3(x, y, 3.57), Vector3(0.31, 1.06, 0.31), VIGA, Vector3(PI/2, 0, 0), "tora")
			_peca(Vector3(x, y, 4.11), Vector3(0.24, 0.03, 0.24), "c08a50", Vector3(PI/2, 0, 0), "tora")


func _telhado() -> void:
	for lado in [-1, 1]:
		var giro := Vector3(0, 0, -lado*0.59)
		_peca(Vector3(lado*2.23, 4.38, 0), Vector3(5.4, 0.24, 6.93), VIGA, giro)
		for z in [-3.48, 3.48]:
			_peca(Vector3(lado*2.23, 4.45, z), Vector3(5.61, 0.33, 0.21), TABUA, giro)
		for i in 9:
			var x := (i+0.5)*0.5
			for j in 10:
				var centro := Vector3(x*lado, 6.06-x*0.67, (j-4.5)*0.68)
				_peca(centro, Vector3(0.624, 0.14, 0.67), ARDOSIA[(i*3+j*j+i*j)%5], giro*0.85)
	_peca(Vector3(0, 6.06, 0), Vector3(0.5, 0.34, 7.38), VIGA)
	for z in [-3.45, -1.72, 0, 1.72, 3.45]:
		_peca(Vector3(0, 6.06, z), Vector3(0.55, 0.39, 0.17), COBRE)
	for i in 9:
		_peca(Vector3(-2.63, 4.02+i*0.32, -1.13), Vector3(1.02, 0.316, 1.05), PEDRA[(i*3)%5])
	_peca(Vector3(-2.63, 6.74, -1.13), Vector3(1.3, 0.23, 1.32), "44393a")
	_peca(Vector3(-2.63, 6.86, -1.13), Vector3(0.77, 0.04, 0.79), "15151b")


func _oficina() -> void:
	# Bancada de tijolos, fundo de madeira e cobertura curta sobre a brasa.
	_peca(Vector3(6.02, 1.28, 0.15), Vector3(3.78, 2.56, 0.19), "63402e")
	for x in [4.24, 7.85]:
		_peca(Vector3(x, 1.3, 0.25), Vector3(0.23, 2.6, 0.24), VIGA)
		_peca(Vector3(x, 2.17, 0.82), Vector3(0.16, 0.18, 1.62), VIGA, Vector3(-0.52,0,0))
	for i in 7:
		_peca(Vector3(4.37+i*0.56, 2.73, 0.63), Vector3(0.547, 0.16, 1.91), ARDOSIA[i%5], Vector3(0.19,0,0))
	for i in 4:
		_peca(Vector3(5.17, 0.12+i*0.235, 1.02), Vector3(1.87, 0.23, 1.53), PEDRA[i])
	_peca(Vector3(5.17, 0.98, 1.02), Vector3(1.95, 0.14, 1.63), FERRO)
	for i in 12:
		var pos := Vector3(4.68+0.31*(i%4), 1.1, 0.8+floori(i/4.0)*0.29)
		_peca(pos, Vector3(0.32, 0.23, 0.27), "ff651c" if i%3 else "ffb435", Vector3(0.1, i*0.3, i*0.21), "bloco", true)
	for x in [6.45, 7.57]:
		_peca(Vector3(x, 0.52, 0.91), Vector3(0.2, 1.04, 1.26), VIGA)
	_peca(Vector3(7, 1.04, 0.98), Vector3(1.81, 0.12, 1.51), TABUA)
	_peca(Vector3(7, 1.85, 0.29), Vector3(1.7, 0.15, 0.15), VIGA)
	for x in [6.53, 7.16]:
		_peca(Vector3(x, 1.67, 0.42), Vector3(0.092, 0.83, 0.08), "c78e54")
		_peca(Vector3(x, 1.97, 0.42), Vector3(0.46, 0.21, 0.21), "4b4b55")
	for lado in [-1, 1]:
		_peca(Vector3(7.6+0.033*lado, 1.7, 0.43), Vector3(0.051, 0.82, 0.07), FERRO, Vector3(0,0,lado*0.2))
	# Bigorna de aço num cepo cintado. A ponta aponta para a porta.
	var base := Vector3(6.07, 0, 3.86)
	_peca(base+Vector3.UP*0.34, Vector3(0.86, 0.68, 0.86), TABUA, Vector3.ZERO, "tora")
	for y in [0.15, 0.57]:
		_peca(base+Vector3.UP*y, Vector3(0.89, 0.094, 0.89), FERRO, Vector3.ZERO, "tora")
	_peca(base+Vector3.UP*0.74, Vector3(0.76, 0.12, 0.62), FERRO)
	_peca(base+Vector3.UP*0.93, Vector3(0.41, 0.32, 0.32), "484c56")
	_peca(base+Vector3.UP*1.14, Vector3(1.02, 0.22, 0.43), "424451")
	_peca(base+Vector3.UP*1.25, Vector3(1.03, 0.052, 0.45), "616470")
	_peca(base+Vector3(-0.73, 1.14, 0), Vector3(0.25, 0.58, 0.38), "626776", Vector3(0,0,PI/2), "ponta")
