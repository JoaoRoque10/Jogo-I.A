extends Node
## Sobrepõe o ataque às animações do GLB somente enquanto há um golpe ativo.
## O eixo +Z é a frente de Astolfo. A ponta da lança segue o -X de handslot.r.
var _pose: Ataque


func configurar(modelo: Node3D) -> void:
	if is_instance_valid(_pose):
		_pose.queue_free()
	var rig := modelo.find_child("Skeleton3D", true, false) as Skeleton3D
	if not rig:
		return
	_pose = Ataque.new()
	_pose.active = false
	rig.add_child(_pose)
	_pose.mapear(rig)


func aplicar(tipo: String, fase: float) -> void:
	if not is_instance_valid(_pose):
		return
	_pose.tipo = tipo
	_pose.t = clampf(fase, 0.0, 1.0)
	var fim := 0.81 if tipo == "giro" else 0.67
	_pose.influence = smoothstep(0.0, 0.19, fase) * (1.0 - smoothstep(fim, 1.0, fase))
	_pose.active = _pose.influence > 0.0


func limpar() -> void:
	if is_instance_valid(_pose):
		_pose.active = false


func _exit_tree() -> void:
	limpar()
	if is_instance_valid(_pose):
		_pose.queue_free()


class Ataque extends SkeletonModifier3D:
	var tipo: String
	var t: float
	var ossos := {}


	func mapear(rig: Skeleton3D) -> void:
		for nome in ["root", "spine", "head", "upperarm.l", "lowerarm.l", "upperarm.r", "lowerarm.r", "wrist.r", "hand.r", "handslot.r"]:
			ossos[nome] = rig.find_bone(nome)


	func _girar(rig: Skeleton3D, osso: String, giro: Basis) -> void:
		var i: int = ossos[osso]
		var pose := rig.get_bone_global_pose(i)
		pose.basis = giro * pose.basis
		rig.set_bone_global_pose(i, pose)


	func _apontar(rig: Skeleton3D, osso: String, sentido: Vector3) -> void:
		# No Rig_Medium o eixo Y acompanha o comprimento de cada segmento do braço.
		var eixo := rig.get_bone_global_pose(ossos[osso]).basis.y.normalized()
		_girar(rig, osso, Basis(Quaternion(eixo, sentido.normalized())))


	func _process_modification_with_delta(_delta: float) -> void:
		var rig := get_skeleton()
		var yaw := 0.0
		var avanco := 1.0
		var altura := 0.0
		var torcao := 0.0
		match tipo:
			"estocada":
				avanco = smoothstep(0.18, 0.39, t) * (1.0 - smoothstep(0.48, 0.83, t))
				torcao = lerpf(-0.4, 0.54, avanco)
				altura = lerpf(0.18, 0.0, avanco)
			"corte":
				var arco := clampf((t - 0.3) / 0.3, 0.0, 1.0)
				yaw = deg_to_rad(lerpf(-65.0, 65.0, arco))
				torcao = lerpf(-0.24, 0.5, arco)
				altura = lerpf(0.30, -0.13, arco)
				avanco = smoothstep(0.15, 0.34, t)
			"giro":
				var arco := clampf((t - 0.24) / 0.56, 0.0, 1.0)
				yaw = TAU * arco - PI * 0.5
				torcao = 0.22
				altura = 0.08 * cos(arco * TAU)
				avanco = smoothstep(0.10, 0.25, t)
		# Mantém os pés no lugar durante a preparação e o peso sobre a perna da frente.
		var tronco := Basis(Vector3.UP, torcao) * Basis(Vector3.RIGHT, 0.09 + 0.29 * avanco)
		_girar(rig, "spine", tronco)
		_girar(rig, "head", tronco.inverse())
		_apontar(rig, "upperarm.l", Vector3(0.65, -0.65, -0.5 * avanco))
		_apontar(rig, "lowerarm.l", Vector3(0.34, -0.4, 0.7 - 0.96 * avanco))
		_apontar(rig, "upperarm.r", Vector3(-1, -0.64, -0.55).lerp(Vector3(-0.53, -0.21, 1), avanco))
		_apontar(rig, "lowerarm.r", Vector3(-0.12, 0.12, 1))
		_apontar(rig, "wrist.r", Vector3(0.12, -0.1, 1))

		# Muda a orientação da mão, mantendo a arma presa ao encaixe original.
		var pegada := Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, PI / 2.0 - 0.09 - altura)
		pegada *= Basis(Vector3.DOWN, Vector3.BACK, Vector3.LEFT)
		var encaixe := rig.get_bone_global_pose(ossos["handslot.r"]).basis
		_girar(rig, "hand.r", pegada * encaixe.inverse())
		_girar(rig, "root", Basis(Vector3.UP, yaw))
