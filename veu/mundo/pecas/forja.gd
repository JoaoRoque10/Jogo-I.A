@tool
extends StaticBody3D
## Casa de empena alta e forja de pátio. +Z aponta para a porta.
## Quando ligar_cidade está ativo, a porta fica aberta com interior leve mobiliado
## e telhado/fachada frontal ocultáveis estilo BG3.

const VIGA := "42271e"
const TABUA := "825032"
const FERRO := "292936"
const COBRE := "bc8044"
const PEDRA := ["706566", "625b5a", "86766a", "716963", "625958"]
const ARDOSIA := ["364252", "4b5464", "414858", "353d4b", "3e4553"]

var _lote := SurfaceTool.new()
var _aceso := SurfaceTool.new()
var _formas := {}
var _aberta := false


func _ready() -> void:
	_aberta = _deve_abrir()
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
	if _aberta:
		_alvenaria_aberta()
		_concluir("Abrigo", _lote)
		_fachada_aberta()
		var frente := _concluir("FachadaFrente", _lote)
		frente.add_to_group("ocultar_cabana")
		var janelas := _concluir("JanelasFrente", _aceso, true)
		janelas.add_to_group("ocultar_cabana")
		_porta_aberta()
		_concluir("PortaAberta", _lote)
		_interior()
		_concluir("Interior", _lote)
		_colisoes_abertas()
		_luz_lareira()
	else:
		_alvenaria_fechada()
		_fachada_fechada()
		_concluir("Abrigo", _lote)
	_telhado()
	var cob := _concluir("Cobertura", _lote)
	if _aberta:
		cob.add_to_group("ocultar_cabana")
	_oficina()
	_concluir("Oficina", _lote)
	_concluir("Incandescencia", _aceso, true)
	_formas.clear()


func _deve_abrir() -> bool:
	var patio := get_parent()
	if patio and patio.get_parent() and patio.get_parent().get("ligar_cidade") == true:
		return true
	return false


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


func _concluir(rotulo: String, lote: SurfaceTool, acesa := false) -> MeshInstance3D:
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
	return parte


func _alvenaria_fechada() -> void:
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


func _alvenaria_aberta() -> void:
	# Paredes traseira e laterais permanentes, deixando o interior vazado.
	_peca(Vector3(0, 1.5, -2.92), Vector3(8.0, 3.0, 0.28), "9d8262")
	for lado in [-1, 1]:
		_peca(Vector3(lado*3.92, 1.5, 0), Vector3(0.28, 3.0, 6.0), "9d8262")
		for i in 3:
			for j in 6:
				_peca(Vector3(lado*4.02, 0.13+i*0.26, j-2.5), Vector3(0.18, 0.25, 0.98), PEDRA[(i*2+j)%5])
		for altura in [0.84, 2.86]:
			_peca(Vector3(lado*4.0, altura, 0), Vector3(0.24, 0.19, 6.0), VIGA)
		for sinal in [-1, 1]:
			_peca(Vector3(lado*4.0, 1.52, sinal*1.18), Vector3(0.23, 3.05, 0.2), TABUA)
	# Alvenaria e vigas da parede traseira (-Z).
	for i in 3:
		for j in 8:
			_peca(Vector3(j-3.5, 0.13+i*0.26, -3.02), Vector3(0.98, 0.25, 0.18), PEDRA[(i+j*3)%5])
	for altura in [0.84, 2.86]:
		_peca(Vector3(0, altura, -3.0), Vector3(8.2, 0.19, 0.26), VIGA)
	for x in [-3.93, -1.14, 1.14, 3.93]:
		_peca(Vector3(x, 1.5, -3.0), Vector3(0.26, 3.0, 0.27), VIGA)
		_peca(Vector3(x, 0.94, -3.0), Vector3(0.29, 0.19, 0.31), FERRO)
	# Pilha de lenha na fachada esquerda (permanece visível).
	for fileira in 4:
		for i in (7-fileira):
			var x := -2.8 + (i-3+0.5*fileira)*0.31
			var y := 0.16+fileira*0.277
			_peca(Vector3(x, y, 3.57), Vector3(0.31, 1.06, 0.31), VIGA, Vector3(PI/2, 0, 0), "tora")
			_peca(Vector3(x, y, 4.11), Vector3(0.24, 0.03, 0.24), "c08a50", Vector3(PI/2, 0, 0), "tora")
	# Soleira de madeira no vão da porta.
	_peca(Vector3(0, 0.04, 2.98), Vector3(2.12, 0.08, 0.42), VIGA)


func _fachada_fechada() -> void:
	_peca(Vector3(0, 1.28, 3.13), Vector3(1.99, 2.56, 0.1), "221b1d")
	for i in 7:
		_peca(Vector3((i-3)*0.252, 1.21, 3.19), Vector3(0.241, 2.42, 0.08), TABUA)
	for y in [0.38, 2.03]:
		_peca(Vector3(0, y, 3.25), Vector3(1.78, 0.145, 0.07), FERRO)
		for x in [-0.71, 0.71]:
			_peca(Vector3(x, y, 3.3), Vector3.ONE*0.075, COBRE)
	_peca(Vector3(0.55, 1.18, 3.3), Vector3(0.16, 0.19, 0.16), COBRE)
	_peca(Vector3(0, 2.59, 3.17), Vector3(2.58, 0.25, 0.36), VIGA)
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


func _fachada_aberta() -> void:
	# Parede frontal (+Z) com vão aberto de 2,0 m no centro (ocultável ao entrar).
	for lado in [-1, 1]:
		_peca(Vector3(lado*2.5, 1.5, 2.92), Vector3(3.0, 3.0, 0.28), "9d8262")
		for i in 3:
			for j in 3:
				var px: float = lado * (1.5 + j * 0.98)
				_peca(Vector3(px, 0.13+i*0.26, 3.02), Vector3(0.96, 0.25, 0.18), PEDRA[(i+j*3)%5])
		_peca(Vector3(lado*2.5, 0.84, 3.0), Vector3(3.12, 0.19, 0.26), VIGA)
	_peca(Vector3(0, 2.78, 2.92), Vector3(2.2, 0.46, 0.28), "9d8262")
	_peca(Vector3(0, 2.86, 3.0), Vector3(8.2, 0.19, 0.26), VIGA)
	for x in [-3.93, -1.04, 1.04, 3.93]:
		_peca(Vector3(x, 1.5, 3.0), Vector3(0.24, 3.0, 0.28), VIGA)
		_peca(Vector3(x, 0.94, 3.0), Vector3(0.28, 0.19, 0.31), FERRO)
	_peca(Vector3(0, 2.57, 3.08), Vector3(2.48, 0.24, 0.36), VIGA)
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


func _porta_aberta() -> void:
	# Folha da porta aberta para dentro junto ao batente direito (+X).
	var pivo := Vector3(0.95, 0.0, 2.82)
	var ang := -1.18
	var rot := Basis(Vector3.UP, ang)
	var dir := rot * Vector3.LEFT
	var centro := pivo + dir * 0.86
	_peca(centro + Vector3(0, 1.24, 0), Vector3(1.72, 2.40, 0.09), TABUA, Vector3(0, ang, 0))
	for y in [0.42, 2.02]:
		_peca(centro + Vector3(0, y, 0), Vector3(1.66, 0.13, 0.12), FERRO, Vector3(0, ang, 0))
	_peca(pivo + dir * 1.46 + Vector3(0, 1.18, 0), Vector3(0.14, 0.16, 0.16), COBRE, Vector3(0, ang, 0))


func _interior() -> void:
	# Assoalho de tábuas de madeira e tapete central.
	for i in 12:
		var z := -2.55 + i * 0.465
		_peca(Vector3(0, 0.025, z), Vector3(7.56, 0.05, 0.445), "744e34" if i % 2 == 0 else "66432c")
	_peca(Vector3(0.0, 0.06, 0.25), Vector3(2.75, 0.03, 2.25), "8a3b2c")
	for s in [-1.18, 1.18]:
		_peca(Vector3(s, 0.075, 0.25), Vector3(0.12, 0.025, 2.15), "c8954c")
	for s in [-0.94, 0.94]:
		_peca(Vector3(0.0, 0.075, 0.25 + s), Vector3(2.45, 0.025, 0.12), "c8954c")

	# Lareira de pedra alinhada à chaminé no fundo noroeste (-2.55, -2.25).
	var lar := Vector3(-2.55, 0, -2.25)
	_peca(lar + Vector3(0, 0.95, -0.15), Vector3(1.88, 1.90, 0.92), "5a5458")
	_peca(lar + Vector3(0, 2.42, -0.22), Vector3(1.26, 1.15, 0.78), "4a464d")
	_peca(lar + Vector3(0, 0.10, 0.34), Vector3(2.04, 0.20, 0.56), "696162")
	_peca(lar + Vector3(0, 0.72, 0.28), Vector3(1.22, 1.02, 0.12), "1a1518")
	_peca(lar + Vector3(0, 1.38, 0.24), Vector3(2.10, 0.18, 0.46), VIGA)
	for i in 4:
		_peca(lar + Vector3(-0.34 + i * 0.22, 0.32, 0.34), Vector3(0.24, 0.26 + 0.12 * (i % 2), 0.22), "ff6f20" if i % 2 == 0 else "ffb640", Vector3(0.1, i * 0.5, 0.1), "bloco", true)

	# Cama rústica no canto sudoeste (-2.75, 1.15).
	var cama := Vector3(-2.75, 0, 1.15)
	_peca(cama + Vector3(0, 0.32, 0), Vector3(1.36, 0.52, 2.04), "573825")
	_peca(cama + Vector3(0, 0.62, 0.14), Vector3(1.26, 0.20, 1.66), "7e3c34")
	_peca(cama + Vector3(0, 0.68, -0.68), Vector3(1.12, 0.22, 0.46), "d7c29f")
	_peca(cama + Vector3(0, 0.56, -0.96), Vector3(1.42, 1.08, 0.14), VIGA)
	_peca(cama + Vector3(0, 0.44, 0.96), Vector3(1.42, 0.84, 0.14), VIGA)

	# Mesa de anotações, prateleira e vela no lado nordeste (+2.58, -1.62).
	var mesa := Vector3(2.58, 0, -1.62)
	_peca(mesa + Vector3(0, 0.80, 0), Vector3(1.68, 0.10, 1.08), TABUA)
	for sx in [-0.68, 0.68]:
		for sz in [-0.40, 0.40]:
			_peca(mesa + Vector3(sx, 0.38, sz), Vector3(0.12, 0.76, 0.12), VIGA)
	# Pergaminho/diário e vela acesa sobre a mesa.
	_peca(mesa + Vector3(-0.22, 0.87, 0.08), Vector3(0.56, 0.03, 0.42), "dfd0af", Vector3(0, 0.18, 0))
	_peca(mesa + Vector3(0.36, 0.94, -0.18), Vector3(0.12, 0.22, 0.12), "e6d5b2")
	_peca(mesa + Vector3(0.36, 1.11, -0.18), Vector3(0.08, 0.14, 0.08), "ffcf64", Vector3.ZERO, "bloco", true)
	# Prateleira de parede ao fundo (+2.55, 1.65, -2.62).
	_peca(Vector3(2.55, 1.62, -2.62), Vector3(1.75, 0.10, 0.38), VIGA)
	for k in 5:
		_peca(Vector3(1.92 + k * 0.28, 1.86, -2.62), Vector3(0.16, 0.36, 0.24), ["7c342b", "355064", "725335", "4a5b44", "6c4530"][k], Vector3(0, 0, 0.06 if k == 4 else 0.0))

	# Baú reforçado no canto sudeste (+2.86, 1.25).
	var bau := Vector3(2.86, 0, 1.25)
	_peca(bau + Vector3(0, 0.32, 0), Vector3(1.06, 0.64, 0.74), "5d3c27")
	_peca(bau + Vector3(0, 0.56, 0), Vector3(1.10, 0.10, 0.78), FERRO)
	_peca(bau + Vector3(0, 0.20, 0), Vector3(1.10, 0.08, 0.78), FERRO)
	_peca(bau + Vector3(-0.54, 0.44, 0), Vector3(0.06, 0.16, 0.18), COBRE)


func _colisoes_abertas() -> void:
	var antigo := get_node_or_null("Paredes")
	if antigo is CollisionShape3D:
		antigo.disabled = true
	_add_box("ParedeFundo", Vector3(0, 1.6, -2.92), Vector3(8.1, 3.2, 0.32))
	_add_box("ParedeOeste", Vector3(-3.92, 1.6, 0), Vector3(0.32, 3.2, 6.1))
	_add_box("ParedeLeste", Vector3(3.92, 1.6, 0), Vector3(0.32, 3.2, 6.1))
	_add_box("ParedeFrenteOeste", Vector3(-2.52, 1.6, 2.92), Vector3(3.04, 3.2, 0.32))
	_add_box("ParedeFrenteLeste", Vector3(2.52, 1.6, 2.92), Vector3(3.04, 3.2, 0.32))
	_add_box("ColLareira", Vector3(-2.55, 1.0, -2.18), Vector3(2.04, 2.0, 1.15))
	_add_box("ColCama", Vector3(-2.75, 0.42, 1.15), Vector3(1.44, 0.84, 2.08))
	_add_box("ColMesaInterna", Vector3(2.58, 0.44, -1.62), Vector3(1.70, 0.88, 1.10))
	_add_box("ColBauInterno", Vector3(2.86, 0.34, 1.25), Vector3(1.10, 0.68, 0.78))


func _add_box(titulo: String, pos: Vector3, tam: Vector3) -> void:
	var col := CollisionShape3D.new()
	col.name = titulo
	var caixa := BoxShape3D.new()
	caixa.size = tam
	col.shape = caixa
	col.position = pos
	add_child(col)


func _luz_lareira() -> void:
	var l := OmniLight3D.new()
	l.name = "LuzDaLareira"
	l.position = Vector3(-1.95, 1.45, -1.45)
	l.light_color = Color("ff8c3a")
	l.light_energy = 2.05
	l.omni_range = 5.6
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 16.0
	l.distance_fade_length = 6.0
	add_child(l)


func _telhado() -> void:
	if _aberta:
		_peca(Vector3(0, 4.4, 0), Vector3(8, 2.8, 6), "6b4630", Vector3.ZERO, "empena")
		for lado in [-1, 1]:
			_peca(Vector3(0, 4.27, lado*3.05), Vector3(0.23, 2.76, 0.21), VIGA)
			for sinal in [-1, 1]:
				_peca(Vector3(sinal*1.07, 3.64, lado*3.05), Vector3(2.57, 0.2, 0.2), VIGA, Vector3(0, 0, sinal*0.59))
		for i in 4:
			var ang := PI/4 + i*PI/2
			var pos := Vector3(0, 4.17, 3.21) + Vector3(-sin(ang), cos(ang), 0)*0.47
			_peca(pos, Vector3(1.04, 0.1, 0.1), COBRE, Vector3(0, 0, ang))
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
