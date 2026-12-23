@tool
extends "res://scripts/oficina.gd"


func _ready() -> void:
	sombra(Vector3.ZERO, Vector2(4.1, 2.55))
	for x in [-1, 1]:
		for z in [-1, 1]:
			caixa(self, Vector3(x*0.91, 0.42, z*0.47), Vector3(0.16, 0.84, 0.16), "4b2e22")
	for i in 4:
		caixa(self, Vector3(0, 0.87, (i-1.5)*0.35), Vector3(2.5, 0.13, 0.34), ["936043", "805036"][i%2])
	caixa(self, Vector3(0, 0.68, 0), Vector3(2.2, 0.19, 1.17), "603925")
	caixa(self, Vector3(-0.36, 0.95, 0), Vector3(0.84, 0.026, 1.42), "474e46")
	caixa(self, Vector3(-0.36, 0.79, 0.71), Vector3(0.84, 0.34, 0.03), "474e46")
	for x in [-0.7, -0.02]:
		caixa(self, Vector3(x, 0.97, 0), Vector3(0.04, 0.02, 1.42), "c19c5b")
	cilindro(self, Vector3(-0.36, 1.07, 0), 0.18, 0.22, "a65d38", 1.7)
	cilindro(self, Vector3(-0.36, 1.18, 0), 0.27, 0.012, "e99939")
	var pao := cilindro(self, Vector3(0.5, 1.03, 0.19), 0.21, 0.19, "d98636", 0.74)
	pao.scale.x = 1.65
	for i in 3:
		caixa(self, Vector3(0.36+i*0.14, 1.13, 0.19), Vector3(0.046, 0.02, 0.21), "f7c069").rotation.y = 0.25
	cilindro(self, Vector3(-0.97, 1.08, 0.33), 0.13, 0.28, "855535")
	cilindro(self, Vector3(-0.97, 1.224, 0.33), 0.11, 0.01, "35221f")
	vela(self, Vector3(0.88, 0.94, -0.35), 0.48)
	vela(self, Vector3(0.6, 0.94, -0.41), 0.25)
	luz(self, Vector3(0.72, 1.72, -0.33), "ffb85a", 1.15, 3.2)
