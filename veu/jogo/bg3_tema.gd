extends RefCounted
## Paleta, estilos StyleBoxFlat e ícones procedurais em cache estilo Baldur's Gate 3.
## Gerado uma única vez no boot para manter baixo consumo de CPU/memória.

const BG_BACKDROP := Color("05070bb8")
const BG_ESCURO := Color("0d1117f2")
const BG_PAINEL := Color("141a22f4")
const BG_CARTAO := Color("19202af2")
const BG_SLOT := Color("12171ef0")
const BG_SLOT_HOVER := Color("242e3af6")
const BG_SLOT_SEL := Color("3b2c1bf8")
const BRONZE := Color("8b6f47")
const BRONZE_ESC := Color("4f412e")
const OURO := Color("ecc681")
const OURO_SUAVE := Color("c4a062")
const MARFIM := Color("f5ead3")
const CINZA := Color("9fa9b3")
const SANGUE := Color("9e2929")
const SANGUE_VIVO := Color("d6453a")
const FOCO := Color("4ea3d9")
const VERDE := Color("7cd4b6")
const VERMELHO := Color("f0826d")

static var _cache_icones: Dictionary = {}


static func estilo(bg: Color, borda: Color, largura := 1, raio := 5, mx := 10, my := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_corner_radius_all(raio)
	s.content_margin_left = mx
	s.content_margin_right = mx
	s.content_margin_top = my
	s.content_margin_bottom = my
	return s


static func painel_bg3(bg := BG_ESCURO, borda := BRONZE, largura := 2, raio := 6) -> StyleBoxFlat:
	var s := estilo(bg, borda, largura, raio, 0, 0)
	s.shadow_color = Color("00000080")
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 2)
	return s


static func icone(chave: String) -> ImageTexture:
	if _cache_icones.is_empty():
		_construir_icones()
	return _cache_icones.get(chave, _cache_icones["selo"])


static func _construir_icones() -> void:
	for k in ["pocao", "pao", "queijo", "ensopado", "picareta", "osso", "fragmento", "cristal", "ouro", "arma", "armadura", "selo", "foco", "defesa", "bolsa", "ficha", "registro", "diario", "alvo", "fim", "interagir"]:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		_desenhar(img, k)
		_cache_icones[k] = ImageTexture.create_from_image(img)


static func _ret(img: Image, x0: int, y0: int, w: int, h: int, cor: Color) -> void:
	for y in range(maxi(0, y0), mini(32, y0 + h)):
		for x in range(maxi(0, x0), mini(32, x0 + w)):
			img.set_pixel(x, y, cor)


static func _circ(img: Image, cx: float, cy: float, r: float, cor: Color) -> void:
	var r2 := r * r
	for y in range(maxi(0, floori(cy - r)), mini(32, ceili(cy + r) + 1)):
		for x in range(maxi(0, floori(cx - r)), mini(32, ceili(cx + r) + 1)):
			var dx := float(x) - cx
			var dy := float(y) - cy
			if dx * dx + dy * dy <= r2:
				img.set_pixel(x, y, cor)


static func _losango(img: Image, cx: int, cy: int, r: int, cor: Color) -> void:
	for y in range(maxi(0, cy - r), mini(32, cy + r + 1)):
		for x in range(maxi(0, cx - r), mini(32, cx + r + 1)):
			if absi(x - cx) + absi(y - cy) <= r:
				img.set_pixel(x, y, cor)


static func _linha(img: Image, x0: float, y0: float, x1: float, y1: float, esp: float, cor: Color) -> void:
	var passos := int(maxf(absf(x1 - x0), absf(y1 - y0))) * 2 + 1
	for i in passos + 1:
		var t := float(i) / float(maxi(1, passos))
		_circ(img, lerpf(x0, x1, t), lerpf(y0, y1, t), esp, cor)


static func _desenhar(img: Image, k: String) -> void:
	match k:
		"pocao":
			_ret(img, 13, 4, 6, 4, Color("9a6842"))
			_ret(img, 12, 8, 8, 3, Color("d8dfe8"))
			_circ(img, 16, 20, 8.5, Color("7e1d20"))
			_circ(img, 16, 20, 7.0, Color("d93d3d"))
			_circ(img, 13, 17, 2.2, Color("ff9e96"))
		"pao":
			_circ(img, 12, 18, 6.5, Color("995f2e"))
			_circ(img, 20, 18, 6.5, Color("995f2e"))
			_ret(img, 9, 13, 14, 11, Color("c48342"))
			_ret(img, 11, 14, 10, 4, Color("e3ab64"))
			_linha(img, 12, 15, 14, 19, 1.0, Color("7d4a22"))
			_linha(img, 18, 15, 20, 19, 1.0, Color("7d4a22"))
		"queijo":
			_ret(img, 7, 14, 18, 11, Color("c9922b"))
			_ret(img, 8, 11, 16, 6, Color("f0c44d"))
			_circ(img, 12, 18, 2.0, Color("9a6a1a"))
			_circ(img, 20, 20, 1.8, Color("9a6a1a"))
			_circ(img, 17, 14, 1.5, Color("b88322"))
		"ensopado":
			_circ(img, 16, 20, 9.0, Color("5a4437"))
			_ret(img, 7, 13, 18, 7, Color("7a5a44"))
			_ret(img, 9, 12, 14, 4, Color("d96a2b"))
			_circ(img, 13, 13, 1.8, Color("f0c456"))
			_circ(img, 19, 14, 1.6, Color("84c45c"))
			_linha(img, 13, 7, 14, 10, 0.9, Color("e6ded2"))
			_linha(img, 19, 6, 18, 10, 0.9, Color("e6ded2"))
		"picareta":
			_linha(img, 8, 25, 22, 11, 1.8, Color("8c5c34"))
			_linha(img, 12, 7, 25, 20, 2.0, Color("a9b6c4"))
			_circ(img, 19, 13, 2.6, Color("d9e4ee"))
		"osso":
			_linha(img, 8, 23, 23, 8, 2.3, Color("ddd2bd"))
			_circ(img, 7, 22, 3.0, Color("efe5d2"))
			_circ(img, 10, 25, 3.0, Color("efe5d2"))
			_circ(img, 22, 7, 3.0, Color("efe5d2"))
			_circ(img, 25, 10, 3.0, Color("efe5d2"))
		"fragmento":
			_losango(img, 16, 16, 11, Color("6c5a3c"))
			_losango(img, 16, 15, 8, Color("e6b865"))
			_losango(img, 16, 14, 4, Color("fff0be"))
			_ret(img, 15, 22, 2, 4, Color("b98c44"))
		"cristal":
			_losango(img, 16, 16, 11, Color("1c6c8c"))
			_losango(img, 16, 15, 8, Color("3cd2ff"))
			_losango(img, 16, 13, 4, Color("c4f8ff"))
			_ret(img, 15, 21, 2, 5, Color("2aa2cc"))
		"diario":
			_ret(img, 7, 5, 18, 22, Color("3c332b"))
			_ret(img, 9, 7, 14, 18, Color("614e3a"))
			_losango(img, 16, 15, 5, Color("ecc681"))
			_losango(img, 16, 15, 2, Color("3c332b"))
			_ret(img, 11, 22, 10, 2, Color("c4a062"))
		"ouro":
			_circ(img, 16, 16, 10.5, Color("946c2b"))
			_circ(img, 16, 16, 8.8, Color("eab955"))
			_losango(img, 16, 16, 4, Color("fff0b2"))
		"arma":
			_linha(img, 7, 25, 24, 8, 1.8, Color("cdd6e0"))
			_linha(img, 21, 11, 26, 6, 2.2, Color("f0f5fa"))
			_linha(img, 10, 17, 15, 22, 1.6, Color("c89d56"))
			_circ(img, 7, 25, 2.2, Color("a67c3c"))
		"armadura", "defesa":
			_ret(img, 8, 6, 16, 12, Color("76818e"))
			_losango(img, 16, 18, 8, Color("76818e"))
			_ret(img, 10, 8, 12, 9, Color("3e4854"))
			_losango(img, 16, 17, 5, Color("c89f57"))
			_ret(img, 15, 8, 2, 15, Color("ecc681"))
		"selo", "interagir":
			_losango(img, 16, 16, 11, Color("94713e"))
			_losango(img, 16, 16, 8, Color("ecc681"))
			_losango(img, 16, 16, 4, Color("252c36"))
			_losango(img, 16, 16, 2, Color("ffde96"))
		"foco":
			_losango(img, 16, 16, 10, Color("296594"))
			_losango(img, 16, 16, 7, Color("5bc0f8"))
			_losango(img, 16, 16, 3, Color("dff7ff"))
		"bolsa":
			_ret(img, 11, 6, 10, 4, Color("5a3b25"))
			_ret(img, 7, 10, 18, 16, Color("7c5032"))
			_ret(img, 7, 10, 18, 6, Color("91603d"))
			_ret(img, 14, 14, 4, 5, Color("e6bc6e"))
		"ficha":
			_ret(img, 8, 5, 16, 22, Color("d8c7a3"))
			_ret(img, 11, 9, 10, 2, Color("61482f"))
			_ret(img, 11, 14, 10, 2, Color("61482f"))
			_ret(img, 11, 19, 7, 2, Color("61482f"))
			_circ(img, 21, 22, 3.0, Color("b83a32"))
		"registro":
			_ret(img, 7, 5, 18, 22, Color("5d3528"))
			_ret(img, 9, 7, 14, 18, Color("844d38"))
			_ret(img, 11, 10, 10, 2, Color("e8c47e"))
			_ret(img, 11, 15, 8, 2, Color("e8c47e"))
			_ret(img, 18, 22, 3, 6, Color("b83830"))
		"alvo":
			_circ(img, 16, 16, 10.0, Color("a62c2b"))
			_circ(img, 16, 16, 7.2, Color("141a22"))
			_circ(img, 16, 16, 4.2, Color("e85c4a"))
			_ret(img, 15, 3, 2, 6, Color("f0826d"))
			_ret(img, 15, 23, 2, 6, Color("f0826d"))
			_ret(img, 3, 15, 6, 2, Color("f0826d"))
			_ret(img, 23, 15, 6, 2, Color("f0826d"))
		"fim":
			_ret(img, 9, 5, 14, 3, Color("c89d56"))
			_ret(img, 9, 24, 14, 3, Color("c89d56"))
			_losango(img, 16, 12, 5, Color("d8ccb2"))
			_losango(img, 16, 20, 5, Color("e6b865"))
