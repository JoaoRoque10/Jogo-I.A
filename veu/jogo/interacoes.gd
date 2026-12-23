extends RefCounted
## Rotina autônoma do Velho Anão (dentro e fora da cabana) e pontos interativos
## da cabana até o marco de 50% (MetadeDaTrilha).

const PORTA_FORA := Vector3(-9.5, 0.0, -1.95)
const PORTA_DENTRO := Vector3(-9.5, 0.0, -4.65)
const ROTINA := [
	{"pos": Vector3(-3.5, 0.0, -1.1), "olhar": Vector3(-3.4, 0.0, -2.64), "pausa": 7.5, "dentro": false},
	{"pos": Vector3(-11.0, 0.0, -7.5), "olhar": Vector3(-12.0, 0.0, -8.7), "pausa": 9.0, "dentro": true},
	{"pos": Vector3(-8.0, 0.0, -7.3), "olhar": Vector3(-6.9, 0.0, -8.1), "pausa": 8.0, "dentro": true},
	{"pos": Vector3(-9.6, 0.0, 1.75), "olhar": Vector3(-11.8, 0.0, 2.55), "pausa": 7.0, "dentro": false},
]

const PONTOS := [
	{
		"id": "cama_cabana",
		"titulo": "Cama do Ferreiro",
		"verbo": "Descansar",
		"pos": Vector3(-11.55, 0.55, -5.35),
		"raio": 2.4,
		"desc": "Um catre simples de madeira com cobertor grosso. O calor da lareira alcança o canto da cabana.",
		"acao": "descanso",
		"acao_label": "Descansar aqui (restaurar PV e Foco)",
	},
	{
		"id": "mesa_cabana",
		"titulo": "Anotações do Ferreiro",
		"verbo": "Ler",
		"pos": Vector3(-6.95, 0.85, -8.1),
		"raio": 2.4,
		"desc": "Mapas riscados a carvão marcam a trilha até a Cidade Anã escavada na montanha, onde a Grande Forja ocupa o coração da fortaleza e liga o bairro da família de Dom, a biblioteca, o comércio, as minas e o castelo.",
	},
	{
		"id": "bau_cabana",
		"titulo": "Baú da Cabana",
		"verbo": "Vasculhar",
		"pos": Vector3(-6.65, 0.45, -5.25),
		"raio": 2.3,
		"desc": "Um baú cintado de ferro com ferramentas sobressalentes e um pequeno saco de moedas separado para viajantes aliados.",
		"desc_usado": "O baú guarda apenas tenazes reservas, pregos e retalhos de couro.",
		"coleta": {"ouro": 3},
		"coleta_label": "Recolher moedas de viagem (+3 moedas)",
	},
	{
		"id": "lareira_cabana",
		"titulo": "Lareira da Cabana",
		"verbo": "Examinar",
		"pos": Vector3(-11.6, 0.75, -8.4),
		"raio": 2.4,
		"desc": "As brasas estalam devagar sob a chaminé de pedra. O cheiro de pinho seco afasta o ar frio que desce da montanha.",
	},
	{
		"id": "provisoes_patio",
		"titulo": "Mesa de Provisões",
		"verbo": "Examinar",
		"pos": Vector3(-11.8, 0.82, 2.55),
		"raio": 2.5,
		"desc": "Pão seco, queijo curado e um frasco de tônico preparado pelo velho anão para quem encara a subida.",
		"desc_usado": "Sobram apenas o prato de madeira, a caneca e migalhas na trouxa de linho.",
		"coleta": {"pocao": 1},
		"coleta_label": "Pegar tônico de viagem (+1 Poção)",
	},
	{
		"id": "forja_bigorna",
		"titulo": "Bigorna da Oficina",
		"verbo": "Inspecionar",
		"pos": Vector3(-3.43, 0.95, -2.64),
		"raio": 2.5,
		"desc": "Uma barra de ferro ainda brilha sob a tenaz. A forja trabalha em silêncio, pronta para fundir fragmentos trazidos do terreiro.",
		"acao": "abrir_forja",
		"acao_label": "Abrir serviços da forja",
	},
	{
		"id": "placas_entroncamento",
		"titulo": "Placas do Entroncamento",
		"verbo": "Ler",
		"pos": Vector3(0.0, 1.4, -17.8),
		"raio": 4.2,
		"desc": "Oeste: Castelo (portão fechado). Leste: Lago (trilha tomada por esqueletos e deslizamento). Norte: Montanha dos Anões — a subida segue pela clareira.",
	},
	{
		"id": "barreira_lago",
		"titulo": "Caminho do Lago",
		"verbo": "Examinar",
		"pos": Vector3(15.6, 0.6, -17.8),
		"raio": 3.0,
		"desc": "Um deslizamento derrubou um tronco entre as pedras e alagou a passagem. Entre as raízes úmidas brotam folhas medicinais aproveitáveis.",
		"desc_usado": "A passagem para o lago segue bloqueada por lama, tábuas afundadas e rochas.",
		"coleta": {"pocao": 1},
		"coleta_label": "Colher ervas e preparar tônico (+1 Poção)",
	},
	{
		"id": "marco_curva",
		"titulo": "Lampião e Placa da Curva",
		"verbo": "Ler",
		"pos": Vector3(-6.2, 4.4, -87.3),
		"raio": 3.6,
		"desc": "«Cidade Anã ↑ · Cabana ↓». O lampião de cantaria mantém a curva visível quando a névoa cinzenta baixa sobre o vale.",
	},
	{
		"id": "caixote_saqueado",
		"titulo": "Caixote Saqueado",
		"verbo": "Investigar",
		"pos": Vector3(-3.25, 6.2, -129.8),
		"raio": 2.9,
		"desc": "A tampa foi arrancada às pressas e duas flechas de pena escura estão cravadas na madeira — sinal claro de emboscada adiante na clareira. Sob as tábuas restou um fragmento metálico.",
		"desc_usado": "As flechas cravadas apontam para a clareira logo à frente. Os saqueadores levaram quase tudo.",
		"coleta": {"fragmento": 1},
		"coleta_label": "Recolher fragmento sob as tábuas (+1 Fragmento)",
	},
	{
		"id": "carroca_clareira",
		"titulo": "Carroça dos Anões",
		"verbo": "Examinar",
		"pos": Vector3(4.75, 6.6, -138.2),
		"raio": 3.2,
		"desc": "A carroça leva o losango de bronze da Cidade Anã. Uma roda foi arrancada do eixo e a lanterna rolou pelo chão. Entre os sacos rasgados brilham moedas esquecidas.",
		"desc_usado": "Carroça de suprimentos interceptada na clareira. A carga pesada ainda aguarda resgate.",
		"coleta": {"ouro": 4},
		"coleta_label": "Recolher moedas caídas (+4 moedas)",
	},
	{
		"id": "posto_plato",
		"titulo": "Posto de Vigia no Platô",
		"verbo": "Vasculhar",
		"pos": Vector3(-13.4, 8.9, -152.2),
		"raio": 2.8,
		"desc": "Do alto deste platô os ladinos vigiavam toda a clareira. Junto à manta enrolada e às flechas há um frasco sobressalente.",
		"desc_usado": "Restam apenas a fogueira fria, uma manta gasta e flechas espalhadas no platô.",
		"coleta": {"pocao": 1},
		"coleta_label": "Pegar frasco abandonado (+1 Poção)",
	},
	{
		"id": "marco_partido",
		"titulo": "Marco Anão Partido",
		"verbo": "Ler inscrição",
		"pos": Vector3(3.5, 7.2, -167.8),
		"raio": 2.8,
		"desc": "No bloco partido lê-se o selo antigo: «Além da clareira, só a pedra guarda o passo». A arquitetura anã começa a dominar a encosta.",
	},
	{
		"id": "guardiao_pedra",
		"titulo": "Guardião e Braseiro",
		"verbo": "Examinar",
		"pos": Vector3(-0.65, 8.2, -172.9),
		"raio": 3.4,
		"desc": "A estátua de pedra e o braseiro aceso marcam exatamente metade da subida entre a cabana e o portão da Cidade Anã.",
	},
	{
		"id": "tp_para_acampamento",
		"titulo": "Marco de Viagem · Montanha",
		"verbo": "Viajar",
		"pos": Vector3(-5.5, 0.4, 2.2),
		"raio": 2.4,
		"desc": "Um marco de pedra esculpido liga rapidamente o pátio da cabana ao Acampamento dos Viajantes antes da ponte da Montanha dos Anões.",
		"acao": "tp_acampamento",
		"acao_label": "Viajar ao Acampamento (antes da ponte)",
	},
	{
		"id": "acampamento_fogueira",
		"titulo": "Acampamento da Montanha",
		"verbo": "Acampar",
		"pos": Vector3(-9.6, 28.4, -288.1),
		"raio": 3.4,
		"desc": "Base avançada antes da ponte da Cidade dos Anões. Aqui você pode descansar, salvar o progresso, organizar seu baú de itens ou retornar rapidamente à Cabana.",
		"acao": "menu_acampamento",
		"acao_label": "Abrir opções do Acampamento (Salvar / Baú / TP)",
	},
	{
		"id": "acampamento_bau",
		"titulo": "Baú do Acampamento",
		"verbo": "Armazenar",
		"pos": Vector3(-7.6, 28.4, -290.7),
		"raio": 2.6,
		"desc": "Um baú grande cintado de ferro para guardar provisões, comidas, poções e minérios em segurança entre suas viagens.",
		"acao": "abrir_bau",
		"acao_label": "Abrir Baú de Armazenamento",
	},
	{
		"id": "acampamento_tp",
		"titulo": "Marco Rúnico · Viagem Rápida",
		"verbo": "Viajar",
		"pos": Vector3(-6.4, 28.8, -287.1),
		"raio": 2.6,
		"desc": "O cristal azul-ciano no pedestal conecta o acampamento diretamente à Cabana do Velho Anão no vale.",
		"acao": "tp_cabana",
		"acao_label": "Teleportar para a Cabana do Velho Anão",
	},
	{
		"id": "portao_montanha",
		"titulo": "Portão da Montanha",
		"verbo": "Examinar",
		"pos": Vector3(0.0, 29.5, -325.0),
		"raio": 4.2,
		"desc": "O arco duplo escavado direto no paredão rochoso guarda a entrada da Cidade dos Anões. Acima das torres embutidas na serra, apenas as chaminés e a coroa do castelo rompem a pedra.",
	},
	{
		"id": "grande_forja_central",
		"titulo": "Grande Forja Central",
		"verbo": "Inspecionar",
		"pos": Vector3(0.0, 33.2, -363.5),
		"raio": 4.5,
		"desc": "O coração pulsante da cidade sob a montanha. Canais de metal incandescente alimentam as bigornas e guiam os caminhos para o Castelo ao norte, a Casa de Dom a oeste, a Biblioteca a noroeste e o Comércio/Minas a leste.",
		"acao": "abrir_forja",
		"acao_label": "Usar a Grande Forja (crédito e melhorias)",
	},
	{
		"id": "casa_dom_mesa",
		"titulo": "Lar da Família de Dom",
		"verbo": "Examinar",
		"pos": Vector3(-34.8, 32.8, -370.2),
		"raio": 3.4,
		"desc": "Dentro do bairro residencial oeste, a casa de pedra e carvalho da família de Dom mantém a lareira acesa e a mesa posta sob o abrigo da montanha.",
		"acao": "descanso",
		"acao_label": "Descansar na casa de Dom (restaurar PV e Foco)",
	},
	{
		"id": "biblioteca_ana",
		"titulo": "Púlpito da Biblioteca",
		"verbo": "Ler crônicas",
		"pos": Vector3(-15.0, 33.0, -395.0),
		"raio": 3.0,
		"desc": "Registros antigos descrevem como os primeiros mestres escavaram o salão da Grande Forja no ventre da serra e ergueram o castelo real no topo da caverna.",
	},
	{
		"id": "portao_castelo_real",
		"titulo": "Portão do Castelo Real",
		"verbo": "Examinar",
		"pos": Vector3(0.0, 41.5, -410.2),
		"raio": 4.0,
		"desc": "As portas de carvalho e bronze do Salão Real permanecem trancadas. Suas torres mais altas emergem acima do pico e podem ser vistas lá da cabana no vale.",
	},
	{
		"id": "entrada_minas",
		"titulo": "Mina Central · Caverna do Golem",
		"verbo": "Examinar entrada",
		"pos": Vector3(90.0, 25.0, -376.5),
		"raio": 3.8,
		"desc": "Entrada principal das dungeons subterrâneas. Ecoam passos pesados lá no fundo — território dos Golens de Pedra e dos veios mais ricos. (Acesso às cavernas na próxima fase de dungeons.)",
	},
	{
		"id": "dungeon_oeste",
		"titulo": "Galeria Oeste · Mineração",
		"verbo": "Examinar entrada",
		"pos": Vector3(82.0, 25.0, -376.5),
		"raio": 3.4,
		"desc": "Trilhos de extração de ferro e ouro. Com uma Picareta de Mineração Anã será possível minerar e farmar materiais nestas galerias.",
	},
	{
		"id": "dungeon_leste",
		"titulo": "Galeria Leste · Profundezas",
		"verbo": "Examinar entrada",
		"pos": Vector3(98.0, 25.0, -376.5),
		"raio": 3.4,
		"desc": "Passagem profunda marcada por cristais azul-ciano. Levará às missões de exploração e combate nas dungeons inferiores da montanha.",
	},
]

var g
var _etapa := 0
var _espera := 6.5
var _fila: Array[Vector3] = []
var _ativo: Dictionary = {}


func configurar(campo) -> void:
	g = campo
	_etapa = 0
	_espera = 6.5
	_fila.clear()


func passo_velho(dt: float) -> void:
	if not g.corpos.has("velho") or not g.corpos.velho.visible:
		return
	var p_velho: Vector3 = g.pos("velho")
	var p_lider: Vector3 = g.pos(g.s.lider)
	# Economiza CPU quando o jogador já subiu a trilha para longe da cabana.
	if p_lider.distance_squared_to(Vector3(-7.0, 0.0, -3.5)) > 784.0:
		return
	var perto_jogador := p_velho.distance_to(p_lider) <= 3.7
	if g.modo != "campo" or g.menu != "" or g.s.dentro or perto_jogador:
		g.andar("velho", Vector3.ZERO, dt)
		if perto_jogador:
			var olhar := (p_lider - p_velho).slide(Vector3.UP)
			if olhar.length_squared() > 0.01:
				g.modelos.velho.rotation.y = lerp_angle(g.modelos.velho.rotation.y, atan2(olhar.x, olhar.z), minf(1.0, dt * 8.0))
		return

	if not _fila.is_empty():
		var alvo: Vector3 = _fila[0]
		var delta := (alvo - p_velho).slide(Vector3.UP)
		if delta.length() <= 0.35:
			_fila.pop_front()
			if _fila.is_empty():
				_espera = ROTINA[_etapa].pausa
		else:
			g.andar("velho", delta.normalized() * 1.95, dt)
		return

	# Parado no ponto atual da rotina, virado para o foco da tarefa.
	g.andar("velho", Vector3.ZERO, dt)
	var foco: Vector3 = (ROTINA[_etapa].olhar - p_velho).slide(Vector3.UP)
	if foco.length_squared() > 0.01:
		g.modelos.velho.rotation.y = lerp_angle(g.modelos.velho.rotation.y, atan2(foco.x, foco.z), minf(1.0, dt * 5.0))
	_espera -= dt
	if _espera <= 0.0:
		_etapa = (_etapa + 1) % ROTINA.size()
		_montar_rota(p_velho, ROTINA[_etapa].pos)


func _montar_rota(origem: Vector3, destino: Vector3) -> void:
	_fila.clear()
	var orig_dentro := origem.z < -3.3 and origem.x > -13.6 and origem.x < -5.4
	var dest_dentro := destino.z < -3.3 and destino.x > -13.6 and destino.x < -5.4
	if orig_dentro and not dest_dentro:
		_fila.append(PORTA_DENTRO)
		_fila.append(PORTA_FORA)
	elif not orig_dentro and dest_dentro:
		_fila.append(PORTA_FORA)
		_fila.append(PORTA_DENTRO)
	_fila.append(destino)


func mais_proximo() -> Dictionary:
	if g.modo != "campo" or g.s.dentro:
		return {}
	var p: Vector3 = g.pos(g.s.lider)
	var melhor: Dictionary = {}
	var menor := INF
	for item in PONTOS:
		var d: float = p.distance_to(item.pos)
		if d <= item.raio and d < menor:
			menor = d
			melhor = item
	return melhor


func tentar_interagir() -> bool:
	var ponto := mais_proximo()
	if ponto.is_empty():
		return false
	_ativo = ponto
	g.menu = "ponto"
	return true


func ja_coletado(id: String) -> bool:
	return g.s.marcas.get("int_" + id, false)


func opcoes_ponto() -> Array:
	if _ativo.is_empty():
		return ["Exploração", "", [["Fechar", "sair"]]]
	var id: String = _ativo.id
	var coletado := ja_coletado(id)
	var desc: String = _ativo.get("desc_usado", _ativo.desc) if coletado else _ativo.desc
	var ops := []
	if _ativo.has("coleta") and not coletado:
		ops.append([_ativo.coleta_label, "int_coletar/" + id])
	if _ativo.has("acao"):
		ops.append([_ativo.acao_label, "int_acao/" + _ativo.acao])
	ops.append(["Fechar", "sair"])
	return [_ativo.titulo, desc, ops]


func executar(k: String) -> bool:
	if k.begins_with("int_coletar/"):
		var id := k.get_slice("/", 1)
		if _ativo.get("id", "") == id and _ativo.has("coleta") and not ja_coletado(id):
			g.s.marcas["int_" + id] = true
			var premio: Dictionary = _ativo.coleta
			var partes := []
			if premio.has("ouro"):
				g.s.ouro += int(premio.ouro)
				partes.append("+%d moedas" % int(premio.ouro))
			if premio.has("pocao"):
				g.s.itens.pocao += int(premio.pocao)
				partes.append("+%d poção" % int(premio.pocao))
			if premio.has("fragmento"):
				g.s.itens.fragmento += int(premio.fragmento)
				partes.append("+%d fragmento" % int(premio.fragmento))
			g.logar("%s • %s" % [_ativo.titulo, ", ".join(partes)])
		return true
	if k.begins_with("int_acao/"):
		var acao := k.get_slice("/", 1)
		if acao == "descanso":
			for id in g.s.grupo:
				g.restaurar(id)
			g.logar("Grupo descansado • PV e Foco restaurados.")
		elif acao == "abrir_forja":
			g.menu = "forja"
		elif acao == "menu_acampamento":
			g.menu = "acampamento"
		elif acao == "abrir_bau":
			g.menu = "bau_acampamento"
		elif acao == "tp_cabana":
			g.reagrupar(Vector3(-4.5, 0.0, 2.0))
			g.logar("Viagem rápida • Chegou à Cabana do Velho Anão.")
		elif acao == "tp_acampamento":
			g.reagrupar(Vector3(-8.2, 28.05, -286.5))
			g.logar("Viagem rápida • Chegou ao Acampamento antes da ponte.")
		return true
	return false
