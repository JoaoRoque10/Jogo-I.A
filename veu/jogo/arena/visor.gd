extends Control
## Sobreposição restrita ao treino. Coordenadas de tela do viewport do jogo.
const FUNDO := Color("101a21ee")
const MARFIM := Color("fff1d5")
const OURO := Color("fac578")
const VERDE := Color("79ebce")
const CORAL := Color("ff8967")
var arena

func _texto(centro:Vector2,t:String,cor:Color,tam:int=16):
	var fonte=ThemeDB.fallback_font
	var p=centro-Vector2(fonte.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x/2,-tam*0.34)
	draw_string_outline(fonte,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,4,Color("0c1219"))
	draw_string(fonte,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,tam,cor)

func _placa(p:Vector2,w:float,h:float,c:Color):
	var borda=Rect2(p-Vector2(w,h)*0.5,Vector2(w,h))
	draw_rect(borda,FUNDO)
	draw_rect(borda,Color(c,0.62),false,1.0)
	draw_rect(Rect2(borda.position,Vector2(3,h)),c)

func _draw():
	if not arena: return
	var j=arena.jogo
	if not j.s.dentro or j.menu!="" or j.painel.registro.visible: return
	var tela=get_viewport_rect().size
	var camera=j.mundo.camera
	var meio=Vector2(tela.x*0.5,tela.y-54)
	_placa(meio,590,66,OURO)
	var rec=arena.recarga
	var q=meio+Vector2(158,-9)
	_texto(q,"Q    Giro 360°    "+("%.1f s"%rec if rec>0 else "Pronto"),OURO if rec>0 else VERDE)
	draw_rect(Rect2(q+Vector2(-102,19),Vector2(204,4)),Color("3e4648"))
	draw_rect(Rect2(q+Vector2(-102,19),Vector2(204*(1-rec/arena.RECARGA),4)),OURO if rec>0 else VERDE)
	_texto(meio+Vector2(-124,-9),"Clique esquerdo    •    Segure para repetir",MARFIM,15)
	for i in 3:
		draw_rect(Rect2(meio+Vector2(-254+i*90,10),Vector2(81,4)),OURO if arena.combo>i else Color("43515b"))
	var ocupado=Rect2(camera.unproject_position(j.pos(arena.lider)+Vector3.UP)-Vector2(40,54),Vector2(80,108))
	var ultimo=Rect2()
	for id in ["f","g"]:
		if j.s.fichas[id].pv<=0: continue
		var p=j.pos(id)+Vector3.UP*1.7
		if camera.is_position_behind(p): continue
		var xy=camera.unproject_position(p)-Vector2(0,38)
		var base=camera.unproject_position(j.pos(id))
		var caixa=Rect2(xy-Vector2(90,20),Vector2(180,40))
		if ocupado.intersects(caixa) or ultimo.intersects(caixa):
			xy=base+Vector2(0,38)
		if xy.y>tela.y-125: xy=Vector2(base.x+126 if base.x<tela.x/2 else base.x-126,base.y-25)
		xy.y=maxf(xy.y,102)
		ultimo=Rect2(xy-Vector2(90,20),Vector2(180,40))
		if id=="g":
			_placa(xy,174,31,OURO)
			_texto(xy,"Alvo fixo   ∞" if arena.dano_alvo==0 else "%d de dano   ∞"%arena.dano_alvo,OURO,15)
		else:
			_placa(xy,157,36,CORAL)
			var pv=j.s.fichas.f.pv
			_texto(xy-Vector2(0,4),("Desvie!" if arena.preparando>0 else "Esqueleto")+"   %d/%d"%[pv,j.fichas.f.pv],CORAL if arena.preparando else MARFIM,15)
			draw_rect(Rect2(xy+Vector2(-69,9),Vector2(138,4)),Color("432a25"))
			draw_rect(Rect2(xy+Vector2(-69,9),Vector2(138.0*pv/j.fichas.f.pv,4)),CORAL)
	for i in arena.orbes.size():
		if not arena.orbes[i].get_meta("pousou"): continue
		var p=arena.orbes[i].position+Vector3.UP*0.62
		if not camera.is_position_behind(p):
			_texto(camera.unproject_position(p)-Vector2(0,13),"%d XP"%j.s.treino.xp[i].valor,VERDE,14)
