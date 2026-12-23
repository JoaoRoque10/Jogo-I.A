@tool
extends Node3D
## Acabamento leve da segunda metade da subida (n = 186..282): muretas de pedra anã,
## mirante do vale, vigia arruinada e marcos de distância em 2 MultiMeshes.
const Rota := preload("res://mundo/percurso.gd")

var _piso: StaticBody3D
var _consulta := PhysicsRayQueryParameters3D.new()
var _blocos: Array[Transform3D] = []
var _cores := PackedColorArray()
var _acesos: Array[Transform3D] = []
var _cores_acesas := PackedColorArray()


func _ready() -> void:
	_piso = get_node_or_null("../../Exterior/Terreno")
	if not _piso:
		return
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	_muretas_abismo()
	_mirante_vale()
	_posto_vigia()
	_marcos_subida()
	_agrupar()


func _solo(x: float, n: float) -> Vector3:
	var ponto := Vector3(x, Rota.nivel(n), -n)
	_consulta.from = ponto + Vector3.UP * 8.0
	_consulta.to = ponto - Vector3.UP * 5.0
	var ignorados: Array[RID] = []
	var espaco := get_world_3d().direct_space_state
	for _t in 10:
		_consulta.exclude = ignorados
		var toque := espaco.intersect_ray(_consulta)
		if toque.is_empty():
			break
		if toque.collider == _piso:
			return toque.position
		ignorados.append(toque.rid)
	return ponto


func _bloco(pos: Vector3, tam: Vector3, cor: String, euler := Vector3.ZERO, aceso := false) -> void:
	var t := Transform3D(Basis.from_euler(euler) * Basis.from_scale(tam), pos)
	if aceso:
		_acesos.append(t)
		_cores_acesas.append(Color(cor))
	else:
		_blocos.append(t)
		_cores.append(Color(cor))


func _bloco_local(origem: Vector3, giro_y: float, local: Vector3, tam: Vector3, cor: String, euler_local := Vector3.ZERO, aceso := false) -> void:
	var rot_pai := Basis(Vector3.UP, giro_y)
	var t := Transform3D(rot_pai * Basis.from_euler(euler_local) * Basis.from_scale(tam), origem + rot_pai * local)
	if aceso:
		_acesos.append(t)
		_cores_acesas.append(Color(cor))
	else:
		_blocos.append(t)
		_cores.append(Color(cor))


func _colisor(titulo: String, pos: Vector3, tam: Vector3, giro_y := 0.0) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = titulo
	corpo.position = pos
	corpo.rotation.y = giro_y
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tam
	col.shape = caixa
	col.position.y = tam.y * 0.5
	corpo.add_child(col)
	add_child(corpo, true)


func _muretas_abismo() -> void:
	# Trechos de mureta baixa de pedra anã ao longo das curvas sobre o vale leste.
	for trecho in [[201, 213], [233, 244]]:
		var de: int = trecho[0]
		var ate: int = trecho[1]
		for n in range(de, ate, 3):
			var fn := float(n)
			var dx := Rota.eixo(fn + 0.5) - Rota.eixo(fn - 0.5)
			var giro := atan2(1.0, dx)
			var lateral: float = minf(Rota.margem(fn) - 1.15, 4.1 * Rota.escala(fn))
			var p := _solo(Rota.eixo(fn) + lateral, fn)
			_bloco_local(p, giro, Vector3(0, 0.36, 0), Vector3(2.45, 0.78, 0.44), "525763")
			_bloco_local(p, giro, Vector3(0, 0.78, 0), Vector3(2.55, 0.14, 0.52), "78797b")
			if n % 6 == 0:
				_bloco_local(p, giro, Vector3(-1.1, 0.52, 0), Vector3(0.56, 1.08, 0.56), "484b56")
				_bloco_local(p, giro, Vector3(-1.1, 0.88, 0), Vector3(0.62, 0.10, 0.62), "b58a4a")
			_colisor("MuretaSubida", p, Vector3(2.48, 0.88, 0.48), giro)


func _mirante_vale() -> void:
	# Mirante voltado para o vale na curva panorâmica (n = 228, lado leste).
	var fn := 228.0
	var lateral: float = minf(Rota.margem(fn) - 1.4, 3.95 * Rota.escala(fn))
	var p := _solo(Rota.eixo(fn) + lateral, fn)
	var giro := -0.22
	_bloco_local(p, giro, Vector3(0, 0.04, 0), Vector3(2.9, 0.12, 3.6), "696970")
	# Banco de cantaria anã virado para o vale.
	_bloco_local(p, giro, Vector3(-0.35, 0.34, 0), Vector3(0.68, 0.68, 2.35), "515662")
	_bloco_local(p, giro, Vector3(-0.35, 0.72, 0), Vector3(0.80, 0.14, 2.50), "7c7c80")
	# Mastro quebrado com estandarte rasgado.
	_bloco_local(p, giro, Vector3(0.75, 1.55, -1.35), Vector3(0.18, 3.2, 0.18), "2e313a")
	_bloco_local(p, giro, Vector3(0.75, 2.85, -1.35), Vector3(0.32, 0.32, 0.32), "b58a4a", Vector3(0, 0, PI * 0.25))
	_bloco_local(p, giro, Vector3(0.75, 2.15, -0.78), Vector3(0.08, 1.25, 0.95), "2b404d", Vector3(0.12, 0, 0.08))
	_colisor("MiranteBanco", p, Vector3(1.1, 0.85, 2.6), giro)


func _posto_vigia() -> void:
	# Posto de vigia anão arruinado e carga de minério na margem oeste (n = 256).
	var fn := 256.0
	var lateral: float = minf(Rota.margem(fn) - 1.5, 4.15 * Rota.escala(fn))
	var p := _solo(Rota.eixo(fn) - lateral, fn)
	var giro := 0.38
	# Duas colunas partidas e base de pedra.
	_bloco_local(p, giro, Vector3(0, 0.14, 0), Vector3(3.2, 0.32, 2.6), "4d515d")
	_bloco_local(p, giro, Vector3(-1.1, 1.25, -0.8), Vector3(0.72, 2.4, 0.72), "585d69")
	_bloco_local(p, giro, Vector3(-1.1, 1.9, -0.8), Vector3(0.82, 0.14, 0.82), "b58a4a")
	_bloco_local(p, giro, Vector3(1.0, 0.72, -0.8), Vector3(0.72, 1.35, 0.72), "525663")
	_bloco_local(p, giro, Vector3(1.25, 0.35, 0.45), Vector3(0.68, 0.62, 1.15), "595c68", Vector3(0.25, 0.4, 1.1))
	# Carga de minério dourado e cristal ciano caída no piso.
	_bloco_local(p, giro, Vector3(-0.2, 0.42, 0.55), Vector3(0.85, 0.68, 0.78), "6a462c", Vector3(0.08, -0.25, 0.14))
	_bloco_local(p, giro, Vector3(0.25, 0.25, 0.85), Vector3(0.32, 0.42, 0.30), "b58a4a", Vector3(0.2, 0.4, -0.1))
	_bloco_local(p, giro, Vector3(-0.15, 0.24, 0.96), Vector3(0.22, 0.38, 0.22), "36c9ff", Vector3(-0.2, 0.7, 0.2), true)
	_colisor("VigiaArruinada", p, Vector3(2.9, 2.2, 2.2), giro)


func _marcos_subida() -> void:
	for par in [[196.0, -1], [216.0, -1], [247.0, -1], [274.0, 1]]:
		var fn: float = par[0]
		var lado: int = par[1]
		var lateral: float = minf(Rota.margem(fn) - 1.35, 3.85 * Rota.escala(fn))
		var p := _solo(Rota.eixo(fn) + lado * lateral, fn)
		var giro := -atan(Rota.eixo(fn + 0.5) - Rota.eixo(fn - 0.5))
		_bloco_local(p, giro, Vector3(0, 0.45, 0), Vector3(0.95, 0.96, 0.95), "494d58")
		_bloco_local(p, giro, Vector3(0, 1.35, 0), Vector3(0.68, 1.25, 0.68), "585d6a")
		_bloco_local(p, giro, Vector3(0, 1.98, 0), Vector3(0.84, 0.16, 0.84), "b58a4a")
		_bloco_local(p, giro, Vector3(0, 1.35, 0.36 * (-lado)), Vector3(0.32, 0.32, 0.08), "b58a4a", Vector3(0, 0, PI * 0.25))
		_bloco_local(p, giro, Vector3(0, 2.22, 0), Vector3(0.34, 0.36, 0.34), "ffad47", Vector3(0.1, 0.4, 0.1), true)
		_colisor("MarcoSubida", p, Vector3(0.96, 2.1, 0.96), giro)


func _agrupar() -> void:
	_criar_lote("CantariaSubida", _blocos, _cores, false)
	_criar_lote("BrasasSubida", _acesos, _cores_acesas, true)
	_blocos.clear()
	_cores.clear()
	_acesos.clear()
	_cores_acesas.clear()


func _criar_lote(titulo: String, lista: Array[Transform3D], tons: PackedColorArray, aceso: bool) -> void:
	if lista.is_empty():
		return
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_colors = true
	lote.mesh = BoxMesh.new()
	lote.instance_count = lista.size()
	for i in lista.size():
		lote.set_instance_transform(i, lista[i])
		lote.set_instance_color(i, tons[i])
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.95
	if aceso:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var visual := MultiMeshInstance3D.new()
	visual.name = titulo
	visual.multimesh = lote
	visual.material_override = mat
	add_child(visual)
