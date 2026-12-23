extends SceneTree
## godot --headless --fixed-fps 60 --script res://mundo/teste/validar_cidade.gd
## Cada trajeto usa o piso e as colisões, sem teletransporte.
const CENA := preload("res://mundo/teste/06_cidade.tscn")
const Rota := preload("res://mundo/percurso.gd")
const CABECEIRA := Vector3(0, 28, -288)
const PONTE := Vector3(0, 28, -310)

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
	await _ir(Vector3(0,32,-353), "Passagem 0,32,-353")
	await _ir(Vector3(-13,32,-352.8), "Passagem -13,32,-352.8")
	await _ir(Vector3(-25,38,-352.8), "Passagem -25,38,-352.8")
	await _ir(Vector3(-25,38,-347.35), "Passagem -25,38,-347.35")
	await _ir(Vector3(25,38,-347.35), "Passagem 25,38,-347.35")
	await _ir(Vector3(25,38,-352.8), "Passagem 25,38,-352.8")
	await _ir(Vector3(45,38,-353), "Passagem 45,38,-353")
	await _ir(Vector3(45,38,-387), "Passagem 45,38,-387")
	await _ir(Vector3(45,38,-353), "Passagem 45,38,-353")
	await _ir(Vector3(25,38,-353), "Passagem 25,38,-353")
	await _ir(Vector3(13,32,-352.8), "Passagem 13,32,-352.8")
	await _ir(Vector3(0,32,-353), "Passagem 0,32,-353")
	await _ir(Vector3(0,32,-361), "Passagem 0,32,-361")
	await _ir(Vector3(5,32,-361), "Passagem 5,32,-361")
	await _ir(Vector3(5,32,-368), "Passagem 5,32,-368")
	await _ir(Vector3(36,32,-368), "Passagem 36,32,-368")
	await _ir(Vector3(90,24,-368), "Passagem 90,24,-368")
	# As 3 bocas das Minas abrem túneis contínuos para o Complexo Subterrâneo (Ala Central, Oeste e Leste).
	await _ir(Vector3(90,24,-390), "Ponte de Lava (Ala Central)")
	await _ir(Vector3(90,24,-412.5), "Arena do Golem de Pedra")
	await _bloqueio(Vector3(90,24,-420.2), Vector3.FORWARD, "Guarda-corpo norte da Arena")
	await _ir(Vector3(90,24,-368), "Retorno da Ala Central")
	await _ir(Vector3(82,24,-368), "Acesso à Boca Oeste")
	await _ir(Vector3(82,24,-386), "Entrada Ala Oeste")
	await _ir(Vector3(70.5,24,-388.5), "Pé da rampa do Andaime Oeste")
	await _ir(Vector3(70.5,26.6,-401), "Patamar Alto da Ala Oeste")
	await _ir(Vector3(70.5,24,-388.5), "Descida do Andaime Oeste")
	await _ir(Vector3(82,24,-386), "Saída Ala Oeste")
	await _ir(Vector3(82,24,-368), "Retorno da Ala Oeste")
	await _ir(Vector3(98,24,-368), "Acesso à Boca Leste")
	await _ir(Vector3(98,24,-386), "Entrada Ala Leste")
	await _ir(Vector3(107,24,-390), "Sala das Estátuas (Cripta Leste)")
	await _bloqueio(Vector3(107,24,-398), Vector3.FORWARD, "Grade Espadas trancada")
	await _ir(Vector3(98,24,-386), "Saída Ala Leste")
	await _ir(Vector3(98,24,-368), "Retorno da Ala Leste")
	await _ir(Vector3(90,24,-368), "Volta do túnel")
	await _ir(Vector3(36,32,-368), "Passagem 36,32,-368")
	await _ir(Vector3(5,32,-368), "Passagem 5,32,-368")
	await _ir(Vector3(5,32,-361), "Passagem 5,32,-361")
	await _ir(Vector3(0,32,-361), "Passagem 0,32,-361")
	await _ir(Vector3(-5,32,-361), "Passagem -5,32,-361")
	await _ir(Vector3(-5,32,-368), "Passagem -5,32,-368")
	await _ir(Vector3(-26,32,-368), "Passagem -26,32,-368")
	await _ir(Vector3(-26,32,-365), "Passagem -26,32,-365")
	await _ir(Vector3(-36.2,32,-365), "Passagem -36.2,32,-365")
	await _ir(Vector3(-36.2,32,-371), "Passagem -36.2,32,-371")
	await _ir(Vector3(-36.2,32,-365), "Passagem -36.2,32,-365")
	await _ir(Vector3(-26,32,-365), "Passagem -26,32,-365")
	await _ir(Vector3(-26,32,-368), "Passagem -26,32,-368")
	await _ir(Vector3(-5,32,-368), "Passagem -5,32,-368")
	await _ir(Vector3(-5,32,-383), "Passagem -5,32,-383")
	await _ir(Vector3(-15,32,-383), "Passagem -15,32,-383")
	await _ir(Vector3(-15,32,-393), "Passagem -15,32,-393")
	await _ir(Vector3(-15,32,-383), "Passagem -15,32,-383")
	await _ir(Vector3(0,32,-383), "Passagem 0,32,-383")
	await _ir(Vector3(0,40,-409), "Passagem 0,40,-409")
	await _bloqueio(Vector3(0,40,-412), Vector3.FORWARD, "Portão real")
	await _ir(Vector3(0,32,-383), "Passagem 0,32,-383")
	await _ir(Vector3(-5,32,-383), "Passagem -5,32,-383")
	await _ir(Vector3(-5,32,-353), "Passagem -5,32,-353")
	await _ir(Vector3(-13,32,-353), "Passagem -13,32,-353")
	await _ir(Vector3(-25,38,-352.8), "Passagem -25,38,-352.8")
	await _ir(Vector3(-42,38,-353), "Passagem -42,38,-353")
	await _ir(Vector3(-42,38,-388), "Passagem -42,38,-388")
	await _ir(Vector3(-23,38,-388), "Passagem -23,38,-388")
	await _ir(Vector3(-23,38,-392.5), "Passagem -23,38,-392.5")
	await _ir(Vector3(-13,38,-392.5), "Passagem -13,38,-392.5")
	await _ir(Vector3(-13,40,-408.5), "Passagem -13,40,-408.5")
	await _ir(Vector3(-13,38,-392.5), "Passagem -13,38,-392.5")
	await _ir(Vector3(-23,38,-392.5), "Passagem -23,38,-392.5")
	await _ir(Vector3(-23,38,-388), "Passagem -23,38,-388")
	await _ir(Vector3(-42,38,-388), "Passagem -42,38,-388")
	await _ir(Vector3(-42,38,-353), "Passagem -42,38,-353")
	await _ir(Vector3(-25,38,-352.8), "Passagem -25,38,-352.8")
	await _ir(Vector3(-13,32,-353), "Passagem -13,32,-353")
	await _ir(Vector3(0,32,-353), "Passagem 0,32,-353")
	await _ir(Vector3(0,28,-288), "Passagem 0,28,-288")
	await _ir(Vector3(-10,28,-288), "Passagem -10,28,-288")
	await _ir(Vector3(0,28,-288), "Passagem 0,28,-288")
	print("Cidade | Verificações: %d | Falhas: %d" % [verificacoes, falhas])
	quit(1 if falhas else 0)
