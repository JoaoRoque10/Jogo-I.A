extends SceneTree
## Suíte completa de regressão do Complexo Subterrâneo (Minas, Cavernas e Dungeons):
## Valida narrativa canônica (Retomada), mineração, 3 puzzles (Espadas 3D, Brasão 3x3 + Peça,
## 8 Runas), abertura física dos 4 portões, Baú Mímico, Golem 3D em 2 fases, lojas e Save/Load.

const CENA := preload("res://jogo/campo.tscn")
var erros := 0
var checks := 0


func _initialize() -> void:
	_executar.call_deferred()


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("OK  ", msg)
	else:
		erros += 1
		push_error("FALHA: " + msg)


func _caminhar(g, destino: Vector3, nome: String) -> void:
	var corpo: CharacterBody3D = g.corpos[g.HER]
	for _i in 360:
		var delta := (destino - corpo.position).slide(Vector3.UP)
		if delta.length() < 0.45:
			break
		g.andar(g.HER, delta.normalized() * 6.0, 1.0 / 60.0)
		await physics_frame
	_ok(corpo.is_on_floor() and corpo.position.distance_to(destino) < 0.75, nome + " (pos=%s)" % str(corpo.position))


func _executar() -> void:
	var cena := CENA.instantiate()
	root.add_child(cena)
	var g = cena.get_node("Gameplay")
	g.arquivo = "user://veu_subsolo_teste.save"
	for _i in 25:
		await physics_frame
	_ok(g.pronto and g.subsolo != null and g.golem != null, "Inicialização Gameplay + Subsolo + Golem 3D")

	# 1) Gancho canônico (Retomada.md) na entrada das Minas.
	_ok(g.subsolo.executar_interacao("pista_marca_dom"), "Interação Marca de Ferreiro (Dom)")
	g.fechar_menu()
	_ok(g.subsolo.executar_interacao("pista_trilhos_astolfo"), "Interação Trilhos dos 10 Mineradores (Astolfo)")
	g.fechar_menu()
	_ok(g.s.marcas.get("pista_dom_vista", false) and g.s.marcas.get("pista_astolfo_vista", false), "Marcas narrativas de Retomada registradas")

	# 2) Mineração sem e com Picareta Anã + regeneração ao descansar.
	var ouro_antes: int = g.s.ouro
	_ok(g.subsolo.executar_interacao("minerar:veio_ferro_1"), "Minerar Ferro (sem picareta)")
	_ok(g.s.itens.get("minerio_ferro", 0) == 1, "Rendimento base de Ferro = 1")
	g.equips_atual().picareta = true
	_ok(g.subsolo.executar_interacao("minerar:veio_ouro_1"), "Minerar Ouro (com Picareta Anã)")
	_ok(g.s.ouro == ouro_antes + 14, "Bônus 2x da Picareta Anã no Ouro (+14 moedas)")
	_ok(g.subsolo.executar_interacao("minerar:veio_cristal_1"), "Minerar Cristal Azul-Ciano (2x)")
	_ok(g.s.itens.get("cristal", 0) == 2, "Cristais minerados com bônus = 2")
	g.restaurar(g.HER)
	_ok(not g.s.marcas.has("veio_ferro_1"), "Descanso regenera veios mineráveis")

	# 3) Puzzle 3: Painel Octogonal de 8 Runas (erro não abre; {1,2,5} abre GradeRunasOeste + passagem física).
	g.subsolo.executar_interacao("puzzle_runas")
	var ui = g.subsolo.puzzles_ui
	ui._clicar_runa(0)
	ui._clicar_runa(3)
	ui._clicar_runa(7)
	_ok(not g.s.marcas.get("puzzle_runas", false), "Runas erradas não abrem a grade")
	ui._runas_sel.clear()
	ui._clicar_runa(1)
	ui._clicar_runa(2)
	ui._clicar_runa(5)
	_ok(g.s.marcas.get("puzzle_runas", false), "Runas corretas {1,2,5} resolvem o Painel Octogonal")
	ui.fechar()
	for _i in 45:
		await physics_frame
	g.posicionar(g.HER, Vector3(81.5, 24.0, -402.0))
	await _caminhar(g, Vector3(88.0, 24.0, -402.0), "Passagem física pelo atalho destravado GradeRunasOeste")

	# 4) Puzzle 1: Girar de Espadas em 3D -> abre GradeEspadas + passagem física para Antecâmara.
	# Iniciais [0,2,1] -> Alvo [3,0,2]: 3 cliques no 0, 2 cliques no 1, 1 clique no 2.
	for _k in 3: g.subsolo.executar_interacao("pedestal_espada_0")
	for _k in 2: g.subsolo.executar_interacao("pedestal_espada_1")
	g.subsolo.executar_interacao("pedestal_espada_2")
	_ok(g.s.marcas.get("puzzle_espadas", false), "Puzzle Girar de Espadas resolvido ([3,0,2])")
	for _i in 45:
		await physics_frame
	g.posicionar(g.HER, Vector3(107.0, 24.0, -395.5))
	await _caminhar(g, Vector3(107.0, 24.0, -401.5), "Passagem física pela GradeEspadas aberta")

	# 5) Alavanca do Atalho Leste -> abre GradeAtalhoLeste + passagem física para Ponte do Abismo.
	g.subsolo.executar_interacao("alavanca_leste")
	_ok(g.s.marcas.get("atalho_leste", false), "Alavanca do Atalho Leste acionada")
	for _i in 45:
		await physics_frame
	g.posicionar(g.HER, Vector3(98.5, 24.0, -402.0))
	await _caminhar(g, Vector3(92.0, 24.0, -402.0), "Passagem física pela GradeAtalhoLeste aberta")

	# 6) Puzzle 2: Brasão Deslizante 3x3 com Peça Faltante.
	g.subsolo.executar_interacao("puzzle_brasao")
	ui._clicar_placa(8) # Move peça 5 para cima (índice 5), deixando vazio em 8 -> alinhado [0..8]!
	_ok(ui._grade_alinhada() and not g.s.marcas.get("puzzle_brasao", false), "Brasão alinhado SEM 9ª peça aguarda a peça faltante")
	ui.fechar()
	g.subsolo.executar_interacao("coletar_peca_brasao")
	_ok(g.s.marcas.get("peca_brasao", false) and g.s.itens.get("peca_brasao", 0) == 1, "9ª Peça do Brasão coletada no altar")
	g.subsolo.executar_interacao("puzzle_brasao")
	ui._clicar_placa(8)
	_ok(g.s.marcas.get("puzzle_brasao", false), "Brasão 3x3 + 9ª Peça destravam PortaoCofre")
	ui.fechar()
	for _i in 45:
		await physics_frame
	g.posicionar(g.HER, Vector3(107.0, 24.0, -402.5))
	await _caminhar(g, Vector3(107.0, 24.0, -409.5), "Passagem física pelo PortaoCofre aberto até o Cofre Dourado")

	# 7) Baú Real + Baú Mímico em tempo real.
	g.subsolo.executar_interacao("bau_cofre_real")
	_ok(g.s.itens.get("reliquia", 0) == 1, "Baú Real do Cofre concede Relíquia Anã")
	g.subsolo.executar_interacao("abrir_mimico")
	_ok(g.subsolo._inimigos["sub_mimic"].ativo, "Baú Mímico desperta em combate em tempo real")
	g.posicionar(g.HER, Vector3(110.2, 24.0, -410.5))
	for _i in 12:
		g.subsolo._recarga_atk = 0.0
		g.subsolo._atacar_subsolo(true)
		if not g.subsolo._inimigos["sub_mimic"].vivo:
			break
	_ok(not g.subsolo._inimigos["sub_mimic"].vivo and g.s.marcas.get("morto_sub_mimic", false), "Baú Mímico derrotado em combate em tempo real")

	# 8) Golem de Pedra 3D em 2 Fases na Arena do Abismo + 3 Cristais + Baú Épico.
	g.posicionar(g.HER, Vector3(90.0, 24.0, -410.5))
	for _i in 6:
		await physics_frame
	_ok(g.golem.ativo and g.golem.fase == 1, "Golem de Pedra 3D desperta na Arena (Fase 1)")
	var entrou_fase_2 := false
	for _i in 20:
		g.golem._recarga_jogador = 0.0
		g.golem._atacar_golem(true)
		if g.golem.fase == 2:
			entrou_fase_2 = true
		if not g.golem.vivo:
			break
	_ok(entrou_fase_2 and not g.golem.vivo, "Golem de Pedra 3D entrou na Fase 2 (Fúria Cristalina) e foi derrotado")
	_ok(g.golem.coletar_cristal(0) and g.golem.coletar_cristal(1) and g.golem.coletar_cristal(2), "3 Cristais Primordiais coletados após derrotar o Golem")
	g.subsolo.executar_interacao("bau_epico_abismo")
	_ok(g.s.marcas.get("bau_abismo_aberto", false), "Baú Épico do Abismo aberto")

	# 9) Venda na Botica de Orin + Persistência Save/Load.
	var o_pre: int = g.s.ouro
	g.cidade_npcs.executar("cid_venda/minerio_ferro")
	g.cidade_npcs.executar("cid_venda/reliquia")
	_ok(g.s.ouro == o_pre + 24, "Venda de Minério de Ferro (+4) e Relíquia (+20) na Botica de Orin")
	g.menu = ""
	g.salvar()
	g.s.marcas.clear()
	g.subsolo.sincronizar()
	g.carregar()
	_ok(g.s.marcas.get("puzzle_espadas", false) and g.s.marcas.get("puzzle_brasao", false) and g.s.marcas.get("puzzle_runas", false) and g.s.marcas.get("golem_derrotado", false) and g.s.marcas.get("morto_sub_mimic", false), "Save/Load preserva todos os puzzles, portões, Mímico e Golem")
	if FileAccess.file_exists(g.arquivo):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(g.arquivo))

	print("Subsolo | Verificações: %d | Falhas: %d" % [checks, erros])
	quit(1 if erros else 0)
