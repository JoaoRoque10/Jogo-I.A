extends SceneTree
var g
func _initialize():
	run.call_deferred()
func run():
	var m=load("res://jogo/campo.tscn").instantiate()
	root.add_child(m)
	g=m.get_node("Gameplay")
	for i in 10: await physics_frame
	g.posicionar("astolfo",Vector3(0,6,-140))
	g.eventos()
	assert(g.menu=="escolha")
	g.resposta("ajuda")
	g.s.fichas.astolfo.pv=0
	g.s.fichas.dom.pv=0
	g.s.fichas.irmao.pv=0
	g.resolver()
	assert(g.menu=="derrota")
	g.resposta("repetir")
	assert(g.s.rel.irmaos==0 and g.s.fichas.astolfo.pv==26)
	g.resposta("ajuda")
	for id in ["l1","d"]: g.s.fichas[id].pv=0
	g.resolver()
	assert(g.menu=="rendicao")
	g.resposta("recrutar")
	assert(g.s.grupo==["astolfo","dom","d"] and g.s.rel.d==15)
	g.recomecar()
	g.resposta("apoio")
	for id in ["dom","irmao"]: g.s.fichas[id].pv=0
	g.resolver()
	assert(g.menu=="traicao")
	g.resposta("defender")
	for id in ["l1","l2"]: g.s.fichas[id].pv=0
	g.resolver()
	assert(g.s.grupo==["astolfo","d"] and g.s.rel.irmaos==-40)
	print("HISTORIA OK")
	g.arquivo="user://teste_%d.save"%Time.get_ticks_usec()
	g.menu="missao"
	g.resposta("papel/d")
	g.resposta("papel/d")
	g.resposta("partir")
	assert(g.equipe()==["astolfo"])
	g.salvar()
	g.s.ouro=44
	g.carregar()
	assert(g.s.ouro==0 and g.s.tarefas.d=="buscar ervas")
	g.rolagens=[10]
	g.concluir()
	assert(g.s.itens.pocao==4 and g.s.ouro==5)
	g.salvar()
	g.carregar()
	assert(g.s.missao=="concluída")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.arquivo))
	print("MISSAO E SAVE OK")
	g.recomecar()
	g.menu=""
	g.posicionar("astolfo",g.FARM)
	g.eventos()
	assert(g.s.dentro and g.modo=="campo" and g.ordem.is_empty())
	g.s.itens.osso=1
	g.arena._acerto("f",9)
	g.s.fichas.astolfo.pv=1
	g.arena._ferido()
	assert(g.s.itens.osso==1 and g.pos("astolfo").z==0)
	g.posicionar("astolfo",g.FARM)
	g.eventos()
	assert(g.s.treino.volta>0)
	g.arena._acerto("g",14)
	assert(g.s.fichas.g.pv==14 and g.s.itens.fragmento==1)
	g.posicionar("astolfo",Vector3.ZERO)
	g.eventos()
	g.resposta("deposito")
	g.resposta("osso")
	g.posicionar("astolfo",g.FARM)
	g.eventos()
	assert(g.s.dentro and g.s.ouro==1)
	g.s.itens.fragmento=2
	g.resposta("armar/astolfo")
	assert(g.defesa("astolfo")==15 and g.s.credito==0 and g.s.itens.fragmento==0)
	g.resposta("refarm")
	assert(g.s.fichas.astolfo.bonus==0)
	assert(g.s.xp==0)
	g.recomecar()
	g.resposta("passou")
	assert(g.s.grupo==["astolfo"] and g.s.marcas.rota=="passou")
	g.recomecar()
	g.resposta("apoio")
	for id in ["dom","irmao"]: g.s.fichas[id].pv=0
	g.resolver()
	g.resposta("abandonar")
	assert(not g.s.marcas.defendeu and not "d" in g.s.grupo)
	g.recomecar()
	g.resposta("ajuda")
	for id in ["l1","l2"]: g.s.fichas[id].pv=0
	g.resolver()
	g.resposta("recusar")
	assert(g.s.grupo==["astolfo","dom"] and g.s.rel.irmaos==20)
	g.reagrupar(Vector3(6.8,0,-15))
	g.eventos()
	assert(g.turno=="" and g.s.dentro)
	g.selecionar("dom")
	assert(g.s.lider=="dom" and g.troca=="")
	print("FARM, ESCOLHAS E TROCA OK")
	quit()
