extends RefCounted
## The sounds of the trades, for sfx_content.gd (its header says what the numbers mean):
## picking, mining and skinning, and working at a forge, a cauldron or a workbench.

const Maker = preload("res://tools/content/audio/sfx_maker.gd")

var recipes: Array[Dictionary] = []


func _init() -> void:
	_gathering()
	_fishing()
	_crafting()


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


func _gathering() -> void:
	_add(
		"gather_herb",
		-9.0,
		[
			_dust(3200, 1100, 0.14, 1.0, {"trem": [40.0, 0.8]}),
			_dust(2600, 800, 0.12, 0.9, {"at": 0.12}),
			_tone("tri", 330, 480, 0.07, 0.6, {"at": 0.2})
		]
	)
	_add(
		"mine_strike",
		-10.0,
		[
			_tone("tri", 1480, 1390, 0.13, 0.8, {"fm": [2.41, 1.2], "p": 5}),
			_dust(3000, 700, 0.05, 1.0),
			_tone("sine", 190, 90, 0.08, 0.7)
		],
		{"takes": 3}
	)
	_add(
		"skin_cut",
		-13.0,
		[
			_dust(1500, 3600, 0.13, 1.0, {"trem": [55.0, 0.5]}),
			_dust(700, 420, 0.08, 0.5, {"at": 0.03})
		],
		{"takes": 3}
	)
	_add(
		"gather_hide",
		-9.0,
		[
			_dust(900, 2600, 0.22, 1.0, {"trem": [42.0, 0.6]}),
			_dust(500, 200, 0.12, 1.0, {"at": 0.2}),
			_tone("sine", 150, 80, 0.1, 0.6, {"at": 0.2})
		],
		{"takes": 2}
	)
	_add(
		"gather_ore",
		-8.0,
		[
			_tone("tri", 1150, 1080, 0.22, 0.7, {"fm": [2.41, 0.9], "p": 4}),
			_dust(2600, 500, 0.07, 1.0),
			_dust(1500, 400, 0.16, 0.7, {"at": 0.1})
		],
		{"takes": 2}
	)


func _fishing() -> void:
	_add("fish_cast", -12.0, [_air(900, 3400, 0.24, 1.0, {"a": 0.08, "p": 2})], {"takes": 2})
	_add(
		"fish_plop",
		-13.0,
		[_tone("sine", 300, 760, 0.07, 1.0, {"bend": 1}), _dust(1800, 500, 0.12, 0.5)],
		{"takes": 2}
	)
	_add(
		"fish_bite",
		-5.0,
		[
			_dust(3200, 500, 0.3, 1.0, {"p": 2}),
			_tone("sine", 520, 170, 0.12, 0.9),
			_tone("sine", 260, 820, 0.08, 0.7, {"at": 0.13, "bend": 1}),
			_tone("sine", 340, 960, 0.07, 0.5, {"at": 0.22, "bend": 1})
		],
		{"takes": 2}
	)
	_add(
		"fish_reel",
		-17.0,
		[_tone("square", 1500, 1100, 0.02, 0.6, {"lp": [3600, 1400]}), _dust(4200, 1600, 0.03)],
		{"takes": 2}
	)
	_add(
		"fish_land",
		-7.0,
		[
			_dust(2600, 500, 0.24, 0.9, {"p": 2}),
			_dust(900, 260, 0.07, 1.0, {"at": 0.2}),
			_dust(900, 260, 0.06, 0.8, {"at": 0.31}),
			_tone("tri", 392, 587, 0.12, 0.5, {"at": 0.08})
		],
		{"takes": 2}
	)
	_add("fish_lost", -9.0, [_tone("tri", 420, 190, 0.2, 0.8), _dust(1600, 400, 0.16, 0.6)])


func _crafting() -> void:
	var ui: Dictionary = {"ui": true, "jitter": 0.03}
	var anvil: Array[Dictionary] = []
	for i: int in 3:
		var how: Dictionary = {"at": i * 0.19, "fm": [2.41, 1.0], "p": 4}
		anvil.append(_tone("tri", 1240 - 60 * (i % 2), 1180, 0.3, 0.8, how))
		anvil.append(_dust(2600, 400, 0.05, 1.0, {"at": i * 0.19}))
	_add("craft_smith", -9.0, anvil, ui)
	var bubbles: Array[Dictionary] = [_dust(500, 1500, 0.6, 0.5, {"a": 0.2, "p": 1.5})]
	for i: int in 7:
		var from: float = 260.0 + (i * 137) % 260
		bubbles.append(_tone("sine", from, from * 2.1, 0.07, 0.9, {"at": i * 0.08, "bend": 1}))
	var stitches: Array[Dictionary] = []
	for i: int in 3:
		stitches.append(_dust(1400, 3000, 0.09, 0.8, {"at": i * 0.2, "trem": [60.0, 0.4]}))
		stitches.append(_dust(420, 180, 0.1, 1.0, {"at": 0.11 + i * 0.2}))
	_add("craft_leather", -9.0, stitches, ui)
	_add("craft_brew", -9.0, bubbles, ui)
	# Fat in a hot pan, a stir and a lid.
	var pan: Array[Dictionary] = [_air(5200, 3400, 0.85, 0.7, {"a": 0.05, "trem": [31.0, 0.7]})]
	for i: int in 5:
		pan.append(_air(6400, 2600, 0.03, 0.9, {"at": 0.07 + i * 0.13}))
	pan.append(_tone("tri", 620, 600, 0.16, 0.5, {"at": 0.62, "fm": [1.7, 0.8]}))
	pan.append(_tone("tri", 480, 470, 0.22, 0.6, {"at": 0.74, "fm": [1.7, 0.8]}))
	_add("craft_cook", -10.0, pan, ui)
	# Three bites and a contented hum.
	var bites: Array[Dictionary] = []
	for i: int in 3:
		bites.append(_dust(2400 - 300 * i, 600, 0.09, 1.0, {"at": i * 0.17, "trem": [70.0, 0.6]}))
	bites.append(_tone("tri", 262, 330, 0.24, 0.45, {"at": 0.52, "a": 0.05}))
	_add("eat", -9.0, bites, ui)
	_camping()


## Dry branches; canvas shaken out, pegs knocked in; canvas folded and strapped.
func _camping() -> void:
	var snaps: Array[Dictionary] = []
	for i: int in 3:
		snaps.append(_dust(3800 - 500 * i, 900, 0.04, 1.0, {"at": 0.02 + i * 0.07, "p": 5}))
		snaps.append(_tone("tri", 520 - 90 * i, 210, 0.05, 0.6, {"at": 0.02 + i * 0.07}))
	_add("gather_wood", -9.0, snaps, {"takes": 2})
	var pitch: Array[Dictionary] = [
		_air(500, 1900, 0.34, 1.0, {"a": 0.1, "trem": [13.0, 0.6]}),
		_dust(1500, 300, 0.22, 0.7, {"at": 0.2})
	]
	for i: int in 3:
		pitch.append(_tone("tri", 760 + 60 * i, 420, 0.06, 1.0, {"at": 0.5 + i * 0.17, "p": 5}))
		pitch.append(_dust(1200, 260, 0.07, 0.8, {"at": 0.5 + i * 0.17}))
	_add("camp_pitch", -8.0, pitch)
	var fold: Array[Dictionary] = []
	for i: int in 3:
		fold.append(_air(2000 - 350 * i, 600, 0.2, 1.0, {"at": i * 0.2, "trem": [16.0, 0.5]}))
	fold.append(_dust(700, 180, 0.14, 1.0, {"at": 0.62}))
	_add("camp_pack", -9.0, fold)
	_homes()
	_garden()


## An axe in a trunk; coins on wood; hammer and saw; something heavy set down.
func _homes() -> void:
	_add(
		"wood_chop",
		-8.0,
		[
			_dust(1900, 320, 0.08, 1.0, {"p": 4}),
			_tone("tri", 320, 150, 0.09, 0.9, {"p": 4}),
			_dust(4200, 1500, 0.05, 0.4, {"at": 0.03})
		],
		{"takes": 3}
	)
	var ui: Dictionary = {"ui": true, "jitter": 0.03}
	var coins: Array[Dictionary] = [_dust(700, 200, 0.12, 0.9, {"at": 0.3})]
	for i: int in 4:
		var pitch: float = 2100.0 + 230.0 * ((i * 3) % 4)
		coins.append(_tone("sine", pitch, pitch, 0.14, 0.8, {"at": i * 0.07, "p": 3.5}))
	_add("home_buy", -10.0, coins, ui)
	var work: Array[Dictionary] = []
	for i: int in 2:
		var saw: Dictionary = {"at": i * 0.24, "a": 0.04, "trem": [48.0, 0.8]}
		work.append(_air(1800 + 500 * i, 3600, 0.2, 0.7, saw))
	for i: int in 4:
		var at: float = 0.55 + i * 0.16
		work.append(_tone("tri", 540 + 40 * (i % 2), 300, 0.08, 1.0, {"at": at, "p": 5}))
		work.append(_dust(1300, 260, 0.07, 0.8, {"at": at}))
	_add("home_build", -8.0, work, ui)
	_add(
		"home_place",
		-10.0,
		[_dust(620, 170, 0.12, 1.0), _tone("sine", 150, 80, 0.1, 0.9), _dust(1500, 500, 0.05, 0.3)],
		ui
	)


func _garden() -> void:
	_add(
		"garden_water",
		-13.0,
		[
			_air(2600, 1700, 0.24, 0.7, {"p": 1.6}),
			_air(4800, 3600, 0.16, 0.35, {"at": 0.05}),
			_tone("sine", 900, 1500, 0.04, 0.3, {"at": 0.09}),
			_tone("sine", 1200, 1900, 0.04, 0.25, {"at": 0.17})
		]
	)
	_add(
		"garden_plant",
		-10.0,
		[
			_dust(900, 260, 0.13, 1.0),
			_dust(2200, 800, 0.05, 0.4),
			_dust(700, 200, 0.12, 0.8, {"at": 0.16})
		]
	)
	_add(
		"garden_harvest",
		-9.0,
		[
			_dust(1600, 400, 0.12, 0.9),
			_air(3000, 1800, 0.14, 0.4, {"at": 0.03}),
			_tone("tri", 420, 640, 0.09, 0.8, {"at": 0.12}),
			_tone("tri", 630, 840, 0.12, 0.7, {"at": 0.2})
		]
	)
	var dig: Array[Dictionary] = []
	for i: int in 3:
		dig.append(_dust(1300, 300, 0.13, 1.0, {"at": i * 0.22}))
		dig.append(_tone("sine", 170, 80, 0.09, 0.6, {"at": i * 0.22 + 0.03}))
	_add("garden_dig", -9.0, dig, {"ui": true, "jitter": 0.03})
