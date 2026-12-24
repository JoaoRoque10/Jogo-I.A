extends SceneTree
## Requer renderização. A cor de teste é aplicada apenas à instância temporária.
const CENA := preload("res://mundo/teste/06_cidade.tscn")
const Rota := preload("res://mundo/percurso.gd")


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Execute este teste sem --headless para obter os pixels da câmera.")
		quit(1)
		return
	_validar.call_deferred()


func _amostras() -> PackedVector3Array:
	var pontos := PackedVector3Array()
	for n in int(Rota.FIM):
		pontos.append(Rota.centro(n))
	# Contorno da fornalha e eixos reais das rampas.
	for n in range(292,412):
		var y := 28 + 4*clampf((n-332.0)/16,0,1) + 8*clampf((n-388.0)/18,0,1)
		var x := 5.0 * smoothstep(356,363,n) * (1.0-smoothstep(373,380,n))
		pontos.append(Vector3(x,y,-n))
	for x in range(-36,100):
		var z := -368.0 + 5.0*(1.0-smoothstep(3,7,absf(x))) + 3.0*(1.0-smoothstep(-33,-28,x))
		pontos.append(Vector3(x,32-8*clampf((x-50.0)/28,0,1),z))
	for n in range(383,395): pontos.append(Vector3(-15,32,-n))
	for n in range(368,379): pontos.append(Vector3(90,24,-n))
	for n in range(365,373): pontos.append(Vector3(-36.2,32,-n))
	for x in range(-25,26):
		pontos.append(Vector3(x,38,-347.35))
		pontos.append(Vector3(x,32+6*clampf((absf(x)-14)/9,0,1),-352.8))
	for n in range(353,389):
		pontos.append(Vector3(-42,38,-n))
		pontos.append(Vector3(45,38,-n))
	for n in range(393,410): pontos.append(Vector3(-13,38+2*clampf((n-395.5)/10.5,0,1),-n))
	return pontos


func _passarelas(cidade: Node3D) -> int:
	# A colisão ignora cantaria e arcos decorativos. Confira também os blocos
	# dos lotes, mesmo quando a câmera oculta a ponte vista do andar de baixo.
	# Nas passarelas, faixa central de 3,4 m entre 10 cm e 2 m sobre o piso.
	var faixas := {
		"Rampa sob a ponte": AABB(Vector3(-5.3,32.2,-349.5), Vector3(10.6,1.8,4.4)),
		"Ponte panorâmica": AABB(Vector3(-25,38.1,-349.05), Vector3(50,1.9,3.4)),
		"Passarela oeste": AABB(Vector3(-44.2,38.1,-383), Vector3(3.4,1.9,25)),
		"Passarela leste": AABB(Vector3(43.8,38.1,-383), Vector3(3.4,1.9,25)),
	}
	var obstaculos := {}
	for lote: MultiMeshInstance3D in cidade.find_children("*","MultiMeshInstance3D",true,false):
		var mm := lote.multimesh
		if not mm.mesh is BoxMesh:
			continue
		var caixa := mm.mesh.get_aabb()
		for i in mm.instance_count:
			var pose := lote.global_transform * mm.get_instance_transform(i)
			var bloco := pose * caixa
			for nome in faixas:
				# Teste também nos eixos da peça para não acusar o telhado inclinado da casa.
				var faixa: AABB = faixas[nome]
				if faixa.intersects(bloco) and caixa.intersects(pose.affine_inverse() * faixa):
					obstaculos[nome] = "%s em %s" % [lote.get_parent().name, bloco.get_center()]
	for nome in obstaculos:
		push_error("%s obstruída por %s" % [nome, obstaculos[nome]])
	print("Passarelas | Faixas: %d | Falhas: %d" % [faixas.size(), obstaculos.size()])
	return obstaculos.size()


func _validar() -> void:
	var mundo := CENA.instantiate()
	root.add_child(mundo)
	var capsula: CharacterBody3D = mundo.get_node("Capsula")
	var camera: Camera3D = mundo.get_node("Camera")
	capsula.set_physics_process(false)
	var verde := StandardMaterial3D.new()
	verde.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	verde.albedo_color = Color.GREEN
	for parte: MeshInstance3D in capsula.get_node("Astolfo").find_children("*", "MeshInstance3D", true, false):
		parte.material_override = verde

	var obstrucoes := _passarelas(mundo.get_node("Cidade"))
	var falhas := 0
	var pontos := _amostras()
	var vistas := PackedVector2Array()
	vistas.resize(pontos.size())
	var percurso := pontos.size()
	# Inclui as projeções dos telhados, toldos, grades da forja e escoras das minas.
	for lugar in [
		Vector3(-42,38,-381), Vector3(0,38,-347.35),
		Vector3.ZERO, Vector3(-9.5,0,-2.2), Vector3(-3.45,6,-139), Vector3(0,6,-148),
		Vector3(-10,28,-288), Vector3(0,28,-310), Vector3(0,28,-328), Vector3(0,32,-361),
		Vector3(-36,32,-368), Vector3(-15,32,-390), Vector3(34,32,-368),
		Vector3(90,24,-368), Vector3(0,40,-407), Vector3(42,32,-371), Vector3(45,38,-387), Vector3(-18.5,35,-352.8), Vector3(18.5,35,-352.8)
	]:
		for giro in range(0,360,30):
			for inclinacao in [12,34,64]:
				pontos.append(lugar)
				vistas.append(Vector2(giro, inclinacao))
	# Varredura opcional dos dois pisos, portão, fornalhas e escadarias.
	if OS.get_cmdline_user_args().has("--zona1"):
		for lugar in [
			Vector3(0,28,-310), Vector3(0,31,-344), Vector3(0,32,-354), Vector3(4,32,-363),
			Vector3(-15,32,-383.2), Vector3(14,32,-379), Vector3(0,32,-387), Vector3(0,36,-397),
			Vector3(-12,40,-408), Vector3(-42,38,-377), Vector3(45,38,-370), Vector3(0,38,-347.35),
			Vector3(-13,38,-395), Vector3(14,32,-382), Vector3(0,40,-409), Vector3(13,38,-347.35),
			Vector3(-24,38,-352.8), Vector3(24,38,-352.8), Vector3(-42,38,-357), Vector3(43.8,38,-355),
			Vector3(0,28,-326), Vector3(0,29,-336), Vector3(-13,39,-400.75), Vector3(0,39,-403.75),
			Vector3(14,40,-408), Vector3(0,32,-373), Vector3(18.5,35,-352.8), Vector3(-18.5,35,-352.8)
		]:
			for giro in range(0,360,6):
				for inclinacao in [10,17,28,40,54,69]:
					pontos.append(lugar)
					vistas.append(Vector2(giro, inclinacao))
	var raio := PhysicsRayQueryParameters3D.new()
	raio.exclude = [capsula.get_rid(), mundo.get_node("Exterior/Terreno/LimiteDeMarcha").get_rid()]
	for i in pontos.size():
		var p := pontos[i]
		capsula.position = p
		if i >= percurso:
			mundo._manual = true
			mundo._margem = 0
			mundo.azimute = vistas[i].x
			mundo.inclinacao = vistas[i].y
			mundo._alcance = 0
		await process_frame
		await RenderingServer.frame_post_draw
		var imagem := root.get_texture().get_image()
		var centro := camera.unproject_position(p + Vector3.UP)
		var escala := Vector2(imagem.get_size()) / root.get_visible_rect().size
		var pixel := Vector2i(centro * escala)
		var cor := Color.BLACK
		if Rect2i(Vector2i.ZERO, imagem.get_size()).has_point(pixel):
			cor = imagem.get_pixelv(pixel)
		raio.from = p + Vector3.UP * mundo.ALTURA_FOCO
		raio.to = camera.global_position
		var impacto := capsula.get_world_3d().direct_space_state.intersect_ray(raio)
		if cor.g < 0.6 or cor.r > 0.4 or not impacto.is_empty():
			if falhas < 150:
				push_error("Verifique a câmera em %s, ângulos %s" % [p, vistas[i]])
			falhas += 1
	print("Câmera | Amostras: %d | Falhas: %d" % [pontos.size(), falhas])
	quit(1 if falhas or obstrucoes else 0)
