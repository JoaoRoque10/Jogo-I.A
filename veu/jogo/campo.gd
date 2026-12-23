extends Node3D

const Rota = preload("res://mundo/percurso.gd")
const HER = "astolfo"
const FARM = Vector3(9,0,-16)
const POSTOS = ["Agressiva","Defensiva","Apoio"]
const KITS = {"astolfo":"astolfo","dom":"dom","irmao":"irmao","velho":"velho","l1":"ladino","l2":"ladino","d":"dissidente","f":"fraco","g":"guerreiro"}
const POS = {"dom":Vector3(1,6,-145),"irmao":Vector3(-1.6,6,-146),"l1":Vector3(-2,6,-149),"l2":Vector3(2.5,6,-148),"d":Vector3(3,6,-143),"velho":Vector3(-3,0,0),"f":Vector3(8,0,-15),"g":Vector3(11,0,-18)}
@export var zona_ativa := true
@onready var mundo = get_parent()
var s = {"grupo":[HER],"lider":HER,"fichas":{},"itens":{"pocao":3,"osso":0,"fragmento":0},"ouro":0,"credito":0,"marcas":{},"rel":{"irmaos":0,"d":0},"zona":true,"dentro":false,"exp":{},"missao":"livre","tarefas":{},"reserva":[],"xp":0,"nivel":1}
var corpos = {}
var modelos = {}
var anim = {}
var fichas = {}
var livros = {}
var modo = "campo"
var menu = ""
var turno = ""
var amigos = []
var inimigos = []
var troca = ""
var passos = 0.0
var memoria = {}
var rotas = {}
var livre = {}
var clipes = AnimationLibrary.new()
var arena
var pronto = false
var relogio = 0.0

func _ready():
	await get_tree().process_frame
	s.zona = zona_ativa
	for kit in ["General","MovementBasic"]:
		var fonte = load("res://jogo/modelos/Rig_Medium_"+kit+".glb").instantiate()
		var ap = fonte.find_child("AnimationPlayer",true,false)
		for nome in ap.get_animation_list():
			if nome in ["Idle_A","Walking_A","Running_A","Hit_A","Death_A"]:
				var clip = ap.get_animation(nome).duplicate()
				clip.loop_mode = Animation.LOOP_NONE if nome in ["Hit_A","Death_A"] else Animation.LOOP_LINEAR
				clipes.add_animation(nome,clip)
		fonte.free()
	for item in ["osso","fragmento","pocao"]:
		livros[item] = load("res://jogo/dados/"+item+".tres")
	for id in KITS:
		var f = load("res://jogo/dados/"+KITS[id]+".tres")
		fichas[id] = f
		s.fichas[id] = {"pv":f.pv,"foco":f.foco,"bonus":0,"guarda":false,"espera":false,"postura":0}
		if id == HER:
			corpos[id] = mundo.jogador
			mundo.jogador.set_physics_process(false)
			modelos[id] = mundo.jogador.visual
			anim[id] = mundo.jogador.animador
		else:
			criar(id,f)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for id in POS:
		posicionar(id,POS[id])
	pronto = true
	iniciar()

func criar(id,f):
	var b = CharacterBody3D.new()
	b.name = id
	b.collision_layer = 0
	b.floor_snap_length = 0.45
	b.floor_max_angle = 0.78
	var col = CollisionShape3D.new()
	col.shape = mundo.jogador.get_node("Fisica").shape
	col.position.y = 0.91
	b.add_child(col)
	var m = load("res://jogo/modelos/"+f.modelo+".glb").instantiate()
	m.scale = Vector3(0.78,0.56,0.74) if f.modelo=="Barbarian" else Vector3.ONE*0.72
	var cor = {"dom":"ffd279","irmao":"82caff","velho":"c8b49b","d":"cf9fff","l2":"fb8279"}.get(id,"ffffff")
	for parte in m.find_children("*","MeshInstance3D",true,false):
		var mat = parte.get_active_material(0)
		if mat is StandardMaterial3D:
			parte.material_override = mat.duplicate()
			parte.material_override.albedo_color *= Color(cor)
	var a = AnimationPlayer.new()
	m.add_child(a)
	a.add_animation_library("",clipes)
	b.add_child(m)
	add_child(b)
	a.play("Idle_A")
	corpos[id]=b
	anim[id]=a
	modelos[id]=m

func nome(id):
	if id=="d" and "d" not in s.grupo and s.marcas.get("rota","")!="apoio" and menu!="rendicao": return "Ladino III"
	return {"l1":"Ladino I","l2":"Ladino II"}.get(id,fichas[id].nome)

func pos(id):
	return corpos[id].position

func dist(a,b):
	return pos(a).distance_to(pos(b))

func colocar_camera(id):
	mundo.jogador = corpos[id]

func posicionar(id,p):
	corpos[id].position = p+Vector3.UP*0.05
	corpos[id].velocity = Vector3.ZERO
	rotas.erase(id)

func vivos(lista):
	return lista.filter(func(id): return s.fichas[id].pv>0)

func equipe():
	return s.grupo.filter(func(id): return s.missao!="ativa" or id not in s.reserva)

func selecionar(id):
	if (modo=="luta" and id not in amigos) or id not in equipe() or s.fichas[id].pv<=0: return
	if modo=="luta":
		troca=id
	else:
		s.lider=id
		s.fichas[id].espera=false
		colocar_camera(id)
	rotas.clear()

func altura(p):
	var q = PhysicsRayQueryParameters3D.create(p+Vector3.UP*4,p-Vector3.UP*5)
	q.exclude = [corpos[HER].get_rid()]
	var hit = get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if hit else -100.0

func acessivel(c):
	if not livre.has(c):
		var p = Vector3(c.x*0.8,Rota.nivel(-c.y*0.8),c.y*0.8)
		var q = PhysicsShapeQueryParameters3D.new()
		q.shape = corpos[HER].get_node("Fisica").shape
		q.exclude = [corpos[HER].get_rid()]
		p.y = altura(p)
		q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*1.13)
		livre[c]=p.y>-50 and abs(p.x-Rota.eixo(-p.z))<Rota.margem(-p.z)-0.36 and get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()
	return livre[c]

func celula(p):
	return Vector2i(roundi(p.x/0.8),roundi(p.z/0.8))

func navegar(id,destino):
	# Cada agente procura uma rota independente na malha local de colisões.
	var p = pos(id)
	if not rotas.has(id) or rotas[id].ate<relogio:
		var a = celula(p)
		var b = celula(p+(destino-p).limit_length(10))
		var grid = AStarGrid2D.new()
		grid.region = Rect2i(a,Vector2i.ONE).expand(b).grow(4)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.update()
		for x in range(grid.region.position.x,grid.region.end.x):
			for y in range(grid.region.position.y,grid.region.end.y):
				var c = Vector2i(x,y)
				if c!=a and not acessivel(c): grid.set_point_solid(c)
		var caminho = grid.get_id_path(a,b,true)
		if caminho.size()>1: caminho.remove_at(0)
		rotas[id]={"ate":relogio+0.36,"via":caminho}
	var via=rotas[id].via
	while via.size():
		var delta=Vector3(via[0].x*0.8-p.x,0,via[0].y*0.8-p.z)
		if delta.length()>0.24 and p.distance_to(destino)>1.65: return delta.normalized()
		via.remove_at(0)
	return (destino-p).slide(Vector3.UP).normalized()

func entrada():
	var v = Input.get_vector("esquerda","direita","frente","tras")
	return Vector3(v.x,0,v.y).rotated(Vector3.UP,mundo.camera.global_rotation.y)

func andar(id,v,dt,limite=100.0):
	var b=corpos[id]
	var inicio=b.position
	var u=v.limit_length(maxf(0,limite)/dt)
	b.velocity=Vector3(u.x,minf(0,b.velocity.y)-20*dt,u.z)
	b.move_and_slide()
	var mov=(b.position-inicio).slide(Vector3.UP)
	if id==HER:
		b._atualizar_visual(dt,u.length()>5)
	else:
		if mov.length()>dt*0.1:
			modelos[id].rotation.y=lerp_angle(modelos[id].rotation.y,atan2(mov.x,mov.z),minf(1,dt*16))
		var clip="Idle_A" if mov.length()<dt*0.1 else ("Running_A" if u.length()>5 else "Walking_A")
		if anim[id].current_animation!=clip and anim[id].current_animation not in ["Hit_A","Death_A"]:
			anim[id].play(clip,0.13)
	return mov.length()

func explorar(dt):
	for id in vivos(equipe()):
		var v=Vector3.ZERO
		if id==s.lider:
			v=entrada()*(7.36 if Input.is_action_pressed("correr") else 4.6)
		elif not s.fichas[id].espera:
			var d=dist(id,s.lider)
			if d>2.1:
				v=navegar(id,pos(s.lider))*minf(8.4,3+d*0.85)
			for outro in vivos(equipe()):
				if outro!=id and dist(id,outro)<1.35:
					v+=(pos(id)-pos(outro)).slide(Vector3.UP).normalized()*3.0
		if s.dentro: v=arena.desviar(id,v,dt)
		andar(id,v,dt)


var ordem=[]
var cursor=-1
var alvo=""
var atraso=0.0
var luta=""
var historico=[]
var raio
var circulo
var painel
var concluido=false
var rolagens=[]
var prazo=0.0

func dado(n):
	return rolagens.pop_front() if not rolagens.is_empty() else randi_range(1,n)

func logar(t):
	historico.append(t)
	if historico.size()>90: historico.pop_front()

func defesa(id):
	return fichas[id].defesa+s.fichas[id].bonus+(3 if s.fichas[id].guarda else 0)

func combate(tipo,bons,maus):
	menu=""
	luta=tipo
	modo="luta"
	amigos=bons.duplicate()
	inimigos=maus.duplicate()
	rotas.clear()
	ordem=[]
	cursor=-1
	var ini={}
	for id in vivos(amigos+inimigos):
		anim[id].play("Idle_A",0.12)
		s.fichas[id].guarda=false
		var n=dado(20)
		var m=fichas[id].modificador(fichas[id].destreza)
		ini[id]=n+m
		logar("Iniciativa • %s   %d %+d = %d"%[nome(id),n,m,n+m])
		ordem.append(id)
	ordem.sort_custom(func(a,b):return ini[a]>ini[b])
	atualizar_mundo()
	proximo()

func proximo():
	if turno!="" and s.fichas[turno].pv>0: anim[turno].play("Idle_A",0.12)
	if troca!="":
		if troca in vivos(equipe()): s.lider=troca
		troca=""
	var ativos=vivos(equipe()).filter(func(id):return id in amigos)
	if s.lider not in ativos and ativos.size(): s.lider=ativos[0]
	cursor=(cursor+1)%ordem.size()
	while s.fichas[ordem[cursor]].pv<=0: cursor=(cursor+1)%ordem.size()
	turno=ordem[cursor]
	s.fichas[turno].guarda=false
	passos=6.0
	concluido=false
	atraso=0.45
	prazo=5.0
	rotas.clear()
	colocar_camera(turno)
	alvo=mais_perto(turno,vivos(inimigos if turno in amigos else amigos))
	logar("Vez de "+nome(turno))

func mais_perto(id,lista):
	var melhor=lista[0]
	for x in lista:
		if dist(id,x)<dist(id,melhor): melhor=x
	return melhor

func atinge(id,x):
	if dist(id,x)>fichas[id].alcance+0.001: return false
	var q=PhysicsRayQueryParameters3D.create(pos(id)+Vector3.UP*0.9,pos(x)+Vector3.UP*0.9)
	q.exclude=[corpos[HER].get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func efeito(id,x,acertou):
	var v=(pos(x)-pos(id)).slide(Vector3.UP).normalized()
	modelos[id].rotation.y=atan2(v.x,v.z)
	var t=create_tween()
	if id==HER: anim[id].pause()
	t.tween_property(modelos[id],"position",v*0.29,0.1)
	t.tween_property(modelos[id],"position",Vector3.ZERO,0.18)
	if id==HER: t.tween_callback(anim[id].play.bind("Idle_A"))
	if acertou:
		var luz=OmniLight3D.new()
		add_child(luz)
		luz.position=pos(x)+Vector3.UP-v*0.35
		luz.light_color=Color("ff8724")
		luz.light_energy=6
		luz.omni_range=1.55
		var flash=create_tween()
		flash.tween_property(luz,"light_energy",0.0,0.3)
		flash.tween_callback(luz.queue_free)
		var clip="Hit_A" if s.fichas[x].pv>0 else "Death_A"
		if anim[x].has_animation(clip): anim[x].play(clip,0.05)

func agir(acao):
	if modo!="luta" or concluido or menu!="": return
	var id=turno
	var f=fichas[id]
	var p=s.fichas[id]
	match acao:
		"golpe","poder":
			if not atinge(id,alvo):
				logar("Sem alcance ou linha de ataque. Aproxime-se ou troque de alvo.")
				return
			var poder=acao=="poder"
			if poder:
				if p.foco<1:
					logar("Foco insuficiente.")
					return
				p.foco-=1
			var n=dado(20)
			var m=f.ataque()
			var total=n+m+2
			var acerto=n==20 or (n!=1 and total>=defesa(alvo))
			logar("%s → %s • %s%s\nd20(%d) %+d +2 = %d vs %d • %s"%[nome(id),nome(alvo),f.arma," + Foco" if poder else "",n,m,total,defesa(alvo),"crítico" if n==20 else ("acerto" if acerto else "erro")])
			if acerto:
				var base=dado(f.dado)
				var extra=dado(f.dado) if n==20 else 0
				var bonus=dado(6) if poder else 0
				var perda=maxi(1,base+m+extra+bonus)
				s.fichas[alvo].pv=maxi(0,s.fichas[alvo].pv-perda)
				var conta="d%d(%d) %+d"%[f.dado,base,m]
				if extra: conta+=" + d%d(%d)"%[f.dado,extra]
				if bonus: conta+=" + d6(%d)"%bonus
				logar(conta+" = %d dano • %d PV restantes"%[perda,s.fichas[alvo].pv])
			anim[id].play("Idle_A",0.12)
			efeito(id,alvo,acerto)
		"defesa":
			p.guarda=true
			logar(nome(id)+" • Defesa +3 = "+str(defesa(id)))
		"pocao":
			if id!=s.lider or s.itens.pocao<1 or p.pv>=f.pv:
				logar("Confira poções e PV.")
				return
			s.itens.pocao-=1
			var n=dado(6)
			var antes=p.pv
			p.pv=mini(f.pv,p.pv+n+4)
			logar("Poção • d6(%d) +4 = %d • PV %d → %d"%[n,n+4,antes,p.pv])
		"fim": logar(nome(id)+" encerrou.")
		_: return
	concluido=true
	atraso=0.74
	if acao not in ["golpe","poder"]: anim[id].play("Idle_A",0.12)

func jogar_turno(dt):
	atraso-=dt
	if concluido:
		if atraso<=0:
			if not resolver(): proximo()
		return
	var v=Vector3.ZERO
	if turno==s.lider:
		v=entrada()*4.6
	elif atraso<=0:
		prazo-=dt
		var postura=s.fichas[turno].postura
		if postura==2 and turno in amigos and s.lider in vivos(amigos):
			alvo=mais_perto(s.lider,vivos(inimigos))
		if atinge(turno,alvo):
			agir("poder" if postura==0 and s.fichas[turno].foco>0 else "golpe")
			return
		if passos<0.04 or prazo<=0 or (postura==1 and dist(turno,alvo)>3.5):
			agir("defesa")
			return
		v=navegar(turno,pos(alvo))*5.5
		for outro in vivos(amigos+inimigos):
			if outro in [turno,alvo]: continue
			var offset=pos(outro)-pos(turno)
			if offset.length()<1.35 and offset.normalized().dot(v.normalized())>0.4:
				v=v.rotated(Vector3.UP,1.45 if v.cross(offset).y<=0 else -1.45)
				break
	var antes=pos(turno)
	var usados=andar(turno,v,dt,passos)
	passos=maxf(0,passos-usados)
	for outro in vivos(amigos+inimigos):
		if outro!=turno and dist(turno,outro)<minf(0.83,antes.distance_to(pos(outro))):
			corpos[turno].position=antes
			passos+=usados
			rotas.erase(turno)
			break

func atualizar_mundo():
	for id in corpos:
		var ver=id in s.grupo or id=="velho"
		if id in ["f","g"]: ver=s.zona and (id=="g" or arena.exibir_fraco())
		if id in ["dom","irmao","l1","l2","d"] and not s.marcas.has("rota"): ver=true
		if modo=="luta" and id in amigos+inimigos: ver=s.fichas[id].pv>0
		if id=="d" and menu=="rendicao": ver=true
		corpos[id].visible=ver
		if ver and s.fichas[id].pv>0 and anim[id].current_animation=="Death_A": anim[id].play("Idle_A")

func iniciar():
	painel=preload("res://jogo/painel.gd").new()
	add_child(painel)
	painel.montar(self)
	circulo=anel(4.6,Color("80dace"))
	circulo.position=FARM+Vector3.UP*0.08
	raio=anel(1.0,Color("f3c873"))
	arena=preload("res://jogo/arena/terreiro.gd").new()
	add_child(arena)
	arena.configurar(self)
	atualizar_mundo()
	logar("E • Ferreiro à esquerda. Farm a nordeste.")

func anel(r,cor):
	var obj=MeshInstance3D.new()
	var mesh=TorusMesh.new()
	mesh.inner_radius=0.985*r
	mesh.outer_radius=1.015*r
	mesh.rings=72
	mesh.ring_segments=6
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=cor
	mesh.material=mat
	obj.mesh=mesh
	obj.cast_shadow=0
	add_child(obj)
	return obj

func _physics_process(dt):
	if not pronto: return
	relogio+=dt
	if menu=="":
		if modo=="campo":
			explorar(dt)
			eventos()
		else: jogar_turno(dt)
	circulo.visible=s.zona and modo=="campo" and not s.dentro
	raio.visible=modo=="luta" and not concluido and passos>0.06
	if raio.visible:
		raio.position=pos(turno)+Vector3.UP*0.09
		raio.scale=Vector3(passos,0.5,passos)
	painel.atualizar()

func _unhandled_key_input(e):
	if not pronto or not e.pressed or e.echo: return
	var k=e.keycode
	if k==KEY_TAB and menu=="":
		var ids=vivos(equipe()).filter(func(id):return modo!="luta" or id in amigos)
		if ids.size(): selecionar(ids[(ids.find(troca if troca!="" else s.lider)+1)%ids.size()])
	elif k==KEY_L: painel.registro.visible=not painel.registro.visible
	elif k==KEY_ESCAPE and menu!="" and not menu in ["escolha","rendicao","traicao","derrota"]: resposta("sair")
	elif menu=="":
		if k==KEY_E and modo=="campo": interagir()
		elif k==KEY_F3: menu="debug"
		elif k==KEY_I: menu="bolsa"
		elif k==KEY_P: comandos("postura")
		elif k==KEY_G: comandos("espera")
		elif k==KEY_T and modo=="luta" and turno==s.lider: comandos("alvo")
		elif k>=KEY_1 and k<=KEY_5 and turno==s.lider: agir(["golpe","poder","defesa","pocao","fim"][k-KEY_1])
		else: extra_tecla(k)
	get_viewport().set_input_as_handled()

func comandos(c):
	var p=s.fichas[s.lider]
	if c=="postura": p.postura=(p.postura+1)%3
	elif c=="espera":
		p.espera=not p.espera
		logar(nome(s.lider)+(" vai esperar após a troca." if p.espera else " vai seguir após a troca."))
	elif c=="alvo":
		var lista=vivos(inimigos)
		if lista.size(): alvo=lista[(lista.find(alvo)+1)%lista.size()]


func restaurar(id):
	s.fichas[id].pv=fichas[id].pv
	s.fichas[id].foco=fichas[id].foco
	s.fichas[id].guarda=false
	anim[id].play("Idle_A")

func encerrar():
	modo="campo"
	for id in amigos+inimigos:
		s.fichas[id].guarda=false
		if s.fichas[id].pv>0: anim[id].play("Idle_A")
	for id in equipe():
		if s.fichas[id].pv<=0:
			s.fichas[id].pv=1
			anim[id].play("Idle_A")
	if s.lider not in equipe(): s.lider=HER
	turno=""
	troca=""
	concluido=false
	colocar_camera(s.lider)
	amigos=[]
	inimigos=[]
	ordem=[]
	rotas.clear()
	atualizar_mundo()

func reagrupar(p):
	var i=0
	for id in equipe():
		posicionar(id,p+Vector3(0.0,0,i*1.3))
		s.fichas[id].espera=false
		i+=1

func resolver():
	atualizar_mundo()
	return historia()

func eventos():
	arena.passo(get_physics_process_delta_time())
	if not s.marcas.has("rota") and pos(s.lider).z<=-138:
		emboscada()

func objetivo():
	if dist(s.lider,"velho")<=3.7: return "E   •   Ferreiro      /      Farm à direita da placa Lago" if s.zona else "E   •   Ferreiro"
	if s.dentro: return arena.titulo()
	if s.zona and pos(s.lider).z>-28:
		return "Farm à direita   •   %d m      /      Clareira pela estrada"%roundi(pos(s.lider).distance_to(FARM))
	return "Clareira   •   %d m"%roundi(pos(s.lider).distance_to(Vector3(0,6,-135))) if not s.marcas.has("rota") else "Trilha da montanha   •   E junto ao ferreiro"

func interagir():
	if dist(s.lider,"velho")<=3.7: menu="forja"
	else: logar("Aproxime-se do ferreiro na cabana.")

func opcoes():
	var fechar=["Voltar","sair"]
	var ops=[]
	match menu:
		"forja":
			for item in ["osso","fragmento"]:
				if s.itens[item]>0: ops.append(["Vender %s  •  %d moeda(s)"%[livros[item].nome,livros[item].valor],item])
			if s.itens.fragmento>0: ops.append(["Usar fragmento na forja  •  acumular crédito","deposito"])
			if s.credito+s.itens.fragmento>=3: ops.append(["Melhorar armadura  •  3 fragmentos","melhoria"])
			ops.append(["Descansar  •  recuperar PV e Foco","descanso"])
			if s.missao=="livre" and s.zona: ops.append(["Tarefa de Astolfo  •  limpar o terreiro","missao"])
			ops.append(fechar)
			return ["A forja da cabana",fala()+"\nCrédito na forja: %d    •    Fragmentos na mochila: %d"%[s.credito,s.itens.fragmento],ops]
		"melhoria":
			for id in s.grupo:
				if s.fichas[id].bonus==0: ops.append([nome(id)+"   •   +1 Defesa","armar/"+id])
			return ["Reforçar uma armadura","Uma melhoria por pessoa. O crédito é usado primeiro.",ops+[fechar]]
		"bolsa":
			var t="Ossos %d   •   Fragmentos %d   •   Poções %d   •   Ouro %d\nForja %d   •   Relações: irmãos %+d, dissidente %+d\nMissão: %s   •   Rota: %s"%[s.itens.osso,s.itens.fragmento,s.itens.pocao,s.ouro,s.credito,s.rel.irmaos,s.rel.d,s.missao,s.marcas.get("rota","pendente")]
			return ["Mochila e vínculos",t,[fechar]]
		"debug":
			if modo=="campo": ops.append(["Desligar farm" if s.zona else "Ligar farm","zona"])
			return ["Área de testes","As mudanças de teste não gravam automaticamente.",ops+debug_ops()+[fechar]]
	return opcoes_historia()

func resposta(k):
	if menu=="missao" and k=="sair":
		s.reserva.clear()
		s.tarefas.clear()
	menu=""
	match k:
		"sair": pass
		"zona":
			s.zona=not s.zona
			arena.sair()
			atualizar_mundo()
		"osso","fragmento":
			if s.itens[k]>0:
				s.itens[k]-=1
				s.ouro+=livros[k].valor
				logar("Venda • +%d moeda(s)"%livros[k].valor)
			menu="forja"
		"deposito":
			if s.itens.fragmento>0:
				s.itens.fragmento-=1
				s.credito+=1
			menu="forja"
		"melhoria","missao": menu=k
		"descanso":
			for id in s.grupo: restaurar(id)
			logar("Grupo descansado.")
		_:
			if k.begins_with("armar/"):
				var id=k.get_slice("/",1)
				if s.credito+s.itens.fragmento>=3 and not s.fichas[id].bonus:
					var usar=mini(s.credito,3)
					s.credito-=usar
					s.itens.fragmento-=3-usar
					s.fichas[id].bonus=1
					logar(nome(id)+" • armadura reforçada.")
			else: escolha(k)


func emboscada():
	memoria={"s":s.duplicate(true),"pos":{}}
	for id in corpos: memoria.pos[id]=pos(id)
	menu="escolha"

func recomecar():
	if memoria.is_empty(): return
	s=memoria.s.duplicate(true)
	arena.sincronizar()
	for id in corpos:
		posicionar(id,memoria.pos[id])
		anim[id].play("Idle_A")
	fichas.d=load("res://jogo/dados/dissidente.tres")
	encerrar()
	menu="escolha"

func fala():
	match s.marcas.get("rota",""):
		"ajuda": return "Dom me contou que você ficou ao lado dos dois. Minha forja está aberta."+(" Até o rapaz da adaga ajudou." if "d" in s.grupo else "")
		"apoio": return "Os irmãos caíram por sua escolha."+(" Pelo menos protegeu o traído." if s.marcas.get("defendeu") else " E deixou o traído para trás.")
		"passou": return "Você seguiu pela estrada. Ninguém voltou da clareira para dar notícias."
	return "Traga fragmentos do terreiro. Posso fundi-los um por vez até juntar três."

func opcoes_historia():
	match menu:
		"escolha": return ["A emboscada","Dom ergue o martelo. Três ladinos fecham o cerco. Um deles hesita antes de sacar a adaga.",[["Ajudar Dom e o irmão","ajuda"],["Apoiar os ladinos","apoio"],["Seguir adiante","passou"]]]
		"rendicao": return ["A última adaga","O sobrevivente baixa a arma. «Eu me rendo. Se deixar, vou com vocês.»",[["Aceitar a aliança","recrutar"],["Recusar e deixá-lo partir","recusar"]]]
		"traicao": return ["A traição","Com os irmãos no chão, os ladinos se voltam contra o dissidente. «Você hesitou. Agora vai pagar.»",[["Defender o dissidente","defender"],["Abandoná-lo","abandonar"]]]
		"derrota": return ["A emboscada foi perdida","Repetir restaura o grupo, os itens e as relações anteriores à escolha.",[["Repetir desde o início","repetir"],["Recuar até a cabana","recuar"]]]
	return opcoes_finais()

func historia():
	if not vivos(amigos) or (luta=="traicao" and not vivos(["d"])):
		menu="derrota"
		return true
	if luta=="ajuda" and vivos(inimigos).size()==1:
		var ultimo=vivos(inimigos)[0]
		posicionar("d",pos(ultimo))
		s.fichas.d.pv=s.fichas[ultimo].pv
		s.grupo.append("dom")
		encerrar()
		posicionar("dom",pos(HER)+Vector3.BACK*1.4)
		corpos.d.show()
		menu="rendicao"
		return true
	if luta=="apoio" and not vivos(inimigos):
		for id in ["l1","l2","d"]:
			if not s.fichas[id].pv: restaurar(id)
			corpos[id].show()
		if s.fichas.astolfo.pv==0: s.fichas.astolfo.pv=1
		menu="traicao"
		return true
	if luta=="traicao" and not vivos(inimigos):
		recrutar()
		encerrar()
		logar("O dissidente sobreviveu e vai ajudar o grupo.")
		return true
	return false

func recrutar():
	if "d" in s.grupo: return
	s.grupo.append("d")
	s.rel.d+=15
	s.marcas.recrutou=true
	fichas.d=load("res://jogo/dados/aliado.tres")
	restaurar("d")
	posicionar("d",pos(HER)+Vector3.RIGHT*1.35)
	atualizar_mundo()

func escolha(k):
	match k:
		"ajuda","apoio","passou":
			s.marcas.rota=k
			if k=="ajuda":
				s.rel.irmaos+=20
				combate(k,[HER,"dom","irmao"],["l1","l2","d"])
			elif k=="apoio":
				s.rel.irmaos-=40
				combate(k,[HER,"l1","l2","d"],["dom","irmao"])
			else:
				atualizar_mundo()
				logar("Você seguiu sozinho.")
		"defender":
			s.marcas.defendeu=true
			combate("traicao",[HER,"d"],["l1","l2"])
		"abandonar":
			s.marcas.defendeu=false
			encerrar()
			logar("Os ladinos desapareceram com o dissidente.")
		"recusar","recrutar":
			s.marcas.recrutou=k=="recrutar"
			if k=="recrutar": recrutar()
			atualizar_mundo()
			logar("Dom segue com você. O irmão ficou na clareira.")
		"repetir": recomecar()
		"recuar":
			recomecar()
			menu=""
			reagrupar(Vector3.ZERO)
		_: escolha_final(k)


var arquivo="user://veu_campo_1.save"

func debug_ops():
	var ops=[]
	if s.dentro:
		ops.append(["Reiniciar treino de combate","refarm"])
		ops.append(["Pausar agressão do esqueleto" if arena.vigiar else "Retomar agressão do esqueleto","agressao"])
	if not memoria.is_empty(): ops.append(["Repetir emboscada • restaurar estado prévio","confirmar"])
	if modo=="campo":
		ops.append(["Ir à entrada da clareira","ir"])
		ops.append(["Voltar ao ferreiro","voltar"])
		ops.append(["Salvar progresso","salvar"])
	ops.append(["Carregar progresso","carregar"])
	ops.append(["Limpar salvamento e recomeçar","limpar"])
	return ops

func opcoes_finais():
	match menu:
		"confirmar": return ["Restaurar emboscada?","O progresso desde o início do encontro será desfeito nesta partida. O arquivo salvo não será alterado.",[["Restaurar encontro","repetir"],["Cancelar","sair"]]]
		"limpar": return ["Limpar o salvamento?","O slot de testes será esvaziado e o jogo voltará à cabana.",[["Limpar e reiniciar","apagar"],["Cancelar","sair"]]]
		"missao":
			var ops=[]
			for id in s.grupo:
				if id!=HER:
					var papel=s.tarefas.get(id,"aguardar" if id in s.reserva else "acompanhar")
					ops.append([nome(id)+"   /   "+papel+"   ›","papel/"+id])
			ops.append(["Partir com a equipe escolhida","partir"])
			ops.append(["Voltar","sair"])
			return ["O terreiro do ferreiro","Astolfo, vença uma patrulha no círculo verde. Clique em cada aliado para alternar entre acompanhar, aguardar, buscar ervas ou separar carvão. Tarefa bem-sucedida com 10 ou mais.",ops]
	return ["Grupo","",[["Fechar","sair"]]]

func escolha_final(k):
	if k.begins_with("papel/"):
		var id=k.get_slice("/",1)
		if id not in s.reserva: s.reserva.append(id)
		elif not s.tarefas.has(id): s.tarefas[id]="buscar ervas"
		elif s.tarefas[id]=="buscar ervas": s.tarefas[id]="separar carvão"
		else:
			s.tarefas.erase(id)
			s.reserva.erase(id)
		menu="missao"
		return
	match k:
		"agressao": arena.alternar_agressao()
		"refarm":
			arena.reiniciar()
		"partir":
			s.missao="ativa"
			s.lider=HER
			colocar_camera(HER)
			for i in s.reserva.size():
				posicionar(s.reserva[i],Vector3(-4.5-i*1.4,0,0.2))
			reagrupar(Vector3(-1.3,0,0))
			logar("Astolfo • vença um combate no terreiro.")
		"ir","voltar":
			arena.sair()
			reagrupar(Vector3(0,6,-136) if k=="ir" else Vector3(-1,0,0))
		"confirmar","limpar": menu=k
		"salvar": salvar()
		"carregar": carregar()
		"apagar":
			if FileAccess.file_exists(arquivo):
				if DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))!=OK:
					logar("Não foi possível limpar o slot.")
					return
			get_tree().call_deferred("reload_current_scene")

func concluir():
	s.missao="concluída"
	s.ouro+=5
	logar("Terreiro limpo • +5 moedas.")
	for id in s.tarefas:
		var n=dado(20)
		var premio="sem recompensa"
		if n>=10:
			if s.tarefas[id]=="buscar ervas":
				s.itens.pocao+=1
				premio="+1 poção"
			else:
				s.ouro+=2
				premio="+2 moedas"
		logar("%s • %s • d20(%d) vs 10 • %s"%[nome(id),s.tarefas[id],n,premio])
	for id in s.reserva: s.fichas[id].espera=true
	s.reserva.clear()
	s.tarefas.clear()
	logar("Quem ficou espera na cabana. Tab para assumir o controle.")

func extra_tecla(k):
	if k==KEY_F5: salvar()
	if k==KEY_F9: carregar()

func salvar():
	if modo!="campo" or menu!="":
		logar("Salve durante a exploração.")
		return
	var dados={"versao":1,"estado":s,"pos":{},"memoria":memoria,"registro":historico}
	for id in corpos: dados.pos[id]=pos(id)
	var out=FileAccess.open(arquivo+".tmp",FileAccess.WRITE)
	if not out:
		logar("Falha ao abrir o slot.")
		return
	out.store_var(dados)
	out.flush()
	var ok=out.get_error()==OK
	out.close()
	if ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(arquivo+".tmp"),ProjectSettings.globalize_path(arquivo))==OK:
		logar("Progresso salvo • F9 para carregar.")
	else: logar("Erro ao gravar. Confira o espaço disponível.")

func carregar():
	var arq=FileAccess.open(arquivo,FileAccess.READ)
	if not arq:
		logar("Não há progresso salvo.")
		return
	var dados=arq.get_var(false)
	if not dados is Dictionary or dados.get("versao")!=1 or not dados.has_all(["estado","pos","memoria","registro"]):
		logar("Arquivo inválido ou incompatível.")
		return
	s=dados.estado
	memoria=dados.memoria
	historico=dados.registro
	fichas.d=load("res://jogo/dados/aliado.tres" if "d" in s.grupo else "res://jogo/dados/dissidente.tres")
	for id in corpos:
		posicionar(id,dados.pos[id])
		anim[id].play("Idle_A")
	arena.sincronizar()
	menu=""
	encerrar()
	logar("Progresso carregado.")

