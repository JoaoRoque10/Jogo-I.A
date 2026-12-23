@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Bairro Residencial Oeste e Casa da Família de Dom DENTRO da Cidade dos Anões.
## Conectada diretamente à saída Oeste da Grande Forja Central (x = +12 local).


func volume() -> void:
	# Terraço residencial 24 x 24 m dentro da montanha.
	piso(0, 0, 24, 24)
	# Muretas externas (deixa o vão leste z = -5..+5 aberto para a Grande Forja).
	mureta(-11.72, 0, 0.56, 24)
	mureta(0, -11.72, 24, 0.56)
	mureta(0, 11.72, 24, 0.56)
	mureta(11.72, -8.5, 0.56, 7.0)
	mureta(11.72, 8.5, 0.56, 7.0)

	# Corpo da Casa da Família de Dom (centrada em x = -2.2, z = -3.4, porta para +Z em z = +0.6).
	bloco(Vector3(-2.2, 2.2, -7.2), Vector3(10.8, 4.4, 0.52), PEDRA, true)
	for lado in [-1, 1]:
		bloco(Vector3(-2.2 + lado * 5.2, 2.2, -3.4), Vector3(0.52, 4.4, 8.0), PEDRA, true)
	# Parede frontal da casa (+Z = +0.6) com vão aberto de 2,4 m no centro (x = -3.4..-1.0).
	corte = 2.0
	for lado in [-1, 1]:
		bloco(Vector3(-2.2 + lado * 3.3, 2.2, 0.6), Vector3(4.2, 4.4, 0.52), PEDRA, true)
	bloco(Vector3(-2.2, 3.9, 0.6), Vector3(2.6, 1.0, 0.52), PEDRA)
	# Telhado anão de ardósia com vigas de ferro e chaminé (oculta ao entrar na casa!).
	for lado in [-1, 1]:
		bloco(Vector3(-2.2 + lado * 2.8, 5.15, -3.4), Vector3(6.2, 0.36, 9.2), ARDOSIA, false, Vector3(0, 0, -0.34 * lado))
		for i in 7:
			bloco(Vector3(-2.2 + lado * (0.45 + i * 0.80), 6.08 - i * 0.27, -3.4), Vector3(0.75, 0.16, 9.35), FERRO, false, Vector3(0, 0, -0.34 * lado))
	bloco(Vector3(-2.2, 6.22, -3.4), Vector3(0.62, 0.42, 9.5), OURO)
	bloco(Vector3(1.1, 6.4, -5.8), Vector3(1.25, 3.6, 1.25), PEDRA)
	bloco(Vector3(1.1, 8.2, -5.8), Vector3(1.48, 0.25, 1.48), BORDA)
	corte = INF


func detalhar() -> void:
	ladrilho(0, 0, 12, 12)
	# Paredão de cantaria ao fundo do bairro residencial dentro da rocha.
	bloco(Vector3(-11.9, 4.5, 0), Vector3(0.6, 9.0, 24.0), PEDRA)
	# A passarela oeste cruza esta parede. A face inferior da laje está a 4,96 m.
	bloco(Vector3(0, 2.48, -11.9), Vector3(24.0, 4.96, 0.6), PEDRA)
	cantaria(0, -11.52, 23.6, 4.9)
	friso(0, 4.4, -11.3, 23.6)

	# --- DETALHES EXTERNOS DA CASA DE DOM ---
	cantaria(-2.2, -6.9, 10.4, 4.2)
	corte = 2.0
	cantaria(-2.2, 0.9, 10.4, 4.2)
	friso(-2.2, 4.05, 1.02, 10.8)
	for lado in [-1, 1]:
		janela(Vector3(-2.2 + lado * 3.4, 2.25, 0.98))
		pilar(-2.2 + lado * 1.45, 1.05, 3.85, 0.46, false)
	# Arco esculpido sobre a porta da Casa de Dom + estandarte familiar.
	arco(Vector3(-2.2, 0, 1.05), 1.28, 2.45, 0.34, 0.45, BORDA)
	arco(Vector3(-2.2, 0, 1.28), 1.18, 2.45, 0.14, 0.16, OURO)
	losango(Vector3(-2.2, 4.95, 1.08), 0.85, OURO)
	estandarte(Vector3(-7.4, 3.1, 1.02))
	corte = INF

	# --- INTERIOR ACONCHEGANTE E DETALHADO DA CASA DE DOM ---
	# Assoalho de carvalho e tapete familiar bordado.
	for i in 16:
		bloco(Vector3(-2.2, 0.04, -6.7 + i * 0.465), Vector3(9.9, 0.08, 0.44), "78523d" if i % 2 == 0 else "8c6146")
	bloco(Vector3(-2.2, 0.095, -2.8), Vector3(3.6, 0.03, 3.8), "9e422e")
	for sx in [-1.58, 1.58]:
		bloco(Vector3(-2.2 + sx, 0.11, -2.8), Vector3(0.14, 0.025, 3.65), OURO)
	for sz in [-1.72, 1.72]:
		bloco(Vector3(-2.2, 0.11, -2.8 + sz), Vector3(3.35, 0.025, 0.14), OURO)

	# Lareira de cantaria no canto nordeste interno (x = +1.1, z = -5.8).
	var lar := Vector3(1.1, 0, -5.8)
	bloco(lar + Vector3(0, 1.05, -0.35), Vector3(2.3, 2.1, 1.45), PEDRA, true)
	bloco(lar + Vector3(0, 2.9, -0.45), Vector3(1.4, 1.9, 1.05), ARDOSIA)
	bloco(lar + Vector3(0, 0.95, 0.38), Vector3(1.55, 1.42, 0.14), FUNDO)
	for i in 5:
		bloco(lar + Vector3(-0.48 + i * 0.24, 0.68, 0.46), Vector3(0.24, 0.56 + 0.26 * sin(i * 1.4), 0.20), FOGO if i % 2 == 0 else LUZ)
	bloco(lar + Vector3(0, 1.95, 0.42), Vector3(2.55, 0.22, 0.52), MADEIRA)
	bloco(lar + Vector3(0, 2.07, 0.42), Vector3(2.45, 0.06, 0.48), OURO)
	luz(lar + Vector3(0, 1.5, 1.1), 6.2, 3.0)

	# Duas camas familiares no lado oeste interno.
	for bz in [-5.1, -1.5]:
		var cama := Vector3(-5.8, 0, bz)
		bloco(cama + Vector3(0, 0.36, 0), Vector3(2.55, 0.72, 1.26), MADEIRA, true)
		bloco(cama + Vector3(0.12, 0.80, 0), Vector3(2.25, 0.20, 1.18), "8b463d" if bz < -3.0 else "3d5d6b")
		bloco(cama + Vector3(-0.88, 0.94, 0), Vector3(0.54, 0.24, 1.05), "dfd0af")
		bloco(cama + Vector3(-1.25, 0.64, 0), Vector3(0.16, 1.28, 1.32), FERRO)

	# Mesa de jantar familiar no lado leste interno (x = +1.35, z = -2.2).
	var mesa := Vector3(1.35, 0, -2.2)
	bloco(mesa + Vector3(0, 0.44, 0), Vector3(1.45, 0.88, 2.45), "563729", true)
	bloco(mesa + Vector3(0, 0.94, 0), Vector3(1.72, 0.16, 2.70), "946341")
	bloco(mesa + Vector3(0.18, 1.20, -0.52), Vector3(0.12, 0.36, 0.12), "ead095")
	bloco(mesa + Vector3(0.18, 1.44, -0.52), Vector3(0.09, 0.16, 0.09), LUZ)
	adereco(preload("res://mundo/assets/kaykit/plateFull.glb"), Vector3(1.25, 1.02, -1.75), 1.08, 0.3)
	adereco(preload("res://mundo/assets/kaykit/mug.glb"), Vector3(0.95, 1.02, -2.35), 0.85, -0.5)
	adereco(preload("res://mundo/assets/kaykit/bookOpenA.glb"), Vector3(1.45, 1.02, -2.95), 1.15, 0.2)
	adereco(preload("res://mundo/assets/kaykit/chair.glb"), Vector3(0.05, 0.08, -1.70), 1.05, PI * 0.5)
	adereco(preload("res://mundo/assets/kaykit/chair.glb"), Vector3(0.05, 0.08, -2.75), 1.05, PI * 0.45)
	luz(Vector3(-2.2, 2.75, -2.4), 6.5, 2.3)

	# Estante cheia e baú 3D reais junto à parede norte interna.
	adereco(preload("res://mundo/assets/kaykit/bookcaseFilled.glb"), Vector3(-2.4, 0.08, -6.35), 1.12, 0.0, false, true)
	adereco(preload("res://mundo/assets/kaykit/chest_uncommon.glb"), Vector3(-5.5, 0.08, -6.20), 1.08, 0.15, false, true)

	# --- PÁTIO RESIDENCIAL E RUA DE ACESSO DENTRO DA CIDADE ---
	# Passarela dourada ligando o vão leste (Grande Forja) à porta da Casa de Dom.
	for i in 8:
		bloco(Vector3(10.5 - i * 1.75, 0.032, 3.8), Vector3(1.25, 0.03, 1.25), BORDA, false, Vector3(0, PI / 4, 0))
	bloco(Vector3(-2.2, 0.036, 2.6), Vector3(2.6, 0.03, 2.6), OURO, false, Vector3(0, PI / 4, 0))

	# Lanternas/braseiros, bancos de pedra, canteiro de musgo e adereços residenciais.
	braseiro(Vector3(2.2, 0, 2.0))
	braseiro(Vector3(-6.8, 0, 2.0))
	braseiro(Vector3(9.4, 0, -5.8))
	braseiro(Vector3(9.4, 0, 5.8))
	# Banco 3D e tochas/estandartes no pátio residencial.
	adereco(preload("res://mundo/assets/kaykit/bench.glb"), Vector3(-2.2, 0.0, 9.6), 1.18, PI, false, true)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(8.8, 0.0, -4.6), 1.15, 0.0)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(8.8, 0.0, 4.6), 1.15, 0.0)
	adereco(preload("res://mundo/assets/kaykit/banner.glb"), Vector3(10.6, 0.0, -6.2), 1.2, -PI * 0.5)
	adereco(preload("res://mundo/assets/kaykit/banner.glb"), Vector3(10.6, 0.0, 6.2), 1.2, -PI * 0.5)
	# Canteiro anão de pedra com musgo e lanterna no canto nordeste do pátio.
	bloco(Vector3(6.8, 0.38, -7.8), Vector3(4.6, 0.76, 3.8), PEDRA, true)
	bloco(Vector3(6.8, 0.78, -7.8), Vector3(4.1, 0.12, 3.3), "48613f")
	bloco(Vector3(6.8, 1.15, -7.8), Vector3(1.1, 0.82, 0.9), BORDA)
	# Suprimentos, sacos e barris ao lado da casa.
	caixote(Vector3(4.6, 0, -1.2), 0.22)
	caixote(Vector3(5.8, 0, -0.8), -0.15)
	adereco(preload("res://mundo/assets/kaykit/barrelDark.glb"), Vector3(4.8, 0.0, 0.35), 1.05, 0.5)
	adereco(preload("res://mundo/assets/kaykit/lootSackB.glb"), Vector3(5.8, 0.0, 0.55), 1.1, -0.3)
	adereco(preload("res://mundo/assets/kaykit/barrelDark.glb"), Vector3(-9.2, 0.0, 6.2), 1.05, -0.3)
	adereco(preload("res://mundo/assets/kaykit/potA.glb"), Vector3(-8.2, 0.0, 6.4), 0.96, 0.4)
