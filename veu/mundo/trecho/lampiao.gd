@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## PROPOSTA • marco de cantaria com uma lanterna de ferro no cotovelo da estrada.


func volume() -> void:
	bloco(Vector3(0,0.07,0),Vector3(1.16,0.52,1.03),PEDRA,true)
	bloco(Vector3(0,0.36,0),Vector3(1.04,0.14,0.94),BORDA)
	bloco(Vector3(0,1.08,0),Vector3(0.86,1.32,0.75),FERRO,true)
	for i in 4:
		bloco(Vector3(0,0.58+i*0.32,0),Vector3(0.88,0.30,0.79),PEDRA if i%2 else ARDOSIA)
	for lado in [-1,1]:
		bloco(Vector3(0,1.01,0.4*lado),Vector3(0.52,0.98,0.05),"26333b")
		losango(Vector3(0,1.06,0.44*lado),0.35,OURO)
		losango(Vector3(0,1.06,0.51*lado),0.19,FERRO)
	bloco(Vector3(0,1.64,0),Vector3(0.99,0.09,0.91),OURO)
	bloco(Vector3(0,1.78,0),Vector3(1.10,0.20,0.96),BORDA)
	bloco(Vector3(0,1.96,0),Vector3(0.68,0.19,0.68),FERRO)
	bloco(Vector3(0,2.40,0),Vector3(0.47,0.72,0.47),LUZ,true)
	for lado in [-1,1]:
		for face in [-1,1]:
			bloco(Vector3(lado*0.24,2.4,face*0.24),Vector3(0.075,0.78,0.075),FERRO)
	for y in [2.08,2.41,2.73]:
		bloco(Vector3(0,y,0),Vector3(0.55,0.046,0.55),OURO)
	for i in 4:
		var t := 0.89-0.168*i
		bloco(Vector3(0,2.82+i*0.105,0),Vector3(t,0.11,t),FERRO if i<3 else OURO)
	losango(Vector3(0,3.34,0),0.27,OURO)
	luz(Vector3(0.3,2.37,0.42),5.3,2.6)
