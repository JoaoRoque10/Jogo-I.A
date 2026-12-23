extends CanvasLayer
## HUD e tela unificada de Personagem + Inventário inspirados em Baldur's Gate 3.
## Otimizada com dirty-checking leve para evitar reconstruções por quadro.

const Tema := preload("res://jogo/bg3_tema.gd")
const OURO := Tema.OURO
const OURO_SUAVE := Tema.OURO_SUAVE
const MARFIM := Tema.MARFIM
const VERDE := Tema.VERDE
const VERMELHO := Tema.VERMELHO

const ATRIBUTOS_EXTRA := {
	"astolfo": {"titulo": "Cavaleiro das Cinzas", "con": 14, "int": 12, "sab": 10, "car": 14, "armadura": "Cota de Placas", "selo": "Selo da Cabana"},
	"dom": {"titulo": "Ferreiro Anão", "con": 16, "int": 11, "sab": 12, "car": 11, "armadura": "Peitoral da Montanha", "selo": "Losango de Bronze"},
	"irmao": {"titulo": "Vigia Anão", "con": 14, "int": 10, "sab": 13, "car": 10, "armadura": "Cota de Escamas", "selo": "Losango de Bronze"},
	"d": {"titulo": "Ladino Dissidente", "con": 12, "int": 12, "sab": 11, "car": 13, "armadura": "Couro Sombrio", "selo": "Adaga Marcada"},
}

var g
var hud: Control
var bar: Control
var status: Label
var registro: Panel
var popup: Control
var log_box: Panel
var logtxt: Label
var prompt_box: Panel
var prompt_txt: Label
var boss_box: Panel
var boss_fill: ColorRect
var boss_txt: Label
var dock: Panel
var dock_combate: Control
var dock_explorar: Control
var dock_pv_fill: ColorRect
var dock_pv_txt: Label
var dock_info_txt: Label
var placas := {}
var icones := {}
var fazenda: Label
var botoes_combate: Array[Button] = []
var botoes_explorar := {}

var _membros_chave := ""
var _anterior_menu := ""
var _ult_log := ""
var _ult_hud_chave := ""
var _cartoes := {}
var _inv_personagem := "astolfo"
var _inv_filtro := "todos"
var _inv_sel := "pocao"


func texto(p: Node, x: float, y: float, w: float, h: float, t: String, tam := 15, cor := MARFIM, alin := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var a := Label.new()
	a.text = t
	a.position = Vector2(x, y)
	a.size = Vector2(w, h)
	a.horizontal_alignment = alin
	a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	a.add_theme_font_size_override("font_size", tam)
	a.add_theme_color_override("font_color", cor)
	a.add_theme_color_override("font_outline_color", Color("0c0e12"))
	a.add_theme_constant_override("outline_size", 3)
	p.add_child(a)
	return a


func bloco(p: Node, x: float, y: float, w: float, h: float, bg := Tema.BG_ESCURO, borda := Tema.BRONZE, largura := 2) -> Panel:
	var a := Panel.new()
	a.add_theme_stylebox_override("panel", Tema.painel_bg3(bg, borda, largura, 6))
	a.position = Vector2(x, y)
	a.size = Vector2(w, h)
	p.add_child(a)
	return a


func botao(p: Node, x: float, y: float, w: float, h: float, t: String, acao: Callable, tam := 15, ic: Texture2D = null) -> Button:
	var a := Button.new()
	a.text = t
	a.focus_mode = Control.FOCUS_NONE
	a.add_theme_font_size_override("font_size", tam)
	a.add_theme_color_override("font_color", MARFIM)
	a.add_theme_color_override("font_hover_color", OURO)
	a.add_theme_stylebox_override("normal", Tema.estilo(Tema.BG_SLOT, Tema.BRONZE, 1, 5, 10, 4))
	a.add_theme_stylebox_override("hover", Tema.estilo(Tema.BG_SLOT_HOVER, OURO, 1, 5, 10, 4))
	a.add_theme_stylebox_override("pressed", Tema.estilo(Tema.BG_SLOT_SEL, OURO, 2, 5, 10, 4))
	if ic:
		a.icon = ic
		a.expand_icon = true
		a.add_theme_constant_override("h_separation", 8)
	a.position = Vector2(x, y)
	a.size = Vector2(w, h)
	a.pressed.connect(acao)
	p.add_child(a)
	return a


func montar(j) -> void:
	g = j
	for id in ["dom", "astolfo", "d", "irmao"]:
		icones[id] = load("res://jogo/" + id + ".png")
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.size = Vector2(1280, 720)
	add_child(hud)

	# Placas discretas sobre personagens no mundo 3D.
	for id in g.corpos:
		var a := texto(hud, 0, 0, 210, 26, "", 14, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
		placas[id] = a
	fazenda = texto(hud, 0, 0, 220, 26, "◆ TERREIRO / TREINO", 14, OURO, HORIZONTAL_ALIGNMENT_CENTER)

	# Coluna vertical de retratos do grupo (esquerda, estilo BG3).
	bar = Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(bar)

	# Barra superior central de objetivo / ordem de turnos.
	var topo := bloco(hud, 330, 12, 620, 56, Tema.BG_ESCURO, Tema.BRONZE, 2)
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status = texto(topo, 12, 4, 596, 48, "", 15, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)

	# Botões superiores direitos (Ficha/Mochila + Diário + Registro).
	botao(hud, 1072, 12, 194, 34, "I / C · Ficha & Bolsa", abrir.bind("bolsa"), 13, Tema.icone("bolsa"))
	botao(hud, 1072, 50, 194, 32, "J · Diário", abrir.bind("diario"), 13, Tema.icone("diario"))
	botao(hud, 1072, 86, 194, 30, "L · Registro", alternar, 13, Tema.icone("registro"))

	# Barra de Chefe (Golem de Pedra das Minas).
	boss_box = bloco(hud, 360, 74, 560, 44, Color("140d10f2"), VERMELHO, 2)
	boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bbg := ColorRect.new()
	bbg.color = Color("2d1014")
	bbg.position = Vector2(12, 22)
	bbg.size = Vector2(536, 14)
	bbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_box.add_child(bbg)
	boss_fill = ColorRect.new()
	boss_fill.color = Color("e04736")
	boss_fill.position = Vector2(12, 22)
	boss_fill.size = Vector2(536, 14)
	boss_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_box.add_child(boss_fill)
	boss_txt = texto(boss_box, 12, 2, 536, 20, "", 13, OURO, HORIZONTAL_ALIGNMENT_CENTER)
	boss_box.hide()

	# Log lateral inferior direito (compacto).
	log_box = bloco(hud, 932, 464, 334, 134, Color("0b0f14e2"), Tema.BRONZE_ESC, 1)
	logtxt = texto(log_box, 10, 6, 314, 122, "", 13, MARFIM)
	logtxt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	logtxt.clip_text = true
	logtxt.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM

	# Prompt contextual de interação acima do dock.
	prompt_box = bloco(hud, 460, 562, 360, 36, Color("141a22f2"), OURO, 1)
	prompt_txt = texto(prompt_box, 10, 2, 340, 32, "", 14, OURO, HORIZONTAL_ALIGNMENT_CENTER)
	prompt_box.hide()

	# Dock inferior central estilo Baldur's Gate 3.
	_montar_dock()

	# Janela de Registro completo (L).
	registro = bloco(self, 680, 116, 586, 492, Tema.BG_ESCURO, Tema.OURO_SUAVE, 2)
	var scroll := RichTextLabel.new()
	scroll.position = Vector2(16, 46)
	scroll.size = Vector2(554, 432)
	scroll.scroll_following = true
	scroll.add_theme_font_size_override("normal_font_size", 15)
	scroll.add_theme_color_override("default_color", MARFIM)
	registro.add_child(scroll)
	texto(registro, 16, 8, 480, 30, "REGISTRO DE AVENTURA   ·   L para fechar", 15, OURO)
	registro.hide()

	popup = Control.new()
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.size = Vector2(1280, 720)
	add_child(popup)


func _montar_dock() -> void:
	dock = bloco(hud, 190, 610, 900, 96, Tema.BG_ESCURO, Tema.BRONZE, 2)
	# Medalhão do líder à esquerda do dock.
	var med := bloco(dock, 10, 10, 212, 76, Tema.BG_CARTAO, Tema.OURO_SUAVE, 1)
	var pv_bg := ColorRect.new()
	pv_bg.color = Color("2b1214")
	pv_bg.position = Vector2(10, 10)
	pv_bg.size = Vector2(192, 24)
	med.add_child(pv_bg)
	dock_pv_fill = ColorRect.new()
	dock_pv_fill.color = Tema.SANGUE_VIVO
	dock_pv_fill.position = Vector2(10, 10)
	dock_pv_fill.size = Vector2(192, 24)
	med.add_child(dock_pv_fill)
	dock_pv_txt = texto(med, 10, 10, 192, 24, "", 13, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
	dock_info_txt = texto(med, 10, 40, 192, 28, "", 13, OURO, HORIZONTAL_ALIGNMENT_CENTER)

	# Slots de Combate (6 botões grandes estilo hotbar BG3).
	dock_combate = Control.new()
	dock_combate.position = Vector2(232, 10)
	dock_combate.size = Vector2(658, 76)
	dock.add_child(dock_combate)
	var c_defs := [
		["1  Atacar", "arma"],
		["2  Foco", "foco"],
		["3  Defender", "defesa"],
		["4  Poção", "pocao"],
		["5  Encerrar", "fim"],
		["T  Alvo", "alvo"],
	]
	for i in c_defs.size():
		var b := botao(dock_combate, i * 109, 6, 104, 64, c_defs[i][0], acao.bind(i), 13, Tema.icone(c_defs[i][1]))
		botoes_combate.append(b)

	# Slots de Exploração (barra limpa estilo BG3).
	dock_explorar = Control.new()
	dock_explorar.position = Vector2(232, 10)
	dock_explorar.size = Vector2(658, 76)
	dock.add_child(dock_explorar)
	var linha1 := [
		["e", "E · Interagir", "interagir", func(): if g.menu == "": g.interagir()],
		["bolsa", "I · Ficha/Bolsa", "ficha", abrir.bind("bolsa")],
		["pocao", "4 · Poção", "pocao", func(): if g.menu == "": g.usar_pocao(g.s.lider)],
		["espera", "G · Esperar", "selo", func(): if g.menu == "": g.comandos("espera")],
		["postura", "P · Postura", "defesa", func(): if g.menu == "": g.comandos("postura")],
	]
	for i in linha1.size():
		var item = linha1[i]
		botoes_explorar[item[0]] = botao(dock_explorar, i * 131, 2, 126, 38, item[1], item[3], 13, Tema.icone(item[2]))
	var linha2 := [
		["tab", "Tab · Trocar", func(): _trocar_lider()],
		["salvar", "F5 · Salvar", func(): if g.menu == "": g.salvar()],
		["carregar", "F9 · Carregar", func(): if g.menu == "": g.carregar()],
		["camera", "F · Câmera", func(): g.mundo._manual = false; g.mundo.azimute = 0.0],
		["debug", "F3 · Testes", abrir.bind("debug")],
	]
	for i in linha2.size():
		var item = linha2[i]
		botoes_explorar[item[0]] = botao(dock_explorar, i * 131, 44, 126, 28, item[1], item[2], 12)


func _trocar_lider() -> void:
	if g.menu != "":
		return
	var ids: Array = g.vivos(g.equipe()).filter(func(id): return g.modo != "luta" or id in g.amigos)
	if ids.size():
		g.selecionar(ids[(ids.find(g.troca if g.troca != "" else g.s.lider) + 1) % ids.size()])


func alternar() -> void:
	registro.visible = not registro.visible


func abrir(k: String) -> void:
	if g.menu == "":
		if k == "bolsa":
			_inv_personagem = g.s.lider
		g.menu = k


func acao(i: int) -> void:
	if g.menu != "" or g.turno != g.s.lider or g.concluido:
		return
	if i == 5:
		g.comandos("alvo")
	else:
		g.agir(["golpe", "poder", "defesa", "pocao", "fim"][i])


func limpar(p: Node) -> void:
	for c in p.get_children():
		p.remove_child(c)
		c.queue_free()


func escolher(id: String) -> void:
	if g.menu == "":
		g.selecionar(id)


func marcar(a: Label, p: Vector3) -> void:
	var cam: Camera3D = g.mundo.camera
	a.visible = not cam.is_position_behind(p) and cam.global_position.distance_to(p) < 33.0
	if a.visible:
		a.position = cam.unproject_position(p) - a.size * 0.5


func _reconstruir_retratos(time: Array) -> void:
	limpar(bar)
	_cartoes.clear()
	for i in time.size():
		var id: String = time[i]
		var card := bloco(bar, 14, 14 + i * 116, 118, 108, Tema.BG_ESCURO, Tema.BRONZE, 2)
		var pic := TextureRect.new()
		pic.texture = icones.get(id, Tema.icone("ficha"))
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.position = Vector2(18, 6)
		pic.size = Vector2(82, 54)
		card.add_child(pic)
		var nm := texto(card, 4, 59, 110, 18, g.nome(id), 12, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
		var pv_bg := ColorRect.new()
		pv_bg.color = Color("2a1114")
		pv_bg.position = Vector2(8, 78)
		pv_bg.size = Vector2(102, 13)
		card.add_child(pv_bg)
		var pv_fill := ColorRect.new()
		pv_fill.color = Tema.SANGUE_VIVO
		pv_fill.position = Vector2(8, 78)
		pv_fill.size = Vector2(102, 13)
		card.add_child(pv_fill)
		var pv_lbl := texto(card, 8, 76, 102, 16, "", 11, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
		var sub := texto(card, 6, 92, 106, 14, "", 10, Tema.FOCO, HORIZONTAL_ALIGNMENT_CENTER)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.position = Vector2.ZERO
		hit.size = card.size
		hit.pressed.connect(escolher.bind(id))
		card.add_child(hit)
		_cartoes[id] = {"card": card, "nm": nm, "pv_fill": pv_fill, "pv_lbl": pv_lbl, "sub": sub}


func atualizar() -> void:
	var s = g.s
	var combate: bool = g.modo == "luta"
	var time: Array = g.equipe()
	var m_chave := ",".join(time)
	if _membros_chave != m_chave:
		_membros_chave = m_chave
		_reconstruir_retratos(time)
		_ult_hud_chave = ""

	# Projeções 3D (placas leves) — só executa para visíveis.
	for id in placas:
		var a: Label = placas[id]
		if not g.corpos[id].visible or (not combate and id in ["f", "g"] and (s.dentro or g.pos(s.lider).distance_to(g.FARM) > 9.0)) or (not combate and id == s.lider):
			a.hide()
			continue
		marcar(a, g.pos(id) + Vector3.UP * 2.15)
		var hostil: bool = (id in g.inimigos) if combate else (id in ["f", "g", "l1", "l2", "d"] and id not in s.grupo)
		a.modulate = VERMELHO if hostil else VERDE
		var rotulo: String = ("◆ " if combate and id == g.alvo else "") + g.nome(id)
		if combate:
			rotulo += "  %d PV" % s.fichas[id].pv
		if a.text != rotulo:
			a.text = rotulo
	if s.zona and not combate and not s.dentro:
		marcar(fazenda, g.FARM + Vector3.UP * 3.3)
	else:
		fazenda.hide()

	# Prompt contextual de interação (Cristal, NPC da cidade, Velho Anão ou objeto próximo).
	var prompt_str := ""
	if not combate and not s.dentro and g.menu == "":
		if g.golem and g.golem.cristal_proximo() >= 0:
			prompt_str = "◆  [E]  Coletar Cristal Azul das Minas (%d/3)" % s.itens.get("cristal", 0)
		elif g.dist(s.lider, "velho") <= 3.7:
			prompt_str = "◆  [E]  Falar com o Velho Anão (Forja)"
		elif g.cidade_npcs:
			var npc_p: Dictionary = g.cidade_npcs.mais_proximo()
			if not npc_p.is_empty():
				prompt_str = "◆  [E]  Falar com %s — %s" % [npc_p.nome, npc_p.cargo]
		if prompt_str == "" and g.interacoes:
			var prox: Dictionary = g.interacoes.mais_proximo()
			if not prox.is_empty():
				prompt_str = "◆  [E]  %s — %s" % [prox.verbo, prox.titulo]
	prompt_box.visible = prompt_str != ""
	if prompt_box.visible and prompt_txt.text != prompt_str:
		prompt_txt.text = prompt_str

	# Barra de Chefe do Golem de Pedra no Abismo das Minas.
	var boss_on: bool = g.golem != null and g.golem.ativo and g.golem.vivo and g.menu == ""
	boss_box.visible = boss_on
	if boss_on:
		boss_fill.size.x = 536.0 * clampf(float(g.golem.pv) / float(g.golem.PV_MAX), 0.0, 1.0)
		var ftxt := "  ·  FASE 2 (FÚRIA CRISTALINA)" if g.golem.fase == 2 else ""
		boss_txt.text = "◆ GOLEM DE PEDRA%s  ·  %d / %d PV   (Clique Esq · Q: Giro)" % [ftxt, g.golem.pv, g.golem.PV_MAX]

	# Dirty-check do restante da HUD (alta performance em PCs leves).
	var lider: String = s.lider
	var lf = s.fichas[lider]
	var hud_chave := "%s|%s|%s|%d|%d|%d|%d|%d|%d|%s|%s|%s|%d" % [
		g.modo, g.turno, lider, lf.pv, lf.foco, lf.postura, int(lf.espera),
		s.ouro, s.itens.pocao, g.alvo, g.troca, str(s.dentro), int(g.passos * 10.0) if combate else int(g.pos(lider).z * 0.5)
	]
	if hud_chave != _ult_hud_chave:
		_ult_hud_chave = hud_chave
		_atualizar_hud_detalhes(time, combate)

	# Histórico de log.
	var log_chave: String = str(g.historico.size()) + (str(g.historico[-1]) if not g.historico.is_empty() else "")
	if _ult_log != log_chave:
		_ult_log = log_chave
		logtxt.text = "\n".join(g.historico.slice(-5))
		registro.get_child(0).text = "\n\n".join(g.historico)
	log_box.visible = not s.dentro and g.menu == "" and (combate or g.historico.size() > 1)
	dock.visible = not s.dentro and g.menu == ""
	if s.dentro:
		g.arena.painel.queue_redraw()

	# Menus / Modais (Ficha BG3, Diário BG3, Baú do Acampamento, Diálogo com Retrato ou Popup padrão).
	if _anterior_menu != g.menu:
		_anterior_menu = g.menu
		limpar(popup)
		if g.menu != "":
			registro.hide()
			if g.menu == "bolsa":
				_montar_modal_bg3()
			elif g.menu == "diario":
				_montar_diario_bg3()
			elif g.menu == "bau_acampamento":
				_montar_bau_bg3()
			elif g.menu == "puzzle":
				pass # Renderizado por puzzles_ui.gd em sua própria CanvasLayer.
			elif g.menu == "dialogo" and not _dialogo_custom.is_empty():
				_montar_dialogo_retrato(_dialogo_custom)
			elif g.menu == "npc_cidade" and g.cidade_npcs:
				_montar_dialogo_retrato(g.cidade_npcs.dados_dialogo())
			elif g.menu == "forja":
				var op_f: Array = g.opcoes()
				_montar_dialogo_retrato({"titulo": "Velho Anão", "cargo": op_f[0], "retrato": "dom", "desc": op_f[1], "ops": op_f[2]})
			else:
				_montar_popup_padrao()


func _atualizar_hud_detalhes(time: Array, combate: bool) -> void:
	var s = g.s
	var lider: String = s.lider
	for id in time:
		if not _cartoes.has(id):
			continue
		var c: Dictionary = _cartoes[id]
		var f = s.fichas[id]
		var fmax: int = g.pv_max(id)
		var ativo: bool = (id == lider)
		c.card.add_theme_stylebox_override("panel", Tema.painel_bg3(Tema.BG_ESCURO if ativo else Color("0d1117cc"), OURO if ativo else Tema.BRONZE_ESC, 2 if ativo else 1, 6))
		c.nm.add_theme_color_override("font_color", OURO if ativo else MARFIM)
		c.pv_fill.size.x = 102.0 * clampf(float(f.pv) / float(maxi(1, fmax)), 0.0, 1.0)
		c.pv_lbl.text = "%d / %d" % [f.pv, fmax]
		var focos := ""
		for _k in f.foco:
			focos += "◆"
		var extra := " · Fica" if f.espera else ""
		c.sub.text = ("CA %d  %s%s" % [g.defesa(id), focos, extra]).strip_edges()

	# Medalhão do líder no dock.
	var lf = s.fichas[lider]
	var lmax: int = g.pv_max(lider)
	dock_pv_fill.size.x = 192.0 * clampf(float(lf.pv) / float(maxi(1, lmax)), 0.0, 1.0)
	dock_pv_txt.text = "%s  ·  %d / %d PV" % [g.nome(lider), lf.pv, lmax]
	dock_info_txt.text = "Foco %d  ·  %d Ouro  ·  %d Poç." % [lf.foco, s.ouro, s.itens.pocao]

	# Alterna hotbar de Combate vs Exploração.
	var sua_vez: bool = combate and g.turno == lider and not g.concluido
	dock_combate.visible = sua_vez
	dock_explorar.visible = not combate
	if sua_vez:
		botoes_combate[1].text = "2 Foco (%d)" % lf.foco
		botoes_combate[3].text = "4 Poção (%d)" % s.itens.pocao
	else:
		botoes_explorar["pocao"].text = "4 · Poção (%d)" % s.itens.pocao
		botoes_explorar["espera"].text = "G · Seguir" if lf.espera else "G · Esperar"
		botoes_explorar["postura"].text = "P · " + g.POSTOS[lf.postura]

	# Barra superior central.
	if combate:
		var seq := []
		for id in g.vivos(g.ordem):
			seq.append(("› " if id == g.turno else "") + g.nome(id))
		status.text = "  ·  ".join(seq) + "\n%s  /  %.1f m livres  /  Alvo: %s (%.1f m · alcance %.1f m)" % [g.nome(g.turno), g.passos, g.nome(g.alvo), g.dist(g.turno, g.alvo), g.fichas[g.turno].alcance]
	else:
		status.text = g.objetivo() + "\nNível %d  ·  %s  ·  %d moedas  ·  %d poções" % [s.nivel, ("XP %d/80" % s.xp) if s.nivel == 1 else "nível máximo", s.ouro, s.itens.pocao]


func _montar_popup_padrao() -> void:
	var back := ColorRect.new()
	back.color = Color("04060a80")
	back.size = Vector2(1280, 720)
	popup.add_child(back)
	var op: Array = g.opcoes()
	var h: float = 172.0 + op[2].size() * 48.0
	var box := bloco(popup, 344, (720.0 - h) * 0.5, 592, h, Tema.BG_ESCURO, OURO, 2)
	texto(box, 24, 14, 544, 34, op[0], 21, OURO)
	var sep := ColorRect.new()
	sep.color = Tema.BRONZE
	sep.position = Vector2(24, 50)
	sep.size = Vector2(544, 1)
	box.add_child(sep)
	var desc := texto(box, 24, 58, 544, 88, op[1], 15, MARFIM)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	for i in op[2].size():
		var par = op[2][i]
		botao(box, 24, 152 + 48 * i, 544, 42, par[0], responder.bind(par[1]), 15)


func _montar_modal_bg3() -> void:
	var s = g.s
	if _inv_personagem not in s.grupo:
		_inv_personagem = s.lider

	var back := ColorRect.new()
	back.color = Tema.BG_BACKDROP
	back.size = Vector2(1280, 720)
	popup.add_child(back)

	var win := bloco(popup, 74, 42, 1132, 636, Tema.BG_ESCURO, OURO, 2)
	texto(win, 22, 12, 430, 32, "PERSONAGEM & INVENTÁRIO", 20, OURO)

	# Abas dos membros do grupo no topo.
	for i in s.grupo.size():
		var id: String = s.grupo[i]
		var b := botao(win, 460 + i * 144, 10, 138, 34, g.nome(id), _selecionar_personagem_bg3.bind(id), 14, icones.get(id))
		if id == _inv_personagem:
			b.add_theme_stylebox_override("normal", Tema.estilo(Tema.BG_SLOT_SEL, OURO, 2, 5, 8, 4))
	botao(win, 1020, 10, 96, 34, "✕ Fechar", responder.bind("sair"), 14)

	var linha := ColorRect.new()
	linha.color = Tema.BRONZE
	linha.position = Vector2(18, 52)
	linha.size = Vector2(1096, 1)
	win.add_child(linha)

	# --- COLUNA ESQUERDA: FICHA + PAPERDOLL BG3 ---
	var col_esq := bloco(win, 18, 64, 412, 554, Tema.BG_PAINEL, Tema.BRONZE_ESC, 1)
	var f = g.fichas[_inv_personagem]
	var pf = s.fichas[_inv_personagem]
	var eq: Dictionary = g.equips_atual()
	var eh_heroi: bool = (_inv_personagem == g.HER)
	var ext: Dictionary = ATRIBUTOS_EXTRA.get(_inv_personagem, {"titulo": "Companheiro", "con": 12, "int": 10, "sab": 10, "car": 10, "armadura": "Gibão de Couro", "selo": "Selo do Viajante"})
	var foco_max: int = g.foco_max(_inv_personagem)
	var pmax_inv: int = g.pv_max(_inv_personagem)
	var arma_ativa: String = eq.arma_nome if (eh_heroi and eq.arma_nome != "") else f.arma
	var dano_bonus: int = f.ataque() + (eq.arma_bonus if eh_heroi else 0)
	var selo_ativo: String = "Amuleto Azul-Ciano (+1 Foco)" if (eh_heroi and eq.foco_extra > 0) else ext.selo

	# Retrato e identidade.
	var frame_ret := bloco(col_esq, 14, 14, 92, 92, Tema.BG_SLOT, OURO, 2)
	var ret := TextureRect.new()
	ret.texture = icones.get(_inv_personagem, Tema.icone("ficha"))
	ret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ret.position = Vector2(4, 4)
	ret.size = Vector2(84, 84)
	frame_ret.add_child(ret)

	texto(col_esq, 118, 12, 280, 28, g.nome(_inv_personagem), 20, OURO)
	texto(col_esq, 118, 38, 280, 20, "%s  ·  Nível %d" % [ext.titulo, s.nivel], 13, Tema.CINZA)
	var pv_bg := ColorRect.new()
	pv_bg.color = Color("2a1114")
	pv_bg.position = Vector2(118, 64)
	pv_bg.size = Vector2(274, 18)
	col_esq.add_child(pv_bg)
	var pv_fill := ColorRect.new()
	pv_fill.color = Tema.SANGUE_VIVO
	pv_fill.position = Vector2(118, 64)
	pv_fill.size = Vector2(274.0 * clampf(float(pf.pv) / float(maxi(1, pmax_inv)), 0.0, 1.0), 18)
	col_esq.add_child(pv_fill)
	texto(col_esq, 118, 62, 274, 20, "PV  %d / %d   ·   Foco %d/%d" % [pf.pv, pmax_inv, pf.foco, foco_max], 12, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
	var xp_txt := ("XP %d / 80" % s.xp) if s.nivel == 1 else "Nível Máximo"
	texto(col_esq, 118, 86, 274, 18, "%s   ·   Postura: %s" % [xp_txt, g.POSTOS[pf.postura]], 12, OURO_SUAVE)

	# 4 Slots de Equipamento (Paperdoll).
	texto(col_esq, 14, 116, 384, 22, "EQUIPAMENTO ATIVO", 12, OURO_SUAVE)
	var bonus_def_tot: int = pf.bonus + (eq.def_extra if eh_heroi else 0)
	var arm_nome: String = ext.armadura + (" (+%d)" % bonus_def_tot if bonus_def_tot > 0 else "")
	var equips := [
		["eq_arma", "Arma", arma_ativa, "arma"],
		["eq_armadura", "Armadura", arm_nome, "armadura"],
		["eq_selo", "Selo", selo_ativo, "selo"],
		["eq_pocao", "Cinto", "Poção ×%d" % s.itens.pocao, "pocao"],
	]
	for i in equips.size():
		var item_eq = equips[i]
		var sx: float = 14.0 + (i % 2) * 194.0
		var sy: float = 142.0 + floori(i / 2.0) * 64.0
		var sb := botao(col_esq, sx, sy, 188, 56, "%s\n%s" % [item_eq[1], item_eq[2]], _selecionar_item_bg3.bind(item_eq[0]), 12, Tema.icone(item_eq[3]))
		sb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if _inv_sel == item_eq[0]:
			sb.add_theme_stylebox_override("normal", Tema.estilo(Tema.BG_SLOT_SEL, OURO, 2, 5, 8, 4))

	# Estatísticas de Combate.
	texto(col_esq, 14, 278, 384, 22, "ESTATÍSTICAS DE COMBATE", 12, OURO_SUAVE)
	var st_box := bloco(col_esq, 14, 302, 384, 68, Tema.BG_SLOT, Tema.BRONZE_ESC, 1)
	var stats_row := [
		["DEFESA (CA)", str(g.defesa(_inv_personagem))],
		["ATAQUE", "%+d" % (f.ataque() + 2)],
		["DANO", "1d%d %+d" % [f.dado, dano_bonus]],
		["ALCANCE", "%.1f m" % f.alcance],
	]
	for i in stats_row.size():
		texto(st_box, 8 + i * 93, 8, 90, 20, stats_row[i][0], 10, Tema.CINZA, HORIZONTAL_ALIGNMENT_CENTER)
		texto(st_box, 8 + i * 93, 30, 90, 28, stats_row[i][1], 17, OURO, HORIZONTAL_ALIGNMENT_CENTER)

	# 6 Atributos RPG (caixas estilo BG3/D&D).
	texto(col_esq, 14, 382, 384, 22, "ATRIBUTOS", 12, OURO_SUAVE)
	var atrs := [
		["FOR", f.forca],
		["DES", f.destreza],
		["CON", ext.con],
		["INT", ext.int],
		["SAB", ext.sab],
		["CAR", ext.car],
	]
	for i in atrs.size():
		var ax: float = 14.0 + (i % 3) * 130.0
		var ay: float = 408.0 + floori(i / 3.0) * 68.0
		var ab := bloco(col_esq, ax, ay, 122, 60, Tema.BG_SLOT, Tema.BRONZE_ESC, 1)
		var val: int = atrs[i][1]
		var mod: int = floori((val - 10) / 2.0)
		texto(ab, 4, 4, 114, 16, atrs[i][0], 11, Tema.CINZA, HORIZONTAL_ALIGNMENT_CENTER)
		texto(ab, 4, 18, 114, 24, "%+d" % mod, 18, OURO if mod > 0 else MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
		texto(ab, 4, 41, 114, 16, str(val), 11, Tema.CINZA, HORIZONTAL_ALIGNMENT_CENTER)

	# --- COLUNA DIREITA: INVENTÁRIO EM GRADE + INSPETOR + VÍNCULOS ---
	var col_dir := bloco(win, 444, 64, 670, 554, Tema.BG_PAINEL, Tema.BRONZE_ESC, 1)

	# Filtros + Ouro + Forja.
	var filtros := [["todos", "Todos"], ["consumivel", "Consumíveis"], ["material", "Materiais"], ["equip", "Equip."]]
	for i in filtros.size():
		var ft = filtros[i]
		var fb := botao(col_dir, 14 + i * 102, 12, 96, 30, ft[1], _filtrar_inv_bg3.bind(ft[0]), 12)
		if _inv_filtro == ft[0]:
			fb.add_theme_stylebox_override("normal", Tema.estilo(Tema.BG_SLOT_SEL, OURO, 2, 5, 6, 3))
	var ouro_box := bloco(col_dir, 434, 10, 222, 34, Tema.BG_SLOT, Tema.BRONZE, 1)
	texto(ouro_box, 10, 4, 202, 26, "Ouro: %d   ·   Forja: %d cr." % [s.ouro, s.credito], 13, OURO, HORIZONTAL_ALIGNMENT_CENTER)

	# Monta lista de itens reais do inventário.
	var itens_lista := _listar_itens_inventario()
	# Grade 6 × 3 (18 slots visuais bem espaçosos estilo BG3).
	for idx in 18:
		var gx: float = 14.0 + (idx % 6) * 108.0
		var gy: float = 54.0 + floori(idx / 6.0) * 86.0
		if idx < itens_lista.size():
			var it: Dictionary = itens_lista[idx]
			var sel: bool = (_inv_sel == it.id)
			var slot := bloco(col_dir, gx, gy, 102, 80, Tema.BG_SLOT_SEL if sel else Tema.BG_SLOT, OURO if sel else it.cor, 2 if sel else 1)
			var ic := TextureRect.new()
			ic.texture = Tema.icone(it.icone)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.position = Vector2(31, 6)
			ic.size = Vector2(40, 40)
			slot.add_child(ic)
			texto(slot, 4, 48, 94, 26, it.curto, 11, MARFIM, HORIZONTAL_ALIGNMENT_CENTER)
			if it.qtd > 1:
				texto(slot, 54, 4, 44, 18, "×%d" % it.qtd, 12, OURO, HORIZONTAL_ALIGNMENT_RIGHT)
			var hit := Button.new()
			hit.flat = true
			hit.focus_mode = Control.FOCUS_NONE
			hit.size = slot.size
			hit.pressed.connect(_selecionar_item_bg3.bind(it.id))
			slot.add_child(hit)
		else:
			bloco(col_dir, gx, gy, 102, 80, Color("0f141bb8"), Color("2b323b"), 1)

	# Painel Inspetor do item selecionado.
	var insp := bloco(col_dir, 14, 320, 642, 152, Tema.BG_SLOT, Tema.BRONZE, 1)
	var info := _detalhes_item(_inv_sel)
	var ic_big := TextureRect.new()
	ic_big.texture = Tema.icone(info.icone)
	ic_big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic_big.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic_big.position = Vector2(16, 18)
	ic_big.size = Vector2(56, 56)
	insp.add_child(ic_big)
	texto(insp, 86, 12, 360, 26, info.nome, 18, OURO)
	texto(insp, 86, 36, 360, 20, "%s   ·   %s" % [info.tipo, info.valor_txt], 12, Tema.CINZA)
	var desc_i := texto(insp, 86, 62, 540, 76, info.desc, 13, MARFIM)
	desc_i.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_i.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	if info.get("pode_usar", false):
		var lbl_btn: String = info.get("acao_btn", "Usar em ") + g.nome(_inv_personagem)
		botao(insp, 446, 16, 182, 38, lbl_btn, _usar_item_bg3, 13, Tema.icone(info.icone))

	# Rodapé de Vínculos & Progresso.
	var vinc := bloco(col_dir, 14, 482, 642, 58, Tema.BG_CARTAO, Tema.BRONZE_ESC, 1)
	var rota_txt: String = str(s.marcas.get("rota", "pendente"))
	texto(vinc, 14, 6, 614, 22, "VÍNCULOS & JORNADA", 11, OURO_SUAVE)
	texto(vinc, 14, 26, 614, 24, "Irmãos Anões: %+d    ·    Dissidente: %+d    ·    Clareira: %s    ·    Tarefa: %s" % [s.rel.irmaos, s.rel.d, rota_txt, s.missao], 13, MARFIM)


func _listar_itens_inventario() -> Array:
	var s = g.s
	var eq: Dictionary = g.equips_atual()
	var todos := []
	if s.itens.pocao > 0:
		todos.append({"id": "pocao", "curto": "Poção", "icone": "pocao", "qtd": s.itens.pocao, "cat": "consumivel", "cor": Color("b84444")})
	if s.itens.get("pao", 0) > 0:
		todos.append({"id": "pao", "curto": "Pão Anão", "icone": "pao", "qtd": s.itens.pao, "cat": "consumivel", "cor": Color("c48342")})
	if s.itens.get("queijo", 0) > 0:
		todos.append({"id": "queijo", "curto": "Queijo", "icone": "queijo", "qtd": s.itens.queijo, "cat": "consumivel", "cor": Color("e0b248")})
	if s.itens.get("ensopado", 0) > 0:
		todos.append({"id": "ensopado", "curto": "Ensopado", "icone": "ensopado", "qtd": s.itens.ensopado, "cat": "consumivel", "cor": Color("d96a2b")})
	if s.itens.get("cristal", 0) > 0:
		todos.append({"id": "cristal", "curto": "Cristal Azul", "icone": "cristal", "qtd": s.itens.cristal, "cat": "material", "cor": Color("46d8ff")})
	if s.itens.get("minerio_ferro", 0) > 0:
		todos.append({"id": "minerio_ferro", "curto": "Minério Ferro", "icone": "fragmento", "qtd": s.itens.minerio_ferro, "cat": "material", "cor": Color("8fa0b5")})
	if s.itens.get("peca_brasao", 0) > 0:
		todos.append({"id": "peca_brasao", "curto": "9ª Peça Brasão", "icone": "selo", "qtd": s.itens.peca_brasao, "cat": "material", "cor": Color("66e8ff")})
	if s.itens.get("reliquia", 0) > 0:
		todos.append({"id": "reliquia", "curto": "Relíquia Anã", "icone": "ouro", "qtd": s.itens.reliquia, "cat": "material", "cor": OURO})
	if s.itens.fragmento > 0:
		todos.append({"id": "fragmento", "curto": "Fragmento", "icone": "fragmento", "qtd": s.itens.fragmento, "cat": "material", "cor": OURO_SUAVE})
	if s.itens.osso > 0:
		todos.append({"id": "osso", "curto": "Osso", "icone": "osso", "qtd": s.itens.osso, "cat": "material", "cor": Tema.BRONZE})
	if s.ouro > 0:
		todos.append({"id": "ouro", "curto": "Moedas", "icone": "ouro", "qtd": s.ouro, "cat": "material", "cor": OURO})
	if eq.picareta:
		todos.append({"id": "picareta", "curto": "Picareta", "icone": "picareta", "qtd": 1, "cat": "equip", "cor": Color("6cd4ff")})
	todos.append({"id": "eq_arma", "curto": g.fichas[_inv_personagem].arma, "icone": "arma", "qtd": 1, "cat": "equip", "cor": Color("6a8db8")})
	todos.append({"id": "eq_armadura", "curto": "Armadura", "icone": "armadura", "qtd": 1, "cat": "equip", "cor": OURO if s.fichas[_inv_personagem].bonus > 0 else Color("6a8db8")})
	if _inv_filtro == "todos":
		return todos
	return todos.filter(func(it): return it.cat == _inv_filtro)


func _detalhes_item(id: String) -> Dictionary:
	var s = g.s
	var f = g.fichas[_inv_personagem]
	var pf = s.fichas[_inv_personagem]
	var ext: Dictionary = ATRIBUTOS_EXTRA.get(_inv_personagem, {"armadura": "Gibão de Couro", "selo": "Selo do Viajante"})
	match id:
		"pocao", "eq_pocao":
			return {
				"nome": "Poção de Cura (%d)" % s.itens.pocao,
				"icone": "pocao",
				"tipo": "Consumível · Alquimia",
				"valor_txt": "Restaura 1d6 + 4 PV",
				"desc": "Tônico restaurador vendido na Botica & Lapidaria. Pode ser bebido em combate (tecla 4) ou direto desta mochila.",
				"pode_usar": s.itens.pocao > 0 and pf.pv < g.pv_max(_inv_personagem) and g.modo == "campo",
				"acao_btn": "Beber · ",
			}
		"pao":
			return {
				"nome": "Pão Anão (%d)" % s.itens.get("pao", 0),
				"icone": "pao",
				"tipo": "Comida · Cozinha da Montanha",
				"valor_txt": "Restaura +8 PV",
				"desc": "Pão denso assado em forno de pedra na taverna do Comércio. Ótimo sustento para longas viagens pela montanha.",
				"pode_usar": s.itens.get("pao", 0) > 0 and pf.pv < g.pv_max(_inv_personagem) and g.modo == "campo",
				"acao_btn": "Comer · ",
			}
		"queijo":
			return {
				"nome": "Queijo Curado (%d)" % s.itens.get("queijo", 0),
				"icone": "queijo",
				"tipo": "Comida · Cozinha da Montanha",
				"valor_txt": "Restaura +5 PV e +1 Foco",
				"desc": "Queijo maturado nas galerias frias dos anões. Recupera fôlego e foco tático antes de entrar nas dungeons.",
				"pode_usar": s.itens.get("queijo", 0) > 0 and (pf.pv < g.pv_max(_inv_personagem) or pf.foco < g.foco_max(_inv_personagem)) and g.modo == "campo",
				"acao_btn": "Comer · ",
			}
		"ensopado":
			return {
				"nome": "Ensopado da Montanha (%d)" % s.itens.get("ensopado", 0),
				"icone": "ensopado",
				"tipo": "Refeição Completa",
				"valor_txt": "Restaura PV total + 1 Foco",
				"desc": "Caldo farto servido quente na Cozinha da Montanha. Restaura toda a vitalidade e renova o foco de combate.",
				"pode_usar": s.itens.get("ensopado", 0) > 0 and (pf.pv < g.pv_max(_inv_personagem) or pf.foco < g.foco_max(_inv_personagem)) and g.modo == "campo",
				"acao_btn": "Comer · ",
			}
		"picareta":
			return {
				"nome": "Picareta de Mineração Anã",
				"icone": "picareta",
				"tipo": "Ferramenta · Dungeons & Mineração",
				"valor_txt": "Rendimento 2× nos veios",
				"desc": "Picareta de aço anão comprada na Botica & Lapidaria. Dobra o rendimento de Ferro, Ouro e Cristal Azul-Ciano na Ala Oeste das Minas.",
			}
		"minerio_ferro":
			return {
				"nome": "Minério de Ferro Bruto (%d)" % s.itens.get("minerio_ferro", 0),
				"icone": "fragmento",
				"tipo": "Minério · Galeria Oeste",
				"valor_txt": "Venda por 4 moedas na Botica",
				"desc": "Ferro denso extraído dos veios da Galeria dos Veios de Cristal. Muito procurado pela Botica & Lapidaria.",
			}
		"peca_brasao":
			return {
				"nome": "9ª Peça do Brasão Anão (Engrenagem)",
				"icone": "selo",
				"tipo": "Item de Puzzle · Cripta Leste",
				"valor_txt": "Encaixa no Portão do Cofre",
				"desc": "Placa de bronze com relevo de engrenagem recolhida no altar da Sala das Estátuas. Completa o Brasão Deslizante 3×3 do Cofre.",
			}
		"reliquia":
			return {
				"nome": "Relíquia Anã Antiga (%d)" % s.itens.get("reliquia", 0),
				"icone": "ouro",
				"tipo": "Tesouro · Cofre da Cripta",
				"valor_txt": "Venda por 20 moedas na Botica",
				"desc": "Artefato real recuperado do Cofre dos Anões Caídos após desvendar o Brasão 3×3.",
			}
		"cristal":
			return {
				"nome": "Cristal Azul das Minas (%d)" % s.itens.get("cristal", 0),
				"icone": "cristal",
				"tipo": "Mineral Raro · Missão",
				"valor_txt": "Entregue 3 ao Mestre Borin",
				"desc": "Cristal subterrâneo de brilho ciano extraído após derrotar o Golem de Pedra nas Minas. Alimenta as têmperas da Grande Forja Central.",
			}
		"fragmento":
			return {
				"nome": "Fragmento Metálico (%d)" % s.itens.fragmento,
				"icone": "fragmento",
				"tipo": "Material de Forja",
				"valor_txt": "%d moedas ou crédito na forja" % g.livros.fragmento.valor,
				"desc": "Estilhaço denso recolhido no terreiro ou na trilha. Entregue 3 fragmentos ao Velho Anão para reforçar permanentemente a armadura de um aliado (+1 Defesa).",
			}
		"osso":
			return {
				"nome": "Osso Antigo (%d)" % s.itens.osso,
				"icone": "osso",
				"tipo": "Despojo",
				"valor_txt": "%d moeda cada" % g.livros.osso.valor,
				"desc": "Restos recolhidos dos esqueletos que rondam o caminho do lago. Pode ser vendido ao Velho Anão na oficina da cabana.",
			}
		"ouro":
			return {
				"nome": "Bolsa de Moedas (%d)" % s.ouro,
				"icone": "ouro",
				"tipo": "Moeda corrente",
				"valor_txt": "%d peças de ouro" % s.ouro,
				"desc": "Moedas cunhadas entre o vale e a montanha dos anões, obtidas em vendas, tarefas do ferreiro e achados pelo caminho.",
			}
		"eq_arma":
			return {
				"nome": f.arma,
				"icone": "arma",
				"tipo": "Arma Equipada",
				"valor_txt": "Dano 1d%d %+d · Alcance %.1f m" % [f.dado, f.ataque(), f.alcance],
				"desc": "Arma principal de %s. Golpes com Foco adicionam +1d6 ao dano e críticos dobram o dado da arma." % g.nome(_inv_personagem),
			}
		"eq_armadura":
			return {
				"nome": ext.armadura + (" +1" if pf.bonus > 0 else ""),
				"icone": "armadura",
				"tipo": "Armadura Equipada",
				"valor_txt": "Defesa total %d" % g.defesa(_inv_personagem),
				"desc": "Proteção atual de %s. %s" % [g.nome(_inv_personagem), "Reforçada na forja do Velho Anão (+1 Defesa permanente)." if pf.bonus > 0 else "Ainda pode receber +1 Defesa permanente na forja da cabana usando 3 fragmentos."],
			}
		"eq_selo":
			return {
				"nome": ext.selo,
				"icone": "selo",
				"tipo": "Selo & Vínculo",
				"valor_txt": "Relíquia pessoal",
				"desc": "Marca carregada por %s sob o Véu de Cinzas. Registra sua passagem pela cabana rumo à Montanha dos Anões." % g.nome(_inv_personagem),
			}
	return _detalhes_item("pocao")


func _selecionar_personagem_bg3(id: String) -> void:
	_inv_personagem = id
	_reconstruir_modal_bg3()


func _filtrar_inv_bg3(cat: String) -> void:
	_inv_filtro = cat
	_reconstruir_modal_bg3()


func _selecionar_item_bg3(id: String) -> void:
	_inv_sel = id
	_reconstruir_modal_bg3()


func _usar_item_bg3() -> void:
	var item_key := "pocao" if _inv_sel == "eq_pocao" else _inv_sel
	if g.consumir_item(item_key, _inv_personagem):
		_ult_hud_chave = ""
		_reconstruir_modal_bg3()


func _montar_bau_bg3() -> void:
	var s = g.s
	g.equips_atual()
	var back := ColorRect.new()
	back.color = Tema.BG_BACKDROP
	back.size = Vector2(1280, 720)
	popup.add_child(back)

	var win := bloco(popup, 180, 74, 920, 572, Tema.BG_ESCURO, OURO, 2)
	texto(win, 24, 14, 620, 32, "BAÚ DO ACAMPAMENTO   ·   ARMAZENAMENTO", 20, OURO)
	botao(win, 654, 12, 140, 34, "Salvar (F5)", func(): g.salvar(), 13)
	botao(win, 804, 12, 96, 34, "✕ Fechar", responder.bind("sair"), 14)
	var sep := ColorRect.new()
	sep.color = Tema.BRONZE
	sep.position = Vector2(20, 56)
	sep.size = Vector2(880, 1)
	win.add_child(sep)
	texto(win, 24, 64, 410, 24, "SUA MOCHILA (clique em Guardar →)", 13, OURO_SUAVE)
	texto(win, 486, 64, 410, 24, "BAÚ DO ACAMPAMENTO (clique em ← Retirar)", 13, OURO_SUAVE)

	var catalogo := [
		["pocao", "Poção de Cura", "pocao"],
		["pao", "Pão Anão", "pao"],
		["queijo", "Queijo Curado", "queijo"],
		["ensopado", "Ensopado da Montanha", "ensopado"],
		["fragmento", "Fragmento Metálico", "fragmento"],
		["osso", "Osso Antigo", "osso"],
		["cristal", "Cristal Azul", "cristal"],
	]
	for i in catalogo.size():
		var item = catalogo[i]
		var id: String = item[0]
		var y: float = 96.0 + i * 62.0
		var q_m: int = s.itens.get(id, 0)
		var q_b: int = s.bau.get(id, 0)

		var row_m := bloco(win, 24, y, 412, 54, Tema.BG_PAINEL, Tema.BRONZE_ESC, 1)
		var ic_m := TextureRect.new()
		ic_m.texture = Tema.icone(item[2])
		ic_m.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic_m.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic_m.position = Vector2(10, 11)
		ic_m.size = Vector2(32, 32)
		row_m.add_child(ic_m)
		texto(row_m, 52, 8, 224, 38, "%s  (×%d)" % [item[1], q_m], 14, MARFIM if q_m > 0 else Tema.CINZA)
		if q_m > 0:
			botao(row_m, 286, 10, 116, 34, "Guardar →", _mover_item_bau.bind(id, true), 12)

		var row_b := bloco(win, 484, y, 412, 54, Tema.BG_PAINEL, Tema.BRONZE_ESC, 1)
		var ic_b := TextureRect.new()
		ic_b.texture = Tema.icone(item[2])
		ic_b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic_b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic_b.position = Vector2(10, 11)
		ic_b.size = Vector2(32, 32)
		row_b.add_child(ic_b)
		texto(row_b, 52, 8, 224, 38, "%s  (×%d)" % [item[1], q_b], 14, OURO if q_b > 0 else Tema.CINZA)
		if q_b > 0:
			botao(row_b, 286, 10, 116, 34, "← Retirar", _mover_item_bau.bind(id, false), 12)


func _mover_item_bau(id: String, para_bau: bool) -> void:
	if g.mover_bau(id, para_bau):
		_ult_hud_chave = ""
		limpar(popup)
		_montar_bau_bg3()


func _reconstruir_modal_bg3() -> void:
	limpar(popup)
	_montar_modal_bg3()


func responder(k: String) -> void:
	g.resposta(k)
	_anterior_menu = "!"
	_ult_hud_chave = ""


var _dialogo_custom := {}


func mostrar_retrato(retrato: String, titulo: String, cargo: String, desc: String, ops: Array) -> void:
	_dialogo_custom = {"retrato": retrato, "titulo": titulo, "cargo": cargo, "desc": desc, "ops": ops}
	_anterior_menu = "!"
	g.menu = "dialogo"


func _montar_dialogo_retrato(dados: Dictionary) -> void:
	var back := ColorRect.new()
	back.color = Color("04060a88")
	back.size = Vector2(1280, 720)
	popup.add_child(back)
	var ops: Array = dados.ops
	var h: float = 212.0 + ops.size() * 48.0
	var box := bloco(popup, 300, (720.0 - h) * 0.5, 680, h, Tema.BG_ESCURO, OURO, 2)
	var frame := bloco(box, 20, 18, 76, 76, Tema.BG_SLOT, OURO, 2)
	var ret := TextureRect.new()
	ret.texture = icones.get(dados.get("retrato", "dom"), Tema.icone("ficha"))
	ret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ret.position = Vector2(4, 4)
	ret.size = Vector2(68, 68)
	frame.add_child(ret)
	texto(box, 112, 18, 540, 30, dados.titulo, 22, OURO)
	texto(box, 112, 48, 540, 22, dados.get("cargo", ""), 13, Tema.CINZA)
	var sep := ColorRect.new()
	sep.color = Tema.BRONZE
	sep.position = Vector2(20, 104)
	sep.size = Vector2(640, 1)
	box.add_child(sep)
	var desc := texto(box, 22, 114, 636, 84, dados.desc, 15, MARFIM)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	for i in ops.size():
		var par = ops[i]
		var acao = par[1]
		var cb: Callable = acao if acao is Callable else responder.bind(acao)
		botao(box, 22, 204 + 48 * i, 636, 42, par[0], cb, 14)


func _montar_diario_bg3() -> void:
	var s = g.s
	var est: String = s.get("missao_cidade", "inicio")
	var golem_ok: bool = s.marcas.get("golem_derrotado", false)
	var cristais: int = s.itens.get("cristal", 0)
	var back := ColorRect.new()
	back.color = Tema.BG_BACKDROP
	back.size = Vector2(1280, 720)
	popup.add_child(back)

	var win := bloco(popup, 200, 78, 880, 564, Tema.BG_ESCURO, OURO, 2)
	texto(win, 24, 14, 640, 32, "DIÁRIO DE MISSÕES", 21, OURO)
	botao(win, 764, 12, 96, 34, "✕ Fechar", responder.bind("sair"), 14)
	var sep := ColorRect.new()
	sep.color = Tema.BRONZE
	sep.position = Vector2(20, 56)
	sep.size = Vector2(840, 1)
	win.add_child(sep)

	# Guia da Cidade dos Anões & Jornada.
	var card_p := bloco(win, 22, 72, 836, 286, Tema.BG_PAINEL, OURO_SUAVE, 1)
	texto(card_p, 18, 12, 560, 28, "◆  A Montanha dos Anões", 19, OURO)
	texto(card_p, 650, 14, 168, 24, "EXPLORAÇÃO", 13, VERDE, HORIZONTAL_ALIGNMENT_RIGHT)
	var resumo := texto(card_p, 18, 44, 800, 48, "A Cidade dos Anões vive dentro da serra ao redor da Grande Forja Central, com o Bairro Alto nas galerias superiores, o Acampamento antes da ponte e as futuras Dungeons de Mineração abaixo das Minas.", 14, MARFIM)
	resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var eq: Dictionary = g.equips_atual()
	var etapas := [
		[s.marcas.get("pista_dom_vista", false) or s.marcas.get("pista_astolfo_vista", false), "Entrada das Minas: Examine a Marca de Ferreiro de Dom e os Trilhos dos 10 Mineradores."],
		[s.marcas.get("puzzle_runas", false), "Ala Oeste (Galeria dos Veios): Minere Ferro/Ouro/Cristal e resolva o Pedestal Octogonal de 8 Runas."],
		[s.marcas.get("puzzle_espadas", false), "Ala Leste (Cripta · Sala 1): Alinhe as 3 armas no puzzle Girar de Espadas e pegue a 9ª Peça."],
		[s.marcas.get("puzzle_brasao", false), "Ala Leste (Cofre): Monte o Brasão Deslizante 3×3, enfrente o Baú Mímico e saqueie a Relíquia."],
		[golem_ok and cristais >= 3, "Ala Central (Abismo): Derrote o Golem de Pedra 3D e colete os 3 Cristais Primordiais (%d/3)." % cristais],
	]
	for i in etapas.size():
		var feito: bool = etapas[i][0]
		var marca := "✓  " if feito else "◆  "
		var cor := VERDE if feito else MARFIM
		texto(card_p, 24, 102 + i * 34, 790, 30, marca + etapas[i][1], 14, cor)

	# Tarefas Secundárias & Atalhos.
	var card_s := bloco(win, 22, 374, 836, 168, Tema.BG_PAINEL, Tema.BRONZE_ESC, 1)
	texto(card_s, 18, 10, 600, 26, "RESUMO DO EQUIPAMENTO & VIAGEM", 14, OURO_SUAVE)
	var linhas_s := [
		"•  Armas & Proteção: %s · Defesa %d · PV Máx %d · Foco Máx %d." % [eq.arma_nome if eq.arma_nome != "" else g.fichas[g.HER].arma, g.defesa(g.HER), g.pv_max(g.HER), g.foco_max(g.HER)],
		"•  Ferramentas de Mina: %s." % ["Picareta de Mineração Anã equipada" if eq.picareta else "Compre a Picareta na Botica & Lapidaria (8 moedas)"],
		"•  Provisões na Mochila: %d Poção · %d Pão · %d Queijo · %d Ensopado · %d Moedas." % [s.itens.pocao, s.itens.get("pao", 0), s.itens.get("queijo", 0), s.itens.get("ensopado", 0), s.ouro],
		"•  Dica rápida: use o Marco azul-ciano na Cabana ↔ Acampamento ou F3 para visitar o Bairro Alto e as 3 Lojas.",
	]
	for i in linhas_s.size():
		texto(card_s, 22, 42 + i * 28, 796, 26, linhas_s[i], 13, MARFIM)
