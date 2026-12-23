@tool
extends Node3D

const Rota := preload("res://mundo/percurso.gd")
const BALIZA := preload("res://mundo/pecas/baliza.tscn")
const CERCA := preload("res://mundo/assets/quaternius/Prop_WoodenFence_Single.gltf")
const CARRO := preload("res://mundo/assets/monogon/Medieval Town - Free Sample-3-Trolley.obj")
const CAIXA := preload("res://mundo/assets/monogon/Medieval Town - Free Sample-0-Crate-0.obj")
const CAIXA_B := preload("res://mundo/assets/monogon/Medieval Town - Free Sample-1-Crate-1.obj")
const LENHA := preload("res://mundo/assets/monogon/Medieval Town - Free Sample-9-Logs.obj")
const SUPORTE := preload("res://mundo/assets/monogon/Medieval Town - Free Sample-8-Rack.obj")


func montar(etapa: int) -> void:
	if etapa < 2:
		return
	_objeto(CARRO, Vector3(5.4,0,-4.15), 3.25, -24)
	_objeto(CAIXA, Vector3(4.1,0,-1.45), 2.9, 8)
	_objeto(CAIXA_B, Vector3(5.4,0,-1.22), 2.35, -7)
	_objeto(SUPORTE, Vector3(-14.3,0,-3.57), 4.6, 18)
	_objeto(LENHA, Vector3(-14.1,0,-2.5), 3.9, 15)
	_objeto(LENHA, Vector3(-2.6,0,-9.5), 4.6, -43)
	for i in 4:
		_cerca(Vector3(4+i*2.04,0,-10.8), 0)
		_cerca(Vector3(-7-i*2.04,0,4.1), 0)
	_portao_castelo()
	if etapa >= 4:
		for n in [169, 194, 219, 241, 261, 282]:
			var lado := 1 if n in [169,241,282] else -1
			_baliza(n,lado)
		_baliza(282,-1)
		# Trechos de parapeito no lado do vale.
		for n in [189, 192, 195, 221, 223, 225, 227, 229, 249, 251, 267, 270]:
			var delta := Rota.eixo(n+0.5)-Rota.eixo(n-0.5)
			_cerca(Rota.centro(n)+Vector3.RIGHT*(Rota.margem(n)-0.92), atan2(1.0,delta))


func _baliza(n: float, lado: int) -> void:
	var baliza := BALIZA.instantiate() as StaticBody3D
	baliza.position = Rota.centro(n) + Vector3.RIGHT*lado*minf(Rota.margem(n)-1.5,3.46*Rota.escala(n))
	baliza.rotation.y = -atan(Rota.eixo(n+0.5)-Rota.eixo(n-0.5))
	add_child(baliza)


func _objeto(modelo: Mesh, p: Vector3, fator: float, graus: float) -> void:
	# Os pivôs da amostra pertencem ao conjunto original. Posicionar pelo centro da base.
	var grupo := StaticBody3D.new()
	grupo.position = p
	grupo.rotation_degrees.y = graus
	add_child(grupo)
	var visual := MeshInstance3D.new()
	visual.mesh = modelo
	var limites := modelo.get_aabb()
	visual.position = -(limites.position+limites.size*Vector3(0.5,0,0.5))*fator
	visual.scale = Vector3.ONE*fator
	grupo.add_child(visual)
	_colisao(grupo,Vector3.UP*limites.size.y*fator*0.5,limites.size*fator)


func _cerca(p: Vector3, giro: float) -> void:
	var corpo := StaticBody3D.new()
	corpo.position = p
	corpo.rotation.y = giro
	add_child(corpo)
	corpo.add_child(CERCA.instantiate())
	_colisao(corpo,Vector3.UP*0.39,Vector3(2.06,0.87,0.16))


func _colisao(corpo: StaticBody3D, p: Vector3, dimensoes: Vector3) -> void:
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = dimensoes
	col.position = p
	col.shape = forma
	corpo.add_child(col)


func _portao_castelo() -> void:
	var portao := StaticBody3D.new()
	portao.position = Vector3(-19,0,-18)
	add_child(portao)
	_colisao(portao, Vector3.UP*1.75, Vector3(0.54,3.5,8.6))
	for i in range(-8,9):
		_tora(portao,Vector3(0,1.61,0.5*i),Vector3(0.36,3.44-0.044*absi(i),0.47),"69432d")
	for lado in [-1,1]:
		_tora(portao,Vector3(0,1.92,lado*4.26),Vector3(0.8,3.84,0.76),"514849")
		_tora(portao,Vector3(0,3.84,lado*4.26),Vector3(0.97,0.29,0.96),"776964")
		_tora(portao,Vector3(0.24,1.6,0),Vector3(0.16,0.26,8.3),"423539").rotation.x = lado*0.27


func _tora(pai: Node3D, pos: Vector3, tamanho: Vector3, cor: String) -> MeshInstance3D:
	var v := MeshInstance3D.new()
	var m := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(cor)
	m.material = mat
	m.size = tamanho
	v.mesh = m
	v.position = pos
	pai.add_child(v)
	return v
