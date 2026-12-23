@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Acampamento dos viajantes na cabeceira sul antes da ponte (world -10, 28, -288.5):
## tenda, fogueira de descanso, baú de armazenamento e marco de teleporte para a Cabana.


func volume() -> void:
	# Plataforma rústica de lajes na margem oeste da cabeceira (deixa a entrada da ponte livre).
	piso(0, 0, 11.0, 9.5, 0.0, "5a585f")
	mureta(-5.25, 0, 0.5, 9.5)
	mureta(0, -4.5, 11.0, 0.5)
	mureta(0, 4.5, 11.0, 0.5)


func detalhar() -> void:
	ladrilho(0, 0, 5, 4, 2.0)
	# Tenda de lona e estacas no canto oeste-norte (-2.5, 0, -1.6).
	var t := Vector3(-2.5, 0, -1.6)
	for sx in [-1.45, 1.45]:
		for sz in [-1.55, 1.55]:
			bloco(t + Vector3(sx, 1.05, sz), Vector3(0.14, 2.1, 0.14), MADEIRA, true)
	bloco(t + Vector3(0, 2.25, 0), Vector3(0.16, 0.16, 3.4), MADEIRA)
	bloco(t + Vector3(-0.92, 1.68, 0), Vector3(2.15, 0.12, 3.45), "7c4932", false, Vector3(0, 0, 0.54))
	bloco(t + Vector3(0.92, 1.68, 0), Vector3(2.15, 0.12, 3.45), "8b5539", false, Vector3(0, 0, -0.54))
	bloco(t + Vector3(0, 1.05, -1.62), Vector3(3.0, 2.1, 0.10), "6c3f2b", true)
	# Saco de dormir e mochila dentro da tenda.
	bloco(t + Vector3(-0.35, 0.14, -0.2), Vector3(1.15, 0.24, 2.05), "445c63", true)
	bloco(t + Vector3(-0.35, 0.26, -1.05), Vector3(0.95, 0.22, 0.45), "d8c5a0")
	adereco(preload("res://mundo/assets/kenney_food/bag.glb"), t + Vector3(0.75, 0.02, -0.6), 1.4, 0.4)

	# Fogueira central do acampamento (0.4, 0, 0.4) — ponto de salvar e descansar.
	var fog := Vector3(0.4, 0, 0.4)
	for i in 8:
		var ang := i * TAU / 8.0
		bloco(fog + Vector3(cos(ang) * 0.72, 0.16, sin(ang) * 0.72), Vector3(0.32, 0.28, 0.30), BORDA, false, Vector3(0, ang, 0))
	for j in 3:
		bloco(fog + Vector3(0, 0.16 + j * 0.04, 0), Vector3(0.92, 0.14, 0.16), MADEIRA, false, Vector3(0.15, j * 1.05, 0.08))
	bloco(fog + Vector3(0, 0.36, 0), Vector3(0.45, 0.56, 0.45), FOGO, false, Vector3(0.1, 0.4, 0.1))
	bloco(fog + Vector3(0, 0.44, 0), Vector3(0.24, 0.42, 0.24), LUZ, false, Vector3(-0.1, 0.8, 0.1))
	luz(fog + Vector3(0, 1.25, 0), 8.5, 3.0)

	# Banco e barril de mantimentos ao redor da fogueira.
	adereco(preload("res://mundo/assets/kaykit/bench.glb"), Vector3(0.4, 0.0, 2.55), 1.12, PI, false, true)
	adereco(preload("res://mundo/assets/kenney_food/barrel.glb"), Vector3(-3.8, 0.0, 2.4), 1.35, 0.3, false, true)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(4.5, 0.0, -3.5), 1.15, 0.0)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(4.5, 0.0, 3.5), 1.15, 0.0)

	# Baú grande de armazenamento de itens (2.4, 0, -2.2).
	adereco(preload("res://mundo/assets/inferno/ChestBig_001.glb"), Vector3(2.4, 0.0, -2.2), 0.75, -0.35, false, true)

	# Marco Rúnico de Viagem Rápida (TP ↔ Cabana) na borda leste (3.6, 0, 1.4).
	var tp := Vector3(3.6, 0, 1.4)
	bloco(tp + Vector3(0, 0.48, 0), Vector3(1.15, 0.96, 1.15), PEDRA, true)
	bloco(tp + Vector3(0, 1.02, 0), Vector3(1.26, 0.14, 1.26), OURO)
	bloco(tp + Vector3(0, 1.48, 0), Vector3(0.42, 0.86, 0.42), CIANO, false, Vector3(0.08, 0.4, -0.06))
	bloco(tp + Vector3(0, 1.62, 0), Vector3(0.24, 0.56, 0.24), CIANO_LUZ, false, Vector3(-0.08, 0.9, 0.08))
	luz_cor(tp + Vector3(0, 1.95, 0), Color("46d8ff"), 5.5, 2.2)
