extends Node3D
## Câmera de vistoria da área. Mantém norte para cima, com uma abertura na clareira.
@export var inicio: StringName = &"Inicio"
@onready var jogador: CharacterBody3D = $Capsula
@onready var camera: Camera3D = $Camera


func _ready() -> void:
	var marco := $Exterior/Marcos.get_node(NodePath(inicio))
	jogador.position = marco.position + Vector3.UP*0.14
	camera.make_current()
	_atualizar()


func _process(_delta: float) -> void:
	_atualizar()


func _atualizar() -> void:
	var p := jogador.position
	var panorama := smoothstep(118,138,-p.z)*(1.0-smoothstep(149,165,-p.z))
	var patio := 1.0-smoothstep(1,18,-p.z)
	var portao := smoothstep(265,288,-p.z)
	var altura := 12.5 - 5.3*panorama - 2.4*portao
	var recuo := 12.7 + 1.25*panorama + 2.7*portao
	camera.position = p + Vector3(-patio*3.7,altura,recuo)
	camera.fov = 47.0 + 14*panorama
	# Recorta os blocos muito próximos da lente no lado baixo das curvas.
	camera.near = 10.6 - 4.8*panorama
	var foco := p + Vector3(-patio*3.7,0.9+2.9*panorama+3.1*portao,-3.6)
	camera.look_at(foco,Vector3.UP)
	# O telhado não oculta a cápsula ao contornar os fundos da casa.
	$Exterior/Patio/Forja.visible = not (p.z < -9.45 and p.x > -14.7 and p.x < -4.6)
