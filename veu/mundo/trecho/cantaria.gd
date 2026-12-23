@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## PROPOSTA • marcos esculpidos na passagem da clareira à subida.
var estatua := false


func volume() -> void:
	# Pé enterrado para acompanhar a inclinação da trilha.
	bloco(Vector3(0,-0.08,0),Vector3(2.64,0.88,2.45),FERRO,true)
	bloco(Vector3(0,0.41,0),Vector3(2.58,0.14,2.37),BORDA)
	if estatua:
		guardiao(Vector3(0,0.48,0))
		return
	bloco(Vector3(0,1.65,0),Vector3(1.86,2.34,1.72),PEDRA,true)
	for y in [0.55,2.72]:
		bloco(Vector3(0,y,0),Vector3(2.16,0.20,1.98),FERRO)
		bloco(Vector3(0,y+0.11,0),Vector3(2.1,0.05,1.93),OURO)
	for lado in [-1,1]:
		for frente in [-1,1]:
			bloco(Vector3(lado*0.80,1.62,frente*0.76),Vector3(0.16,1.99,0.24),BORDA)
		bloco(Vector3(0,1.7,lado*0.87), Vector3(1.31,1.92,0.07),"26313c")
		for j in 3:
			losango(Vector3(0,1.68,lado*(0.93+j*0.068)),0.84-0.249*j,[OURO,FERRO,FOGO][j])
	bloco(Vector3(0,2.96,0),Vector3(2.35,0.24,2.15),BORDA)
	bloco(Vector3(0,3.16,0),Vector3(1.36,0.18,1.36),FERRO)
	for i in 8:
		var a := TAU*i/8.0
		var dir := Vector3(sin(a),0,cos(a))
		bloco(dir*0.55+Vector3.UP*3.51, Vector3(0.17,0.81,0.13),FERRO,false,Vector3(0.17,a,0))
		bloco(dir*0.56+Vector3.UP*3.61, Vector3(0.48,0.08,0.13),OURO,false,Vector3(0,a,0))
		bloco(dir*0.24+Vector3.UP*3.63, Vector3(0.3,1.04+0.35*sin(3*a),0.3),FOGO,false,Vector3(0.16,a,0.12))
	bloco(Vector3(0,3.93,0),Vector3(0.38,1.51,0.38),LUZ,false,Vector3(0.17,0,0.06))
	# A luz também deve se encerrar antes do plano de 50%.
	luz(Vector3(0,3.95,0.42),2.2,3.5)
