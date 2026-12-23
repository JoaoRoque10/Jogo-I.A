extends SceneTree
## Executar com --fixed-fps 60 --script res://jogo/arena/validar.gd
var g
var a
var falhas := 0

func _initialize():
	run.call_deferred()

func conferir(ok, motivo):
	if not ok:
		falhas+=1
		push_error(motivo)

func frames(n):
	for i in n: await physics_frame

func mouse(ponto,ativo):
	var evento=InputEventMouseButton.new()
	evento.position=g.mundo.camera.unproject_position(ponto)
	evento.button_index=MOUSE_BUTTON_LEFT
	evento.pressed=ativo
	# unproject_position já entrega coordenadas locais do viewport.
	root.push_input(evento,true)

func giro():
	var e=InputEventKey.new()
	e.keycode=KEY_Q
	e.pressed=true
	root.push_input(e)

func run():
	var mundo=load("res://jogo/campo.tscn").instantiate()
	root.add_child(mundo)
	g=mundo.get_node("Gameplay")
	await frames(10)
	a=g.arena
	g.arquivo="user://ensaio_arena_%d.save"%Time.get_ticks_usec()
	giro()
	await frames(3)
	conferir(a.golpe=="" and not g.s.dentro,"Q fora do treino")
	# Simular um slot anterior à arena com os dois esqueletos abatidos.
	g.s.erase("treino")
	g.s.mortos=["f","g"]
	g.s.fichas.g.pv=0
	g.s.fichas.f.pv=0
	g.s.xp=68
	g.salvar()
	g.carregar()
	conferir(g.s.fichas.g.pv==14 and g.s.fichas.f.pv==8 and g.s.xp==68,"Slot legado")
	g.posicionar("astolfo",Vector3(8,0,-16.6))
	await frames(6)
	g.resposta("agressao")
	conferir(g.s.dentro and g.modo=="campo" and g.turno=="","Início sem turnos")
	var fixo=g.pos("g")
	mouse(g.pos("astolfo")+Vector3.FORWARD*2,true)
	await frames(2)
	mouse(Vector3.ZERO,false)
	await frames(28)
	conferir(g.s.fichas.f.pv==8,"Estocada atrás do jogador")
	g.posicionar("astolfo",Vector3(8,0,-18.1))
	await frames(52)
	mouse(g.pos("f")+Vector3.UP,true)
	await frames(2)
	mouse(Vector3.ZERO,false)
	await frames(28)
	conferir(g.s.fichas.f.pv==8,"Estocada fora de alcance")
	g.posicionar("astolfo",Vector3(8,0,-16.6))
	await frames(52)
	mouse(g.pos("f")+Vector3.UP,true)
	await frames(48)
	mouse(Vector3.ZERO,false)
	conferir(g.s.fichas.f.pv==1 and a.combo==2,"Dois acertos e um dano por ataque")
	g.posicionar("astolfo",Vector3(9.5,0,-16.5))
	await frames(12)
	giro()
	await frames(54)
	conferir(a.dano_alvo==9 and g.s.fichas.f.pv==0,"Giro atingiu alvos opostos uma vez")
	giro()
	await frames(30)
	conferir(a.dano_alvo==9 and a.orbes.size()==1 and g.s.xp==68,"Recarga e XP pendente")
	g.salvar()
	g.carregar()
	await frames(3)
	conferir(a.orbes.size()==1 and g.s.treino.volta>0,"Restaurar esfera e tempo de retorno")
	if a.orbes.size()==1: g.posicionar("astolfo",a.orbes[0].position)
	await frames(10)
	conferir(a.orbes.is_empty() and g.s.xp==3 and g.s.nivel==2,"Coleta única e nível máximo")
	await frames(220)
	conferir(g.s.fichas.f.pv==8 and g.corpos.f.visible and g.s.itens.osso==1,"Reapareceu com osso na mochila")
	g.posicionar("astolfo",Vector3(10,0,-17.5))
	await frames(10)
	mouse(g.pos("g")+Vector3.UP,true)
	await frames(235)
	mouse(Vector3.ZERO,false)
	conferir(a.dano_alvo>14 and g.s.fichas.g.pv==14 and g.pos("g").is_equal_approx(fixo),"Alvo imóvel e imortal")
	conferir(g.s.itens.fragmento==1 and a.orbes.is_empty(),"Fragmento sem XP do alvo")
	g.posicionar("astolfo",Vector3.ZERO)
	await frames(6)
	conferir(not g.s.dentro and a.golpe=="" and not a.painel.visible,"Saída durante golpe")
	g.posicionar("astolfo",Vector3(0,6,-140))
	await frames(4)
	g.resposta("ajuda")
	conferir(g.modo=="luta" and g.ordem.size()==6 and g.turno!="","Emboscada mantém iniciativa")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.arquivo))
	print("Treino em tempo real | Falhas: ",falhas)
	quit(1 if falhas else 0)
