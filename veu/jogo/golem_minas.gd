extends Node3D
## Golem de Pedra das Minas (fiel a "inimigo de pedra conceito..jpg") + combate
## em tempo real com botão esquerdo/Q e 3 Cristais Azuis coletáveis ao vencer.

const ORIGEM := Vector3(90.0, 24.0, -374.2)
const ATIVO_NA_PRACA := false # Reservado para o interior das cavernas/dungeons das minas.
const PV_MAX := 65
const CRISTAIS_POS := [
	Vector3(82.0, 24.0, -377.2),
	Vector3(90.0, 24.0, -378.2),
	Vector3(98.0, 24.0, -377.2),
]

var g
var corpo: Node3D
var visual: Node3D
var braco_e: Node3D
var braco_d: Node3D
var aviso_chao: MeshInstance3D
var cristais_nos: Array[Node3D] = []

var vivo := true
var pv := PV_MAX
var ativo := false
var _tempo := 0.0
var _estado := "espera" # espera, perseguir, preparar, golpear, recarga
var _timer := 0.0
var _recarga_jogador := 0.0
var _recarga_giro := 0.0
var _combo := 0
var _alvo_golpe := Vector3.ZERO


func configurar(campo) -> void:
	g = campo
	_construir_golem()
	_construir_aviso()
	_construir_cristais()
	sincronizar()


func sincronizar() -> void:
	vivo = ATIVO_NA_PRACA and not g.s.marcas.get("golem_derrotado", false)
	pv = PV_MAX if vivo else 0
	corpo.visible = vivo
	corpo.position = ORIGEM
	aviso_chao.hide()
	ativo = false
	_estado = "espera"
	for i in cristais_nos.size():
		var coletado: bool = g.s.marcas.get("cristal_mina_%d" % i, false)
		cristais_nos[i].visible = ATIVO_NA_PRACA and (not vivo) and (not coletado)


func _construir_golem() -> void:
	corpo = Node3D.new()
	corpo.name = "GolemDePedra"
	corpo.position = ORIGEM
	add_child(corpo)

	visual = Node3D.new()
	corpo.add_child(visual)

	var mat_rocha := StandardMaterial3D.new()
	mat_rocha.albedo_color = Color("55575d")
	mat_rocha.roughness = 0.96
	var mat_esc := StandardMaterial3D.new()
	mat_esc.albedo_color = Color("3c3e45")
	mat_esc.roughness = 0.98
	var mat_olho := StandardMaterial3D.new()
	mat_olho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_olho.albedo_color = Color("dbff4a")

	# Pernas maciças de pedra.
	for sx in [-0.56, 0.56]:
		_peca(visual, Vector3(sx, 0.55, 0), Vector3(0.62, 1.12, 0.66), mat_rocha, Vector3(0, 0.1 * sx, 0.06 * sx))
		_peca(visual, Vector3(sx * 1.05, 0.18, 0.12), Vector3(0.70, 0.36, 0.80), mat_esc)
	# Cintura e tronco de pedregulhos sobrepostos.
	_peca(visual, Vector3(0, 1.24, 0), Vector3(1.15, 0.48, 0.72), mat_esc)
	_peca(visual, Vector3(0, 1.88, 0.05), Vector3(1.78, 1.05, 1.04), mat_rocha, Vector3(0.06, 0, 0))
	_peca(visual, Vector3(0, 2.15, -0.25), Vector3(1.42, 0.78, 0.72), mat_esc, Vector3(-0.14, 0, 0))
	# Ombros enormes de rocha angular.
	for sx in [-1.08, 1.08]:
		_peca(visual, Vector3(sx, 2.38, 0.04), Vector3(0.86, 0.76, 0.88), mat_rocha, Vector3(0.18, 0.3 * sx, -0.22 * sx))
		_peca(visual, Vector3(sx * 0.92, 2.66, -0.18), Vector3(0.54, 0.48, 0.54), mat_esc, Vector3(-0.2, 0.4, 0.25 * sx))
	# Cabeça encaixada nos ombros com dois olhos amarelo-esverdeados brilhantes!
	_peca(visual, Vector3(0, 2.48, 0.22), Vector3(0.68, 0.66, 0.68), mat_rocha, Vector3(0.16, 0.0, 0.0))
	for ex in [-0.15, 0.15]:
		_peca(visual, Vector3(ex, 2.48, 0.57), Vector3(0.12, 0.07, 0.06), mat_olho, Vector3(0, 0, -0.18 * signf(ex)))

	# Braços articulados para animar o golpe pesado no chão.
	braco_e = Node3D.new()
	braco_e.position = Vector3(-1.26, 2.15, 0.05)
	visual.add_child(braco_e)
	_peca(braco_e, Vector3(-0.08, -0.58, 0.08), Vector3(0.58, 1.05, 0.62), mat_rocha, Vector3(-0.12, 0.1, 0.08))
	_peca(braco_e, Vector3(-0.12, -1.24, 0.18), Vector3(0.74, 0.76, 0.76), mat_esc, Vector3(0.1, -0.2, 0.05))

	braco_d = Node3D.new()
	braco_d.position = Vector3(1.26, 2.15, 0.05)
	visual.add_child(braco_d)
	_peca(braco_d, Vector3(0.08, -0.58, 0.08), Vector3(0.58, 1.05, 0.62), mat_rocha, Vector3(-0.12, -0.1, -0.08))
	_peca(braco_d, Vector3(0.12, -1.24, 0.18), Vector3(0.74, 0.76, 0.76), mat_esc, Vector3(0.1, 0.2, -0.05))


func _peca(pai: Node3D, pos: Vector3, tam: Vector3, mat: Material, rot := Vector3.ZERO) -> void:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = tam
	box.material = mat
	m.mesh = box
	m.position = pos
	m.rotation = rot
	pai.add_child(m)


func _construir_aviso() -> void:
	aviso_chao = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 2.65
	torus.outer_radius = 2.95
	torus.rings = 32
	torus.ring_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ff5030")
	torus.material = mat
	aviso_chao.mesh = torus
	aviso_chao.scale = Vector3(1.0, 0.25, 1.0)
	aviso_chao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aviso_chao.hide()
	add_child(aviso_chao)


func _construir_cristais() -> void:
	var mat_c := StandardMaterial3D.new()
	mat_c.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_c.albedo_color = Color("46d8ff")
	var mat_cl := StandardMaterial3D.new()
	mat_cl.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_cl.albedo_color = Color("b2f6ff")
	for i in CRISTAIS_POS.size():
		var no := Node3D.new()
		no.name = "CristalMina_%d" % i
		no.position = CRISTAIS_POS[i]
		_peca(no, Vector3(0, 0.55, 0), Vector3(0.42, 1.15, 0.42), mat_c, Vector3(0.12, 0.4, -0.1))
		_peca(no, Vector3(0.24, 0.34, 0.16), Vector3(0.24, 0.68, 0.24), mat_cl, Vector3(-0.22, 0.8, 0.25))
		_peca(no, Vector3(-0.22, 0.32, -0.14), Vector3(0.26, 0.62, 0.26), mat_c, Vector3(0.18, -0.5, -0.22))
		no.hide()
		add_child(no)
		cristais_nos.append(no)


func passo(dt: float) -> void:
	_tempo += dt
	_recarga_jogador = maxf(0.0, _recarga_jogador - dt)
	_recarga_giro = maxf(0.0, _recarga_giro - dt)
	var p_lider: Vector3 = g.pos(g.s.lider)

	# Animação suave dos cristais brilhantes se o Golem já caiu.
	if not vivo:
		ativo = false
		aviso_chao.hide()
		for no in cristais_nos:
			if no.visible:
				no.rotation.y += dt * 0.9
		return

	# Só processa o Golem quando o jogador está na área das Minas.
	if p_lider.x < 74.0 or p_lider.y > 27.5:
		ativo = false
		aviso_chao.hide()
		_estado = "espera"
		corpo.position = corpo.position.lerp(ORIGEM, minf(1.0, dt * 2.0))
		return

	if p_lider.x > 80.5:
		if not ativo:
			ativo = true
			g.logar("◆ Golem de Pedra despertou nas Minas! Clique esquerdo para atacar · Q para girar!")
	if not ativo or g.menu != "":
		return

	# Movimento e ataque telegrafado do Golem.
	var delta := (p_lider - corpo.position).slide(Vector3.UP)
	var dist := delta.length()
	visual.position.y = 0.05 * sin(_tempo * 3.2)

	match _estado:
		"espera", "perseguir":
			aviso_chao.hide()
			braco_e.rotation.x = lerpf(braco_e.rotation.x, 0.15 * sin(_tempo * 5.0), minf(1.0, dt * 8.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, -0.15 * sin(_tempo * 5.0), minf(1.0, dt * 8.0))
			if dist > 0.1:
				visual.rotation.y = lerp_angle(visual.rotation.y, atan2(delta.x, delta.z), minf(1.0, dt * 5.5))
			if dist <= 3.1:
				_estado = "preparar"
				_timer = 0.85
				_alvo_golpe = corpo.position + delta.normalized() * minf(dist, 2.2)
				aviso_chao.position = Vector3(_alvo_golpe.x, 24.12, _alvo_golpe.z)
				aviso_chao.show()
			else:
				var passo_v := delta.normalized() * 2.55 * dt
				var prox := corpo.position + passo_v
				prox.x = clampf(prox.x, 81.0, 99.0)
				prox.z = clampf(prox.z, -377.0, -361.5)
				corpo.position = prox
		"preparar":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, -2.4, minf(1.0, dt * 8.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, -2.4, minf(1.0, dt * 8.0))
			if _timer <= 0.0:
				_estado = "golpear"
				_timer = 0.35
				_executar_impacto()
		"golpear":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, 0.55, minf(1.0, dt * 16.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, 0.55, minf(1.0, dt * 16.0))
			if _timer <= 0.0:
				aviso_chao.hide()
				_estado = "recarga"
				_timer = 1.05
		"recarga":
			_timer -= dt
			braco_e.rotation.x = lerpf(braco_e.rotation.x, 0.0, minf(1.0, dt * 6.0))
			braco_d.rotation.x = lerpf(braco_d.rotation.x, 0.0, minf(1.0, dt * 6.0))
			if _timer <= 0.0:
				_estado = "perseguir"


func _executar_impacto() -> void:
	var p_lider: Vector3 = g.pos(g.s.lider)
	_flash(_alvo_golpe + Vector3.UP * 0.6, Color("ff5c28"), 5.0)
	if p_lider.slide(Vector3.UP).distance_to(_alvo_golpe.slide(Vector3.UP)) <= 3.05:
		var def_bonus: int = g.equips_atual().def_extra + g.s.fichas[g.s.lider].bonus
		var dano := maxi(3, 8 - def_bonus)
		var pf = g.s.fichas[g.s.lider]
		pf.pv = maxi(0, pf.pv - dano)
		g.logar("Golem de Pedra atingiu %s • -%d PV (%d restantes)" % [g.nome(g.s.lider), dano, pf.pv])
		if pf.pv <= 0:
			pf.pv = ceili(g.fichas[g.s.lider].pv * 0.5)
			g.posicionar(g.s.lider, Vector3(76.0, 24.1, -368.0))
			ativo = false
			aviso_chao.hide()
			_estado = "espera"
			g.logar("Recuou para a entrada das Minas! Use uma poção ou descanse antes de tentar de novo.")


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
	_recarga_jogador = 0.55 if giro else 0.42
	if giro:
		_recarga_giro = 2.2
	else:
		_combo = (_combo % 3) + 1
	var alcance: float = g.fichas[id].alcance + (1.8 if giro else 1.45)
	if dist > alcance:
		g.logar("Aproxime-se mais do Golem de Pedra para acertar!")
		return
	var arma_bonus: int = g.equips_atual().arma_bonus
	var base := (11 if giro else (6 if _combo < 3 else 9)) + arma_bonus
	pv = maxi(0, pv - base)
	_flash(corpo.position + Vector3.UP * 1.6, Color("56d8ff") if giro else Color("ffae42"), 5.5)
	g.logar("%s → Golem de Pedra (%s) • %d dano (%d/%d PV)" % [g.nome(id), "Giro" if giro else "Combo %d" % _combo, base, pv, PV_MAX])
	if pv <= 0:
		_derrotar_golem()


func _derrotar_golem() -> void:
	vivo = false
	ativo = false
	corpo.hide()
	aviso_chao.hide()
	g.s.marcas["golem_derrotado"] = true
	g.s.ouro += 15
	g.ganhar_xp(40)
	for i in cristais_nos.size():
		if not g.s.marcas.get("cristal_mina_%d" % i, false):
			cristais_nos[i].show()
	g.logar("◆ GOLEM DE PEDRA DERROTADO! +15 moedas, +40 XP! Recolha os 3 Cristais Azuis nas bocas das minas!")


func _flash(pos: Vector3, cor: Color, energia: float) -> void:
	var luz := OmniLight3D.new()
	add_child(luz)
	luz.position = pos
	luz.light_color = cor
	luz.light_energy = energia
	luz.omni_range = 4.2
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
	g.s.itens.cristal = g.s.itens.get("cristal", 0) + 1
	var tot: int = g.s.itens.cristal
	g.logar("Cristal Azul das Minas coletado! (%d/3)" % tot)
	if tot >= 3 and g.s.get("missao_cidade", "inicio") != "concluida":
		g.s.missao_cidade = "minas"
		g.logar("Você já tem os 3 Cristais Azuis! Volte à Grande Forja Central e entregue ao Mestre Borin.")
	return true
