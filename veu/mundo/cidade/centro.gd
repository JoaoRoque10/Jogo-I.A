@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,1,40,38)
	for lado in [-1,1]:
		mureta(lado*12.35,19.72,15.3,0.56)
		mureta(lado*19.72,-10.5,0.56,15)
		mureta(lado*19.72,11.5,0.56,17)
	mureta(12.8,-17.78,14.4,0.44)
	mureta(-5.8,-17.78,0.6,0.44)
	bloco(Vector3(0,0.015,0),Vector3(8,0.04,8),OURO,false,Vector3(0,PI/4,0))
	rampa(Vector3(0,0,-18),Vector3(0,8,-38),12)


func detalhar() -> void:
	ladrilho(0,1,20,19)
	for i in 4:
		var l := 7.6-1.67*i
		var cores := [FERRO,OURO,FERRO,"92612e"]
		bloco(Vector3(0,0.043+i*0.009,0),Vector3(l,0.013,l),cores[i],false,Vector3(0,PI/4,0))
	for lado in [-1,1]:
		for j in 2:
			var x: float = (8+j*9)*lado
			for z in [-14,-7,8,16]:
				pilar(x,z,7.5,1.35)
		for z in [-6,6]:
			braseiro(Vector3(lado*6.75,0,z))
		for j in 3:
			var n := 9+j*3
			bloco(Vector3(n*lado,0.039,0),Vector3(1.4,0.032,1.4),OURO,false,Vector3(0,PI/4,0))
		# Galerias laterais. A ala oeste deixa livre a rua da biblioteca.
		corte = 10
		friso(lado*12.5,7.1,8.7,11)
		arco(Vector3(lado*12.5,0,8),3.5,3.25,0.52,1.12)
		corte = -4
		friso(lado*12.5,7.1,-6.25,11)
		arco(Vector3(lado*12.5,0,-7),3.5,3.25,0.52,1.12)
		corte = INF
		bloco(Vector3(lado*4.8,0.025,12.5),Vector3(0.12,0.024,14),OURO)
		for n in [2,10,18]:
			var pos := Vector3(5.64*lado,n*0.4+1.02,-18-n)
			braseiro(pos)
	bloco(Vector3(13,4,-18.5),Vector3(14,8,1),PEDRA,true)
	cantaria(13,-17.94,14,8)
	for x in [9,13,17]:
		arco(Vector3(x,0,-17.6),1.5,4.4,0.42,0.77)
		janela(Vector3(x,3.2,-17.6))
	friso(13,7.0,-17.6,14)
	bloco(Vector3(10.2,1,-29),Vector3(8.3,14,21.8),PEDRA)
	bloco(Vector3(18,1,-29),Vector3(8.2,14,21.8),PEDRA)
	bloco(Vector3(-11,1,-34.2),Vector3(9.88,14,11.7),PEDRA)
	bloco(Vector3(-11,-4.5,-23.2),Vector3(9.8,6.8,10.1),PEDRA)
	# As laterais da rua sobem até o primeiro pátio.
	for lado in [-1,1]:
		for i in 4:
			var z := 22+i*4
			var y := (4-i)*1.0
			bloco(Vector3(lado*6.1,-y+1.9,z),Vector3(1.74,5.6,3.91),PEDRA)
			bloco(Vector3(lado*6.1,-y+4.76,z),Vector3(1.91,0.17,3.98),OURO)
			if i%2 == 1:
				braseiro(Vector3(lado*6.1,-y+4.9,z))
