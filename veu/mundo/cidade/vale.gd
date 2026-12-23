@tool
extends Node3D
## PROPOSTA • pavimento assentado no relevo e bosques nas margens da rota.
const Rota := preload("res://mundo/percurso.gd")
const Formas := preload("res://mundo/pecas/formas.gd")
const PEDRA := ["958c7f", "847e77", "938e86", "aea492", "797673", "9d9387"]
const AGULHAS := ["24443e","344d43","2d4c49","3b554d"]
const SETOR := 30

var _rng := RandomNumberGenerator.new()
var _material := StandardMaterial3D.new()
var _pinheiros: Array[ArrayMesh] = []
var _tufo: ArrayMesh
var _lotes := {}
var _bosque := StaticBody3D.new()


func montar() -> void:
	_rng.seed = 7021
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.roughness = 1.0
	_bosque.name = "Troncos"
	add_child(_bosque)
	_pavimentar()
	for tom in AGULHAS:
		_pinheiros.append(_pinheiro(Color(tom)))
	_tufo = Formas.new().capim()
	_bosques()
	_agrupar()


func _malha() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(_material)
	return st


func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, cor: Color) -> void:
	st.set_normal((c-a).cross(b-a).normalized())
	st.set_color(cor)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


func _pavimentar() -> void:
	var st := _malha()
	# Ramal da porta da cabana e entroncamento. A rua principal ocupa o miolo.
	for trecho in [Vector3(-10.5,-1.7,0),Vector3(-17.8,-1.7,18),Vector3(1.7,17.8,18)]:
		var x: float = trecho.x
		while x < trecho.y - 0.17:
			var fim := minf(x+_rng.randf_range(0.53,0.78),trecho.y)
			_fiada(st,Vector3(x,0,-trecho.z),Vector3(fim,0,-trecho.z),Vector3.BACK*1.04,Vector3.BACK*1.04,0.18)
			x = fim
	var n := -1.2
	var lado := _transversal(n)
	var setor := 0
	while n < 291:
		var proximo := minf(n+_rng.randf_range(0.51,0.81)/Rota.escala(n), 291.0)
		var lado_fim := _transversal(proximo)
		var clareira := smoothstep(122,136,n)*(1-smoothstep(157,170,n))
		var desgaste := 0.052 + 0.27*clareira + 0.078*sin(n*0.27)*sin(n*0.27)
		if proximo-n > 0.065:
			_fiada(st,Rota.centro(n),Rota.centro(proximo),lado,lado_fim,desgaste)
		n = proximo
		lado = lado_fim
		if n >= setor+SETOR or n >= 291:
			var piso := MeshInstance3D.new()
			piso.name = "Lajes_%d" % setor
			piso.mesh = st.commit()
			piso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(piso)
			st = _malha()
			setor += SETOR


func _transversal(n: float) -> Vector3:
	var tangente := Rota.centro(n+0.5)-Rota.centro(n-0.5)
	var largura := 1.59+0.13*sin(n*0.43)+0.11*cos(n*0.18)
	return tangente.cross(Vector3.UP).normalized()*largura


func _fiada(st: SurfaceTool, inicio: Vector3, fim: Vector3, a: Vector3, b: Vector3, falhas: float) -> void:
	# Cada fiada reaproveita a transversal da anterior, inclusive nas curvas fechadas.
	var largura := a.length()
	var u := -1.0
	while u < 0.99:
		var v := u + _rng.randf_range(0.57,1.06)/largura
		if (1.0-v)*largura < 0.42:
			v = 1.0
		var desgaste := falhas + (0.13 if u == -1.0 or v == 1.0 else 0.0)
		if _rng.randf() > desgaste:
			var junta := _rng.randf_range(0.014,0.044)/largura
			var base := inicio.lerp(fim,0.045)
			var topo := inicio.lerp(fim,0.955)
			var cantos := [topo+b*(u+junta), topo+b*(v-junta), base+a*(v-junta), base+a*(u+junta)]
			_laje(st,cantos,Color(PEDRA[_rng.randi_range(0,PEDRA.size()-1)]))
		u = v


func _laje(st: SurfaceTool, cantos: Array, cor: Color) -> void:
	# Bisel enterrado. Só o solo original participa da física, sem degraus nas juntas.
	var altura := _rng.randf_range(0.031,0.053)
	var centro: Vector3 = (cantos[0]+cantos[2])*0.5
	centro.y = Rota.nivel(-centro.z)+altura+0.006
	var borda := PackedVector3Array()
	for i in 4:
		for j in [-1,1]:
			var p: Vector3 = cantos[i].lerp(cantos[(i+j+4)%4],_rng.randf_range(0.06,0.21))
			p.y = Rota.nivel(-p.z)+altura
			borda.append(p)
	for i in 8:
		var a := borda[i]
		var b := borda[(i+1)%8]
		var c := centro.lerp(a,1.05)+Vector3.DOWN*0.097
		var d := centro.lerp(b,1.05)+Vector3.DOWN*0.097
		_face(st,centro,a,b,cor)
		_face(st,a,c,d,cor.darkened(0.27))
		_face(st,a,d,b,cor.darkened(0.27))


func _pinheiro(tom: Color) -> ArrayMesh:
	var st := _malha()
	var casca := Color("493a33")
	for i in 7:
		var a := Vector3.RIGHT.rotated(Vector3.UP,-TAU*i/7)
		var b := Vector3.RIGHT.rotated(Vector3.UP,-TAU*(i+1)/7)
		_face(st,a*0.032-Vector3.UP*0.12,b*0.032-Vector3.UP*0.12,Vector3.UP*0.90,casca)
	# Saias sobrepostas e assimétricas. As pontas longas e curtas alternam-se.
	for nivel in 6:
		var y := 0.2+nivel*0.119
		var raio := 0.224-nivel*0.028
		var ponta := Vector3(0, minf(1,y+0.31), 0)
		var anel := PackedVector3Array()
		for i in 16:
			var dir := Vector3.RIGHT.rotated(Vector3.UP,-TAU*i/16-nivel*0.73)
			var r := raio*_rng.randf_range(0.83,1.12)*(0.72 if i%2 else 1.0)
			anel.append(dir*r+Vector3.UP*(y+_rng.randf_range(-0.024,0.024)+(0.034 if i%2 else 0.0)))
		for i in 16:
			var a := anel[i]
			var b := anel[(i+1)%16]
			var luz := tom.lightened(nivel*0.022).darkened(_rng.randf_range(0,0.13))
			_face(st,a,b,ponta,luz)
			_face(st,b,a,Vector3.UP*(y+0.063),tom.darkened(0.37))
	return st.commit()


func _bosques() -> void:
	# Laterais da oficina, recuadas para manter a leitura das placas e da cidade.
	for p in [Vector3(-17.4,8,1.8),Vector3(-16.7,6.5,6),Vector3(-13.6,9,12.8),
			Vector3(-11.1,7,13.5),Vector3(-8.4,7.4,12.7),Vector3(10,7,2.6),
			Vector3(12,9.5,5.4),Vector3(10.5,6.9,11.6),Vector3(8,5.6,12.3),
			Vector3(-14.3,8.5,22.9),Vector3(13.6,8.3,23),Vector3(10.2,5.2,23.8)]:
		_plantar(p.x,p.z,p.y)
	for lado in [-1,1]:
		var n := _rng.randf_range(26,32)
		while n < 266:
			var aberto := n > 124 and n < 172
			var abismo: bool = n > 184 and lado > 0
			if not aberto and not abismo:
				var quantidade := _rng.randi_range(2,4)
				for i in quantidade:
					var s := n+i*1.93
					var distancia := Rota.margem(s)+_rng.randf_range(-1.25,2.0)
					var altura := _rng.randf_range(4.1,9.4)
					var x: float = Rota.eixo(s)+distancia*lado
					# Evita que as copas escondam a cápsula nas curvas que voltam sobre si.
					var livre := true
					for passo in range(0,ceili(altura)+2,2):
						if absf(x-Rota.eixo(s+passo)) < 0.27*altura+1.65:
							livre = false
							break
					if livre:
						_plantar(x,s,altura)
			n += _rng.randf_range(9.0,16.0)
		for i in range(24,267):
			if i >= 130 and i <= 166:
				continue
			var p := Rota.centro(i)
			p.x += lado*_rng.randf_range(Rota.meia_pista(i)+0.12,Rota.margem(i)-0.3)
			_folhas(p)


func _plantar(x: float,n: float,altura: float) -> void:
	var p := Vector3(x,Rota.nivel(n),-n)
	var fora := absf(x-Rota.eixo(n))-Rota.margem(n)
	p.y += maxf(0,fora)*0.29
	var copa := _pinheiros[_rng.randi_range(0,_pinheiros.size()-1)]
	_instancia(copa,p,altura,Color.WHITE)
	if fora < 0.55:
		var forma := CylinderShape3D.new()
		forma.radius = 0.028*altura
		forma.height = 0.74*altura
		var col := CollisionShape3D.new()
		col.position = p+Vector3.UP*(forma.height*0.5-0.27)
		col.shape = forma
		_bosque.add_child(col)
		_folhas(p)


func _folhas(p: Vector3) -> void:
	for i in _rng.randi_range(2,5):
		var desvio := Vector3(_rng.randf_range(-0.48,0.48),-0.065,_rng.randf_range(-0.45,0.45))
		var tom := Color("526139").lerp(Color("899254"),_rng.randf())
		_instancia(_tufo,p+desvio,_rng.randf_range(0.32,0.75),tom)


func _instancia(malha: Mesh,p: Vector3,escala: float,tom: Color) -> void:
	var setor := floori(-p.z/SETOR)
	if not _lotes.has(setor):
		_lotes[setor] = {}
	if not _lotes[setor].has(malha):
		_lotes[setor][malha] = []
	var base := Basis(Vector3.UP,_rng.randf_range(0,TAU)).scaled(Vector3.ONE*escala)
	_lotes[setor][malha].append([Transform3D(base,p),tom])


func _agrupar() -> void:
	for setor in _lotes:
		for malha in _lotes[setor]:
			var dados: Array = _lotes[setor][malha]
			var lote := MultiMesh.new()
			lote.transform_format = MultiMesh.TRANSFORM_3D
			lote.use_colors = true
			lote.mesh = malha
			lote.instance_count = dados.size()
			for i in dados.size():
				lote.set_instance_transform(i,dados[i][0])
				lote.set_instance_color(i,dados[i][1])
			var visual := MultiMeshInstance3D.new()
			visual.multimesh = lote
			add_child(visual)
	_lotes.clear()
