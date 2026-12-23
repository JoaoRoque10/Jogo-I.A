@tool
extends RefCounted
## n = distância projetada para o norte (-Z). A distância percorrida inclui as curvas.
const FIM := 292.0
const ENTRADA := 132.0
const SAIDA := 164.0
const FUNDO := -9.0


static func eixo(n: float) -> float:
	if n < ENTRADA:
		var a := PI * clampf((n - 20.0) / 112.0, 0, 1)
		return 12.6 * sin(3*a) * sin(a) * sin(a)
	var b := PI * clampf((n - SAIDA) / (FIM - SAIDA), 0, 1)
	return 66.7 * sin(b) * sin(b) * (1.0 + 0.36*sin(3*b))


static func nivel(n: float) -> float:
	return 6.0 * clampf((n-24.0)/104.0, 0, 1) + 22.0 * clampf((n-164.0)/122.0, 0, 1)


static func centro(n: float) -> Vector3:
	return Vector3(eixo(n), nivel(n), -n)


static func escala(n: float) -> float:
	# Mantém a largura real da estrada mesmo nos trechos oblíquos.
	return Vector2(eixo(n+0.5)-eixo(n-0.5), 1).length()


static func margem(n: float) -> float:
	var vila := 1.0-smoothstep(20, 36, n)
	var arena := smoothstep(115, 132, n) * (1.0-smoothstep(164, 181, n))
	var portal := smoothstep(275, 288, n)
	var estreito := (5.3 + 0.72*sin(n*0.19) + 0.5*cos(n*0.34)) * escala(n)
	return maxf(estreito, maxf(vila*21.0, maxf(arena*18.0, portal*9.0)))


static func meia_pista(n: float) -> float:
	return (2.76 + 0.46*sin(n*0.19) + 0.28*cos(n*0.39)) * escala(n)


static func plataforma(x: float, n: float) -> float:
	# Platô na esquerda da clareira. O acesso pelo sul sobe 2,5 m em 8 m.
	var lateral := minf(clampf((x+17)/3, 0, 1), clampf((-5-x)/4, 0, 1))
	var longitudinal := minf(clampf((n-142)/8, 0, 1), clampf((164-n)/5, 0, 1))
	return 2.5 * minf(lateral, longitudinal)
