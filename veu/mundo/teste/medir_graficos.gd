extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var scene = load("res://mundo/teste/06_cidade.tscn").instantiate()
	root.add_child(scene)
	var sun: DirectionalLight3D = scene.get_node("Exterior/Poente")
	var player: CharacterBody3D = scene.get_node("Capsula")
	for i in 12:
		await process_frame
	print("nodes=",get_node_count()," lights=",scene.find_children("*","Light3D",true,false).size()," meshes=",scene.find_children("*","MeshInstance3D",true,false).size())
	if not sun.shadow_enabled or root.msaa_3d != Viewport.MSAA_2X or DisplayServer.get_name() == "headless":
		push_error("Use a janela gráfica e o perfil padrão para a comparação.")
		quit(1)
		return
	for p in [Vector3.ZERO,Vector3(0,6,-139),Vector3(0,28,-310),Vector3(0,32,-368)]:
		player.velocity = Vector3.ZERO
		player.position = p + Vector3.UP*0.1
		for mode in range(4):
			# 0 padrão, 1 sem MSAA, 2 sem sombras solares, 3 leve.
			sun.shadow_enabled = mode < 2
			root.msaa_3d = Viewport.MSAA_2X if mode%2==0 else Viewport.MSAA_DISABLED
			for i in 35:
				await process_frame
			var t = Time.get_ticks_usec()
			for i in 160:
				await process_frame
			print(p.z," mode ",mode," ms ",snappedf((Time.get_ticks_usec()-t)/160000.0,0.01)," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
