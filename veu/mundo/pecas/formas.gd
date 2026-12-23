@tool
extends RefCounted
## Biblioteca de malhas facetadas. Coordenadas locais em metros, base em Y=0.
var _st: SurfaceTool
var _rng := RandomNumberGenerator.new()


func _iniciar(semente: int) -> void:
	_rng.seed = semente
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1
	_st.set_material(mat)


func _face(a: Vector3, b: Vector3, c: Vector3, tinta: float, musgo := false) -> void:
	_st.set_normal((c-a).cross(b-a).normalized())
	_st.set_color(Color(0.71,0.97,0.42) if musgo else Color(tinta, tinta, tinta))
	_st.add_vertex(a)
	_st.add_vertex(b)
	_st.add_vertex(c)


func pedra(semente: int, musgo := false) -> ArrayMesh:
	_iniciar(semente)
	var lados := _rng.randi_range(5, 8)
	var aneis: Array[PackedVector3Array] = []
	var centro := Vector3(_rng.randf_range(-0.22,0.22), 1, _rng.randf_range(-0.25,0.25))
	var inclinacao := _rng.randf_range(-0.3,0.3)
	for faixa in 3:
		var anel := PackedVector3Array()
		for i in lados:
			var angulo := TAU*i/lados + _rng.randf_range(-0.11,0.11)
			var raio: float = [1.0, 0.94, 0.57][faixa] * _rng.randf_range(0.82,1.12)
			var v := Vector3(cos(angulo),0,sin(angulo))*raio
			v.y = [-0.41, _rng.randf_range(0.36,0.72), 0.93][faixa]
			v.y += v.x*inclinacao
			if faixa == 2:
				v += centro.slide(Vector3.UP)
			anel.append(v)
		aneis.append(anel)
	for i in lados:
		var j := (i+1)%lados
		for f in 2:
			var luz := _rng.randf_range(0.75,0.96)
			_face(aneis[f][i], aneis[f][j], aneis[f+1][i], luz)
			_face(aneis[f][j], aneis[f+1][j], aneis[f+1][i], luz+0.02, musgo and f == 1 and i%3 == 1)
		_face(aneis[2][i], aneis[2][j], centro, 1.0, musgo and i%4 != 1)
		_face(aneis[0][j], aneis[0][i], Vector3.DOWN*0.41, 0.68)
	return _st.commit()


func cume(semente: int) -> ArrayMesh:
	_iniciar(semente)
	var anel := PackedVector3Array()
	var crista := PackedVector3Array()
	var topo := Vector3(_rng.randf_range(-0.22,0.22),1,0)
	for i in 12:
		var radial := Vector3.RIGHT.rotated(Vector3.UP, -i*TAU/12)
		anel.append(radial*_rng.randf_range(0.8,1.27))
		crista.append(topo.lerp(anel[i],_rng.randf_range(0.16,0.35)) + radial*_rng.randf_range(-0.07,0.11))
	for i in 12:
		var j := (i+1)%12
		var cinza := _rng.randf_range(0.24,0.46)
		_face(anel[i],anel[j],crista[i],cinza)
		_face(anel[j],crista[j],crista[i],cinza+0.07)
		_face(crista[i],crista[j],topo,_rng.randf_range(0.69,0.98))
	return _st.commit()


func capim() -> ArrayMesh:
	_iniciar(95)
	for i in 19:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, i*2.38)
		var base := dir*_rng.randf_range(0.02,0.34)
		var ponta := base + dir*_rng.randf_range(0.1,0.47) + Vector3.UP*_rng.randf_range(0.34,1)
		var espessura := dir.cross(Vector3.UP)*_rng.randf_range(0.03,0.072)
		_face(base-espessura, base+espessura, ponta, _rng.randf_range(0.64,1))
	return _st.commit()


func arvore() -> ArrayMesh:
	_iniciar(37)
	var meio := Vector3(-0.22,1.82,0.2)
	var alto := Vector3(0.15,3.12,0.11)
	_galho(Vector3.DOWN*0.4, meio, 0.32, 0.19)
	_galho(meio, alto, 0.21, 0.14)
	_galho(alto, Vector3(-0.32,4.6,0.6), 0.15, 0.035)
	for i in 9:
		var dir := Vector3.RIGHT.rotated(Vector3.UP, i*2.39)
		var base := meio.lerp(alto, i/9.0)
		var cotovelo := base + dir*_rng.randf_range(0.55,1.24) + Vector3.UP*_rng.randf_range(0.18,0.9)
		var ponta := cotovelo + dir*0.42 + Vector3.UP*_rng.randf_range(0.6,1.23)
		_galho(base, cotovelo, 0.11, 0.074)
		_galho(cotovelo, ponta, 0.076, 0.012)
		_galho(cotovelo.lerp(ponta,0.36), cotovelo+dir.rotated(Vector3.UP,1.2)*0.6+Vector3.UP*0.74,0.05,0.01)
		_galho(Vector3.UP*0.31, dir*0.8 - Vector3.UP*0.09, 0.15,0.03)
	return _st.commit()


func _galho(a: Vector3,b: Vector3,r: float,s: float) -> void:
	var eixo := (b-a).normalized()
	var u := eixo.cross(Vector3.FORWARD).normalized()
	for i in 5:
		var v := u.rotated(eixo,i*TAU/5)
		var w := u.rotated(eixo,(i+1)*TAU/5)
		_face(a+v*r,b+v*s,a+w*r,0.96)
		_face(b+v*s,b+w*s,a+w*r,0.96)
