extends Node3D
## Golem de Pedra 3D Escultural no Abismo das Minas (fiel a "inimigo de pedra conceito..jpg"):
## - Montado com malhas reais de rochas facetadas (Inferno World) + olhos amarelo-esverdeados
## - Combate em tempo real em 2 Fases (Fase 1: Golpe Sísmico; Fase 2 <50% PV: Fúria Cristalina + Onda Radial)
## - Libera os 3 Cristais Primordiais e o Baú Épico ao vencer.

const ORIGEM := Vector3(90.0, 24.0, -412.5)
const ATIVO_NA_ARENA := true
const PV_MAX := 80
const CRISTAIS_POS := [
	Vector3(87.2, 24.0, -418.2),
	Vector3(90.0, 24.0, -418.5),
	Vector3(92.8, 24.0, -418.2),
]

const ROCK_BIG := preload("res://mundo/assets/inferno/RockMid_002.glb")
const ROCK_SML := preload("res://mundo/assets/inferno/RockSmall_001.glb")
const ROCK_SML2 := preload("res://mundo/assets/inferno/RockSmall_003.glb")
const STONE_A := preload("res://mundo/assets/inferno/Stone_001.glb")
const GEM_CRISTAL := preload("res://mundo/assets/inferno/Gem_003.glb")

var g
var corpo: Node3D
var visual: Node3D
var braco_e: Node3D
var braco_d: Node3D
var nucleo_furia: MeshInstance3D
var aviso_chao: MeshInstance3D
var aviso_anel: MeshInstance3D
var cristais_nos: Array[Node3D] = []

var vivo := true
var pv := PV_MAX
var fase := 1
var ativo := false
var _tempo := 0.0
var _estado := "espera" # espera, perseguir, preparar, golpear, preparar_onda, recarga
var _timer := 0.0
var _recarga_jogador := 0.0
var _recarga_giro := 0.0
var _combo := 0
var _alvo_golpe := Vector3.ZERO
var _golpes_desde_onda := 0


func configurar(campo) -> void:
	g = campo
	_construir_golem_3d()
	_construir_avisos()
	_construir_cristais()
	sincronizar()


func sincronizar() -> void:
	vivo = ATIVO_NA_ARENA and not g.s.marcas.get("golem_derrotado", false)
	pv = PV_MAX if vivo else 0
	fase = 1
	_golpes_desde_onda = 0
	corpo.visible = vivo
	corpo.position = ORIGEM
	if nucleo_furia:
		nucleo_furia.visible = false
	aviso_chao.hide()
	aviso_anel.hide()
	ativo = false
	_estado = "espera"
	for i in cristais_nos.size():
		var coletado: bool = g.s.marcas.get("cristal_mina_%d" % i, false)
		cristais_nos[i].visible = ATIVO_NA_ARENA and (not vivo) and (not coletado)


func _construir_golem_3d() -> void:
	corpo = Node3D.new()
	corpo.name = "GolemDePedra"
	corpo.position = ORIGEM
	add_child(corpo)

	visual = Node3D.new()
	corpo.add_child(visual)

	var mat_rocha := StandardMaterial3D.new()
	mat_rocha.albedo_color = Color("5a5d66")
	mat_rocha.roughness = 0.94
	var mat_esc := StandardMaterial3D.new()
	mat_esc.albedo_color = Color("3b3e46")
	mat_esc.roughness = 0.96
	var mat_olho := StandardMaterial3D.new()
	mat_olho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_olho.albedo_color = Color("d8ff42")

	# Pernas maciças de blocos rochosos facetados (calibrados em metros reais!).
	for sx in [-0.55, 0.55]:
		_rocha(visual, ROCK_SML, Vector3(sx, 0.52, 0.0), Vector3(0.20, 0.24, 0.20), mat_rocha, Vector3(0.0, sx * 0.4, 0.0))
		_rocha(visual, STONE_A, Vector3(sx * 1.05, 0.14, 0.10), Vector3(0.18, 0.35, 0.18), mat_esc)

	# Tronco e ombros colossais com malhas 3D reais de rocha!
	_rocha(visual, ROCK_BIG, Vector3(0.0, 1.65, 0.02), Vector3(0.17, 0.13, 0.14), mat_rocha, Vector3(0.12, 0.2, 0.0))
	_rocha(visual, ROCK_SML2, Vector3(0.0, 1.15, 0.0), Vector3(0.28, 0.36, 0.24), mat_esc)
	for sx in [-1.05, 1.05]:
		_rocha(visual, ROCK_SML, Vector3(sx, 2.24, 0.04), Vector3(0.24, 0.20, 0.24), mat_rocha, Vector3(0.2, sx * 0.5, -sx * 0.25))
		_rocha(visual, ROCK_SML2, Vector3(sx * 0.88, 2.58, -0.14), Vector3(0.18, 0.32, 0.18), mat_esc, Vector3(-0.2, 0.4, sx * 0.3))

	# Cabeça de pedra encaixada entre os ombros + olhos amarelo-esverdeados brilhantes!
	_rocha(visual, ROCK_SML2, Vector3(0.0, 2.38, 0.22), Vector3(0.20, 0.38, 0.20), mat_rocha, Vector3(0.18, 0.0, 0.0))
	for ex in [-0.15, 0.15]:
		_peca_box(visual, Vector3(ex, 2.40, 0.56), Vector3(0.13, 0.08, 0.07), mat_olho, Vector3(0, 0, -0.2 * signf(ex)))

	# Núcleo incandescente de Fúria Cristalina (acende na Fase 2!).
	var mat_furia := StandardMaterial3D.new()
	mat_furia.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_furia.albedo_color = Color("4ee2ff")
	nucleo_furia = _peca_box(visual, Vector3(0.0, 1.78, 0.54), Vector3(0.48, 0.48, 0.20), mat_furia, Vector3(0, 0, PI * 0.25))
	nucleo_furia.visible = false

	# Braços articulados colossais para animar o impacto sísmico.
	braco_e = Node3D.new()
	braco_e.position = Vector3(-1.25, 2.08, 0.05)
	visual.add_child(braco_e)
	_rocha(braco_e, ROCK_SML, Vector3(-0.06, -0.58, 0.06), Vector3(0.18, 0.22, 0.18), mat_rocha, Vector3(-0.1, 0.2, 0.1))
	_rocha(braco_e, ROCK_SML2, Vector3(-0.10, -1.20, 0.16), Vector3(0.24, 0.42, 0.24), mat_esc, Vector3(0.1, -0.3, 0.05))

	braco_d = Node3D.new()
	braco_d.position = Vector3(1.25, 2.08, 0.05)
	visual.add_child(braco_d)
	_rocha(braco_d, ROCK_SML, Vector3(0.06, -0.58, 0.06), Vector3(0.18, 0.22, 0.18), mat_rocha, Vector3(-0.1, -0.2, -0.1))
	_rocha(braco_d, ROCK_SML2, Vector3(0.10, -1.20, 0.16), Vector3(0.24, 0.42, 0.24), mat_esc, Vector3(0.1, 0.3, -0.05))


func _rocha(pai: Node3D, cena: PackedScene, pos: Vector3, esc: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
	var n: Node3D = cena.instantiate()
	n.position = pos
	n.scale = esc
	n.rotation = rot
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mat
	pai.add_child(n)


func _peca_box(pai: Node3D, pos: Vector3, tam: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	box.material = mat
	m.mesh = box
	m.position = pos
	m.rotation = rot
	pai.add_child(m)
	return m


func _construir_avisos() -> void:
	aviso_chao = _anel(2.65, 2.98, Color("ff5030"))
	aviso_anel = _anel(4.6, 5.15, Color("4ee2ff"))


func _anel(r_in: float, r_out: float, cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = r_in
	torus.outer_radius = r_out
	torus.rings = 36
	torus.ring_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = cor
	torus.material = mat
	m.mesh = torus
	m.scale = Vector3(1.0, 0.25, 1.0)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.hide()
	add_child(m)
	return m


func _construir_cristais() -> void:
	var mat_c := StandardMaterial3D.new()
	mat_c.albedo_color = Color("4ee2ff")
	mat_c.emission_enabled = true
	mat_c.emission = Color("36c8ff")
	mat_c.emission_energy_multiplier = 2.0
	for i in CRISTAIS_POS.size():
		var no := Node3D.new()
		no.name = "CristalMina_%d" % i
		no.position = CRISTAIS_POS[i]
		var g_mesh: Node3D = GEM_CRISTAL.instantiate()
		g_mesh.scale = Vector3.ONE * 3.2
		for m: MeshInstance3D in g_mesh.find_children("*", "MeshInstance3D", true, false):
			m.material_override = mat_c
		no.add_child(g_mesh)
		no.hide()
		add_child(no)
		cristais_nos.append(no)


func passo(dt: float) -> void:
	_tempo += dt
	_recarga_jogador = maxf(0.0, _recarga_jogador - dt)
	_recarga_giro = maxf(0.0, _recarga_giro - dt)
	var p_lider: Vector3 = g.pos(g.s.lider)

	if not vivo:
		ativo = false
		aviso_chao.hide()
		aviso_anel.hide()
		for no in cristais_nos:
			if no.visible:
				no.rotation.y += dt * 0.9
		return

	# Só ativa quando o jogador entra na Arena Rúnica do Abismo (z <= -404.5, x em 80..100).
	if p_lider.z > -403.5 or p_lider.x < 79.5 or p_lider.x > 100.5:
		ativo = false
		aviso_chao.hide()
		aviso_anel.hide()
		_estado = "espera"
		corpo.position = corpo.position.lerp(ORIGEM, minf(1.0, dt * 2.0))
		return

	if p_lider.z <= -405.5:
		if not ativo:
			ativo = true
			g.logar("◆ GOLEM DE PEDRA DESPERTOU NO ABISMO! Clique esquerdo para atacar · Q para girar!")
	if not ativo or g.menu != "":
		return

	var delta := (p_lider - corpo.position).slide(Vector3.UP)
	var dist := delta.length()
	visual.position.y = 0.06 * sin(_tempo * (4.4 if fase == 2 else 3.0))

	match _estado:
		"espera", "perseguir":
			aviso_chao.hide()
			aviso_anel.hide()
			braco_e.rotation.x = lerpf(braco_e.rotation.x, 0.18 * sin(_tempo * 5.0), minf(1.0, dt * 8.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, -0.18 * sin(_tempo * 5.0), minf(1.0, dt * 8.0))
			if dist > 0.1:
				visual.rotation.y = lerp_angle(visual.rotation.y, atan2(delta.x, delta.z), minf(1.0, dt * 5.5))
			if fase == 2 and _golpes_desde_onda >= 2 and dist <= 6.2:
				_estado = "preparar_onda"
				_timer = 1.05
				aviso_anel.position = Vector3(corpo.position.x, 24.14, corpo.position.z)
				aviso_anel.show()
				g.logar("◆ Golem carrega ONDA SÍSMICA! Afaste-se do anel azul!")
			elif dist <= 3.3:
				_estado = "preparar"
				_timer = 0.72 if fase == 2 else 0.88
				_alvo_golpe = corpo.position + delta.normalized() * minf(dist, 2.3)
				aviso_chao.position = Vector3(_alvo_golpe.x, 24.12, _alvo_golpe.z)
				aviso_chao.show()
			else:
				var vel := 3.05 if fase == 2 else 2.55
				var prox := corpo.position + delta.normalized() * vel * dt
				prox.x = clampf(prox.x, 82.2, 97.8)
				prox.z = clampf(prox.z, -418.2, -406.2)
				corpo.position = prox
		"preparar":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, -2.4, minf(1.0, dt * 8.5))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, -2.4, minf(1.0, dt * 8.5))
			if _timer <= 0.0:
				_estado = "golpear"
				_timer = 0.32
				_golpes_desde_onda += 1
				_executar_impacto(false)
		"preparar_onda":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, -2.8, minf(1.0, dt * 7.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, -2.8, minf(1.0, dt * 7.0))
			if _timer <= 0.0:
				_estado = "golpear"
				_timer = 0.42
				_golpes_desde_onda = 0
				_executar_impacto(true)
		"golpear":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, 0.6, minf(1.0, dt * 16.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, 0.6, minf(1.0, dt * 16.0))
			if _timer <= 0.0:
				aviso_chao.hide()
				aviso_anel.hide()
				_estado = "recarga"
				_timer = 0.85 if fase == 2 else 1.05
		"recarga":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, 0.0, minf(1.0, dt * 6.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, 0.0, minf(1.0, dt * 6.0))
			if _timer <= 0.0:
				_estado = "perseguir"


func _executar_impacto(onda: bool) -> void:
	var p_lider: Vector3 = g.pos(g.s.lider)
	var centro := corpo.position if onda else _alvo_golpe
	var raio := 5.2 if onda else 3.05
	_flash(centro + Vector3.UP * 0.7, Color("4ee2ff") if onda else Color("ff5c28"), 6.0)
	if p_lider.slide(Vector3.UP).distance_to(centro.slide(Vector3.UP)) <= raio:
		var def_bonus: int = g.equips_atual().def_extra + g.s.fichas[g.s.lider].bonus
		var bruto := 10 if onda else 8
		var dano := maxi(3, bruto - def_bonus)
		var pf = g.s.fichas[g.s.lider]
		pf.pv = maxi(0, pf.pv - dano)
		g.logar("Golem de Pedra (%s) atingiu %s • -%d PV (%d restantes)" % ["Onda Sísmica" if onda else "Golpe", g.nome(g.s.lider), dano, pf.pv])
		if pf.pv <= 0:
			pf.pv = ceili(g.pv_max(g.s.lider) * 0.5)
			g.posicionar(g.s.lider, Vector3(90.0, 24.1, -399.0))
			ativo = false
			aviso_chao.hide()
			aviso_anel.hide()
			_estado = "espera"
			g.logar("Recuou para a Ponte do Abismo! Recupere PV antes de encarar o Golem de novo.")


func _unhandled_input(e: InputEvent) -> void:
	if not vivo or not ativo or g.menu != "" or g.painel.registro.visible:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if _recarga_jogador <= 0.0:
			_atacar_golem(false)
			get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_Q or e.physical_keycode == KEY_Q):
		if _recarga_giro <= 0.0:
			_atacar_golem(true)
			get_viewport().set_input_as_handled()


func _atacar_golem(giro: bool) -> void:
	var id: String = g.s.lider
	var p_lider: Vector3 = g.pos(id)
	var delta := (corpo.position - p_lider).slide(Vector3.UP)
	var dist := delta.length()
	if delta.length_squared() > 0.01:
		g.modelos[id].rotation.y = atan2(delta.x, delta.z)
	_recarga_jogador = 0.52 if giro else 0.40
	if giro:
		_recarga_giro = 2.1
	else:
		_combo = (_combo % 3) + 1
	var alcance: float = g.fichas[id].alcance + (1.9 if giro else 1.55)
	if dist > alcance:
		g.logar("Aproxime-se mais do Golem de Pedra para acertar!")
		return
	var arma_bonus: int = g.equips_atual().arma_bonus
	var base := (12 if giro else (7 if _combo < 3 else 10)) + arma_bonus
	pv = maxi(0, pv - base)
	_flash(corpo.position + Vector3.UP * 1.7, Color("56d8ff") if giro else Color("ffae42"), 5.5)
	g.logar("%s → Golem de Pedra (%s) • %d dano (%d/%d PV)" % [g.nome(id), "Giro" if giro else "Combo %d" % _combo, base, pv, PV_MAX])
	if fase == 1 and pv > 0 and pv <= PV_MAX / 2:
		fase = 2
		if nucleo_furia:
			nucleo_furia.visible = true
		_flash(corpo.position + Vector3.UP * 1.9, Color("4ee2ff"), 8.0)
		g.logar("◆ FASE 2 · FÚRIA CRISTALINA! O núcleo do Golem brilha — cuidado com a Onda Sísmica!")
	if pv <= 0:
		_derrotar_golem()


func _derrotar_golem() -> void:
	vivo = false
	ativo = false
	corpo.hide()
	aviso_chao.hide()
	aviso_anel.hide()
	g.s.marcas["golem_derrotado"] = true
	g.s.ouro += 20
	g.ganhar_xp(50)
	for i in cristais_nos.size():
		if not g.s.marcas.get("cristal_mina_%d" % i, false):
			cristais_nos[i].show()
	g.logar("◆ GOLEM DE PEDRA DERROTADO! +20 moedas, +50 XP! Recolha os 3 Cristais Primordiais e o Baú Épico!")


func _flash(pos: Vector3, cor: Color, energia: float) -> void:
	var luz := OmniLight3D.new()
	add_child(luz)
	luz.position = pos
	luz.light_color = cor
	luz.light_energy = energia
	luz.omni_range = 4.6
	luz.shadow_enabled = false
	var tw := create_tween()
	tw.tween_property(luz, "light_energy", 0.0, 0.28)
	tw.tween_callback(luz.queue_free)


func cristal_proximo() -> int:
	if vivo:
		return -1
	var p: Vector3 = g.pos(g.s.lider)
	for i in cristais_nos.size():
		if cristais_nos[i].visible and p.distance_to(CRISTAIS_POS[i]) <= 3.0:
			return i
	return -1


func coletar_cristal(idx: int) -> bool:
	if idx < 0 or idx >= cristais_nos.size() or not cristais_nos[idx].visible:
		return false
	cristais_nos[idx].hide()
	g.s.marcas["cristal_mina_%d" % idx] = true
	g.s.itens["cristal"] = g.s.itens.get("cristal", 0) + 1
	var tot: int = g.s.itens.get("cristal", 0)
	g.logar("Cristal Primordial coletado! (%d/3)" % tot)
	if tot >= 3 and g.s.get("missao_cidade", "inicio") != "concluida":
		g.s.missao_cidade = "minas"
		g.logar("Você já tem 3+ Cristais Azuis! Volte à Grande Forja Central e entregue ao Mestre Borin.")
	return true
