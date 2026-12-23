@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Rua do Comércio dentro da montanha com 3 lojas visualmente distintas e funcionais:
## 1) Oeste (-8): Forja do Armeiro (Armas & Armaduras — ferro/pedra escura)
## 2) Centro (0): Cozinha & Taverna Anã (Comida — madeira quente/vinho + Kenney Food Kit)
## 3) Leste (+8): Botica & Lapidaria Anã (Alquimia, Gemas & Mineração — pedra clara/ouro/ciano)


func volume() -> void:
	piso(0, 0, 28, 24)
	for lado in [-1, 1]:
		mureta(0, lado * 11.74, 28, 0.52)
		mureta(-13.74, lado * 7.5, 0.52, 9)
		mureta(13.74, lado * 8, 0.52, 8)
	rampa(Vector3(14, 0, 0), Vector3(42, -8, 0), 9)
	for i in 4:
		var x := 17 + i * 7
		braseiro(Vector3(x, -8 * (x - 14) / 28.0 + 1.11, -4.21))
	for x in [-8, 0, 8]:
		bloco(Vector3(x, 1, -8), Vector3(6.2, 2, 5), FERRO if x == -8 else (MADEIRA if x == 0 else PEDRA), true)


func detalhar() -> void:
	ladrilho(0, 0, 14, 12)
	bloco(Vector3(0, 2.45, -11.93), Vector3(28, 4.9, 0.75), PEDRA, true)
	cantaria(0, -11.5, 28, 4.9)
	friso(0, 4.61, -11.28, 28)

	# Pilares e pórtico de descida para as Dungeons das Minas.
	for px in [-12.2, -4.0, 4.0, 12.2]:
		pilar(px, -10.8, 4.5, 1.15, false)
	for lado in [-1, 1]:
		pilar(13.2, lado * 4.9, 4.5, 1.15)
		braseiro(Vector3(-12.2, 0, lado * 5.2))
	bloco(Vector3(13.2, 6.5, 0), Vector3(1.25, 1.1, 11.2), PEDRA)
	bloco(Vector3(13.2, 5.95, 0), Vector3(1.38, 0.20, 11.4), OURO)
	losango(Vector3(12.5, 6.5, 0), 0.92, OURO)

	# Faixa de piso dourada guiando da Grande Forja até a rampa das Minas.
	for k in 7:
		bloco(Vector3(-11.0 + k * 3.6, 0.032, 0.0), Vector3(1.25, 0.03, 1.25), OURO, false, Vector3(0, PI / 4, 0))

	# --- 3 LOJAS COM IDENTIDADE VISUAL, PALETA, PISO E MERCADORIAS PRÓPRIAS ---
	var lojas := [
		{"x": -8.0, "piso": "383b44", "balcao": FERRO, "tampo": BORDA, "toldo_a": "3a414c", "toldo_b": "8d6c45", "placa": "3f4552", "emblema": OURO, "luz_cor": Color("ff9340")},
		{"x": 0.0, "piso": "7d5336", "balcao": MADEIRA, "tampo": "b07d4f", "toldo_a": "8e3229", "toldo_b": "e2c58a", "placa": "7e3529", "emblema": FOGO, "luz_cor": Color("ffaa4b")},
		{"x": 8.0, "piso": "5d6673", "balcao": "4c5766", "tampo": OURO, "toldo_a": "235a68", "toldo_b": "c8a464", "placa": "244e5c", "emblema": CIANO, "luz_cor": Color("6cd4ff")},
	]
	for idx in lojas.size():
		var l: Dictionary = lojas[idx]
		var x: float = l.x
		# Tapete/piso temático diante de cada loja.
		bloco(Vector3(x, 0.034, -3.5), Vector3(6.8, 0.03, 4.2), l.piso)
		bloco(Vector3(x, 0.042, -1.5), Vector3(6.8, 0.025, 0.16), OURO if idx != 2 else CIANO)
		# Postes frontais e janela traseira com identidade própria.
		for lado in [-1, 1]:
			bloco(Vector3(x + 2.95 * lado, 1.98, -5.14), Vector3(0.26, 3.96, 0.26), l.balcao, true)
			bloco(Vector3(x + 2.95 * lado, 1.06, -5.14), Vector3(0.32, 0.16, 0.32), OURO)
			janela(Vector3(x + 1.91 * lado, 4.76, -11.33))
		# Toldo listrado distinto (ocultável pela câmera).
		corte = -3.3
		for j in 9:
			var cor: String = l.toldo_a if j % 2 == 0 else l.toldo_b
			bloco(Vector3(x + (j - 4) * 0.75, 4.22, -7.6), Vector3(0.76, 0.16, 6.4), cor, false, Vector3(0.19, 0, 0))
			bloco(Vector3(x + (j - 4) * 0.75, 3.49, -4.49), Vector3(0.75, 0.43, 0.16), cor)
		corte = INF
		# Letreiro temático de ferro/cor acima do balcão.
		bloco(Vector3(x, 4.58, -4.45), Vector3(2.8, 0.62, 0.16), FERRO)
		bloco(Vector3(x, 4.58, -4.34), Vector3(2.5, 0.40, 0.08), l.placa)
		losango(Vector3(x, 4.58, -4.25), 0.32, l.emblema)
		# Balcão de atendimento.
		bloco(Vector3(x, 0.58, -4.91), Vector3(5.9, 1.16, 1.05), l.balcao, true)
		bloco(Vector3(x, 1.21, -4.86), Vector3(6.15, 0.15, 1.25), l.tampo)
		luz_cor(Vector3(x, 2.75, -4.0), l.luz_cor, 5.2, 2.5)

	# --- LOJA 1 (-8): ARMAS & ARMADURAS ---
	adereco(preload("res://mundo/assets/kaykit/weaponRack.glb"), Vector3(-11.4, 0.0, -4.6), 1.08, 0.25, false, true)
	adereco(preload("res://mundo/assets/kaykit/sword_common.glb"), Vector3(-9.7, 1.29, -4.75), 1.15, 0.3, true)
	adereco(preload("res://mundo/assets/kaykit/axeDouble_common.glb"), Vector3(-8.5, 1.29, -4.75), 1.15, -0.35, true)
	adereco(preload("res://mundo/assets/kaykit/shield_rare.glb"), Vector3(-7.3, 1.29, -4.75), 1.08, -0.15, true)
	adereco(preload("res://mundo/assets/kaykit/hammer_rare.glb"), Vector3(-6.1, 1.29, -4.75), 1.15, 0.8, true)
	adereco(preload("res://mundo/assets/kaykit/barrelDark.glb"), Vector3(-9.8, 2.0, -6.17), 1.02, 0.4)
	adereco(preload("res://mundo/assets/kaykit/crateDark.glb"), Vector3(-6.4, 2.0, -6.2), 0.92, -0.2)

	# --- LOJA 2 (0): COZINHA & TAVERNA DE COMIDA (Kenney Food Kit!) ---
	adereco(preload("res://mundo/assets/kenney_food/bread.glb"), Vector3(-2.1, 1.29, -4.75), 1.85, 0.25)
	adereco(preload("res://mundo/assets/kenney_food/cheese.glb"), Vector3(-1.1, 1.29, -4.75), 1.75, -0.3)
	adereco(preload("res://mundo/assets/kenney_food/bowl-soup.glb"), Vector3(0.0, 1.29, -4.75), 1.85, 0.1)
	adereco(preload("res://mundo/assets/kenney_food/bowl-broth.glb"), Vector3(1.0, 1.29, -4.75), 1.85, -0.4)
	adereco(preload("res://mundo/assets/kenney_food/cake.glb"), Vector3(2.0, 1.29, -4.75), 1.65, 0.2)
	adereco(preload("res://mundo/assets/kenney_food/apple.glb"), Vector3(-0.55, 1.29, -4.45), 1.7, 0.0)
	adereco(preload("res://mundo/assets/kenney_food/carrot.glb"), Vector3(0.55, 1.29, -4.45), 1.7, 0.6)
	adereco(preload("res://mundo/assets/kenney_food/barrel.glb"), Vector3(-1.8, 2.0, -6.15), 1.45, 0.3)
	adereco(preload("res://mundo/assets/kenney_food/barrel.glb"), Vector3(1.8, 2.0, -6.15), 1.45, -0.4)
	adereco(preload("res://mundo/assets/kenney_food/candle-multiple.glb"), Vector3(0.0, 2.0, -6.1), 1.8, 0.0)

	# --- LOJA 3 (+8): BOTICA & LAPIDARIA ANÃ (Alquimia, Gemas 3D & Mineração) ---
	adereco(preload("res://mundo/assets/kaykit/potionLarge_red.glb"), Vector3(5.9, 1.29, -4.75), 1.05, 0.1)
	adereco(preload("res://mundo/assets/kaykit/potionLarge_blue.glb"), Vector3(6.8, 1.29, -4.75), 1.08, -0.2)
	adereco(preload("res://mundo/assets/kaykit/potionLarge_green.glb"), Vector3(7.7, 1.29, -4.75), 1.05, 0.3)
	adereco(preload("res://mundo/assets/inferno/Gem_002.glb"), Vector3(8.7, 1.29, -4.75), 0.34, 0.3)
	adereco(preload("res://mundo/assets/inferno/Gem_004.glb"), Vector3(9.4, 1.29, -4.75), 0.32, -0.5)
	adereco(preload("res://mundo/assets/inferno/GoldPileSmall_001.glb"), Vector3(10.2, 1.29, -4.75), 0.45, 0.2)
	adereco(preload("res://mundo/assets/kaykit/chest_rare.glb"), Vector3(6.8, 2.0, -6.2), 0.95, 0.15)
	adereco(preload("res://mundo/assets/inferno/GoldPileBig_001.glb"), Vector3(9.2, 2.0, -6.15), 0.55, -0.3)

	# Área sul de carga, mesas de taverna e forja de rua.
	for i in 4:
		caixote(Vector3(-10 + 1.42 * i, 0, 7.4), i * 0.04)
	adereco(preload("res://mundo/assets/kaykit/bench.glb"), Vector3(-3.8, 0.0, 9.6), 1.15, PI, false, true)
	adereco(preload("res://mundo/assets/kaykit/crateDark.glb"), Vector3(10.6, 0.0, 7.6), 1.05, 0.2, false, true)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(11.9, 0.0, -4.4), 1.15, 0.0)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(11.9, 0.0, 4.4), 1.15, 0.0)
	objeto(preload("res://mundo/assets/monogon/Medieval Town - Free Sample-3-Trolley.obj"), Vector3(7, 0, 7), 3.35, 1.15)
	luz(Vector3(7, 3.8, 7), 6, 2.8)
	# Braseiro / fogareiro comunitário de rua.
	adereco(preload("res://mundo/assets/inferno/Brazier_004.glb"), Vector3(0.5, 0.0, 7.0), 0.85, 0.0, false, true)
	luz(Vector3(0.5, 2.2, 7.0), 5.0, 2.5)
