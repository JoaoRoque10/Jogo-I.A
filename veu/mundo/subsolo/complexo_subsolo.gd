@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Complexo Subterrâneo Contínuo das Minas de Véu de Cinzas (3 Alas Integradas):
## Origem local (0, 0, 0) = centro da Boca Central das Minas em mundo (90, 24, -380).
## - Ala Oeste (lx -28..-6): Galeria dos Veios de Cristal (mineração + andaime + Painel 8 Runas)
## - Ala Central (lx -9..+9): Ponte sobre Lava + Arena Rúnica do Golem de Pedra 3D
## - Ala Leste (lx +6..+28): Cripta dos Anões Caídos (Girar de Espadas + Brasão 3x3 + Baú Mímico)

# Assets reais 3D (Inferno World, KayKit Dungeon 1.0, Kenney Crypt/Props)
const INF_CLIFF_3 := preload("res://mundo/assets/inferno/Cliff_003.glb")
const INF_CLIFF_4 := preload("res://mundo/assets/inferno/Cliff_004.glb")
const INF_CRAG_1 := preload("res://mundo/assets/inferno/Crag_001.glb")
const INF_CRAG_3 := preload("res://mundo/assets/inferno/Crag_003.glb")
const INF_ROCK_BIG := preload("res://mundo/assets/inferno/RockBig_001.glb")
const INF_ROCK_MID := preload("res://mundo/assets/inferno/RockMid_002.glb")
const INF_COL_BIG := preload("res://mundo/assets/inferno/ColumnBig_001.glb")
const INF_COL_BRK := preload("res://mundo/assets/inferno/ColumnBigBroken_001.glb")
const INF_COL_BRK2 := preload("res://mundo/assets/inferno/ColumnBigBroken_002.glb")
const INF_GEAR_1 := preload("res://mundo/assets/inferno/Gear_001.glb")
const INF_GEAR_2 := preload("res://mundo/assets/inferno/Gear_002.glb")
const INF_BRAZ_2 := preload("res://mundo/assets/inferno/Brazier_002.glb")
const INF_BRAZ_4 := preload("res://mundo/assets/inferno/Brazier_004.glb")
const INF_GEM_1 := preload("res://mundo/assets/inferno/Gem_001.glb")
const INF_GEM_3 := preload("res://mundo/assets/inferno/Gem_003.glb")
const INF_GEM_5 := preload("res://mundo/assets/inferno/Gem_005.glb")
const INF_GOLD_BIG := preload("res://mundo/assets/inferno/GoldPileBig_001.glb")
const INF_GOLD_SML := preload("res://mundo/assets/inferno/GoldPileSmall_001.glb")
const INF_CHEST_BIG := preload("res://mundo/assets/inferno/ChestBig_001.glb")
const INF_PEDESTAL := preload("res://mundo/assets/inferno/Pedestal_001.glb")
const INF_PEDESTAL_BIG := preload("res://mundo/assets/inferno/PedestalBig_001.glb")
const INF_STATUE := preload("res://mundo/assets/inferno/StatueKnight_002.glb")
const INF_VASE := preload("res://mundo/assets/inferno/Vase_001.glb")
const INF_BONE := preload("res://mundo/assets/inferno/Bone_003.glb")

const KAY_WALL := preload("res://mundo/assets/kaykit/wall.glb")
const KAY_WALL_BRK := preload("res://mundo/assets/kaykit/wall_broken.glb")
const KAY_PILLAR := preload("res://mundo/assets/kaykit/pillar.glb")
const KAY_PILLAR_BRK := preload("res://mundo/assets/kaykit/pillar_broken.glb")
const KAY_TORCH_W := preload("res://mundo/assets/kaykit/torchWall.glb")
const KAY_CRATE := preload("res://mundo/assets/kaykit/crateDark.glb")
const KAY_BARREL := preload("res://mundo/assets/kaykit/barrelDark.glb")
const KAY_SACK := preload("res://mundo/assets/kaykit/lootSackA.glb")
const KAY_SWORD := preload("res://mundo/assets/kaykit/sword_rare.glb")
const KAY_AXE := preload("res://mundo/assets/kaykit/axeDouble_rare.glb")
const KAY_HAMMER := preload("res://mundo/assets/kaykit/hammer_rare.glb")
const KAY_POTION_B := preload("res://mundo/assets/kaykit/potionLarge_blue.glb")
const KAY_ARTIFACT := preload("res://mundo/assets/kaykit/artifact.glb")
const KAY_SCAF_RAIL := preload("res://mundo/assets/kaykit/scaffold_low_railing.glb")

const KEN_ALTAR := preload("res://mundo/assets/kenney_subsolo/altar-stone.glb")
const KEN_URN := preload("res://mundo/assets/kenney_subsolo/urn-round.glb")
const KEN_FIRE := preload("res://mundo/assets/kenney_subsolo/fire-basket.glb")
const KEN_WOOD_SUP := preload("res://mundo/assets/kenney_subsolo/wood-support.glb")
const KEN_SHOVEL := preload("res://mundo/assets/kenney_subsolo/shovel-dirt.glb")
const KEN_GRAVE := preload("res://mundo/assets/kenney_subsolo/gravestone-decorative.glb")

const TEX_BRASAO := preload("res://mundo/assets/subsolo/brasao_anao_puzzle.jpg")


func volume() -> void:
	_volume_ala_oeste()
	_volume_ala_central()
	_volume_ala_leste()


func detalhar() -> void:
	_detalhar_ala_oeste()
	_detalhar_ala_central()
	_detalhar_ala_leste()
	_construir_portoes_dinamicos()
	_construir_pedestais_espadas()
	_construir_pistas_runas_3d()


# ==============================================================================
# 1. ALA OESTE — GALERIA DOS VEIOS DE CRISTAL (lx -28..-6, lz -30..-4)
# ==============================================================================
func _volume_ala_oeste() -> void:
	# Túnel de entrada (Boca Oeste em lx = -8, lz = 0..-4) com sobreposição de piso.
	piso(-8.0, -1.8, 5.2, 5.4, 0.0, "464a56")
	bloco(Vector3(-10.75, 2.6, -2.0), Vector3(0.55, 5.2, 4.4), PEDRA, true)
	bloco(Vector3(-5.25, 2.6, -2.0), Vector3(0.55, 5.2, 4.4), PEDRA, true)

	# Piso principal contínuo da caverna.
	piso(-17.0, -17.0, 22.4, 26.4, 0.0, "464a56")

	# Paredes perimetrais sólidas (zero bordas abertas).
	bloco(Vector3(-19.4, 3.0, -4.0), Vector3(18.2, 6.0, 0.8), PEDRA, true) # Sul oeste da boca
	bloco(Vector3(-28.0, 3.0, -17.0), Vector3(0.9, 6.0, 26.8), PEDRA, true) # Oeste
	bloco(Vector3(-17.0, 3.0, -30.0), Vector3(22.8, 6.0, 0.9), PEDRA, true) # Norte
	# Divisória Leste (lx = -6.0) com vão de atalho em lz = -24.2..-19.8 (fechado por GradeRunasOeste).
	bloco(Vector3(-6.0, 3.0, -11.8), Vector3(0.9, 6.0, 16.0), PEDRA, true)
	bloco(Vector3(-6.0, 3.0, -27.3), Vector3(0.9, 6.0, 6.2), PEDRA, true)
	bloco(Vector3(-6.0, 5.2, -22.0), Vector3(1.1, 1.8, 4.8), PEDRA, false) # Verga do arco

	# Patamar Superior de Andaimes (ly = 2.6) encostado nas paredes Oeste e Norte (zero frestas!).
	piso(-22.75, -24.1, 10.5, 11.8, 2.6, MADEIRA)
	# Embasamento sólido recuado 0.5m sob o andaime (sem degrau na emenda da rampa!).
	bloco(Vector3(-22.75, 1.0, -24.35), Vector3(10.1, 2.0, 11.1), "4d3424", true)
	# Guarda-corpos sólidos no patamar superior (leste + trecho sul fora da rampa).
	mureta(-17.65, -24.0, 0.45, 11.6, 2.6)
	mureta(-24.6, -18.35, 6.8, 0.45, 2.6)

	# Rampa larga de madeira (largura 3.6 m, encontra o patamar exatamente em z=-18.2 na cota y=2.6).
	rampa(Vector3(-19.5, 0.0, -9.2), Vector3(-19.5, 2.6, -18.2), 3.6)
	# Apoio estrutural apenas sob o trecho alto da rampa (abaixo da cota de piso da inclinação).
	bloco(Vector3(-19.5, 0.72, -17.4), Vector3(3.4, 1.44, 1.6), "4d3424", true)


func _detalhar_ala_oeste() -> void:
	# Lajotas rústicas e trilho continuando da boca oeste até os veios de cristal.
	ladrilho(-11.5, -15.5, 5, 9, 2.1, 0.0)
	for i in 12:
		bloco(Vector3(-8.0, 0.055, -0.5 - i * 1.15), Vector3(2.4, 0.08, 0.28), "4b3628")
	for lado in [-1, 1]:
		bloco(Vector3(-8.0 + 0.85 * lado, 0.14, -6.8), Vector3(0.14, 0.12, 13.5), ARDOSIA)

	# Escoramento de madeira nos túneis e ao longo do patamar superior.
	for z_arc in [-1.4, -3.5]:
		for sx in [-1, 1]:
			bloco(Vector3(-8.0 + sx * 2.25, 2.2, z_arc), Vector3(0.42, 4.4, 0.45), MADEIRA)
		bloco(Vector3(-8.0, 4.4, z_arc), Vector3(5.2, 0.5, 0.55), MADEIRA)

	# Paredões rochosos 3D calibrados em metros reais (fora das rotas caminháveis).
	adereco(INF_CLIFF_3, Vector3(-30.5, 0.0, -10.5), 0.042, 0.6)
	adereco(INF_CLIFF_4, Vector3(-30.8, 0.0, -23.0), 0.044, 1.2)
	adereco(INF_CLIFF_3, Vector3(-18.5, 0.0, -32.2), 0.045, 2.4)
	adereco(INF_CRAG_1, Vector3(-26.8, 2.6, -28.6), 0.28, 0.5)
	adereco(INF_CRAG_3, Vector3(-14.5, 0.0, -28.8), 0.16, -0.4)
	adereco(INF_ROCK_BIG, Vector3(-26.5, 0.0, -6.2), 0.13, 0.3)
	adereco(INF_ROCK_MID, Vector3(-12.2, 0.0, -5.6), 0.22, 1.1)

	# Adereços de mineração no patamar inferior e superior (fora das rotas principais).
	adereco(KEN_WOOD_SUP, Vector3(-25.8, 2.6, -20.0), 1.5, 0.0)
	adereco(KEN_WOOD_SUP, Vector3(-25.8, 2.6, -27.2), 1.5, 0.0)
	adereco(KAY_SCAF_RAIL, Vector3(-22.8, 2.6, -18.5), 0.78, 0.0)
	adereco(KAY_CRATE, Vector3(-26.0, 2.6, -25.8), 1.05, 0.25)
	adereco(KAY_BARREL, Vector3(-26.2, 2.6, -24.4), 1.05, -0.3)
	adereco(KAY_SACK, Vector3(-24.8, 2.6, -26.2), 1.15, 0.5)
	adereco(KEN_SHOVEL, Vector3(-15.5, 0.0, -6.2), 1.65, 0.4)
	adereco(KAY_BARREL, Vector3(-14.4, 0.0, -5.5), 1.0, 0.0)

	# Pedestal Octogonal do Puzzle das 8 Runas (ao lado da Grade Oeste em lx = -8.4, lz = -19.2).
	adereco(INF_PEDESTAL, Vector3(-8.4, 0.0, -19.2), 0.36, 0.0)
	bloco(Vector3(-8.4, 0.92, -19.2), Vector3(0.95, 0.14, 0.95), OURO, false, Vector3(0, PI / 8.0, 0))
	bloco(Vector3(-8.4, 1.01, -19.2), Vector3(0.68, 0.08, 0.68), CIANO, false, Vector3(0, PI / 8.0, 0))

	# Iluminação contrastante: braseiros quentes + luz azul-ciano nos veios de cristal.
	adereco(INF_BRAZ_4, Vector3(-11.4, 0.0, -12.0), 0.52, 0.0)
	adereco(INF_BRAZ_4, Vector3(-15.8, 0.0, -25.2), 0.52, 0.0)
	adereco(INF_BRAZ_2, Vector3(-21.8, 2.6, -22.2), 0.52, 0.0)
	luz(Vector3(-11.4, 2.8, -12.0), 14.0, 3.6)
	luz(Vector3(-15.8, 2.8, -25.2), 14.0, 3.2)
	luz(Vector3(-21.8, 5.2, -22.2), 12.0, 3.2)
	luz_cor(Vector3(-24.5, 4.6, -26.5), Color("3fd6ff"), 14.0, 3.8)
	luz_cor(Vector3(-11.0, 2.8, -27.5), Color("3fd6ff"), 13.0, 3.4)
	luz_cor(Vector3(-8.4, 2.4, -19.2), Color("56e2ff"), 9.0, 2.8)

	# Cristais luminosos altos nos paredões da caverna (escala 4.5x = ~1.6 m!).
	_cristal_ciano(INF_GEM_1, Vector3(-27.0, 3.8, -14.0), 4.6, 0.4)
	_cristal_ciano(INF_GEM_3, Vector3(-20.0, 4.6, -29.0), 4.8, -0.5)
	_cristal_ciano(INF_GEM_5, Vector3(-7.0, 3.4, -15.5), 4.0, 0.9)


# ==============================================================================
# 2. ALA CENTRAL — ABISMO DO GOLEM DE PEDRA (lx -9..+9, lz -40..0)
# ==============================================================================
func _volume_ala_central() -> void:
	# Ponte larga sobre a lava (largura 6.4 m, sobrepõe Minas e Patamar Intermediário).
	piso(0.0, -9.35, 6.4, 20.3, 0.0, "4f5462")
	for sx in [-1, 1]:
		mureta(sx * 3.05, -9.3, 0.48, 19.0, 0.0)

	# Patamar Intermediário conectando Ponte + Atalho Oeste + Atalho Leste + Arena.
	piso(0.0, -21.75, 12.8, 6.5, 0.0, "4b505d")
	# Guarda-corpos em todas as bordas fora das 4 passagens!
	for sx in [-1, 1]:
		mureta(sx * 4.7, -18.65, 3.4, 0.48, 0.0) # Borda sul fora da ponte
		mureta(sx * 4.85, -24.85, 3.1, 0.48, 0.0) # Borda norte fora da entrada da arena
		mureta(sx * 6.2, -19.15, 0.45, 1.4, 0.0) # Trecho lateral sul do vão
		mureta(sx * 6.2, -24.6, 0.45, 0.9, 0.0) # Trecho lateral norte do vão

	# Arena Rúnica do Golem de Pedra (18.4 m × 15.8 m, totalmente cercada por muretas sólidas).
	piso(0.0, -32.5, 18.4, 15.8, 0.0, "464b58")
	mureta(-9.05, -32.5, 0.52, 15.8, 0.0) # Oeste
	mureta(9.05, -32.5, 0.52, 15.8, 0.0) # Leste
	mureta(0.0, -40.25, 18.4, 0.52, 0.0) # Norte
	mureta(-6.2, -24.75, 5.8, 0.52, 0.0) # Sul oeste da entrada
	mureta(6.2, -24.75, 5.8, 0.52, 0.0) # Sul leste da entrada


func _detalhar_ala_central() -> void:
	# Mar de lava animada abaixo da ponte e em torno da arena (ly = -1.55 -> mundo y = 22.45 > 22.0).
	bloco(Vector3(0.0, -1.58, -23.5), Vector3(26.0, 0.3, 41.0), FOGO)
	# Ilhotas de basalto escuro cortando a lava (cria contraste de rios de magma).
	for p_ilha in [
		Vector3(-5.0, -1.35, -9.0), Vector3(5.2, -1.35, -11.5),
		Vector3(-11.2, -1.35, -29.5), Vector3(11.2, -1.35, -31.5),
		Vector3(-4.6, -1.35, -16.0), Vector3(4.8, -1.35, -15.5)
	]:
		bloco(p_ilha, Vector3(3.4, 0.55, 4.2), FUNDO, false, Vector3(0, 0.45, 0))

	# Lajotas da ponte e anéis rúnicos dourados/ciano no chão da arena.
	ladrilho(0.0, -9.5, 3, 9, 1.9, 0.0)
	ladrilho(0.0, -32.5, 8, 7, 2.05, 0.0)
	for i in 16:
		var ang := i * TAU / 16.0
		var r1 := 5.8
		var r2 := 7.2
		bloco(Vector3(cos(ang) * r1, 0.022, -32.5 + sin(ang) * r1), Vector3(2.1, 0.025, 0.24), OURO, false, Vector3(0, -ang + PI * 0.5, 0))
		bloco(Vector3(cos(ang) * r2, 0.022, -32.5 + sin(ang) * r2), Vector3(2.5, 0.025, 0.16), CIANO if i % 2 == 0 else BORDA, false, Vector3(0, -ang + PI * 0.5, 0))
	bloco(Vector3(0.0, 0.025, -32.5), Vector3(2.8, 0.03, 2.8), OURO, false, Vector3(0, PI * 0.25, 0))
	bloco(Vector3(0.0, 0.032, -32.5), Vector3(1.6, 0.03, 1.6), CIANO, false, Vector3(0, PI * 0.25, 0))

	# Colunas colossais, colunas tombadas na lava e engrenagens gigantes anãs (calibradas em metros!).
	for sx in [-1, 1]:
		adereco(INF_COL_BIG, Vector3(sx * 4.4, -1.5, -5.8), 0.58, 0.0)
		adereco(INF_COL_BIG, Vector3(sx * 4.4, -1.5, -14.8), 0.58, 0.0)
		adereco(INF_COL_BRK, Vector3(sx * 5.2, -1.5, -10.5), 0.55, sx * 0.6)
		adereco(INF_COL_BIG, Vector3(sx * 10.6, -1.5, -26.5), 0.65, 0.0)
		adereco(INF_COL_BIG, Vector3(sx * 10.6, -1.5, -37.5), 0.65, 0.0)
		adereco(INF_COL_BRK2, Vector3(sx * 11.4, -1.5, -32.0), 0.75, sx * 0.9)
		# Engrenagens gigantes embutidas nas paredes laterais do abismo.
		adereco(INF_GEAR_1, Vector3(sx * 5.6, 3.6, -8.2), 0.45, PI * 0.5, true)
		adereco(INF_GEAR_2, Vector3(sx * 5.6, 5.4, -12.6), 0.42, PI * 0.5, true)
		adereco(INF_GEAR_1, Vector3(sx * 10.5, 4.2, -32.5), 0.48, PI * 0.5, true)
		# Braseiros na entrada da ponte e da arena.
		adereco(INF_BRAZ_2, Vector3(sx * 2.55, 0.0, -3.2), 0.52, 0.0)
		adereco(INF_BRAZ_4, Vector3(sx * 3.85, 0.0, -24.2), 0.52, 0.0)

	# Pedestal Primordial + Cristais Gigantes Ciano + Baú Épico no fundo Norte da Arena.
	adereco(INF_PEDESTAL_BIG, Vector3(0.0, 0.0, -39.2), 0.16, 0.0)
	adereco(INF_CHEST_BIG, Vector3(4.6, 0.0, -38.8), 0.50, -0.35)
	_cristal_ciano(INF_GEM_1, Vector3(-5.8, 0.0, -41.4), 7.5, 0.4)
	_cristal_ciano(INF_GEM_3, Vector3(5.8, 0.0, -41.4), 7.5, -0.5)
	_cristal_ciano(INF_GEM_5, Vector3(-2.6, 1.0, -41.8), 8.5, 0.2)
	_cristal_ciano(INF_GEM_1, Vector3(2.6, 1.0, -41.8), 8.5, -0.3)
	adereco(INF_CLIFF_3, Vector3(-11.5, -1.5, -44.0), 0.045, 0.4)
	adereco(INF_CLIFF_4, Vector3(11.5, -1.5, -44.0), 0.045, -0.5)
	adereco(INF_CLIFF_3, Vector3(0.0, -1.5, -45.5), 0.048, 0.1)

	# Iluminação épica: lava quente por baixo + cristais azul-ciano monumentais atrás do Golem.
	luz_cor(Vector3(0.0, 1.4, -10.0), Color("ff6c24"), 15.0, 3.6)
	luz_cor(Vector3(0.0, 2.2, -21.8), Color("ff923b"), 12.0, 2.8)
	luz_cor(Vector3(0.0, 3.2, -32.5), Color("ff7a2e"), 16.0, 3.2)
	luz_cor(Vector3(0.0, 4.6, -39.6), Color("46dcff"), 16.0, 4.2)


# ==============================================================================
# 3. ALA LESTE — CRIPTA DOS ANÕES CAÍDOS (lx +6..+28, lz -34..-4)
# ==============================================================================
func _volume_ala_leste() -> void:
	# Túnel de entrada (Boca Leste em lx = +8, lz = 0..-4) com sobreposição de piso.
	piso(8.0, -1.8, 5.2, 5.4, 0.0, "494d58")
	bloco(Vector3(5.25, 2.6, -2.0), Vector3(0.55, 5.2, 4.4), PEDRA, true)
	bloco(Vector3(10.75, 2.6, -2.0), Vector3(0.55, 5.2, 4.4), PEDRA, true)

	# Piso principal contínuo da Cripta (Sala das Estátuas + Antecâmara + Cofre Dourado).
	piso(17.0, -19.0, 22.4, 30.4, 0.0, "494d58")

	# Paredes externas sólidas da Cripta.
	bloco(Vector3(19.4, 2.8, -4.0), Vector3(18.2, 5.6, 0.8), PEDRA, true) # Sul leste da boca
	bloco(Vector3(28.0, 2.8, -19.0), Vector3(0.9, 5.6, 30.8), PEDRA, true) # Leste
	bloco(Vector3(17.0, 2.8, -34.0), Vector3(22.8, 5.6, 0.9), PEDRA, true) # Norte
	# Divisória Oeste (lx = +6.0) com vão de atalho em lz = -24.2..-19.8 (GradeAtalhoLeste).
	bloco(Vector3(6.0, 2.8, -11.8), Vector3(0.9, 5.6, 16.0), PEDRA, true)
	bloco(Vector3(6.0, 2.8, -29.3), Vector3(0.9, 5.6, 10.2), PEDRA, true)
	bloco(Vector3(6.0, 4.9, -22.0), Vector3(1.1, 1.5, 4.8), PEDRA, false)

	# Divisória Interna 1 (lz = -18.0): Sala das Estátuas -> Antecâmara (vão em lx = 14.5..19.5 -> GradeEspadas).
	bloco(Vector3(10.25, 2.3, -18.0), Vector3(8.5, 4.6, 0.85), PEDRA, true)
	bloco(Vector3(23.75, 2.3, -18.0), Vector3(8.5, 4.6, 0.85), PEDRA, true)
	bloco(Vector3(17.0, 4.2, -18.0), Vector3(5.6, 1.0, 1.0), BORDA, false)

	# Divisória Interna 2 (lz = -25.2): Antecâmara -> Câmara do Cofre (vão em lx = 14.5..19.5 -> PortaoCofre).
	bloco(Vector3(10.25, 2.3, -25.2), Vector3(8.5, 4.6, 0.85), PEDRA, true)
	bloco(Vector3(23.75, 2.3, -25.2), Vector3(8.5, 4.6, 0.85), PEDRA, true)
	bloco(Vector3(17.0, 4.2, -25.2), Vector3(5.6, 1.0, 1.0), OURO, false)


func _detalhar_ala_leste() -> void:
	# Lajotas nobres da Cripta e tapete de cantaria dourada no Cofre.
	ladrilho(17.0, -11.0, 9, 6, 2.1, 0.0)
	ladrilho(17.0, -21.6, 9, 3, 2.1, 0.0)
	ladrilho(17.0, -29.6, 9, 4, 2.1, 0.0)
	bloco(Vector3(17.0, 0.025, -29.6), Vector3(5.2, 0.03, 7.2), OURO)

	# Fachadas modulares reais (KayKit Dungeon) revestindo as paredes internas.
	for x_w in [9.5, 13.5, 21.0, 25.0]:
		adereco(KAY_WALL, Vector3(x_w, 0.0, -33.4), 0.95, 0.0)
		adereco(KAY_TORCH_W, Vector3(x_w, 2.2, -33.1), 1.0, 0.0)
	for z_w in [-7.5, -13.5, -21.5, -29.5]:
		adereco(KAY_WALL if z_w != -13.5 else KAY_WALL_BRK, Vector3(27.3, 0.0, z_w), 0.95, -PI * 0.5)
		adereco(KAY_TORCH_W, Vector3(27.0, 2.2, z_w), 1.0, -PI * 0.5)
	for p_pil in [Vector3(14.3, 0.0, -17.3), Vector3(19.7, 0.0, -17.3), Vector3(14.3, 0.0, -24.5), Vector3(19.7, 0.0, -24.5)]:
		adereco(KAY_PILLAR, p_pil, 0.95, 0.0)
	adereco(KAY_PILLAR_BRK, Vector3(8.5, 0.0, -15.5), 0.92, 0.5)

	# Sala 1 (Sala das Estátuas): Estátuas de cavaleiro (escala 0.10 = 3.7 m!), altar, lápides, urnas.
	adereco(INF_STATUE, Vector3(8.2, 0.0, -7.8), 0.10, PI * 0.5)
	adereco(INF_STATUE, Vector3(25.6, 0.0, -15.0), 0.10, -PI * 0.5)
	adereco(KEN_ALTAR, Vector3(25.4, 0.0, -7.4), 1.35, -PI * 0.5)
	adereco(KEN_GRAVE, Vector3(8.2, 0.0, -12.8), 1.35, PI * 0.5)
	adereco(KEN_URN, Vector3(11.6, 0.0, -5.2), 1.4, 0.0)
	adereco(KEN_URN, Vector3(24.0, 0.0, -5.2), 1.4, 0.4)
	adereco(INF_VASE, Vector3(26.0, 0.0, -11.5), 0.65, 0.0)
	adereco(INF_BONE, Vector3(10.5, 0.0, -9.2), 0.14, 0.6)
	adereco(KEN_FIRE, Vector3(12.2, 0.0, -16.2), 1.35, 0.0)
	adereco(KEN_FIRE, Vector3(21.8, 0.0, -16.2), 1.35, 0.0)
	# Placa de pedra com as inscrições do Puzzle Girar de Espadas (lx = 17.0, lz = -8.4).
	bloco(Vector3(17.0, 0.65, -8.4), Vector3(2.0, 1.3, 0.42), BORDA)
	bloco(Vector3(17.0, 1.05, -8.15), Vector3(1.55, 0.58, 0.08), OURO)

	# Antecâmara (lz = -18.5..-24.8): engrenagens na parede + alavanca do atalho leste + placa do Brasão 3x3.
	adereco(INF_GEAR_2, Vector3(11.8, 2.2, -17.4), 0.34, 0.0, true)
	adereco(INF_GEAR_2, Vector3(22.2, 2.2, -17.4), 0.34, 0.0, true)
	adereco(INF_BRAZ_4, Vector3(13.2, 0.0, -23.6), 0.50, 0.0)
	adereco(INF_BRAZ_4, Vector3(20.8, 0.0, -23.6), 0.50, 0.0)
	# Alavanca do Atalho Leste (lx = 8.4, lz = -20.2).
	bloco(Vector3(8.4, 0.55, -20.2), Vector3(0.72, 1.1, 0.72), BORDA)
	bloco(Vector3(8.4, 1.25, -20.2), Vector3(0.14, 0.75, 0.14), OURO, false, Vector3(0.0, 0.0, 0.35))

	# Câmara do Cofre Dourado (lz = -25.8..-33.5): tesouro real + pilhas de ouro + estátuas.
	adereco(INF_STATUE, Vector3(9.4, 0.0, -32.2), 0.10, 0.35)
	adereco(INF_STATUE, Vector3(24.6, 0.0, -32.2), 0.10, -0.35)
	adereco(INF_CHEST_BIG, Vector3(13.8, 0.0, -31.2), 0.52, 0.25) # Baú Real do Cofre!
	adereco(INF_GOLD_BIG, Vector3(11.2, 0.0, -31.4), 0.75, 0.4)
	adereco(INF_GOLD_BIG, Vector3(23.0, 0.0, -31.4), 0.75, -0.3)
	adereco(INF_GOLD_SML, Vector3(16.8, 0.0, -32.0), 0.85, 0.7)
	adereco(KAY_ARTIFACT, Vector3(17.0, 0.92, -32.2), 1.15, 0.0)
	adereco(INF_PEDESTAL, Vector3(17.0, 0.0, -32.2), 0.36, 0.0)
	adereco(KAY_POTION_B, Vector3(12.6, 0.0, -30.2), 1.2, 0.0)
	adereco(KEN_URN, Vector3(25.2, 0.0, -27.2), 1.4, 0.2)
	adereco(INF_BRAZ_2, Vector3(9.6, 0.0, -27.0), 0.52, 0.0)
	adereco(INF_BRAZ_2, Vector3(24.4, 0.0, -27.0), 0.52, 0.0)

	# Iluminação atmosférica da Cripta (âmbar nas tochas + brilho ciano suave no altar + ouro no Cofre).
	luz(Vector3(17.0, 3.6, -11.5), 14.0, 2.8)
	luz_cor(Vector3(25.4, 2.2, -7.4), Color("58dcff"), 7.0, 2.2)
	luz(Vector3(17.0, 3.2, -21.8), 11.0, 2.5)
	luz_cor(Vector3(17.0, 3.8, -29.8), Color("ffbf48"), 14.0, 3.4)


# ==============================================================================
# 4. PORTÕES DINÂMICOS, PEDESTAIS GIRATÓRIOS E PISTAS DE RUNAS 3D
# ==============================================================================
func _construir_portoes_dinamicos() -> void:
	# 1) GradeEspadas: barra passagem entre Sala das Estátuas e Antecâmara (lz = -18.0, lx = 17.0).
	_criar_grade("GradeEspadas", Vector3(17.0, 0.0, -18.0), 5.0, 4.0, 0.0, false)
	# 2) PortaoCofre: porta de pedra com o Brasão Anão 3x3 embutido (lz = -25.2, lx = 17.0).
	_criar_grade("PortaoCofre", Vector3(17.0, 0.0, -25.2), 5.0, 4.0, 0.0, true)
	# 3) GradeRunasOeste: atalho Ala Oeste -> Ala Central (lx = -6.0, lz = -22.0).
	_criar_grade("GradeRunasOeste", Vector3(-6.0, 0.0, -22.0), 4.4, 4.2, PI * 0.5, false)
	# 4) GradeAtalhoLeste: atalho Ala Leste -> Ala Central (lx = +6.0, lz = -22.0).
	_criar_grade("GradeAtalhoLeste", Vector3(6.0, 0.0, -22.0), 4.4, 4.2, PI * 0.5, false)


func _criar_grade(nome_no: String, pos: Vector3, largura: float, altura: float, giro_y: float, estilo_brasao: bool) -> void:
	var porta := StaticBody3D.new()
	porta.name = nome_no
	porta.position = pos
	porta.rotation.y = giro_y
	add_child(porta)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(largura, altura, 0.65)
	col.shape = box
	col.position = Vector3(0, altura * 0.5, 0)
	porta.add_child(col)

	var mat_ferro := StandardMaterial3D.new()
	mat_ferro.albedo_color = Color("2b303a")
	mat_ferro.metallic = 0.72
	mat_ferro.roughness = 0.42
	var mat_ouro := StandardMaterial3D.new()
	mat_ouro.albedo_color = Color("c29448")
	mat_ouro.metallic = 0.65
	mat_ouro.roughness = 0.35

	if estilo_brasao:
		# Porta de pedra maciça + moldura de bronze + relevo real do Brasão Anão 3x3!
		var mat_pedra := StandardMaterial3D.new()
		mat_pedra.albedo_color = Color("434752")
		mat_pedra.roughness = 0.88
		_caixa_filho(porta, Vector3(0, altura * 0.5, 0), Vector3(largura, altura, 0.52), mat_pedra)
		_caixa_filho(porta, Vector3(0, 2.0, 0.28), Vector3(2.4, 2.4, 0.14), mat_ouro)
		var mat_tex := StandardMaterial3D.new()
		mat_tex.albedo_texture = TEX_BRASAO
		mat_tex.roughness = 0.5
		mat_tex.metallic = 0.35
		_caixa_filho(porta, Vector3(0, 2.0, 0.37), Vector3(2.05, 2.05, 0.05), mat_tex)
	else:
		# Grade medieval de barras verticais de ferro + travessas douradas.
		var n_barras := 7
		for i in n_barras:
			var bx: float = lerpf(-largura * 0.44, largura * 0.44, float(i) / float(n_barras - 1))
			_caixa_filho(porta, Vector3(bx, altura * 0.5, 0), Vector3(0.16, altura, 0.16), mat_ferro)
		for y_tr in [0.55, altura * 0.5, altura - 0.45]:
			_caixa_filho(porta, Vector3(0, y_tr, 0), Vector3(largura, 0.22, 0.24), mat_ouro if y_tr > 1.0 and y_tr < 3.0 else mat_ferro)


func _construir_pedestais_espadas() -> void:
	# Puzzle 1: 3 pedestais giratórios em 3D na Sala das Estátuas (lx = 12.5, 17.0, 21.5, lz = -12.0).
	var armas := [KAY_SWORD, KAY_AXE, KAY_HAMMER]
	var xs := [12.5, 17.0, 21.5]
	var mat_seta := StandardMaterial3D.new()
	mat_seta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_seta.albedo_color = Color("56e2ff")
	var mat_anel := StandardMaterial3D.new()
	mat_anel.albedo_color = Color("c29448")
	mat_anel.metallic = 0.65
	mat_anel.roughness = 0.35

	for i in 3:
		var base := Node3D.new()
		base.name = "PedestalEspada_%d" % i
		base.position = Vector3(xs[i], 0.0, -12.0)
		add_child(base)

		var ped: Node3D = INF_PEDESTAL.instantiate()
		ped.scale = Vector3.ONE * 0.38
		base.add_child(ped)

		var rotor := Node3D.new()
		rotor.name = "Rotor"
		rotor.position = Vector3(0, 0.72, 0)
		base.add_child(rotor)

		# Disco giratório de bronze + ponteiro luminoso ciano indicando claramente para onde aponta!
		_caixa_filho(rotor, Vector3(0, 0.05, 0), Vector3(1.15, 0.12, 1.15), mat_anel)
		_caixa_filho(rotor, Vector3(0, 0.14, -0.58), Vector3(0.24, 0.14, 0.72), mat_seta)
		_caixa_filho(rotor, Vector3(0, 0.18, -0.96), Vector3(0.36, 0.12, 0.24), mat_seta)

		# Arma 3D erguida e inclinada na direção do ponteiro (-Z local).
		var arma: Node3D = armas[i].instantiate()
		arma.scale = Vector3.ONE * 1.45
		arma.position = Vector3(0, 0.52, -0.15)
		arma.rotation = Vector3(-0.55, 0.0, 0.0)
		rotor.add_child(arma)


func _construir_pistas_runas_3d() -> void:
	# 3 pistas ambientais brilhantes em azul-ciano na Ala Oeste correspondendo às 3 runas corretas
	# do Painel Octogonal (índices 1: Espiral/Fogo, 3: Ampulheta, 6: Ondas — exatamente 3 símbolos!).
	var mat_placa := StandardMaterial3D.new()
	mat_placa.albedo_color = Color("232732")
	mat_placa.roughness = 0.9
	var mat_runa := StandardMaterial3D.new()
	mat_runa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_runa.albedo_color = Color("52e4ff")

	# Pista 1 (Símbolo "Arco de Chifres / Forja", índice 1): na parede Norte perto da entrada Oeste.
	_placa_runa(Vector3(-12.5, 2.35, -29.45), 0.0, 1, mat_placa, mat_runa)
	# Pista 2 (Símbolo "Ampulheta", índice 2): na parede Oeste no Patamar Superior de Andaimes!
	_placa_runa(Vector3(-27.45, 4.7, -23.5), PI * 0.5, 2, mat_placa, mat_runa)
	# Pista 3 (Símbolo "Três Ondas", índice 5): na divisória Leste ao sul do pedestal!
	_placa_runa(Vector3(-6.52, 2.35, -14.2), -PI * 0.5, 5, mat_placa, mat_runa)


func _placa_runa(pos: Vector3, giro_y: float, tipo: int, mat_placa: Material, mat_runa: Material) -> void:
	var no := Node3D.new()
	no.position = pos
	no.rotation.y = giro_y
	add_child(no)
	_caixa_filho(no, Vector3.ZERO, Vector3(1.5, 1.5, 0.12), mat_placa)
	match tipo:
		1: # Arco / T com chifres (combina com medalhão 1)
			_caixa_filho(no, Vector3(0, 0.36, 0.09), Vector3(0.95, 0.13, 0.06), mat_runa)
			_caixa_filho(no, Vector3(0, -0.05, 0.09), Vector3(0.14, 0.85, 0.06), mat_runa)
			_caixa_filho(no, Vector3(-0.36, -0.34, 0.09), Vector3(0.28, 0.13, 0.06), mat_runa)
			_caixa_filho(no, Vector3(0.36, -0.34, 0.09), Vector3(0.28, 0.13, 0.06), mat_runa)
		2: # Ampulheta (combina com medalhão 2)
			_caixa_filho(no, Vector3(0, 0.42, 0.09), Vector3(0.82, 0.12, 0.06), mat_runa)
			_caixa_filho(no, Vector3(0, -0.42, 0.09), Vector3(0.82, 0.12, 0.06), mat_runa)
			_caixa_filho(no, Vector3(0, 0, 0.09), Vector3(0.13, 1.05, 0.06), mat_runa, Vector3(0, 0, 0.65))
			_caixa_filho(no, Vector3(0, 0, 0.09), Vector3(0.13, 1.05, 0.06), mat_runa, Vector3(0, 0, -0.65))
		5: # Três ondas horizontais (combina com medalhão 5)
			for dy in [-0.32, 0.0, 0.32]:
				_caixa_filho(no, Vector3(0, dy, 0.09), Vector3(0.92, 0.12, 0.06), mat_runa)


func _cristal_ciano(modelo: PackedScene, pos: Vector3, escala: float, giro_y: float) -> void:
	var n: Node3D = modelo.instantiate()
	n.position = pos
	n.scale = Vector3.ONE * escala
	n.rotation.y = giro_y
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("46dcff")
	mat.emission_enabled = true
	mat.emission = Color("2fc4ff")
	mat.emission_energy_multiplier = 2.0
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mat
		m.visibility_range_end = 58.0
	add_child(n)


func _caixa_filho(pai: Node3D, pos: Vector3, tam: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	box.material = mat
	m.mesh = box
	m.position = pos
	m.rotation = rot
	pai.add_child(m)


func _ready() -> void:
	super()
	# Otimização: limita alcance de renderização dos adereços 3D do Subsolo a 55 m
	# (custo 0 de draw calls quando o jogador está fora das Minas!).
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 55.0
