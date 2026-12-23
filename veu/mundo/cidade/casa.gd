@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,-2,12,6)
	mureta(-5.75,-2,0.5,6)
	mureta(5.75,-2,0.5,6)
	mureta(0,-4.75,12,0.5)
	mureta(6.54,1,1.12,0.5)
	mureta(-6.24,1,0.65,0.5)
	mureta(19,1,4.3,0.5)
	bloco(Vector3(0,1.8,-3.3),Vector3(8,3.6,0.44),MADEIRA,true)
	for lado in [-1,1]:
		bloco(Vector3(lado*3.8,1.8,-0.3),Vector3(0.4,3.6,6.4),MADEIRA,true)
	parede_frontal(4,2.8,3.55,1.18,MADEIRA)
	corte = 5.0
	for lado in [-1,1]:
		bloco(Vector3(lado*2.14,4.38,-0.25),Vector3(4.86,0.3,7.4),ARDOSIA,false,Vector3(0,0,-0.44*lado))
		for i in 7:
			bloco(Vector3(lado*(0.32+i*0.63),5.39-i*0.3,-0.25),Vector3(0.7,0.16,7.51),FERRO,false,Vector3(0,0,-0.34*lado))
	bloco(Vector3(2.44,5,-2.21),Vector3(0.83,3.16,0.91),PEDRA)
	for i in 6:
		bloco(Vector3(0,3.56+i*0.3,2.82),Vector3(7.9-1.35*i,0.3,0.41),MADEIRA)
	corte = INF


func detalhar() -> void:
	for i in 15:
		bloco(Vector3(0,0.035,-3.13+i*0.414),Vector3(7.51,0.07,0.4),"795443" if i%2 else "906145")
	for j in 7:
		bloco(Vector3(0,0.41+j*0.4,-3.04),Vector3(7.6,0.35,0.1),"846044")
	for lado in [-1,1]:
		for z in [-2.78,2.45]:
			bloco(Vector3(lado*3.47,1.69,z),Vector3(0.25,3.38,0.25),"422f28")
	janela(Vector3(-1.87,1.86,-2.91))
	# Fogão de alvenaria e um leito estreito encostado à parede.
	bloco(Vector3(2.34,0.98,-2.44),Vector3(1.86,1.96,1.34),PEDRA,true)
	bloco(Vector3(2.34,2.63,-2.44),Vector3(1.0,1.54,0.88),ARDOSIA)
	bloco(Vector3(2.34,0.87,-1.73),Vector3(1.44,1.36,0.12),FUNDO)
	for i in 5:
		bloco(Vector3(1.85+i*0.24,0.68,-1.64),Vector3(0.25,0.56+0.3*sin(i*1.3),0.2),FOGO)
	bloco(Vector3(2.34,1.81,-1.72),Vector3(2.08,0.2,0.44),MADEIRA)
	bloco(Vector3(-2.95,0.36,0.08),Vector3(1.18,0.72,3.01),MADEIRA,true)
	bloco(Vector3(-2.95,0.81,0.08),Vector3(1.16,0.19,3), "845046")
	bloco(Vector3(-2.95,0.96,-1.07),Vector3(1.1,0.23,0.51),"d7c3a0")
	bloco(Vector3(0,0.09,0.6),Vector3(2.45,0.03,3.2),"a34f31")
	for x in [-1.1,1.1]:
		bloco(Vector3(x,0.11,0.6),Vector3(0.08,0.025,3.1),"d29e64")
	bloco(Vector3(2.62,0.41,0.41),Vector3(1.19,0.82,2.01),"54372a",true)
	bloco(Vector3(2.62,0.9,0.41),Vector3(1.44,0.17,2.22),"966441")
	bloco(Vector3(2.81,1.16,-0.14),Vector3(0.11,0.36,0.11),"e8cb93")
	bloco(Vector3(2.81,1.42,-0.14),Vector3(0.09,0.16,0.09),LUZ)
	adereco(preload("res://mundo/assets/kaykit/plateFull.glb"), Vector3(2.57,0.985,0.83), 1.07, 0.3)
	adereco(preload("res://mundo/assets/kaykit/mug.glb"), Vector3(2.28,0.985,0.12), 0.82, -0.6)
	luz(Vector3(2.42,1.49,-1.27),5,3.1)
	luz(Vector3(-1.4,2.4,1.42),5,2.35)
	corte = 4.2
	for lado in [-1,1]:
		janela(Vector3(2.54*lado,1.8,3.1))
		bloco(Vector3(lado*1.21,1.68,3.1),Vector3(0.18,3.36,0.29),"472d20")
	bloco(Vector3(0,3.31,3.11),Vector3(8.22,0.34,0.34),"472d20")
	corte = INF


	for i in 9:
		bloco(Vector3(i*1.24,0.045,5+0.17*sin(i)),Vector3(1.12,0.088,1.44),BORDA,false,Vector3(0,sin(i)*0.12,0))
	for i in 4:
		bloco(Vector3(-4.77+i*0.1,0.15+i*0.25,2.1),Vector3(1.06,0.24,0.32),MADEIRA)
	caixote(Vector3(4.96,0,1.9),0.17)
	bloco(Vector3(0,-12,-2),Vector3(12,22,6),"414453")
