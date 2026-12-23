@tool
extends "res://mundo/pecas/placa.gd"
## A face de retorno indica a cabana. Ambas as direções são lidas no mundo.


func _ready() -> void:
	destino = "CIDADE ANÃ"
	super()
	var frente := find_children("*","Label3D",false,false)[0] as Label3D
	frente.font_size = 67
	frente.outline_size = 6
	var verso := frente.duplicate() as Label3D
	verso.rotation.y = PI
	verso.position.z = -0.25
	verso.text = "CABANA"
	add_child(verso)
	_bloco(Vector3(0,2,-0.14),Vector3(3.7,0.88,0.15),"482b21")
	for y in [1.62,2.38]:
		_bloco(Vector3(0,y,-0.22),Vector3(3.7,0.041,0.023),"b99859")
	for lado in [-1,1]:
		_bloco(Vector3(lado*1.68,2,0),Vector3(0.075,0.076,0.48),"cb9751")
		var telha := _bloco(Vector3(0,2.55,lado*0.24),Vector3(4.13,0.1,0.59),"42414a")
		telha.rotation.x = lado*0.36
	_bloco(Vector3(0,2.68,0),Vector3(4.19,0.09,0.1),"b88342")
	_bloco(Vector3(0,0.24,0),Vector3(0.44,0.85,0.47),"4c4748")
	_bloco(Vector3(0,0.64,0),Vector3(0.49,0.13,0.52),"85684b")
	for lado in [-1,1]:
		var ponta := _bloco(Vector3(lado*0.14,2.97,0),Vector3(0.12,0.53,0.13),"e9b965")
		ponta.rotation.z = 0.65*lado
	_bloco(Vector3(0,2.93,0),Vector3(0.13,0.69,0.13),"b48b4b")
	# O tabuleiro também impede que a câmera ou a cabeça atravessem a madeira.
	var tabua := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(3.72,1.02,0.43)
	tabua.shape = caixa
	tabua.position.y = 2.04
	add_child(tabua)
