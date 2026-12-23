extends Node3D

const ALCANCE := 1.25
var historia: Dictionary = preload("res://dados/historia.json").data.duplicate(true)
var atual := ""
var lendo := false

@onready var jogador: CharacterBody3D = $Astolfo
@onready var hud = $Tela/Interface
@onready var alvos := {"anao": $Anao, "provisoes": $Provisoes}


func _ready() -> void:
	hud.configurar(historia, alvos, $Orbita/Camera)
	hud.acionado.connect(interagir)


func _physics_process(_delta: float) -> void:
	# Medir até a superfície permite interagir também nas pontas da mesa.
	var perto := ""
	var limite := ALCANCE
	for id in alvos:
		var alvo: StaticBody3D = alvos[id]
		var forma: Shape3D = alvo.get_node("Colisao").shape
		var pos := alvo.to_local(jogador.global_position)
		var ponto := Vector2(pos.x, pos.z)
		var distancia: float
		if forma is BoxShape3D:
			var metade := Vector2(forma.size.x, forma.size.z) / 2.0
			distancia = ponto.distance_to(ponto.clamp(-metade, metade))
		else:
			distancia = ponto.length() - forma.radius
		if distancia < limite:
			perto = id
			limite = distancia
	if perto != atual:
		atual = perto
		lendo = false
		hud.exibir(atual, lendo)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interagir") or (lendo and event.is_action_pressed("menu")):
		interagir()


func interagir() -> void:
	if atual.is_empty():
		return
	lendo = not lendo
	hud.exibir(atual, lendo)
