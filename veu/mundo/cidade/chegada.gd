@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,18,10,36)
	piso(0,-2,14,4)
	for lado in [-1,1]:
		mureta(lado*4.76,18,0.48,36)
		bloco(Vector3(lado*7,5,0),Vector3(5,10,2),PEDRA,true)
		mureta(lado*5.82,-2,2.36,4)
	corte = 3
	bloco(Vector3(0,10,0),Vector3(21,4,3),ARDOSIA)
	corte = INF
	rampa(Vector3(0,0,-4),Vector3(0,4,-20),10)


func detalhar() -> void:
	ladrilho(0,18,5,18)
	for i in 6:
		arco(Vector3(0,-19,3.0+i*5.4),3.95,13.7,0.79,1.3)
	for lado in [-1,1]:
		guardiao(Vector3(lado*3.39,0,3.9))
		for i in 7:
			var z := 1.55+5.4*i
			pilar(lado*4.8,z,1.55,0.72)
			if i%2 == 0:
				braseiro(Vector3(lado*4.8,1.86,z))
			bloco(Vector3(lado*4.96,-10.5,z),Vector3(1.2,20,1.2),PEDRA)
		for j in 36:
			bloco(Vector3(lado*3.74,0.027,j+0.5),Vector3(0.14,0.03,0.91),OURO)
		torre(lado*9,0,6,14)
		bloco(Vector3(lado*5.3,4,0.4),Vector3(1.6,8,2.4),PEDRA)
		cantaria(lado*5.3,1.61,1.6,8)
		braseiro(Vector3(lado*4.1,0,1.86))
	corte = 4
	cantaria(0,1.51,15,4,8)
	arco(Vector3(0,0,1.71),3.8,4.55,0.73,0.95)
	arco(Vector3(0,0,2.18),3.65,4.55,0.21,0.21,OURO)
	friso(0,9.77,1.73,14)
	losango(Vector3(0,9.72,2.04),1.73,OURO)
	losango(Vector3(0,9.72,2.17),1.27,FERRO)
	losango(Vector3(0,9.72,2.28),0.78,OURO)
	for i in 9:
		bloco(Vector3((i-4)*1.44,12.36,1.04),Vector3(0.82,1,0.95),BORDA)
	corte = INF
