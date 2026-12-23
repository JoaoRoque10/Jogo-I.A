@tool
extends "res://mundo/cidade/pecas/construcao.gd"


func volume() -> void:
	piso(0,0,32,28)
	bloco(Vector3(-15.5,5,0),Vector3(1,10,28),PEDRA,true)
	bloco(Vector3(0,5,-13.5),Vector3(32,10,1),PEDRA,true)
	for lado in [-1,1]:
		bloco(Vector3(15.6,4,lado*8.5), Vector3(0.8,8,11),PEDRA,true)
	corte = 16
	bloco(Vector3(0,4,13.5),Vector3(32,8,1),PEDRA,true)
	bloco(Vector3(0,10,0),Vector3(33,1,29),ARDOSIA)
	corte = INF


func detalhar() -> void:
	ladrilho(0,0,16,14)
	cantaria(0,-12.9,31,9.8)
	friso(0,8.6,-12.6,31)
	for x in [-14,-5,5,14]:
		pilar(x,-12,9.4,1.52)
		estandarte(Vector3(x,5.54,-11.2))
	for x in [-9.5,0,9.5]:
		_fornalha(x)
	for x in [-11,-2,7]:
		_bigorna(x,5)
		_bigorna(x,-7)
	_balcao(3,-2.65,true)
	_balcao(-10,-4.2,false)
	adereco(preload("res://mundo/assets/kaykit/hammer_common.glb"), Vector3(-9.34,1.035,-4.12), 1.31, 1.2, true)
	adereco(preload("res://mundo/assets/kaykit/bucket.glb"), Vector3(-8.1,1.035,-4.38), 0.94, 0.35)
	# Mesa lateral para o chefe e vazamento de metal entre as fornalhas.
	for i in 4:
		bloco(Vector3(-12.1+i*0.48,1.1,-4.2),Vector3(0.36,0.27,0.76),OURO)
	for z in [-9.7,9.7]:
		for x in [-13,13]:
			pilar(x,z,9.7,1.45)
	for x in [-11,-2,7]:
		_balcao(x,9,false)
		luz(Vector3(x,3.3,5.6),7.0,3.0)
		for i in 5:
			bloco(Vector3(x-1.3+i*0.56,1.12,9),Vector3(0.45,0.18,1.14),FERRO)
	for z in [-2,2]:
		bloco(Vector3(-3,0.039,z),Vector3(25,0.032,0.11),OURO)
	corte = 16
	for i in 3:
		friso((i-1)*10,8.1,14.06,10)
	corte = INF


func _fornalha(x: float) -> void:
	var p := Vector3(x,0,-10.4)
	bloco(p+Vector3(0,3,-0.9),Vector3(6.65,6,3.42),FERRO,true)
	bloco(p+Vector3(0,8,-1),Vector3(3.85,5,2.68),ARDOSIA)
	for y in [6.5,8.9]:
		bloco(p+Vector3(0,y,-1),Vector3(4.1,0.24,2.98),OURO)
	cantaria(x,-9.49,6.65,6.15)
	arco(p+Vector3(0,0,1.31),2.21,2.4,0.65,1.04,BORDA)
	arco(p+Vector3(0,0,1.69),2.04,2.4,0.22,0.32,OURO)
	bloco(p+Vector3(0,1.84,1.21),Vector3(4.28,3.69,0.22),FUNDO)
	bloco(p+Vector3(0,1.29,1.35),Vector3(3.82,2.53,0.15),"ff5e1d")
	for i in 9:
		var v := p+Vector3((i-4)*0.4,1.11,1.59)
		bloco(v,Vector3(0.53,2.42+0.87*sin(i*1.6),0.3),FOGO,false,Vector3(0,0,0.15))
		bloco(v+Vector3(0,-0.4,0.17),Vector3(0.49,1.84+0.51*cos(i*1.6),0.36),LUZ)
	for i in 7:
		bloco(p+Vector3((i-3)*0.58,1.83,1.96), Vector3(0.105,3.71,0.12),FERRO)
	bloco(p+Vector3(0,0.31,1.85),Vector3(5.9,0.62,1.46),FERRO,true)
	bloco(p+Vector3(0,0.65,2),Vector3(4,0.08,0.81),FOGO)
	luz(p+Vector3(0,2.67,3.27),10,6.2)


func _bigorna(x: float,z: float) -> void:
	var p := Vector3(x,0,z)
	bloco(p+Vector3.UP*0.38,Vector3(1.1,0.76,1.12),MADEIRA,true)
	for y in [0.15,0.64,0.78]:
		bloco(p+Vector3.UP*y,Vector3(1.19,0.12,1.16),FERRO)
	bloco(p+Vector3.UP*1.01,Vector3(0.63,0.42,0.61),FERRO)
	bloco(p+Vector3.UP*1.32,Vector3(1.8,0.27,0.71),ARDOSIA)
	bloco(p+Vector3.UP*1.46,Vector3(1.81,0.07,0.73),BORDA)
	bloco(p+Vector3(1.07,1.39,0),Vector3(0.5,0.15,0.37),BORDA)


func _balcao(x: float,z: float,moldes: bool) -> void:
	var p := Vector3(x,0,z)
	bloco(p+Vector3.UP*0.49,Vector3(5.1,0.98,1.61),MADEIRA,true)
	bloco(p+Vector3.UP*0.97,Vector3(5.18,0.13,1.72),FERRO)
	for lado in [-1,1]:
		bloco(p+Vector3(lado*2.33,0.5,0),Vector3(0.14,1.02,1.69),OURO)
	if moldes:
		for i in 3:
			var centro := p+Vector3((i-1)*1.58,1.12,0)
			bloco(centro,Vector3(1.23,0.16,1.44),BORDA)
			bloco(centro+Vector3.UP*0.1,Vector3(0.2,0.045,1.21),FUNDO)
			bloco(centro+Vector3(0,0.1,0.24),Vector3(0.89,0.05,0.14),FUNDO)
		luz(p+Vector3.UP*2.48,4.9,1.8)
