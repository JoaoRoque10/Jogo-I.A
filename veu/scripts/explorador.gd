extends CharacterBody3D

@export var velocidade := 4.0

@onready var sprite: Sprite3D = $Sprite
@onready var _altura_inicial := sprite.position.y

var _passo := 0.0


func _physics_process(delta: float) -> void:
	var entrada := Input.get_vector("esquerda", "direita", "frente", "tras")
	var camera := get_viewport().get_camera_3d()
	var direcao := Vector3(entrada.x, 0.0, entrada.y)
	if camera:
		# Só o giro horizontal afeta a direção. A inclinação não reduz a velocidade.
		direcao = direcao.rotated(Vector3.UP, camera.global_rotation.y)

	velocity.x = direcao.x * velocidade
	velocity.z = direcao.z * velocidade
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	if not is_zero_approx(entrada.x):
		sprite.flip_h = entrada.x < 0.0
	_animar_passos(delta)


func _animar_passos(delta: float) -> void:
	# A distância percorrida evita passos no lugar ao encostar numa parede.
	var distancia := get_position_delta().slide(Vector3.UP).length()
	if is_on_floor() and distancia > 0.0001:
		_passo += distancia * 3.5
	else:
		_passo = 0.0
	var altura := _altura_inicial + absf(sin(_passo)) * 0.055
	sprite.position.y = move_toward(sprite.position.y, altura, delta)
