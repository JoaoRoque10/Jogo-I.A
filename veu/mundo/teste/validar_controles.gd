extends SceneTree
## Entrada sintética pelo Input Map. Rode com --fixed-fps 60.
const CENA := preload("res://mundo/teste/06_cidade.tscn")
var falhas := 0
var total := 0
var cena: Node3D
var corpo: CharacterBody3D
var animador: AnimationPlayer
var camera: Camera3D


func _initialize() -> void:
	_validar.call_deferred()


func _teste(ok: bool, nome: String) -> void:
	total += 1
	if not ok:
		push_error(nome + " em " + str(corpo.position))
		falhas += 1
	else:
		print("OK  ", nome)


func _quadros(n: int) -> void:
	for i in n:
		await physics_frame


func _tecla(tecla: Key, pressionada: bool) -> void:
	var entrada := InputEventKey.new()
	entrada.keycode = tecla
	entrada.physical_keycode = tecla
	entrada.pressed = pressionada
	entrada.shift_pressed = tecla == KEY_SHIFT and pressionada
	Input.parse_input_event(entrada)
	Input.flush_buffered_events()


func _botao(botao: MouseButton, pressionado: bool) -> void:
	var entrada := InputEventMouseButton.new()
	entrada.button_index = botao
	entrada.pressed = pressionado
	Input.parse_input_event(entrada)
	Input.flush_buffered_events()


func _girar(dx: float, dy: float) -> void:
	var entrada := InputEventMouseMotion.new()
	entrada.relative = Vector2(dx, dy)
	entrada.screen_relative = entrada.relative
	Input.parse_input_event(entrada)
	Input.flush_buffered_events()


func _validar() -> void:
	cena = CENA.instantiate()
	root.add_child(cena)
	corpo = cena.get_node("Capsula")
	camera = cena.get_node("Camera")
	animador = corpo.get_node("Astolfo/AnimationPlayer")
	await _quadros(15)
	_teste(corpo.is_on_floor() and not corpo.get_node("Forma").visible, "Colisor no piso e cápsula oculta")
	for clipe in [&"Idle_A", &"Walking_A", &"Running_A"]:
		_teste(animador.get_animation(clipe).loop_mode == Animation.LOOP_LINEAR, "Loop " + clipe)
	_teste(animador.current_animation == "Idle_A", "Repouso")
	_tecla(KEY_W, true)
	await _quadros(10)
	var inicio := corpo.position
	await _quadros(60)
	_teste(is_equal_approx(inicio.z-corpo.position.z, 4.6), "Caminhada de 4,60 m em um segundo")
	_teste(animador.current_animation == "Walking_A", "Caminhada")
	_tecla(KEY_SHIFT, true)
	await _quadros(10)
	inicio = corpo.position
	await _quadros(60)
	_teste(absf(inicio.z-corpo.position.z-7.36) < 0.01, "Corrida de 7,36 m em um segundo")
	_teste(animador.current_animation == "Running_A", "Corrida")
	_tecla(KEY_SHIFT, false)
	await _quadros(5)
	_teste(animador.current_animation == "Walking_A", "Soltar Shift")
	_tecla(KEY_W, false)
	await _quadros(12)
	_teste(animador.current_animation == "Idle_A", "Parada")
	corpo.position = cena.get_node("Cidade/Centro/Praca").global_position + Vector3.UP*0.04
	await _quadros(12)
	_botao(MOUSE_BUTTON_RIGHT, true)
	_girar(-90.0/cena.sensibilidade, 0)
	await _quadros(4)
	_botao(MOUSE_BUTTON_RIGHT, false)
	var angulo := camera.rotation
	_girar(120, 10)
	await _quadros(12)
	_teste(absf(rad_to_deg(angulo.y)-90) < 0.01 and camera.rotation.is_equal_approx(angulo), "Giro de 90° mantido ao soltar")
	for par in [[KEY_W, Vector3.LEFT], [KEY_S, Vector3.RIGHT], [KEY_A, Vector3.BACK], [KEY_D, Vector3.FORWARD]]:
		_tecla(par[0], true)
		await _quadros(20)
		var frente: Vector3 = corpo.get_node("Astolfo").global_basis.z.normalized()
		_teste(corpo.velocity.normalized().dot(par[1]) > 0.999 and frente.dot(par[1]) > 0.99, "Movimento e frente de Astolfo com " + OS.get_keycode_string(par[0]))
		_tecla(par[0], false)
		await _quadros(3)
	for botao in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var anterior: float = cena.distancia
		_botao(botao, true)
		_botao(botao, false)
		await _quadros(4)
		_teste(cena.distancia < anterior if botao == MOUSE_BUTTON_WHEEL_UP else cena.distancia > anterior, "Zoom " + str(botao))
	_botao(MOUSE_BUTTON_RIGHT, true)
	_girar(0, -2000)
	await _quadros(3)
	_teste(cena.inclinacao == cena.MAX_INCLINACAO, "Inclinação máxima")
	_girar(0, 2000)
	await _quadros(3)
	_teste(cena.inclinacao == cena.MIN_INCLINACAO, "Inclinação mínima")
	_botao(MOUSE_BUTTON_RIGHT, false)
	_tecla(KEY_F, true)
	_tecla(KEY_F, false)
	await _quadros(4)
	_teste(absf(camera.rotation.y) < 0.001, "Retorno ao norte")
	# Início ao sul da tenda, eixo da porta da biblioteca e portão da montanha.
	var biblioteca: Vector3 = cena.get_node("Cidade/Biblioteca/Porta").global_position
	for porta in [Vector3(-12,28,-285), biblioteca + Vector3.BACK*6, Vector3(0,28,-324)]:
		corpo.position = porta + Vector3.UP*0.12
		await _quadros(10)
		_tecla(KEY_SHIFT, true)
		_tecla(KEY_W, true)
		await _quadros(50)
		_tecla(KEY_W, false)
		_tecla(KEY_S, true)
		_teste(corpo.is_on_floor() and porta.z - corpo.position.z > 5.7, "Entrada correndo " + str(porta))
		await _quadros(50)
		_tecla(KEY_S, false)
		_tecla(KEY_SHIFT, false)
		await _quadros(5)
		_teste(corpo.position.distance_to(porta) < 0.3 and corpo.is_on_floor(), "Retorno correndo " + str(porta))
	print("Controles | Verificações: %d | Falhas: %d" % [total, falhas])
	quit(1 if falhas else 0)
