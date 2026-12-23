extends Node3D
## Habitantes genéricos da Cidade dos Anões (Bairro Inferior, Bairro Alto e 3 Lojas)
## com rotinas leves, lojas 100% funcionais (Armas, Comida, Botica/Mineração).

const BARBARO := preload("res://jogo/modelos/Barbarian.glb")
const MARTELO := preload("res://mundo/assets/kaykit/hammer_common.glb")

const DEFS := [
	{
		"id": "mestre_forja",
		"nome": "Mestre Borin",
		"cargo": "Mestre da Grande Forja",
		"retrato": "dom",
		"cor": "d89452",
		"barba": "e5dfd2",
		"martelo": true,
		"pos": Vector3(0.0, 32.0, -361.0),
		"rotina": [Vector3(0.0, 32.0, -361.0), Vector3(-11.0, 32.0, -358.0)],
		"olhar": Vector3(0.0, 32.0, -368.0),
	},
	{
		"id": "aprendiz_forja",
		"nome": "Ferreiro da Forja",
		"cargo": "Artesão Anão",
		"retrato": "irmao",
		"cor": "987b64",
		"barba": "8a6240",
		"martelo": true,
		"pos": Vector3(9.2, 32.0, -363.2),
		"rotina": [Vector3(9.2, 32.0, -363.2), Vector3(9.2, 32.0, -372.8)],
		"olhar": Vector3(10.8, 32.0, -363.2),
	},
	{
		"id": "dom_cidade",
		"nome": "Dom",
		"cargo": "Bairro Residencial Oeste",
		"retrato": "dom",
		"cor": "ffd279",
		"barba": "dfd5c0",
		"martelo": true,
		"pos": Vector3(-35.2, 32.0, -369.2),
		"rotina": [Vector3(-35.2, 32.0, -369.2), Vector3(-34.6, 32.0, -365.0)],
		"olhar": Vector3(-32.8, 32.0, -370.2),
	},
	{
		"id": "irmao_cidade",
		"nome": "Familiar de Dom",
		"cargo": "Morador Anão",
		"retrato": "irmao",
		"cor": "82caff",
		"barba": "c8c2b6",
		"martelo": false,
		"pos": Vector3(-37.2, 32.0, -370.5),
		"rotina": [Vector3(-37.2, 32.0, -370.5), Vector3(-37.2, 32.0, -368.5)],
		"olhar": Vector3(-33.0, 32.0, -370.5),
	},
	# --- AS 3 LOJAS DISTINTAS DO COMÉRCIO ---
	{
		"id": "armeiro",
		"nome": "Dain · Armas & Armaduras",
		"cargo": "Forja do Armeiro (Loja 1)",
		"retrato": "dom",
		"cor": "9a5d48",
		"barba": "d4cec2",
		"martelo": true,
		"pos": Vector3(28.0, 32.0, -371.5),
		"rotina": [],
		"olhar": Vector3(28.0, 32.0, -366.0),
	},
	{
		"id": "cozinheira",
		"nome": "Helga · Comida & Taverna",
		"cargo": "Cozinha da Montanha (Loja 2)",
		"retrato": "d",
		"cor": "c9594a",
		"barba": "e8d4b4",
		"martelo": false,
		"pos": Vector3(36.0, 32.0, -371.5),
		"rotina": [],
		"olhar": Vector3(36.0, 32.0, -366.0),
	},
	{
		"id": "botica",
		"nome": "Orin · Botica & Lapidaria",
		"cargo": "Alquimia, Gemas & Mineração (Loja 3)",
		"retrato": "irmao",
		"cor": "56b0c4",
		"barba": "ece4d5",
		"martelo": false,
		"pos": Vector3(44.0, 32.0, -371.5),
		"rotina": [],
		"olhar": Vector3(44.0, 32.0, -366.0),
	},
	{
		"id": "escriba",
		"nome": "Escriba Anão",
		"cargo": "Guardião da Biblioteca",
		"retrato": "irmao",
		"cor": "7d97bf",
		"barba": "f0ece2",
		"martelo": false,
		"pos": Vector3(-15.0, 32.0, -393.8),
		"rotina": [Vector3(-15.0, 32.0, -393.8), Vector3(-13.2, 32.0, -392.4)],
		"olhar": Vector3(-15.0, 32.0, -395.5),
	},
	{
		"id": "capataz",
		"nome": "Capataz das Minas",
		"cargo": "Acesso às Dungeons & Mineração",
		"retrato": "dom",
		"cor": "c88a48",
		"barba": "d7cfc0",
		"martelo": true,
		"pos": Vector3(79.8, 24.0, -368.0),
		"rotina": [],
		"olhar": Vector3(88.0, 24.0, -368.0),
	},
	{
		"id": "guarda_esq",
		"nome": "Guarda Real",
		"cargo": "Guarda do Castelo",
		"retrato": "astolfo",
		"cor": "d9be78",
		"barba": "e0d9cc",
		"martelo": true,
		"pos": Vector3(-3.8, 40.0, -408.6),
		"rotina": [],
		"olhar": Vector3(0.0, 40.0, -400.0),
	},
	{
		"id": "guarda_dir",
		"nome": "Guarda Real",
		"cargo": "Guarda do Castelo",
		"retrato": "astolfo",
		"cor": "d9be78",
		"barba": "e0d9cc",
		"martelo": true,
		"pos": Vector3(3.8, 40.0, -408.6),
		"rotina": [],
		"olhar": Vector3(0.0, 40.0, -400.0),
	},
	# Moradores genéricos circulando no novo Bairro Alto Superior (+6 m)!
	{
		"id": "morador_alto_oeste",
		"nome": "Morador Anão",
		"cargo": "Bairro Alto Oeste",
		"retrato": "irmao",
		"cor": "8f8c7a",
		"barba": "d6d1c6",
		"martelo": false,
		"pos": Vector3(-30.0, 38.0, -352.0),
		"rotina": [Vector3(-30.0, 38.0, -352.0), Vector3(-12.0, 38.0, -350.5)],
		"olhar": Vector3(0.0, 38.0, -368.0),
	},
	{
		"id": "morador_alto_leste",
		"nome": "Morador Anão",
		"cargo": "Bairro Alto Leste",
		"retrato": "dom",
		"cor": "7d8ca0",
		"barba": "c9c3b8",
		"martelo": true,
		"pos": Vector3(32.0, 38.0, -352.0),
		"rotina": [Vector3(32.0, 38.0, -352.0), Vector3(12.0, 38.0, -350.5)],
		"olhar": Vector3(0.0, 38.0, -368.0),
	},
]

var g
var atores := {}
var _ativo_id := ""


func configurar(campo) -> void:
	g = campo
	for d in DEFS:
		_criar_anao(d)


func _criar_anao(d: Dictionary) -> void:
	var corpo := CharacterBody3D.new()
	corpo.name = "NPC_" + d.id
	corpo.position = d.pos + Vector3.UP * 0.05
	corpo.collision_layer = 0
	corpo.floor_snap_length = 0.45
	var col := CollisionShape3D.new()
	var forma := CapsuleShape3D.new()
	forma.radius = 0.36
	forma.height = 1.45
	col.shape = forma
	col.position.y = 0.72
	corpo.add_child(col)

	var modelo: Node3D = BARBARO.instantiate()
	modelo.scale = Vector3(0.82, 0.57, 0.80)
	for parte: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var mat := parte.get_active_material(0)
		if mat is StandardMaterial3D:
			var dup := mat.duplicate() as StandardMaterial3D
			dup.albedo_color *= Color(d.cor)
			parte.material_override = dup
	var barba := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.56, 0.74, 0.30)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(d.barba)
	bmat.roughness = 0.95
	bm.material = bmat
	barba.mesh = bm
	barba.position = Vector3(0.0, 1.32, 0.34)
	barba.rotation = Vector3(-0.14, 0.0, 0.0)
	modelo.add_child(barba)
	if d.martelo:
		var m := MARTELO.instantiate() as Node3D
		m.scale = Vector3(0.95, 1.35, 0.95)
		m.position = Vector3(0.52, 1.15, 0.25)
		m.rotation = Vector3(0.25, 0.0, -0.15)
		modelo.add_child(m)

	var ap := AnimationPlayer.new()
	modelo.add_child(ap)
	ap.add_animation_library("", g.clipes)
	ap.play("Idle_A")
	corpo.add_child(modelo)
	add_child(corpo)

	var olhar: Vector3 = (d.olhar - d.pos).slide(Vector3.UP)
	if olhar.length_squared() > 0.01:
		modelo.rotation.y = atan2(olhar.x, olhar.z)

	atores[d.id] = {
		"def": d,
		"corpo": corpo,
		"modelo": modelo,
		"anim": ap,
		"idx": 0,
		"pausa": randf_range(4.0, 8.5),
	}


func passo(dt: float) -> void:
	var p_lider: Vector3 = g.pos(g.s.lider)
	if p_lider.z > -310.0:
		return
	for id in atores:
		var a: Dictionary = atores[id]
		var corpo: CharacterBody3D = a.corpo
		var pos_a: Vector3 = corpo.position
		var dist_j := pos_a.distance_to(p_lider)
		if dist_j > 44.0:
			continue
		var modelo: Node3D = a.modelo
		var ap: AnimationPlayer = a.anim
		var rotina: Array = a.def.rotina
		if dist_j <= 3.5 or g.menu != "" or rotina.is_empty():
			if ap.current_animation != "Idle_A":
				ap.play("Idle_A", 0.14)
			var alvo_olhar: Vector3 = (p_lider - pos_a) if dist_j <= 4.2 else (a.def.olhar - pos_a)
			alvo_olhar = alvo_olhar.slide(Vector3.UP)
			if alvo_olhar.length_squared() > 0.01:
				modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(alvo_olhar.x, alvo_olhar.z), minf(1.0, dt * 7.0))
			continue

		if a.pausa > 0.0:
			a.pausa -= dt
			if ap.current_animation != "Idle_A":
				ap.play("Idle_A", 0.14)
			continue

		var destino: Vector3 = rotina[a.idx]
		var delta := (destino - pos_a).slide(Vector3.UP)
		if delta.length() <= 0.35:
			a.idx = (a.idx + 1) % rotina.size()
			a.pausa = randf_range(5.5, 9.5)
			if ap.current_animation != "Idle_A":
				ap.play("Idle_A", 0.14)
		else:
			var vel := delta.normalized() * 1.65
			corpo.velocity = Vector3(vel.x, -8.0, vel.z)
			corpo.move_and_slide()
			modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(vel.x, vel.z), minf(1.0, dt * 10.0))
			if ap.current_animation != "Walking_A":
				ap.play("Walking_A", 0.14)


func mais_proximo() -> Dictionary:
	if g.modo != "campo" or g.s.dentro:
		return {}
	var p: Vector3 = g.pos(g.s.lider)
	if p.z > -312.0:
		return {}
	var melhor: Dictionary = {}
	var menor := 3.6
	for id in atores:
		var a: Dictionary = atores[id]
		var d: float = p.distance_to(a.corpo.position)
		if d < menor:
			menor = d
			melhor = a.def
	return melhor


func tentar_interagir() -> bool:
	var prox := mais_proximo()
	if prox.is_empty():
		return false
	_ativo_id = prox.id
	g.menu = "npc_cidade"
	return true


func dados_dialogo() -> Dictionary:
	if not atores.has(_ativo_id):
		return {"titulo": "Cidade Anã", "cargo": "", "retrato": "dom", "desc": "", "ops": [["Fechar", "sair"]]}
	var d: Dictionary = atores[_ativo_id].def
	var s = g.s
	var eq: Dictionary = g.equips_atual()
	var ops := []
	var desc := ""

	match _ativo_id:
		"dom_cidade":
			desc = "«Bem-vindo à nossa casa dentro da montanha! Subindo pelas rampas sul da Grande Forja você alcança o Bairro Alto onde moram dezenas de famílias anãs. Fique à vontade para descansar aqui.»"
			ops.append(["Descansar na Casa de Dom (restaurar PV e Foco)", "cid_descanso"])

		"irmao_cidade":
			desc = "«Da ponte panorâmica do Bairro Alto dá para ver a Grande Forja inteira pulsando lá embaixo — é a vista mais bonita da montanha.»"

		"mestre_forja":
			desc = "«A Grande Forja é o coração da cidade! Dela partem caminhos para o Bairro de Dom, a Biblioteca, o Comércio, o Bairro Alto e as Dungeons das Minas. Se trouxer fragmentos, posso reforçar sua armadura.»"
			ops.append(["Usar serviços de forja (fragmentos/armadura)", "cid_abrir_forja"])

		"aprendiz_forja":
			desc = "«As engrenagens e os canais de lava nunca param. Os ferreiros trabalham em turnos dia e noite sob a montanha.»"

		# --- LOJA 1: ARMAS & ARMADURAS ---
		"armeiro":
			desc = "«Aço forjado sob a montanha! Cada peça aqui equipada melhora seus atributos de combate imediatamente.»\nMoedas disponíveis: %d" % s.ouro
			if eq.arma_bonus < 2:
				ops.append(["Comprar Lança Rúnica Anã (+2 Dano) · 12 moedas", "cid_compra/arma_runica"])
			if eq.def_extra < 1:
				ops.append(["Comprar Escudo da Montanha (+1 Defesa) · 14 moedas", "cid_compra/escudo_montanha"])
			if eq.pv_extra < 6:
				ops.append(["Comprar Elmo Forjado (+6 PV Máximo) · 10 moedas", "cid_compra/elmo_forjado"])
			if ops.is_empty():
				desc += "\n«Você já está equipado com o melhor aço da minha oficina!»"

		# --- LOJA 2: COMIDA & TAVERNA ---
		"cozinheira":
			desc = "«Pão recém-saído do forno, queijo curado nas cavernas e ensopado quente para enfrentar as dungeons das minas! Coma direto na sua Mochila (I).»\nMoedas: %d  ·  Pães: %d  ·  Queijos: %d  ·  Ensopados: %d" % [s.ouro, s.itens.get("pao", 0), s.itens.get("queijo", 0), s.itens.get("ensopado", 0)]
			ops.append(["Comprar Pão Anão (+8 PV) · 2 moedas", "cid_compra/pao"])
			ops.append(["Comprar Queijo Curado (+5 PV e +1 Foco) · 3 moedas", "cid_compra/queijo"])
			ops.append(["Comprar Ensopado da Montanha (PV cheio + 1 Foco) · 6 moedas", "cid_compra/ensopado"])

		# --- LOJA 3: BOTICA & LAPIDARIA (ALQUIMIA, RELÍQUIAS & MINERAÇÃO) ---
		"botica":
			desc = "«Poções, relíquias de cristal e equipamento de mineração para as cavernas das minas! Também compro ossos e fragmentos.»\nMoedas: %d  ·  Poções: %d  ·  Ossos: %d  ·  Fragmentos: %d" % [s.ouro, s.itens.pocao, s.itens.osso, s.itens.fragmento]
			ops.append(["Comprar Poção de Cura (+1d6+4 PV) · 4 moedas", "cid_compra/pocao"])
			if eq.foco_extra < 1:
				ops.append(["Comprar Amuleto Azul-Ciano (+1 Foco Máx.) · 10 moedas", "cid_compra/amuleto_ciano"])
			if not eq.picareta:
				ops.append(["Comprar Picareta de Mineração Anã · 8 moedas", "cid_compra/picareta"])
			if s.itens.osso > 0:
				ops.append(["Vender 1 Osso Antigo (+2 moedas)", "cid_venda/osso"])
			if s.itens.fragmento > 0:
				ops.append(["Vender 1 Fragmento (+3 moedas)", "cid_venda/fragmento"])
			if s.itens.get("minerio_ferro", 0) > 0:
				ops.append(["Vender 1 Minério de Ferro Bruto (+4 moedas)", "cid_venda/minerio_ferro"])
			if s.itens.get("reliquia", 0) > 0:
				ops.append(["Vender 1 Relíquia Anã Antiga (+20 moedas)", "cid_venda/reliquia"])

		"escriba":
			desc = "«A montanha abriga todos os clãs anões em níveis sobrepostos: a Grande Forja no miolo, as oficinas e casas ao redor, o Bairro Alto nas galerias superiores e as dungeons de mineração nas profundezas.»"

		"capataz":
			desc = "«As três bocas adiante levam direto ao subsolo: Oeste vai à Galeria dos Veios de Cristal (mineração e 8 Runas), Leste à Cripta dos Anões Caídos (puzzles e cofre) e o Centro desce à Ponte de Lava do Golem de Pedra! Examine a Marca de Ferreiro e os trilhos dos 10 mineradores antes de entrar.»"

		"guarda_esq", "guarda_dir":
			desc = "«O Salão Real no topo da montanha guarda o trono dos anões. Apenas a coroa destas torres aparece do lado de fora da serra.»"

		"morador_alto_oeste", "morador_alto_leste":
			desc = "«Moramos aqui no Bairro Alto! Pelas passarelas superiores você chega ao Castelo, vê a Grande Forja lá embaixo e atravessa a ponte panorâmica de um lado ao outro da montanha.»"

	ops.append(["Despedir-se", "sair"])
	return {"titulo": d.nome, "cargo": d.cargo, "retrato": d.retrato, "desc": desc, "ops": ops}


func executar(k: String) -> bool:
	var s = g.s
	var eq: Dictionary = g.equips_atual()
	match k:
		"cid_descanso":
			for id in s.grupo:
				g.restaurar(id)
			g.logar("Descansou na Casa de Dom • PV e Foco restaurados.")
			return true
		"cid_abrir_forja":
			g.menu = "forja"
			return true
		"cid_compra/arma_runica":
			if s.ouro >= 12 and eq.arma_bonus < 2:
				s.ouro -= 12
				eq.arma_bonus = 2
				eq.arma_nome = "Lança Rúnica Anã (+2)"
				g.logar("Equipou Lança Rúnica Anã (+2 Dano permanente)!")
			else:
				g.logar("Moedas insuficientes (precisa de 12).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/escudo_montanha":
			if s.ouro >= 14 and eq.def_extra < 1:
				s.ouro -= 14
				eq.def_extra = 1
				g.logar("Equipou Escudo da Montanha (+1 Defesa permanente)!")
			else:
				g.logar("Moedas insuficientes (precisa de 14).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/elmo_forjado":
			if s.ouro >= 10 and eq.pv_extra < 6:
				s.ouro -= 10
				eq.pv_extra = 6
				s.fichas[g.HER].pv += 6
				g.logar("Equipou Elmo Forjado (+6 PV Máximo permanente)!")
			else:
				g.logar("Moedas insuficientes (precisa de 10).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/pao":
			if s.ouro >= 2:
				s.ouro -= 2
				s.itens.pao = s.itens.get("pao", 0) + 1
				g.logar("Comprou Pão Anão (-2 moedas).")
			else:
				g.logar("Moedas insuficientes (precisa de 2).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/queijo":
			if s.ouro >= 3:
				s.ouro -= 3
				s.itens.queijo = s.itens.get("queijo", 0) + 1
				g.logar("Comprou Queijo Curado (-3 moedas).")
			else:
				g.logar("Moedas insuficientes (precisa de 3).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/ensopado":
			if s.ouro >= 6:
				s.ouro -= 6
				s.itens.ensopado = s.itens.get("ensopado", 0) + 1
				g.logar("Comprou Ensopado da Montanha (-6 moedas).")
			else:
				g.logar("Moedas insuficientes (precisa de 6).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/pocao":
			if s.ouro >= 4:
				s.ouro -= 4
				s.itens.pocao += 1
				g.logar("Comprou 1 Poção de Cura (-4 moedas).")
			else:
				g.logar("Moedas insuficientes (precisa de 4).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/amuleto_ciano":
			if s.ouro >= 10 and eq.foco_extra < 1:
				s.ouro -= 10
				eq.foco_extra = 1
				s.fichas[g.HER].foco += 1
				g.logar("Equipou Amuleto Azul-Ciano (+1 Foco Máximo)!")
			else:
				g.logar("Moedas insuficientes (precisa de 10).")
			g.menu = "npc_cidade"
			return true
		"cid_compra/picareta":
			if s.ouro >= 8 and not eq.picareta:
				s.ouro -= 8
				eq.picareta = true
				g.logar("Comprou Picareta de Mineração Anã (pronta para as dungeons das minas)!")
			else:
				g.logar("Moedas insuficientes (precisa de 8).")
			g.menu = "npc_cidade"
			return true
		"cid_venda/osso":
			if s.itens.osso > 0:
				s.itens.osso -= 1
				s.ouro += 2
				g.logar("Vendeu 1 Osso Antigo (+2 moedas).")
			g.menu = "npc_cidade"
			return true
		"cid_venda/fragmento":
			if s.itens.fragmento > 0:
				s.itens.fragmento -= 1
				s.ouro += 3
				g.logar("Vendeu 1 Fragmento (+3 moedas).")
			g.menu = "npc_cidade"
			return true
		"cid_venda/minerio_ferro":
			if s.itens.get("minerio_ferro", 0) > 0:
				s.itens["minerio_ferro"] -= 1
				s.ouro += 4
				g.logar("Vendeu 1 Minério de Ferro Bruto (+4 moedas).")
			g.menu = "npc_cidade"
			return true
		"cid_venda/reliquia":
			if s.itens.get("reliquia", 0) > 0:
				s.itens["reliquia"] -= 1
				s.ouro += 20
				g.logar("Vendeu 1 Relíquia Anã Antiga (+20 moedas)!")
			g.menu = "npc_cidade"
			return true
	return false
