@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,0,28,24)
	for lado in [-1,1]:
		mureta(0,lado*11.74,28,0.52)
		mureta(-13.74,lado*7.5,0.52,9)
		mureta(13.74,lado*8,0.52,8)
	rampa(Vector3(14,0,0),Vector3(42,-8,0),9)
	for i in 4:
		var x := 17+i*7
		braseiro(Vector3(x,-8*(x-14)/28.0+1.11,-4.21))
	for x in [-8,0,8]:
		bloco(Vector3(x,1,-8),Vector3(6,2,5),MADEIRA,true)


func detalhar() -> void:
	ladrilho(0,0,14,12)
	bloco(Vector3(0,3.65,-11.93),Vector3(28,7.3,0.75),PEDRA,true)
	cantaria(0,-11.5,28,7.3)
	friso(0,6.31,-11.28,28)
	for i in 3:
		var x := (i-1)*8
		var tecido: String = ["943e31","38605d","8b5830"][i]
		for lado in [-1,1]:
			bloco(Vector3(x+2.9*lado,1.94,-5.14),Vector3(0.23,3.88,0.23),MADEIRA,true)
			bloco(Vector3(x+2.9*lado,1.06,-5.14),Vector3(0.28,0.15,0.28),OURO)
			janela(Vector3(x+1.91*lado,4.76,-11.33))
		corte = -3.3
		for j in 9:
			var cor := tecido if j%2 == 0 else "d7b375"
			bloco(Vector3(x+(j-4)*0.75,4.22,-7.6),Vector3(0.76,0.16,6.4),cor,false,Vector3(0.19,0,0))
			bloco(Vector3(x+(j-4)*0.75,3.49,-4.49),Vector3(0.75,0.43,0.16),cor)
		corte = INF
		bloco(Vector3(x,0.58,-4.91),Vector3(5.86,1.16,1),MADEIRA,true)
		bloco(Vector3(x,1.21,-4.86),Vector3(6.1,0.15,1.23),"a4764e")
		for j in 7:
			var p := Vector3(x+(j-3)*0.69,1.37,-4.7)
			if i == 0:
				bloco(p,Vector3(0.095,0.08,0.7),MADEIRA)
				bloco(p+Vector3.FORWARD*0.27,Vector3(0.42,0.24,0.23),FERRO)
			else:
				for k in 1+(j%3):
					bloco(p+Vector3.UP*k*0.18,Vector3(0.54,0.16,0.62),OURO if i == 1 else ARDOSIA)
		luz(Vector3(x,2.59,-4.11),4.65,2.4)
	# Os estoques ficam no plano alto das bancas, atrás da mercadoria exposta.
	for x in [-9.8, -8.6, 1.78]:
		adereco(preload("res://mundo/assets/kaykit/barrelDark.glb"), Vector3(x,2,-6.17), 1.02, x*0.42)
	for x in [-1.47, 6.1, 9.2]:
		adereco(preload("res://mundo/assets/kaykit/potB.glb"), Vector3(x,2,-6.16), 0.87)
		adereco(preload("res://mundo/assets/kaykit/potA.glb"), Vector3(x+0.78,2,-6.07), 1.05)
	for i in 5:
		caixote(Vector3(-10+1.42*i,0,7.4),i*0.04)
	for i in 2:
		caixote(Vector3(-9.25+i*1.42,1.19,7.4))
	objeto(preload("res://mundo/assets/monogon/Medieval Town - Free Sample-3-Trolley.obj"),Vector3(7,0,7),3.35,1.15)
	luz(Vector3(7,3.8,7),6,3)
	# Forja de rua junto ao depósito.
	bloco(Vector3(0,0.67,7),Vector3(2.71,1.34,2.4),FERRO,true)
	for i in 5:
		bloco(Vector3((i-2)*0.44,1.36,7),Vector3(0.39,0.17,1.66),FOGO)
	luz(Vector3(0,2.01,7),4.45,2.65)
	bloco(Vector3(3.2,0.57,6.4),Vector3(0.84,1.14,0.84),MADEIRA,true)
	bloco(Vector3(3.2,1.26,6.4),Vector3(1.63,0.29,0.77),FERRO)
