extends RefCounted
## The sounds of bows, crossbows and what they shoot, for sfx_content.gd (its header
## says what `_add` takes). `shot_<weapon type>` is played by the Attack state.

const Maker = preload("res://tools/content/audio/sfx_maker.gd")

var recipes: Array[Dictionary] = []


func _init() -> void:
	_add(
		"shot_bow",
		-9.0,
		[
			_tone("tri", 240, 150, 0.12, 1.0, {"p": 4}),
			_air(3000, 1300, 0.13, 0.6, {"at": 0.015}),
			_dust(1200, 300, 0.04, 0.6)
		],
		{"takes": 3}
	)
	_add(
		"shot_crossbow",
		-7.5,
		[
			_dust(2600, 500, 0.03, 1.0),
			_tone("tri", 170, 70, 0.1, 1.0, {"p": 5}),
			_tone("square", 900, 300, 0.03, 0.35, {"lp": [3000, 900]}),
			_air(3600, 1500, 0.1, 0.5, {"at": 0.02})
		],
		{"takes": 3}
	)
	# The ranger's spear, when there are no arrows.
	_add(
		"attack_ranger",
		-10.0,
		[_air(900, 3400, 0.12, 1.0, {"a": 0.02}), _dust(1500, 500, 0.05, 0.4, {"at": 0.05})],
		{"takes": 3}
	)
	_add(
		"arrow_stick",
		-15.0,
		[
			_dust(1800, 300, 0.04, 1.0),
			_tone("tri", 310, 190, 0.09, 0.7, {"vib": [38.0, 0.06], "p": 4})
		],
		{"takes": 3, "gap": 0.05}
	)
	_add(
		"magic_fizz",
		-17.0,
		[_air(5200, 900, 0.16, 0.8, {"p": 2}), _tone("sine", 1300, 420, 0.12, 0.4)],
		{"takes": 3, "gap": 0.05}
	)


func _add(id: String, volume: float, layers: Array, extras: Dictionary = {}) -> void:
	var recipe: Dictionary = {"id": id, "volume": volume, "layers": layers}
	recipe.merge(extras)
	recipes.append(recipe)


func _tone(
	wave: String, from: float, to: float, seconds: float, gain: float = 1.0, more: Dictionary = {}
) -> Dictionary:
	return Maker.layer(wave, from, to, seconds, gain, more)


## Filtered noise: a band that moves from one pitch to another.
func _air(
	from: float, to: float, seconds: float, gain: float = 1.0, more: Dictionary = {}
) -> Dictionary:
	var band: Dictionary = {"bp": [from, to]}
	band.merge(more)
	return Maker.layer("noise", 0.0, 0.0, seconds, gain, band)


## Noise with everything over a falling pitch cut away: thuds, earth, breath.
func _dust(
	from: float, to: float, seconds: float, gain: float = 1.0, more: Dictionary = {}
) -> Dictionary:
	var low: Dictionary = {"lp": [from, to]}
	low.merge(more)
	return Maker.layer("noise", 0.0, 0.0, seconds, gain, low)

## A small bell or glass ping.
