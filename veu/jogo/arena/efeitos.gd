extends Node3D

var traco: MeshInstance3D
var aviso: MeshInstance3D
var mira: MeshInstance3D
var luz := OmniLight3D.new()
var fagulha := BoxMesh.new()
const OURO := Color("ffd285")
const JADE := Color("6effdc")

func _ready():
	traco=_faixa()
	aviso=_faixa()
	mira=_faixa()
	luz.light_color=Color("ffdeab")
	luz.light_cull_mask=2
	luz.omni_range=4.0
	luz.light_energy=1.75
	luz.hide()
	add_child(luz)
	fagulha.size=Vector3(0.035,0.035,0.23)

func _tinta(cor):
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=cor
	return mat

func _forma(pai,malha,tinta):
	var obj=MeshInstance3D.new()
	obj.mesh=malha
	obj.material_override=tinta
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(obj)
	return obj

func _faixa():
	var mat=_tinta(Color.WHITE)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var obj=_forma(self,ImmediateMesh.new(),mat)
	obj.hide()
	return obj

func _linha(m:ImmediateMesh,a:Vector3,b:Vector3,cor:Color,alpha:float):
	m.surface_set_color(Color(cor,0.12*alpha))
	m.surface_add_vertex(a)
	m.surface_set_color(Color(cor,alpha))
	m.surface_add_vertex(b)

func apontar(p,dir,alcance):
	mira.position=p+Vector3.UP*0.095
	mira.show()
	var m=mira.mesh
	m.clear_surfaces()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 19:
		var d=dir.rotated(Vector3.UP,lerpf(-0.28,0.28,i/18.0))
		_linha(m,d*(alcance-0.10),d*alcance,OURO,0.9)
	m.surface_end()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var lado=dir.cross(Vector3.UP)*0.12
	m.surface_set_color(OURO)
	m.surface_add_vertex(dir*0.92+lado)
	m.surface_add_vertex(dir*0.92-lado)
	m.surface_add_vertex(dir*1.18)
	m.surface_end()

func perigo(p,dir,t):
	aviso.position=p+Vector3.UP*0.08
	aviso.show()
	var m=aviso.mesh
	m.clear_surfaces()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 25:
		var d=dir.rotated(Vector3.UP,lerpf(-1.09,1.09,i/24.0))
		_linha(m,Vector3.ZERO,d*1.95,Color("ff3822"),0.25+0.58*t)
	m.surface_end()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 25:
		var d=dir.rotated(Vector3.UP,lerpf(-1.09,1.09,i/24.0))
		_linha(m,d*1.82*t,d*1.95*t,Color("fff2aa"),1)
	m.surface_end()

func rastro(p,dir,r,tipo,fase,t,ang,combo):
	var simples=tipo=="estocada"
	var final=0.8 if tipo=="giro" else (0.50 if simples else 0.6)
	var brilho=smoothstep(0.17,0.33,fase)*(1-smoothstep(final,final+0.16,fase))
	traco.visible=brilho>0.01
	if not traco.visible: return
	traco.position=p+Vector3.UP*0.97
	var m=traco.mesh
	m.clear_surfaces()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var cor=Color("ffb343") if tipo=="giro" or combo==3 else Color("bffbff")
	for i in 29:
		var f=i/28.0
		if simples:
			var centro=dir*(0.56+(r-0.45)*f)*smoothstep(0.16,0.39,fase)
			var lado=dir.cross(Vector3.UP)*sin(f*PI)*(0.14 if combo==3 else 0.085)
			_linha(m,centro-lado,centro+lado,cor,f*brilho)
		else:
			var delta=minf(t*TAU,2.9) if tipo=="giro" else minf(t*2.27,1.55)
			var d=dir.rotated(Vector3.UP,ang-delta*(1-f))
			var h=Vector3.UP*(0.14-0.27*t)
			_linha(m,h+d*(r-0.75*f),h+d*(r+0.10),cor,brilho*f)
	m.surface_end()

func numero(pos,valor,cor):
	var a=Label3D.new()
	a.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	a.fixed_size=true
	a.pixel_size=0.00115
	a.modulate=cor
	a.outline_size=9
	a.font_size=31
	a.text=valor
	add_child(a)
	a.position=pos
	var tw=a.create_tween().set_parallel()
	tw.tween_property(a,"position",pos+Vector3.UP*1.55+Vector3.RIGHT*0.48,0.74).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(a,"modulate:a",0.0,0.25).set_delay(0.49)
	tw.chain().tween_callback(a.queue_free)

func impacto(p,dano,metal,heroi):
	var cor=Color("ff5c37") if heroi else (OURO if metal else Color("fff2c1"))
	numero(p+Vector3.UP*1.15,"−"+str(dano),cor)
	var tinta=_tinta(cor)
	for i in 8:
		var fa=_forma(self,fagulha,tinta)
		var d=Vector3(0,0.13+0.21*(i%3),1).rotated(Vector3.UP,TAU*i/8.0)
		fa.position=p+Vector3.UP
		fa.look_at(fa.position+d)
		var tw=fa.create_tween().set_parallel()
		tw.tween_property(fa,"position",fa.position+d*(0.65+0.23*(i%3)),0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(fa,"scale",Vector3.ONE*0.01,0.2)
		tw.chain().tween_callback(fa.queue_free)

func orbe(origem:Vector3,destino:Vector3):
	var raiz=Node3D.new()
	add_child(raiz)
	raiz.set_meta("pousou",false)
	var cristal=CylinderMesh.new()
	cristal.top_radius=0
	cristal.bottom_radius=0.16
	cristal.height=0.21
	cristal.radial_segments=6
	var corpo=Node3D.new()
	raiz.add_child(corpo)
	corpo.position.y=0.32
	corpo.scale=Vector3.ONE*1.18
	for lado in [-1,1]:
		var metade=_forma(corpo,cristal,_tinta(JADE if lado==1 else Color("14c599")))
		metade.position.y=0.105*lado
		if lado<0: metade.rotation.x=PI
	var aro=TorusMesh.new()
	aro.inner_radius=0.244
	aro.outer_radius=0.265
	aro.rings=28
	aro.ring_segments=5
	var ouro=_forma(corpo,aro,_tinta(OURO))
	ouro.rotation.x=1.05
	var base=_forma(raiz,aro,_tinta(JADE))
	base.position.y=0.06
	var luz=OmniLight3D.new()
	luz.light_color=JADE
	luz.light_energy=1.05
	luz.omni_range=1.12
	corpo.add_child(luz)
	raiz.position=origem
	var tw=raiz.create_tween()
	if origem!=destino:
		tw.tween_property(raiz,"position",origem.lerp(destino,0.42)+Vector3.UP*0.52,0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(raiz,"position",destino,0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(raiz.set_meta.bind("pousou",true))
	corpo.create_tween().set_loops().tween_property(corpo,"rotation:y",TAU,2.1).as_relative()
	return raiz
