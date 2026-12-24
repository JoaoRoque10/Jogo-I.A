@tool
extends "res://mundo/cidade/pecas/construcao.gd"
## Grande Forja Central — coração da Cidade dos Anões dentro da montanha.
## Conecta diretamente Portão (Sul), Castelo (Norte), Casa de Dom (Oeste),
## Biblioteca (Noroeste) e Comércio/Minas (Leste).


func volume() -> void:
	# Salão monumental 44 x 40 m na cota +32 m.
	piso(0, 0, 44, 40)
	# Muretas perimetrais deixando todas as passagens livres.
	for lado in [-1, 1]:
		# Borda sul (z = +20): deixa vão de 12 m (x = -6..+6) para a rampa do Portão.
		mureta(lado * 14.0, 19.72, 16.0, 0.56)
		# Bordas oeste/leste (x = ±22): deixa vão central (z = -5..+5) e vão das rampas ao Bairro Alto (z = 12.4..18.0).
		mureta(lado * 21.72, -12.5, 0.56, 15.0)
		# O acesso começa dentro do salão. Fechar a borda sob a rampa elevada.
		mureta(lado * 21.72, 12.5, 0.56, 15.0)
	# Borda norte (z = -20): deixa vão do Castelo (x = -6..+6) e da Biblioteca (x = -19..-11).
	mureta(-20.5, -19.72, 3.0, 0.56)
	mureta(-8.5, -19.72, 5.0, 0.56)
	mureta(14.0, -19.72, 16.0, 0.56)
	# Rampa monumental para o Castelo Real (+8 m).
	rampa(Vector3(0, 0, -20), Vector3(0, 8, -38), 12)


func detalhar() -> void:
	ladrilho(0, 0, 22, 20)

	# --- NÚCLEO DA GRANDE FORJA CENTRAL (0, 0, 0) ---
	# Base octogonal elevada e canais incandescentes cruzando o piso.
	bloco(Vector3(0, 0.04, 0), Vector3(11.4, 0.08, 11.4), FERRO, false, Vector3(0, PI / 4, 0))
	bloco(Vector3(0, 0.07, 0), Vector3(10.6, 0.05, 10.6), OURO, false, Vector3(0, PI / 4, 0))
	bloco(Vector3(0, 0.09, 0), Vector3(9.6, 0.04, 9.6), PEDRA, false, Vector3(0, PI / 4, 0))

	# 4 canais rasos de metal fundido com pontes de ferro por cima (livres para caminhar).
	for ang in [0.0, PI * 0.5]:
		bloco(Vector3(0, 0.035, 0), Vector3(1.15, 0.04, 28.0), FERRO, false, Vector3(0, ang, 0))
		bloco(Vector3(0, 0.052, 0), Vector3(0.54, 0.03, 27.0), FOGO, false, Vector3(0, ang, 0))
		for d in [-12.0, -8.2, 8.2, 12.0]:
			var pos := Vector3(0, 0.08, d).rotated(Vector3.UP, ang)
			bloco(pos, Vector3(1.65, 0.07, 1.55), BORDA, false, Vector3(0, ang, 0))
			bloco(pos + Vector3.UP * 0.035, Vector3(1.70, 0.025, 0.14), OURO, false, Vector3(0, ang, 0))

	# Canal incandescente com juntas de bronze e travessas nas quatro saídas.
	for i in 4:
		var ang := PI * 0.25 + i * PI * 0.5
		for faixa in [[4.0, 1.15, FERRO], [4.0, 0.87, FOGO], [4.62, 0.10, OURO]]:
			var raio: float = faixa[0]
			var p := Vector3(0, 0.098 + raio * 0.005, raio).rotated(Vector3.UP,ang)
			bloco(p,Vector3(raio*2,0.035 if faixa[2] == FERRO else 0.05,faixa[1]),faixa[2],false,Vector3(0,ang,0))
		bloco(Vector3(0,0.14,5.55).rotated(Vector3.UP,i*PI/2),Vector3(1.6,0.05,2.1),BORDA,false,Vector3(0,i*PI/2,0))

	# Travessas estreitas e aros de ferro sobre o canal. A base fica livre.
	for i in 4:
		var ang := i * PI/2
		for j in [-1, 1]:
			for d in [4.93,5.6,6.27]:
				bloco(Vector3(j*0.56,0.173,d).rotated(Vector3.UP,ang),Vector3(0.09,0.024,0.11),FERRO,false,Vector3(0,ang,0))
		for j in 3:
			bloco(Vector3(0,0.087,9.8+j*0.56).rotated(Vector3.UP,ang),Vector3(1.06,0.055,0.12),FERRO,false,Vector3(0,ang,0))

	# Grande Cadinho / Fornalha Central com 4 bocas acesas.
	bloco(Vector3(0, 0.55, 0), Vector3(4.6, 1.1, 4.6), PEDRA, true)
	bloco(Vector3(0, 1.16, 0), Vector3(5.0, 0.16, 5.0), OURO)
	bloco(Vector3(0, 2.25, 0), Vector3(3.6, 2.1, 3.6), FERRO, true)
	bloco(Vector3(0, 3.36, 0), Vector3(4.2, 0.24, 4.2), BORDA)
	bloco(Vector3(0, 3.52, 0), Vector3(4.35, 0.12, 4.35), OURO)
	# Tampa de pedra lavrada, encaixada na moldura de bronze.
	bloco(Vector3(0,3.62,0),Vector3(4.18,0.12,4.18),BORDA)
	bloco(Vector3(0,3.69,0),Vector3(2.7,0.036,2.7),FERRO,false,Vector3(0,PI/4,0))
	bloco(Vector3(0,3.71,0),Vector3(2.51,0.036,2.51),PEDRA,false,Vector3(0,PI/4,0))
	for i in 4:
		var ang := i * PI * 0.5
		var dir := Vector3(sin(ang), 0, cos(ang))
		var rot := Vector3(0,ang,0)
		for faixa in [0.24,0.94]:
			bloco(dir*2.31+Vector3.UP*faixa,Vector3(4.62,0.10,0.13),FERRO,false,rot)
		for j in 7:
			var rebite := Vector3((j-3)*0.56,3.34,2.11).rotated(Vector3.UP,ang)
			bloco(rebite,Vector3(0.135,0.135,0.08),OURO,false,Vector3(0,ang,PI*0.25))
		for lado in [-1,1]:
			var coluna := Vector3(1.61*lado,2.2,1.85).rotated(Vector3.UP,ang)
			bloco(coluna,Vector3(0.35,1.94,0.32),BORDA,false,rot)
			for altura in [-0.81,0.81]:
				bloco(coluna+Vector3.UP*altura,Vector3(0.42,0.2,0.42),OURO,false,rot)
		# Boca de fogo em cada face do cadinho central.
		bloco(dir * 1.84 + Vector3.UP * 2.05, Vector3(1.9, 1.65, 0.18), FUNDO, false, Vector3(0, ang, 0))
		bloco(dir * 1.92 + Vector3.UP * 1.85, Vector3(1.55, 1.25, 0.14), "ff5c1b", false, Vector3(0, ang, 0))
		for k in 3:
			var dx := (k - 1) * 0.44
			var off := dir * 2.0 + dir.cross(Vector3.UP) * dx
			bloco(off + Vector3.UP * 1.95, Vector3(0.28, 1.1 + 0.25 * (1 - absi(k - 1)), 0.18), LUZ if k == 1 else FOGO, false, Vector3(0, ang, 0))
		for g in 4:
			var gx := (g - 1.5) * 0.44
			bloco(dir * 2.08 + dir.cross(Vector3.UP) * gx + Vector3.UP * 2.05, Vector3(0.08, 1.68, 0.08), FERRO, false, Vector3(0, ang, 0))
		# Losango dourado acima de cada boca.
		bloco(dir * 2.15 + Vector3.UP * 3.03, Vector3(0.61,0.61,0.13), OURO,false,Vector3(0,ang,PI/4))
		bloco(dir * 2.24 + Vector3.UP * 3.03, Vector3(0.39,0.39,0.08), FERRO,false,Vector3(0,ang,PI/4))
	luz(Vector3(0, 5.4, 0), 16.0, 8.0)

	# Coifa alta para liberar a vista até o castelo.
	corte = 6.0
	for k in 4:
		var l := 5.8 - k * 0.72
		bloco(Vector3(0, 16.6 + k * 0.85, 0), Vector3(l, 0.82, l), FERRO if k % 2 == 0 else ARDOSIA)
		if k == 0 or k == 3:
			bloco(Vector3(0, 16.3 + k * 0.85, 0), Vector3(l + 0.25, 0.14, l + 0.25), OURO)
	bloco(Vector3(0, 24.5, 0), Vector3(3.1, 10.5, 3.1), FERRO)
	corte = INF

	# Reflexo da fornalha na base de cada pilar.
	for lado in [-1,1]:
		luz(Vector3(lado*4.4,1.45,0),6.2,3.8)
	# 4 Pilares monumentais da Grande Forja com contrafortes, estandartes e braseiros.
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			var px: float = sx * 8.4
			var pz: float = sz * 8.4
			pilar(px, pz, 17.2, 1.75)
			for h in [1.15, 9.95, 15.3]:
				bloco(Vector3(px,h,pz),Vector3(2.16,0.38,2.16),FERRO)
				bloco(Vector3(px,h+0.22,pz),Vector3(2.22,0.10,2.22),OURO)
			bloco(Vector3(px, 6.2, pz), Vector3(2.2, 0.3, 2.2), OURO)
			estandarte(Vector3(px, 7.2, pz + 1.15))
			for altura in [2.0,3.0,4.0,10.8,11.8,12.8,13.8,14.8]:
				losango(Vector3(px,altura,pz+0.90),0.69,FERRO)
				losango(Vector3(px,altura,pz+0.97),0.46,BORDA)
			braseiro(Vector3(sx * 6.4, 0, sz * 6.4))
			# Arco diagonal ligando cada pilar à coifa central.
			corte = 10.0
			bloco(Vector3(sx * 4.5, 16.6, sz * 4.5), Vector3(1.1, 1.2, 8.8), BORDA, false, Vector3(0, sx * sz * PI * 0.25, 0))
			corte = INF

	# 4 Bigornas de trabalho dispostas ao redor da Grande Forja.
	for pos in [Vector2(-10.8, 4.8), Vector2(10.8, 4.8), Vector2(-10.8, -5.2), Vector2(10.8, -5.2)]:
		_bigorna(pos.x, pos.y)

	# Bancadas de moldes e ferramentas de ferreiro (reaproveitando peças KayKit + Inferno).
	_balcao(-12.2, 10.2, true)
	_balcao(12.2, 10.2, false)
	adereco(preload("res://mundo/assets/kaykit/hammer_common.glb"), Vector3(-11.5, 1.04, 10.1), 1.32, 0.9, true)
	adereco(preload("res://mundo/assets/kaykit/hammer_rare.glb"), Vector3(-13.1, 1.04, 10.2), 1.35, -0.5, true)
	adereco(preload("res://mundo/assets/kaykit/bucket.glb"), Vector3(-10.2, 1.04, 10.3), 0.96, 0.4)
	adereco(preload("res://mundo/assets/kaykit/axeDouble_common.glb"), Vector3(13.2, 1.04, 10.2), 1.25, 0.7, true)
	adereco(preload("res://mundo/assets/kaykit/shield_rare.glb"), Vector3(10.5, 1.04, 10.1), 1.15, -0.3, true)
	adereco(preload("res://mundo/assets/kaykit/weaponRack.glb"), Vector3(-16.6, 0.0, -9.8), 1.08, 0.45, false, true)
	adereco(preload("res://mundo/assets/kaykit/weaponRack.glb"), Vector3(17.8, 0.0, -9.8), 1.08, -0.45, false, true)
	adereco(preload("res://mundo/assets/kaykit/crateDark.glb"), Vector3(-16.4, 0.0, 9.6), 1.02, 0.25, false, true)
	adereco(preload("res://mundo/assets/kaykit/lootSackA.glb"), Vector3(-15.2, 0.0, 10.3), 1.12, -0.4)
	adereco(preload("res://mundo/assets/kaykit/crateDark.glb"), Vector3(16.4, 0.0, 9.6), 1.02, -0.3, false, true)
	adereco(preload("res://mundo/assets/kaykit/lootSackB.glb"), Vector3(15.2, 0.0, 10.3), 1.12, 0.5)
	# Engrenagens gigantes anãs, colunas monumentais e braseiros 3D na Grande Forja!
	adereco(preload("res://mundo/assets/inferno/Gear_001.glb"), Vector3(13.0, 6.20, -17.94), 0.25, 0.0)
	adereco(preload("res://mundo/assets/inferno/Gear_002.glb"), Vector3(15.16, 6.28, -17.97), 0.22, 0.0)
	adereco(preload("res://mundo/assets/inferno/Brazier_002.glb"), Vector3(-6.2, 0.0, 18.4), 0.78, 0.0, false, true)
	adereco(preload("res://mundo/assets/inferno/Brazier_002.glb"), Vector3(6.2, 0.0, 18.4), 0.78, 0.0, false, true)
	adereco(preload("res://mundo/assets/inferno/ColumnBig_001.glb"), Vector3(-18.2, 0.0, -17.2), 0.85, 0.0, false, true)
	adereco(preload("res://mundo/assets/inferno/ColumnBig_001.glb"), Vector3(18.2, 0.0, -17.2), 0.85, 0.0, false, true)
	# Os eixos entram na parede, acima da boca da fornalha.
	for eixo in [Vector2(13.0, 7.47), Vector2(15.16, 7.08)]:
		bloco(Vector3(eixo.x,eixo.y,-18),Vector3(0.38,0.38,1.45),FERRO)
		losango(Vector3(eixo.x,eixo.y,-17.24),0.30,OURO)
	for lado in [-1,1]:
		chama(Vector3(6.2*lado,2.43,18.4),3.3)
	adereco(preload("res://mundo/assets/kaykit/banner.glb"), Vector3(-18.8, 0.0, 6.2), 1.25, PI * 0.5)
	adereco(preload("res://mundo/assets/kaykit/banner.glb"), Vector3(18.8, 0.0, 6.2), 1.25, -PI * 0.5)
	# Bacia de têmpera azul-ciano perto do pórtico oeste/biblioteca + gemas 3D.
	var bacia := Vector3(-14.6, 0.0, -12.6)
	bloco(bacia + Vector3(0, 0.46, 0), Vector3(2.8, 0.92, 2.8), BORDA, true, Vector3(0, PI / 4, 0))
	bloco(bacia + Vector3(0, 0.88, 0), Vector3(2.1, 0.14, 2.1), CIANO, false, Vector3(0, PI / 4, 0))
	bloco(bacia + Vector3(0, 0.96, 0), Vector3(1.1, 0.12, 1.1), CIANO_LUZ, false, Vector3(0, PI / 4, 0))
	adereco(preload("res://mundo/assets/inferno/Gem_002.glb"), bacia + Vector3(0.0, 0.92, 0.0), 0.55, 0.4)
	# Aro de bronze, base escalonada e remates de canto no tanque de têmpera.
	for i in 4:
		var ang := PI/4 + i*PI/2
		var rot := Vector3(0,ang,0)
		bloco(bacia + Vector3(0,0.24,1.38).rotated(Vector3.UP,ang), Vector3(2.84,0.24,0.12), FERRO,false,rot)
		bloco(bacia + Vector3(0,0.94,1.23).rotated(Vector3.UP,ang), Vector3(2.78,0.18,0.34), FERRO,false,rot)
		bloco(bacia + Vector3(0,1.04,1.12).rotated(Vector3.UP,ang), Vector3(2.25,0.06,0.085), OURO,false,rot)
		bloco(bacia + Vector3(1.22,1.06,1.22).rotated(Vector3.UP,ang),Vector3(0.30,0.10,0.30), OURO)
	luz_cor(bacia + Vector3.UP * 1.9, Color("44d2ff"), 6.8, 2.3)
	for i in 4:
		bloco(Vector3(10.6 + i * 0.56, 1.12, 10.2), Vector3(0.42, 0.24, 0.92), OURO if i % 2 == 0 else FERRO)
	luz(Vector3(-12.2, 3.1, 9.4), 6.2, 2.4)
	luz(Vector3(12.2, 3.1, 9.4), 6.2, 2.4)

	# Grande Fornalha de Parede no quadrante nordeste (encostada na rocha, z = -18.5).
	bloco(Vector3(14.0, 4.5, -19.2), Vector3(16.0, 9.0, 1.2), PEDRA, true)
	cantaria(14.0, -18.52, 16.0, 9.0)
	friso(14.0, 7.9, -18.3, 16.0)
	_fornalha_parede(14.0, -17.3)
	for lado in [-1, 1]:
		pilar(14.0 + lado * 6.8, -17.6, 9.2, 1.45)

	# --- PÓRTICOS ESCULPIDOS INDICANDO OS CAMINHOS A PARTIR DA GRANDE FORJA ---
	# Pórtico Oeste (para Bairro Residencial / Casa de Dom) e Leste (Comércio / Minas).
	for lado in [-1, 1]:
		var x_p: float = lado * 20.4
		for sz in [-5.8, 5.8]:
			pilar(x_p, sz, 9.4, 1.55)
			braseiro(Vector3(x_p - lado * 1.4, 0, sz * 0.92))
		corte = 8.0
		bloco(Vector3(x_p, 8.6, 0), Vector3(1.6, 1.7, 13.0), PEDRA)
		bloco(Vector3(x_p, 7.75, 0), Vector3(1.8, 0.25, 13.2), OURO)
		losango(Vector3(x_p - lado * 0.95, 8.6, 0), 1.05, OURO)
		corte = INF
		# Faixas douradas no piso guiando para Oeste e Leste.
		for j in 3:
			bloco(Vector3(lado * (11.5 + j * 3.2), 0.036, 0), Vector3(1.45, 0.03, 1.45), OURO, false, Vector3(0, PI / 4, 0))

	# Pórtico Noroeste (para Biblioteca em x = -15, z = -20).
	for sx in [-18.8, -11.2]:
		pilar(sx, -18.8, 4.5, 1.25)
	bloco(Vector3(-15.0, 4.35, -18.8), Vector3(9.0, 1.0, 1.3), PEDRA)
	friso(-15.0, 4.35, -18.0, 8.6)
	braseiro(Vector3(-18.6, 0, -17.2))

	# A espinha física continua lisa. Cada espelho cobre só a altura de um passo.
	for i in 48:
		var h := (i + 1) / 6.0
		var z_degrau := -20.0 - (i + 0.5) * 0.375
		bloco(Vector3(0,h-0.1,z_degrau),Vector3(11.12,0.2,0.37),PEDRA if i%2 else "64626a")
		for lado in [-1,1]:
			bloco(Vector3(lado*4.0,h-0.073,z_degrau),Vector3(0.17,0.16,0.37),OURO)
	# Braseiros ao longo da rampa norte para o Castelo Real.
	for lado in [-1, 1]:
		bloco(Vector3(lado * 5.2, 0.025, 13.5), Vector3(0.14, 0.024, 13.0), OURO)
		for n in [2, 10, 18]:
			braseiro(Vector3(5.64 * lado, n * 8.0 / 18.0 + 1.28, -20 - n))

	# Laterais monumentais subindo da ponte ao salão da Grande Forja.
	for lado in [-1, 1]:
		for i in 4:
			var z := 22 + i * 4
			var y := (4 - i) * 1.0
			bloco(Vector3(lado * 6.5, -y + 2.0, z), Vector3(1.85, 5.8, 3.91), PEDRA)
			bloco(Vector3(lado * 6.5, -y + 4.96, z), Vector3(2.02, 0.18, 3.98), OURO)
			if i % 2 == 1:
				braseiro(Vector3(lado * 6.5, -y + 5.1, z))


func _fornalha_parede(x: float, z: float) -> void:
	var p := Vector3(x, 0, z)
	bloco(p + Vector3(0, 3.2, -0.7), Vector3(7.4, 6.4, 2.8), FERRO, true)
	arco(p + Vector3(0, 0, 0.9), 2.35, 2.6, 0.68, 1.0, BORDA)
	arco(p + Vector3(0, 0, 1.3), 2.15, 2.6, 0.24, 0.3, OURO)
	bloco(p + Vector3(0, 1.9, 0.8), Vector3(4.5, 3.8, 0.22), FUNDO)
	bloco(p + Vector3(0, 1.35, 0.95), Vector3(4.0, 2.6, 0.16), "ff5c1b")
	for i in 7:
		var v := p + Vector3((i - 3) * 0.52, 1.2, 1.15)
		bloco(v, Vector3(0.48, 2.2 + 0.7 * sin(i * 1.5), 0.28), FOGO, false, Vector3(0, 0, 0.12))
		bloco(v + Vector3(0, -0.35, 0.14), Vector3(0.42, 1.6, 0.28), LUZ)
		bloco(p + Vector3((i - 3) * 0.62, 1.9, 1.5), Vector3(0.10, 3.8, 0.12), FERRO)
	bloco(p + Vector3(0, 0.32, 1.45), Vector3(6.2, 0.64, 1.4), FERRO, true)
	bloco(p + Vector3(0, 0.66, 1.6), Vector3(4.2, 0.08, 0.78), FOGO)
	for i in 5:
		chama(p + Vector3((i-2)*0.72,1.35,1.34),4.5)
	luz(p + Vector3(0, 2.8, 2.8), 9.5, 4.6)


func _bigorna(x: float, z: float) -> void:
	var p := Vector3(x, 0, z)
	bloco(p + Vector3.UP * 0.38, Vector3(1.12, 0.76, 1.12), MADEIRA, true)
	for y in [0.15, 0.64, 0.78]:
		bloco(p + Vector3.UP * y, Vector3(1.20, 0.12, 1.18), FERRO)
	bloco(p + Vector3.UP * 1.01, Vector3(0.64, 0.42, 0.62), FERRO)
	bloco(p + Vector3.UP * 1.32, Vector3(1.84, 0.27, 0.72), ARDOSIA)
	bloco(p + Vector3.UP * 1.46, Vector3(1.85, 0.07, 0.74), BORDA)
	bloco(p + Vector3(1.08, 1.39, 0), Vector3(0.52, 0.16, 0.38), BORDA)


func _balcao(x: float, z: float, moldes: bool) -> void:
	var p := Vector3(x, 0, z)
	bloco(p + Vector3.UP * 0.49, Vector3(5.0, 0.98, 1.58), MADEIRA, true)
	bloco(p + Vector3.UP * 0.97, Vector3(5.08, 0.13, 1.68), FERRO)
	for lado in [-1, 1]:
		bloco(p + Vector3(lado * 2.28, 0.5, 0), Vector3(0.14, 1.02, 1.66), OURO)
	if moldes:
		for i in 3:
			var centro := p + Vector3((i - 1) * 1.54, 1.12, 0)
			bloco(centro, Vector3(1.20, 0.16, 1.40), BORDA)
			bloco(centro + Vector3.UP * 0.1, Vector3(0.20, 0.045, 1.18), FUNDO)
			bloco(centro + Vector3(0, 0.1, 0.22), Vector3(0.86, 0.05, 0.14), FUNDO)
