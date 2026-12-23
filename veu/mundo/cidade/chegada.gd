@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Ponte sobre o abismo e Portão Monumental escavado na encosta da Montanha dos Anões.


func volume() -> void:
	piso(0, 18, 10, 36)
	piso(0, -2, 14, 4)
	for lado in [-1, 1]:
		mureta(lado * 7.5, 36.3, 5.4, 0.55)
		mureta(lado * 4.76, 18, 0.48, 36)
		bloco(Vector3(lado * 7.2, 6, 0), Vector3(5.6, 12, 3.2), PEDRA, true)
		mureta(lado * 5.82, -2, 2.36, 4)
	corte = 3
	bloco(Vector3(0, 11, 0), Vector3(22, 6, 3.8), ARDOSIA)
	corte = INF
	# Rampa larga entrando na caverna da montanha até a Grande Forja Central.
	rampa(Vector3(0, 0, -4), Vector3(0, 4, -20), 12)


func detalhar() -> void:
	ladrilho(0, 18, 5, 18)
	for i in 6:
		arco(Vector3(0, -19, 3.0 + i * 5.4), 3.95, 13.7, 0.79, 1.3)
	for lado in [-1, 1]:
		# Marcos de boas-vindas na cabeceira sul da ponte (sem casa fora).
		pilar(lado * 4.9, 35.6, 3.6, 1.25)
		braseiro(Vector3(lado * 4.9, 3.7, 35.6))
		bloco(Vector3(lado * 4.9, 2.0, 36.25), Vector3(0.55, 0.55, 0.08), OURO, false, Vector3(0, 0, PI / 4))
		# Guardiões ladeando o Portão da Montanha.
		guardiao(Vector3(lado * 3.55, 0, 4.1))
		for i in 7:
			var z := 1.55 + 5.4 * i
			pilar(lado * 4.8, z, 1.65, 0.78)
			if i % 2 == 0:
				braseiro(Vector3(lado * 4.8, 1.92, z))
			bloco(Vector3(lado * 4.96, -10.5, z), Vector3(1.2, 20, 1.2), PEDRA)
		for j in 36:
			bloco(Vector3(lado * 3.74, 0.027, j + 0.5), Vector3(0.16, 0.03, 0.91), OURO)
			if j % 4 == 0:
				bloco(Vector3(0, 0.025, j + 0.5), Vector3(1.05, 0.024, 1.05), BORDA, false, Vector3(0, PI / 4, 0))
		# Torres de entrada encravadas no penhasco com contrafortes e estandartes.
		torre(lado * 9.2, 0, 6.4, 16.5)
		bloco(Vector3(lado * 5.6, 4.8, 0.5), Vector3(1.9, 9.6, 2.8), PEDRA)
		cantaria(lado * 5.6, 1.92, 1.9, 9.6)
		pilar(lado * 4.55, 2.0, 8.8, 0.92, false)
		braseiro(Vector3(lado * 4.15, 0, 2.15))
		estandarte(Vector3(lado * 6.5, 8.6, 2.18))
		# Arcos internos do túnel de chegada sob a montanha.
		for k in 3:
			var z_t := -6.0 - k * 5.5
			var y_t := (k + 1) * 1.15
			# O último par termina na laje da ponte panorâmica (piso a 10 m).
			var altura := 6.4 if k == 2 else 8.0
			bloco(Vector3(lado * 6.4, y_t - 0.8 + altura * 0.5, z_t), Vector3(1.2, altura, 1.4), PEDRA)
			bloco(Vector3(lado * 5.85, y_t + 4.8, z_t), Vector3(0.25, 0.25, 1.45), OURO)
	corte = 4
	cantaria(0, 1.92, 16, 5.5, 8.2)
	# Arco duplo esculpido + grade levadiça (portcullis) erguida no topo do vão.
	arco(Vector3(0, 0, 1.85), 3.9, 4.7, 0.82, 1.15)
	arco(Vector3(0, 0, 2.42), 3.72, 4.7, 0.26, 0.26, OURO)
	for gx in range(-3, 4):
		bloco(Vector3(gx * 0.95, 5.75, 1.35), Vector3(0.14, 2.35, 0.14), FERRO)
	for gy in [4.85, 5.75, 6.65]:
		bloco(Vector3(0, gy, 1.35), Vector3(6.4, 0.16, 0.16), FERRO)
	friso(0, 10.2, 2.05, 15.2)
	friso(0, 13.0, 2.05, 15.2)
	losango(Vector3(0, 11.6, 2.32), 1.95, OURO)
	losango(Vector3(0, 11.6, 2.46), 1.42, FERRO)
	losango(Vector3(0, 11.6, 2.58), 0.86, OURO)
	for i in 9:
		bloco(Vector3((i - 4) * 1.56, 14.3, 1.25), Vector3(0.90, 1.25, 1.05), BORDA)
	corte = INF
