@tool
extends Node3D
## Testes cumulativos. O cenário final usa etapa 5 e não instancia o jogador.
@export_range(1,5) var etapa := 5
@export var ligar_cidade := false


func _enter_tree() -> void:
	if ligar_cidade:
		var ceu: Sky = $Ambiente.environment.sky
		if Engine.is_editor_hint():
			ceu = ceu.duplicate()
			$Ambiente.environment.sky = ceu
		var atmosfera := ShaderMaterial.new()
		atmosfera.shader = preload("res://mundo/cidade/ceu.gdshader")
		ceu.sky_material = atmosfera
		$Ambiente.environment.fog_density = 0.00235
		$Ambiente.environment.fog_light_color = Color("6b7283")
		$Ambiente.environment.ambient_light_color = Color("b7c2ec")
		$Poente.light_energy = 0.60


func _ready() -> void:
	_habilitar($Patio, etapa >= 2)
	_habilitar($Portao, etapa >= 4 and not ligar_cidade)
	$Paisagem.montar(etapa, ligar_cidade)
	$Arredores.montar(etapa)
	if ligar_cidade:
		var vale := preload("res://mundo/cidade/vale.gd").new()
		add_child(vale)
		vale.montar()
	if etapa < 5:
		$Ambiente.environment.fog_enabled = false
		$Poente.light_color = Color.WHITE
		$Poente.light_energy = 1.0


func _habilitar(ramo: Node3D, ativo: bool) -> void:
	ramo.visible = ativo
	if not ativo:
		ramo.process_mode = Node.PROCESS_MODE_DISABLED
