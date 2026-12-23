@tool
extends StaticBody3D
## A malha visível e sua colisão nascem dos mesmos triângulos.
const Rota := preload("res://mundo/percurso.gd")
const EXTENSAO := 33
var _ruido := FastNoiseLite.new()
@onready var cidade: bool = get_parent().ligar_cidade


func _largura(n: float, lado: float) -> float:
	var largura := Rota.margem(n)
	if cidade and lado < 0:
		largura = maxf(largura, 18.0*smoothstep(276,286,n))
	return largura


func _ready() -> void:
	_ruido.seed = 4081
	_ruido.frequency = 0.116
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	# A borda invisível segura o jogador. A câmera ainda testa o solo e as rochas.
	var bordas := StaticBody3D.new()
	bordas.name = "LimiteDeMarcha"
	add_child(bordas)
	var linha := _fileira(-30)
	for inicio in range(-30, 330, 30):
		var superficie := SurfaceTool.new()
		superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
		superficie.set_material(material)
		var faces := PackedVector3Array()
		for n in range(inicio, inicio+30):
			if cidade and n >= Rota.FIM:
				break
			var proxima := _fileira(n+1)
			for i in (2*EXTENSAO):
				var a: Array = linha[i]
				var b: Array = proxima[i]
				var c: Array = linha[i+1]
				var d: Array = proxima[i+1]
				if (n+i)%2 == 0:
					_triangulo(superficie, a, b, c)
					_triangulo(superficie, c, b, d)
				else:
					_triangulo(superficie, a, d, c)
					_triangulo(superficie, a, b, d)
			if n >= Rota.FUNDO and n < Rota.FIM:
				for lado in [-1, 1]:
					var p: Vector3 = Rota.centro(n) + Vector3.RIGHT * _largura(n,lado)*lado
					var q: Vector3 = Rota.centro(n+1) + Vector3.RIGHT * _largura(n+1,lado)*lado
					_fechar(faces, p, q)
			linha = proxima
		var peca := MeshInstance3D.new()
		peca.mesh = superficie.commit()
		add_child(peca)
		if not faces.is_empty():
			var guarda := CollisionShape3D.new()
			var barreira := ConcavePolygonShape3D.new()
			barreira.backface_collision = true
			barreira.set_faces(faces)
			guarda.shape = barreira
			bordas.add_child(guarda)
		var forma := ConcavePolygonShape3D.new()
		forma.backface_collision = true
		forma.set_faces(peca.mesh.get_faces())
		var col := CollisionShape3D.new()
		col.shape = forma
		add_child(col)
		if cidade and inicio+30 >= Rota.FIM:
			break
	for n in [Rota.FUNDO, Rota.FIM]:
		if cidade and n == Rota.FIM:
			continue
		var limite := CollisionShape3D.new()
		var caixa := BoxShape3D.new()
		caixa.size = Vector3(48, 16, 1)
		limite.shape = caixa
		limite.position = Rota.centro(n) + Vector3(0, 4, 0.5 if n < 0 else -0.5)
		bordas.add_child(limite)


func _fechar(faces: PackedVector3Array, a: Vector3, b: Vector3) -> void:
	var c := a + Vector3.UP*15
	var d := b + Vector3.UP*15
	a.y -= 4
	b.y -= 4
	faces.append_array(PackedVector3Array([a,b,c, c,b,d]))


func _triangulo(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	var normal: Vector3 = (c[0]-a[0]).cross(b[0]-a[0]).normalized()
	st.set_normal(normal)
	for v in [a,b,c]:
		st.set_color(v[1])
		st.add_vertex(v[0])


func _fileira(n: int) -> Array:
	var pontos := []
	var origem := Rota.centro(n)
	var pista := Rota.meia_pista(n)
	for i in range(-EXTENSAO, EXTENSAO+1):
		var x := float(i) + signf(i)*pow(maxf(0, absi(i)-22), 2)*0.67
		var borda := absf(x)-_largura(n,x)
		var p := origem + Vector3.RIGHT*x
		var ruido := _ruido.get_noise_2d(p.x, n)
		var grao := _ruido.get_noise_2d(p.x*5.8, n*5.8)
		var distancia := absf(x) - pista + 0.85*ruido
		if n <= 22:
			distancia = minf(distancia, minf(absf(n-18.0)-1.65, maxf(absf(n)-1.9, maxf(-12-x, x))))
		var arena := smoothstep(128, 140, n)*(1.0-smoothstep(156, 168, n))
		var estrada := 1.0 - smoothstep(-1.0, 1.3, distancia)
		estrada = maxf(estrada, arena * (1-smoothstep(8, 16, absf(x))) * 0.6)
		var rocha := smoothstep(0, 7, borda)
		var serra := smoothstep(162, 265, n)
		var terra := Color("795c4c").lerp(Color("57525a"), serra)
		var caminho := Color("c99665").lerp(Color("aa8a71"), serra)
		if cidade:
			terra = Color("515947").lerp(Color("49494e"),serra)
			caminho = Color("948265").lerp(Color("716e68"),serra)
		var cor := terra.lerp(caminho, estrada).lerp(Color("494452"), rocha)
		cor *= 1.0 + 0.19*ruido + 0.12*grao
		cor.a = 1.0
		p.y += Rota.plataforma(x,n)
		var declive := 1.0
		if x > 0 and n > 178 and n < 280:
			declive = 1.0 - 2.3*smoothstep(178, 196, n)*(1.0-smoothstep(264,280,n))
		if n >= 164 and x < 0:
			declive *= 1.0-0.94*smoothstep(164,182,n)
		p.y += maxf(0, borda)*declive*(0.37 + 0.18*sin(n*0.13) + 0.32*ruido)
		if n > 292:
			p.y += (n-292)*(0.38+0.23*ruido)
		if n > 24 and n < 286 and absf(x) > 1:
			p.y += (grao*0.065 + ruido*0.14) * (1.0 - 0.73*estrada)
		pontos.append([p,cor])
	return pontos
