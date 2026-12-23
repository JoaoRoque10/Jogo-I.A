@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,-2,24,20)
	mureta(0,7.75,24,0.5)
	mureta(11.75,-2,0.5,20)
	mureta(-11.75,-8,0.5,8)
	mureta(-11.75,6,0.5,4)
	# Paredão norte com as 3 bocas de mina ABERTAS em túnel contínuo para o Complexo Subterrâneo.
	bloco(Vector3(-11.55,5,-12.5),Vector3(2.1,10,1.4),FERRO,true)
	bloco(Vector3(-4.25,5,-12.5),Vector3(2.5,10,1.4),FERRO,true)
	bloco(Vector3(4.25,5,-12.5),Vector3(2.5,10,1.4),FERRO,true)
	bloco(Vector3(11.55,5,-12.5),Vector3(2.1,10,1.4),FERRO,true)
	bloco(Vector3(-8.0,7.3,-12.5),Vector3(5.2,5.4,1.4),FERRO,true)
	bloco(Vector3(0.0,8.4,-12.5),Vector3(6.2,3.2,1.4),FERRO,true)
	bloco(Vector3(8.0,7.3,-12.5),Vector3(5.2,5.4,1.4),FERRO,true)


func detalhar() -> void:
	bloco(Vector3(0,0.011,-2),Vector3(23.6,0.029,19.7),"635955")
	cantaria(-11.55,-11.75,2.1,9.88)
	cantaria(-4.25,-11.75,2.5,9.88)
	cantaria(4.25,-11.75,2.5,9.88)
	cantaria(11.55,-11.75,2.1,9.88)
	cantaria(-8.0,-11.75,5.2,5.2,4.65)
	cantaria(0.0,-11.75,6.2,3.0,6.85)
	cantaria(8.0,-11.75,5.2,5.2,4.65)
	for i in 11:
		var x := (i-5)*2.33
		bloco(Vector3(x,9.8,-12),Vector3(2.48,1.68+sin(i),2.76),PEDRA,false,Vector3(0,0,0.24*sin(i)))
	for x in [-8,0,8]:
		var principal: bool = x == 0
		var h := 6.75 if principal else 4.5
		var raio := 3.0 if principal else 2.51
		# Dois pórticos deslocados dão profundidade e abrem caminho direto ao Subsolo.
		for z in [-11.42,-8.38]:
			for lado in [-1,1]:
				var coluna := Vector3(x+raio*lado,h/2,z)
				bloco(coluna,Vector3(0.5,h,0.54),MADEIRA,true)
				for y in [0.5,h-0.6]:
					bloco(Vector3(coluna.x,y,z),Vector3(0.59,0.32,0.61),FERRO)
				bloco(Vector3(x+(raio-0.66)*lado,h-0.86,z),Vector3(0.3,2.25,0.48),MADEIRA,false,Vector3(0,0,0.77*lado))
			bloco(Vector3(x,h,z),Vector3(raio*2+1.56,0.62,0.72),MADEIRA)
		for lado in [-1,1]:
			bloco(Vector3(x+lado*raio,h,-9.88),Vector3(0.36,0.46,3.06),MADEIRA)
		_trilhos(x)
		if principal:
			for lado in [-1,1]:
				braseiro(Vector3(lado*3.15,0,-7.4))
			losango(Vector3(x,h,-7.92),1.67,OURO)
			losango(Vector3(x,h,-7.81),1.23,FERRO)
			losango(Vector3(x,h,-7.71),0.68,FOGO)
			luz(Vector3(x,h-1.6,-8),6,2.66)
		else:
			luz(Vector3(x,2.57,-9.8),4,0.75)
	# O eixo da mina dos dez fica livre para a câmera e o percurso.
	_vagonete(-8,4)
	_vagonete(8,4)
	luz(Vector3(1,4.2,4.1),8.0,3.1)
	luz(Vector3(-8,3.6,-4),6.2,2.15)
	var formas := preload("res://mundo/pecas/formas.gd").new()
	for i in 14:
		var pedra := MeshInstance3D.new()
		pedra.mesh = formas.pedra(87+i)
		pedra.scale = Vector3(2.1,3.5+1.7*sin(i*7.1),3.7)
		pedra.position = Vector3(-13+2*i,9.3,-14.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("544d55")
		pedra.material_override = mat
		add_child(pedra)
	for i in 3:
		caixote(Vector3(4.2,0,-3.0-1.4*i),0.14*i)
	# Veios de minério dourado e gemas 3D reais nas bocas das futuras dungeons/mineração.
	for pos in [Vector3(-11.3, 1.4, -11.4), Vector3(-4.1, 2.0, -11.4), Vector3(4.2, 1.7, -11.4), Vector3(11.1, 2.2, -11.4)]:
		bloco(pos, Vector3(0.45, 0.65, 0.35), OURO, false, Vector3(0.3, 0.5, 0.2))
		bloco(pos + Vector3(0.24, -0.22, 0.16), Vector3(0.32, 0.56, 0.28), CIANO, false, Vector3(-0.2, 0.8, 0.4))
		bloco(pos + Vector3(-0.18, -0.35, 0.20), Vector3(0.22, 0.36, 0.22), CIANO_LUZ, false, Vector3(0.15, 0.2, -0.3))
	adereco(preload("res://mundo/assets/inferno/Gem_001.glb"), Vector3(-4.25, 0.0, -10.0), 0.58, 0.4, false, true)
	adereco(preload("res://mundo/assets/inferno/Gem_003.glb"), Vector3(4.25, 0.0, -10.0), 0.58, -0.5, false, true)
	adereco(preload("res://mundo/assets/inferno/Gem_005.glb"), Vector3(11.1, 0.0, -7.8), 0.55, 0.9, false, true)
	adereco(preload("res://mundo/assets/inferno/ColumnBigBroken_001.glb"), Vector3(10.5, 0.0, 5.4), 0.72, 0.4, false, true)
	adereco(preload("res://mundo/assets/inferno/Brazier_004.glb"), Vector3(-4.25, 0.0, -7.2), 0.75, 0.0, false, true)
	adereco(preload("res://mundo/assets/inferno/Brazier_004.glb"), Vector3(4.25, 0.0, -7.2), 0.75, 0.0, false, true)
	luz_cor(Vector3(0.0, 3.2, -10.2), Color("45d1ff"), 12.0, 2.8)
	# Andaimes, pilares quebrados e suprimentos 3D das minas (KayKit Dungeon).
	adereco(preload("res://mundo/assets/kaykit/scaffold_medium.glb"), Vector3(4.2, 0.0, 5.2), 0.72, 0.0, false, true)
	adereco(preload("res://mundo/assets/kaykit/scaffold_low.glb"), Vector3(-10.5, 0.0, -2.6), 0.72, PI * 0.5, false, true)
	adereco(preload("res://mundo/assets/kaykit/pillar_broken.glb"), Vector3(-4.5, 0.0, 5.8), 0.85, 0.6, false, true)
	adereco(preload("res://mundo/assets/kaykit/crateDark.glb"), Vector3(-2.6, 0.0, 5.6), 1.05, -0.25, false, true)
	adereco(preload("res://mundo/assets/kaykit/lootSackA.glb"), Vector3(-1.6, 0.0, 5.8), 1.15, 0.4)
	# Pilha de vigas de madeira no canto sudoeste.
	for j in 3:
		bloco(Vector3(-8.5, 0.22 + j * 0.28, 5.6), Vector3(3.2, 0.26, 0.28), MADEIRA, j == 0, Vector3(0, 0.08 * j, 0))


func _trilhos(x: float) -> void:
	for i in 18:
		bloco(Vector3(x,0.059,6-i), Vector3(2.76,0.09,0.32),"4b3628")
	for lado in [-1,1]:
		bloco(Vector3(x+0.93*lado,0.16,-2.54),Vector3(0.16,0.14,18.07),ARDOSIA)
		bloco(Vector3(x+0.93*lado,0.24,-2.54),Vector3(0.17,0.03,18.07),BORDA)


func _vagonete(x: float,z: float) -> void:
	var p := Vector3(x,0,z)
	bloco(p+Vector3.UP*0.89,Vector3(2.1,0.46,2.9),FERRO,true)
	for lado in [-1,1]:
		for frente in [-1,1]:
			var roda := p+Vector3(lado*0.98,0.51,frente*0.97)
			bloco(roda,Vector3(0.23,0.61,0.61),FERRO)
			bloco(roda,Vector3(0.26,0.53,0.53),FERRO,false,Vector3(PI/4,0,0))
		bloco(p+Vector3(lado*1.03,1.54,0),Vector3(0.24,1.18,2.86),ARDOSIA)
		bloco(p+Vector3(0,1.54,1.4*lado),Vector3(2.24,1.18,0.18),MADEIRA)
		bloco(p+Vector3(0,1.98,1.4*lado),Vector3(2.29,0.15,0.25),BORDA)
	for i in 12:
		bloco(p+Vector3((i%3-1)*0.52,1.64+0.14*sin(i),floorf(i/3.0)*0.58-0.87),Vector3(0.73,0.72,0.8),FERRO,false,Vector3(i,i*0.27,i*0.81))
