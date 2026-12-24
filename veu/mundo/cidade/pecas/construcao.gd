@tool
extends StaticBody3D
## Coordenadas locais. A origem de cada espaço fica na cota do piso acabado.
const PEDRA := "515764"
const BORDA := "787879"
const FERRO := "2e313a"
const OURO := "b58a4a"
const MADEIRA := "754830"
const FUNDO := "202129"
const FOGO := "ffad47"
const LUZ := "ffe198"
const CIANO := "36c9ff"
const CIANO_LUZ := "9bf2ff"
const ARDOSIA := "383f50"
const SHADER_CANTARIA := preload("res://mundo/cidade/pecas/cantaria_ana.gdshader")
const SHADER_LAVA := preload("res://mundo/cidade/pecas/lava_forja.gdshader")
const TEX_PEDRA := preload("res://mundo/assets/texturas/T_UnevenBrick_BaseColor.png")
const NORM_PEDRA := preload("res://mundo/assets/texturas/T_UnevenBrick_Normal.png")
const TEX_MADEIRA := preload("res://mundo/assets/texturas/T_WoodTrim_BaseColor.png")
const TEX_METAL := preload("res://mundo/assets/texturas/T_MetalOrnaments_BaseColor.png")
const TEX_LAVA := preload("res://mundo/assets/texturas/Lava.png")

static var _mat_opaco: ShaderMaterial
static var _mat_brilho: ShaderMaterial
static var _mat_chama: ShaderMaterial
var _focos := {}
var limites_lente: Array[AABB] = []

var _lotes := {}
var corte := INF
var _bloco := BoxMesh.new()


func _ready() -> void:
	volume()
	detalhar()
	_finalizar()


func volume() -> void:
	pass


func detalhar() -> void:
	pass


func bloco(p: Vector3, tam: Vector3, cor := PEDRA, solido := false, rot := Vector3.ZERO, tijolo := false) -> void:
	var base := Basis.from_euler(rot)
	if solido:
		colisao(p, tam, base)
	var brilho := cor == FOGO or cor == LUZ or cor == CIANO or cor == CIANO_LUZ
	var chave := Vector2(corte, 1 if brilho else 0)
	if not _lotes.has(chave):
		_lotes[chave] = []
	_lotes[chave].append([Transform3D(base*Basis.from_scale(tam),p), Color(Color(cor), 0.0 if tijolo else 1.0)])


func colisao(p: Vector3, tam: Vector3, base := Basis.IDENTITY) -> void:
	var caixa := BoxShape3D.new()
	caixa.size = tam
	var corpo := CollisionShape3D.new()
	corpo.shape = caixa
	corpo.transform = Transform3D(base,p)
	add_child(corpo)


static func _material_compartilhado(brilho: bool) -> ShaderMaterial:
	if brilho:
		if not _mat_brilho:
			_mat_brilho = ShaderMaterial.new()
			_mat_brilho.shader = SHADER_LAVA
			_mat_brilho.set_shader_parameter("tex_lava", TEX_LAVA)
		return _mat_brilho
	if not _mat_opaco:
		_mat_opaco = ShaderMaterial.new()
		_mat_opaco.shader = SHADER_CANTARIA
		_mat_opaco.set_shader_parameter("tex_tijolo", preload("res://mundo/assets/texturas/T_Brick_BaseColor.png"))
		_mat_opaco.set_shader_parameter("norm_tijolo", preload("res://mundo/assets/texturas/T_Brick_Normal.png"))
		_mat_opaco.set_shader_parameter("tex_pedra", TEX_PEDRA)
		_mat_opaco.set_shader_parameter("norm_pedra", NORM_PEDRA)
		_mat_opaco.set_shader_parameter("tex_madeira", TEX_MADEIRA)
		_mat_opaco.set_shader_parameter("tex_metal", TEX_METAL)
	return _mat_opaco


func _finalizar() -> void:
	for chave in _lotes:
		var lista: Array = _lotes[chave]
		var lotes := MultiMesh.new()
		lotes.transform_format = MultiMesh.TRANSFORM_3D
		lotes.use_colors = true
		lotes.mesh = _bloco
		lotes.instance_count = lista.size()
		for i in lista.size():
			lotes.set_instance_transform(i, lista[i][0])
			lotes.set_instance_color(i, lista[i][1])
		var v := MultiMeshInstance3D.new()
		v.multimesh = lotes
		v.material_override = _material_compartilhado(chave.y > 0)
		add_child(v)
		if is_finite(chave.x):
			v.add_to_group("ocultar_frente")
			v.set_meta("limiar",chave.x)
	_lotes.clear()
	_montar_chamas()


func chama(p: Vector3, diametro := 2.8) -> void:
	if not _focos.has(corte):
		_focos[corte] = []
	_focos[corte].append(Transform3D(Basis.from_scale(Vector3.ONE * diametro), p))


func _montar_chamas() -> void:
	if _focos.is_empty():
		return
	if not _mat_chama:
		_mat_chama = ShaderMaterial.new()
		_mat_chama.shader = preload("res://mundo/cidade/pecas/chamas.gdshader")
		_mat_chama.set_shader_parameter("ruido", TEX_LAVA)
	for limiar in _focos:
		var lista: Array = _focos[limiar]
		var lote := MultiMesh.new()
		lote.transform_format = MultiMesh.TRANSFORM_3D
		lote.mesh = QuadMesh.new()
		lote.instance_count = lista.size()
		for i in lista.size():
			lote.set_instance_transform(i, lista[i])
		var v := MultiMeshInstance3D.new()
		v.multimesh = lote
		v.material_override = _mat_chama
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		v.extra_cull_margin = 2.0
		v.visibility_range_end = 50.0
		add_child(v)
		if is_finite(limiar):
			v.add_to_group("ocultar_frente")
			v.set_meta("limiar",limiar)
	_focos.clear()


func piso(x: float,z: float,w: float,d: float,y := 0.0,cor := PEDRA) -> void:
	bloco(Vector3(x,y-0.52,z),Vector3(w,1.04,d),cor,true)


func mureta(x: float,z: float,w: float,d: float,y := 0.0) -> void:
	bloco(Vector3(x,y+0.55,z),Vector3(w,1.1,d),PEDRA,true)
	bloco(Vector3(x,y+1.13,z),Vector3(w+0.1,0.14,d+0.1),BORDA)


func rampa(a: Vector3,b: Vector3,largura: float) -> void:
	# As extremidades do plano superior coincidem com as duas cotas.
	var eixo := b-a
	var angulo := atan2(eixo.y, eixo.slide(Vector3.UP).length())
	var rot := Vector3(angulo, atan2(-eixo.x,-eixo.z),0)
	var base := Basis.from_euler(rot)
	var meio := (a+b)/2.0
	bloco(meio-base.y*0.36,Vector3(largura,0.72,eixo.length()),PEDRA,true,rot)
	for lado in [-1,1]:
		var bordo: Vector3 = meio+base.x*lado*(largura/2-0.24)
		bloco(bordo+base.y*0.43,Vector3(0.48,1.46,eixo.length()+0.42),FERRO,true,rot)
		bloco(bordo+base.y*1.16,Vector3(0.56,0.11,eixo.length()),OURO,false,rot)
	for i in int(eixo.length()):
		bloco(a.lerp(b,(i+0.5)/int(eixo.length()))+base.y*0.008,Vector3(largura-1.0,0.018,0.065),BORDA,false,rot)


func luz(p: Vector3,alcance := 6.0,energia := 2.4) -> void:
	luz_cor(p, Color("ff9137"), alcance, energia)


func luz_cor(p: Vector3, cor: Color, alcance := 6.0, energia := 2.4) -> void:
	var lampada := OmniLight3D.new()
	lampada.position = p
	lampada.light_color = cor
	lampada.light_energy = energia
	lampada.omni_range = alcance
	lampada.shadow_enabled = false
	lampada.distance_fade_enabled = true
	lampada.distance_fade_begin = 31
	lampada.distance_fade_length = 12
	add_child(lampada)


func losango(p: Vector3,r: float,cor := OURO) -> void:
	bloco(p,Vector3(r, r, 0.12),cor,false,Vector3(0,0,PI/4))


func arco(p: Vector3,r: float,h: float,esp: float,prof: float,cor := BORDA) -> void:
	for lado in [-1,1]:
		bloco(p+Vector3(lado*(r+esp/2),h/2,0),Vector3(esp,h,prof),cor)
	for i in 15:
		var ang := (i+0.5)*PI/15
		var radial := Vector3(cos(ang),sin(ang),0)
		var meio := p+Vector3.UP*h+radial*(r+esp/2)
		bloco(meio,Vector3(esp,PI*(r+esp*0.8)/15,prof),cor,false,Vector3(0,0,ang))


func pilar(x: float,z: float,altura: float,w: float,solido := true) -> void:
	bloco(Vector3(x,altura/2,z),Vector3(w,altura,w),PEDRA,solido)
	for y in [0.32,altura-0.32]:
		bloco(Vector3(x,y,z),Vector3(w*1.23,0.64,w*1.23),BORDA)
		bloco(Vector3(x,y,z),Vector3(w*1.27,0.14,w*1.27),OURO)


func guardiao(p: Vector3) -> void:
	var estatua := preload("res://mundo/cidade/pecas/guardiao.gd").new()
	estatua.position = p
	add_child(estatua)


func ladrilho(x: float,z: float,nx: int,nz: int,passo := 2.0, y := 0.0) -> void:
	var tons := ["686970","63646b","6b6b6f","5d606a","747377"]
	for i in nx:
		for j in nz:
			var centro := Vector3(x+(i-(nx-1)*0.5)*passo,y+0.009,z+(j-(nz-1)*0.5)*passo)
			bloco(centro, Vector3(passo-0.04,0.019,passo-0.04),tons[(i*17+j*3+i*j)%5])


func parede_frontal(meia: float,z: float,altura: float,vao: float,cor := PEDRA) -> void:
	corte = z+1.4
	for lado in [-1,1]:
		bloco(Vector3((meia+vao)*0.5*lado,altura/2,z),Vector3(meia-vao,altura,0.55),cor,true)
	bloco(Vector3(0,altura-0.46,z),Vector3(2*vao,0.92,0.55),cor)
	corte = INF


func cantaria(x: float,z: float,largura: float,altura: float,base := 0.0) -> void:
	var tons := ["585961","666670","717079","5e606b","60636c"]
	var n := ceili(largura/1.6)
	var fiadas := ceili(altura/0.74)
	for j in fiadas:
		var h := altura/fiadas
		var w := largura/n
		var inicio := -largura*0.5
		for i in n+j%2:
			var l := w*0.5 if j%2 == 1 and (i == 0 or i == n) else w
			bloco(Vector3(x+inicio+l/2,base+h*(j+0.5),z),Vector3(l-0.038,h-0.036,0.15),tons[(i*7+j*3+i*j)%5],false,Vector3.ZERO,true)
			inicio += l


func friso(x: float,y: float,z: float,w: float) -> void:
	bloco(Vector3(x,y,z),Vector3(w,0.83,0.31),FERRO)
	for lado in [-1,1]:
		bloco(Vector3(x,y+lado*0.38,z+0.14),Vector3(w,0.12,0.23),OURO)
	var n := maxi(1,int(w/0.96))
	for i in n:
		var p := Vector3(x+w*((i+0.5)/n-0.5),y,z+0.18)
		losango(p,0.47,OURO)
		losango(p+Vector3.BACK*0.08,0.28,FERRO)


func estandarte(p: Vector3, tecido := "253743") -> void:
	bloco(p,Vector3(1.46,4.8,0.13),tecido)
	bloco(p+Vector3.UP*2.38,Vector3(1.99,0.14,0.23),OURO)
	for lado in [-1,1]:
		bloco(p+Vector3(0.69*lado,0,0.08),Vector3(0.065,4.76,0.07),OURO)
	losango(p+Vector3.BACK*0.11,0.88,OURO)
	losango(p+Vector3.BACK*0.19,0.62,FERRO)
	losango(p+Vector3.BACK*0.25,0.29,OURO)
	bloco(p+Vector3(0,-1.14,0.13), Vector3(0.09,1.48,0.12),OURO)


func torre(x: float,z: float,w: float,h: float) -> void:
	bloco(Vector3(x,h/2,z),Vector3(w,h,w),PEDRA)
	cantaria(x,z+w/2,w,h)
	for lado in [-1,1]:
		bloco(Vector3(x+lado*(w/2-0.21),h/2,z+w/2),Vector3(0.5,h,0.45),BORDA)
	bloco(Vector3(x,h,z),Vector3(w+0.64,0.48,w+0.64),BORDA)
	friso(x,h-0.8,z+w/2+0.23,w+0.28)
	var n := maxi(3,ceili(w/1.5))
	for i in n:
		var d := w*(float(i)/(n-1)-0.5)
		for s in [-1,1]:
			bloco(Vector3(x+d,h+0.68,z+s*w/2),Vector3(0.84,1,0.84),BORDA)
			if i>0 and i<n-1:
				bloco(Vector3(x+s*w/2,h+0.68,z+d),Vector3(0.84,1,0.84),BORDA)
	estandarte(Vector3(x,h-4.5,z+w/2+0.33), "8a3927" if name == &"Castelo" else "253743")


func braseiro(p: Vector3) -> void:
	limites_lente.append(AABB(p + Vector3(-0.49,0,-0.49), Vector3(0.98,2.12,0.98)))
	bloco(p+Vector3.UP*0.56,Vector3(0.54,1.12,0.54),FERRO)
	bloco(p+Vector3.UP*1.07,Vector3(0.88,0.22,0.88),OURO)
	bloco(p+Vector3.UP*1.20,Vector3(0.64,0.11,0.64),FOGO)
	for lado in [-1,1]:
		bloco(p+Vector3(lado*0.37,1.21,0),Vector3(0.10,0.19,0.84),FERRO)
		bloco(p+Vector3(0,1.21,lado*0.37),Vector3(0.64,0.19,0.10),FERRO)
	chama(p+Vector3.UP*1.59)
	bloco(p+Vector3.UP*0.17,Vector3(0.78,0.34,0.78),BORDA)
	bloco(p+Vector3.UP*0.92,Vector3(0.76,0.16,0.76),FERRO)
	luz(p+Vector3.UP*1.67,6.4,3.6)


func janela(p: Vector3) -> void:
	bloco(p,Vector3(1.07,1.9,0.25),FERRO)
	bloco(p+Vector3.BACK*0.13,Vector3(0.81,1.58,0.15),FOGO)
	bloco(p+Vector3.BACK*0.23,Vector3(0.11,1.7,0.13),FERRO)
	bloco(p+Vector3(0,0.23,0.23),Vector3(1,0.1,0.13),FERRO)
	bloco(p+Vector3(0,-1,0),Vector3(1.36,0.18,0.52),BORDA)


func objeto(modelo: Mesh,p: Vector3,fator: float,giro := 0.0) -> void:
	var m := MeshInstance3D.new()
	var box := modelo.get_aabb()
	m.mesh = modelo
	m.rotation.y = giro
	m.position = p - m.basis*(box.position+box.size*Vector3(0.5,0,0.5))*fator
	colisao(p+Vector3.UP*(box.size.y*fator/2),box.size*fator,m.basis)
	m.scale = Vector3.ONE*fator
	add_child(m)


func caixote(p: Vector3,angulo := 0.0) -> void:
	objeto(preload("res://mundo/assets/monogon/Medieval Town - Free Sample-0-Crate-0.obj"),p,2.95,angulo)


## Modelos de mesa/chão com uma malha. Opcionalmente cria colisão ajustada.
## Retorna a altura final para empilhar volumes com pivôs diferentes.
func adereco(modelo: PackedScene, apoio: Vector3, fator: float, giro := 0.0, deitado := false, solido := false) -> float:
	var peca: Node3D = modelo.instantiate()
	peca.rotation = Vector3(PI/2 if deitado else 0.0, giro, 0)
	peca.scale = Vector3.ONE * fator
	add_child(peca)
	var malhas := peca.find_children("*", "MeshInstance3D", true, false)
	if malhas.is_empty():
		peca.position = apoio
		return 0.0
	var malha: MeshInstance3D = malhas[0]
	var local := global_transform.affine_inverse() * malha.global_transform
	var caixa := local * malha.get_aabb()
	for idx in range(1, malhas.size()):
		var m_extra: MeshInstance3D = malhas[idx]
		var loc_extra := global_transform.affine_inverse() * m_extra.global_transform
		caixa = caixa.merge(loc_extra * m_extra.get_aabb())
	peca.position += apoio - caixa.position - caixa.size * Vector3(0.5, 0, 0.5)
	if solido:
		colisao(apoio + Vector3.UP * (caixa.size.y * 0.5), caixa.size)
	return caixa.size.y
