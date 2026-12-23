extends Resource

@export var nome: String
@export var modelo: String
@export var pv: int
@export var defesa: int
@export var foco: int
@export var forca: int
@export var destreza: int
@export var arma: String
@export var dado: int
@export var alcance: float = 1.5
@export var xp: int
@export var saque: String

func modificador(valor: int) -> int:
	return floori((valor - 10) / 2.0)

func ataque() -> int:
	return modificador(destreza if arma == "Adaga" else forca)
