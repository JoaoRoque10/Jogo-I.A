extends SceneTree
## Varredura a partir da praça. Complementa o percurso físico de validar_cidade.gd.
const CENA := preload("res://mundo/teste/06_cidade.tscn")
const PASSO := 0.25
const LIMITE_SUL := -286.0 # Encontro com a estrada da cabana.
const LIMITE_AMOSTRAS := 240000
const FOLGA := 0.12


func _initialize() -> void:
	_validar.call_deferred()


func _validar() -> void:
	var cena := CENA.instantiate()
	root.add_child(cena)
	for i in 4:
		await physics_frame
	var origem: Vector3 = cena.get_node("Cidade/Centro/Praca").global_position
	var capsula: CharacterBody3D = cena.get_node("Capsula")
	var fisica: CollisionShape3D = capsula.get_node("Fisica")
	var espaco := capsula.get_world_3d().direct_space_state
	var corpo := PhysicsShapeQueryParameters3D.new()
	corpo.shape = fisica.shape
	corpo.exclude = [capsula.get_rid()]
	var sonda := PhysicsRayQueryParameters3D.new()
	sonda.exclude = corpo.exclude

	# A altura de cada vizinho parte do piso alcançado, inclusive nas rampas.
	# A mesma coluna pode ter uma rua e também uma passarela.
	var inicio := Vector3i(0,roundi(origem.y),0)
	var alturas := {inicio: origem.y}
	var vistos := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	var indice := 0
	var quedas: Array[Vector3] = []
	while indice < fila.size() and indice < LIMITE_AMOSTRAS:
		var chave := fila[indice]
		indice += 1
		for lado: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var proxima := chave + Vector3i(lado.x,0,lado.y)
			if vistos.has(proxima):
				continue
			vistos[proxima] = true
			var p := Vector3(origem.x + PASSO*proxima.x, alturas[chave], origem.z + PASSO*proxima.z)
			if p.z > LIMITE_SUL:
				continue
			sonda.from = p + Vector3.UP*PASSO
			sonda.to = p - Vector3.UP*(PASSO + 0.02)
			var piso := espaco.intersect_ray(sonda)
			if not piso.is_empty():
				p.y = piso.position.y
			corpo.transform = Transform3D(Basis.IDENTITY, p + fisica.position + Vector3.UP*FOLGA)
			if not espaco.intersect_shape(corpo, 1).is_empty():
				continue
			if piso.is_empty():
				quedas.append(p)
				continue
			proxima.y=roundi(p.y)
			if alturas.has(proxima): continue
			vistos[proxima]=true
			alturas[proxima] = p.y
			fila.append(proxima)

	var falhas := quedas.size()
	if indice < fila.size():
		push_error("A varredura ultrapassou o limite de amostras.")
		falhas += 1
	for p in quedas:
		push_error("Borda sem proteção perto de " + str(p))
	var marcos := cena.get_node("Cidade").find_children("*", "Marker3D", true, false)
	for marco: Marker3D in marcos:
		var delta := (marco.global_position - origem) / PASSO
		var celula := Vector3i(roundi(delta.x), roundi(marco.global_position.y), roundi(delta.z))
		if not alturas.has(celula) or absf(alturas[celula] - marco.global_position.y) > PASSO:
			push_error("Sem rota até " + str(marco.get_path()))
			falhas += 1
	print("Bordas | Amostras: %d | Marcos: %d | Falhas: %d" % [indice, marcos.size(), falhas])
	quit(1 if falhas else 0)
