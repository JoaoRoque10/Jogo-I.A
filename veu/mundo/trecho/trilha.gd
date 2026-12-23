@tool
extends Node3D
## Intervenção local. Todos os adereços usam o piso existente, sem escrever no terreno.
const Rota := preload("res://mundo/percurso.gd")
const Formas := preload("res://mundo/pecas/formas.gd")
const Cantaria := preload("res://mundo/trecho/cantaria.gd")
const Indicador := preload("res://mundo/trecho/indicador.gd")
const Lampiao := preload("res://mundo/trecho/lampiao.gd")
const CERCA := preload("res://mundo/assets/quaternius/Prop_WoodenFence_Single.gltf")
const TRAVESSA := preload("res://mundo/assets/kenney_trilha/fence-broken.glb")
const LARGA := preload("res://mundo/assets/kenney_trilha/rock-wide.glb")
const MACICO := preload("res://mundo/assets/kenney_trilha/rock-large.glb")
const PINHEIRO := preload("res://mundo/assets/kenney_trilha/tree-high.glb")
const CURVO := preload("res://mundo/assets/kenney_trilha/tree-high-crooked.glb")
const MUSGO := preload("res://mundo/trecho/pedra.gdshader")
const GRUPO := &"apoio_trilha"

var _piso: StaticBody3D
var _consulta := PhysicsRayQueryParameters3D.new()
var _rng := RandomNumberGenerator.new()
var _malhas := {}
var _lotes := {}
var _material := ShaderMaterial.new()
var _folhas: Mesh


func _ready() -> void:
	_piso = get_node_or_null("../Exterior/Terreno")
	if not _piso:
		return
	# O mapa e os colisores gerados nos outros ramos precisam estar no mundo físico.
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	_rng.seed = 418249
	_material.shader = MUSGO
	_folhas = Formas.new().capim()
	# Recuar as placas no entroncamento evita a pedra em frente ao letreiro oeste.
	$"../Exterior/Patio/Castelo".position = Vector3(-3.19,0,-16.36)
	$"../Exterior/Patio/Montanha".position = Vector3(2.85,0,-22.45)
	_estrada()
	_clareira()
	_subida()
	_agrupar()


func _solo(x: float, n: float) -> Vector3:
	var ponto := Vector3(x, Rota.nivel(n), -n)
	_consulta.from = ponto + Vector3.UP * 8
	_consulta.to = ponto - Vector3.UP * 4
	# Evita apoiar a peça sobre uma copa, um colisor existente ou o jogador.
	var ignorados: Array[RID] = []
	var espaco := get_world_3d().direct_space_state
	for tentativa in 12:
		_consulta.exclude = ignorados
		var toque := espaco.intersect_ray(_consulta)
		if toque.is_empty():
			break
		if toque.collider == _piso:
			return toque.position
		ignorados.append(toque.rid)
	push_warning("Sem apoio na trilha em " + str(ponto))
	return ponto


func _margem(n: float, lateral: float) -> Vector3:
	return _solo(Rota.eixo(n) + lateral * Rota.escala(n), n)


func _estrada() -> void:
	# Cerca baixa no primeiro cotovelo, paliçada gasta no trecho estreito,
	# trechos curtos de volta do lado oposto. Cada segmento segue os dois apoios.
	_cerca(27.3, -3.04, 3, false)
	_cerca(43.5, 3.35, 2, true)
	_cerca(59.2, -2.92, 2, false)
	_cerca(78.2, 3.28, 3, true)
	_cerca(92.3, -3.48, 2, true)
	_cerca(111.6, 3.29, 3, false)
	_cerca(123.6, -3.34, 2, true)
	_indicar(86.32, 3.03, -0.28)
	var lampiao := Lampiao.new()
	lampiao.name = "LampiaoDaCurva"
	lampiao.position = _margem(88.34,-3.08)
	lampiao.rotation.y = -0.47
	lampiao.add_to_group(GRUPO)
	add_child(lampiao)
	for d in [
		Vector3(31,3.75,0.97),Vector3(36.6,-3.43,1.02),Vector3(42,-3.67,0.71),
		Vector3(50.7,3.81,1.18),Vector3(55,-3.06,0.9),Vector3(63.1,3.07,0.83),
		Vector3(71.1,-3.47,1.21),Vector3(76,3.48,0.87),Vector3(86.7,-3.08,1.08),
		Vector3(94,3.75,0.79),Vector3(100.5,-3.42,1.01),Vector3(109,3.51,1.08),
		Vector3(116.8,-3.36,0.89),Vector3(125.2,3.85,1.26)
	]:
		_rocha(_margem(d.x,d.y),d.z)
	for d in [
		Vector3(34,3.75,1.07),Vector3(41.1,3.42,0.71),Vector3(48,-3.92,1.34),
		Vector3(66,-3.56,0.81),Vector3(72.4,3.34,1.18),Vector3(74.0,3.77,0.72),
		Vector3(81.1,-3.61,1.06),Vector3(93.1,3.56,1.12),Vector3(96.8,-3.76,0.96),
		Vector3(107.1,3.46,1.21),Vector3(119.5,3.63,1.07),Vector3(121.7,4.2,0.65)
	]:
		_pinheiro(_margem(d.x,d.y),d.z)
	# Ilhas espaçadas de folhagem, com seixos que diminuem em direção às lajes.
	for lado in [-1,1]:
		var n := _rng.randf_range(23,28)
		while n < 127:
			_tufos(_margem(n,lado*_rng.randf_range(2.35,3.18)))
			n += _rng.randf_range(3.7,8.4)


func _clareira() -> void:
	# O interior mantém os cinco marcadores originais e a posição do protagonista.
	# As novas coberturas em arco deixam um acesso livre ao platô oeste.
	for d in [
		Vector3(-8.6,134.8,1.36),Vector3(9.5,135.3,1.57),Vector3(11.43,136.5,0.82),
		Vector3(-4.6,144.4,1.22),Vector3(5.82,147.9,1.43),Vector3(7.73,149.12,0.81),
		Vector3(-11.9,161.3,1.20),Vector3(10.8,161.2,1.65)
	]:
		_rocha(_solo(d.x,d.y),d.z)
	for p in [Vector2(-13.8,134.7),Vector2(14.1,143.2),Vector2(-14.5,155.9),Vector2(13.7,155.8)]:
		_pinheiro(_solo(p.x,p.y),1.28)
	for p in [Vector2(-7.0,136.4),Vector2(7.9,136.2),Vector2(-4.6,142.8),Vector2(6,147),Vector2(8,156),Vector2(-4.7,155)]:
		_tufos(_solo(p.x,p.y))


func _subida() -> void:
	# As últimas bases ficam aquém do plano transversal ao eixo em MetadeDaTrilha.
	for d in [
		Vector3(-9.6,160.1,1.03),Vector3(-7.4,161.0,1.37),Vector3(-5.4,162.6,1.14),
		Vector3(7.8,161.1,1.93),Vector3(5.6,163.1,1.08),Vector3(-5.5,165.5,1.78),
		Vector3(-4.3,167.6,1.22),Vector3(5.1,165.6,1.65),Vector3(6.5,167.1,0.79),
		Vector3(-3.9,170.3,1.39),Vector3(-2.13,169.6,0.77),Vector3(6.75,169.65,0.88),
		Vector3(3.30,164.35,0.64),Vector3(-2.21,162.43,0.66)
	]:
		_rocha(_solo(d.x,d.y),d.z)
	for lado in [-1,1]:
		var marco := Cantaria.new()
		marco.estatua = lado < 0
		marco.name = "GuardiaoDePedra" if marco.estatua else "BraseiroDePassagem"
		marco.position = _solo(-0.65,172.93) if marco.estatua else _solo(8.14,172.1)
		marco.rotation.y = -0.31 if marco.estatua else -0.92
		marco.add_to_group(GRUPO)
		add_child(marco)


func _indicar(n: float, lateral: float, giro: float) -> void:
	var placa := Indicador.new()
	placa.name = "CidadeECabana"
	placa.position = _margem(n,lateral)
	placa.rotation.y = giro
	placa.add_to_group(GRUPO)
	add_child(placa)


func _malha(modelo: PackedScene) -> Mesh:
	if not _malhas.has(modelo):
		var cena := modelo.instantiate()
		var visual: MeshInstance3D = cena.find_children("*","MeshInstance3D",true,false)[0]
		var malha := visual.mesh
		if modelo in [PINHEIRO, CURVO, TRAVESSA]:
			malha = malha.duplicate()
			var tinta: StandardMaterial3D = malha.surface_get_material(0).duplicate()
			tinta.albedo_color = Color("88807a") if modelo == TRAVESSA else Color("616d76")
			tinta.roughness = 1.0
			malha.surface_set_material(0,tinta)
		_malhas[modelo] = malha
		cena.free()
	return _malhas[modelo]


func _corpo(titulo: String, apoio: Vector3, forma: Shape3D, deslocamento := Vector3.ZERO, base := Basis.IDENTITY) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = titulo
	corpo.position = apoio
	corpo.add_to_group(GRUPO)
	var col := CollisionShape3D.new()
	col.shape = forma
	col.transform = Transform3D(base,deslocamento)
	corpo.add_child(col)
	add_child(corpo,true)


func _rocha(p: Vector3, tamanho: float) -> void:
	var m := _malha(LARGA if _rng.randf() < 0.53 else MACICO)
	var base := Basis(Vector3.UP,_rng.randf_range(-PI,PI)).scaled(Vector3.ONE*tamanho)
	var raiz := Vector3.DOWN * (0.14*tamanho)
	_incluir(m,Transform3D(base,p+raiz))
	var pontos := PackedVector3Array()
	for v in m.get_faces():
		pontos.append(base*v + raiz)
	var forma := ConvexPolygonShape3D.new()
	forma.points = pontos
	_corpo("Rocha",p,forma)


func _pinheiro(p: Vector3, escala: float) -> void:
	var arvore := _malha(CURVO if _rng.randf() > 0.32 else PINHEIRO)
	var base := Basis(Vector3.UP,_rng.randf_range(-PI,PI)).scaled(Vector3.ONE*escala)
	_incluir(arvore,Transform3D(base,p+Vector3.DOWN*0.09))
	var tronco := CylinderShape3D.new()
	tronco.radius = 0.106*escala
	tronco.height = escala*2.07
	_corpo("Tronco",p,tronco,Vector3.UP*tronco.height/2)
	_tufos(p)


func _cerca(n: float, lado: float, quantidade: int, partida: bool) -> void:
	var a := _margem(n,lado)
	for i in quantidade:
		var quebrada := partida and i == quantidade-1
		var comprimento := 2.04
		n += comprimento / Rota.escala(n)
		var b := _margem(n,lado+0.11*sin(n))
		var vetor := b-a
		var x := vetor.normalized()
		var z := x.cross(Vector3.UP).normalized()
		var base := Basis(x,z.cross(x),z)
		var centro := (a+b)/2 - Vector3.UP*0.055
		var m := _malha(TRAVESSA if quebrada else CERCA)
		var orientacao := base
		if quebrada:
			orientacao *= Basis(Vector3.UP,PI/2)*Basis.from_scale(Vector3(2.1,2.12,vetor.length()))
		else:
			orientacao *= Basis.from_scale(Vector3(vetor.length()/2.04,1,1))
		var cx := m.get_aabb()
		var deslocamento := orientacao * (cx.position+cx.size*Vector3(0.5,0,0.5))
		_incluir(m,Transform3D(orientacao,centro-deslocamento))
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(vetor.length(),0.82,0.30 if quebrada else 0.16)
		_corpo("Cerca", (a+b)/2, caixa,base.y*0.355,base)
		a = b


func _tufos(p: Vector3) -> void:
	for i in _rng.randi_range(4,8):
		var a := _solo(p.x+_rng.randf_range(-0.54,0.54),-p.z+_rng.randf_range(-0.84,0.84))
		var t := _rng.randf_range(0.24,0.57)
		var base := Basis(Vector3.UP,_rng.randf_range(0,TAU)).scaled(Vector3.ONE*t)
		var cor := Color("597345").lerp(Color("bc8949"),_rng.randf())
		_incluir(_folhas,Transform3D(base,a-Vector3.UP*0.038),cor)
		if i < 3:
			var detalhe := base.scaled(Vector3(0.56,0.29,0.45))
			_incluir(_malha(LARGA),Transform3D(detalhe,a-Vector3.UP*0.04))


func _incluir(m: Mesh, t: Transform3D, cor := Color.WHITE) -> void:
	var setor := floori(-t.origin.z/40)
	if not _lotes.has(setor):
		_lotes[setor] = {}
	if not _lotes[setor].has(m):
		_lotes[setor][m] = []
	_lotes[setor][m].append([t,cor])


func _agrupar() -> void:
	for setor in _lotes.values():
		for m in setor:
			var lote := MultiMesh.new()
			lote.mesh = m
			lote.transform_format = MultiMesh.TRANSFORM_3D
			lote.use_colors = m == _folhas
			lote.instance_count = setor[m].size()
			for i in lote.instance_count:
				lote.set_instance_transform(i,setor[m][i][0])
				if lote.use_colors:
					lote.set_instance_color(i,setor[m][i][1])
			var visual := MultiMeshInstance3D.new()
			visual.multimesh = lote
			if m == _malhas[LARGA] or m == _malhas[MACICO]:
				visual.material_override = _material
			add_child(visual)
	_lotes.clear()
