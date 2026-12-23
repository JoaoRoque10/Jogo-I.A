@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,0,14,10)
	bloco(Vector3(0,2.25,-4.8), Vector3(14,4.5,0.4),PEDRA,true)
	for lado in [-1,1]:
		bloco(Vector3(lado*6.75,2.25,0),Vector3(0.5,4.5,10),PEDRA,true)
	parede_frontal(7,4.8,4.5,1.8)
	corte = 7
	bloco(Vector3(0,4.6,0),Vector3(14,0.5,10),ARDOSIA)
	corte = INF


func detalhar() -> void:
	ladrilho(0,0,14,10,1)
	cantaria(0,-4.56,14,4.4)
	friso(0, 4.15, -4.4, 13.6)
	# Tapete de leitura central com borda dourada e púlpito de consulta.
	bloco(Vector3(0, 0.045, 0.6), Vector3(2.4, 0.03, 7.6), "273e4c")
	for sx in [-1.06, 1.06]:
		bloco(Vector3(sx, 0.06, 0.6), Vector3(0.10, 0.025, 7.4), OURO)
	bloco(Vector3(0, 0.52, -2.1), Vector3(0.95, 1.04, 0.78), MADEIRA, true)
	bloco(Vector3(0, 1.12, -2.1), Vector3(1.18, 0.14, 0.92), "8e6243", false, Vector3(0.22, 0, 0))
	adereco(preload("res://mundo/assets/kaykit/spellBook.glb"), Vector3(0.0, 1.18, -2.08), 1.18, 0.0)
	adereco(preload("res://mundo/assets/kaykit/bookcaseWideFilled.glb"), Vector3(-5.8, 0.02, -1.2), 1.05, PI * 0.5, false, true)
	adereco(preload("res://mundo/assets/kaykit/bookcaseWideFilled.glb"), Vector3(5.8, 0.02, -1.2), 1.05, -PI * 0.5, false, true)
	adereco(preload("res://mundo/assets/kaykit/potionLarge_blue.glb"), Vector3(-3.0, 1.18, -0.35), 0.95, 0.3)
	adereco(preload("res://mundo/assets/kaykit/bookOpenA.glb"), Vector3(3.1, 1.18, -0.25), 1.12, -0.2)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(-2.6, 0.0, 5.6), 1.12, 0.0)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(2.6, 0.0, 5.6), 1.12, 0.0)
	luz_cor(Vector3(0.0, 2.3, -2.0), Color("56d2ff"), 5.5, 1.6)
	# Pilares internos e estandartes da sabedoria anã.
	for lado in [-1, 1]:
		pilar(lado * 6.2, -4.1, 4.4, 0.85, false)
		pilar(lado * 6.2, 4.1, 4.4, 0.85, false)
	luz(Vector3(0,3.35,1.45),7.0,2.1)
	var tons := ["723e2a","42473e","a06f4e","44434b","925038","514331","5e6347"]
	for i in 3:
		var x := (i-1)*4.0
		var z := -3.84
		bloco(Vector3(x,1.58,z),Vector3(3.18,3.16,0.71),"4b3027",true)
		for j in 5:
			bloco(Vector3(x,0.22+j*0.73,z+0.09),Vector3(3.19,0.11,0.96),"82553b")
			if j == 4:
				continue
			for k in 10:
				if (j*3+i+k)%9 < 2:
					continue
				var h := 0.36+0.055*((k+i+j)%5)
				var p := Vector3(x-1.28+k*0.281,0.27+j*0.73+h/2,z+0.4)
				bloco(p,Vector3(0.244,h,0.27),tons[(i+j*3+k)%7])
				bloco(p+Vector3(0,h*0.19,0.14),Vector3(0.215,0.039,0.026),"bc9968")
	for lado in [-1,1]:
		var x: float = lado*3.6
		bloco(Vector3(x,0.5,0.09),Vector3(2.12,1.0,1.59),MADEIRA,true)
		bloco(Vector3(x,1.09,0.09),Vector3(2.27,0.18,1.77),"91684c")
		bloco(Vector3(x,0.32,1.58),Vector3(1.93,0.64,0.55),"503e35",true)
		for i in [-1,1]:
			bloco(Vector3(x+i*0.245,1.23,0.21),Vector3(0.46,0.07,0.61),"ecd5a7",false,Vector3(0,0,-0.09*i))
		bloco(Vector3(x+0.8,1.44,-0.46),Vector3(0.16,0.51,0.16),"ffdc94")
		bloco(Vector3(x+0.8,1.76,-0.46),Vector3(0.09,0.16,0.09),LUZ)
		var apoio := Vector3(x-0.75,1.18,-0.31)
		apoio.y += adereco(preload("res://mundo/assets/kaykit/bookA.glb"), apoio, 1.22, 0.06*lado, true)
		if lado < 0:
			adereco(preload("res://mundo/assets/kaykit/bookC.glb"), apoio, 1.14, 0.25, true)
		luz(Vector3(x+0.8,2.15,-1.35),6.3,3.3)
	corte = 7
	for lado in [-1,1]:
		janela(Vector3(lado*4.3,2.51,5.1))
		pilar(lado * 2.15, 5.05, 4.45, 0.56, false)
	arco(Vector3(0, 0, 5.08), 1.82, 2.55, 0.36, 0.45, BORDA)
	arco(Vector3(0, 0, 5.26), 1.72, 2.55, 0.14, 0.18, OURO)
	friso(0, 4.3, 5.15, 14.0)
	losango(Vector3(0, 4.3, 5.36), 0.72, OURO)
	bloco(Vector3(0,3.45,5.18),Vector3(4.12,0.34,0.4),MADEIRA)
	corte = INF
