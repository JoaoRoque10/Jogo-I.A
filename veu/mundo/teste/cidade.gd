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

var recortes: Array[Node]
var azimute := 0.0
var inclinacao := 24.0
var distancia := 11.5
var _alcance := 0.0
var _margem := 0.0
var _manual := false
var _arrastando := false
var _modo_anterior := Input.MOUSE_MODE_VISIBLE
var _consulta := PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	if perfil_leve or OS.get_cmdline_user_args().has("--leve"):
		$Exterior/Poente.shadow_enabled = false
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	recortes = get_tree().get_nodes_in_group("ocultar_frente")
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
	_limite($Exterior/Patio/Forja, Vector3(0,4.55,0), Vector3(9.1,3.4,7.4))
	_limite($Exterior/Patio/Forja, Vector3(6,2.8,1), Vector3(4,1.2,2.6))
	_limite($Cidade/Castelo, Vector3(0,6.8,0.94), Vector3(10.6,11.6,1.88))
	for lado in [-1,1]:
		_limite($Cidade/Castelo, Vector3(lado*10.6,7,0.9), Vector3(10.6,14,2.7))
		_limite($Cidade/Chegada, Vector3(lado*9,7,0), Vector3(6,14,6.2))
	for i in [-1,0,1]:
		_limite($Cidade/Forja, Vector3(i*9.5,2.75,-8.72), Vector3(6.4,5.5,1.03))
		# Feche também a faixa entre o balcão e o toldo ocupada pelos barris e vasos.
		_limite($Cidade/Comercio, Vector3(i*8,3.04,-7.6), Vector3(6.75,3.65,6.6))
		var h := 6.75 if i == 0 else 4.5
		_limite($Cidade/Minas, Vector3(i*8,h,-8.32), Vector3(7.4,1.09,1.5))


func _limite(local: Node3D, centro: Vector3, dimensoes: Vector3) -> void:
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


func _enquadrar(p: Vector3) -> float:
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


func _recortar(p: Vector3) -> void:
	for v in recortes:
		var local: Vector3 = p - v.global_position
		var limite: float = v.get_meta("limiar")
		v.visible = local.z > limite or local.z < limite - 24.0
		if v.get_parent() == $Cidade/CasaDom and (local.z < -4.0 or absf(local.x) > 5.8):
			v.visible = true
