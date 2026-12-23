extends "res://mundo/teste/cidade.gd"

# Somente o enquadramento guiado. A órbita manual continua sob controle do jogador.
func _enquadrar(p: Vector3) -> float:
	if $Gameplay.s.dentro or $Gameplay.modo=="luta":
		inclinacao=65.0 if $Gameplay.s.dentro else 49.0
		return 2.0
	return super(p)
