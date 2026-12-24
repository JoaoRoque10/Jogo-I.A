extends "res://mundo/teste/percorrer.gd"
## Mantém os enquadramentos do vale até o primeiro giro manual. F restaura o modo guiado.
@export_node_path("Marker3D") var ponto_de_teste: NodePath
## Pode ser ativado também com -- --leve sem salvar a cena.
@export var perfil_leve := false
@export_group("Órbita")
@export_range(0.03, 0.8, 0.01) var sensibilidade := 0.23
@export_range(3, 22, 0.1, "suffix:m") var distancia_inicial := 11.5
@export_range(0.1, 2.0, 0.05) var passo_zoom := 1.0
const MIN_INCLINACAO := 9.0
const MAX_INCLINACAO := 73.0
const ALTURA_FOCO := 1.03
const Construcao := preload("res://mundo/cidade/pecas/construcao.gd")

var recortes: Array[Node]
var recortes_cabana: Array[Node]
var _area_teto_cabana: Area3D
var azimute := 0.0
var inclinacao := 24.0
var distancia := 11.5
var _alcance := 0.0
var _margem := 0.0
var _caverna_ant := -1.0
var _manual := false
var _arrastando := false
var _modo_anterior := Input.MOUSE_MODE_VISIBLE
var _consulta := PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	if perfil_leve or OS.get_cmdline_user_args().has("--leve"):
		$Exterior/Poente.shadow_enabled = false
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	recortes = get_tree().get_nodes_in_group("ocultar_frente")
	recortes_cabana = get_tree().get_nodes_in_group("ocultar_cabana")
	var esfera := SphereShape3D.new()
	esfera.radius = 0.22
	_consulta.shape = esfera
	_consulta.collide_with_areas = true
	_consulta.collision_mask = 3
	_consulta.exclude = [jogador.get_rid(), $Exterior/Terreno/LimiteDeMarcha.get_rid()]
	_proteger_lente()
	distancia = distancia_inicial
	super()
	if not ponto_de_teste.is_empty():
		jogador.position = get_node(ponto_de_teste).global_position + Vector3.UP*0.18
		_atualizar()


func _proteger_lente() -> void:
	# Os beirais e ornamentos avançam além da colisão de caminhada. Áreas na camada
	# 2 limitam a lente sem mudar a largura das portas ou bloquear o personagem.
	_area_teto_cabana = _limite($Exterior/Patio/Forja, Vector3(0,4.35,0), Vector3(9.1,3.8,8.4))
	_limite($Exterior/Patio/Forja, Vector3(6,2.8,1), Vector3(4,1.2,2.6))
	_limite($Cidade/Castelo, Vector3(0,6.8,0.94), Vector3(10.6,11.6,1.88))
	for lado in [-1,1]:
		_limite($Cidade/Castelo, Vector3(lado*10.6,7,0.9), Vector3(10.6,14,2.7))
		_limite($Cidade/Chegada, Vector3(lado*8,7,0), Vector3(8,14,10))
	# As peças decorativas limitam a lente, sem afetar a passagem de Astolfo.
	for local in $Cidade.get_children():
		if local is Construcao:
			for caixa in local.limites_lente:
				_limite(local, caixa.get_center(), caixa.size)
	for lado in [-1,1]:
		_limite($Cidade/CasaDom, Vector3(10.6,1.55,6.2*lado), Vector3(0.4,3.2,1.8))
		_limite($Cidade/Castelo, Vector3(lado*13.2,3.65,2.56), Vector3(1.0,2.0,1.42))
		_limite($Cidade/Escarpa,Vector3(lado*10.5,34,-335.5),Vector3(7.6,30,9.7))
		# O bronze e os estandartes salientam-se além das colunas centrais.
		for z in [-8.4,8.4]:
			_limite($Cidade/Centro,Vector3(lado*8.4,8.6,z+0.15),Vector3(2.34,17.2,2.74))
		_limite($Cidade/Escarpa,Vector3(lado*28,48,-342),Vector3(18,12,5.5))
		_limite($Cidade/Centro,Vector3(14+lado*6.8,4.6,-17.6),Vector3(1.86,9.2,1.86))
		# Laterais do túnel, topo do arco e contrafortes sob o tabuleiro.
		_limite($Cidade/Chegada, Vector3(6.15*lado,4,-12), Vector3(1.65,9,16))
		_limite($Cidade/BairroAlto, Vector3(5.5*lado,2.7,20.65), Vector3(3.3,4.4,4.6))
		_limite($Cidade/BairroAlto, Vector3(2.7*lado,4.5,20.65), Vector3(2.4,1.8,4.6))
		_limite($Cidade/Centro, Vector3(6.2*lado,1.3,18.4), Vector3(1.6,2.6,1.6))
		_limite($Cidade/Centro, Vector3(20.4*lado,7.9,0), Vector3(2,2.3,13.3))
		_limite($Cidade/Castelo, Vector3(14.5*lado,8,-1.4), Vector3(6.8,16,7.1))
		for z in [-354,-372,-392]:
			var nervura := _limite($Cidade/Escarpa,Vector3(lado*45,54,z),Vector3(11,4.4,4.6))
			nervura.rotation.z = lado * 0.55
			_limite($Cidade/Escarpa,Vector3(lado*53,46,z),Vector3(6.2,32,5.4))
		_limite($Cidade/Escarpa,Vector3(lado*23,35,-337.5),Vector3(23,25,10))
	_limite($Cidade/Escarpa,Vector3(0,51,-334.2),Vector3(32,21,8.6))
	_limite($Cidade/BairroAlto,Vector3(0,5,20.65),Vector3(3.2,1.2,4.6))
	_limite($Cidade/Centro,Vector3(-15,4.35,-18.8),Vector3(9,1,1.3))
	_limite($Cidade/Comercio,Vector3(13.2,6.5,0),Vector3(1.4,1.35,11.4))
	# As guarnições das paredes ao norte avançam além do piso dos bairros.
	_limite($Cidade/CasaDom,Vector3(0,2.48,-11.6),Vector3(24,4.96,1.3))
	_limite($Cidade/Comercio,Vector3(0,4.57,-11.24),Vector3(28,1.08,1.1))
	# Volumes exclusivos da lente nos beirais, toldos e vigas das passarelas.
	_limite($Cidade/Comercio, Vector3(10,3.9,3), Vector3(8,2,5))
	_limite($Cidade/Comercio, Vector3(10,2,1.5), Vector3(8,3,1))
	_limite($Cidade/Biblioteca, Vector3(0,4,6), Vector3(13,2,5))
	_limite($Cidade/CasaDom, Vector3(1,3,-5), Vector3(10,3,3))
	_limite($Cidade/CasaDom, Vector3(-11.9,4.5,0), Vector3(0.6,9,24))
	_limite($Cidade/Centro, Vector3(0,4,0), Vector3(9,5,7))
	_limite($Cidade/BairroAlto, Vector3(45,11,-26), Vector3(9,8,4))
	_limite($Cidade/Castelo, Vector3(-13,5,9), Vector3(7,5,7))
	_limite($Cidade/Centro, Vector3(14,7.9,-18.25), Vector3(16.2,1,0.84))
	_limite($Cidade/Centro, Vector3(14.0, 2.8, -16.5), Vector3(7.5, 5.5, 1.2))
	for i in [-1,0,1]:
		# Feche também a faixa entre o balcão e o toldo ocupada pelos barris e vasos.
		_limite($Cidade/Comercio, Vector3(i*8,3.04,-7.6), Vector3(6.75,3.65,6.6))
		var h := 6.75 if i == 0 else 4.5
		_limite($Cidade/Minas, Vector3(i*8,h,-8.32), Vector3(7.4,1.09,1.5))


func _limite(local: Node3D, centro: Vector3, dimensoes: Vector3) -> Area3D:
	var area := Area3D.new()
	area.collision_layer = 2
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = false
	var colisor := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = dimensoes
	colisor.shape = caixa
	area.add_child(colisor)
	area.position = centro
	local.add_child(area)
	return area


func _input(evento: InputEvent) -> void:
	if evento.is_action_pressed("orbitar") and not _arrastando:
		_arrastando = true
		_modo_anterior = Input.mouse_mode
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif evento.is_action_released("orbitar"):
		_soltar()
	elif evento is InputEventMouseMotion and _arrastando:
		if not _manual:
			# Preserve o ângulo da lente na passagem do enquadramento guiado para o manual.
			inclinacao = clampf(-camera.rotation_degrees.x, MIN_INCLINACAO, MAX_INCLINACAO)
			_margem = 0
		_manual = true
		azimute = wrapf(azimute - evento.screen_relative.x * sensibilidade, -180, 180)
		inclinacao = clampf(inclinacao - evento.screen_relative.y * sensibilidade, MIN_INCLINACAO, MAX_INCLINACAO)
	elif evento.is_action_pressed("aproximar", true):
		distancia = maxf(3.0, distancia - passo_zoom)
	elif evento.is_action_pressed("afastar", true):
		distancia = minf(22.0, distancia + passo_zoom)
	elif evento.is_action_pressed("recentrar"):
		_manual = false
		azimute = 0
		distancia = distancia_inicial


func _soltar() -> void:
	if _arrastando:
		_arrastando = false
		Input.mouse_mode = _modo_anterior


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE:
		_soltar()


func _na_cabana(p: Vector3) -> bool:
	return p.x > -13.6 and p.x < -5.4 and p.z > -9.6 and p.z < -3.15


func _enquadrar(p: Vector3) -> float:
	if p.y > 30 and p.z < -344 and p.z > -406:
		inclinacao = 66 if p.y > 33 or absf(p.x) > 12 else 56
		return 1.0
	if _na_cabana(p):
		inclinacao = 48.0
		return 2.0
	var n := -p.z
	var patio := 1.0 - smoothstep(3, 24, n)
	var vista := smoothstep(118, 137, n) * (1.0 - smoothstep(149, 165, n))
	var ponte := smoothstep(293, 303, n) * (1.0 - smoothstep(314, 328, n))
	var castelo := smoothstep(383, 398, n) * (1.0 - smoothstep(6, 11, absf(p.x)))
	var mirante := ponte * smoothstep(1.65, 4.2, absf(p.x))
	inclinacao = 39 - 16*patio - 15*vista - 19*ponte - 15*castelo + 32*mirante
	return 5.0 + 5*patio + 4*vista + 5*ponte + 5*castelo - 9*mirante


func _livre(origem: Vector3, deslocamento: Vector3) -> float:
	_consulta.transform = Transform3D(Basis.IDENTITY, origem)
	_consulta.motion = deslocamento
	var espaco := get_world_3d().direct_space_state
	var alcance := espaco.cast_motion(_consulta)[0]
	return maxf(0.0, deslocamento.length() * alcance - (0.035 if alcance < 1 else 0.0))


func _atualizar() -> void:
	var p := jogador.global_position
	var dt := get_process_delta_time()
	if not _manual:
		_margem = _enquadrar(p)
	var foco := p + Vector3.UP * ALTURA_FOCO
	var eixo := Vector3.BACK.rotated(Vector3.RIGHT, -deg_to_rad(inclinacao))
	eixo = eixo.rotated(Vector3.UP, deg_to_rad(azimute))
	var maximo := _livre(foco, eixo * distancia)
	# Ao encostar numa parede, procure uma vista mais alta antes de aproximar demais.
	var minimo := minf(distancia, 3.8)
	if maximo < minimo:
		var elevacao := 1.0 - smoothstep(0.5, minimo, maximo)
		eixo = eixo.slerp(Vector3.UP, 0.92 * elevacao)
		maximo = minf(_livre(foco, eixo * distancia), minimo)
	# Recolhe imediatamente e recupera o zoom de modo progressivo.
	if _alcance > 0.0:
		_alcance = minf(maximo, lerpf(_alcance, distancia, 1.0-exp(-10.0*dt)))
	else:
		_alcance = maximo
	camera.global_position = foco + eixo * _alcance
	camera.rotation = Vector3(-asin(eixo.y) + deg_to_rad(_margem*smoothstep(3, 8, _alcance)), deg_to_rad(azimute), 0)
	camera.fov = 55
	_recortar(p)
	_atualizar_atmosfera(p)


func _atualizar_atmosfera(p: Vector3) -> void:
	# Transição suave de iluminação e névoa ao entrar sob a montanha pelo Portão.
	var cav := smoothstep(326.0, 344.0, -p.z)
	if absf(cav - _caverna_ant) < 0.005:
		return
	_caverna_ant = cav
	var amb: Environment = $Exterior/Ambiente.environment
	amb.fog_density = lerpf(0.00235, 0.0068, cav)
	amb.fog_light_color = Color("6b7283").lerp(Color("504445"), cav)
	amb.ambient_light_color = Color("b7c2ec").lerp(Color("b1a59e"), cav)
	amb.ambient_light_energy = lerpf(0.38, 0.73, cav)
	$Exterior/Poente.light_energy = lerpf(0.60, 0.18, cav)


func _recortar(p: Vector3) -> void:
	var dentro_cabana := _na_cabana(p)
	if recortes_cabana.is_empty():
		recortes_cabana = get_tree().get_nodes_in_group("ocultar_cabana")
	for v in recortes_cabana:
		v.visible = not dentro_cabana
	if _area_teto_cabana:
		_area_teto_cabana.collision_layer = 0 if dentro_cabana else 2
	for v in recortes:
		var local: Vector3 = p - v.global_position
		var limite: float = v.get_meta("limiar")
		v.visible = local.z > limite or local.z < limite - 24.0
		if v.get_parent() == $Cidade/CasaDom:
			var dentro_dom := local.x > -7.6 and local.x < 3.2 and local.z > -7.4 and local.z < 1.35 and p.y < 36.0
			v.visible = not dentro_dom
		elif v.get_parent() == $Cidade/Biblioteca:
			var dentro_bib := absf(local.x) < 7.2 and local.z > -5.2 and local.z < 5.4 and p.y < 36.0
			v.visible = not dentro_bib
		elif v.get_parent() == $Cidade/BairroAlto:
			v.visible = (p.y >= 37.9) or (local.z > limite)
