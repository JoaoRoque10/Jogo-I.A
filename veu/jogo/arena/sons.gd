extends Node
## Banco mono da arena. O gerador local não altera os dados da campanha.

const TAXA := 22050
const VOZES := 5
static var banco := {}
var _vozes: Array[AudioStreamPlayer] = []
var _indice := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if banco.is_empty():
		_rng.seed = 4193
		_montar()
	_rng.randomize()
	for i in VOZES:
		var voz := AudioStreamPlayer.new()
		voz.volume_db = -14.0
		add_child(voz)
		_vozes.append(voz)


func tocar(chave: String) -> void:
	if _vozes.is_empty() or not banco.has(chave):
		return
	var voz := _vozes[_indice]
	_indice = (_indice + 1) % VOZES
	voz.stream = banco[chave]
	voz.pitch_scale = 1.0 if chave in ["xp", "alerta"] else _rng.randf_range(0.96, 1.04)
	voz.play()


func _montar() -> void:
	# Cada camada indica início, duração, frequências inicial e final,
	# ganho e tempo de ataque relativo. Frequência negativa seleciona ruído.
	_gravar("estocada", [
		[0, .18, -650, -4050, .68, .35], [.04, .12, 340, 124, .21, .25]
	])
	_gravar("corte", [
		[0, .25, -3600, -510, .64, .24], [.01, .19, 265, 75, .28, .33]
	])
	_gravar("giro", [
		[0, .36, -460, -3200, .76, .49], [.06, .36, 187, 61, .28, .38],
		[.20, .34, -3100, -350, .68, .30], [.22, .28, 340, 86, .13, .24]
	])
	_gravar("osso", [
		[0, .065, -4500, -900, .46, .02], [0, .08, 940, 691, .43, .02],
		[.006, .13, 270, 138, .32, .03], [.037, .07, 1330, 960, .21, .02]
	])
	_gravar("metal", [
		[0, .08, -5900, -640, .54, .02], [0, .11, 215, 82, .4, .03],
		[0, .27, 1397, 1390, .21, .01], [.003, .19, 2342, 2336, .11, .01]
	])
	_gravar("queda", [
		[0, .28, 146, 48, .48, .03], [0, .21, -2350, -260, .64, .03],
		[.09, .12, 583, 421, .22, .02], [.15, .10, -3300, -710, .46, .03],
		[.22, .12, 1120, 913, .12, .02]
	])
	_gravar("xp", [
		[0, .29, 740, 740, .25, .035], [.056, .38, 1109, 1109, .24, .025],
		[.065, .22, 2218, 2218, .07, .04]
	])
	_gravar("alerta", [
		[0, .23, -420, -2400, .49, .64], [.02, .23, 226, 415, .29, .47],
		[.08, .16, 492, 884, .10, .48]
	])
	_gravar("ferido", [
		[0, .09, -3100, -420, .48, .03], [0, .23, 191, 58, .56, .02],
		[.008, .18, 346, 90, .23, .06]
	])


func _gravar(chave: String, camadas: Array) -> void:
	var mix := PackedFloat32Array()
	for c in camadas:
		var inicio := roundi(c[0] * TAXA)
		var total := roundi(c[1] * TAXA)
		if mix.size() < inicio + total:
			mix.resize(inicio + total)
		var fase := 0.0
		var ruido := 0.0
		var grave := 0.0
		var ataque: float = c[5]
		for i in total:
			var u := float(i) / (total - 1)
			var hz := lerpf(c[2], c[3], u)
			var nivel := u / ataque if u < ataque else pow((1.0-u)/(1.0-ataque), 3.0)
			var amostra: float
			if hz < 0:
				# Duas médias com velocidades diferentes delimitam o sopro da lâmina.
				var filtro := 1.0 - exp(TAU * hz / TAXA)
				ruido = lerpf(ruido, _rng.randf_range(-1.0, 1.0), filtro)
				grave = lerpf(grave, ruido, filtro * .20)
				amostra = ruido - grave
			else:
				fase += TAU * hz / TAXA
				amostra = sin(fase)
			mix[inicio+i] += amostra * nivel * c[4]
	var bytes := PackedByteArray()
	bytes.resize(mix.size() * 2)
	for i in mix.size():
		bytes.encode_s16(i * 2, roundi(clampf(mix[i], -1.0, 1.0) * 30000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = TAXA
	wav.data = bytes
	banco[chave] = wav
