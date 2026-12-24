@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Maciço e Caverna Abissal da Cidade dos Anões:
## - Do vale/cabana: montanha fechada com portão escavado aberto, cascatas,
##   poucas torres embutidas e a coroa do Castelo emergindo no pico.
## - Por dentro: patamares verticais esculpidos na rocha com arcos, contrafortes,
##   pontes no abismo, estalactites e contraste de luz âmbar + azul-ciano.

const FORMAS := preload("res://mundo/pecas/formas.gd")
const SHADER_ROCHA := preload("res://mundo/cidade/pecas/rocha_montanha.gdshader")
const TEX_ROCHA := preload("res://mundo/assets/texturas/T_RockTrim_BaseColor.png")
const NORM_ROCHA := preload("res://mundo/assets/texturas/T_RockTrim_Normal.png")
const ROCHAS := [
	preload("res://mundo/assets/monogon/rochas/MountainRocks-0.obj"),
	preload("res://mundo/assets/monogon/rochas/MountainRocks-4.obj"),
	preload("res://mundo/assets/monogon/rochas/MountainRocks-8.obj")
]
var rng := RandomNumberGenerator.new()


func volume() -> void:
	rng.seed = 501
	# Fundo do desfiladeiro e rio sob a ponte.
	bloco(Vector3(0, -8, -326), Vector3(600, 5, 380), "253841")
	bloco(Vector3(0, -1, -311), Vector3(340, 7, 34), "326270")
	for i in 100:
		var p := Vector3(rng.randf_range(-92, 92), 2.54, rng.randf_range(-327, -295))
		bloco(p, Vector3(rng.randf_range(0.9, 4.8), 0.04, 0.18), "66969b")

	# Base profunda sob os salões internos (abaixo da cota de piso).
	bloco(Vector3(20, 8, -391), Vector3(190, 28, 96), "333845")
	bloco(Vector3(0, 10, -375), Vector3(110, 38, 58), "3d414f")
	bloco(Vector3(0, 10.9, -344), Vector3(14, 30, 36), "3a3f4d")
	bloco(Vector3(0, 9.85, -287.9), Vector3(37, 36, 8.2), "494751")

	var formas := FORMAS.new()
	# Cumes monumentais ao fundo formando a grande montanha vista da cabana.
	for i in range(-8, 9):
		var pico := MeshInstance3D.new()
		pico.mesh = formas.cume(295 + i)
		pico.position = Vector3(i * 30, -6, -468 - absf(i) * 4)
		var h_extra := 40.0 if absi(i) <= 2 else 0.0
		pico.scale = Vector3(84, rng.randf_range(115, 168) + h_extra, 68)
		add_child(pico)

	# --- ESCARPA FRONTAL DA MONTANHA (VÃO DO PORTÃO 100% LIVRE EM x = -12..+12, y < 44) ---
	for lado in [-1, 1]:
		# Começa em x = ±26 com raio <= 13 -> face interna encosta na torre em ±12.5, NUNCA invade o túnel!
		for i in 11:
			var dist_x: float = 26.0 + i * 10.5
			var h_rocha := rng.randf_range(58.0, 94.0) - i * 1.4
			_parede(formas, Vector3(lado * dist_x, 4.0, -334.0 - (i % 3) * 2.5), Vector3(11.5, h_rocha, 13.0))
		# Paredões rochosos laterais envolvendo a caverna (bem fora das salas jogáveis).
		for j in 7:
			var z_lat: float = -346.0 - j * 14.0
			var x_lat: float = -72.0 if lado < 0 else 124.0
			_parede(formas, Vector3(x_lat, 4.0, z_lat), Vector3(16.0, rng.randf_range(72.0, 106.0), 18.0))
		# Encosta sul ao lado da cabeceira da ponte.
		for i in 4:
			_parede(formas, Vector3(lado * (19 + i * 15), -9, -284), Vector3(11.5, 35, 9))

	# Esporões internos da encosta sul atrás da ponte panorâmica.
	var estado_interno := rng.state
	for lado in [-1,1]:
		for i in 4:
			var x: float = lado * (14 + i * 4.6)
			_parede(formas, Vector3(x,21,-337.5), Vector3(4.3,24+i*2,4.6))
	# Dentes da abóbada por cima do frontão, cobrindo a emenda da verga.
	for i in range(-3,4):
		var h := 14.0 + (3 - absi(i)) * 1.75
		_parede(formas, Vector3(i*5.2,53.0,-331.1), Vector3(6.4,h,4.8))
	rng.state = estado_interno

	# Costas do frontão e ombreiras que fecham a fresta sobre o portão.
	bloco(Vector3(0,51,-333.8),Vector3(32,21,7.6),"41424b")
	# Face interna vista da travessia superior.
	cantaria(0,-337.66,15.2,10.4,40.55)
	for h in [40.76, 45.32, 50.68]:
		bloco(Vector3(0,h,-337.88),Vector3(15.45,0.49,0.54),FERRO)
		bloco(Vector3(0,h+0.22,-338.13),Vector3(15.6,0.12,0.14),OURO)
	for i in range(-2,3):
		var x := i * 2.58
		bloco(Vector3(x,43,-337.91),Vector3(1.38,2.52,0.35),FERRO)
		bloco(Vector3(x,43,-338.12),Vector3(0.94,2.02,0.08),FOGO)
		bloco(Vector3(x,43,-338.23),Vector3(0.13,2.1,0.15),FERRO)
		bloco(Vector3(x,43.4,-338.23),Vector3(1.1,0.11,0.16),FERRO)
		bloco(Vector3(x,41.74,-338.15),Vector3(1.65,0.26,0.65),BORDA)
	for lado in [-1,1]:
		cantaria(lado*10.5,-339.96,7.32,12.6,33.6)
		bloco(Vector3(10.5*lado,34,-335.5),Vector3(7.4,30,8.8),"444550")
		for h in [34.4,41.8,46.0]:
			bloco(Vector3(10.5*lado,h,-340.0),Vector3(7.8,0.42,0.62),BORDA)
			bloco(Vector3(10.5*lado,h-0.28,-340.1),Vector3(7.8,0.10,0.6),OURO)
		losango(Vector3(lado*10.5,38.3,-340.12),2.6,OURO)
		losango(Vector3(lado*10.5,38.3,-340.22),2.04,FERRO)
		losango(Vector3(lado*10.5,38.3,-340.32),1.2,OURO)
		losango(Vector3(lado*10.5,38.3,-340.42),0.76,BORDA)
		braseiro(Vector3(10.5*lado,34.75,-340.78))
		bloco(Vector3(10.5*lado,34.48,-340.5),Vector3(1.8,0.56,1.96),PEDRA)
	# Grande abóbada rochosa ACIMA do Portão (com folga extra para a inclinação de formas.pedra: zero invasão no vão!).
	for i in range(-4, 5):
		var x_arc := i * 10.0
		var sy := 26.0 + (4 - absi(i)) * 4.0
		var y_base := 47.0 + 0.55 * sy
		_parede(formas, Vector3(x_arc, y_base, -333.5), Vector3(11.5, sy, 11.5))

	# Paredão traseiro rochoso atrás do Castelo e da Biblioteca.
	for i in range(-10, 11):
		_parede(formas, Vector3(i * 13, 8, -442), Vector3(18, rng.randf_range(80, 128), 20))
		if absi(i) > 2:
			_parede(formas, Vector3(i * 13, 4, -422), Vector3(14, rng.randf_range(58, 94), 15))

	# --- INTERIOR DA CAVERNA (FIEL ÀS IMAGENS CONCEITUAIS) ---
	_patamares_caverna()
	_pontes_e_pocos_abismo()
	_teto_e_estalactites()

	# Encosta oeste distante do vale.
	for i in 18:
		_parede(formas, Vector3(rng.randf_range(-105, -26), -12, rng.randf_range(-280, -180)), Vector3(20, rng.randf_range(31, 55), 20))
	for i in 6:
		_amostra(ROCHAS[i % 3], Vector3(-35 - 10 * i, 14, -234 - 6 * i), 19)
	for i in 3:
		_amostra(ROCHAS[i], Vector3(-38 - 21 * i, 7, -340), 21)

	# Cascatas e poucas torres/muralhas emergindo da rocha (silhueta vista da cabana).
	for lado in [-1, 1]:
		bloco(Vector3(lado * 62, 21, -326.5), Vector3(11.5, 43, 8.9), "465162")
		arco(Vector3(lado * 62, 37, -321.8), 3.35, 3.0, 1.04, 1.43)
		for i in 4:
			_cascata(Vector3(lado * (59 + i * 2.1), 2.55, -321.5 + 0.1 * i), 35.7)
		var nascente := Vector3(lado * 19, 26.45, -327.14)
		bloco(nascente + Vector3(0, 0.28, -3), Vector3(5.7, 0.96, 7.1), "456d7f")
		for sinal in [-1, 1]:
			bloco(nascente + Vector3(sinal * 3.06, 0.52, -2.93), Vector3(0.53, 1.48, 7.6), PEDRA)
			_cascata(Vector3(lado * 19 + sinal * 1.08, 2.55, -326.16), 24.54)

		# Talude no encontro das torres com o maciço, fora do vão de entrada.
		var estado := rng.state
		for i in 4:
			var pe := Vector3(lado * (13.8 + i * 3.6), 23.0 - i, -327.4 + i * 0.65)
			_parede(formas, pe, Vector3(4.6, 13.0 + i * 2, 4.8))
			_parede(formas, pe + Vector3(lado * 1.6, -1, 3), Vector3(3.5, 8.5, 3.1))
		rng.state = estado
		# Poucas torres embutidas na montanha + trecho alto de muralha.
		_torre_embutida(Vector3(lado * 24.0, 26.0, -330.0), 9.5, 24.0, false)
		_torre_embutida(Vector3(lado * 34.0, 52.0, -408.0), 11.5, 28.0, true)
		bloco(Vector3(lado * 28.0, 48.0, -342.0), Vector3(18.0, 12.0, 5.5), PEDRA)
		friso(lado * 28.0, 52.5, -339.1, 17.5)
		for k in 5:
			bloco(Vector3(lado * (21.0 + k * 3.5), 54.8, -340.0), Vector3(1.8, 1.6, 1.8), BORDA)
		for i in 4:
			var x_arc: float = lado * (16 + 11 * i)
			arco(Vector3(x_arc, 2, -329), 4.15, 16, 0.98, 4.1)
		bloco(Vector3(lado * 34, 23.6, -329), Vector3(48, 4, 5), PEDRA)
		bloco(Vector3(lado * 34, 25.6, -329), Vector3(48, 0.42, 5.2), OURO)

	# Coroa superior do Castelo emergindo no pico + dutos de fumaça da Grande Forja.
	_torre_embutida(Vector3(0, 68.0, -432.0), 21.0, 38.0, true)
	for lado in [-1, 1]:
		var ch := Vector3(lado * 12.0, 74.0, -372.0)
		bloco(ch, Vector3(3.4, 14.0, 3.4), FERRO)
		bloco(ch + Vector3.UP * 7.0, Vector3(4.2, 0.9, 4.2), OURO)
		_fumaca_leve(ch + Vector3.UP * 8.0)


func _patamares_caverna() -> void:
	# Terraços verticais escavados nos paredões rochosos (arcos profundos, escadas e luzes âmbar).
	# Paredão Oeste (x = -54, olhando para +X).
	for nivel in [16.0, 39.0, 49.0]:
		for i in 5:
			var z := -350.0 - i * 13.5
			_terraço_rocha(Vector3(-54.0, nivel, z), PI * 0.5, 11.5, 7.6, i % 2 == 0)


	# Paredão Norte / Fundo ao lado do Castelo e acima do Comércio (olhando para +Z).
	for x_p in [-40.0, -28.0, 26.0, 38.0, 50.0, 64.0, 78.0]:
		for nivel in [40.0, 50.0]:
			_terraço_rocha(Vector3(x_p, nivel, -408.0 - (6.0 if absf(x_p) < 32.0 else 0.0)), 0.0, 10.8, 7.8, int(absf(x_p)) % 4 == 0)
	# Patamares altos no fundo leste acima do Comércio (z = -399, y = 45).
	for x_l in [28.0, 42.0, 56.0]:
		_terraço_rocha(Vector3(x_l, 45.0, -399.0), 0.0, 12.0, 7.2, true)


	# Paredão Leste além das Minas (x = +108, olhando para -X).
	for nivel in [26.0, 38.0, 49.0]:
		for i in 4:
			var z := -354.0 - i * 13.0
			_terraço_rocha(Vector3(108.0, nivel, z), -PI * 0.5, 11.2, 7.5, i % 2 == 1)


func _terraço_rocha(pos: Vector3, giro_y: float, w: float, h: float, com_fogueira: bool) -> void:
	var rot := Basis(Vector3.UP, giro_y)
	var eu := Vector3(0, giro_y, 0)
	var cor_pedra := "5a524b" if rng.randf() < 0.55 else "4b4d58"
	# Plataforma saliente e fachada escavada com arcos escuros.
	bloco(pos + rot * Vector3(0, -0.45, 1.4), Vector3(w + 1.2, 0.9, 4.2), "6d6358", false, eu)
	bloco(pos + rot * Vector3(0, 0.55, 3.2), Vector3(w + 1.0, 0.95, 0.45), BORDA, false, eu)
	bloco(pos + rot * Vector3(0, h * 0.5, -1.2), Vector3(w, h, 3.2), cor_pedra, false, eu)
	bloco(pos + rot * Vector3(0, h + 0.25, -0.8), Vector3(w + 0.8, 0.55, 3.8), BORDA, false, eu)
	# Espinha recuada até a base do maciço. As mísulas sustentam a borda
	# sem prolongar a fachada sobre as janelas do nível inferior.
	var altura_base := pos.y - 8.0
	bloco(pos + rot * Vector3(0, -altura_base / 2, -2.25), Vector3(w, altura_base, 3.6), "434651", false, eu)
	for lado in [-1, 1]:
		var x: float = lado * w * 0.44
		bloco(pos + rot * Vector3(x, -1.2, 1.3), Vector3(1.35, 0.66, 4.4), BORDA, false, eu)
		bloco(pos + rot * Vector3(x, -2.75, 0.95), Vector3(1.08, 4.5, 1.1), PEDRA, false, Vector3(PI / 4, giro_y, 0))
	# Três arcos escuros com brilho âmbar profundo no interior.
	for k in [-1, 0, 1]:
		var lx: float = k * (w * 0.30)
		var aceso := rng.randf() < 0.72
		bloco(pos + rot * Vector3(lx, 2.2, 0.45), Vector3(2.2, 4.2, 0.45), FUNDO, false, eu)
		bloco(pos + rot * Vector3(lx, 4.4, 0.52), Vector3(2.7, 0.55, 0.65), BORDA, false, eu)
		if aceso:
			bloco(pos + rot * Vector3(lx, 1.9, 0.65), Vector3(1.45, 2.6, 0.16), FOGO if k != 0 else LUZ, false, eu)
	# Pontinhos de tocha no parapeito (unshaded em MultiMesh = 0 custo de luz!).
	for sx in [-w * 0.38, w * 0.38]:
		bloco(pos + rot * Vector3(sx, 1.35, 3.25), Vector3(0.24, 0.65, 0.24), FERRO, false, eu)
		bloco(pos + rot * Vector3(sx, 1.82, 3.25), Vector3(0.32, 0.42, 0.32), FOGO, false, eu)
	if com_fogueira:
		bloco(pos + rot * Vector3(0, 0.42, 1.9), Vector3(1.15, 0.36, 1.15), FERRO, false, eu)
		bloco(pos + rot * Vector3(0, 0.95, 1.9), Vector3(0.75, 0.95, 0.75), FOGO, false, eu)
		bloco(pos + rot * Vector3(0, 1.05, 1.9), Vector3(0.42, 0.65, 0.42), LUZ, false, eu)


func _pontes_e_pocos_abismo() -> void:
	# Pontes de arco cruzando o abismo abaixo da cidade + fontes azul-ciano (arte conceitual!).
	for z_ponte in [-342.0, -356.0]:
		var y_p := 17.5 if z_ponte > -350.0 else 21.5
		bloco(Vector3(-26.0, y_p, z_ponte), Vector3(26.0, 1.3, 4.2), "655d55")
		bloco(Vector3(34.0, y_p - 2.0, z_ponte), Vector3(32.0, 1.3, 4.2), "655d55")
		for lado_x: float in [-26.0, 34.0]:
			var yp: float = y_p if lado_x < 0 else y_p - 2.0
			arco(Vector3(lado_x, yp - 11.5, z_ponte), 7.5, 7.5, 1.25, 3.8, "544e4a")
			for k in range(-2, 3):
				bloco(Vector3(lado_x + k * 4.5, yp + 1.15, z_ponte + 1.85), Vector3(0.28, 0.55, 0.28), FERRO)
				bloco(Vector3(lado_x + k * 4.5, yp + 1.60, z_ponte + 1.85), Vector3(0.34, 0.42, 0.34), FOGO)

	# Poços / fontes subterrâneas com brilho azul-ciano no abismo (contraste cinematográfico!).
	for poco: Vector3 in [Vector3(-24.0, 15.0, -349.0), Vector3(26.0, 14.5, -349.0), Vector3(68.0, 18.0, -384.0)]:
		bloco(poco, Vector3(7.4, 0.8, 7.4), BORDA, false, Vector3(0, PI / 4, 0))
		bloco(poco + Vector3.UP * 0.42, Vector3(5.6, 0.22, 5.6), CIANO, false, Vector3(0, PI / 4, 0))
		bloco(poco + Vector3.UP * 0.58, Vector3(3.1, 0.24, 3.1), CIANO_LUZ, false, Vector3(0, PI / 4, 0))
		for k in 4:
			var ang := k * PI * 0.5 + 0.3
			var cr: Vector3 = poco + Vector3(cos(ang) * 2.4, 1.1, sin(ang) * 2.4)
			bloco(cr, Vector3(0.55, 1.8 + 0.5 * (k % 2), 0.55), CIANO, false, Vector3(0.18, ang, -0.15))
		luz_cor(poco + Vector3.UP * 2.8, Color("3ecbff"), 16.0, 4.2)


func _teto_e_estalactites() -> void:
	# Nervuras monumentais e estalactites bem altas (y >= 54 -> 22 m acima da cidade, zero bloqueio de câmera!).
	for z_rib in [-354.0, -372.0, -392.0]:
		bloco(Vector3(0, 62.0, z_rib), Vector3(114.0, 4.4, 4.8), "353946")
		bloco(Vector3(0, 59.6, z_rib), Vector3(114.0, 0.38, 5.0), OURO)
		for lado in [-1, 1]:
			bloco(Vector3(lado * 53.0, 46.0, z_rib), Vector3(6.2, 32.0, 5.4), "3e424f")
			bloco(Vector3(lado * 45.0, 54.0, z_rib), Vector3(11.0, 4.4, 4.6), "454957", false, Vector3(0, 0, lado * 0.55))
		# Estalactites facetadas descendo das nervuras (pontas param em y >= 53).
		for i in range(-8, 9):
			if absi(i) <= 1 and z_rib == -372.0:
				continue # Claraboia central sobre a Grande Forja!
			var sx := i * 6.4 + rng.randf_range(-1.2, 1.2)
			var comp := rng.randf_range(4.2, 9.2)
			bloco(Vector3(sx, 60.5 - comp * 0.5, z_rib + rng.randf_range(-2.4, 2.4)), Vector3(1.8, comp, 1.8), "3d3f4a", false, Vector3(0, rng.randf_range(0, TAU), 0))
			bloco(Vector3(sx, 60.5 - comp * 0.85, z_rib), Vector3(0.85, comp * 0.45, 0.85), "4f505c", false, Vector3(0, 0.7, 0))


var _mats_rocha: Array[ShaderMaterial] = []


func _material_rocha(idx: int) -> ShaderMaterial:
	if _mats_rocha.is_empty():
		for tom in ["3a3f4d", "474a57", "555259", "3e4552"]:
			var sm := ShaderMaterial.new()
			sm.shader = SHADER_ROCHA
			sm.set_shader_parameter("tex_rocha", TEX_ROCHA)
			sm.set_shader_parameter("norm_rocha", NORM_ROCHA)
			sm.set_shader_parameter("cor_base", Color(tom))
			_mats_rocha.append(sm)
	return _mats_rocha[idx % _mats_rocha.size()]


func _parede(formas: RefCounted, pos: Vector3, escala: Vector3) -> void:
	var m := MeshInstance3D.new()
	m.mesh = formas.pedra(rng.randi_range(1, 80))
	m.material_override = _material_rocha(rng.randi_range(0, 3))
	m.rotation.y = rng.randf_range(0, TAU)
	m.position = pos
	m.scale = escala
	add_child(m)


func _amostra(malha: Mesh, p: Vector3, largura: float) -> void:
	var forma := MeshInstance3D.new()
	forma.mesh = malha
	var a := malha.get_aabb()
	var fator := largura / maxf(a.size.x, a.size.z)
	forma.scale = Vector3.ONE * fator
	forma.position = p - (a.position + a.size * Vector3(0.5, 0, 0.5)) * fator
	add_child(forma)


func _torre_embutida(base: Vector3, w: float, h: float, com_coroa: bool) -> void:
	bloco(base + Vector3.UP * h * 0.5, Vector3(w, h, w), PEDRA)
	var frente := base.z + w * 0.5
	for lado in [-1, 1]:
		var quina := base + Vector3(w * 0.45 * lado, 0, w * 0.5)
		bloco(quina + Vector3.UP * h * 0.5, Vector3(w * 0.13, h, w * 0.16), BORDA)
		bloco(quina + Vector3.UP * (h * 0.52), Vector3(w * 0.19, 0.55, w * 0.30), OURO)
		losango(quina + Vector3(0, h * 0.50, w * 0.17), 0.95, OURO)
	for y in range(6, int(h - 2.5), 7):
		for j in [-1, 1]:
			var p := base + Vector3(j * w * 0.20, y, w * 0.5)
			bloco(p, Vector3(1.48, 3.6, 0.42), FUNDO)
			bloco(p + Vector3.BACK * 0.22, Vector3(0.76, 3.0, 0.16), FOGO)
			bloco(p + Vector3(0, -1.85, 0.20), Vector3(1.95, 0.32, 0.60), BORDA)
	friso(base.x, base.y + h - 1.2, frente + 0.24, w + 0.3)
	bloco(base + Vector3.UP * h, Vector3(w * 1.15, 0.95, w * 1.15), OURO)
	if com_coroa:
		for i in 6:
			var l := w * (1.10 - 0.13 * i)
			bloco(base + Vector3.UP * (h + 0.55 + i * 0.92), Vector3(l, 0.96, l), ARDOSIA)
		bloco(base + Vector3.UP * (h + 6.1), Vector3(w * 0.42, 0.42, w * 0.42), OURO)
	else:
		for j in 5:
			for lado in [-1, 1]:
				bloco(base + Vector3((j - 2.0) * w / 4.2, h + 1.0, lado * w * 0.48), Vector3(w * 0.16, 1.75, 1.15), BORDA)
				bloco(base + Vector3(lado * w * 0.48, h + 1.0, (j - 2.0) * w / 4.2), Vector3(1.15, 1.75, w * 0.16), BORDA)


func _fumaca_leve(pos: Vector3) -> void:
	var fumaca := CPUParticles3D.new()
	var forma := SphereMesh.new()
	forma.radial_segments = 6
	forma.rings = 3
	var tinta := StandardMaterial3D.new()
	tinta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tinta.vertex_color_use_as_albedo = true
	forma.material = tinta
	fumaca.mesh = forma
	fumaca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fumaca.position = pos
	fumaca.amount = 14
	fumaca.lifetime = 8.0
	fumaca.preprocess = 6.0
	fumaca.fixed_fps = 20
	fumaca.gravity = Vector3(0.42, 0, 0)
	fumaca.direction = Vector3.UP
	fumaca.spread = 12
	fumaca.initial_velocity_min = 2.0
	fumaca.initial_velocity_max = 3.2
	fumaca.scale_amount_min = 3.5
	fumaca.scale_amount_max = 6.5
	fumaca.color_ramp = Gradient.new()
	fumaca.color_ramp.colors = PackedColorArray([Color("443d4658"), Color("928a8c00")])
	add_child(fumaca)


func _cascata(base: Vector3, h: float) -> void:
	bloco(base + Vector3.UP * h * 0.5, Vector3(2.25, h, 1.2), "6297a8")
	for i in 4:
		var p := base + Vector3(rng.randf_range(-1.0, 1.0), h / 2, 0.74)
		bloco(p, Vector3(0.19, h * rng.randf_range(0.6, 1.0), 0.14), "b2d1d6")
	bloco(base, Vector3(4, 1.1, 4), "b2d1d6")
	var espuma := CPUParticles3D.new()
	var forma := BoxMesh.new()
	forma.size = Vector3(0.12, 1.96, 0.12)
	var tinta := StandardMaterial3D.new()
	tinta.albedo_color = Color("d5e2e5")
	forma.material = tinta
	espuma.mesh = forma
	espuma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	espuma.amount = 16
	espuma.fixed_fps = 24
	espuma.position = base + Vector3(0, h - 1, 0.91)
	espuma.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	espuma.emission_box_extents = Vector3(1, 0.18, 0.16)
	espuma.lifetime = sqrt(2 * h / 9.8)
	espuma.preprocess = espuma.lifetime
	espuma.direction = Vector3.DOWN
	espuma.spread = 2
	add_child(espuma)
