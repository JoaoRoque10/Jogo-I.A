@tool
extends Node3D
## A decoração é dividida em setores de 30 m para descarte pela câmera.
const Rota := preload("res://mundo/percurso.gd")
const Formas := preload("res://mundo/pecas/formas.gd")
const XISTO := ["53505e", "474754", "6b6268", "444554", "645659", "786963"]
const PALHA := ["c99248","d6af67","ad753d","c58845","ad8c53"]
var _rng := RandomNumberGenerator.new()
var _pedras: Array[ArrayMesh] = []
var _erva: ArrayMesh
var _tronco: ArrayMesh
var _lotes := {}
var _corpos := {}


var _cidade := false


func montar(etapa: int, cidade := false) -> void:
	_cidade = cidade
	_rng.seed = 351
	var formas := Formas.new()
	for i in 4:
		_pedras.append(formas.pedra(863+i, cidade and i != 0))
	_erva = formas.capim()
	_tronco = formas.arvore()
	_descampado()
	if etapa >= 2:
		_quintal()
	if etapa >= 3:
		_clareira()
		_vegetacao(-6, 164)
	if etapa >= 4:
		_serra()
		_vegetacao(164, 291)
	_exibir()


func _sortear(paleta: Array) -> Color:
	return Color(paleta[_rng.randi_range(0,paleta.size()-1)])


func _incluir(malha: Mesh, pos: Vector3, tam: Vector3, cor: Color) -> Transform3D:
	var setor := floori(-pos.z/30.0)
	if not _lotes.has(setor):
		_lotes[setor] = {}
	if not _lotes[setor].has(malha):
		_lotes[setor][malha] = []
	var base := Basis(Vector3.UP, _rng.randf_range(0,TAU))*Basis.from_scale(tam)
	var t := Transform3D(base, pos)
	_lotes[setor][malha].append([t,cor])
	return t


func _exibir() -> void:
	for setor in _lotes:
		for malha in _lotes[setor]:
			var lista: Array = _lotes[setor][malha]
			var grupo := MultiMesh.new()
			grupo.transform_format = MultiMesh.TRANSFORM_3D
			grupo.use_colors = true
			grupo.mesh = malha
			grupo.instance_count = lista.size()
			for i in lista.size():
				grupo.set_instance_transform(i, lista[i][0])
				grupo.set_instance_color(i, lista[i][1])
			var visual := MultiMeshInstance3D.new()
			visual.multimesh = grupo
			add_child(visual)
	_lotes.clear()


func _solido(pos: Vector3, forma: Shape3D) -> void:
	var setor := floori(-pos.z/30.0)
	if not _corpos.has(setor):
		var corpo := StaticBody3D.new()
		corpo.name = "Obstaculos_%d" % setor
		add_child(corpo)
		_corpos[setor] = corpo
	var col := CollisionShape3D.new()
	col.position = pos
	col.shape = forma
	_corpos[setor].add_child(col)


func _rocha(pos: Vector3, raio: float, altura: float, solida := true) -> void:
	var malha := _pedras[_rng.randi_range(0,3)]
	var tamanho := Vector3(raio, altura, raio*_rng.randf_range(0.74,1.12))
	var cor := _sortear(XISTO)
	if _cidade and absf(pos.x) < 10 and pos.z > -240 and not solida:
		tamanho.y *= 0.28
	var t := _incluir(malha, pos, tamanho, cor)
	if solida:
		var col := ConvexPolygonShape3D.new()
		var pontos := PackedVector3Array()
		for p in malha.get_faces():
			pontos.append(t.basis*p)
		col.points = pontos
		_solido(pos, col)


func _descampado() -> void:
	# As faces altas ficam atrás das bordas. As pedras acessíveis têm corpo convexo.
	for lado in [-1,1]:
		for n in range(-9, 293, 3):
			if _cidade and n >= 276 and lado < 0:
				continue
			var base := Rota.centro(n)
			var borda := Rota.margem(n)
			var fora: Vector3 = Vector3.RIGHT*lado
			if not (n >= 15 and n <= 21) and not (lado > 0 and n > 186 and n < 274):
				var r := _rng.randf_range(1.4,2.65)
				_rocha(base+fora*(borda+0.59*r),r,_rng.randf_range(1.2,3.6))
			elif n >= 185:
				_rocha(base+fora*(borda+0.28),1.45,0.72)
			var elevado: bool = n < 178 or lado < 0 or n > 275
			if elevado and n%6 == 0:
				var altura := _rng.randf_range(3.6,8.9)
				if n >= 162 and n < 224 and lado < 0:
					altura *= 0.45
				_rocha(base+fora*(borda+8.0),_rng.randf_range(4.3,6.3),altura,false)
			if n%12 == 0:
				var pico := _rng.randf_range(10,23)
				if n >= 162 and lado < 0:
					pico *= 0.3
				_rocha(base+fora*(borda+25.0),_rng.randf_range(9,13),pico,false)
	for i in range(-21,22,3):
		_rocha(Vector3(i,0,10.6),2.44,_rng.randf_range(1.8,3.2))


func _quintal() -> void:
	for p in [Vector3(-15,0,-7),Vector3(-13,0,-11),Vector3(-9,0,-11.8),Vector3(-5,0,-11),Vector3(9,0,-9),Vector3(12,0,-8)]:
		_rocha(p,2.4,_rng.randf_range(2.8,5.4))
	_arvore(Vector3(-15.7,0,-1.5),1.46)
	_arvore(Vector3(8.6,0,-5.6),1.24)
	_arvore(Vector3(-5.1,0,6.4),0.78)
	_arvore(Vector3(12.6,0,-20.7),0.97)
	for i in 5:
		_rocha(Vector3(19.5,0,-14.5-i*1.75),1.64,_rng.randf_range(1.5,3.66))


func _clareira() -> void:
	for p in [Vector3(-6,6,-139),Vector3(7.8,6,-142),Vector3(5.8,6,-154),Vector3(-3.8,6,-157)]:
		_rocha(p,1.48,1.66)
		_rocha(p+Vector3(0.93,0,0.7),0.81,0.88)
	_arvore(Vector3(12,6,-150),1.34)
	_arvore(Vector3(-12,6,-139),0.92)
	for i in 6:
		_rocha(Vector3(-6.8,6,-150.5-1.55*i),1.02,2.25)
	for n in [39, 57, 84, 108, 122]:
		var lado := 1 if n%2 else -1
		_arvore(Rota.centro(n)+Vector3.RIGHT*lado*(Rota.margem(n)-1.36),_rng.randf_range(0.65,1.22))


func _serra() -> void:
	if _cidade:
		for n in range(210,280,11):
			_rocha(Vector3(-36,11,-n),9,14,false)
		return
	for i in range(-4,5):
		_rocha(Vector3(6*i,27,-301),7.3,_rng.randf_range(13,23),false)
		_rocha(Vector3(14*i,30,-325),18,_rng.randf_range(11,22),false)
	var formas := Formas.new()
	for i in range(-5,6):
		var pico := MeshInstance3D.new()
		pico.mesh = formas.cume(322+i)
		pico.position = Vector3(i*24,-4,-347-absf(i)*4)
		pico.scale = Vector3(51, 86 if i == -1 else _rng.randf_range(51,76),56)
		add_child(pico)
	for lado in [-1,1]:
		_rocha(Vector3(lado*8.5,28,-292),3.1,9.45)
		_rocha(Vector3(lado*10,28,-289),3.4,7.3)
		for i in 16:
			_rocha(Vector3(lado*_rng.randf_range(72,105),-12,-163-i*10),17.5,_rng.randf_range(28,60),false)
	# Esporões abaixo dos cumes, fora do espaço transitável.
	for i in 70:
		var n := _rng.randf_range(198,281)
		var x := _rng.randf_range(-64,minf(-9.0,Rota.eixo(n)-31))
		var altura := 5.0 + 7.0*absf(sin(n*0.09+x*0.08))
		_rocha(Vector3(x,Rota.nivel(n)-2,-n),_rng.randf_range(4,10),altura,false)
	for n in [183,205,238,256,273]:
		_arvore(Rota.centro(n)+Vector3.LEFT*(Rota.margem(n)-1.38),_rng.randf_range(0.6,0.96))


func _arvore(p: Vector3, fator: float) -> void:
	_incluir(_tronco,p,Vector3.ONE*fator,Color("493533"))
	var col := CylinderShape3D.new()
	col.radius = 0.36*fator
	col.height = 3.8*fator
	_solido(p+Vector3.UP*fator*1.55,col)


func _vegetacao(de: int, ate: int) -> void:
	for n in range(de,ate):
		var largura := Rota.margem(n)
		for i in ceili(3*largura):
			var frente := n + _rng.randf()
			var x := _rng.randf_range(-largura,largura)
			var p := Rota.centro(frente) + Vector3(x,Rota.plataforma(x,frente),0)
			if n < 23 and ((x < -1.3 and x > -14 and n >= -1 and n < 10) or absf(n-18.0) < 2.3):
				continue
			var beira := absf(x) > Rota.meia_pista(n)
			var r := _rng.randf_range(0.04,0.22) if beira else _rng.randf_range(0.026,0.095)
			var tom := _sortear(XISTO).lerp(Color("cc9f78"),0.5)
			_incluir(_pedras[i%4],p,Vector3(r,0.49*r,r*0.8),tom)
			if not beira or (n >= 132 and n < 164 and absf(x) < 10):
				continue
			if _rng.randf() < (0.43 if n < 164 else 0.23):
				var alto := _rng.randf_range(0.23,0.82)
				for j in 3:
					var delta := Vector3(_rng.randf_range(-0.36,0.36),-0.08,_rng.randf_range(-0.32,0.32))
					var tom_erva := _sortear(PALHA)
					if _cidade:
						tom_erva = tom_erva.lerp(Color("526439"), 0.73)
					_incluir(_erva,p+delta,Vector3.ONE*alto,tom_erva)
