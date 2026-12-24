@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,3,32,6)
	for lado in [-1,1]:
		mureta(lado*15.74,3,0.52,6)
		if lado > 0:
			mureta(10.74,5.79,10,0.42)
		else:
			mureta(-8.25,5.79,5.0,0.42)
	bloco(Vector3(0,10,-8),Vector3(36,20,16),PEDRA,true)
	bloco(Vector3(0,28,-13),Vector3(25,24,18),BORDA)
	bloco(Vector3(0,5,0.15),Vector3(8,10,0.3),MADEIRA,true)


func detalhar() -> void:
	ladrilho(0,3,16,3)
	# As duas subidas assentam na escarpa. A lateral oeste começa após a biblioteca.
	bloco(Vector3(0,-10.5,1.8),Vector3(31.7,19.4,7.4),PEDRA)
	for lado in [-1,1]:
		for x in [7.8,14.1]:
			bloco(Vector3(lado*x,-9.4,5.52),Vector3(2.25,17.2,1.66),BORDA)
			bloco(Vector3(lado*x,-2.1,5.52),Vector3(2.55,0.41,1.98),FERRO)
		for h in [2.60,2.83]:
			bloco(Vector3(lado*h,0.038,3.0),Vector3(0.12,0.024,5.1),OURO)
	for i in 2:
		var x := -13.0 if i == 0 else 0.0
		var largura := 4.35 if i == 0 else 11.25
		for j in 3:
			var z := 7.0 + j*2.65
			var topo := -0.55 - (z - 5.0) * (0.191 if i == 0 else 0.445)
			bloco(Vector3(x,topo-8.0,z),Vector3(largura,16,2.7),PEDRA)
			bloco(Vector3(x,topo-0.68,z),Vector3(largura+0.25,0.3,2.71),BORDA)
	cantaria(0,0.04,36,20)
	for i in 3:
		friso(0,11.8+i*4.0,0.24,34.7)
	for lado in [-1,1]:
		torre(14.5*lado,-1.4,6.6,16.2)
		torre(8.5*lado,-0.3,4.25,13.9)
		for x in [5.15,11.41]:
			pilar(lado*x,0.37,12.02,1.36,false)
		# Contrafortes e estandartes reais ladeando o portão do castelo.
		bloco(Vector3(lado * 6.5, 5.5, 0.75), Vector3(1.25, 11.0, 1.35), BORDA)
		bloco(Vector3(lado * 6.5, 11.1, 0.75), Vector3(1.42, 0.25, 1.48), OURO)
		estandarte(Vector3(lado * 6.5, 7.6, 1.55), "8a3927")
		guardiao(Vector3(lado*5.0,0,3.61))
		braseiro(Vector3(3.27*lado,0,1.81))
		braseiro(Vector3(8.4*lado,0,4.2))
		adereco(preload("res://mundo/assets/kaykit/banner.glb"), Vector3(lado * 10.6, 0.0, 1.8), 1.32, 0.0)
		# Arandelas ancoradas nas torres, fora do corredor do atalho.
		bloco(Vector3(lado*13.2,3.1,2.17), Vector3(0.64,1.14,0.55), FERRO)
		bloco(Vector3(lado*13.2,3.61,2.56), Vector3(0.84,0.22,1.32), OURO)
		bloco(Vector3(lado*13.2,3.78,2.76), Vector3(0.66,0.16,0.66), FERRO)
		chama(Vector3(lado*13.2,4.15,2.76))
		luz(Vector3(lado*13.2,4.47,3.24),5.8,2.1)
		for i in 3:
			janela(Vector3(lado*(5.63+i*2.96),17.49,0.41))
		# Bastiões mais altos formam a segunda muralha.
		cantaria(lado*7.0,-3.84,10.62,16,20)
		estandarte(Vector3(lado*7.4,29,-3.42))
		bloco(Vector3(lado*10.7,29,-3.81),Vector3(1.7,18,1.2),PEDRA)
	for i in 9:
		bloco(Vector3((i-4)*3.72,20.81,-0.1),Vector3(1.87,2.25,1.27),BORDA)
	for i in 3:
		friso(0,32+i*3.4,-3.45,24.4)
	for i in 7:
		bloco(Vector3(0,40.5+i*0.82,-13),Vector3(27-i*2,0.85,20-i),OURO if i == 0 else ARDOSIA)
	for i in 7:
		janela(Vector3((i-3)*3.0,25,-3.66))
	# Friso nos dois parapeitos, preservando o vão do atalho oeste.
	friso(10.74,0.57,6.06,9.8)
	friso(-8.25,0.57,6.06,4.8)
	for lado in [-1,1]:
		luz_cor(Vector3(lado*8,10,7),Color("ffc28b"),15,2.8)
		for i in 9:
			losango(Vector3(lado*(0.48+i*0.83),14.35-i*0.497,2.32),0.32,FERRO)
	# Porta real fechada. Os guardas futuros têm marcos livres diante da fachada.
	for i in 14:
		bloco(Vector3((i-6.5)*0.55,5,0.39),Vector3(0.53,10,0.22),"472e29" if i%2 else "5d3e32")
	for x in [-3.54,-0.15,0.15,3.54]:
		bloco(Vector3(x,4.36,0.59),Vector3(0.23,8.72,0.24),FERRO)
	for y in [0.63,2.2,5.87]:
		bloco(Vector3(0,y,0.71),Vector3(7.77,0.21,0.23),OURO)
		for j in 10:
			losango(Vector3((j-4.5)*0.77,y,0.86),0.19,FERRO)
	arco(Vector3(0,0,0.9),3.86,6,0.91,1.47)
	arco(Vector3(0,0,1.66),3.69,6,0.29,0.22,OURO)
	# Aduelas de pedra com juntas e filete de cobre seguindo a curva da porta.
	for i in 21:
		var a := PI * (i+0.5) / 21.0
		var radial := Vector3(cos(a),sin(a),0)
		var origem := Vector3(0,6,1.69)
		bloco(origem+radial*4.36,Vector3(0.73,0.60,0.14),BORDA if i%2 else PEDRA,false,Vector3(0,0,a))
		bloco(origem+radial*4.36+Vector3.BACK*0.10,Vector3(0.26,0.26,0.08),FERRO,false,Vector3(0,0,a+PI/4))
	for lado in [-1,1]:
		for j in 6:
			bloco(Vector3(lado*4.36,j+0.5,1.69),Vector3(0.73,0.96,0.14),PEDRA if j%2 else BORDA)
		for y in [0.48,5.9]:
			bloco(Vector3(lado*4.35,y,1.7),Vector3(0.95,0.25,0.24),OURO)
	for i in 4:
		losango(Vector3(0,4.42,0.86+i*0.09),3.35-0.82*i,[OURO,FERRO,OURO,MADEIRA][i])
	losango(Vector3(0,10.37,1.86),1.16,OURO)
	losango(Vector3(0,10.37,1.94),0.88,FERRO)
	losango(Vector3(0,10.37,2.02),0.62,OURO)
	for lado in [-1,1]:
		bloco(Vector3(3.48*lado,12.52,1.63),Vector3(8.55,0.64,1.3),OURO,false,Vector3(0,0,-0.54*lado))
		bloco(Vector3(3.48*lado,12.07,1.61),Vector3(8.55,0.32,1.31),FERRO,false,Vector3(0,0,-0.54*lado))
