@tool
extends "res://mundo/cidade/pecas/construcao.gd"

const FORMAS := preload("res://mundo/pecas/formas.gd")
const ROCHAS := [
	preload("res://mundo/assets/monogon/rochas/MountainRocks-0.obj"),
	preload("res://mundo/assets/monogon/rochas/MountainRocks-4.obj"),
	preload("res://mundo/assets/monogon/rochas/MountainRocks-8.obj")
]
var rng := RandomNumberGenerator.new()


func volume() -> void:
	rng.seed = 501
	# O leito ocupa o fundo do desfiladeiro. Nenhuma superfície de cenário serve de piso.
	bloco(Vector3(0,-8,-326),Vector3(600,5,380),"253841")
	bloco(Vector3(0,-1,-311),Vector3(340,7,34),"326270")
	for i in 140:
		var p := Vector3(rng.randf_range(-94,94),2.54,rng.randf_range(-327,-295))
		bloco(p,Vector3(rng.randf_range(0.8,5),0.04,0.18),"66969b")
	bloco(Vector3(20,8,-391),Vector3(177,30,94),"353b49")
	bloco(Vector3(0,10,-375),Vector3(96,42,56),"454858")
	bloco(Vector3(0,10.9,-344),Vector3(14,32,36),"3d4250")
	bloco(Vector3(0,9.85,-287.9),Vector3(37,36,8.2),"494751")
	var formas := FORMAS.new()
	for i in range(-8,9):
		var pico := MeshInstance3D.new()
		pico.mesh = formas.cume(295+i)
		pico.position = Vector3(i*32,-6,-465-absf(i)*5)
		pico.scale = Vector3(82,rng.randf_range(108,172),64)
		add_child(pico)
	for i in range(-12,13):
		var lado := 1 if i > 0 else -1
		var pos := Vector3(i*12,0,-444)
		_parede(formas,pos,Vector3(21,rng.randf_range(68,121),26))
		if absi(i) > 2:
			_parede(formas,Vector3(i*12,-5,-415),Vector3(18,rng.randf_range(52,97),20))
		if absi(i) > 5:
			_parede(formas,Vector3(i*10,-7,-338),Vector3(16,rng.randf_range(38,68),17))
		if absi(i) > 8:
			_parede(formas,Vector3(lado*rng.randf_range(106,155),-5,-303),Vector3(24,89,29))
	for i in 26:
		_parede(formas,Vector3(rng.randf_range(-105,-22),-12,rng.randf_range(-280,-175)),Vector3(21,rng.randf_range(31,55),21))
	for lado in [-1,1]:
		for i in 10:
			_parede(formas,Vector3(lado*(12+i*6),-5,-337),Vector3(8.0,32.0,10.0))
		for i in 4:
			_parede(formas,Vector3(lado*(18+i*15),-9,-284),Vector3(12,35,9))
	for i in 9:
		_amostra(ROCHAS[i%3],Vector3(-33-9*i,14,-232-6*i),19)
	for i in 3:
		_amostra(ROCHAS[i],Vector3(-36-21*i,7,-339),22)
	for lado in [-1,1]:
		_parede(formas,Vector3(lado*64,-6,-335),Vector3(17,52,13))
		bloco(Vector3(lado*62,21,-326.5),Vector3(11.5,43,8.9),"465162")
		arco(Vector3(lado*62,37,-321.8),3.35,3.0,1.04,1.43)
		for i in 4:
			_cascata(Vector3(lado*(59+i*2.1),2.55,-321.5+0.1*i),35.7)
		var nascente := Vector3(lado*19,26.45,-327.14)
		bloco(nascente+Vector3(0,0.28,-3),Vector3(5.7,0.96,7.1),"456d7f")
		for sinal in [-1,1]:
			bloco(nascente+Vector3(sinal*3.06,0.52,-2.93),Vector3(0.53,1.48,7.6),PEDRA)
			_cascata(Vector3(lado*19+sinal*1.08,2.55,-326.16),24.54)
		# Paredão da cidade e torres laterais. A faixa junto ao eixo fica livre para a entrada.
		for i in 5:
			var x: float = lado*(19+i*11)
			_torre(Vector3(x,21,-343-absf(i-1)*1.3),10, rng.randf_range(18,32))
			_torre(Vector3(x*1.32,34,-407),13,rng.randf_range(23,48))
		for i in 4:
			_torre(Vector3(lado*(18+i*12),50,-430),13,rng.randf_range(24,53))
	_torre(Vector3(0,74,-447),24,44)
	# Viadutos e arcos profundos sob as ruas.
	for lado in [-1,1]:
		for i in 5:
			var x: float = lado*(14+10*i)
			arco(Vector3(x,2,-330),4.15,16,0.98,4.1)
		bloco(Vector3(lado*34,23.6,-330),Vector3(51,4,5),PEDRA)
		bloco(Vector3(lado*34,25.6,-330),Vector3(51,0.42,5.2),OURO)
		for i in 13:
			bloco(Vector3(lado*(10+4*i),26.1,-330),Vector3(1.8,1.45,4.6),BORDA)


func _parede(formas: RefCounted, pos: Vector3, escala: Vector3) -> void:
	var m := MeshInstance3D.new()
	m.mesh = formas.pedra(rng.randi_range(1,80))
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("434958").lerp(Color("6c6871"),rng.randf_range(0,0.8))
	m.material_override = material
	m.rotation.y = rng.randf_range(0,TAU)
	m.position = pos
	m.scale = escala
	add_child(m)


func _amostra(malha: Mesh, p: Vector3, largura: float) -> void:
	var forma := MeshInstance3D.new()
	forma.mesh = malha
	var a := malha.get_aabb()
	var fator := largura/maxf(a.size.x,a.size.z)
	forma.scale = Vector3.ONE*fator
	forma.position = p-(a.position+a.size*Vector3(0.5,0,0.5))*fator
	add_child(forma)


func _torre(base: Vector3,w: float,h: float) -> void:
	bloco(base+Vector3.UP*h/2,Vector3(w,h,w),PEDRA)
	var frente := base.z+w/2
	var variante := absi(roundi(base.x))%3
	# Arcada alta no embasamento, seteiras nos andares superiores.
	var pe := base+Vector3.BACK*(w/2+0.24)
	arco(pe,w*0.26,6.1,w*0.071,1.26,BORDA)
	arco(pe+Vector3.BACK*0.52,w*0.252,6.1,0.18,0.47,OURO)
	bloco(pe+Vector3.UP*3.62,Vector3(w*0.49,7.24,0.2),FERRO)
	for janela_x in [-1,0,1]:
		bloco(pe+Vector3(janela_x*w*0.137,4.5,0.28),Vector3(w*0.085,4.8-absf(janela_x),0.18),FOGO)
	for lado in [-1,1]:
		var quina := base+Vector3(w*0.45*lado,0,w/2)
		bloco(quina+Vector3.UP*h/2,Vector3(w*0.11,h,w*0.15),BORDA)
		bloco(quina+Vector3.UP*(h*0.24),Vector3(w*0.17,h*0.48,w*0.29),PEDRA)
		bloco(quina+Vector3.UP*(h*0.48),Vector3(w*0.18,0.53,w*0.31),OURO)
		losango(quina+Vector3(0,h*0.46,w*0.164),0.97,OURO)
	for y in range(12,int(h-1.8),7):
		for j in [-1,1]:
			var p := base+Vector3(j*w*0.19,y,w*0.5)
			bloco(p,Vector3(1.56,3.91,0.4),FUNDO)
			bloco(p+Vector3.BACK*0.22,Vector3(0.79,3.32,0.16),FOGO if rng.randf()<0.70 else FERRO)
			bloco(p+Vector3(0,-2,0.19),Vector3(2.08,0.34,0.63),BORDA)
			for lado in [-1,1]:
				bloco(p+Vector3(lado*0.53,1.98,0.27),Vector3(1.47,0.24,0.34),BORDA,false,Vector3(0,0,-0.78*lado))
	friso(base.x,base.y+h-1.16,frente+0.22,w)
	bloco(base+Vector3.UP*h,Vector3(w*1.16,1,w*1.16),OURO)
	if variante == 1:
		for j in 6:
			for lado in [-1,1]:
				bloco(base+Vector3((j-2.5)*w/5,h+1,lado*w*0.51),Vector3(w*0.13,1.78,1.21),BORDA)
				bloco(base+Vector3(lado*w*0.51,h+1,(j-2.5)*w/5),Vector3(1.21,1.78,w*0.13),BORDA)
	else:
		for i in 7:
			var l := w*(1.13-0.12*i)
			bloco(base+Vector3.UP*(h+0.55+i*0.92),Vector3(l,1,l),ARDOSIA)
			for lado in [-1,1]:
				bloco(base+Vector3(lado*l*0.48,h+0.82+i*0.92,l/2),Vector3(0.5,1.1,0.55),OURO)
		bloco(base+Vector3.UP*(h+6.72),Vector3(w*0.43,0.39,w*0.43),OURO)
	var chamine := base+Vector3(0.27*w,h+4.3,0)
	bloco(chamine,Vector3(1.65,8,1.65),FERRO)
	bloco(chamine+Vector3.UP*4,Vector3(2.25,0.68,2.25),BORDA)
	if rng.randf() < 0.5:
		var fumaca := CPUParticles3D.new()
		var forma := SphereMesh.new()
		forma.radial_segments = 7
		forma.rings = 4
		var tinta := StandardMaterial3D.new()
		tinta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		tinta.vertex_color_use_as_albedo = true
		forma.material = tinta
		fumaca.mesh = forma
		fumaca.position = chamine+Vector3.UP*4.5
		fumaca.amount = 22
		fumaca.lifetime = 7.0
		fumaca.preprocess = 7.0
		fumaca.gravity = Vector3(0.52,0,0)
		fumaca.direction = Vector3.UP
		fumaca.spread = 10
		fumaca.initial_velocity_min = 2
		fumaca.initial_velocity_max = 3
		fumaca.scale_amount_min = 3
		fumaca.scale_amount_max = 6
		fumaca.color_ramp = Gradient.new()
		fumaca.color_ramp.colors = PackedColorArray([Color("40394166"),Color("938a8900")])
		add_child(fumaca)


func _cascata(base: Vector3,h: float) -> void:
	bloco(base+Vector3.UP*h*0.5,Vector3(2.25,h,1.2),"6297a8")
	for i in 5:
		var p := base+Vector3(rng.randf_range(-1.0,1.0),h/2,0.74)
		bloco(p,Vector3(0.19,h*rng.randf_range(0.6,1.0),0.14),"b2d1d6")
	bloco(base,Vector3(4,1.1,4),"b2d1d6")
	var espuma := CPUParticles3D.new()
	var forma := BoxMesh.new()
	forma.size = Vector3(0.12,1.96,0.12)
	var tinta := StandardMaterial3D.new()
	tinta.albedo_color = Color("d5e2e5")
	forma.material = tinta
	espuma.mesh = forma
	espuma.amount = 21
	espuma.position = base+Vector3(0,h-1,0.91)
	espuma.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	espuma.emission_box_extents = Vector3(1,0.18,0.16)
	espuma.lifetime = sqrt(2*h/9.8)
	espuma.preprocess = espuma.lifetime
	espuma.direction = Vector3.DOWN
	espuma.spread = 2
	add_child(espuma)
