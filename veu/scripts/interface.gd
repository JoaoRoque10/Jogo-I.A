extends Control

signal acionado

const RETRATO := preload("res://arte/astolfo.png")
const OURO := Color("d7b372")
const PAPEL := Color("fae9c8")
const CINZA := Color("c9c8ba")
const TINTA := Color("101515f5")

var _fonte := SystemFont.new()
var _titulo := SystemFont.new()
var _ficha: Dictionary
var _local: Dictionary
var _alvos: Dictionary
var _camera: Camera3D
var _atual := ""
var _lendo := false
var _botao := Rect2()
var _teclas := {}


func configurar(dados: Dictionary, alvos: Dictionary, camera: Camera3D) -> void:
	_fonte.font_names = PackedStringArray(["Segoe UI", "Arial"])
	_titulo.font_names = PackedStringArray(["Georgia", "Times New Roman", "serif"])
	_ficha = dados.astolfo
	_local = dados.cabana
	_alvos = alvos
	_camera = camera
	for acao in ["frente", "esquerda", "tras", "direita", "interagir", "girar_esquerda", "girar_direita", "recentrar"]:
		var eventos := InputMap.action_get_events(acao)
		_teclas[acao] = "—"
		if eventos and eventos[0] is InputEventKey:
			var tecla: InputEventKey = eventos[0]
			var codigo := tecla.physical_keycode if tecla.physical_keycode else tecla.keycode
			_teclas[acao] = OS.get_keycode_string(codigo)


func exibir(id: String, lendo: bool) -> void:
	_atual = id
	_lendo = lendo
	_botao = Rect2()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _botao.has_point(event.position):
			acionado.emit()
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	queue_redraw()


func _texto(s: String, pos: Vector2, tam: int, cor: Color, serif := false, centro := false) -> void:
	var fonte := _titulo if serif else _fonte
	if centro:
		pos.x -= fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x * 0.5
	draw_string(fonte, pos.round() + Vector2(1, 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color("000000cc"))
	draw_string(fonte, pos.round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


func _losango(pos: Vector2, r: float, cor: Color) -> void:
	draw_colored_polygon([pos + Vector2.UP*r, pos + Vector2.RIGHT*r, pos + Vector2.DOWN*r, pos + Vector2.LEFT*r], cor)


func _painel(area: Rect2) -> void:
	draw_rect(area.grow(3), Color("090b0ba9"))
	draw_rect(area, TINTA)
	draw_rect(area, Color("a88554"), false, 1.0)
	for x in [area.position.x, area.end.x]:
		_losango(Vector2(x, area.get_center().y), 5, OURO)


func _draw() -> void:
	if not _camera:
		return
	var meio := size.x / 2.0
	# Escurecer apenas as bordas, mantendo o cenário livre no centro.
	for y in 166:
		var sombra := Color(0.02, 0.035, 0.04, 0.85 * pow(1.0 - y / 166.0, 2))
		draw_rect(Rect2(0, y, size.x, 1), sombra)
		draw_rect(Rect2(0, size.y-y-1, size.x, 1), sombra)
	_identidade()
	_texto("H I S T Ó R I A", Vector2(meio, 32), 13, OURO, false, true)
	_texto(_local.nome, Vector2(meio, 66), 32, PAPEL, true, true)
	for lado in [-1, 1]:
		draw_line(Vector2(meio+lado*59, 27), Vector2(meio+lado*112, 27), OURO)
		_losango(Vector2(meio+lado*113, 27), 3, OURO)
	_bussola(Vector2(size.x-68, 67))
	for id in _alvos:
		var altura := 1.92 if id == "anao" else 1.68
		var pos := _camera.unproject_position(_alvos[id].global_position + Vector3.UP * altura)
		var perto: bool = id == _atual
		_losango(pos, 12 if perto else 9, TINTA)
		_losango(pos, 10 if perto else 7, PAPEL if perto else OURO)
		_losango(pos, 6 if perto else 4, TINTA)
		if perto:
			_losango(pos, 3, OURO)
	if _lendo:
		_botao = Rect2(meio-387, size.y-144, 774, 119)
		_painel(_botao)
		_texto(_local[_atual].nome, _botao.position + Vector2(25, 36), 24, OURO, true)
		_texto(_local[_atual].texto, _botao.position + Vector2(25, 71), 20, PAPEL, true)
		_texto("[%s]   Fechar" % _teclas.interagir, _botao.end - Vector2(106, 15), 15, CINZA)
	else:
		if not _atual.is_empty():
			var info: Dictionary = _local[_atual]
			var texto := "[%s]   %s   ·   %s" % [_teclas.interagir, info.verbo, info.nome]
			_botao = Rect2(meio-167, size.y-133, 334, 46)
			_painel(_botao)
			_texto(texto, _botao.get_center()+Vector2(0, 7), 20, PAPEL, true, true)
		_controles(meio)


func _identidade() -> void:
	_painel(Rect2(24, 24, 265, 98))
	draw_texture_rect_region(RETRATO, Rect2(30, 30, 80, 86), Rect2(40, 0, 1000, 1075))
	draw_rect(Rect2(30, 30, 80, 86), Color("937447"), false)
	_texto(_ficha.nome, Vector2(123, 55), 25, PAPEL, true)
	_texto("Nv. %d" % _ficha.nivel, Vector2(241, 53), 13, OURO)
	var custo := 80 * int(_ficha.nivel)
	_barra(67, "PV", _ficha.pv, _ficha.pv_max, Color("944332"))
	_barra(91, "XP", _ficha.xp, custo, Color("ac8846"))


func _barra(y: float, nome: String, valor: int, maximo: int, cor: Color) -> void:
	draw_rect(Rect2(123, y, 150, 18), Color("2a2d29"))
	draw_rect(Rect2(123, y, 150.0*valor/maximo, 18), cor)
	_texto(nome, Vector2(129, y+14), 13, PAPEL)
	_texto("%d / %d" % [valor, maximo], Vector2(210, y+14), 13, PAPEL, false, true)


func _bussola(pos: Vector2) -> void:
	draw_circle(pos, 37, TINTA)
	draw_arc(pos, 36, 0, TAU, 60, OURO, 1, true)
	var norte := Vector2.UP.rotated(_camera.global_rotation.y)
	for i in 16:
		var dir := norte.rotated(i * TAU/16)
		draw_line(pos+dir*30, pos+dir*34, OURO)
	draw_colored_polygon([pos+norte*23, pos+norte.orthogonal()*7, pos-norte.orthogonal()*7], OURO)
	draw_colored_polygon([pos-norte*23, pos+norte.orthogonal()*7, pos-norte.orthogonal()*7], Color("77624a"))
	_texto("N", pos+norte*47+Vector2(0, 5), 16, PAPEL, true, true)


func _controles(meio: float) -> void:
	var andar := "%s %s %s %s" % [_teclas.frente, _teclas.esquerda, _teclas.tras, _teclas.direita]
	var giro := "%s / %s" % [_teclas.girar_esquerda, _teclas.girar_direita]
	var atalhos := [andar, _teclas.interagir, giro, "Roda", _teclas.recentrar]
	var rotulos := ["Mover", "Interagir", "Girar", "Zoom", "Restaurar"]
	var larguras: Array[float] = []
	var total := 0.0
	for i in atalhos.size():
		var tecla := maxf(25, _fonte.get_string_size(atalhos[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x+15)
		larguras.append(tecla)
		total += tecla + 9 + _fonte.get_string_size(rotulos[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var espaco := maxf(5, minf(37, (size.x - total - 66) / 4))
	total += espaco * 4
	var x := meio - total / 2
	var y := size.y - 38.0
	_painel(Rect2(x-21, y-23, total+42, 46))
	for i in atalhos.size():
		var largura := larguras[i]
		draw_rect(Rect2(x, y-13, largura, 26), Color("393228"))
		draw_rect(Rect2(x, y-13, largura, 26), Color("8c7552"), false)
		_texto(atalhos[i], Vector2(x+largura/2, y+5), 15, PAPEL, false, true)
		_texto(rotulos[i], Vector2(x+largura+9, y+5), 16, CINZA)
		x += largura + 9 + _fonte.get_string_size(rotulos[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + espaco
