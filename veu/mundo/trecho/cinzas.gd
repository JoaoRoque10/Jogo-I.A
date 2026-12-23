@tool
extends Node3D
## Atmosfera leve de cinzas ao vento restrita à primeira metade (z > -160).


func _ready() -> void:
	_emissor("CinzasPatio", Vector3(-2.0, 3.6, -8.0), Vector3(15.0, 2.8, 12.0), 20, 6.5, Color("dfd3c4"))
	_emissor("CinzasTrilha", Vector3(-2.0, 6.2, -76.0), Vector3(15.0, 4.2, 46.0), 24, 7.5, Color("cfc9c4"))
	_emissor("CinzasClareira", Vector3(0.0, 9.2, -145.0), Vector3(12.0, 3.0, 11.0), 18, 6.5, Color("d4cec9"))


func _emissor(titulo: String, pos: Vector3, extents: Vector3, quantidade: int, vida: float, base_cor: Color) -> void:
	var floco := BoxMesh.new()
	floco.size = Vector3(0.048, 0.018, 0.042)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	floco.material = mat

	var p := CPUParticles3D.new()
	p.name = titulo
	p.position = pos
	p.mesh = floco
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.local_coords = true
	p.amount = quantidade
	p.lifetime = vida
	p.preprocess = vida * 0.5
	p.fixed_fps = 24
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	# Deriva suave para sudeste, afastando-se do limite de 50% ao norte.
	p.direction = Vector3(-0.65, -0.25, 0.35)
	p.spread = 26.0
	p.initial_velocity_min = 0.18
	p.initial_velocity_max = 0.42
	p.gravity = Vector3(-0.06, -0.05, 0.04)
	p.scale_amount_min = 0.65
	p.scale_amount_max = 1.45
	p.angular_velocity_min = -45.0
	p.angular_velocity_max = 45.0

	var grad := Gradient.new()
	var c0 := Color(base_cor.r, base_cor.g, base_cor.b, 0.0)
	var c1 := Color(base_cor.r, base_cor.g, base_cor.b, 0.52)
	var c2 := Color(base_cor.r, base_cor.g, base_cor.b, 0.34)
	var c3 := Color(base_cor.r, base_cor.g, base_cor.b, 0.0)
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.78, 1.0])
	grad.colors = PackedColorArray([c0, c1, c2, c3])
	p.color_ramp = grad

	add_child(p)
