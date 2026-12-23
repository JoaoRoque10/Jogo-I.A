extends Node3D

const GIRO_INICIAL := 30.0
const TAMANHO_INICIAL := 9.5
const ZOOM_MINIMO := 6.0
const ZOOM_MAXIMO := 14.0

@export var alvo: Node3D
@export var altura_foco := 0.9
@export var graus_por_segundo := 100.0

@onready var camera: Camera3D = $Camera

var _tamanho := TAMANHO_INICIAL


func _ready() -> void:
	rotation_degrees.y = GIRO_INICIAL
	camera.rotation_degrees = Vector3(-36.0, 0.0, 0.0)
	camera.position = camera.basis.z * 24.0
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = _tamanho
	camera.make_current()
	if alvo:
		global_position = alvo.global_position + Vector3.UP * altura_foco


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("recentrar"):
		rotation_degrees.y = GIRO_INICIAL
		_tamanho = TAMANHO_INICIAL
	elif event.is_action_pressed("aproximar", true):
		_tamanho = maxf(ZOOM_MINIMO, _tamanho - 0.75)
	elif event.is_action_pressed("afastar", true):
		_tamanho = minf(ZOOM_MAXIMO, _tamanho + 0.75)


func _process(delta: float) -> void:
	var giro := Input.get_axis("girar_direita", "girar_esquerda")
	rotate_y(deg_to_rad(giro * graus_por_segundo) * delta)
	camera.size = lerpf(camera.size, _tamanho, 1.0 - exp(-14.0 * delta))
	if alvo:
		var foco := alvo.global_position + Vector3.UP * altura_foco
		global_position = global_position.lerp(foco, 1.0 - exp(-12.0 * delta))
