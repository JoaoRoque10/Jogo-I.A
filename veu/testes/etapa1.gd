extends SceneTree
## Executar com --path veu --headless --fixed-fps 60 --script res://testes/etapa1.gd

var erros := 0
var sala
var heroi: CharacterBody3D
var camera: Camera3D


func _initialize() -> void:
	_executar.call_deferred()


func conferir(ok: bool, nome: String) -> void:
	if ok:
		print("OK  ", nome)
	else:
		erros += 1
		push_error(nome)


func esperar(quadros: int) -> void:
	for i in quadros:
		await physics_frame


func tecla(codigo: Key) -> void:
	for pressionada in [true, false]:
		var evento := InputEventKey.new()
		evento.physical_keycode = codigo
		evento.pressed = pressionada
		Input.parse_input_event(evento)
		await process_frame


func andar(acoes: Array, quadros: int) -> Vector3:
	var inicio := heroi.position
	for acao in acoes:
		Input.action_press(acao)
	await esperar(quadros)
	for acao in acoes:
		Input.action_release(acao)
	var deslocamento := heroi.position - inicio
	return deslocamento.slide(Vector3.UP)


func _executar() -> void:
	sala = load("res://cenas/cabana.tscn").instantiate()
	root.add_child(sala)
	heroi = sala.get_node("Astolfo")
	camera = sala.get_node("Orbita/Camera")
	await esperar(15)
	conferir(heroi.is_on_floor(), "Astolfo começa no piso")
	conferir(camera.current and camera.projection == Camera3D.PROJECTION_ORTHOGONAL, "Câmera ortográfica")
	await tecla(KEY_E)
	conferir(not sala.lendo and sala.atual == "", "Sem interação à distância")
	var inicio := heroi.position
	await esperar(1)
	var reto := await andar(["frente"], 10)
	heroi.position = inicio
	var diagonal := await andar(["frente", "direita"], 10)
	conferir(reto.length() > 0.5 and absf(reto.length() - diagonal.length()) < 0.01, "Diagonal normalizada")
	await andar(["girar_esquerda"], 54)
	conferir(absf(camera.global_basis.z.x) > 0.65 and camera.global_basis.z.z < 0.0, "Rotação por Q")
	var frente := -camera.global_basis.z.slide(Vector3.UP).normalized()
	var apos_giro := await andar(["frente"], 9)
	conferir(apos_giro.normalized().dot(frente) > 0.999, "W acompanha o giro")
	await esperar(30)
	conferir(sala.get_node("Orbita").position.distance_to(heroi.position + Vector3.UP*0.9) < 0.05, "Câmera segue o personagem")
	await tecla(KEY_EQUAL)
	await esperar(20)
	conferir(camera.size < 9.0, "Zoom pelo teclado")
	var roda := InputEventMouseButton.new()
	roda.button_index = MOUSE_BUTTON_WHEEL_DOWN
	roda.pressed = true
	Input.parse_input_event(roda)
	await esperar(20)
	conferir(camera.size > 9.4, "Zoom pela roda")
	await tecla(KEY_F)
	conferir(absf(camera.global_rotation.y - deg_to_rad(30)) < 0.01, "Restaurar câmera")
	heroi.position = sala.get_node("Anao").position + Vector3(1.12, 0.01, 0.0)
	await esperar(8)
	await tecla(KEY_E)
	conferir(sala.atual == "anao" and sala.lendo, "Interagir com o velho anão")
	await tecla(KEY_ESCAPE)
	conferir(not sala.lendo, "Esc fecha a interação")
	heroi.position = sala.get_node("Provisoes").position + Vector3(0, 0.01, 1.4)
	await esperar(8)
	await tecla(KEY_E)
	conferir(sala.atual == "provisoes" and sala.lendo, "Examinar provisões")
	var antes := heroi.position
	await andar(["frente"], 14)
	conferir(heroi.position.z >= -0.71 + 0.71 + 0.34 and heroi.position.z < antes.z, "Colisão com a mesa")
	await andar(["tras"], 38)
	conferir(not sala.lendo and sala.atual == "", "Afastar fecha o texto")
	heroi.position = Vector3(-1.0, 0.01, 2.0)
	await andar(["tras"], 65)
	conferir(heroi.position.z <= 4.67 and heroi.position.z > 4.5 and heroi.is_on_floor(), "Parede oculta mantém colisão")
	print("Etapa 1 | Falhas: ", erros)
	quit(1 if erros else 0)
