extends SceneTree
## Executar com --fixed-fps 60. O relógio mede o tempo de execução de cada quadro.
const Rota := preload("res://mundo/percurso.gd")
const CENA := preload("res://mundo/teste/06_cidade.tscn")
const FINAL := 176.251123
const PONTO := Vector3(7.50365, 8.20922, -176.25112)
var erros := 0
var ator: CharacterBody3D


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("O teste lê as transformações renderizadas. Execute sem --headless.")
		quit(1)
		return
	_validar.call_deferred()


func _entrada(d: Vector3) -> void:
	for acao in ["esquerda", "direita", "frente", "tras"]:
		Input.action_release(acao)
	if not is_zero_approx(d.x):
		Input.action_press("direita" if d.x > 0 else "esquerda", absf(d.x))
	if not is_zero_approx(d.z):
		Input.action_press("tras" if d.z > 0 else "frente", absf(d.z))


func _percurso(corrida: bool) -> void:
	ator.position = Vector3(-9.5, 0.04, -2.92)
	ator.velocity = Vector3.ZERO
	for i in 45:
		await physics_frame
	if corrida:
		Input.action_press("correr")
	var inicio := Time.get_ticks_usec()
	var anterior := inicio
	var tempos := PackedFloat32Array()
	var chamadas := 0
	var quadros := 0
	var sem_chao := 0
	var contatos := 0
	var fase := 0
	var metros := 0.0
	var progresso := 0
	while quadros < 3200:
		var pos := ator.position
		if fase == 0 and pos.z > -0.08:
			fase = 1
		if fase == 1 and pos.x > -0.08:
			fase = 2
		if fase == 2 and pos.distance_to(PONTO) < 0.14:
			break
		var alvo := Rota.centro(minf(-pos.z+0.55, FINAL))
		if fase == 0:
			alvo = Vector3(-9.5, 0, 0)
		elif fase == 1:
			alvo = Vector3.ZERO
		_entrada((alvo-pos).slide(Vector3.UP).normalized())
		await physics_frame
		quadros += 1
		var delta := ator.position.distance_to(pos)
		metros += delta
		if delta > 0.005:
			progresso = quadros
		if quadros-progresso > 45:
			break
		if not ator.is_on_floor():
			sem_chao += 1
		if ator.is_on_wall():
			contatos += 1
		var agora := Time.get_ticks_usec()
		tempos.append((agora-anterior)*0.001)
		anterior = agora
		chamadas += int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	_entrada(Vector3.ZERO)
	Input.action_release("correr")
	tempos.sort()
	var ms := (anterior-inicio)*0.001/quadros
	print("%s | %d quadros | %.2f s simulados | %.2f m | %.2f ms/quadro | p95 %.2f ms | %.0f desenhos | ar %d | parede %d | posição %s" % ["Corrida" if corrida else "Caminhada",quadros,quadros/60.0,metros,ms,tempos[int(tempos.size()*0.95)],float(chamadas)/quadros,sem_chao,contatos,ator.position])
	if ator.position.distance_to(PONTO) > 0.15 or sem_chao > 0 or contatos > 0:
		erros += 1
		push_error("Falha durante o trajeto")


func _verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		erros += 1
		push_error(mensagem)


func _medir(mundo: Node3D) -> void:
	var porta: Vector3 = mundo.get_node("Exterior/Patio/Forja").global_position + Vector3.BACK*3.23
	var cidade: Vector3 = mundo.get_node("Cidade/Chegada/Porta").global_position
	var ramal := absf(porta.z)+absf(porta.x)
	var pontos := PackedVector3Array([Vector3.ZERO])
	var total := ramal
	for i in range(1, int(Rota.FIM*100)+1):
		var novo := Rota.centro(i*0.01)
		total += novo.distance_to(pontos[-1])
		pontos.append(novo)
	total += pontos[-1].distance_to(cidade)
	var distancia := ramal
	var alvos := [0.25,0.5]
	for i in range(1,pontos.size()):
		var passo := pontos[i-1].distance_to(pontos[i])
		if distancia+passo >= total*alvos[0]:
			var medido := pontos[i-1].lerp(pontos[i],(total*alvos[0]-distancia)/passo)
			var nome := "MeioDoTrecho" if alvos[0]==0.25 else "MetadeDaTrilha"
			var marco: Marker3D = mundo.get_node("PrimeiraMetade/"+nome)
			_verificar(marco.global_position.distance_to(medido)<0.01,"Marco deslocado "+nome)
			_verificar(absf(marco.get_meta("metros_desde_a_porta")-total*alvos[0])<0.01,"Distância "+nome)
			alvos.pop_front()
			if alvos.is_empty():
				break
		distancia += passo
	print("Porta até cidade %.3f m | 50%% %.3f m" % [total,total/2])
	_verificar(alvos.is_empty(),"Faltou localizar marco no eixo")


func _pista(mundo: Node3D) -> void:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ator.get_node("Fisica").shape
	q.exclude = [ator.get_rid()]
	var espaco := ator.get_world_3d().direct_space_state
	var seis := [mundo.get_node("PrimeiraMetade/ProtagonistaClareira")]
	for nome in ["Anao1","Anao2","Ladino1","Ladino2","Ladino3"]:
		seis.append(mundo.get_node("Exterior/Marcos/"+nome))
	var ocupados: Array[Vector3] = []
	for marco: Marker3D in seis:
		var p := marco.global_position
		q.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*1.05)
		_verificar(espaco.intersect_shape(q,1).is_empty(), "Sem espaço para "+marco.name)
		for anterior in ocupados:
			_verificar(p.distance_to(anterior)>1.2,"Posições muito próximas na clareira")
		ocupados.append(p)
	# Duas linhas de passagem afastadas do eixo revelam cercas ou placas invasivas.
	var amostras := 0
	for i in 353:
		var n := i * 0.5
		var vetor := (Rota.centro(n+0.1)-Rota.centro(n-0.1)).cross(Vector3.UP).normalized()
		for lado in [-1,1]:
			var pos: Vector3 = Rota.centro(n) + vetor * (0.84*lado)
			pos.y = Rota.nivel(-pos.z)
			q.transform = Transform3D(Basis.IDENTITY,pos + Vector3.UP*1.07)
			var toque := espaco.intersect_shape(q,1)
			_verificar(toque.is_empty(), "Passagem obstruída em "+str(pos))
			amostras += 1
	print("Clareira | %d posições | Pista | %d amostras" % [seis.size(),amostras])


func _apoios(mundo: Node3D) -> void:
	var piso: StaticBody3D = mundo.get_node("Exterior/Terreno")
	var trecho := mundo.get_node("PrimeiraMetade")
	var espaco := ator.get_world_3d().direct_space_state
	var sonda := PhysicsShapeQueryParameters3D.new()
	var maior := 0.0
	var apoios := get_nodes_in_group("apoio_trilha")
	for apoio in apoios:
		var p: Vector3 = apoio.global_position
		var solo: Vector3 = trecho._solo(p.x,-p.z)
		maior = maxf(maior,absf(p.y-solo.y))
		_verificar(absf(p.y-solo.y)<0.045,"Apoio fora do chão "+str(p))
		for col: CollisionShape3D in apoio.find_children("*","CollisionShape3D",true,false):
			sonda.transform = col.global_transform
			sonda.shape = col.shape
			sonda.exclude = [col.get_parent().get_rid(),piso.get_rid(),piso.get_node("LimiteDeMarcha").get_rid()]
			for toque in espaco.intersect_shape(sonda,12):
				var outro: Node = toque.collider
				if outro == apoio or apoio.is_ancestor_of(outro):
					continue
				# O último poste de um módulo é o primeiro do próximo.
				if apoio.name.begins_with("Cerca") and outro.name.begins_with("Cerca"):
					continue
				_verificar(false, "%s sobrepõe %s em %s" % [apoio.name,outro.name,p])
	print("Apoios | %d | maior desvio da origem %.3f m" % [apoios.size(), maior])
	_verificar(apoios.size()>60, "Montagem incompleta")
	var fim: Vector3 = trecho.get_node("MetadeDaTrilha").global_position
	var direcao := (Rota.centro(FINAL+0.01)-Rota.centro(FINAL-0.01)).slide(Vector3.UP).normalized()
	# A última curva é oblíqua. Verifique o plano transversal, além do limite em Z.
	var distancia_minima := INF
	var instancias := 0
	for item: VisualInstance3D in trecho.find_children("*","VisualInstance3D",true,false):
		if item is MultiMeshInstance3D:
			# Os cantos da caixa do lote podem combinar extremos de peças distintas.
			# Transforme os vértices de cada instância no espaço do mapa.
			var lote: MultiMesh = item.multimesh
			var vertices := lote.mesh.get_faces()
			for i in lote.instance_count:
				var t := item.global_transform * lote.get_instance_transform(i)
				instancias += 1
				for ponto in vertices:
					var v := t*ponto
					if v.z < -162:
						distancia_minima = minf(distancia_minima, minf(v.z-fim.z, (fim-v).dot(direcao)))
			continue
		var caixa := item.get_aabb()
		for i in 8:
			var v := item.global_transform*caixa.get_endpoint(i)
			if v.z < -162:
				_verificar(v.z >= fim.z and (v-fim).dot(direcao)<=0.0, "Fora da metade %s em %s" % [item.get_path(),v])
	print("Limite | %d instâncias | margem mínima das malhas agrupadas %.3f m" % [instancias,distancia_minima])
	_verificar(is_finite(distancia_minima) and distancia_minima >= 0.0, "Malha além do limite de 50%")


func _assentamento(trecho: Node3D) -> void:
	# A origem do modelo pode estar deslocada. Testar as pontas inferiores da
	# malha depois da escala e do giro, inclusive nas duas pontas das cercas.
	var amostras := 0
	for item in trecho.get_children():
		if not item is MultiMeshInstance3D:
			continue
		var mm: MultiMesh = item.multimesh
		var base := mm.mesh.get_aabb().position.y
		var vertices := {}
		for v in mm.mesh.get_faces():
			if v.y <= base+0.002:
				vertices[v] = true
		var cerca: bool = mm.mesh == trecho._malhas[trecho.CERCA] or mm.mesh == trecho._malhas[trecho.TRAVESSA]
		for i in mm.instance_count:
			var tm: Transform3D = item.global_transform * mm.get_instance_transform(i)
			var baixo := INF
			var alto := -INF
			for v in vertices:
				var p: Vector3 = tm*v
				var desvio: float = p.y-trecho._solo(p.x,-p.z).y
				baixo = minf(baixo,desvio)
				alto = maxf(alto,desvio)
			_verificar(baixo <= 0.004 and (not cerca or alto <= 0.012), "Sem apoio em "+str(tm.origin))
			amostras += 1
	var cotas := {"Barril":0.0, "Balde":0.0, "Martelo":1.10, "FerroIncandescente":1.276}
	for nome in cotas:
		var prop := trecho.get_node("Oficina/"+nome)
		var geo: MeshInstance3D = prop if prop is MeshInstance3D else prop.find_children("*","MeshInstance3D",true,false)[0]
		var minimo := INF
		for v in geo.mesh.get_faces():
			minimo = minf(minimo,(geo.global_transform*v).y)
		_verificar(absf(minimo-cotas[nome])<0.005, "Altura de "+nome)
	print("Bases | %d instâncias e %d objetos da oficina" % [amostras,cotas.size()])


func _validar() -> void:
	var mundo := CENA.instantiate()
	root.add_child(mundo)
	ator = mundo.get_node("Capsula")
	for i in 10:
		await physics_frame
	_medir(mundo)
	_pista(mundo)
	_apoios(mundo)
	_assentamento(mundo.get_node("PrimeiraMetade"))
	await _percurso(false)
	await _percurso(true)
	print("Trilha | Falhas: ", erros)
	quit(1 if erros else 0)
