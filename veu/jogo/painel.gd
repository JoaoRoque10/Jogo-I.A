extends CanvasLayer
const OURO=Color("efc083")
const MARFIM=Color("fff1d3")
const VERDE=Color("89dac3")
const VERMELHO=Color("ff9d80")
var g
var bar
var status
var hud
var registro
var popup
var logtxt
var alvos={}
var placas={}
var membros=""
var anterior=""
var ult=""
var botoes=[]
var icones={}
var fazenda
var cancelar

func estilo(bg,borda):
	var a=StyleBoxFlat.new()
	a.bg_color=bg
	a.border_color=borda
	a.set_border_width_all(1)
	a.set_corner_radius_all(6)
	a.content_margin_left=12
	a.content_margin_right=12
	a.content_margin_top=6
	a.content_margin_bottom=6
	return a

func texto(p,x,y,w,h,t,tam=16,cor=MARFIM):
	var a=Label.new()
	a.text=t
	a.position=Vector2(x,y)
	a.size=Vector2(w,h)
	a.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	a.add_theme_font_size_override("font_size",tam)
	a.add_theme_color_override("font_color",cor)
	a.add_theme_color_override("font_outline_color",Color("121316"))
	a.add_theme_constant_override("outline_size",4)
	p.add_child(a)
	return a

func botao(p,x,y,w,h,t,acao):
	var a=Button.new()
	a.text=t
	a.focus_mode=Control.FOCUS_NONE
	a.add_theme_font_size_override("font_size",16)
	a.add_theme_color_override("font_color",MARFIM)
	a.add_theme_stylebox_override("normal",estilo(Color("151d23f2"),Color("857051")))
	a.add_theme_stylebox_override("hover",estilo(Color("394645"),OURO))
	a.add_theme_stylebox_override("pressed",estilo(Color("754622"),OURO))
	a.position=Vector2(x,y)
	a.size=Vector2(w,h)
	a.pressed.connect(acao)
	p.add_child(a)
	return a

func bloco(p,x,y,w,h):
	var a=Panel.new()
	a.add_theme_stylebox_override("panel",estilo(Color("10191ff0"),Color("977954")))
	a.position=Vector2(x,y)
	a.size=Vector2(w,h)
	p.add_child(a)
	return a

func montar(j):
	g=j
	for id in ["dom","astolfo","d","irmao"]:
		icones[id]=load("res://jogo/"+id+".png")
	hud=Control.new()
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	for id in g.corpos:
		var a=texto(hud,0,0,210,26,"",15)
		a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		placas[id]=a
	fazenda=texto(hud,0,0,230,28,"FARM   /   TESTE",15,OURO)
	fazenda.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	bar=Control.new()
	hud.add_child(bar)
	status=texto(bloco(hud,308,15,664,66),10,3,644,59,"",16)
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	logtxt=texto(bloco(hud,844,442,420,157),13,6,394,144,"",15)
	logtxt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	logtxt.clip_text=true
	logtxt.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
	var nomes=["1  Atacar","2  Foco","3  Defender","4  Poção","5  Encerrar","T  Alvo"]
	for i in 6:
		botoes.append(botao(hud,16+i*137,608,130,44,nomes[i],acao.bind(i)))
	var atalhos=bloco(hud,16,663,1248,44)
	texto(atalhos,14,2,1220,39,"")
	botao(hud,1070,15,194,40,"I   •   Mochila",abrir.bind("bolsa"))
	botao(hud,1070,60,194,40,"L   •   Registro",alternar)
	cancelar=atalhos.get_child(0)
	registro=bloco(self,680,120,584,510)
	var scroll=RichTextLabel.new()
	scroll.position=Vector2(16,48)
	scroll.size=Vector2(552,445)
	scroll.scroll_following=true
	scroll.add_theme_font_size_override("normal_font_size",16)
	registro.add_child(scroll)
	texto(registro,16,6,480,35,"REGISTRO   /   L para fechar",16,OURO)
	registro.hide()
	popup=Control.new()
	add_child(popup)

func alternar():
	registro.visible=not registro.visible

func abrir(k):
	if g.menu=="": g.menu=k

func acao(i):
	if g.menu!="" or g.turno!=g.s.lider or g.concluido: return
	if i==5: g.comandos("alvo")
	else: g.agir(["golpe","poder","defesa","pocao","fim"][i])

func limpar(p):
	for c in p.get_children():
		p.remove_child(c)
		c.queue_free()

func escolher(id):
	if g.menu=="": g.selecionar(id)

func marcar(a,p):
	var cam=g.mundo.camera
	a.visible=not cam.is_position_behind(p) and cam.global_position.distance_to(p)<33
	if a.visible: a.position=cam.unproject_position(p)-a.size*0.5

func atualizar():
	var s=g.s
	var combate=g.modo=="luta"
	var time=g.equipe()
	if membros!=str(time):
		membros=str(time)
		limpar(bar)
		for i in time.size():
			var id=time[i]
			var a=botao(bar,16,15+i*77,273,69,"",escolher.bind(id))
			a.icon=icones[id]
			a.expand_icon=true
			a.alignment=HORIZONTAL_ALIGNMENT_LEFT
			a.add_theme_constant_override("h_separation",12)
	for i in time.size():
		var id=time[i]
		var f=s.fichas[id]
		var b=bar.get_child(i)
		b.text=("%s%s   •   %d/%d PV\nDef %d    Foco %d   %s"%["> " if id==s.lider else "",g.nome(id),f.pv,g.fichas[id].pv,g.defesa(id),f.foco,"Fica" if f.espera else ""])
		b.modulate=Color.WHITE if id==s.lider else Color("bbc2c4")
	for id in placas:
		var a=placas[id]
		if not g.corpos[id].visible or (not combate and id in ["f","g"] and (s.dentro or g.pos(s.lider).distance_to(g.FARM)>9)) or (not combate and id==s.lider):
			a.hide()
			continue
		marcar(a,g.pos(id)+Vector3.UP*2.15)
		var hostil=id in g.inimigos if combate else id in ["f","g","l1","l2","d"] and id not in s.grupo
		a.modulate=VERMELHO if hostil else VERDE
		a.text=("◆ " if combate and id==g.alvo else "")+g.nome(id)
		if combate: a.text+="  %d PV"%s.fichas[id].pv
	if s.zona and not combate and not s.dentro: marcar(fazenda,g.FARM+Vector3.UP*3.3)
	else: fazenda.hide()
	for b in botoes: b.visible=combate and g.turno==s.lider and not g.concluido
	if combate:
		var seq=[]
		for id in g.vivos(g.ordem):
			seq.append(("› " if id==g.turno else "")+g.nome(id))
		status.text="   ·   ".join(seq)+"\n%s   /   %.1f m livres   /   %s a %.1f m   •   alcance %.1f m"%[g.nome(g.turno),g.passos,g.nome(g.alvo),g.dist(g.turno,g.alvo),g.fichas[g.turno].alcance]
	else:
		status.text=g.objetivo()+"\nNível %d   •   %s   •   %d moedas   •   %d poções"%[s.nivel,("XP %d/80"%s.xp) if s.nivel==1 else "nível máximo",s.ouro,s.itens.pocao]
	var p=s.fichas[s.lider]
	cancelar.text="Tab  Trocar     G  %s     P  %s      E  Interagir      F5  Salvar      F9  Carregar      F3  Testes      %s"%["Seguir" if p.espera else "Esperar",g.POSTOS[p.postura],("Próximo: "+g.nome(g.troca)) if g.troca!="" else "F  Câmera"]
	if ult!=str(g.historico):
		ult=str(g.historico)
		logtxt.text="\n".join(g.historico.slice(-4))
		logtxt.get_parent().visible=combate or g.historico.size()>1
		registro.get_child(0).text="\n\n".join(g.historico)
	logtxt.get_parent().visible=not s.dentro and g.menu=="" and (combate or g.historico.size()>1)
	cancelar.get_parent().visible=not s.dentro
	if s.dentro: g.arena.painel.queue_redraw()
	if anterior!=g.menu:
		anterior=g.menu
		limpar(popup)
		if g.menu!="":
			registro.hide()
			var op=g.opcoes()
			var h=163+op[2].size()*47
			var box=bloco(popup,352,(720-h)/2,576,h)
			texto(box,24,11,532,36,op[0],23,OURO)
			var desc=texto(box,24,48,528,91,op[1],16)
			desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			for i in op[2].size():
				var par=op[2][i]
				botao(box,22,144+47*i,532,41,par[0],responder.bind(par[1]))

func responder(k):
	g.resposta(k)
	anterior="!"

