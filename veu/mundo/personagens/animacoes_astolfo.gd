extends RefCounted
## Converte as animações Mixamo do pacote Unarmed (Walk e Run) em In-Place para o esqueleto de Astolfo.

const FONTES := {
	&"Walking_A": preload("res://mundo/personagens/Unarmed Walk Forward.fbx"),
	&"Running_A": preload("res://mundo/personagens/Unarmed Run Forward.fbx"),
}

const MAPA_OSSOS := {
	"hips": "mixamorig_Hips",
	"spine": "mixamorig_Spine1",
	"chest": "mixamorig_Spine2",
	"head": "mixamorig_Head",
	"upperarm.l": "mixamorig_LeftArm",
	"lowerarm.l": "mixamorig_LeftForeArm",
	"hand.l": "mixamorig_LeftHand",
	"upperarm.r": "mixamorig_RightArm",
	"lowerarm.r": "mixamorig_RightForeArm",
	"hand.r": "mixamorig_RightHand",
	"upperleg.l": "mixamorig_LeftUpLeg",
	"lowerleg.l": "mixamorig_LeftLeg",
	"foot.l": "mixamorig_LeftFoot",
	"upperleg.r": "mixamorig_RightUpLeg",
	"lowerleg.r": "mixamorig_RightLeg",
	"foot.r": "mixamorig_RightFoot",
}

# Ampliação da passada (rotação da coxa + deslocamento Z de upperleg dentro da armadura)
# calibrada para aproximar o alcance das pernas curtas de Astolfo ao próprio rig KayKit.
const PASSADA := {
	&"Walking_A": {"pitch_amp": 1.45, "z_amp": 0.14},
	&"Running_A": {"pitch_amp": 1.35, "z_amp": 0.14},
}

# Correção vertical da raiz em mm ao longo de cada ciclo completo (escala 0,64)
# após nivelamento suave das botas rígidas (±14°/7°) e ampliação da passada,
# preservando apoio no solo e fase aérea na corrida.
const ALTURAS_SOLO := {
	&"Walking_A": [
		-4, -2, 1, -2, -2, 5, 11, 17, 17, 15, 13, 10, 5, -6,
		-18, -28, -28, -23, -18, -13, -10, -6, -5, -4, -6, -7, -8, -8,
		-9, 6, 9, 1, -9, -22, -29, -26, -22, -18, -14, -10, -7, -4,
	],
	&"Running_A": [
		17, 5, -3, -11, -20, -5, 2, -8, -22, -19, -12, -4, -2,
		11, -1, -7, 6, 19, 10, -7, -9, -4, 2, 1, 17,
	],
}

# Ajuste de empunhadura da lança em handslot.r (eixo Z local) e abertura do punho (eixo FORWARD global)
# para manter ponta e cabo acima do piso e fora da área do elmo/pluma durante cada ciclo.
const EMPUNHADURA := {
	&"Walking_A": {"slot_deg": -85.0, "hand_fwd_deg": -35.0},
	&"Running_A": {"slot_deg": -45.0, "hand_fwd_deg": -35.0},
}

const LIMITE_INCLINACAO_PE_DEG := 14.0

static var _cache := {}


static func criar(tipo: StringName, visual: Node3D, referencia_repouso: Animation) -> Animation:
	if _cache.has(tipo):
		return (_cache[tipo] as Animation).duplicate()

	var fonte: PackedScene = FONTES[tipo]
	var dst_skel := visual.find_child("Skeleton3D", true, false) as Skeleton3D
	var fbx := fonte.instantiate() as Node3D
	var src_skel := fbx.find_child("Skeleton3D", true, false) as Skeleton3D
	var src_ap := fbx.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var nome_origem: String = src_ap.get_animation_list()[0]
	var src_anim: Animation = src_ap.get_animation(nome_origem)

	var amostras: int = maxi(16, roundi(src_anim.length * 30.0))
	var alturas: Array = ALTURAS_SOLO[tipo]
	var empunhadura: Dictionary = EMPUNHADURA[tipo]
	var caminho_esqueleto := String(visual.get_path_to(dst_skel))

	var trilhas_pos := {}
	var trilhas_rot := {}
	for tr in src_anim.get_track_count():
		var osso := String(src_anim.track_get_path(tr).get_concatenated_subnames())
		if src_anim.track_get_type(tr) == Animation.TYPE_POSITION_3D:
			trilhas_pos[osso] = tr
		elif src_anim.track_get_type(tr) == Animation.TYPE_ROTATION_3D:
			trilhas_rot[osso] = tr

	var src_hips: int = src_skel.find_bone("mixamorig_Hips")
	var src_fl: int = src_skel.find_bone("mixamorig_LeftFoot")
	var src_fr: int = src_skel.find_bone("mixamorig_RightFoot")
	var dst_hips: int = dst_skel.find_bone("hips")
	var dst_ul: int = dst_skel.find_bone("upperleg.l")
	var dst_ur: int = dst_skel.find_bone("upperleg.r")
	var dst_hand_r: int = dst_skel.find_bone("hand.r")
	var dst_slot_r: int = dst_skel.find_bone("handslot.r")
	var passada: Dictionary = PASSADA[tipo]
	var pitch_amp: float = float(passada["pitch_amp"])
	var z_amp: float = float(passada["z_amp"])

	var src_hips_rest: Transform3D = src_skel.get_bone_global_rest(src_hips)
	var src_perna: float = (
		src_skel.get_bone_global_rest(src_skel.find_bone("mixamorig_LeftUpLeg")).origin.y
		- src_skel.get_bone_global_rest(src_skel.find_bone("mixamorig_LeftToeBase")).origin.y
	)
	var dst_perna: float = (
		dst_skel.get_bone_global_rest(dst_skel.find_bone("upperleg.l")).origin.y
		- dst_skel.get_bone_global_rest(dst_skel.find_bone("toes.l")).origin.y
	)
	var escala_perna: float = dst_perna / src_perna

	var p0: Vector3 = src_anim.position_track_interpolate(trilhas_pos["mixamorig_Hips"], 0.0)
	var p1: Vector3 = src_anim.position_track_interpolate(trilhas_pos["mixamorig_Hips"], src_anim.length)

	# Pré-calcula quadros de origem e alcance longitudinal máximo do pé em relação ao quadril.
	var src_frames := []
	var max_rel_fz := 0.0
	for passo in range(amostras + 1):
		var alfa: float = float(passo) / float(amostras)
		var instante: float = src_anim.length * alfa
		var s_pos := []
		var s_rot := []
		for i in src_skel.get_bone_count():
			var nome_src: String = src_skel.get_bone_name(i)
			s_pos.append(
				src_anim.position_track_interpolate(trilhas_pos[nome_src], instante)
				if trilhas_pos.has(nome_src)
				else src_skel.get_bone_rest(i).origin
			)
			s_rot.append(
				src_anim.rotation_track_interpolate(trilhas_rot[nome_src], instante)
				if trilhas_rot.has(nome_src)
				else src_skel.get_bone_rest(i).basis.get_rotation_quaternion()
			)
		var sg: Array = _cinematica_direta(src_skel, s_pos, s_rot)
		src_frames.append(sg)
		var hz: float = sg[src_hips].origin.z
		max_rel_fz = maxf(max_rel_fz, maxf(absf(sg[src_fl].origin.z - hz), absf(sg[src_fr].origin.z - hz)))

	# Referência de hemisfério de quatérnions a partir de Idle_A para transição suave.
	var ref_rot := {}
	for i in dst_skel.get_bone_count():
		ref_rot[i] = dst_skel.get_bone_rest(i).basis.get_rotation_quaternion()
	if referencia_repouso:
		for tr in referencia_repouso.get_track_count():
			if referencia_repouso.track_get_type(tr) == Animation.TYPE_ROTATION_3D:
				var idx: int = dst_skel.find_bone(String(referencia_repouso.track_get_path(tr).get_concatenated_subnames()))
				if idx >= 0:
					ref_rot[idx] = referencia_repouso.rotation_track_interpolate(tr, 0.0)

	var clipe := Animation.new()
	clipe.length = src_anim.length
	clipe.loop_mode = Animation.LOOP_LINEAR

	var tr_raiz: int = clipe.add_track(Animation.TYPE_POSITION_3D)
	clipe.track_set_path(tr_raiz, NodePath("."))

	var tr_hips_pos: int = clipe.add_track(Animation.TYPE_POSITION_3D)
	clipe.track_set_path(tr_hips_pos, NodePath(caminho_esqueleto + ":hips"))

	var tr_ul_pos: int = clipe.add_track(Animation.TYPE_POSITION_3D)
	clipe.track_set_path(tr_ul_pos, NodePath(caminho_esqueleto + ":upperleg.l"))

	var tr_ur_pos: int = clipe.add_track(Animation.TYPE_POSITION_3D)
	clipe.track_set_path(tr_ur_pos, NodePath(caminho_esqueleto + ":upperleg.r"))

	var tr_rot_destino := {}
	var rot_anterior := {}
	for dst_idx in dst_skel.get_bone_count():
		var nome_osso: String = dst_skel.get_bone_name(dst_idx)
		if MAPA_OSSOS.has(nome_osso) or dst_idx == dst_slot_r:
			var tr: int = clipe.add_track(Animation.TYPE_ROTATION_3D)
			clipe.track_set_path(tr, NodePath(caminho_esqueleto + ":" + nome_osso))
			tr_rot_destino[dst_idx] = tr
			rot_anterior[dst_idx] = ref_rot[dst_idx]

	var ajuste_punho_lanca := Basis(Vector3.FORWARD, deg_to_rad(float(empunhadura["hand_fwd_deg"])))
	var encaixe_lanca: Quaternion = (
		dst_skel.get_bone_rest(dst_slot_r).basis
		* Basis(Vector3.BACK, deg_to_rad(float(empunhadura["slot_deg"])))
	).get_rotation_quaternion()
	var limite_rad: float = deg_to_rad(LIMITE_INCLINACAO_PE_DEG)

	var pos_primeiro_hips := Vector3.ZERO
	var pos_primeiro_ul := Vector3.ZERO
	var pos_primeiro_ur := Vector3.ZERO
	var rot_primeiro := {}

	for passo in range(amostras + 1):
		var alfa: float = float(passo) / float(amostras)
		var instante: float = src_anim.length * alfa
		var src_global: Array = src_frames[passo]

		var d_pos := []
		var d_rot := []
		var dst_global := []
		dst_global.resize(dst_skel.get_bone_count())
		for i in dst_skel.get_bone_count():
			d_pos.append(dst_skel.get_bone_rest(i).origin)
			d_rot.append(dst_skel.get_bone_rest(i).basis.get_rotation_quaternion())

		if passo == amostras:
			d_pos[dst_hips] = pos_primeiro_hips
			d_pos[dst_ul] = pos_primeiro_ul
			d_pos[dst_ur] = pos_primeiro_ur
		else:
			var hips_origem: Vector3 = src_global[src_hips].origin
			var avanco_base: Vector3 = p0.lerp(p1, alfa)
			var delta_hips: Vector3 = Vector3(
				hips_origem.x - avanco_base.x,
				hips_origem.y - src_hips_rest.origin.y,
				hips_origem.z - avanco_base.z
			) * escala_perna
			d_pos[dst_hips] = dst_skel.get_bone_rest(dst_hips).origin + delta_hips

			var rel_l: float = clampf((src_global[src_fl].origin.z - hips_origem.z) / maxf(max_rel_fz, 0.001), -1.0, 1.0)
			var rel_r: float = clampf((src_global[src_fr].origin.z - hips_origem.z) / maxf(max_rel_fz, 0.001), -1.0, 1.0)
			d_pos[dst_ul] = dst_skel.get_bone_rest(dst_ul).origin + Vector3(0.0, 0.0, rel_l * z_amp)
			d_pos[dst_ur] = dst_skel.get_bone_rest(dst_ur).origin + Vector3(0.0, 0.0, rel_r * z_amp)
			if passo == 0:
				pos_primeiro_hips = d_pos[dst_hips]
				pos_primeiro_ul = d_pos[dst_ul]
				pos_primeiro_ur = d_pos[dst_ur]

		d_rot[dst_slot_r] = encaixe_lanca

		for dst_idx in dst_skel.get_bone_count():
			var nome_dst: String = dst_skel.get_bone_name(dst_idx)
			var pai: int = dst_skel.get_bone_parent(dst_idx)
			var global_pai: Transform3D = dst_global[pai] if pai >= 0 else Transform3D.IDENTITY
			if MAPA_OSSOS.has(nome_dst):
				if passo == amostras:
					d_rot[dst_idx] = rot_primeiro[dst_idx]
				else:
					var src_idx: int = src_skel.find_bone(MAPA_OSSOS[nome_dst])
					var sg: Basis = src_global[src_idx].basis.orthonormalized()
					var sr: Basis = src_skel.get_bone_global_rest(src_idx).basis.orthonormalized()
					var dr: Basis = dst_skel.get_bone_global_rest(dst_idx).basis.orthonormalized()
					var delta_g: Basis = sg * sr.inverse()
					if (dst_idx == dst_ul or dst_idx == dst_ur) and pitch_amp != 1.0:
						var dir_coxa: Vector3 = delta_g * Vector3.DOWN
						var pitch_orig: float = atan2(dir_coxa.z, -dir_coxa.y)
						var pitch_novo: float = clampf(pitch_orig * pitch_amp, deg_to_rad(-65.0), deg_to_rad(80.0))
						delta_g = Basis(Vector3.RIGHT, -(pitch_novo - pitch_orig)) * delta_g
					var alvo_g: Basis = delta_g * dr
					if dst_idx == dst_hand_r:
						alvo_g = ajuste_punho_lanca * alvo_g
					elif nome_dst == "foot.l" or nome_dst == "foot.r":
						# Como as botas blindadas de Astolfo não dobram no metatarso, limita a inclinação
						# longitudinal do solado para evitar que o bico ou calcanhar afunde no piso.
						var frente_pe: Vector3 = delta_g * Vector3.BACK
						var inclinacao: float = asin(clampf(-frente_pe.y, -1.0, 1.0))
						var desejada: float = clampf(inclinacao, -limite_rad, limite_rad * 0.5)
						if absf(desejada - inclinacao) > 0.001:
							var eixo_lateral: Vector3 = Vector3.UP.cross(frente_pe).normalized()
							if eixo_lateral.length() > 0.1:
								alvo_g = Basis(eixo_lateral, desejada - inclinacao) * alvo_g
					var local_b: Basis = (global_pai.basis.orthonormalized().inverse() * alvo_g).orthonormalized()
					d_rot[dst_idx] = local_b.get_rotation_quaternion()
					if passo == 0:
						rot_primeiro[dst_idx] = d_rot[dst_idx]
			dst_global[dst_idx] = global_pai * Transform3D(Basis(d_rot[dst_idx]), d_pos[dst_idx])

		var altura_mm: float = float(alturas[mini(passo, alturas.size() - 1)])
		clipe.position_track_insert_key(tr_raiz, instante, Vector3.UP * (altura_mm * 0.001))
		clipe.position_track_insert_key(tr_hips_pos, instante, d_pos[dst_hips])
		clipe.position_track_insert_key(tr_ul_pos, instante, d_pos[dst_ul])
		clipe.position_track_insert_key(tr_ur_pos, instante, d_pos[dst_ur])

		for dst_idx in tr_rot_destino:
			var q: Quaternion = d_rot[dst_idx]
			var anterior: Quaternion = rot_anterior[dst_idx]
			if q.dot(anterior) < 0.0:
				q = -q
			rot_anterior[dst_idx] = q
			clipe.rotation_track_insert_key(tr_rot_destino[dst_idx], instante, q)

	fbx.free()
	_cache[tipo] = clipe
	return clipe.duplicate()


static func _cinematica_direta(skel: Skeleton3D, pos_local: Array, rot_local: Array) -> Array:
	var n: int = skel.get_bone_count()
	var global := []
	global.resize(n)
	for i in n:
		var t := Transform3D(Basis(rot_local[i]), pos_local[i])
		var pai: int = skel.get_bone_parent(i)
		global[i] = (global[pai] * t) if pai >= 0 else t
	return global
