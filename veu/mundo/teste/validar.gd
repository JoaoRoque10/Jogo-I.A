extends SceneTree
## Percorre o eixo por meio das mesmas ações do teclado e testa os limites por contato.
const Rota := preload("res://mundo/percurso.gd")
const CENA := preload("res://mundo/teste/05_exterior.tscn")
var falhas := 0
var capsula: CharacterBody3D
var cena: Node3D


func _initialize() -> void:
	_validar.call_deferred()


func _verificar(condicao: bool, nome: String) -> void:
	if condicao:
		print("OK  ",nome)
	else:
		falhas += 1
		push_error(nome + " em " + str(capsula.position))


func _esperar(quadros: int) -> void:
	for i in quadros:
		await physics_frame


func _comandar(d: Vector3) -> void:
	for acao in ["esquerda","direita","frente","tras"]:
		Input.action_release(acao)
	if d.x != 0:
		Input.action_press("direita" if d.x > 0 else "esquerda",absf(d.x))
	if d.z != 0:
		Input.action_press("tras" if d.z > 0 else "frente",absf(d.z))


func _partir(pos: Vector3) -> void:
	capsula.position = pos+Vector3.UP*0.12
	capsula.velocity = Vector3.ZERO
	await _esperar(18)


func _andar(pos: Vector3, direcao: Vector3, segundos: float) -> void:
	await _partir(pos)
	_comandar(direcao)
	await _esperar(roundi(segundos*60))
	_comandar(Vector3.ZERO)
	await _esperar(4)


func _validar() -> void:
	cena = CENA.instantiate()
	root.add_child(cena)
	capsula = cena.get_node("Capsula")
	await _esperar(24)
	_verificar(capsula.is_on_floor(), "Nascimento no piso")
	var marcos := cena.get_node("Exterior/Marcos")
	_verificar(marcos.get_child_count() == 11, "Onze Marker3D")
	for marco: Marker3D in marcos.get_children():
		await _partir(marco.global_position)
		_verificar(capsula.is_on_floor() and capsula.position.distance_to(marco.global_position)<0.18,marco.name)
	await _partir(Vector3.ZERO)
	var metros := 0.0
	var passos := 0
	var anterior := capsula.position
	var tocando := true
	while -capsula.position.z < Rota.FIM-0.95 and passos < 7200:
		var alvo := Rota.centro(-capsula.position.z+0.55)
		_comandar((alvo-capsula.position).slide(Vector3.UP).normalized())
		await physics_frame
		metros += capsula.position.distance_to(anterior)
		anterior = capsula.position
		passos += 1
		tocando = tocando and capsula.is_on_floor()
	_comandar(Vector3.ZERO)
	var segundos := passos/60.0
	print("Distância %.1f m | Duração %.1f s | Posição final %s" % [metros, segundos, capsula.position])
	_verificar(metros > 350 and metros < 370 and segundos > 60 and segundos < 120, "Extensão e duração")
	_verificar(tocando, "Contato contínuo com o piso")
	_verificar(capsula.position.y > 27.9 and capsula.position.z < -291, "Chegada à montanha")
	await _andar(Vector3(0,28,-290), Vector3.FORWARD, 2)
	_verificar(capsula.position.z > -292 and capsula.position.z < -291, "Portão bloqueado")
	await _andar(Vector3(0,0,-18), Vector3.LEFT, 6)
	_verificar(capsula.position.x > -19 and capsula.position.x < -18, "Castelo bloqueado")
	await _andar(Vector3(0,0,-18), Vector3.RIGHT, 6)
	_verificar(capsula.position.x > 16 and capsula.position.x < 19, "Lago bloqueado")
	await _andar(Vector3(-9.5,0,0), Vector3.FORWARD, 1.7)
	_verificar(capsula.position.z > -3.2 and capsula.position.z < -2.8, "Parede da cabana")
	await _andar(Vector3(-11,6,-142), Vector3.FORWARD, 3.4)
	_verificar(capsula.position.y > 8.38 and capsula.is_on_floor(), "Rampa do platô")
	await _andar(Vector3(0,6,-139), Vector3.LEFT, 2)
	_verificar(capsula.position.x > -5.6 and capsula.position.x < -3, "Rocha de cobertura")
	await _andar(Vector3.ZERO, Vector3.BACK, 4)
	_verificar(capsula.position.z <= 9.0 and capsula.is_on_floor(), "Borda sul")
	for n in [45,83,146,196,241,264]:
		for lado in [1,-1]:
			await _andar(Rota.centro(n), Vector3.RIGHT*lado, 5.5)
			var atual := -capsula.position.z
			_verificar(absf(capsula.position.x-Rota.eixo(atual)) <= Rota.margem(atual)+0.1 and capsula.is_on_floor(), "Borda %d lado %d" % [n,lado])
	print("Falhas: ", falhas)
	quit(1 if falhas else 0)
