extends CharacterBody3D
## O mesmo corpo atende aos testes 01–05 e ao cavaleiro da cena 06.
@export_range(0.1, 15.0, 0.01, "suffix:m/s") var velocidade_caminhada := 4.0
@export_range(0.1, 20.0, 0.01, "suffix:m/s") var velocidade_corrida := 7.36
@export_range(0.1, 10.0, 0.05) var ritmo_caminhada := 3.2
@export_range(0.1, 10.0, 0.05) var ritmo_corrida := 2.4
@export_range(0.02, 0.4, 0.01, "suffix:s") var transicao := 0.14
@export_range(1, 30, 1) var rapidez_giro := 18.0

@onready var visual: Node3D = get_node_or_null("Astolfo")
var animador: AnimationPlayer

const AnimacoesAstolfo := preload("res://mundo/personagens/animacoes_astolfo.gd")

# Altura da raiz em mm em meio ciclo, medida nos pés do GLB em escala 0,64.
# As animações de caminhada e corrida usam as curvas próprias do módulo Unarmed.
const ALTURAS := {
	&"Idle_A": [3],
}


func _ready() -> void:
	if visual:
		for parte: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
			parte.set_layer_mask_value(2, true)
		animador = visual.get_node("AnimationPlayer")
		_preparar_clipes()
		animador.current_animation_changed.connect(_ao_trocar_animacao)
		animador.play(&"Idle_A")


func _ao_trocar_animacao(nome: StringName) -> void:
	if nome == &"Idle_A":
		animador.speed_scale = 1.0


func _preparar_clipes() -> void:
	# Cada instância usa sua própria cópia. O recurso do GLB permanece intacto.
	var local := AnimationLibrary.new()
	var repouso := animador.get_animation(&"Idle_A")
	for nome in ALTURAS:
		var clipe: Animation = animador.get_animation(nome).duplicate()
		clipe.loop_mode = Animation.LOOP_LINEAR
		var alturas: Array = ALTURAS[nome]
		var trilha := clipe.add_track(Animation.TYPE_POSITION_3D)
		clipe.track_set_path(trilha, NodePath("."))
		for i in range(2 * alturas.size() + 1):
			var instante := clipe.length * i / (2 * alturas.size())
			var altura: float = alturas[i % alturas.size()] * 0.001
			clipe.position_track_insert_key(trilha, instante, Vector3.UP * altura)
		local.add_animation(nome, clipe)
	local.add_animation(&"Walking_A", AnimacoesAstolfo.criar(&"Walking_A", visual, repouso))
	local.add_animation(&"Running_A", AnimacoesAstolfo.criar(&"Running_A", visual, repouso))
	animador.remove_animation_library(&"")
	animador.add_animation_library(&"", local)


func _physics_process(delta: float) -> void:
	var entrada := Input.get_vector("esquerda", "direita", "frente", "tras")
	var direcao := Vector3(entrada.x, 0, entrada.y)
	var camera := get_viewport().get_camera_3d()
	if visual and camera:
		direcao = direcao.rotated(Vector3.UP, camera.global_rotation.y)
	var correndo := visual != null and Input.is_action_pressed("correr")
	var velocidade := velocidade_corrida if correndo else velocidade_caminhada
	velocity.x = direcao.x * velocidade
	velocity.z = direcao.z * velocidade
	if not is_on_floor():
		velocity += get_gravity()*delta
	move_and_slide()
	if visual:
		_atualizar_visual(delta, correndo)


func _atualizar_visual(delta: float, correndo: bool) -> void:
	var movimento := get_position_delta().slide(Vector3.UP)
	var velocidade_real := movimento.length() / maxf(delta, 0.0001)
	var clipe := &"Idle_A"
	if movimento.length() > delta * 0.1:
		# A frente do GLB aponta para +Z. O colisor não gira com a malha.
		var angulo := atan2(movimento.x, movimento.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, angulo, 1.0 - exp(-rapidez_giro * delta))
		clipe = &"Running_A" if correndo else &"Walking_A"
	if animador.current_animation != clipe:
		animador.play(clipe, transicao)
	if clipe == &"Idle_A":
		animador.speed_scale = 1.0
	elif clipe == &"Walking_A":
		animador.speed_scale = clampf(ritmo_caminhada * (velocidade_real / maxf(velocidade_caminhada, 0.1)), 0.25, ritmo_caminhada * 1.5)
	elif clipe == &"Running_A":
		animador.speed_scale = clampf(ritmo_corrida * (velocidade_real / maxf(velocidade_corrida, 0.1)), 0.25, ritmo_corrida * 1.5)
