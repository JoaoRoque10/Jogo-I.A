@tool
extends "res://scripts/oficina.gd"
## Cenário de teste. Os limites físicos permanecem ativos quando a parede sai de vista.

const MADEIRAS := ["79523d", "684632", "75503a", "82573c", "714934"]
const PEDRAS := ["514c4b", "4c4441", "6d6259", "5c5854", "59504a"]
const MEIA_LARGURA := 6.5
const MEIA_PROFUNDIDADE := 5.0

var _paredes: Array[Node3D] = []
var _chamas: Array[MeshInstance3D] = []
var _fagulhas: Array[MeshInstance3D] = []
var _fogo: OmniLight3D
var _tempo := 0.0


func _ready() -> void:
	_piso()
	_parede(0, MEIA_PROFUNDIDADE, MEIA_LARGURA)
	_parede(90, MEIA_LARGURA, MEIA_PROFUNDIDADE)
	_parede(180, MEIA_PROFUNDIDADE, MEIA_LARGURA)
	_parede(270, MEIA_LARGURA, MEIA_PROFUNDIDADE)
	_lareira(_paredes[0])
	_janela(_paredes[0], 2.6)
	_janela(_paredes[1], -1.8)
	_janela(_paredes[3], 1.7)
	_porta(_paredes[2])
	_barril(Vector3(-5.63, 0, -3.98))
	_barril(Vector3(-5.47, 0, -2.86))
	_barril(Vector3(5.56, 0, 3.95))
	_barril(Vector3(4.4, 0, 4.04))
	_lenha(Vector3(5.14, 0, -4.17))
	_lenha(Vector3(-4.91, 0, 4.16))
	_paredes[2].hide()
	_paredes[3].hide()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var cam := get_viewport().get_camera_3d()
	if cam:
		for parede in _paredes:
			parede.visible = parede.global_basis.z.dot(cam.global_basis.z) > 0.04
	_tempo += delta
	_fogo.light_energy = 2.65 + 0.2*sin(_tempo*7.5) + 0.11*sin(_tempo*13.3)
	for i in _chamas.size():
		_chamas[i].scale.y = 0.48 + 0.29*sin(_tempo*(6+i%4) + 5*i)
	for i in _fagulhas.size():
		var t := fposmod(_tempo * (0.51+i*0.046) + i*0.37, 1.0)
		_fagulhas[i].position.y = 0.79 + t*0.79
		_fagulhas[i].position.x = 0.52*sin(i*2.15) + 0.12*sin(i+t*5.0)
		_fagulhas[i].scale = Vector3(0.032, 0.066, 0.032) * (1.01-t)


func _piso() -> void:
	var base := Vector3(13.6, 0.54, 10.6)
	caixa(self, Vector3(0, -0.32, 0), base, "251b19")
	colisao(self, Vector3(0, -0.27, 0), base)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 20:
		var x := -6.5
		while x < 6.49:
			var largura := minf(rng.randf_range(2.4, 4.7), 6.5 - x)
			if 6.5 - x - largura < 1.0:
				largura = 6.5 - x
			var centro := Vector3(x + largura/2, -0.04, -4.75 + i*0.5)
			caixa(self, centro, Vector3(largura-0.018, 0.08, 0.485), MADEIRAS[rng.randi_range(0, 4)])
			x += largura
	painel(self, Vector3(-0.83, 0.009, 0.06), Vector2(5.7, 4.0), preload("res://arte/tapete.svg"), true)


func _parede(graus: float, distancia: float, metade: float) -> void:
	var base := Node3D.new()
	base.rotation_degrees.y = graus
	base.position = -base.basis.z * (distancia + 0.15)
	add_child(base)
	var largura := metade*2 + 0.6
	colisao(base, Vector3(0, 1.5, 0), Vector3(largura, 3, 0.3))
	caixa(base, Vector3(0, 0.1, 0), Vector3(largura, 0.2, 0.33), "382822")
	var parede := Node3D.new()
	base.add_child(parede)
	_paredes.append(parede)
	for i in 9:
		caixa(parede, Vector3(0, 0.23+i*0.37, 0), Vector3(largura, 0.36, 0.29), MADEIRAS[(i+2)%5])
	# Uma das duas paredes assume o pilar de cada canto.
	var pilares := [-metade*0.67, metade*0.67]
	if graus != 180:
		pilares.append(0.0)
	if graus == 0 or graus == 180:
		pilares.append_array([-metade, metade])
	for x in pilares:
		caixa(parede, Vector3(x, 1.84, 0.13), Vector3(0.32, 3.68, 0.44), "412b23")
		for y in [0.37, 3.02]:
			caixa(parede, Vector3(x, y, 0.13), Vector3(0.35, 0.12, 0.47), "292529")
	for y in [0.45, 3.39]:
		caixa(parede, Vector3(0, y, 0.12), Vector3(largura, 0.28, 0.38), "352522")


func _janela(parede: Node3D, x: float) -> void:
	painel(parede, Vector3(x, 1.93, 0.22), Vector2(2.49, 1.76), preload("res://arte/mountain.png"))
	for y in [1.03, 2.84]:
		caixa(parede, Vector3(x, y, 0.31), Vector3(2.85, 0.17, 0.38), "43271c")
	for ix in [-1.25, -0.44, 0.44, 1.25]:
		caixa(parede, Vector3(x+ix, 1.91, 0.28), Vector3(0.1, 1.76, 0.16), "33201c")
	caixa(parede, Vector3(x, 2.14, 0.31), Vector3(2.59, 0.08, 0.14), "33201c")
	luz(parede, Vector3(x, 2.32, 0.84), "91c6ff", 0.85, 4.9)


func _porta(parede: Node3D) -> void:
	for i in 8:
		caixa(parede, Vector3(-0.98+i*0.28, 1.45, 0.42), Vector3(0.27, 2.9, 0.1), "573624")
	for y in [0.47, 2.3, 2.94]:
		caixa(parede, Vector3(0, y, 0.54), Vector3(2.45, 0.17, 0.14), "282024")
	caixa(parede, Vector3(0.76, 1.14, 0.61), Vector3(0.16, 0.22, 0.16), "c59443")


func _lareira(parede: Node3D) -> void:
	sombra(Vector3(-2.28, 0, -3.7), Vector2(4.4, 1.9))
	var base := Node3D.new()
	base.position = Vector3(-2.28, 0, 0.59)
	parede.add_child(base)
	# O degrau fica visível mesmo quando o alto da chaminé é ocultado.
	colisao(self, Vector3(-2.28, 0.93, -4.29), Vector3(3.2, 1.86, 1.49))
	caixa(self, Vector3(-2.28, 0.11, -4.29), Vector3(3.2, 0.22, 1.49), "41393a")
	caixa(base, Vector3(0, 1.05, 0), Vector3(2.65, 1.94, 0.62), "160f13")
	for i in 9:
		var y := 0.38 + i*0.37
		if i < 4:
			for lado in [-1, 1]:
				caixa(base, Vector3(lado*1.13, y, 0.14), Vector3(0.56, 0.35, 0.99), PEDRAS[(i+lado+2)%5])
		else:
			var n := 3 + i%2
			for j in n:
				caixa(base, Vector3((j-(n-1)*0.5)*2.8/n, y, 0.1), Vector3(2.8/n-0.02, 0.35, 0.89), PEDRAS[(i+j)%5])
	caixa(base, Vector3(0, 1.64, 0.12), Vector3(3.17, 0.21, 1.26), "3c2922")
	for x in [-1.15, 0.79, 1.05]:
		vela(base, Vector3(x, 1.76, 0.56), 0.28 if x < 1 else 0.44)
	for i in 3:
		var tora := cilindro(base, Vector3(0, 0.34+i*0.1, 0.61), 0.12, 1.43, "422321")
		tora.rotation_degrees = Vector3(0, i*22-22, 90)
	for i in 13:
		var cone := CylinderMesh.new()
		cone.radial_segments = 5
		cone.rings = 0
		cone.top_radius = 0.0
		cone.bottom_radius = 0.22
		cone.height = 1.35 if i < 7 else 0.86
		var chama := _peca(base, cone, Vector3((i%7-3)*0.185, 0.69, 0.51+i*0.021), Vector3(1, 0.56, 1), "ff782a" if i < 7 else "ffe686", true)
		chama.rotation.z = sin(i*6.9)*0.35
		_chamas.append(chama)
	for i in 12:
		_fagulhas.append(caixa(base, Vector3(0, 0.8, 0.64), Vector3.ONE*0.01, "ffc04f", true))
	_fogo = luz(self, Vector3(-2.28, 1.25, -3.12), "ff902f", 2.65, 6.6)


func _barril(pos: Vector3) -> void:
	sombra(pos, Vector2(1.85, 1.85))
	colisao(self, pos + Vector3.UP*0.6, Vector3(0.94, 1.2, 0.94))
	cilindro(self, pos + Vector3.UP*0.29, 0.43, 0.58, "724529", 1.18)
	cilindro(self, pos + Vector3.UP*0.87, 0.51, 0.58, "74452c", 0.85)
	for y in [0.17, 0.58, 1.03]:
		cilindro(self, pos + Vector3.UP*y, 0.53 if y == 0.58 else 0.48, 0.1, "363339")
	cilindro(self, pos + Vector3.UP*1.17, 0.4, 0.02, "98603a")


func _lenha(pos: Vector3) -> void:
	sombra(pos, Vector2(2.5, 2.0))
	colisao(self, pos + Vector3.UP*0.45, Vector3(2.0, 0.9, 1.05))
	for i in 3:
		for j in (5-i):
			var centro := pos + Vector3((j-2+i*0.5)*0.38, 0.19+i*0.32, 0)
			cilindro(self, centro, 0.19, 1.1, "45281f").rotation.x = PI/2
			for lado in [-1, 1]:
				cilindro(self, centro + Vector3(0, 0, lado*0.55), 0.145, 0.02, "b07948").rotation.x = PI/2
