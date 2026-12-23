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
	# Ponte, rampa da praça e subida ao castelo.
	for n in range(int(Rota.FIM), 412):
		var y := 28 + 4*clampf((n-332.0)/16, 0, 1) + 8*clampf((n-386.0)/20, 0, 1)
		pontos.append(Vector3(0, y, -n))
	# Eixo das oficinas, biblioteca, trilho principal e casa.
	for x in range(-50, 100):
		# Contorne os caixotes entre os trilhos, inclusive com a física suspensa.
		var z := -368.0 + maxf(0.0, 1.6 - absf(x-92.0)*0.6)
		pontos.append(Vector3(x, 32 - 8*clampf((x-48.0)/28, 0, 1), z))
	for n in range(368, 395):
		pontos.append(Vector3(-13, 32, -n))
	for n in range(368, 380):
		pontos.append(Vector3(88, 24, -n))
	for n in range(286, 296):
		pontos.append(Vector3(-12, 28, -n))
	return pontos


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

	var falhas := 0
	var pontos := _amostras()
	var vistas := PackedVector2Array()
	vistas.resize(pontos.size())
	var percurso := pontos.size()
	# Inclui as projeções dos telhados, toldos, grades da forja e escoras das minas.
	for lugar in [
		Vector3.ZERO, Vector3(-9.5,0,-2.2), Vector3(-3.45,6,-139), Vector3(0,6,-148),
		Vector3(-12,28,-293), Vector3(0,28,-310), Vector3(0,28,-328), Vector3(0,32,-368),
		Vector3(-36,32,-368), Vector3(-13,32,-390), Vector3(34,32,-368),
		Vector3(88,24,-368), Vector3(0,40,-407), Vector3(42,32,-371)
	]:
		for giro in range(0,360,30):
			for inclinacao in [12,34,64]:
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
			if falhas < 8:
				push_error("Verifique a câmera em %s, ângulos %s" % [p, vistas[i]])
			falhas += 1
	print("Câmera | Amostras: %d | Falhas: %d" % [pontos.size(), falhas])
	quit(1 if falhas else 0)
