@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Bairro Alto Superior da Cidade dos Anões (+6 m acima da Grande Forja, world y = 38 m):
## rampas de subida, ponte panorâmica sobre a forja, passarelas elevadas e 7 novas casas anãs.


func volume() -> void:
	# --- RAMPAS DE SUBIDA (Oeste e Leste no lado sul da Grande Forja, y = 0 -> +6) ---
	rampa(Vector3(-14.0, 0.0, 15.2), Vector3(-23.0, 6.0, 15.2), 5.2)
	rampa(Vector3(14.0, 0.0, 15.2), Vector3(23.0, 6.0, 15.2), 5.2)

	# --- TERRAÇO ALTO OESTE (acima do lado sul da Casa de Dom) ---
	piso(-34.0, 17.25, 22.0, 12.5, 6.0)
	mureta(-34.0, 23.25, 22.0, 0.5, 6.0)
	mureta(-44.75, 17.25, 0.5, 12.5, 6.0)
	mureta(-31.5, 11.25, 17.0, 0.5, 6.0)

	# --- PASSARELA ALTA OESTE (contornando atrás da Casa de Dom até o Bairro Noroeste) ---
	piso(-42.5, -2.5, 6.0, 28.0, 6.0)
	mureta(-45.25, -2.5, 0.5, 28.0, 6.0)
	mureta(-39.75, -2.25, 0.5, 27.0, 6.0)

	# --- TERRAÇO ALTO NOROESTE (acima/ao lado da Biblioteca, ligando ao Castelo!) ---
	piso(-32.0, -21.5, 24.0, 12.0, 6.0)
	mureta(-32.0, -27.25, 24.0, 0.5, 6.0)
	mureta(-43.75, -21.5, 0.5, 12.0, 6.0)
	mureta(-30.0, -15.75, 20.0, 0.5, 6.0)
	# Passarela curta ligando o Bairro Alto Noroeste direto à esplanada do Castelo (+8 m)!
	mureta(-20.25, -18.5, 0.5, 6, 6)
	mureta(-44.75, -16.25, 1.5, 0.5, 6)
	mureta(47.25, -16.25, 2.5, 0.5, 6)
	mureta(47.5, 11.25, 2, 0.5, 6)
	mureta(45.75, -20, 0.5, 7, 6)
	for lado in [-1,1]:
		mureta(lado*23.25, 11.9, 0.5, 1.8, 6)
	piso(-15.25, -24.5, 9.5, 6, 6)
	mureta(-15.25, -21.75, 9.5, 0.5, 6)
	mureta(-10.75, -24.5, 0.5, 6, 6)
	mureta(-17.75, -27.25, 4.5, 0.5, 6)
	rampa(Vector3(-13, 6, -27.5), Vector3(-13, 8, -38), 5.0)

	# --- TERRAÇO ALTO LESTE (acima do lado sul do Comércio) ---
	piso(35.0, 17.25, 24.0, 12.5, 6.0)
	mureta(35.0, 23.25, 24.0, 0.5, 6.0)
	mureta(46.75, 17.25, 0.5, 12.5, 6.0)
	mureta(33.0, 11.25, 20.0, 0.5, 6.0)

	# --- PASSARELA ALTA LESTE & GALERIA NORTE-LESTE (acima das bancas do Comércio) ---
	piso(45.5, -2.5, 6.0, 28.0, 6.0)
	mureta(48.25, -2.5, 0.5, 28.0, 6.0)
	mureta(42.75, -1.25, 0.5, 25.0, 6.0)
	piso(34.0, -18.5, 24.0, 10.0, 6.0)
	mureta(34.0, -23.25, 24.0, 0.5, 6.0)
	mureta(22.25, -18.5, 0.5, 10.0, 6.0)
	mureta(32.5, -13.75, 21.0, 0.5, 6.0)

	# --- PONTE PANORÂMICA ALTA SUL (cruza por cima da entrada da Grande Forja!) ---
	corte = 22.0
	piso(0.0, 20.65, 46.0, 5.7, 6.0)
	mureta(0.0, 23.25, 46.0, 0.45, 6.0)
	mureta(0.0, 18.05, 46.0, 0.45, 6.0)
	corte = INF


func detalhar() -> void:
	# Ladrilhos e guias douradas nos terraços superiores.
	ladrilho(-34.0, 16.5, 11, 5, 2.0, 6.0)
	ladrilho(-32.0, -21.5, 12, 6, 2.0, 6.0)
	ladrilho(35.0, 16.5, 12, 5, 2.0, 6.0)
	ladrilho(34.0, -18.5, 12, 5, 2.0, 6.0)
	ladrilho(-42.5, -2.5, 3, 14, 2.0, 6.0)
	ladrilho(45.5, -2.5, 3, 14, 2.0, 6.0)

	# Ponte panorâmica detalhada com arcos inferiores e braseiros.
	corte = 22.0
	ladrilho(0.0, 20.65, 23, 2, 2.0, 6.0)
	# Coroas a 5,45 m, dentro da laje (4,96 a 6 m). O arco central mais
	# aberto preserva a largura da rampa de chegada à altura da cabeça.
	for sx in [-14.0, 0.0, 14.0]:
		var raio := 7.5 if sx == 0.0 else 4.8
		arco(Vector3(sx, 3.2 - raio, 20.65), raio, 1.4, 0.85, 4.6, BORDA)
		bloco(Vector3(sx, 6.05, 20.65), Vector3(1.6, 0.04, 1.6), OURO, false, Vector3(0, PI * 0.25, 0))
	for bx in [-16.0, -6.0, 6.0, 16.0]:
		braseiro(Vector3(bx, 6.0, 18.05))
	corte = INF

	# Pedra de remate e medalhões de bronze ao longo da travessia.
	for lado in [-1,1]:
		for i in 23:
			var pos := Vector3((i-11)*2,7.2,20.65 + lado*2.6)
			bloco(pos, Vector3(1.97,0.13,0.58), "74706a" if i%2 else BORDA)
			losango(pos+Vector3(0,-0.6,-lado*0.25),0.47,OURO)
			losango(pos+Vector3(0,-0.6,-lado*0.32),0.30,FERRO)
	# --- 7 NOVAS CASAS ANÃS TEXTURIZADAS NO BAIRRO ALTO ---
	# 1-2. Duas casas anãs no Terraço Alto Sul-Oeste olhando para o norte (para a Grande Forja).
	_casa_ana(Vector3(-30.0, 6.0, 19.2), PI, 6.8, 4.6, "565c68", "924132")
	_casa_ana(Vector3(-39.5, 6.0, 19.2), PI, 7.2, 5.0, "515664", "345466")
	# 3-4. Duas casas anãs no Bairro Alto Noroeste (acima da Biblioteca/Casa de Dom).
	_casa_ana(Vector3(-38.0, 6.0, -24.5), 0.0, 7.4, 5.2, "5b5860", "8c5634")
	_casa_ana(Vector3(-28.0, 6.0, -24.5), 0.0, 6.6, 4.8, "4f5563", "355b52")
	# 5-6. Duas casas anãs no Terraço Alto Sul-Leste (acima do Comércio).
	_casa_ana(Vector3(31.0, 6.0, 19.2), PI, 7.0, 4.8, "565a66", "7e3c32")
	_casa_ana(Vector3(41.0, 6.0, 19.2), PI, 6.8, 4.6, "505561", "445b68")
	# 7. Casa de vigia / residência alta no Terraço Norte-Leste (olhando sobre o Comércio e Minas).
	_casa_ana(Vector3(34.0, 6.0, -20.8), 0.0, 8.2, 5.4, "595c68", "966335")

	# Colunas monumentais e braseiros ao longo das passarelas altas.
	for pz in [-10.0, 2.0]:
		pilar(-42.5, pz, 4.8, 0.9, false)
		braseiro(Vector3(-39.8, 6.0, pz))
		pilar(45.5, pz, 4.8, 0.9, false)
		braseiro(Vector3(42.8, 6.0, pz))
	braseiro(Vector3(-25.0, 6.0, 12.2))
	braseiro(Vector3(25.0, 6.0, 12.2))
	braseiro(Vector3(-22.0, 6.0, -16.8))
	braseiro(Vector3(24.0, 6.0, -14.8))

	# Adereços 3D no Bairro Alto (bancos, tochas, barris, caixotes).
	adereco(preload("res://mundo/assets/kaykit/bench.glb"), Vector3(-34.5, 6.0, 13.0), 1.15, 0.0, false, true)
	adereco(preload("res://mundo/assets/kaykit/bench.glb"), Vector3(36.0, 6.0, 13.0), 1.15, 0.0, false, true)
	adereco(preload("res://mundo/assets/kaykit/barrelDark.glb"), Vector3(-28.0, 6.0, 22.4), 1.05, 0.4, false, true)
	adereco(preload("res://mundo/assets/kaykit/crateDark.glb"), Vector3(30.2, 6.0, 22.4), 1.0, -0.2, false, true)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(-24.0, 6.0, -21.5), 1.15, 0.0)
	adereco(preload("res://mundo/assets/kaykit/torch.glb"), Vector3(26.0, 6.0, -18.5), 1.15, 0.0)


func _casa_ana(pos: Vector3, giro_y: float, w: float, h: float, cor_parede: String, cor_estandarte: String) -> void:
	var rot := Basis(Vector3.UP, giro_y)
	var eu := Vector3(0, giro_y, 0)
	var d := 4.4
	# Corpo principal sólido de cantaria texturizada.
	bloco(pos + rot * Vector3(0, h * 0.5, 0), Vector3(w, h, d), cor_parede, true, eu)
	# Base de pedra reforçada e friso superior de bronze/ouro.
	bloco(pos + rot * Vector3(0, 0.45, 0), Vector3(w + 0.28, 0.90, d + 0.28), BORDA, false, eu)
	bloco(pos + rot * Vector3(0, h - 0.35, 0), Vector3(w + 0.34, 0.36, d + 0.34), FERRO, false, eu)
	bloco(pos + rot * Vector3(0, h - 0.16, 0), Vector3(w + 0.40, 0.14, d + 0.40), OURO, false, eu)
	# Pilares nas quinas frontais.
	for sx in [-w * 0.48, w * 0.48]:
		bloco(pos + rot * Vector3(sx, h * 0.5, d * 0.48), Vector3(0.55, h + 0.2, 0.55), BORDA, false, eu)
	# Porta de carvalho com arco esculpido e janelas quentes acesas.
	bloco(pos + rot * Vector3(0, 1.35, d * 0.5 + 0.06), Vector3(1.55, 2.55, 0.16), MADEIRA, false, eu)
	bloco(pos + rot * Vector3(0, 2.75, d * 0.5 + 0.12), Vector3(2.1, 0.34, 0.34), OURO, false, eu)
	for sx in [-w * 0.30, w * 0.30]:
		bloco(pos + rot * Vector3(sx, h * 0.54, d * 0.5 + 0.08), Vector3(1.05, 1.45, 0.16), FERRO, false, eu)
		bloco(pos + rot * Vector3(sx, h * 0.54, d * 0.5 + 0.14), Vector3(0.76, 1.15, 0.10), FOGO, false, eu)
	# Estandarte colorido da família na fachada.
	bloco(pos + rot * Vector3(0, h * 0.72, d * 0.5 + 0.16), Vector3(0.95, 1.55, 0.08), cor_estandarte, false, eu)
	bloco(pos + rot * Vector3(0, h * 0.72, d * 0.5 + 0.22), Vector3(0.36, 0.36, 0.06), OURO, false, Vector3(0, giro_y, PI * 0.25))
	# Um volume acompanha o beiral e outro a chaminé, sem vedar a rua.
	limites_lente.append(AABB(pos + Vector3(-w/2 - 0.3,h,-d/2 - 0.3), Vector3(w+0.6,1.93,d+0.6)))
	var topo := pos + rot * Vector3(w * 0.28, h + 2.2, -d * 0.18)
	limites_lente.append(AABB(topo - Vector3(0.53,1.1,0.53),Vector3(1.06,2.32,1.06)))
	# Telhado escalonado de ardósia anã + chaminé.
	for k in 3:
		var fw := w + 0.6 - k * 1.1
		var fd := d + 0.6 - k * 0.85
		bloco(pos + rot * Vector3(0, h + 0.35 + k * 0.62, 0), Vector3(fw, 0.64, fd), ARDOSIA, false, eu)
	bloco(pos + rot * Vector3(w * 0.28, h + 2.2, -d * 0.18), Vector3(0.85, 2.2, 0.85), FERRO, false, eu)
	bloco(pos + rot * Vector3(w * 0.28, h + 3.3, -d * 0.18), Vector3(1.05, 0.22, 1.05), OURO, false, eu)
