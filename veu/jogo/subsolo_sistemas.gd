extends Node3D
## Sistemas interativos e combate em tempo real do Complexo Subterrâneo das Minas:
## - Gancho narrativo canônico (Retomada.md): Marca de Ferreiro de Dom + Trilhos dos 10 Mineradores
## - Mineração real (6 veios de Ferro/Ouro/Cristal Azul-Ciano com bônus da Picareta Anã)
## - 3 Puzzles táteis: Girar de Espadas (3D), Brasão Deslizante 3x3 com Peça Faltante, Painel Octogonal de 8 Runas
## - 4 Portões dinâmicos animados + Baú Real + Baú Épico + Baú Mímico em combate em tempo real
## - Patrulhas de Esqueletos (Minion, Rogue, Warrior, Mage) em combate em tempo real (Clique Esq / Q)

const ORIGEM := Vector3(90.0, 24.0, -380.0)
const PuzzlesUI := preload("res://jogo/puzzles_ui.gd")

const SKEL_MODELS := {
	"minion": preload("res://jogo/modelos/Skeleton_Minion.glb"),
	"rogue": preload("res://jogo/modelos/Skeleton_Rogue.glb"),
	"warrior": preload("res://jogo/modelos/Skeleton_Warrior.glb"),
	"mage": preload("res://jogo/modelos/Skeleton_Mage.glb"),
}
const MIMIC_MODEL := preload("res://mundo/assets/kaykit/chest_rare_mimic.glb")
const GEM_MODELS := [
	preload("res://mundo/assets/inferno/Gem_001.glb"),
	preload("res://mundo/assets/inferno/Gem_003.glb"),
	preload("res://mundo/assets/inferno/Gem_005.glb"),
]
const GOLD_MODEL := preload("res://mundo/assets/inferno/GoldPileSmall_001.glb")

# 6 Veios Mineráveis na Ala Oeste (posição em coordenadas globais)
const VEIOS_DEF := [
	{"id": "veio_ferro_1", "tipo": "ferro", "nome": "Veio de Ferro Bruto", "pos": Vector3(76.5, 24.0, -388.5)},
	{"id": "veio_ouro_1", "tipo": "ouro", "nome": "Veio de Ouro Anão", "pos": Vector3(65.5, 24.0, -390.5)},
	{"id": "veio_cristal_1", "tipo": "cristal", "nome": "Veio de Cristal Azul-Ciano", "pos": Vector3(78.5, 24.0, -407.5)},
	{"id": "veio_ferro_2", "tipo": "ferro", "nome": "Veio de Ferro Profundo", "pos": Vector3(64.5, 24.0, -396.5)},
	{"id": "veio_ouro_2", "tipo": "ouro", "nome": "Veio de Ouro no Andaime", "pos": Vector3(65.0, 26.6, -401.0)},
	{"id": "veio_cristal_2", "tipo": "cristal", "nome": "Cristal Rico do Andaime", "pos": Vector3(66.5, 26.6, -407.2)},
]

# 4 Esqueletos em tempo real (2 na Ala Oeste, 2 na Ala Leste) + 1 Baú Mímico no Cofre!
const INIMIGOS_DEF := [
	{"id": "sub_minion", "nome": "Esqueleto Mineiro", "tipo": "minion", "pos": Vector3(76.0, 24.0, -396.0), "pv": 22, "dano": 4, "vel": 2.4, "ouro": 4, "xp": 14, "raio_aggro": 7.5},
	{"id": "sub_rogue", "nome": "Esqueleto Batedor", "tipo": "rogue", "pos": Vector3(74.5, 24.0, -404.5), "pv": 24, "dano": 5, "vel": 2.9, "ouro": 5, "xp": 16, "raio_aggro": 7.5},
	{"id": "sub_warrior", "nome": "Guarda Esqueleto", "tipo": "warrior", "pos": Vector3(103.5, 24.0, -390.0), "pv": 30, "dano": 6, "vel": 2.35, "ouro": 7, "xp": 20, "raio_aggro": 8.0},
	{"id": "sub_mage", "nome": "Mago da Cripta", "tipo": "mage", "pos": Vector3(111.5, 24.0, -394.5), "pv": 26, "dano": 7, "vel": 2.0, "ouro": 9, "xp": 24, "raio_aggro": 8.5},
	{"id": "sub_mimic", "nome": "Baú Mímico do Cofre", "tipo": "mimic", "pos": Vector3(111.2, 24.0, -410.8), "pv": 44, "dano": 8, "vel": 2.65, "ouro": 18, "xp": 36, "raio_aggro": 0.0},
]

# Alvo do Puzzle 1 (Girar de Espadas): Oeste=3(←), Centro=0(↑), Leste=2(↓)
const ESPADAS_ALVO := [3, 0, 2]
const DIR_NOMES := ["Norte (↑ Cofre)", "Leste (→ Parede)", "Sul (↓ Entrada)", "Oeste (← Abismo)"]

var g
var puzzles_ui: CanvasLayer
var _subsolo: Node3D
var _veios_nos := {}
var _inimigos := {} # id -> dict de runtime
var _peca_brasao_no: Node3D
var _espadas_rot := [0, 2, 1]
var _recarga_atk := 0.0
var _recarga_giro := 0.0
var _combo := 0
var _tempo := 0.0


func configurar(campo) -> void:
	g = campo
	_subsolo = g.mundo.get_node_or_null("Cidade/Subsolo")
	puzzles_ui = PuzzlesUI.new()
	g.add_child(puzzles_ui)
	puzzles_ui.brasao_resolvido.connect(_ao_resolver_brasao)
	puzzles_ui.runas_resolvido.connect(_ao_resolver_runas)
	puzzles_ui.fechado.connect(func():
		if g.menu == "puzzle":
			g.menu = ""
	)
	_construir_veios()
	_construir_peca_brasao()
	_construir_inimigos()
	sincronizar()


func sincronizar() -> void:
	# Restaura estado dos 3 puzzles e 4 portões a partir de g.s.marcas!
	if g.s.marcas.get("puzzle_espadas", false):
		_espadas_rot = ESPADAS_ALVO.duplicate()
	else:
		_espadas_rot = [0, 2, 1]
	_aplicar_rotacao_espadas(true)
	_aplicar_portao("GradeEspadas", g.s.marcas.get("puzzle_espadas", false), true)
	_aplicar_portao("PortaoCofre", g.s.marcas.get("puzzle_brasao", false), true)
	_aplicar_portao("GradeRunasOeste", g.s.marcas.get("puzzle_runas", false), true)
	_aplicar_portao("GradeAtalhoLeste", g.s.marcas.get("atalho_leste", false), true)

	if _peca_brasao_no:
		_peca_brasao_no.visible = not g.s.marcas.get("peca_brasao", false)

	for def in VEIOS_DEF:
		var minerado: bool = g.s.marcas.get(def.id, false)
		var no: Node3D = _veios_nos.get(def.id)
		if no:
			no.scale = Vector3.ONE * (0.28 if minerado else 1.0)

	for id in _inimigos:
		var en: Dictionary = _inimigos[id]
		var morto: bool = g.s.marcas.get("morto_" + id, false)
		en.vivo = not morto
		en.pv = en.pv_max if en.vivo else 0
		en.ativo = false
		en.estado = "espera"
		en.no.position = en.origem
		en.no.visible = en.vivo
		en.aviso.hide()


func regenerar_veios() -> void:
	for def in VEIOS_DEF:
		g.s.marcas.erase(def.id)
		var no: Node3D = _veios_nos.get(def.id)
		if no:
			no.scale = Vector3.ONE


func _construir_veios() -> void:
	for i in VEIOS_DEF.size():
		var def: Dictionary = VEIOS_DEF[i]
		var no := Node3D.new()
		no.name = def.id
		no.position = def.pos
		add_child(no)
		var cena_modelo: PackedScene = GOLD_MODEL if def.tipo == "ouro" else GEM_MODELS[i % GEM_MODELS.size()]
		var m: Node3D = cena_modelo.instantiate()
		m.scale = Vector3.ONE * (0.92 if def.tipo == "ouro" else 3.2)
		no.add_child(m)
		if def.tipo == "cristal":
			var mat_c := StandardMaterial3D.new()
			mat_c.albedo_color = Color("46dcff")
			mat_c.emission_enabled = true
			mat_c.emission = Color("2fc4ff")
			mat_c.emission_energy_multiplier = 1.8
			for mesh_i: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
				mesh_i.material_override = mat_c
		elif def.tipo == "ferro":
			var mat_f := StandardMaterial3D.new()
			mat_f.albedo_color = Color("7b8596")
			mat_f.metallic = 0.72
			mat_f.roughness = 0.38
			for mesh_i: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
				mesh_i.material_override = mat_f
		_veios_nos[def.id] = no


func _construir_peca_brasao() -> void:
	_peca_brasao_no = Node3D.new()
	_peca_brasao_no.name = "PecaBrasaoFaltante"
	_peca_brasao_no.position = Vector3(115.4, 25.15, -387.4)
	add_child(_peca_brasao_no)
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.42, 0.42, 0.12)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("f2c66d")
	mat.metallic = 0.75
	mat.roughness = 0.25
	mat.emission_enabled = true
	mat.emission = Color("4ee2ff")
	mat.emission_energy_multiplier = 1.6
	box.material = mat
	m.mesh = box
	_peca_brasao_no.add_child(m)


func _construir_inimigos() -> void:
	for def in INIMIGOS_DEF:
		var no := Node3D.new()
		no.name = def.id
		no.position = def.pos
		add_child(no)
		var visual: Node3D
		var ap: AnimationPlayer = null
		if def.tipo == "mimic":
			visual = MIMIC_MODEL.instantiate()
			visual.scale = Vector3.ONE * 0.92
			no.add_child(visual)
		else:
			visual = SKEL_MODELS[def.tipo].instantiate()
			visual.scale = Vector3.ONE * 0.76
			no.add_child(visual)
			ap = AnimationPlayer.new()
			visual.add_child(ap)
			ap.add_animation_library("", g.clipes)
			ap.play("Idle_A")

		var aviso := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.55 if def.tipo == "mimic" else 1.25
		torus.outer_radius = 1.80 if def.tipo == "mimic" else 1.48
		torus.rings = 24
		torus.ring_segments = 6
		var mat_a := StandardMaterial3D.new()
		mat_a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat_a.albedo_color = Color("ff4433")
		torus.material = mat_a
		aviso.mesh = torus
		aviso.scale = Vector3(1.0, 0.22, 1.0)
		aviso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aviso.hide()
		add_child(aviso)

		_inimigos[def.id] = {
			"id": def.id,
			"nome": def.nome,
			"tipo": def.tipo,
			"origem": def.pos,
			"no": no,
			"visual": visual,
			"ap": ap,
			"aviso": aviso,
			"pv_max": def.pv,
			"pv": def.pv,
			"dano": def.dano,
			"vel": def.vel,
			"ouro": def.ouro,
			"xp": def.xp,
			"raio_aggro": def.raio_aggro,
			"vivo": true,
			"ativo": false,
			"estado": "espera",
			"timer": 0.0,
			"alvo": Vector3.ZERO,
		}


# ==============================================================================
# INTERAÇÕES DO SUBSOLO (retorna dicionário compatível com interacoes.gd / E)
# ==============================================================================
func interacao_proxima(p: Vector3) -> Dictionary:
	# Só consulta se o jogador estiver perto das Minas / Subsolo.
	if p.x < 56.0 or p.z > -372.0:
		return {}
	var melhor := {}
	var menor := 999.0

	# 1) Gancho canônico (Retomada.md) na entrada das Minas.
	var pontos_fixos := [
		{"id": "pista_marca_dom", "verbo": "Examinar", "titulo": "Marca de Ferreiro (Dom)", "pos": Vector3(86.4, 24.0, -378.8), "raio": 2.4},
		{"id": "pista_trilhos_astolfo", "verbo": "Investigar", "titulo": "Trilhos dos 10 Mineradores (Astolfo)", "pos": Vector3(93.6, 24.0, -378.8), "raio": 2.4},
		{"id": "diario_mineradores", "verbo": "Ler", "titulo": "Acampamento dos Mineradores", "pos": Vector3(65.0, 26.6, -405.5), "raio": 2.6},
		{"id": "puzzle_runas", "verbo": "Usar", "titulo": "Pedestal Octogonal de 8 Runas", "pos": Vector3(81.6, 24.0, -399.2), "raio": 2.5},
		{"id": "placa_espadas", "verbo": "Ler", "titulo": "Inscrição da Sala das Estátuas", "pos": Vector3(107.0, 24.0, -388.4), "raio": 2.4},
		{"id": "pedestal_espada_0", "verbo": "Girar", "titulo": "Pedestal do Guerreiro (Oeste)", "pos": Vector3(102.5, 24.0, -392.0), "raio": 2.3},
		{"id": "pedestal_espada_1", "verbo": "Girar", "titulo": "Pedestal do Guardião (Centro)", "pos": Vector3(107.0, 24.0, -392.0), "raio": 2.3},
		{"id": "pedestal_espada_2", "verbo": "Girar", "titulo": "Pedestal do Ferreiro (Leste)", "pos": Vector3(111.5, 24.0, -392.0), "raio": 2.3},
		{"id": "alavanca_leste", "verbo": "Puxar", "titulo": "Alavanca do Atalho Leste", "pos": Vector3(98.4, 24.0, -400.2), "raio": 2.4},
		{"id": "puzzle_brasao", "verbo": "Inspecionar", "titulo": "Portão do Cofre · Brasão 3×3", "pos": Vector3(107.0, 24.0, -404.2), "raio": 2.7},
		{"id": "bau_cofre_real", "verbo": "Abrir", "titulo": "Baú do Cofre dos Anões", "pos": Vector3(103.8, 24.0, -411.2), "raio": 2.5},
		{"id": "bau_epico_abismo", "verbo": "Abrir", "titulo": "Baú Épico do Abismo", "pos": Vector3(94.6, 24.0, -418.8), "raio": 2.6},
	]
	for pt in pontos_fixos:
		var d := p.distance_to(pt.pos)
		if d <= pt.raio and d < menor:
			menor = d
			melhor = pt

	# 2) Peça Faltante do Brasão (no altar da Sala das Estátuas).
	if not g.s.marcas.get("peca_brasao", false):
		var d_peca := p.distance_to(Vector3(115.4, 24.0, -387.4))
		if d_peca <= 2.5 and d_peca < menor:
			menor = d_peca
			melhor = {"id": "coletar_peca_brasao", "verbo": "Pegar", "titulo": "9ª Peça do Brasão Anão", "pos": Vector3(115.4, 24.0, -387.4)}

	# 3) Baú Mímico (enquanto ainda disfarçado no Cofre!).
	var mim: Dictionary = _inimigos["sub_mimic"]
	if mim.vivo and not mim.ativo:
		var d_mim := p.distance_to(mim.no.position)
		if d_mim <= 2.6 and d_mim < menor:
			menor = d_mim
			melhor = {"id": "abrir_mimico", "verbo": "Abrir", "titulo": "Baú Ornamentado do Cofre", "pos": mim.no.position}

	# 4) Veios Mineráveis (Ala Oeste).
	for def in VEIOS_DEF:
		if not g.s.marcas.get(def.id, false):
			var dv := p.distance_to(def.pos)
			if dv <= 2.5 and dv < menor:
				menor = dv
				melhor = {"id": "minerar:" + def.id, "verbo": "Minerar", "titulo": def.nome, "pos": def.pos}

	return melhor


func executar_interacao(id: String) -> bool:
	if id.begins_with("minerar:"):
		_minerar(id.substr(8))
		return true
	match id:
		"pista_marca_dom":
			g.s.marcas["pista_dom_vista"] = true
			g.menu = "dialogo"
			g.painel.mostrar_retrato("dom", "Dom", "Marca de Ferreiro na Entrada",
				"«Reconheço este cinzel! É a marca da oficina dos meus avós... Eles estavam entre os dez mineradores que entraram na Galeria Oeste há uma semana. Precisamos achar o acampamento deles lá em cima nos andaimes!»",
				[["Seguir a pista na Ala Oeste", Callable(g, "fechar_menu")]])
			return true
		"pista_trilhos_astolfo":
			g.s.marcas["pista_astolfo_vista"] = true
			g.menu = "dialogo"
			g.painel.mostrar_retrato("astolfo", "Astolfo", "Trilhos dos 10 Mineradores",
				"«Os trilhos centrais foram arrancados por algo colossal que subiu das fendas de lava — e o rei já sabia dessa criatura. A Ala Oeste leva aos veios raros, a Leste à Cripta selada e o Centro direto ao Abismo.»",
				[["Avançar pelas galerias", Callable(g, "fechar_menu")]])
			return true
		"diario_mineradores":
			g.menu = "dialogo"
			var extra := ""
			if not g.s.marcas.get("diario_lido", false):
				g.s.marcas["diario_lido"] = true
				g.s.itens["pocao"] = g.s.itens.get("pocao", 0) + 1
				g.ganhar_xp(15)
				extra = "\n\n(+1 Poção encontrada na mochila, +15 XP)"
			g.painel.mostrar_retrato("dom", "Diário dos Mineradores", "Patamar Alto · Galeria Oeste",
				"«Dia 4: Selamos o atalho do Abismo usando o Pedestal de 8 Runas. As três runas certas foram riscadas com poeira de cristal nas paredes da galeria (Norte, Andaime Alto e Leste) para ninguém esquecer. A criatura de pedra despertou no salão de lava!»" + extra,
				[["Fechar diário", Callable(g, "fechar_menu")]])
			return true
		"placa_espadas":
			g.menu = "dialogo"
			g.painel.mostrar_retrato("irmao", "Inscrição Anã", "Sala das Estátuas · Cripta",
				"«Três armas guardam a passagem ao Cofre Real:\n• O Guerreiro (Oeste) encara o Abismo (← Oeste)\n• O Guardião (Centro) vigia o Cofre (↑ Norte)\n• O Ferreiro (Leste) guarda a Entrada (↓ Sul)\nGire cada pedestal até o ponteiro azul alinhar.»",
				[["Entendido", Callable(g, "fechar_menu")]])
			return true
		"pedestal_espada_0":
			_girar_espada(0)
			return true
		"pedestal_espada_1":
			_girar_espada(1)
			return true
		"pedestal_espada_2":
			_girar_espada(2)
			return true
		"coletar_peca_brasao":
			g.s.marcas["peca_brasao"] = true
			g.s.itens["peca_brasao"] = 1
			if _peca_brasao_no:
				_peca_brasao_no.hide()
			g.ganhar_xp(12)
			g.logar("◆ Coletou a 9ª Peça do Brasão Anão (Engrenagem)! Leve-a ao Portão do Cofre. (+12 XP)")
			return true
		"alavanca_leste":
			if not g.s.marcas.get("atalho_leste", false):
				g.s.marcas["atalho_leste"] = true
				_aplicar_portao("GradeAtalhoLeste", true, false)
				g.logar("◆ Alavanca acionada! Atalho da Cripta para a Ponte do Abismo aberto!")
			else:
				g.logar("O atalho lateral da Cripta já está aberto.")
			return true
		"puzzle_brasao":
			g.menu = "puzzle"
			puzzles_ui.abrir_brasao(g.s.marcas.get("peca_brasao", false), g.s.marcas.get("puzzle_brasao", false))
			return true
		"puzzle_runas":
			g.menu = "puzzle"
			puzzles_ui.abrir_runas(g.s.marcas.get("puzzle_runas", false))
			return true
		"bau_cofre_real":
			if g.s.marcas.get("bau_cofre_aberto", false):
				g.logar("O Baú do Cofre Real já foi saqueado.")
			else:
				g.s.marcas["bau_cofre_aberto"] = true
				g.s.ouro += 25
				g.s.itens["pocao"] = g.s.itens.get("pocao", 0) + 2
				g.s.itens["reliquia"] = g.s.itens.get("reliquia", 0) + 1
				g.ganhar_xp(30)
				g.logar("◆ Baú do Cofre aberto! +25 moedas, +2 Poções, +1 Relíquia Anã e +30 XP!")
			return true
		"bau_epico_abismo":
			if g.golem and g.golem.vivo:
				g.logar("O Golem de Pedra guarda este Baú Épico! Derrote-o primeiro.")
			elif g.s.marcas.get("bau_abismo_aberto", false):
				g.logar("O Baú Épico do Abismo já foi aberto.")
			else:
				g.s.marcas["bau_abismo_aberto"] = true
				g.s.ouro += 30
				g.s.itens["pocao"] = g.s.itens.get("pocao", 0) + 2
				g.s.itens["cristal"] = g.s.itens.get("cristal", 0) + 1
				g.ganhar_xp(35)
				g.logar("◆ Baú Épico do Abismo aberto! +30 moedas, +2 Poções, +1 Cristal e +35 XP!")
			return true
		"abrir_mimico":
			var mim: Dictionary = _inimigos["sub_mimic"]
			if mim.vivo and not mim.ativo:
				mim.ativo = true
				mim.estado = "perseguir"
				_flash(mim.no.position + Vector3.UP * 0.9, Color("c454ff"), 5.5)
				g.logar("◆ EMBOSCADA! O baú era um BAÚ MÍMICO! Clique esquerdo para atacar · Q para girar!")
			return true
	return false


func _minerar(veio_id: String) -> void:
	for def in VEIOS_DEF:
		if def.id == veio_id:
			g.s.marcas[veio_id] = true
			var no: Node3D = _veios_nos.get(veio_id)
			if no:
				no.scale = Vector3.ONE * 0.28
			var tem_picareta: bool = g.equips_atual().picareta
			var mult := 2 if tem_picareta else 1
			_flash(def.pos + Vector3.UP * 0.7, Color("56e4ff") if def.tipo == "cristal" else Color("ffbe4f"), 4.5)
			match def.tipo:
				"ferro":
					g.s.itens["minerio_ferro"] = g.s.itens.get("minerio_ferro", 0) + mult
					g.ganhar_xp(8)
					g.logar("Minerou %s (+%d Minério de Ferro%s, +8 XP)" % [def.nome, mult, " · Bônus Picareta Anã!" if tem_picareta else ""])
				"ouro":
					var ganho := 7 * mult
					g.s.ouro += ganho
					g.ganhar_xp(10)
					g.logar("Minerou %s (+%d moedas%s, +10 XP)" % [def.nome, ganho, " · Bônus Picareta Anã!" if tem_picareta else ""])
				"cristal":
					g.s.itens["cristal"] = g.s.itens.get("cristal", 0) + mult
					g.ganhar_xp(14)
					g.logar("Minerou %s (+%d Cristal Azul-Ciano%s, +14 XP)" % [def.nome, mult, " · Bônus Picareta Anã!" if tem_picareta else ""])
					if g.s.itens.get("cristal", 0) >= 3 and g.s.get("missao_cidade", "inicio") != "concluida":
						g.s.missao_cidade = "minas"
						g.logar("Você já reuniu 3+ Cristais Azuis! Pode entregar ao Mestre Borin na Grande Forja.")
			return


func _girar_espada(idx: int) -> void:
	if g.s.marcas.get("puzzle_espadas", false):
		g.logar("As três armas já estão alinhadas e a grade da Antecâmara está aberta!")
		return
	_espadas_rot[idx] = (_espadas_rot[idx] + 1) % 4
	_aplicar_rotacao_espadas(false)
	var nomes := ["Guerreiro (Oeste)", "Guardião (Centro)", "Ferreiro (Leste)"]
	g.logar("%s girado → aponta para %s" % [nomes[idx], DIR_NOMES[_espadas_rot[idx]]])
	if _espadas_rot == ESPADAS_ALVO:
		g.s.marcas["puzzle_espadas"] = true
		_aplicar_portao("GradeEspadas", true, false)
		g.ganhar_xp(25)
		g.logar("◆ PUZZLE DAS ESPADAS RESOLVIDO! Engrenagens giram e a Grade da Antecâmara se ergue! (+25 XP)")


func _aplicar_rotacao_espadas(instantaneo: bool) -> void:
	if not _subsolo:
		return
	for i in 3:
		var ped := _subsolo.get_node_or_null("PedestalEspada_%d/Rotor" % i)
		if ped:
			# 0=Norte(0), 1=Leste(-PI/2), 2=Sul(PI), 3=Oeste(+PI/2)
			var alvo_y := -float(_espadas_rot[i]) * PI * 0.5
			if instantaneo:
				ped.rotation.y = alvo_y
			else:
				var tw := create_tween()
				tw.tween_property(ped, "rotation:y", alvo_y, 0.24)


func _ao_resolver_brasao() -> void:
	g.s.marcas["puzzle_brasao"] = true
	_aplicar_portao("PortaoCofre", true, false)
	g.ganhar_xp(30)
	g.logar("◆ PUZZLE DO BRASÃO 3×3 RESOLVIDO! O Portão do Cofre Dourado foi aberto! (+30 XP)")


func _ao_resolver_runas() -> void:
	g.s.marcas["puzzle_runas"] = true
	_aplicar_portao("GradeRunasOeste", true, false)
	g.ganhar_xp(25)
	g.logar("◆ PUZZLE DAS 8 RUNAS RESOLVIDO! O atalho da Galeria Oeste para o Abismo foi aberto! (+25 XP)")


func _aplicar_portao(nome_no: String, aberto: bool, instantaneo: bool) -> void:
	if not _subsolo:
		return
	var porta := _subsolo.get_node_or_null(nome_no)
	if not porta:
		return
	var col := porta.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if col:
		col.disabled = aberto
	var y_alvo := 4.3 if aberto else 0.0
	if instantaneo:
		porta.position.y = y_alvo
	else:
		var tw := create_tween()
		tw.tween_property(porta, "position:y", y_alvo, 0.65)


# ==============================================================================
# COMBATE EM TEMPO REAL NO SUBSOLO (ESQUELETOS + BAÚ MÍMICO)
# ==============================================================================
func tem_inimigo_ativo() -> bool:
	for id in _inimigos:
		var en: Dictionary = _inimigos[id]
		if en.vivo and en.ativo:
			return true
	return false


func passo(dt: float) -> void:
	_tempo += dt
	_recarga_atk = maxf(0.0, _recarga_atk - dt)
	_recarga_giro = maxf(0.0, _recarga_giro - dt)
	if _peca_brasao_no and _peca_brasao_no.visible:
		_peca_brasao_no.rotation.y += dt * 1.4
		_peca_brasao_no.position.y = 25.15 + 0.08 * sin(_tempo * 3.0)

	var p_lider: Vector3 = g.pos(g.s.lider)
	# Só atualiza IA quando o jogador está no Subsolo (z < -378).
	if p_lider.z > -378.0 or p_lider.x < 56.0:
		for id in _inimigos:
			var en: Dictionary = _inimigos[id]
			if en.ativo:
				en.ativo = false
				en.estado = "espera"
				en.aviso.hide()
		return

	for id in _inimigos:
		var en: Dictionary = _inimigos[id]
		if not en.vivo:
			continue
		if en.tipo == "mimic" and not en.ativo:
			# Leve tremor suspeito no Baú Mímico antes de despertar!
			en.visual.scale.y = 0.92 + 0.03 * sin(_tempo * 4.2)
			continue
		var pos_en: Vector3 = en.no.position
		var delta: Vector3 = (p_lider - pos_en).slide(Vector3.UP)
		var dist: float = delta.length()
		if not en.ativo and en.raio_aggro > 0.0 and dist <= en.raio_aggro and absf(p_lider.y - en.no.position.y) < 1.8:
			# Só ativa se estiver na mesma ala (não atravessa divisórias).
			if (en.origem.x < 84.0 and p_lider.x < 84.0) or (en.origem.x > 96.0 and p_lider.x > 96.0 and p_lider.z > -398.0):
				en.ativo = true
				en.estado = "perseguir"
				g.logar("◆ %s avançou! Clique esquerdo para atacar · Q para girar!" % en.nome)
		if not en.ativo or g.menu != "":
			continue
		if dist > 15.0:
			en.ativo = false
			en.estado = "espera"
			en.aviso.hide()
			continue

		if dist > 0.1:
			en.visual.rotation.y = lerp_angle(en.visual.rotation.y, atan2(delta.x, delta.z), minf(1.0, dt * 7.0))

		match en.estado:
			"espera", "perseguir":
				en.aviso.hide()
				if en.ap and en.ap.current_animation != "Walking_A":
					en.ap.play("Walking_A")
				var alcance_ataque := 2.4 if en.tipo != "mage" else 4.2
				if dist <= alcance_ataque:
					en.estado = "preparar"
					en.timer = 0.72
					en.alvo = p_lider if en.tipo == "mage" else en.no.position + delta.normalized() * minf(dist, 1.7)
					en.aviso.position = Vector3(en.alvo.x, en.no.position.y + 0.12, en.alvo.z)
					en.aviso.show()
					if en.ap:
						en.ap.play("Idle_A")
				else:
					var vel_en: float = en.vel
					var passo_v: Vector3 = delta.normalized() * vel_en * dt
					var prox: Vector3 = pos_en + passo_v
					# Mantém inimigo dentro da própria sala (nunca atravessa paredes).
					if en.tipo == "mimic":
						prox.x = clampf(prox.x, 97.5, 116.5)
						prox.z = clampf(prox.z, -412.5, -406.5)
					elif en.origem.x < 84.0:
						prox.x = clampf(prox.x, 73.0, 82.8)
						prox.z = clampf(prox.z, -408.5, -385.5)
					else:
						prox.x = clampf(prox.x, 97.5, 116.5)
						prox.z = clampf(prox.z, -396.8, -385.5)
					en.no.position = prox
					if en.tipo == "mimic":
						en.visual.position.y = absf(sin(_tempo * 10.0)) * 0.25
			"preparar":
				en.timer -= dt
				if en.timer <= 0.0:
					en.estado = "recarga"
					en.timer = 0.85
					en.aviso.hide()
					_golpe_inimigo(en)
			"recarga":
				en.timer -= dt
				if en.timer <= 0.0:
					en.estado = "perseguir"


func _golpe_inimigo(en: Dictionary) -> void:
	var p_lider: Vector3 = g.pos(g.s.lider)
	var raio_hit := 2.05 if en.tipo == "mimic" else 1.75
	_flash(en.alvo + Vector3.UP * 0.6, Color("c454ff") if en.tipo == "mimic" else Color("ff5c38"), 4.0)
	if p_lider.slide(Vector3.UP).distance_to(en.alvo.slide(Vector3.UP)) <= raio_hit:
		var def_b: int = g.equips_atual().def_extra + g.s.fichas[g.s.lider].bonus
		var dano := maxi(2, en.dano - def_b)
		var pf = g.s.fichas[g.s.lider]
		pf.pv = maxi(0, pf.pv - dano)
		g.logar("%s atingiu %s • -%d PV (%d restantes)" % [en.nome, g.nome(g.s.lider), dano, pf.pv])
		if pf.pv <= 0:
			pf.pv = ceili(g.pv_max(g.s.lider) * 0.5)
			g.posicionar(g.s.lider, Vector3(90.0, 24.1, -374.0))
			en.ativo = false
			en.aviso.hide()
			g.logar("Recuou para a Praça das Minas! Use uma comida/poção ou descanse antes de retornar.")


func _unhandled_input(e: InputEvent) -> void:
	if g.menu != "" or g.painel.registro.visible or puzzles_ui.ativo:
		return
	if not tem_inimigo_ativo():
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if _recarga_atk <= 0.0:
			_atacar_subsolo(false)
			get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_Q or e.physical_keycode == KEY_Q):
		if _recarga_giro <= 0.0:
			_atacar_subsolo(true)
			get_viewport().set_input_as_handled()


func _atacar_subsolo(giro: bool) -> void:
	var id_heroi: String = g.s.lider
	var p_lider: Vector3 = g.pos(id_heroi)
	_recarga_atk = 0.52 if giro else 0.38
	if giro:
		_recarga_giro = 2.1
	else:
		_combo = (_combo % 3) + 1
	var alcance: float = g.fichas[id_heroi].alcance + (2.0 if giro else 1.55)
	var arma_b: int = g.equips_atual().arma_bonus
	var base := (12 if giro else (7 if _combo < 3 else 10)) + arma_b
	var acertou := false
	for id in _inimigos:
		var en: Dictionary = _inimigos[id]
		if not en.vivo or not en.ativo:
			continue
		var pos_alvo: Vector3 = en.no.position
		var delta: Vector3 = (pos_alvo - p_lider).slide(Vector3.UP)
		if delta.length() <= alcance:
			acertou = true
			if delta.length_squared() > 0.01:
				g.modelos[id_heroi].rotation.y = atan2(delta.x, delta.z)
			en.pv = maxi(0, en.pv - base)
			if en.ap and en.pv > 0:
				en.ap.play("Hit_A")
			_flash(en.no.position + Vector3.UP * 1.1, Color("56d8ff") if giro else Color("ffae42"), 4.8)
			g.logar("%s → %s (%s) • %d dano (%d/%d PV)" % [g.nome(id_heroi), en.nome, "Giro" if giro else "Combo %d" % _combo, base, en.pv, en.pv_max])
			if en.pv <= 0:
				_derrotar_inimigo(en)
			if not giro:
				break
	if not acertou:
		g.logar("Aproxime-se mais do inimigo para acertar!")


func _derrotar_inimigo(en: Dictionary) -> void:
	en.vivo = false
	en.ativo = false
	en.aviso.hide()
	g.s.marcas["morto_" + en.id] = true
	g.s.ouro += en.ouro
	g.ganhar_xp(en.xp)
	if en.tipo == "mimic":
		g.s.itens["fragmento"] = g.s.itens.get("fragmento", 0) + 1
		g.s.itens["pocao"] = g.s.itens.get("pocao", 0) + 1
		g.logar("◆ BAÚ MÍMICO DERROTADO! +%d moedas, +1 Fragmento, +1 Poção e +%d XP!" % [en.ouro, en.xp])
	else:
		g.s.itens["osso"] = g.s.itens.get("osso", 0) + 1
		g.logar("◆ %s derrotado! +%d moedas, +1 Osso e +%d XP!" % [en.nome, en.ouro, en.xp])
	en.no.hide()


func _flash(pos: Vector3, cor: Color, energia: float) -> void:
	var luz := OmniLight3D.new()
	add_child(luz)
	luz.position = pos
	luz.light_color = cor
	luz.light_energy = energia
	luz.omni_range = 4.0
	luz.shadow_enabled = false
	var tw := create_tween()
	tw.tween_property(luz, "light_energy", 0.0, 0.25)
	tw.tween_callback(luz.queue_free)
