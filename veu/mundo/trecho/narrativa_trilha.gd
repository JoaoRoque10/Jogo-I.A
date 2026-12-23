@tool
extends Node3D
## Narrativa ambiental da primeira metade: saída do lago, prenúncio na trilha,
## emboscada na clareira e marco anão antes do limite de 50%.
const BARRIL := preload("res://mundo/assets/kaykit/barrelDark.glb")
const POTE_A := preload("res://mundo/assets/kaykit/potA.glb")
const POTE_B := preload("res://mundo/assets/kaykit/potB.glb")
const CANECA := preload("res://mundo/assets/kaykit/mug.glb")
const Rota := preload("res://mundo/percurso.gd")
const GRUPO := &"apoio_trilha"

var _piso: StaticBody3D
var _consulta := PhysicsRayQueryParameters3D.new()
var _blocos: Array[Transform3D] = []
var _cores := PackedColorArray()
var _acesos: Array[Transform3D] = []
var _cores_acesas := PackedColorArray()
var _luzes: Array[OmniLight3D] = []
var _tempo := 0.0


func _ready() -> void:
	_piso = get_node_or_null("../../Exterior/Terreno")
	if not _piso:
		return
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	_saida_lago()
	_prenuncio_clareira()
	_emboscada_clareira()
	_transicao_cantaria()
	_agrupar()
	set_process(not Engine.is_editor_hint() and not _luzes.is_empty())


func _process(delta: float) -> void:
	_tempo += delta
	for i in _luzes.size():
		var base := 1.15 if i == 0 else 0.95
		var fase := float(i) * 2.1
		_luzes[i].light_energy = base + 0.14 * sin(_tempo * 7.3 + fase) + 0.09 * sin(_tempo * 13.1 + fase)


func _solo(x: float, n: float) -> Vector3:
	var ponto := Vector3(x, Rota.nivel(n) + Rota.plataforma(x, n), -n)
	_consulta.from = ponto + Vector3.UP * 8.0
	_consulta.to = ponto - Vector3.UP * 4.0
	var ignorados: Array[RID] = []
	var espaco := get_world_3d().direct_space_state
	for tentativa in 12:
		_consulta.exclude = ignorados
		var toque := espaco.intersect_ray(_consulta)
		if toque.is_empty():
			break
		if toque.collider == _piso:
			return toque.position
		ignorados.append(toque.rid)
	return ponto


func _bloco(pos: Vector3, tam: Vector3, cor: String, euler := Vector3.ZERO, aceso := false) -> void:
	var base := Basis.from_euler(euler) * Basis.from_scale(tam)
	var t := Transform3D(base, pos)
	if aceso:
		_acesos.append(t)
		_cores_acesas.append(Color(cor))
	else:
		_blocos.append(t)
		_cores.append(Color(cor))


func _bloco_local(origem: Vector3, giro_y: float, local: Vector3, tam: Vector3, cor: String, euler_local := Vector3.ZERO, aceso := false) -> void:
	var rot_pai := Basis(Vector3.UP, giro_y)
	var base := rot_pai * Basis.from_euler(euler_local) * Basis.from_scale(tam)
	var t := Transform3D(base, origem + rot_pai * local)
	if aceso:
		_acesos.append(t)
		_cores_acesas.append(Color(cor))
	else:
		_blocos.append(t)
		_cores.append(Color(cor))


func _colisor(titulo: String, pos: Vector3, tam: Vector3, giro_y := 0.0) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = titulo
	corpo.position = pos
	corpo.rotation.y = giro_y
	corpo.add_to_group(GRUPO)
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = tam
	col.shape = caixa
	col.position.y = tam.y * 0.5
	corpo.add_child(col)
	add_child(corpo, true)


func _prop_glb(cena: PackedScene, titulo: String, p: Vector3, fator: float, giro_y: float, inclinacao := Vector3.ZERO, com_colisao := false) -> void:
	var apoio: Node3D = StaticBody3D.new() if com_colisao else Node3D.new()
	if com_colisao:
		apoio.add_to_group(GRUPO)
	apoio.name = titulo
	apoio.position = p
	add_child(apoio, true)
	var modelo: Node3D = cena.instantiate()
	modelo.rotation = Vector3(inclinacao.x, giro_y, inclinacao.z)
	modelo.scale = Vector3.ONE * fator
	apoio.add_child(modelo)
	var visual: MeshInstance3D = modelo.find_children("*", "MeshInstance3D", true, false)[0]
	var local := apoio.global_transform.affine_inverse() * visual.global_transform
	var vertices := visual.mesh.get_faces()
	var caixa := AABB(local * vertices[0], Vector3.ZERO)
	for v in vertices:
		caixa = caixa.expand(local * v)
	modelo.position -= caixa.position + caixa.size * Vector3(0.5, 0.0, 0.5)
	if com_colisao:
		var forma := CylinderShape3D.new()
		forma.height = caixa.size.y
		forma.radius = maxf(caixa.size.x, caixa.size.z) * 0.5
		var col := CollisionShape3D.new()
		col.shape = forma
		col.position.y = forma.height * 0.5
		apoio.add_child(col)


func _flecha(origem: Vector3, euler: Vector3) -> void:
	var rot := Basis.from_euler(euler)
	_bloco(origem + rot * Vector3(0, 0.28, 0), Vector3(0.024, 0.62, 0.024), "8b6844", euler)
	_bloco(origem + rot * Vector3(0, 0.03, 0), Vector3(0.048, 0.08, 0.022), "464954", euler)
	_bloco(origem + rot * Vector3(0, 0.54, 0), Vector3(0.085, 0.11, 0.014), "7c2f2a", euler)
	_bloco(origem + rot * Vector3(0, 0.54, 0), Vector3(0.014, 0.11, 0.085), "652725", euler)


func _fogueira(centro: Vector3, acesa: bool) -> void:
	_bloco(centro + Vector3(0, 0.025, 0), Vector3(0.86, 0.05, 0.86), "333136", Vector3(0, 0.3, 0))
	_bloco(centro + Vector3(0, 0.04, 0), Vector3(0.62, 0.05, 0.62), "524c50", Vector3(0, 1.05, 0))
	for i in 7:
		var ang := TAU * float(i) / 7.0 + 0.25
		var r := 0.48 + (0.04 if i % 2 == 0 else -0.02)
		var pos := centro + Vector3(cos(ang) * r, 0.09, sin(ang) * r)
		_bloco(pos, Vector3(0.22, 0.18, 0.20), "4e4b56" if i % 2 == 0 else "5e5860", Vector3(0.12, ang, -0.08))
	for i in 3:
		var ang := float(i) * 1.08 + 0.2
		_bloco(centro + Vector3(0, 0.11 + 0.02 * i, 0), Vector3(0.62, 0.09, 0.10), "3a2822", Vector3(0.18, ang, 0.06))
	if acesa:
		for i in 5:
			var ang := TAU * float(i) / 5.0
			var offset := Vector3(cos(ang) * 0.14, 0.085, sin(ang) * 0.14)
			_bloco(centro + offset, Vector3(0.16, 0.08, 0.14), "ff6e22" if i % 2 == 0 else "ffad38", Vector3(0.15, ang, 0.1), true)
		var luz := OmniLight3D.new()
		luz.name = "BrasaClareira"
		luz.position = centro + Vector3(0, 0.45, 0)
		luz.light_color = Color("ff7a2b")
		luz.light_energy = 0.95
		luz.omni_range = 3.2
		luz.distance_fade_enabled = true
		luz.distance_fade_begin = 22.0
		add_child(luz)
		_luzes.append(luz)


func _saida_lago() -> void:
	# Preserva o marcador SaidaLago em (17, 0, -18) e a área leste de combate (x=8..11).
	var poca_a := _solo(15.1, 17.1)
	_bloco(poca_a + Vector3(0, 0.02, 0), Vector3(2.2, 0.04, 1.55), "344148", Vector3(0, 0.22, 0))
	_bloco(poca_a + Vector3(0.18, 0.045, -0.1), Vector3(1.15, 0.055, 0.28), "593f2b", Vector3(0.03, -0.45, 0.04))
	var poca_b := _solo(16.2, 19.3)
	_bloco(poca_b + Vector3(0, 0.02, 0), Vector3(1.85, 0.04, 1.35), "2f3c44", Vector3(0, -0.35, 0))
	_bloco(poca_b + Vector3(-0.2, 0.045, 0.12), Vector3(0.95, 0.055, 0.24), "523927", Vector3(-0.04, 0.62, 0.02))

	# Cavaletes de advertência quebrados nos flancos norte e sul da boca do lago.
	for flanco in [[Vector2(15.2, 15.1), 0.28, "BarreiraLagoNorte"], [Vector2(15.5, 20.6), -0.34, "BarreiraLagoSul"]]:
		var coord: Vector2 = flanco[0]
		var giro: float = flanco[1]
		var p := _solo(coord.x, coord.y)
		_bloco_local(p, giro, Vector3(-0.32, 0.46, 0), Vector3(0.12, 1.02, 0.12), "5c3b27", Vector3(0, 0, 0.26))
		_bloco_local(p, giro, Vector3(0.32, 0.46, 0), Vector3(0.12, 1.02, 0.12), "5c3b27", Vector3(0, 0, -0.26))
		_bloco_local(p, giro, Vector3(0.0, 0.56, 0.09), Vector3(1.18, 0.14, 0.07), "785035", Vector3(0, 0, -0.14))
		_bloco_local(p, giro, Vector3(0.12, 0.12, -0.16), Vector3(0.68, 0.14, 0.16), "4d3221", Vector3(0, 0.4, 0))
		_colisor(flanco[2], p, Vector3(1.0, 0.96, 0.46), giro)

	# Tronco caído de deslizamento apoiado sobre o muro de rochas ao fundo (sem colisor extra).
	var t_fundo := _solo(18.05, 18.0)
	_bloco(t_fundo + Vector3(0.0, 0.92, 0.0), Vector3(0.46, 0.46, 4.9), "4a3122", Vector3(-0.18, 0.12, 0.25))
	_bloco(t_fundo + Vector3(-0.22, 1.18, -1.1), Vector3(0.16, 0.16, 1.45), "563a28", Vector3(-0.45, -0.58, 0.2))
	_bloco(t_fundo + Vector3(-0.15, 0.72, 1.25), Vector3(0.14, 0.14, 1.2), "563a28", Vector3(0.32, 0.48, -0.18))
	_bloco(t_fundo + Vector3(-0.35, 0.15, -1.8), Vector3(0.95, 0.30, 0.85), "534942", Vector3(0, 0.4, 0))


func _prenuncio_clareira() -> void:
	# Margem oeste na boca da clareira (~4 m antes de EntradaClareira): sinais de saque.
	var caixa := _solo(-3.25, 129.8)
	var giro := 0.38
	_bloco_local(caixa, giro, Vector3(0, 0.34, 0), Vector3(0.84, 0.68, 0.76), "744d31")
	for sx in [-0.40, 0.40]:
		_bloco_local(caixa, giro, Vector3(sx, 0.34, 0), Vector3(0.07, 0.72, 0.80), "4f3220")
	_bloco_local(caixa, giro, Vector3(0, 0.56, 0.02), Vector3(0.88, 0.06, 0.80), "2e2c35")
	# Tampa arrancada caída ao lado e tábua solta.
	_bloco_local(caixa, giro, Vector3(0.72, 0.12, 0.34), Vector3(0.74, 0.07, 0.52), "6c472e", Vector3(0.24, 0.52, -0.18))
	_colisor("CaixoteSaqueado", caixa, Vector3(0.92, 0.72, 0.84), giro)
	# Duas flechas de ladino cravadas na lateral do caixote.
	_flecha(caixa + Vector3(0.32, 0.46, 0.24), Vector3(-0.55, 0.35, -0.78))
	_flecha(caixa + Vector3(0.18, 0.66, -0.12), Vector3(0.38, -0.25, -0.42))
	_prop_glb(BARRIL, "BarrilTombadoTrilha", _solo(-4.85, 129.2), 1.02, 0.65, Vector3(PI * 0.48, 0.0, 0.12), true)
	_prop_glb(POTE_A, "PoteCaidoTrilha", _solo(-2.55, 130.5), 0.92, -0.8, Vector3(1.22, 0.0, 0.35), false)
	_fogueira(_solo(-4.45, 131.2), false)


func _emboscada_clareira() -> void:
	# 1. Carroça de suprimentos dos anões parada/inclinada no quadrante sudeste.
	var c := _solo(4.75, 138.2)
	var giro := -0.42
	var incl := Vector3(0.0, 0.0, -0.13)
	_bloco_local(c, giro, Vector3(0, 0.64, 0), Vector3(1.36, 0.12, 2.18), "6e472d", incl)
	for lado in [-1, 1]:
		_bloco_local(c, giro, Vector3(lado * 0.65, 0.96, 0), Vector3(0.09, 0.54, 2.18), "7c5234", incl)
		_bloco_local(c, giro, Vector3(lado * 0.67, 0.96, 0), Vector3(0.11, 0.07, 2.22), "302e38", incl)
		_bloco_local(c, giro, Vector3(lado * 0.48, 0.46, -1.68), Vector3(0.09, 0.09, 1.38), "5b3a25", Vector3(-0.26, 0.0, 0.0))
	_bloco_local(c, giro, Vector3(0, 0.96, -1.06), Vector3(1.36, 0.54, 0.09), "724b30", incl)
	_bloco_local(c, giro, Vector3(0, 0.72, 1.15), Vector3(1.32, 0.44, 0.08), "68432b", Vector3(1.12, 0.0, -0.13))
	# Friso de bronze discreto na frente da carroça (pertence aos anões).
	_bloco_local(c, giro, Vector3(0, 0.98, -1.12), Vector3(0.32, 0.32, 0.05), "b68242", Vector3(0, 0, PI * 0.25))
	# Eixos e 3 rodas presas (a traseira direita está solta no chão).
	for rz in [-0.72, 0.68]:
		_bloco_local(c, giro, Vector3(0, 0.42, rz), Vector3(1.62, 0.11, 0.11), "382924", incl)
	for roda in [Vector3(-0.78, 0.44, -0.72), Vector3(0.78, 0.36, -0.72), Vector3(-0.78, 0.44, 0.68)]:
		_bloco_local(c, giro, roda, Vector3(0.11, 0.74, 0.74), "4e3221", Vector3(0.0, 0.0, -0.13))
		_bloco_local(c, giro, roda, Vector3(0.13, 0.76, 0.14), "32303a", Vector3(0.45, 0.0, -0.13))
		_bloco_local(c, giro, roda, Vector3(0.13, 0.14, 0.76), "32303a", Vector3(0.45, 0.0, -0.13))
	# Carga dentro da carroça (sacos e caixote).
	_bloco_local(c, giro, Vector3(-0.22, 0.94, -0.35), Vector3(0.62, 0.48, 0.68), "866b4c", Vector3(0.06, 0.18, -0.12))
	_bloco_local(c, giro, Vector3(0.24, 0.90, 0.32), Vector3(0.56, 0.42, 0.56), "775a3d", Vector3(-0.08, -0.25, -0.16))
	_bloco_local(c, giro, Vector3(-0.18, 0.96, 0.55), Vector3(0.54, 0.46, 0.54), "67442c", Vector3(0.0, 0.1, -0.13))
	_colisor("CarrocaDosAnoes", c, Vector3(1.56, 1.18, 2.34), giro)
	# Roda solta no chão e flecha cravada na lateral da carroça.
	var roda_chao := _solo(5.85, 137.4)
	_bloco(roda_chao + Vector3(0, 0.08, 0), Vector3(0.74, 0.11, 0.74), "4e3221", Vector3(0.08, 0.4, -0.06))
	_bloco(roda_chao + Vector3(0, 0.09, 0), Vector3(0.76, 0.13, 0.14), "32303a", Vector3(0.08, 0.85, -0.06))
	_flecha(c + Vector3(-0.52, 1.05, 0.15), Vector3(0.25, 0.4, 1.05))
	_prop_glb(BARRIL, "BarrilCarroca", _solo(3.15, 136.65), 1.04, 0.25, Vector3(PI * 0.49, 0.0, -0.2), true)
	_prop_glb(POTE_B, "PoteCarroca", _solo(5.72, 139.25), 0.95, 1.1, Vector3(1.18, 0.0, 0.25), false)
	# Lanterna caída perto da carroça com brilho âmbar suave.
	var lant := _solo(3.92, 139.55)
	_bloco(lant + Vector3(0, 0.11, 0), Vector3(0.24, 0.22, 0.34), "2d2b35", Vector3(0.06, 0.65, 1.38))
	_bloco(lant + Vector3(0, 0.12, 0), Vector3(0.18, 0.18, 0.20), "ffbe59", Vector3(0.06, 0.65, 1.38), true)
	var luz_lant := OmniLight3D.new()
	luz_lant.name = "LanternaCaida"
	luz_lant.position = lant + Vector3(0, 0.34, 0)
	luz_lant.light_color = Color("ff9e3b")
	luz_lant.light_energy = 1.15
	luz_lant.omni_range = 3.8
	luz_lant.distance_fade_enabled = true
	luz_lant.distance_fade_begin = 22.0
	add_child(luz_lant)
	_luzes.append(luz_lant)

	# 2. Fogueira de pouso interrompida no lado oeste-sul da clareira.
	var fog := _solo(-4.2, 152.3)
	_fogueira(fog, true)
	var toco := _solo(-5.05, 152.95)
	_bloco(toco + Vector3(0, 0.21, 0), Vector3(0.46, 0.42, 0.46), "4c3223", Vector3(0, 0.2, 0))
	_bloco(toco + Vector3(0, 0.21, 0), Vector3(0.46, 0.42, 0.46), "4c3223", Vector3(0, 0.98, 0))
	_bloco(toco + Vector3(0, 0.425, 0), Vector3(0.40, 0.03, 0.40), "be8c57", Vector3(0, 0.55, 0))
	_colisor("TocoClareira", toco, Vector3(0.50, 0.45, 0.50))
	_prop_glb(POTE_A, "PanelaClareira", _solo(-3.55, 152.75), 0.90, 0.45, Vector3.ZERO, false)
	_prop_glb(CANECA, "CanecaClareira", _solo(-4.52, 151.62), 0.85, -0.7, Vector3(1.32, 0.0, 0.2), false)

	# 3. Posto de vigia dos ladinos no platô elevado oeste (longe de Ladino1 em -11, 8.5, -154).
	var vigia := _solo(-13.4, 152.2)
	var gv := 0.55
	_bloco_local(vigia, gv, Vector3(0, 0.30, 0), Vector3(0.76, 0.60, 0.70), "5f3f2a")
	_bloco_local(vigia, gv, Vector3(0, 0.52, 0), Vector3(0.80, 0.06, 0.74), "322f39")
	_bloco_local(vigia, gv, Vector3(-0.56, 0.14, 0.22), Vector3(0.92, 0.24, 0.38), "5b4b3d", Vector3(0, 0.35, 0))
	_bloco_local(vigia, gv, Vector3(-0.56, 0.16, 0.22), Vector3(0.24, 0.26, 0.40), "3f2a22", Vector3(0, 0.35, 0))
	_colisor("PostoVigiaPlato", vigia, Vector3(0.82, 0.64, 0.78), gv)
	_flecha(vigia + Vector3(0.32, 0.08, -0.25), Vector3(0.24, 0.1, -0.22))
	_flecha(vigia + Vector3(0.38, 0.08, -0.18), Vector3(0.18, -0.3, -0.28))
	_flecha(vigia + Vector3(0.26, 0.08, -0.20), Vector3(0.30, 0.5, -0.16))
	_fogueira(_solo(-12.55, 151.25), false)


func _transicao_cantaria() -> void:
	# Marco anão partido na subida (z = -167.8, bem aquém do limite de 50% em z = -176.25).
	var m := _solo(3.5, 167.8)
	var giro := -0.45
	_bloco_local(m, giro, Vector3(0, 0.14, 0), Vector3(0.92, 0.44, 0.88), "3e3c46")
	_bloco_local(m, giro, Vector3(0, 0.40, 0), Vector3(0.84, 0.10, 0.80), "6c676b")
	_bloco_local(m, giro, Vector3(0, 0.82, 0), Vector3(0.64, 0.76, 0.60), "4e4c57", Vector3(0.04, 0, -0.05))
	_bloco_local(m, giro, Vector3(0, 0.80, 0.32), Vector3(0.28, 0.28, 0.05), "b68242", Vector3(0, 0, PI * 0.25))
	_bloco_local(m, giro, Vector3(0, 0.48, 0), Vector3(0.70, 0.06, 0.66), "b68242")
	# Topo quebrado caído na margem ao lado.
	_bloco_local(m, giro, Vector3(0.66, 0.22, 0.42), Vector3(0.56, 0.44, 0.54), "4a4853", Vector3(0.42, 0.6, 1.15))
	_bloco_local(m, giro, Vector3(0.55, 0.10, -0.35), Vector3(0.26, 0.18, 0.24), "5b5862", Vector3(0.2, 0.8, 0.1))
	_colisor("MarcoAnaoPartido", m, Vector3(0.92, 1.24, 0.88), giro)


func _agrupar() -> void:
	_criar_lote("NarrativaBlocos", _blocos, _cores, false)
	_criar_lote("NarrativaBrasas", _acesos, _cores_acesas, true)
	_blocos.clear()
	_cores.clear()
	_acesos.clear()
	_cores_acesas.clear()


func _criar_lote(titulo: String, lista: Array[Transform3D], tons: PackedColorArray, aceso: bool) -> void:
	if lista.is_empty():
		return
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.use_colors = true
	lote.mesh = BoxMesh.new()
	lote.instance_count = lista.size()
	for i in lista.size():
		lote.set_instance_transform(i, lista[i])
		lote.set_instance_color(i, tons[i])
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.94
	if aceso:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var visual := MultiMeshInstance3D.new()
	visual.name = titulo
	visual.multimesh = lote
	visual.material_override = mat
	add_child(visual)
