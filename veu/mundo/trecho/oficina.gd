@tool
extends Node3D
## PROPOSTA. Acabamento da oficina em coordenadas do pátio, com a fachada para +Z.
const BARRIL := preload("res://mundo/assets/kaykit/barrelDark.glb")
const BALDE := preload("res://mundo/assets/kaykit/bucket.glb")
const MARTELO := preload("res://mundo/assets/kaykit/hammer_common.glb")
const PRATO := preload("res://mundo/assets/kaykit/plateFull.glb")
const CANECA := preload("res://mundo/assets/kaykit/mug.glb")
const BRASA := Vector3(-4.33, 1.13, -5.38)

var _pecas: Array[Transform3D] = []
var _tons := PackedColorArray()
var _letreiro_pecas: Array[Transform3D] = []
var _letreiro_tons := PackedColorArray()
var _claridade: OmniLight3D
var _tempo := 0.0


func _ready() -> void:
	_soleira()
	_letreiro()
	_acessorios()
	_vida_patio()
	_agrupar()
	_fogo()
	set_process(not Engine.is_editor_hint())


func _process(delta: float) -> void:
	_tempo += delta
	_claridade.light_energy = 1.85 + 0.34*sin(_tempo*9.7) + 0.28*sin(_tempo*15.1) + 0.17*sin(_tempo*22.7)


func _bloco(pos: Vector3, tam: Vector3, cor: String, giro := 0.0, giro_y := 0.0) -> void:
	var base := Basis(Vector3.UP, giro_y) * Basis(Vector3.BACK, giro) * Basis.from_scale(tam)
	_pecas.append(Transform3D(base, pos))
	_tons.append(Color(cor))


func _bloco_letreiro(pos: Vector3, tam: Vector3, cor: String, giro := 0.0) -> void:
	var base := Basis(Vector3.BACK, giro) * Basis.from_scale(tam)
	_letreiro_pecas.append(Transform3D(base, pos))
	_letreiro_tons.append(Color(cor))


func _criar_lote_blocos(titulo: String, lista: Array[Transform3D], cores: PackedColorArray, ocultar_cabana := false) -> void:
	if lista.is_empty():
		return
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_colors = true
	lote.mesh = BoxMesh.new()
	lote.instance_count = lista.size()
	for i in lista.size():
		lote.set_instance_transform(i, lista[i])
		lote.set_instance_color(i, cores[i])
	var tinta := StandardMaterial3D.new()
	tinta.vertex_color_use_as_albedo = true
	tinta.vertex_color_is_srgb = true
	var detalhe := MultiMeshInstance3D.new()
	detalhe.name = titulo
	detalhe.multimesh = lote
	detalhe.material_override = tinta
	if ocultar_cabana:
		detalhe.add_to_group("ocultar_cabana")
	add_child(detalhe)


func _agrupar() -> void:
	_criar_lote_blocos("CantariaEFerragens", _pecas, _tons, false)
	_criar_lote_blocos("LetreiroCabana", _letreiro_pecas, _letreiro_tons, true)
	_pecas.clear()
	_tons.clear()
	_letreiro_pecas.clear()
	_letreiro_tons.clear()


func _soleira() -> void:
	# Continuação rasa do calçamento existente. O piso físico permanece contínuo.
	var tons := ["877e74", "97897a", "796f68", "897e70"]
	for i in 4:
		var meio := -9.5 + (0.23 if i%2 == 0 else -0.23)
		var z := -2.98 + i*0.55
		var h := 0.085 - 0.009*i
		_bloco(Vector3((-10.58+meio)/2, h-0.08, z), Vector3(meio+10.55, 0.16, 0.526), tons[i])
		_bloco(Vector3((-8.42+meio)/2, h-0.08, z), Vector3(-8.45-meio, 0.16, 0.526), tons[3-i])


func _letreiro() -> void:
	# O losango de cobre da empena emoldura uma placa rebitada de ferro.
	var p := Vector3(-9.5, 4.17, -3.225)
	_bloco_letreiro(p, Vector3(0.86, 0.86, 0.095), "292733", PI/4)
	for i in 4:
		var canto := Vector3.UP.rotated(Vector3.BACK, i*PI/2)*0.53
		_bloco_letreiro(p+canto+Vector3.BACK*0.057, Vector3.ONE*0.065, "ffc168", PI/4)
	# Perfil da bigorna com chifre afilado, cintura e sapata.
	var frente := p + Vector3.BACK*0.074
	_bloco_letreiro(frente+Vector3(0.046,0.092,0), Vector3(0.61,0.134,0.077), "ffc569")
	_bloco_letreiro(frente+Vector3(-0.29,0.096,0), Vector3(0.28,0.071,0.066), "ffc569", -0.17)
	_bloco_letreiro(frente+Vector3(0.024,-0.048,0), Vector3(0.246,0.186,0.075), "e39846")
	_bloco_letreiro(frente+Vector3(0.024,-0.176,0), Vector3(0.44,0.09,0.08), "ffc569")


func _acessorios() -> void:
	_peca(BARRIL, "Barril", Vector3(-6.96,0,-2.78), 1.09, 0.43)
	_peca(BALDE, "Balde", Vector3(-5.91,0,-2.85), 0.86, -0.48)
	_peca(MARTELO, "Martelo", Vector3(-2.55,1.1,-5.35), 1.19, 1.17, -PI/2-0.14)
	# A face superior do aço está a 1,276 m. A barra esfria na ponta da tenaz.
	var ferro := Vector3(-3.46, 1.326, -2.64)
	_bloco(ferro, Vector3(1.07,0.1,0.175), "852c1d")
	for lado in [-1, 1]:
		_bloco(ferro+Vector3(0.61,0,lado*0.097), Vector3(0.49,0.067,0.044), "372d30")
		_bloco(ferro+Vector3(0.79,0,lado*0.097), Vector3(0.16,0.073,0.054), "905137")
	var metal := MeshInstance3D.new()
	var barra := BoxMesh.new()
	barra.size = Vector3(0.72,0.106,0.181)
	var quente := StandardMaterial3D.new()
	quente.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quente.albedo_color = Color("ff8832")
	barra.material = quente
	metal.name = "FerroIncandescente"
	metal.mesh = barra
	metal.position = ferro + Vector3.LEFT*0.19
	add_child(metal)


func _vida_patio() -> void:
	# Cocho de têmpera ao lado da forja, fora da pista principal (x <= -1.7).
	var cocho := Vector3(-2.05, 0, -3.55)
	_bloco(cocho + Vector3(0, 0.14, 0), Vector3(0.56, 0.28, 1.04), "563726")
	for lado in [-1, 1]:
		_bloco(cocho + Vector3(lado * 0.28, 0.36, 0), Vector3(0.08, 0.56, 1.12), "6b452f")
		_bloco(cocho + Vector3(0, 0.36, lado * 0.52), Vector3(0.64, 0.56, 0.08), "6b452f")
		_bloco(cocho + Vector3(0, 0.22 + (lado + 1) * 0.14, 0), Vector3(0.66, 0.055, 1.14), "2d2b36")
	_bloco(cocho + Vector3(0, 0.53, 0), Vector3(0.49, 0.04, 0.96), "2a4754")
	_bloco(cocho + Vector3(0.12, 0.67, -0.18), Vector3(0.055, 0.42, 0.055), "3a3640", -0.52, 0.35)
	_caixa_colisao("CochoDeTempera", cocho, Vector3(0.66, 0.64, 1.14))

	# Cepo de cortar lenha com machadinha cravada perto da pilha da fachada.
	var cepo := Vector3(-12.35, 0, -1.35)
	_bloco(cepo + Vector3(0, 0.29, 0), Vector3(0.54, 0.58, 0.54), "4a3022", 0.0, 0.2)
	_bloco(cepo + Vector3(0, 0.29, 0), Vector3(0.54, 0.58, 0.54), "4a3022", 0.0, 0.98)
	_bloco(cepo + Vector3(0, 0.585, 0), Vector3(0.47, 0.03, 0.47), "c49159", 0.0, 0.58)
	_bloco(cepo + Vector3(0.04, 0.69, -0.02), Vector3(0.045, 0.22, 0.16), "4c4f5c", 0.26, 0.4)
	_bloco(cepo + Vector3(-0.16, 0.85, 0.08), Vector3(0.52, 0.06, 0.05), "8a5a32", -0.46, 0.4)
	_bloco(cepo + Vector3(0.42, 0.08, 0.28), Vector3(0.46, 0.16, 0.17), "5e3d28", 0.0, 0.72)
	_bloco(cepo + Vector3(-0.38, 0.075, 0.34), Vector3(0.42, 0.15, 0.15), "6b472f", 0.0, -0.48)
	_caixa_colisao("CepoDeLenha", cepo, Vector3(0.62, 0.62, 0.62))

	# Mesa de provisões e banco de descanso junto à cerca sul da cabana.
	var mesa := Vector3(-11.8, 0, 2.55)
	_bloco(mesa + Vector3(0, 0.74, 0), Vector3(1.36, 0.08, 0.76), "7c5033")
	_bloco(mesa + Vector3(0, 0.66, 0), Vector3(1.16, 0.08, 0.56), "5b3925")
	for sx in [-0.56, 0.56]:
		for sz in [-0.28, 0.28]:
			_bloco(mesa + Vector3(sx, 0.35, sz), Vector3(0.10, 0.70, 0.10), "4d2f1f")
	# Trouxa de viagem amarrada sobre a mesa (provisões).
	_bloco(mesa + Vector3(0.36, 0.88, 0.08), Vector3(0.38, 0.20, 0.32), "8e7352", 0.0, -0.24)
	_bloco(mesa + Vector3(0.36, 0.90, 0.08), Vector3(0.40, 0.05, 0.08), "472b1e", 0.0, -0.24)
	_bloco(mesa + Vector3(0.36, 0.90, 0.08), Vector3(0.08, 0.05, 0.34), "472b1e", 0.0, -0.24)
	_caixa_colisao("MesaDeProvisoes", mesa, Vector3(1.36, 0.80, 0.76))
	_peca(PRATO, "PratoProvisoes", Vector3(-12.12, 0.78, 2.48), 1.02, 0.32)
	_peca(CANECA, "CanecaProvisoes", Vector3(-11.72, 0.78, 2.34), 0.84, -0.58)

	var banco := Vector3(-10.05, 0, 2.85)
	_bloco(banco + Vector3(0, 0.43, 0), Vector3(1.44, 0.075, 0.42), "784d31", 0.0, -0.06)
	for sx in [-0.54, 0.54]:
		_bloco(banco + Vector3(sx, 0.20, 0).rotated(Vector3.UP, -0.06), Vector3(0.11, 0.40, 0.36), "4b2e1e", 0.0, -0.06)
	_bloco(banco + Vector3(0, 0.18, 0), Vector3(1.16, 0.07, 0.09), "5b3925", 0.0, -0.06)
	_caixa_colisao("BancoDoPatio", banco, Vector3(1.44, 0.46, 0.42), -0.06)

	# Marco rúnico de viagem rápida (TP Cabana ↔ Acampamento da Montanha) em (-5.5, 0, 2.2).
	var tp := Vector3(-5.5, 0, 2.2)
	_bloco(tp + Vector3(0, 0.42, 0), Vector3(0.95, 0.84, 0.95), "515764")
	_bloco(tp + Vector3(0, 0.88, 0), Vector3(1.06, 0.12, 1.06), "b58a4a")
	_caixa_colisao("MarcoViagemCabana", tp, Vector3(0.98, 0.96, 0.98))
	var gema := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.34, 0.68, 0.34)
	var gmat := StandardMaterial3D.new()
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gmat.albedo_color = Color("46d8ff")
	gm.material = gmat
	gema.name = "CristalViagemCabana"
	gema.mesh = gm
	gema.position = tp + Vector3(0, 1.28, 0)
	gema.rotation = Vector3(0.12, 0.45, -0.08)
	add_child(gema)


func _caixa_colisao(titulo: String, pos: Vector3, tam: Vector3, giro_y := 0.0) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = titulo
	corpo.position = pos
	corpo.rotation.y = giro_y
	corpo.add_to_group("apoio_trilha")
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tam
	col.shape = caixa
	col.position.y = tam.y * 0.5
	corpo.add_child(col)
	add_child(corpo)


func _peca(cena: PackedScene, titulo: String, p: Vector3, fator: float, giro: float, angulo := 0.0) -> void:
	var apoio: Node3D
	if is_zero_approx(p.y):
		apoio = StaticBody3D.new()
		apoio.add_to_group("apoio_trilha")
	else:
		apoio = Node3D.new()
	apoio.name = titulo
	apoio.position = p
	add_child(apoio)
	var modelo: Node3D = cena.instantiate()
	modelo.rotation = Vector3(angulo, giro, 0)
	modelo.scale = Vector3.ONE*fator
	apoio.add_child(modelo)
	var visual: MeshInstance3D = modelo.find_children("*", "MeshInstance3D", true, false)[0]
	var local := apoio.global_transform.affine_inverse() * visual.global_transform
	# O martelo inclinado precisa assentar pelo vértice mais baixo da cabeça.
	var vertices := visual.mesh.get_faces()
	var caixa := AABB(local*vertices[0], Vector3.ZERO)
	for v in vertices:
		caixa = caixa.expand(local*v)
	modelo.position -= caixa.position + caixa.size*Vector3(0.5,0,0.5)
	if apoio is StaticBody3D:
		var cilindro := CylinderShape3D.new()
		cilindro.height = caixa.size.y
		cilindro.radius = maxf(caixa.size.x, caixa.size.z)*0.5
		var colisao := CollisionShape3D.new()
		colisao.shape = cilindro
		colisao.position.y = cilindro.height*0.5
		apoio.add_child(colisao)


func _particulas(titulo: String, forma: PrimitiveMesh, quantidade: int, vida: float, cores: PackedColorArray) -> CPUParticles3D:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	forma.material = mat
	var grupo := CPUParticles3D.new()
	grupo.name = titulo
	grupo.mesh = forma
	grupo.amount = quantidade
	grupo.lifetime = vida
	grupo.preprocess = vida
	grupo.color_ramp = Gradient.new()
	grupo.color_ramp.colors = cores
	grupo.color_ramp.offsets = PackedFloat32Array([0, 0.36, 1])
	grupo.direction = Vector3.UP
	grupo.spread = 12
	grupo.fixed_fps = 24
	return grupo


func _fogo() -> void:
	_claridade = OmniLight3D.new()
	_claridade.name = "ReflexoDasBrasas"
	_claridade.position = BRASA + Vector3(0,0.49,0.28)
	_claridade.light_color = Color("ff691e")
	_claridade.omni_range = 3.2
	_claridade.distance_fade_enabled = true
	_claridade.distance_fade_begin = 26
	add_child(_claridade)
	var chama := CylinderMesh.new()
	chama.radial_segments = 5
	chama.top_radius = 0
	chama.bottom_radius = 0.114
	chama.height = 0.42
	var fogo := _particulas("Chamas", chama, 18, 0.52, PackedColorArray([Color("fff3a5"), Color("ff921ae8"), Color("db391000")]))
	fogo.position = BRASA
	fogo.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fogo.emission_box_extents = Vector3(0.49,0.025,0.27)
	fogo.initial_velocity_min = 0.62
	fogo.initial_velocity_max = 1.31
	fogo.gravity = Vector3(0.23,-0.15,0)
	fogo.scale_amount_min = 0.62
	fogo.scale_amount_max = 1.34
	add_child(fogo)
	var grao := BoxMesh.new()
	grao.size = Vector3(0.025,0.077,0.025)
	var faiscas := _particulas("Fagulhas", grao, 10, 0.83, PackedColorArray([Color("fff7ad"), Color("ffbb4e"), Color("ff581500")]))
	faiscas.position = BRASA + Vector3.UP*0.16
	faiscas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	faiscas.emission_box_extents = Vector3(0.48,0.03,0.29)
	faiscas.spread = 26
	faiscas.initial_velocity_min = 1.45
	faiscas.initial_velocity_max = 2.76
	faiscas.gravity = Vector3(-0.39,-2.48,0.12)
	add_child(faiscas)
	var floco := SphereMesh.new()
	floco.radial_segments = 7
	floco.rings = 3
	var cinza := _particulas("Fumaca", floco, 16, 4.6, PackedColorArray([Color("4a444e66"), Color("756f7a47"), Color("b2a6a300")]))
	cinza.position = Vector3(-12.13,6.92,-7.63)
	cinza.initial_velocity_min = 1.21
	cinza.initial_velocity_max = 1.57
	cinza.gravity = Vector3(-0.34,-0.06,0.03)
	cinza.scale_amount_min = 1.42
	cinza.scale_amount_max = 1.88
	cinza.scale_amount_curve = Curve.new()
	cinza.scale_amount_curve.add_point(Vector2(0,0.24))
	cinza.scale_amount_curve.add_point(Vector2(0.6,0.84))
	cinza.scale_amount_curve.add_point(Vector2(1,1))
	add_child(cinza)
