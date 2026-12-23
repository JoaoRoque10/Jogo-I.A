@tool
extends Node3D
## Primitivas compartilhadas pelas peças provisórias da sala.

var _materiais := {}
var _cubo := BoxMesh.new()
var _sombra: StandardMaterial3D


func sombra(pos: Vector3, tamanho: Vector2) -> void:
	if not _sombra:
		var tex := GradientTexture2D.new()
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.gradient = Gradient.new()
		tex.gradient.colors = PackedColorArray([Color("090509de"), Color("09050900")])
		_sombra = StandardMaterial3D.new()
		_sombra.albedo_texture = tex
		_sombra.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_sombra.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var plano := PlaneMesh.new()
	plano.size = tamanho
	var mancha := MeshInstance3D.new()
	mancha.mesh = plano
	mancha.material_override = _sombra
	mancha.position = pos + Vector3.UP * 0.015
	mancha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mancha)


func caixa(pai: Node3D, pos: Vector3, tamanho: Vector3, cor: String, acesa := false) -> MeshInstance3D:
	return _peca(pai, _cubo, pos, tamanho, cor, acesa)


func cilindro(pai: Node3D, pos: Vector3, raio: float, altura: float, cor: String, topo := 1.0) -> MeshInstance3D:
	var malha := CylinderMesh.new()
	malha.radial_segments = 12
	malha.rings = 0
	malha.bottom_radius = raio
	malha.top_radius = raio * topo
	malha.height = altura
	return _peca(pai, malha, pos, Vector3.ONE, cor, false)


func _peca(pai: Node3D, malha: Mesh, pos: Vector3, tamanho: Vector3, cor: String, acesa: bool) -> MeshInstance3D:
	var chave := cor + str(acesa)
	if not _materiais.has(chave):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(cor)
		if acesa:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materiais[chave] = mat
	var peca := MeshInstance3D.new()
	peca.mesh = malha
	peca.material_override = _materiais[chave]
	peca.position = pos
	peca.scale = tamanho
	pai.add_child(peca)
	return peca


func painel(pai: Node3D, pos: Vector3, tamanho: Vector2, textura: Texture2D, deitado := false) -> void:
	var malha := QuadMesh.new()
	malha.size = tamanho
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = textura
	if not deitado:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var peca := MeshInstance3D.new()
	peca.mesh = malha
	peca.material_override = mat
	peca.position = pos
	if deitado:
		peca.rotation_degrees.x = -90
	pai.add_child(peca)


func colisao(pai: Node3D, pos: Vector3, tamanho: Vector3) -> void:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tamanho
	corpo.position = pos
	corpo.add_child(forma)
	pai.add_child(corpo)


func luz(pai: Node3D, pos: Vector3, cor: String, energia: float, alcance: float) -> OmniLight3D:
	var fonte := OmniLight3D.new()
	fonte.position = pos
	fonte.light_color = Color(cor)
	fonte.light_energy = energia
	fonte.omni_range = alcance
	pai.add_child(fonte)
	return fonte


func vela(pai: Node3D, base: Vector3, altura: float) -> void:
	cilindro(pai, base + Vector3.UP * 0.025, 0.115, 0.05, "a67c42")
	cilindro(pai, base + Vector3.UP * altura / 2, 0.065, altura, "ffe2a7")
	var chama := caixa(pai, base + Vector3.UP * (altura + 0.065), Vector3(0.07, 0.14, 0.07), "ffefab", true)
	chama.rotation.z = 0.15
