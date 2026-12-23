extends CanvasLayer
## Painéis táteis interativos estilo Resident Evil 4 / Baldur's Gate 3:
## 1) Brasão Deslizante 3x3 com Peça Faltante (Porta do Cofre da Cripta)
## 2) Painel Octogonal de 8 Runas (Atalho da Galeria dos Veios de Cristal)

signal brasao_resolvido
signal runas_resolvido
signal fechado

const TEX_BRASAO := preload("res://mundo/assets/subsolo/brasao_anao_puzzle.jpg")
# Configuração inicial garantidamente solucionável (6 movimentos limpos da solução [0..8]).
const BRASAO_INICIAL := [0, 1, 2, 3, 4, 8, 6, 7, 5]
const RUNAS_ALVO := [1, 2, 5] # Arco da Forja, Ampulheta, Três Ondas (pistas ciano nas paredes da Ala Oeste)

var ativo := false
var modo := "" # "brasao" | "runas"
var _tem_peca := false
var _resolvido := false

# Estado do Brasão 3x3
var _grade: Array = []
var _atlas_tiles: Array[AtlasTexture] = []
var _botoes_grade: Array[Button] = []

# Estado do Painel Octogonal de 8 Runas
var _runas_sel: Array = []
var _botoes_runas: Array[Button] = []

# Controles da UI
var _fundo: ColorRect
var _cartao: PanelContainer
var _titulo: Label
var _subtitulo: Label
var _conteudo: Control
var _status: Label
var _acoes: HBoxContainer


func _ready() -> void:
	layer = 40
	visible = false
	_preparar_atlas()
	_montar_ui()


func _preparar_atlas() -> void:
	_atlas_tiles.clear()
	var img_w := TEX_BRASAO.get_width()
	var img_h := TEX_BRASAO.get_height()
	var tw := float(img_w) / 3.0
	var th := float(img_h) / 3.0
	for idx in 9:
		var cx := idx % 3
		var cy := idx / 3
		var at := AtlasTexture.new()
		at.atlas = TEX_BRASAO
		at.region = Rect2(cx * tw, cy * th, tw, th)
		_atlas_tiles.append(at)


func _montar_ui() -> void:
	_fundo = ColorRect.new()
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.color = Color(0.03, 0.04, 0.06, 0.78)
	_fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(centro)

	_cartao = PanelContainer.new()
	_cartao.custom_minimum_size = Vector2(640, 560)
	var st := StyleBoxFlat.new()
	st.bg_color = Color("16181f")
	st.border_color = Color("b68c48")
	st.set_border_width_all(3)
	st.set_corner_radius_all(10)
	st.set_content_margin_all(20)
	_cartao.add_theme_stylebox_override("panel", st)
	centro.add_child(_cartao)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_cartao.add_child(vbox)

	_titulo = Label.new()
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 22)
	_titulo.add_theme_color_override("font_color", Color("f2d593"))
	vbox.add_child(_titulo)

	_subtitulo = Label.new()
	_subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitulo.add_theme_font_size_override("font_size", 13)
	_subtitulo.add_theme_color_override("font_color", Color("b8c0cc"))
	vbox.add_child(_subtitulo)

	_conteudo = Control.new()
	_conteudo.custom_minimum_size = Vector2(580, 360)
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_conteudo)

	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_font_size_override("font_size", 14)
	_status.add_theme_color_override("font_color", Color("7ce8ff"))
	vbox.add_child(_status)

	_acoes = HBoxContainer.new()
	_acoes.alignment = BoxContainer.ALIGNMENT_CENTER
	_acoes.add_theme_constant_override("separation", 14)
	vbox.add_child(_acoes)


func _limpar_conteudo() -> void:
	for c in _conteudo.get_children():
		c.queue_free()
	for c in _acoes.get_children():
		c.queue_free()
	_botoes_grade.clear()
	_botoes_runas.clear()


func abrir_brasao(tem_peca: bool, ja_resolvido: bool) -> void:
	modo = "brasao"
	ativo = true
	_tem_peca = tem_peca
	_resolvido = ja_resolvido
	visible = true
	_limpar_conteudo()

	_titulo.text = "SELO DO COFRE · BRASÃO ANÃO (3×3)"
	_subtitulo.text = "Clique nas placas adjacentes ao espaço vazio (ou use WASD/Setas) para recompor o Brasão da Grande Forja."
	_grade = [0, 1, 2, 3, 4, 5, 6, 7, 8] if ja_resolvido else BRASAO_INICIAL.duplicate()

	var linha := HBoxContainer.new()
	linha.set_anchors_preset(Control.PRESET_FULL_RECT)
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 24)
	_conteudo.add_child(linha)

	# Moldura metálica 3x3 das placas deslizantes.
	var moldura := PanelContainer.new()
	var st_m := StyleBoxFlat.new()
	st_m.bg_color = Color("0c0e13")
	st_m.border_color = Color("7b6440")
	st_m.set_border_width_all(4)
	st_m.set_content_margin_all(6)
	moldura.add_theme_stylebox_override("panel", st_m)
	linha.add_child(moldura)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	moldura.add_child(grid)

	for i in 9:
		var b := Button.new()
		b.custom_minimum_size = Vector2(106, 106)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(_clicar_placa.bind(i))
		grid.add_child(b)
		_botoes_grade.append(b)

	# Coluna lateral: miniatura de referência + estado da 9ª Peça Faltante.
	var lat := VBoxContainer.new()
	lat.alignment = BoxContainer.ALIGNMENT_CENTER
	lat.add_theme_constant_override("separation", 10)
	linha.add_child(lat)

	var lbl_ref := Label.new()
	lbl_ref.text = "Relevo Esperado"
	lbl_ref.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_ref.add_theme_color_override("font_color", Color("d5bc84"))
	lat.add_child(lbl_ref)

	var prev := TextureRect.new()
	prev.texture = TEX_BRASAO
	prev.custom_minimum_size = Vector2(148, 148)
	prev.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prev.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lat.add_child(prev)

	var lbl_peca := Label.new()
	lbl_peca.custom_minimum_size = Vector2(170, 0)
	lbl_peca.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_peca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_peca.add_theme_font_size_override("font_size", 12)
	if tem_peca or ja_resolvido:
		lbl_peca.text = "◆ 9ª Peça (Engrenagem)\nEM POSSE — encaixa ao concluir!"
		lbl_peca.add_theme_color_override("font_color", Color("66f0a8"))
	else:
		lbl_peca.text = "⚠ Falta a 9ª Peça!\nProcure no altar da Sala das Estátuas."
		lbl_peca.add_theme_color_override("font_color", Color("ffb55c"))
	lat.add_child(lbl_peca)

	var btn_reset := _botao("Reiniciar Placas")
	btn_reset.pressed.connect(_reiniciar_brasao)
	_acoes.add_child(btn_reset)
	var btn_fechar := _botao("Fechar [ESC]")
	btn_fechar.pressed.connect(fechar)
	_acoes.add_child(btn_fechar)

	_atualizar_brasao()


func _reiniciar_brasao() -> void:
	if _resolvido:
		return
	_grade = BRASAO_INICIAL.duplicate()
	_atualizar_brasao()


func _clicar_placa(pos_idx: int) -> void:
	if _resolvido:
		return
	var vazio := _grade.find(8)
	if vazio < 0:
		return
	var r1 := pos_idx / 3
	var c1 := pos_idx % 3
	var r2 := vazio / 3
	var c2 := vazio % 3
	if absi(r1 - r2) + absi(c1 - c2) != 1:
		return
	_grade[vazio] = _grade[pos_idx]
	_grade[pos_idx] = 8
	_atualizar_brasao()
	_verificar_vitoria_brasao()


func _atualizar_brasao() -> void:
	for i in 9:
		var peca: int = _grade[i]
		var b := _botoes_grade[i]
		var st := StyleBoxFlat.new()
		st.set_corner_radius_all(4)
		if peca == 8 and not _resolvido:
			b.icon = null
			b.text = ""
			st.bg_color = Color("07080c")
			st.border_color = Color("3a404f")
			st.set_border_width_all(2)
		else:
			b.icon = _atlas_tiles[peca]
			b.text = ""
			var certa: bool = peca == i
			st.bg_color = Color("1f222c")
			st.border_color = Color("f0c76e") if certa else Color("5f6678")
			st.set_border_width_all(3 if certa else 1)
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)
	if _resolvido:
		_status.text = "◆ BRASÃO COMPLETO! A 9ª peça travou no selo e o Portão do Cofre foi aberto!"
		_status.add_theme_color_override("font_color", Color("66f0a8"))
	elif _grade_alinhada() and not _tem_peca:
		_status.text = "Placas alinhadas! Busque a 9ª Peça Faltante no altar da Sala das Estátuas para destravar."
		_status.add_theme_color_override("font_color", Color("ffb55c"))
	else:
		_status.text = "Deslize as placas até alinhar os 4 medalhões nos cantos e o escudo no centro."
		_status.add_theme_color_override("font_color", Color("7ce8ff"))


func _grade_alinhada() -> bool:
	for i in 9:
		if _grade[i] != i:
			return false
	return true


func _verificar_vitoria_brasao() -> void:
	if _grade_alinhada() and _tem_peca:
		_resolvido = true
		_atualizar_brasao()
		brasao_resolvido.emit()


func abrir_runas(ja_resolvido: bool) -> void:
	modo = "runas"
	ativo = true
	_resolvido = ja_resolvido
	visible = true
	_limpar_conteudo()
	_runas_sel = RUNAS_ALVO.duplicate() if ja_resolvido else []

	_titulo.text = "PEDESTAL OCTOGONAL · 8 RUNAS ANÃS"
	_subtitulo.text = "Ative exatamente os 3 medalhões correspondentes às runas azul-ciano gravadas nas paredes da Galeria."

	# Fundo octogonal de bronze centralizado em _conteudo.
	var palco := Control.new()
	palco.custom_minimum_size = Vector2(350, 350)
	palco.position = Vector2(115, 5)
	_conteudo.add_child(palco)

	var placa_oct := _PlacaOctogonal.new()
	placa_oct.custom_minimum_size = Vector2(350, 350)
	placa_oct.size = Vector2(350, 350)
	palco.add_child(placa_oct)

	var nomes := [
		"Duplo Chifre", "Arco da Forja", "Ampulheta", "Três Laços",
		"Gêmeos", "Três Ondas", "Arco Simples", "Círculo Partido"
	]
	var centro_p := Vector2(175, 175)
	var raio := 124.0
	for i in 8:
		var ang := -PI * 0.5 + i * (TAU / 8.0)
		var pos := centro_p + Vector2(cos(ang), sin(ang)) * raio - Vector2(38, 38)
		var b := _BotaoRuna.new(i)
		b.position = pos
		b.size = Vector2(76, 76)
		b.tooltip_text = nomes[i]
		b.pressed.connect(_clicar_runa.bind(i))
		palco.add_child(b)
		_botoes_runas.append(b)

	var btn_limpar := _botao("Limpar Seleção")
	btn_limpar.pressed.connect(func():
		if not _resolvido:
			_runas_sel.clear()
			_atualizar_runas()
	)
	_acoes.add_child(btn_limpar)
	var btn_fechar := _botao("Fechar [ESC]")
	btn_fechar.pressed.connect(fechar)
	_acoes.add_child(btn_fechar)

	_atualizar_runas()


func _clicar_runa(idx: int) -> void:
	if _resolvido:
		return
	if idx in _runas_sel:
		_runas_sel.erase(idx)
	elif _runas_sel.size() < 3:
		_runas_sel.append(idx)
	_atualizar_runas()
	if _runas_sel.size() == 3:
		var ord := _runas_sel.duplicate()
		ord.sort()
		if ord == RUNAS_ALVO:
			_resolvido = true
			_atualizar_runas()
			runas_resolvido.emit()
		else:
			_status.text = "Combinação incorreta! Observe as 3 placas ciano nas paredes (Norte, Andaime Alto e Leste)."
			_status.add_theme_color_override("font_color", Color("ff7864"))


func _atualizar_runas() -> void:
	for i in _botoes_runas.size():
		var b := _botoes_runas[i]
		b.selecionado = i in _runas_sel
		b.resolvido = _resolvido and b.selecionado
		b.queue_redraw()
	if _resolvido:
		_status.text = "◆ SELO RÚNICO ATIVADO! A grade do atalho para o Abismo do Golem foi erguida!"
		_status.add_theme_color_override("font_color", Color("66f0a8"))
	elif _runas_sel.size() < 3:
		_status.text = "Medalhões ativos: %d / 3 — selecione os 3 símbolos gravados nas paredes." % _runas_sel.size()
		_status.add_theme_color_override("font_color", Color("7ce8ff"))


func fechar() -> void:
	if not ativo:
		return
	ativo = false
	modo = ""
	visible = false
	fechado.emit()


func _unhandled_input(e: InputEvent) -> void:
	if not ativo:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			fechar()
			get_viewport().set_input_as_handled()
			return
		if modo == "brasao" and not _resolvido:
			var vazio := _grade.find(8)
			var vr := vazio / 3
			var vc := vazio % 3
			var nr := vr
			var nc := vc
			if e.keycode in [KEY_W, KEY_UP]: nr = vr + 1
			elif e.keycode in [KEY_S, KEY_DOWN]: nr = vr - 1
			elif e.keycode in [KEY_A, KEY_LEFT]: nc = vc + 1
			elif e.keycode in [KEY_D, KEY_RIGHT]: nc = vc - 1
			if nr >= 0 and nr < 3 and nc >= 0 and nc < 3 and (nr != vr or nc != vc):
				_clicar_placa(nr * 3 + nc)
				get_viewport().set_input_as_handled()


func _botao(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(150, 36)
	var st := StyleBoxFlat.new()
	st.bg_color = Color("282c38")
	st.border_color = Color("b68c48")
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_color_override("font_color", Color("f2e6cf"))
	return b


class _PlacaOctogonal extends Control:
	func _draw() -> void:
		var c := size * 0.5
		var pts := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 8:
			var a := PI / 8.0 + i * (TAU / 8.0)
			pts.append(c + Vector2(cos(a), sin(a)) * 168.0)
			inner.append(c + Vector2(cos(a), sin(a)) * 154.0)
		draw_colored_polygon(pts, Color("5a4427"))
		draw_colored_polygon(inner, Color("2e2a23"))
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color("c99c52"), 3.0, true)
		draw_circle(c, 42.0, Color("1e1d1c"))
		draw_arc(c, 42.0, 0.0, TAU, 32, Color("8a7042"), 2.0, true)


class _BotaoRuna extends Button:
	var tipo := 0
	var selecionado := false
	var resolvido := false

	func _init(idx: int) -> void:
		tipo = idx
		flat = true
		focus_mode = Control.FOCUS_NONE

	func _draw() -> void:
		var c := size * 0.5
		var r := 35.0
		var cor_disco := Color("0f1b24") if selecionado else Color("101218")
		var cor_borda := Color("66f0a8") if resolvido else (Color("4ee2ff") if selecionado else Color("9e7d45"))
		var cor_runa := Color("88ffe0") if resolvido else (Color("56e4ff") if selecionado else Color("d6b874"))
		draw_circle(c, r, cor_disco)
		draw_arc(c, r, 0.0, TAU, 36, cor_borda, 4.0 if selecionado else 2.5, true)
		var w := 3.2
		match tipo:
			0: # Duplo Chifre
				draw_arc(c + Vector2(-8, 6), 9.0, 0.0, TAU, 18, cor_runa, w)
				draw_arc(c + Vector2(8, -8), 7.0, 0.0, TAU, 18, cor_runa, w)
			1: # Arco da Forja (PISTA 1)
				draw_line(c + Vector2(-18, -10), c + Vector2(18, -10), cor_runa, w)
				draw_line(c + Vector2(0, -10), c + Vector2(0, 16), cor_runa, w)
				draw_line(c + Vector2(-14, 12), c + Vector2(-4, 12), cor_runa, w)
				draw_line(c + Vector2(4, 12), c + Vector2(14, 12), cor_runa, w)
			2: # Ampulheta (PISTA 2)
				draw_line(c + Vector2(-14, -14), c + Vector2(14, -14), cor_runa, w)
				draw_line(c + Vector2(-14, 14), c + Vector2(14, 14), cor_runa, w)
				draw_line(c + Vector2(-13, -14), c + Vector2(13, 14), cor_runa, w)
				draw_line(c + Vector2(13, -14), c + Vector2(-13, 14), cor_runa, w)
			3: # Três Laços
				for a in [-PI * 0.5, PI / 6.0, 5.0 * PI / 6.0]:
					draw_arc(c + Vector2(cos(a), sin(a)) * 10.0, 7.0, 0.0, TAU, 16, cor_runa, w)
			4: # Gêmeos
				draw_arc(c + Vector2(-10, 0), 8.0, 0.0, TAU, 16, cor_runa, w)
				draw_arc(c + Vector2(10, 0), 8.0, 0.0, TAU, 16, cor_runa, w)
			5: # Três Ondas (PISTA 3)
				for dy in [-11.0, 0.0, 11.0]:
					draw_line(c + Vector2(-16, dy), c + Vector2(-6, dy - 3.5), cor_runa, w)
					draw_line(c + Vector2(-6, dy - 3.5), c + Vector2(6, dy + 3.5), cor_runa, w)
					draw_line(c + Vector2(6, dy + 3.5), c + Vector2(16, dy), cor_runa, w)
			6: # Arco Simples
				draw_arc(c + Vector2(0, 6), 16.0, PI, TAU, 20, cor_runa, w)
				draw_line(c + Vector2(-6, 12), c + Vector2(0, 3), cor_runa, w)
				draw_line(c + Vector2(6, 12), c + Vector2(0, 3), cor_runa, w)
			7: # Círculo Partido
				draw_arc(c, 15.0, 0.4, PI - 0.4, 18, cor_runa, w)
				draw_arc(c, 15.0, PI + 0.4, TAU - 0.4, 18, cor_runa, w)
				draw_line(c + Vector2(-12, -10), c + Vector2(12, 10), cor_runa, w)
