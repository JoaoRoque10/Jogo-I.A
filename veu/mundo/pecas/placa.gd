@tool
extends StaticBody3D
## Letreiros físicos nas tábuas. O sinal não participa da interface.
@export var destino := "MONTANHA"
@export_range(-1, 1) var sentido := 0


func _ready() -> void:
	_bloco(Vector3(0,1.33,0),Vector3(0.22,2.66,0.22),"533627")
	_bloco(Vector3(0,2.6,0),Vector3(0.29,0.16,0.29),"b58b50")
	_bloco(Vector3(0,2,0.12),Vector3(3.7,0.88,0.15),"482b21")
	for y in [1.62,2.38]:
		_bloco(Vector3(0,y,0.201),Vector3(3.7,0.038,0.023),"b99859")
	for i in [-1,1]:
		_bloco(Vector3(1.68*i,2,0.203),Vector3(0.08,0.08,0.05),"daa65c")
		if sentido:
			var ponta := _bloco(Vector3(2.02*sentido,2+0.17*i,0.12),Vector3(0.64,0.17,0.15),"c59857")
			ponta.rotation.z = -0.64*i*sentido
	var letras := Label3D.new()
	letras.text = destino
	letras.pixel_size = 0.007
	letras.font_size = 69
	letras.modulate = Color("ffe5a4")
	letras.position = Vector3(0,2,0.215)
	letras.outline_size = 3
	add_child(letras)
	var forma := CollisionShape3D.new()
	forma.position = Vector3(0,1.32,0)
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(0.29,2.64,0.29)
	forma.shape = caixa
	add_child(forma)


func _bloco(p: Vector3, tam: Vector3, cor: String) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(cor)
	var bloco := BoxMesh.new()
	bloco.size = tam
	bloco.material = mat
	visual.mesh = bloco
	visual.position = p
	add_child(visual)
	return visual
