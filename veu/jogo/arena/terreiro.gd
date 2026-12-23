extends Node3D
## Exclusivo do terreiro. O mundo segue em exploração durante o treino.
const VOLTA := 4.0
const RECARGA := 2.2
const ENTRADA := 4.6
const SAIDA := 6.6
const RAIO_XP := 1.05
const GOLPES := {
	"estocada": [0.42, 0.32, 0.50, 0.0, 0.0, 3],
	"corte": [0.49, 0.30, 0.60, -65.0, 65.0, 4],
	"giro": [0.82, 0.24, 0.80, -90.0, 270.0, 9],
}
var jogo
var painel
var som
var gesto
var fx
var lider := ""
var golpe := ""
var fase := 0.0
var recarga := 0.0
var combo := 0
var sequencia := 0.0
var direcao := Vector3.FORWARD
var atingidos := []
var pedido := ""
var espera := 0.0
var segurando := false
var cursor := Vector2.ZERO
var preparando := 0.0
var repouso := 0.0
var direcao_inimigo := Vector3.FORWARD
var dano_alvo := 0
var intervalo := 0.0
var inicio := {}
var orbes := []
var distancia_anterior := 0.0
var vigiar := true

func configurar(campo):
	jogo=campo
	fx=preload("res://jogo/arena/efeitos.gd").new()
	add_child(fx)
	painel=preload("res://jogo/arena/visor.gd").new()
	jogo.painel.hud.add_child(painel)
	painel.arena=self
	painel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painel.hide()
	sincronizar()

func sincronizar():
	var s=jogo.s
	# O alvo fixo não recebe gravidade para compensar a altura de spawn.
	jogo.corpos.g.position=jogo.POS.g
	jogo.corpos.f.position.y=jogo.POS.f.y
	if not s.has("treino"):
		s.treino={"volta":0.0,"xp":[],"placa":0}
		s.erase("mortos")
		for id in ["f","g"]: jogo.restaurar(id)
	var estava=s.dentro
	_limpar()
	for o in orbes: o.queue_free()
	orbes.clear()
	for drop in s.treino.xp: orbes.append(fx.orbe(drop.pos,drop.pos))
	fx.visible=s.zona
	if s.treino.volta>0: jogo.anim.f.play("Death_A")
	s.dentro=false
	if estava and s.zona: _entrar()

func _entrar():
	var s=jogo.s
	s.dentro=true
	inicio={"s":s.duplicate(true),"pos":{}}
	for id in jogo.corpos: inicio.pos[id]=jogo.pos(id)
	if not gesto:
		som=preload("res://jogo/arena/sons.gd").new()
		add_child(som)
		gesto=preload("res://jogo/arena/gesto.gd").new()
		add_child(gesto)
		gesto.configurar(jogo.modelos.astolfo)
	lider=s.lider
	if not jogo.mundo._manual and jogo.mundo.distancia==jogo.mundo.distancia_inicial:
		distancia_anterior=jogo.mundo.distancia
		jogo.mundo.distancia=9.4
	painel.show()
	fx.luz.show()
	repouso=0.65
	cursor=get_viewport().get_mouse_position()
	jogo.rotas.erase("f")

func reiniciar():
	if inicio.is_empty(): return
	jogo.s=inicio.s.duplicate(true)
	for id in inicio.pos:
		jogo.posicionar(id,inicio.pos[id])
		jogo.anim[id].play("Idle_A")
	jogo.colocar_camera(jogo.s.lider)
	sincronizar()
	jogo.atualizar_mundo()

func _cancelar():
	if gesto: gesto.limpar()
	golpe=""
	pedido=""
	segurando=false
	combo=0
	sequencia=0
	fx.traco.hide()

func _limpar():
	_cancelar()
	if distancia_anterior>0 and jogo.mundo.distancia==9.4:
		jogo.mundo.distancia=distancia_anterior
	distancia_anterior=0
	lider=""
	preparando=0
	dano_alvo=0
	intervalo=0
	fx.aviso.hide()
	fx.luz.hide()
	fx.mira.hide()
	painel.hide()
	inicio={}

func sair():
	var s=jogo.s
	if s.dentro:
		for id in jogo.equipe():
			if s.fichas[id].pv<=0:
				s.fichas[id].pv=1
				jogo.anim[id].play("Idle_A")
	s.dentro=false
	s.exp.clear()
	_limpar()
	fx.visible=s.zona
	if s.treino.volta<=0:
		jogo.corpos.f.position=jogo.POS.f
		jogo.corpos.f.velocity=Vector3.ZERO
		jogo.restaurar("f")
	jogo.rotas.erase("f")

func titulo():
	if jogo.s.treino.volta>0:
		return "Retorno em %.1f s    •    %s"%[jogo.s.treino.volta,"Aproxime-se da esfera de XP" if orbes else "Treine no alvo fixo"]
	return "Terreiro    /    Combate em tempo real"

func exibir_fraco():
	var t=jogo.s.treino.volta
	return t<=0 or t>VOLTA-0.85

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		segurando=false
		pedido=""

func _input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
		segurando=false
	if not jogo or not jogo.s.dentro or jogo.menu!="" or jogo.painel.registro.visible: return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode==KEY_Q or e.physical_keycode==KEY_Q):
		solicitar("giro")
		get_viewport().set_input_as_handled()

func _unhandled_input(e):
	if not jogo or not jogo.s.dentro or jogo.menu!="" or jogo.painel.registro.visible: return
	if e is InputEventMouseMotion:
		cursor=e.position
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		cursor=e.position
		segurando=true
		solicitar("basico")
	else: return
	get_viewport().set_input_as_handled()

func solicitar(tipo):
	if tipo=="giro" and recarga>0.22: return
	if pedido=="giro" and tipo!="giro": return
	pedido=tipo
	espera=0.52 if tipo=="giro" else 0.24

func _mira() -> Vector3:
	var camera=jogo.mundo.camera
	var origem=jogo.pos(lider)
	var frente=Vector3.BACK.rotated(Vector3.UP,jogo.modelos[lider].rotation.y)
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: return frente
	# Clicar na cabeça e clicar nos pés devem apontar para o mesmo esqueleto.
	for id in ["f","g"]:
		if jogo.s.fichas[id].pv<=0: continue
		var p=jogo.pos(id)
		if camera.is_position_behind(p): continue
		var pe=camera.unproject_position(p)
		var topo=camera.unproject_position(p+Vector3.UP*1.8)
		var perto=Geometry2D.get_closest_point_to_segment(cursor,pe,topo)
		if perto.distance_to(cursor)<26 and origem.distance_to(p)>0.1:
			return (p-origem).slide(Vector3.UP).normalized()
	var raio=camera.project_ray_normal(cursor)
	var ponto=Plane(Vector3.UP,origem.y).intersects_ray(camera.project_ray_origin(cursor),raio)
	if ponto==null or ponto.distance_to(origem)<0.14: return frente
	return (ponto-origem).slide(Vector3.UP).normalized()

func _iniciar(tipo):
	golpe=tipo
	if tipo=="giro":
		recarga=RECARGA
		combo=0
	else:
		combo=(combo%3)+1 if sequencia>0 else 1
		golpe="corte" if combo==2 else "estocada"
	sequencia=1.07
	fase=0
	pedido=""
	direcao=_mira()
	atingidos.clear()
	som.tocar(golpe)

func _livre(a,b):
	var q=PhysicsRayQueryParameters3D.create(jogo.pos(a)+Vector3.UP*0.9,jogo.pos(b)+Vector3.UP*0.9)
	q.exclude=[jogo.corpos.astolfo.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _atacar(dt):
	espera-=dt
	if espera<=0: pedido=""
	if golpe=="":
		if pedido=="giro" and recarga<=0: _iniciar("giro")
		elif pedido=="basico" or (segurando and pedido==""): _iniciar("basico")
		else:
			var dir=_mira()
			fx.apontar(jogo.pos(lider),dir,jogo.fichas[lider].alcance)
			return
	fx.mira.hide()
	var regra=GOLPES[golpe]
	var anterior=fase
	fase=minf(1.0,fase+dt/regra[0])
	var yaw=atan2(direcao.x,direcao.z)
	jogo.modelos[lider].rotation.y=yaw
	if lider=="astolfo": gesto.aplicar(golpe,fase)
	var t=clampf(inverse_lerp(regra[1],regra[2],fase),0,1)
	var ang=deg_to_rad(lerpf(regra[3],regra[4],t))
	if lider!="astolfo": jogo.modelos[lider].rotation.y=yaw+ang
	var alcance=jogo.fichas[lider].alcance
	var p=jogo.pos(lider)
	if fase>=regra[1] and anterior<=regra[2]:
		var inicio_arco=clampf(inverse_lerp(regra[1],regra[2],anterior),0,1)
		var de=deg_to_rad(lerpf(regra[3],regra[4],inicio_arco))
		for id in ["f","g"]:
			if id in atingidos or jogo.s.fichas[id].pv<=0: continue
			var d=(jogo.pos(id)-p).slide(Vector3.UP)
			var distancia=d.length()
			if distancia>alcance+0.36: continue
			# Varredura contínua do cabo até a ponta, incluindo o raio do corpo.
			var meio=direcao.rotated(Vector3.UP,(ang+de)*0.5)
			var folga=asin(minf(1.0,0.49/maxf(0.01,distancia)))
			if distancia>0.45 and meio.angle_to(d)>folga+absf(ang-de)*0.5: continue
			if not _livre(lider,id): continue
			atingidos.append(id)
			_acerto(id,regra[5]+(2 if combo==3 else 0))
	fx.rastro(p,direcao,alcance,golpe,fase,t,ang,combo)
	if fase>=1.0:
		if lider=="astolfo": gesto.limpar()
		golpe=""
		fx.traco.hide()

func _premio(id):
	var item=jogo.fichas[id].saque
	jogo.s.itens[item]+=1
	jogo.s.exp[item]=jogo.s.exp.get(item,0)+1
	jogo.logar("+1 "+jogo.livros[item].nome)

func _acerto(id,dano):
	var s=jogo.s
	var p=jogo.pos(id)
	fx.impacto(p,dano,id=="g",false)
	som.tocar("metal" if id=="g" else "osso")
	if id=="g":
		intervalo=2.2
		dano_alvo+=dano
		if s.itens.fragmento==0:
			s.treino.placa+=dano
			if s.treino.placa>=jogo.fichas.g.pv:
				s.treino.placa=0
				_premio("g")
				fx.numero(p+Vector3.UP*1.65,"+1 fragmento",Color("ffd685"))
	else:
		s.fichas.f.pv=maxi(0,s.fichas.f.pv-dano)
		if s.fichas.f.pv==0:
			preparando=0
			fx.aviso.hide()
			jogo.anim.f.play("Death_A",0.05)
			s.treino.volta=VOLTA
			som.tocar("queda")
			_premio("f")
			_soltar_xp(p)
			if s.missao=="ativa": jogo.concluir()
			return
	jogo.anim[id].stop()
	jogo.anim[id].play("Hit_A",0.04)

func _soltar_xp(p):
	var dados=jogo.s.treino.xp
	# Impede acúmulo ilimitado de nós se o jogador treinar sem coletar.
	var ponto=p
	for ang in [0,1.57,-1.57,PI]:
		var local=p+(p-jogo.pos(lider)).slide(Vector3.UP).normalized().rotated(Vector3.UP,ang)*0.56
		var y=jogo.altura(local)
		if absf(y-p.y)<0.22 and local.distance_to(jogo.FARM)<SAIDA-0.5:
			ponto=Vector3(local.x,y,local.z)
			break
	for i in dados.size():
		if dados[i].pos.distance_to(ponto)<0.6 or (i==11 and dados.size()>=12):
			dados[i].valor+=jogo.fichas.f.xp
			return
	dados.append({"pos":ponto,"valor":jogo.fichas.f.xp})
	orbes.append(fx.orbe(p+Vector3.UP*0.75,ponto))

func _coletar():
	var s=jogo.s
	for i in range(orbes.size()-1,-1,-1):
		var drop=s.treino.xp[i]
		if not orbes[i].get_meta("pousou") or jogo.pos(lider).distance_to(drop.pos)>RAIO_XP: continue
		var msg="+%d XP"%drop.valor
		if s.nivel<2:
			s.xp+=drop.valor
			if s.xp>=80*s.nivel:
				s.xp-=80*s.nivel
				s.nivel=2
				msg+="   •   Nível 2"
		else: msg="XP   •   Nível máximo"
		fx.numero(jogo.pos(lider)+Vector3.UP*1.6,msg,Color("7dffe0"))
		som.tocar("xp")
		jogo.logar(msg)
		orbes[i].queue_free()
		orbes.remove_at(i)
		s.treino.xp.remove_at(i)

func _voltar():
	var lugar=jogo.POS.f
	for p in [jogo.POS.f,Vector3(9,0,-19),Vector3(11,0,-15)]:
		if p.distance_to(jogo.pos(jogo.s.lider))>1.9:
			lugar=p
			break
	jogo.corpos.f.position=lugar
	jogo.corpos.f.velocity=Vector3.ZERO
	jogo.restaurar("f")
	jogo.rotas.erase("f")
	jogo.corpos.f.show()
	repouso=0.7

func _adversario(dt):
	if jogo.s.treino.volta>0 or not vigiar: return
	repouso=maxf(0.0,repouso-dt)
	var d=(jogo.pos(lider)-jogo.pos("f")).slide(Vector3.UP)
	var v=Vector3.ZERO
	if preparando>0:
		preparando=maxf(0,preparando-dt)
		fx.perigo(jogo.pos("f"),direcao_inimigo,1-preparando/0.68)
		if preparando==0:
			fx.aviso.hide()
			repouso=1.38
			jogo.efeito("f",lider,false)
			if d.length()<1.95 and direcao_inimigo.dot(d.normalized())>0.46 and _livre("f",lider):
				_ferido()
				return
	elif d.length()<1.55 and repouso<=0 and _livre("f",lider):
		preparando=0.68
		direcao_inimigo=d.normalized() if d.length()>0.05 else Vector3.BACK
		jogo.modelos.f.rotation.y=atan2(direcao_inimigo.x,direcao_inimigo.z)
		som.tocar("alerta")
	elif d.length()>1.22 and repouso<0.8:
		v=jogo.navegar("f",jogo.pos(lider))*2.45
	jogo.andar("f",desviar("f",v,dt),dt)

func alternar_agressao():
	vigiar=not vigiar
	if not vigiar and jogo.s.treino.volta<=0:
		preparando=0
		fx.aviso.hide()
		jogo.anim.f.play("Idle_A",0.12)

# Os corpos dos NPCs estão na camada zero. Remova só a componente que
# atravessaria o outro corpo, mantendo a passada tangencial e as paredes.
func desviar(id,v,dt):
	if not jogo.s.dentro: return v
	for outro in ["f","g"]:
		if id==outro or jogo.s.fichas[outro].pv<=0: continue
		var d=(jogo.pos(outro)-jogo.pos(id)).slide(Vector3.UP)
		if d.length()>1.1: continue
		var normal=d.normalized()
		var sobra=v.dot(normal)-maxf(0,d.length()-0.80)/dt
		if sobra>0: v-=normal*sobra
	return v

func _ferido():
	var s=jogo.s
	var perda=maxi(1,jogo.dado(4)-s.fichas[lider].bonus)
	s.fichas[lider].pv=maxi(0,s.fichas[lider].pv-perda)
	fx.impacto(jogo.pos(lider),perda,false,true)
	som.tocar("ferido")
	if s.fichas[lider].pv>0: return
	var aptos=jogo.vivos(jogo.equipe()).filter(func(id): return jogo.dist(id,lider)<8 and not s.fichas[id].espera)
	if aptos:
		jogo.selecionar(aptos[0])
		return
	for item in s.exp: s.itens[item]=maxi(0,s.itens[item]-s.exp[item])
	for id in jogo.equipe(): jogo.restaurar(id)
	sair()
	jogo.reagrupar(Vector3(-1.2,0,0))
	jogo.logar("Derrota • retorno à cabana. Só o saque desta saída foi perdido.")

func passo(dt):
	var s=jogo.s
	if not s.zona: return
	recarga=maxf(0,recarga-dt)
	if s.treino.volta>0:
		s.treino.volta=maxf(0,s.treino.volta-dt)
		if not exibir_fraco(): jogo.corpos.f.hide()
		if s.treino.volta==0: _voltar()
	var d=jogo.pos(s.lider).distance_to(jogo.FARM)
	if s.dentro and d>SAIDA:
		sair()
		return
	if not s.dentro:
		if d>ENTRADA: return
		_entrar()
	if lider!=s.lider:
		_cancelar()
		lider=s.lider
	fx.luz.position=jogo.pos(lider)+Vector3(0.3,2.5,0.6)
	if jogo.painel.registro.visible:
		segurando=false
		pedido=""
	sequencia=maxf(0,sequencia-dt)
	intervalo=maxf(0,intervalo-dt)
	if intervalo<=0: dano_alvo=0
	if sequencia<=0: combo=0
	_atacar(dt)
	_coletar()
	_adversario(dt)
	if not jogo.anim.g.is_playing(): jogo.anim.g.play("Idle_A",0.14)
