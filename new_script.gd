extends CharacterBody3D

@export var speed: float = 6.0
@export var rotation_speed: float = 12.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta: float) -> void:
	# Aplica gravidade
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Lê o input (setas do teclado por padrão; pode adicionar WASD no Input Map)
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	# Gira o vetor de input em 45° para alinhar com a câmera isométrica
	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, deg_to_rad(45)).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed

		# Faz o personagem olhar para a direção do movimento suavemente
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()
