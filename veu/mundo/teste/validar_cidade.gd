extends SceneTree
## godot --headless --fixed-fps 60 --script res://mundo/teste/validar_cidade.gd
## Cada trajeto usa o piso e as colisões, sem teletransporte.
const CENA := preload("res://mundo/teste/06_cidade.tscn")
const Rota := preload("res://mundo/percurso.gd")
const CABECEIRA := Vector3(0, 28, -288)
const PONTE := Vector3(0, 28, -310)
const CENTRO := Vector3(0, 32, -368)
const COMERCIO := Vector3(34, 32, -368)
const MINAS := Vector3(88, 24, -368)
const ESQUINA := Vector3(-13, 32, -368)
const PATIO := Vector3(-12, 28, -288)

var capsula: CharacterBody3D
var falhas := 0
var verificacoes := 0


func _initialize() -> void:
	_validar.call_deferred()


func _verificar(ok: bool, nome: String) -> void:
	verificacoes += 1
	if ok:
		print("OK  ", nome)
	else:
		falhas += 1
		push_error("%s em %s" % [nome, capsula.global_position])


func _comandar(d: Vector3) -> void:
	for acao in ["esquerda", "direita", "frente", "tras"]:
		Input.action_release(acao)
	if not is_zero_approx(d.x):
		Input.action_press("direita" if d.x > 0 else "esquerda", absf(d.x))
	if not is_zero_approx(d.z):
		Input.action_press("tras" if d.z > 0 else "frente", absf(d.z))


func _ir(destino: Vector3, nome: String) -> void:
	# Orçamento de 2 m/s, metade da velocidade normal, para tolerar as rampas.
	var limite := ceili(capsula.global_position.distance_to(destino) * 30) + 60
	var melhor := INF
	var sem_avanco := 0
	for quadro in mini(limite, 3600):
		var delta := (destino - capsula.global_position).slide(Vector3.UP)
		var falta := delta.length()
		if falta < 0.08 or sem_avanco >= 60 or capsula.global_position.y < 20:
			break
		if falta < melhor - 0.1:
			melhor = falta
			sem_avanco = 0
		else:
			sem_avanco += 1
		_comandar(delta.normalized())
		await physics_frame
	_comandar(Vector3.ZERO)
	for i in 4:
		await physics_frame
	_verificar(capsula.is_on_floor() and capsula.global_position.distance_to(destino) < 0.5, nome)


func _bloqueio(limite: Vector3, direcao: Vector3, nome: String) -> void:
	# Insistir contra a barreira para distinguir colisão de uma parada antecipada.
	var distancia := (limite - capsula.global_position).dot(direcao)
	var quadros := clampi(ceili(distancia * 15) + 60, 60, 360)
	_comandar(direcao)
	for i in quadros:
		await physics_frame
	var restante := limite - capsula.global_position
	var folga := restante.dot(direcao)
	var contato := capsula.is_on_wall() and capsula.is_on_floor()
	_comandar(Vector3.ZERO)
	# A coordenada de referência é a face externa, não o centro da cápsula.
	_verificar(contato and folga >= 0 and folga < 1.5 and restante.slide(direcao).length() < 0.5, nome)


func _marcos(cena: Node3D) -> void:
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = capsula.get_node("Fisica").shape
	consulta.exclude = [capsula.get_rid()]
	var espaco := capsula.get_world_3d().direct_space_state
	for marco: Marker3D in cena.find_children("*","Marker3D",true,false):
		consulta.transform = Transform3D(Basis.IDENTITY,marco.global_position+Vector3.UP*1.03)
		_verificar(espaco.intersect_shape(consulta,1).is_empty(), "Espaço livre em "+str(marco.get_path()))


func _trilha() -> void:
	var passos := 0
	while -capsula.position.z < 287.96 and passos < 6700:
		var alvo := Rota.centro(-capsula.position.z+0.55)
		_comandar((alvo-capsula.position).slide(Vector3.UP).normalized())
		await physics_frame
		passos += 1
	_comandar(Vector3.ZERO)
	_verificar(passos < 6700 and capsula.position.distance_to(CABECEIRA)<0.8,"Cabana, clareira e subida")


func _validar() -> void:
	var cena := CENA.instantiate()
	root.add_child(cena)
	# Percurso no referencial norte. A órbita tem testes próprios em validar_controles.
	cena.set_process(false)
	capsula = cena.get_node("Capsula")
	for i in 24:
		await physics_frame
	_marcos(cena)
	await _trilha()
	await _ir(CABECEIRA, "Piso da cabeceira")
	await _ir(PONTE, "Meio da ponte")
	for lado in [Vector3.LEFT, Vector3.RIGHT]:
		await _bloqueio(PONTE + lado * 5, lado, "Parapeito da ponte %s" % lado)
		await _ir(PONTE, "Retorno do parapeito")
	await _ir(CENTRO, "Travessia pelo portão até a praça")

	await _ir(Vector3(-34, 32, -368), "Grande forja")
	await _ir(CENTRO, "Volta da forja")
	await _ir(ESQUINA, "Acesso à biblioteca")
	await _ir(Vector3(-13, 32, -390), "Biblioteca")
	await _ir(ESQUINA, "Saída da biblioteca")
	await _ir(CENTRO, "Volta da biblioteca")
	await _ir(COMERCIO, "Oficinas e comércio")
	await _ir(CENTRO, "Volta do comércio")
	await _ir(MINAS, "Descida da rampa até as minas")
	await _bloqueio(Vector3(88, 24, -380), Vector3.FORWARD, "Túnel principal bloqueado")
	await _ir(MINAS, "Retorno do túnel")
	await _ir(CENTRO, "Subida da rampa até a praça")
	await _ir(Vector3(0, 40, -407), "Esplanada do castelo")
	await _bloqueio(Vector3(0, 40, -412), Vector3.FORWARD, "Porta do castelo fechada")
	await _ir(CENTRO, "Volta do castelo")

	await _ir(CABECEIRA, "Travessia de volta pela ponte")
	await _ir(PATIO, "Pátio da família de Dom")
	await _ir(Vector3(-12, 28, -293), "Casa da família de Dom")
	await _ir(PATIO, "Saída da casa")
	await _ir(CABECEIRA, "Retorno à cabeceira")
	await _ir(CENTRO, "Volta da casa ao centro")
	print("Cidade | Verificações: %d | Falhas: %d" % [verificacoes, falhas])
	quit(1 if falhas else 0)
