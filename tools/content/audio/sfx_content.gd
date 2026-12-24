extends RefCounted
## The recipes of every sound effect (see sfx_maker.gd for what the layers mean),
## for tools/build_audio.gd. `_add(id, volume in dB, layers, extras)`; extras:
##   takes   versions to pick from     jitter  random pitch each time
##   gap     seconds before it may play again
##   room    0..1, how far away the walls are
##   ui      a menu sound (its own bus, never positioned)
## Names the code puts together: attack_/charged_<class>, skill_<skill id>,
## alert_/die_<EnemyData.voice>, hit_<material>, step_<ground>, drop_<rarity>.

const Maker = preload("res://tools/content/audio/sfx_maker.gd")

## Notes used by jingles (the lantern theme's 5 1 2 3, in D).
const A4: float = 440.0
const D5: float = 587.3
const E5: float = 659.3
const FS5: float = 740.0
const A5: float = 880.0
const D6: float = 1174.7
const FS6: float = 1480.0
const A6: float = 1760.0

var recipes: Array[Dictionary] = []


func _init() -> void:
	_hero()
	_classes()
	recipes.append_array(preload("res://tools/content/audio/sfx_shots.gd").new().recipes)
	_warrior_and_rogue_skills()
	_ranger_and_druid_skills()
	_mage_and_summoner_skills()
	_hits()
	_enemies()
	_bosses()
	_loot()
	_world()
	_jingles()
	_menus()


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
func _ping(freq: float, at: float, seconds: float, gain: float = 1.0) -> Array[Dictionary]:
	return [
		_tone("sine", freq, freq, seconds, gain, {"at": at, "p": 3.5}),
		_tone("sine", freq * 2.76, freq * 2.76, seconds * 0.5, gain * 0.3, {"at": at, "p": 5}),
	]


func _pings(freqs: Array[float], every: float, seconds: float) -> Array[Dictionary]:
	var layers: Array[Dictionary] = []
	for i: int in freqs.size():
		layers.append_array(_ping(freqs[i], i * every, seconds))
	return layers


# --- The hero ------------------------------------------------------------


func _hero() -> void:
	for ground: Array in [
		["grass", 2600.0, 1100.0, 0.09],
		["stone", 1500.0, 500.0, 0.06],
		["mud", 700.0, 260.0, 0.13],
		["sand", 3400.0, 1500.0, 0.12],
	]:
		_add(
			"step_%s" % ground[0],
			-23.0 if ground[0] != "stone" else -21.0,
			[
				_air(ground[1], ground[2], ground[3], 1.0, {"q": 1.0, "p": 3}),
				_tone("sine", 110, 60, 0.05, 0.5)
			],
			{"takes": 3, "jitter": 0.1, "gap": 0.12}
		)
	_add("dodge", -10.0, [_air(500, 1700, 0.2, 1.0, {"a": 0.04, "q": 1.2, "p": 2})])
	_add("charge_ready", -13.0, _ping(A5, 0.0, 0.3) + _ping(D6, 0.05, 0.35), {"jitter": 0.0})
	_add(
		"hero_hurt",
		-4.0,
		[
			_tone("saw", 260, 120, 0.2, 0.5, {"lp": [1500, 400]}),
			_dust(1800, 200, 0.16, 1.0),
			_tone("sine", 150, 55, 0.18, 1.2)
		],
		{"takes": 2, "gap": 0.1}
	)
	_add(
		"hero_die",
		-3.0,
		[
			_tone("tri", 392, 98, 1.3, 0.8, {"vib": [5.0, 0.03], "p": 1.5, "bend": 1.4}),
			_tone("sine", 196, 49, 1.4, 0.8, {"p": 1.5}),
			_dust(900, 90, 0.5, 0.8)
		],
		{"room": 0.8, "jitter": 0.0, "gap": 1.0}
	)
	_add(
		"heartbeat",
		-11.0,
		[_tone("sine", 78, 44, 0.16, 1.0), _tone("sine", 70, 40, 0.18, 0.7, {"at": 0.2})],
		{"jitter": 0.0}
	)
	_add(
		"potion",
		-9.0,
		[
			_tone("sine", 280, 620, 0.09, 0.8, {"bend": 1}),
			_tone("sine", 320, 700, 0.09, 0.8, {"at": 0.11, "bend": 1}),
			_tone("sine", 360, 820, 0.1, 0.8, {"at": 0.22, "bend": 1}),
			_tone("sine", D6, D6, 0.4, 0.4, {"at": 0.32})
		]
	)
	_add(
		"cut_bullet",
		-14.0,
		_ping(2100, 0.0, 0.12) + [_air(4200, 2500, 0.06, 0.7)],
		{"jitter": 0.12, "gap": 0.05}
	)
	_add(
		"echo",
		-7.0,
		_ping(E5, 0.0, 0.6) + _ping(A5, 0.05, 0.6) + [_air(600, 3200, 0.5, 0.7, {"a": 0.1})],
		{"room": 0.7}
	)


# --- Attacks -------------------------------------------------------------


func _classes() -> void:
	_add(
		"attack_warrior",
		-9.0,
		[_air(900, 2300, 0.17, 1.0, {"a": 0.05, "q": 1.5, "p": 2}), _dust(500, 160, 0.14, 0.5)],
		{"takes": 3}
	)
	_add(
		"charged_warrior",
		-5.0,
		[
			_air(400, 1900, 0.24, 1.0, {"a": 0.08, "q": 1.6, "p": 1.5}),
			_air(500, 1500, 0.28, 0.9, {"at": 0.18, "a": 0.08, "q": 1.6, "p": 1.8}),
			_tone("sine", 120, 60, 0.35, 0.6)
		]
	)
	_add(
		"attack_rogue",
		-11.0,
		[_air(2200, 4600, 0.1, 1.0, {"a": 0.025, "q": 2.0, "p": 2})],
		{"takes": 3, "jitter": 0.09}
	)
	_add(
		"charged_rogue",
		-7.0,
		[
			_air(3800, 500, 0.3, 1.0, {"a": 0.03, "q": 1.6, "p": 1.8}),
			_air(2500, 5200, 0.1, 0.8, {"at": 0.12, "a": 0.02}),
			_tone("sine", 420, 120, 0.25, 0.4)
		]
	)
	_add(
		"charged_ranger",
		-6.0,
		[
			_tone("tri", 190, 95, 0.2, 1.0, {"p": 3}),
			_air(4200, 900, 0.35, 0.9, {"a": 0.01, "p": 2}),
			_dust(900, 200, 0.08, 0.8)
		]
	)
	_add(
		"attack_mage",
		-11.0,
		[_tone("sine", 980, 420, 0.16, 0.8, {"fm": [1.5, 0.5]}), _air(2600, 1000, 0.14, 0.6)],
		{"takes": 3}
	)
	_add(
		"charged_mage",
		-6.0,
		[
			_tone("sine", 520, 130, 0.4, 1.0, {"fm": [1.5, 0.8]}),
			_dust(2600, 260, 0.45, 0.9, {"p": 2}),
			_tone("sine", 160, 60, 0.3, 0.8)
		],
		{"room": 0.3}
	)
	_add(
		"attack_summoner",
		-11.0,
		[
			_tone("sine", 620, 880, 0.16, 0.8, {"vib": [18.0, 0.05], "p": 2}),
			_tone("sine", 930, 1320, 0.14, 0.35, {"p": 2}),
			_air(1500, 700, 0.12, 0.4)
		],
		{"takes": 3}
	)
	_add(
		"charged_summoner",
		-7.0,
		[
			_tone("sine", 220, 660, 0.55, 0.9, {"vib": [7.0, 0.04], "a": 0.12, "p": 1.5}),
			_tone("sine", 331, 990, 0.55, 0.5, {"vib": [6.0, 0.04], "a": 0.15, "p": 1.5}),
			_air(400, 2200, 0.5, 0.5, {"a": 0.15})
		],
		{"room": 0.6}
	)
	_add(
		"attack_druid",
		-10.0,
		[
			_tone("tri", 430, 250, 0.09, 1.0, {"p": 4}),
			_tone("sine", 860, 640, 0.05, 0.5),
			_air(3200, 1800, 0.1, 0.4, {"at": 0.02})
		],
		{"takes": 3, "jitter": 0.1}
	)
	_add(
		"charged_druid",
		-7.0,
		_pings([392.0, 494.0, 587.3, 784.0], 0.06, 0.45) + [_air(900, 3600, 0.5, 0.5, {"a": 0.2})],
		{"room": 0.5}
	)


# --- Skills --------------------------------------------------------------


func _warrior_and_rogue_skills() -> void:
	_add(
		"skill_shield_rush",
		-6.0,
		[
			_dust(300, 1500, 0.24, 1.0, {"a": 0.1, "p": 1.5}),
			_tone("sine", 95, 60, 0.25, 0.9),
			_tone("tri", 310, 290, 0.22, 0.5, {"at": 0.18, "fm": [2.41, 0.8]})
		]
	)
	_add(
		"skill_battle_cry",
		-4.0,
		[
			_tone("saw", 165, 220, 0.7, 0.8, {"lp": [900, 1700], "a": 0.05, "p": 1.4, "bend": 5}),
			_tone("saw", 247, 330, 0.7, 0.6, {"lp": [900, 1700], "a": 0.07, "p": 1.4, "bend": 5}),
			_tone("sine", 110, 110, 0.6, 0.6, {"p": 1.5})
		],
		{"room": 0.5}
	)
	_add(
		"skill_quake",
		-2.0,
		[
			_tone("sine", 95, 32, 0.8, 1.3, {"p": 2}),
			_dust(1100, 90, 0.8, 1.2, {"p": 2}),
			_dust(700, 200, 0.12, 0.8, {"at": 0.22}),
			_dust(600, 150, 0.14, 0.6, {"at": 0.38})
		],
		{"room": 0.5}
	)
	_add(
		"skill_shield_bash",
		-3.0,
		[
			_tone("tri", 420, 360, 0.35, 0.8, {"fm": [2.41, 1.1], "p": 4}),
			_dust(2200, 200, 0.12, 1.0),
			_tone("sine", 160, 60, 0.18, 1.2)
		]
	)
	_add(
		"skill_knife_fan",
		-8.0,
		[
			_air(3000, 5000, 0.08, 1.0, {"a": 0.02}),
			_air(2700, 4700, 0.08, 1.0, {"at": 0.05, "a": 0.02}),
			_air(3300, 5100, 0.08, 1.0, {"at": 0.1, "a": 0.02}),
			_tone("sine", 2900, 2700, 0.2, 0.25, {"at": 0.02, "fm": [1.7, 0.4]})
		]
	)
	_add(
		"skill_smoke_veil",
		-7.0,
		[_dust(3000, 300, 0.7, 1.0, {"a": 0.02, "p": 1.8}), _tone("sine", 210, 70, 0.2, 0.8)],
		{"room": 0.3}
	)
	_add(
		"skill_killer_instinct",
		-6.0,
		[
			_tone("sine", 62, 48, 0.22, 1.2),
			_tone("sine", 62, 48, 0.24, 1.0, {"at": 0.24}),
			_tone("saw", 220, 233, 0.6, 0.3, {"lp": [500, 1800], "a": 0.25, "p": 1.5}),
			_air(4000, 6000, 0.4, 0.3, {"at": 0.2, "a": 0.15})
		]
	)
	_add(
		"skill_throat_jab",
		-5.0,
		[
			_air(1800, 4200, 0.07, 0.8, {"a": 0.02}),
			_dust(1600, 220, 0.1, 1.2, {"at": 0.05}),
			_tone("square", 520, 180, 0.12, 0.35, {"at": 0.05, "lp": [1500, 500]})
		]
	)


func _ranger_and_druid_skills() -> void:
	_add(
		"skill_piercing_shot",
		-6.0,
		[
			_tone("tri", 210, 90, 0.18, 1.0, {"p": 3}),
			_air(1400, 5200, 0.4, 0.9, {"a": 0.02, "q": 4, "p": 2}),
			_tone("sine", 1500, 2300, 0.3, 0.25, {"p": 2})
		]
	)
	_add(
		"skill_vault",
		-8.0,
		[_air(400, 2200, 0.26, 1.0, {"a": 0.08, "q": 1.2}), _dust(700, 200, 0.07)]
	)
	var arrows: Array[Dictionary] = []
	for i: int in 7:
		arrows.append(_air(4200 - i * 180, 1300, 0.16, 0.8, {"at": i * 0.065, "a": 0.01}))
		arrows.append(_tone("tri", 230 + (i % 3) * 25, 140, 0.08, 0.7, {"at": i * 0.065}))
	_add("skill_arrow_storm", -6.0, arrows)
	_add(
		"skill_hounds_leap",
		-4.0,
		[
			_tone("saw", 190, 330, 0.12, 0.8, {"fm": [0.5, 0.7], "lp": [1300, 2000], "bend": 1}),
			_tone("saw", 330, 150, 0.16, 1.0, {"at": 0.1, "fm": [0.5, 0.7], "lp": [2200, 700]}),
			_dust(1500, 400, 0.2, 0.4)
		]
	)
	var thorns: Array[Dictionary] = [_dust(900, 250, 0.4, 0.8, {"a": 0.05})]
	for i: int in 6:
		thorns.append(
			_tone("tri", 300 + i * 70, 180 + i * 40, 0.06, 0.8, {"at": i * 0.045, "p": 5})
		)
	_add("skill_bramble_ring", -6.0, thorns)
	_add(
		"skill_barkskin",
		-5.0,
		[
			_tone("tri", 140, 95, 0.12, 1.0, {"p": 4}),
			_tone("tri", 120, 80, 0.14, 1.0, {"at": 0.11, "p": 4}),
			_tone("tri", 100, 65, 0.3, 1.2, {"at": 0.24, "p": 3}),
			_dust(1400, 300, 0.5, 0.5, {"trem": [32.0, 0.9], "p": 1.5})
		]
	)
	_add(
		"skill_rejuvenate",
		-7.0,
		(
			_pings([587.3, 740.0, 880.0, 1174.7, 1480.0], 0.075, 0.6)
			+ [_air(1200, 4200, 0.8, 0.35, {"a": 0.3})]
		),
		{"room": 0.6, "jitter": 0.0}
	)
	_add(
		"skill_rootbind",
		-4.0,
		[
			_dust(500, 1600, 0.3, 1.0, {"a": 0.1, "trem": [27.0, 0.8]}),
			_tone("tri", 90, 210, 0.25, 0.9, {"bend": 1, "trem": [27.0, 0.6]}),
			_tone("tri", 170, 70, 0.2, 1.2, {"at": 0.24})
		]
	)
	_add(
		"treant_rise",
		-4.0,
		[
			_dust(260, 1200, 0.9, 1.0, {"a": 0.4, "trem": [19.0, 0.8], "p": 1.5}),
			_tone(
				"saw", 55, 92, 0.9, 0.7, {"lp": [300, 700], "a": 0.3, "trem": [23.0, 0.7], "p": 1.5}
			),
			_tone("sine", 110, 45, 0.4, 1.2, {"at": 0.75})
		],
		{"room": 0.3}
	)


func _mage_and_summoner_skills() -> void:
	_add(
		"skill_ember_bolt",
		-6.0,
		[
			_dust(700, 3200, 0.12, 0.8, {"a": 0.05}),
			_dust(3000, 250, 0.5, 1.0, {"at": 0.08, "p": 2}),
			_tone("sine", 240, 80, 0.3, 0.9, {"at": 0.08})
		]
	)
	_add(
		"skill_blink",
		-8.0,
		[
			_tone("sine", 300, 1900, 0.13, 0.8, {"bend": 1}),
			_tone("sine", 2100, 700, 0.22, 0.7, {"at": 0.14}),
			_air(1000, 5000, 0.14, 0.6, {"a": 0.05})
		],
		{"room": 0.4}
	)
	var storm: Array[Dictionary] = [_tone("sine", 110, 55, 0.9, 0.8, {"p": 1.5})]
	for i: int in 8:
		storm.append(
			_tone("sine", 1250 - i * 90, 380, 0.17, 0.6, {"at": i * 0.085, "fm": [1.5, 0.7]})
		)
	_add("skill_arcane_storm", -5.0, storm, {"room": 0.6})
	_add(
		"skill_spellbreak",
		-5.0,
		[
			_tone("sine", 1500, 350, 0.18, 0.8, {"fm": [2.3, 1.0]}),
			_air(5200, 1500, 0.2, 0.9),
			_tone("square", 700, 160, 0.14, 0.4, {"lp": [2500, 600]})
		],
		{"room": 0.3}
	)
	_add(
		"skill_spirit_lash",
		-6.0,
		[
			_air(700, 4200, 0.14, 1.0, {"a": 0.08, "q": 3}),
			_tone("sine", 900, 260, 0.3, 0.8, {"at": 0.1, "vib": [14.0, 0.08]}),
			_dust(2600, 400, 0.08, 0.8, {"at": 0.1})
		],
		{"room": 0.4}
	)
	_add(
		"skill_soul_ward",
		-7.0,
		[
			_tone("sine", 294, 294, 0.9, 0.8, {"a": 0.12, "p": 1.6, "vib": [5.0, 0.01]}),
			_tone("sine", 440, 440, 0.9, 0.6, {"a": 0.18, "p": 1.6, "vib": [4.5, 0.01]}),
			_tone("sine", 880, 880, 0.8, 0.25, {"a": 0.25, "p": 2}),
			_air(600, 1800, 0.7, 0.35, {"a": 0.25})
		],
		{"room": 0.7}
	)
	var pack: Array[Dictionary] = []
	for i: int in 3:
		pack.append(
			_tone(
				"sine",
				260 + i * 80,
				720 + i * 200,
				0.4,
				0.7,
				{"at": i * 0.13, "a": 0.08, "vib": [8.0, 0.05], "p": 1.6}
			)
		)
	_add("skill_call_the_pack", -6.0, pack, {"room": 0.7})
	_add(
		"skill_spirit_snare",
		-6.0,
		[
			_tone("sine", 500, 1300, 0.3, 0.9, {"vib": [16.0, 0.1], "p": 1.4, "bend": 1}),
			_air(900, 3000, 0.3, 0.6, {"a": 0.1, "q": 3})
		],
		{"room": 0.5}
	)


# --- Hits and enemies ----------------------------------------------------


func _hits() -> void:
	var more: Dictionary = {"takes": 3, "jitter": 0.08, "gap": 0.04}
	_add(
		"hit_flesh",
		-8.0,
		[_dust(1500, 220, 0.11, 1.0, {"p": 4}), _tone("sine", 190, 75, 0.1, 1.0)],
		more
	)
	_add(
		"hit_stone",
		-8.0,
		[
			_dust(3200, 700, 0.07, 1.0, {"p": 4}),
			_tone("tri", 880, 700, 0.07, 0.5, {"fm": [1.83, 0.8], "p": 4}),
			_tone("sine", 150, 80, 0.08, 0.8)
		],
		more
	)
	_add(
		"hit_wood",
		-8.0,
		[_tone("tri", 360, 210, 0.09, 1.0, {"p": 4}), _dust(1800, 500, 0.06, 0.8)],
		more
	)
	_add(
		"hit_spirit",
		-9.0,
		[_tone("sine", 620, 260, 0.16, 0.9, {"vib": [22.0, 0.12]}), _air(1700, 600, 0.13, 0.7)],
		more
	)
	_add("hit_crit", -9.0, _ping(1760, 0.0, 0.22) + [_dust(4200, 900, 0.09, 1.0)], {"gap": 0.06})


func _enemies() -> void:
	var alert: Dictionary = {"takes": 2, "jitter": 0.1, "gap": 0.18}
	var die: Dictionary = {"takes": 2, "jitter": 0.08, "gap": 0.06}
	var growl: Dictionary = {"fm": [0.5, 0.8], "lp": [900, 600], "a": 0.03, "p": 1.8}
	_add("alert_beast", -12.0, [_tone("saw", 150, 105, 0.3, 1.0, growl)], alert)
	_add(
		"die_beast",
		-8.0,
		[
			_tone("saw", 320, 90, 0.35, 0.9, {"fm": [0.5, 0.6], "lp": [1800, 400], "p": 1.8}),
			_dust(900, 150, 0.2, 0.7, {"at": 0.12})
		],
		die
	)
	_add(
		"alert_critter",
		-15.0,
		[_air(3000, 4200, 0.22, 1.0, {"trem": [38.0, 1.0], "q": 4, "p": 1.4})],
		alert
	)
	_add(
		"die_critter",
		-10.0,
		[
			_air(4200, 1200, 0.28, 1.0, {"trem": [44.0, 0.9], "q": 3, "p": 1.6}),
			_dust(1700, 300, 0.09, 1.0)
		],
		die
	)
	_add(
		"alert_bat",
		-17.0,
		[
			_tone("sine", 2600, 3400, 0.06, 1.0, {"bend": 1}),
			_tone("sine", 2900, 3600, 0.06, 0.8, {"at": 0.08, "bend": 1})
		],
		alert
	)
	_add(
		"die_bat",
		-13.0,
		[
			_tone("sine", 3300, 1100, 0.22, 0.8, {"vib": [30.0, 0.06], "p": 1.8}),
			_dust(1300, 300, 0.1, 0.7, {"at": 0.05})
		],
		die
	)
	_add(
		"alert_plant",
		-14.0,
		[_dust(1600, 600, 0.25, 1.0, {"trem": [24.0, 0.9], "a": 0.04, "p": 1.6})],
		alert
	)
	_add(
		"die_plant",
		-9.0,
		[
			_tone("tri", 260, 90, 0.16, 1.0, {"p": 3}),
			_dust(2600, 400, 0.4, 0.8, {"trem": [29.0, 0.8], "p": 1.8})
		],
		die
	)
	_add(
		"alert_spirit",
		-15.0,
		[
			_tone("sine", 340, 460, 0.4, 0.8, {"vib": [6.0, 0.06], "a": 0.12, "p": 1.5}),
			_air(700, 1200, 0.4, 0.5, {"a": 0.12})
		],
		alert
	)
	_add(
		"die_spirit",
		-9.0,
		[
			_tone("sine", 700, 170, 0.6, 0.8, {"vib": [7.0, 0.08], "p": 1.6}),
			_air(2200, 300, 0.6, 0.8, {"p": 1.6})
		],
		die.merged({"room": 0.6})
	)
	var voice: Dictionary = {"bp": [650, 480], "q": 2.5, "a": 0.03, "p": 1.8}
	_add("alert_folk", -11.0, [_tone("saw", 135, 118, 0.24, 1.0, voice)], alert)
	_add(
		"die_folk",
		-7.0,
		[
			_tone("saw", 165, 80, 0.4, 1.0, {"bp": [800, 380], "q": 2.5, "p": 1.6}),
			_dust(1100, 180, 0.18, 0.7, {"at": 0.2}),
			_tone("tri", 640, 600, 0.12, 0.2, {"at": 0.24, "fm": [2.41, 1.0]})
		],
		die
	)
	_add(
		"alert_stone",
		-11.0,
		[_dust(420, 260, 0.45, 1.0, {"trem": [17.0, 0.8], "a": 0.05, "p": 1.4})],
		alert
	)
	_add(
		"die_stone",
		-5.0,
		[
			_dust(2200, 160, 0.6, 1.0, {"p": 2}),
			_dust(1500, 400, 0.08, 0.9, {"at": 0.14}),
			_dust(1200, 300, 0.1, 0.8, {"at": 0.27}),
			_tone("sine", 100, 45, 0.4, 1.0)
		],
		die
	)
	_add(
		"alert_fire",
		-13.0,
		[_dust(600, 2400, 0.24, 1.0, {"a": 0.1, "trem": [31.0, 0.5], "p": 1.5})],
		alert
	)
	_add(
		"die_fire",
		-8.0,
		[_dust(3600, 300, 0.5, 1.0, {"p": 1.8}), _tone("sine", 300, 70, 0.25, 0.8)],
		die
	)
	_add(
		"enemy_strike",
		-13.0,
		[_air(600, 1500, 0.14, 1.0, {"a": 0.04, "q": 1.4})],
		{"takes": 2, "gap": 0.06}
	)
	# A throw, and a spell let go.
	_add(
		"enemy_shot",
		-14.0,
		[_air(1200, 2800, 0.12, 0.9, {"a": 0.02}), _dust(900, 300, 0.05, 0.5)],
		{"takes": 2, "gap": 0.07}
	)
	_add(
		"enemy_magic",
		-14.0,
		[
			_tone("square", 520, 230, 0.14, 0.5, {"lp": [1800, 600]}),
			_tone("sine", 780, 350, 0.18, 0.4, {"vib": [16.0, 0.05], "p": 2}),
			_air(1600, 800, 0.1, 0.4)
		],
		{"takes": 2, "gap": 0.07}
	)


func _bosses() -> void:
	# As long as the longest cast; the enemy cuts it off when the cast ends.
	_add(
		"cast_magic",
		-13.0,
		[
			_tone(
				"sine", 220, 620, 2.6, 0.7, {"a": 0.25, "hold": 2.5, "vib": [9.0, 0.03], "bend": 1}
			),
			_tone(
				"sine", 331, 935, 2.6, 0.4, {"a": 0.3, "hold": 2.5, "vib": [8.0, 0.03], "bend": 1}
			),
			_air(500, 2600, 2.6, 0.4, {"a": 0.4, "hold": 2.5, "q": 3})
		],
		{"jitter": 0.03}
	)
	_add(
		"cast_heavy",
		-11.0,
		[
			_tone("saw", 52, 98, 2.6, 0.9, {"a": 0.2, "hold": 2.5, "lp": [250, 900], "bend": 1}),
			_dust(160, 700, 2.6, 0.7, {"a": 0.3, "hold": 2.5, "trem": [13.0, 0.5]})
		],
		{"jitter": 0.03}
	)
	_add(
		"cast_done",
		-8.0,
		[
			_tone("sine", 760, 190, 0.4, 0.9, {"fm": [1.5, 0.6]}),
			_dust(2600, 300, 0.35, 0.8, {"p": 2})
		],
		{"room": 0.4}
	)
	_add("mend", -9.0, _pings([466.2, 622.3, 932.3], 0.08, 0.5), {"room": 0.5})
	_add(
		"cast_broken",
		-3.0,
		(
			_ping(1318, 0.02, 0.3)
			+ ([
				_air(5600, 1700, 0.3, 1.0, {"p": 2}),
				_tone("sine", 900, 110, 0.3, 0.9, {"fm": [2.7, 0.8]}),
				_dust(2400, 200, 0.12, 1.0)
			])
		),
		{"room": 0.4, "jitter": 0.02}
	)
	_add(
		"boss_roar",
		0.0,
		[
			_tone(
				"saw", 92, 58, 1.3, 1.0, {"fm": [0.5, 0.9], "lp": [1500, 380], "a": 0.08, "p": 1.4}
			),
			_tone(
				"saw", 139, 84, 1.2, 0.6, {"fm": [0.51, 0.8], "lp": [1700, 400], "a": 0.1, "p": 1.4}
			),
			_dust(900, 160, 1.2, 0.7, {"a": 0.1, "trem": [21.0, 0.6], "p": 1.4})
		],
		{"room": 0.9, "gap": 0.5}
	)
	_add(
		"boss_slam",
		-1.0,
		[_tone("sine", 120, 34, 0.6, 1.4, {"p": 2}), _dust(2000, 110, 0.5, 1.1, {"p": 2.5})],
		{"room": 0.5}
	)
	_add(
		"boss_charge",
		-4.0,
		[
			_dust(240, 1400, 0.5, 1.0, {"a": 0.12, "p": 1.5}),
			_tone("saw", 80, 130, 0.45, 0.6, {"fm": [0.5, 0.6], "lp": [500, 1100], "p": 1.5})
		]
	)
	_add(
		"boss_blink",
		-6.0,
		[_tone("sine", 900, 90, 0.35, 0.9, {"vib": [12.0, 0.1]}), _air(3200, 300, 0.4, 0.8)],
		{"room": 0.7}
	)
	_add(
		"boss_down",
		0.0,
		[
			_tone("saw", 130, 34, 1.8, 0.9, {"fm": [0.5, 0.8], "lp": [1300, 160], "p": 1.3}),
			_dust(1800, 90, 1.6, 1.0, {"p": 1.6}),
			_tone("sine", 80, 30, 1.2, 1.2, {"at": 0.35, "p": 1.8})
		],
		{"room": 0.9, "gap": 0.5, "jitter": 0.0}
	)
	_add(
		"hazard",
		-7.0,
		[_tone("sine", 170, 50, 0.28, 1.1), _dust(1900, 200, 0.3, 1.0, {"p": 2.5})],
		{"takes": 2, "gap": 0.05}
	)
	_add(
		"hatch",
		-8.0,
		[
			_dust(2600, 500, 0.12, 1.0),
			_air(900, 2300, 0.25, 0.8, {"at": 0.08, "trem": [26.0, 0.8]}),
			_tone("sine", 160, 90, 0.12, 0.8)
		]
	)


# --- Loot and the world --------------------------------------------------


func _loot() -> void:
	_add(
		"coins",
		-13.0,
		_ping(2350, 0.0, 0.14) + _ping(3140, 0.045, 0.18) + _ping(2640, 0.1, 0.16),
		{"takes": 2, "gap": 0.05}
	)
	_add("pickup", -12.0, [_tone("tri", 520, 780, 0.1, 1.0, {"bend": 1, "p": 2})], {"gap": 0.05})
	_add("drop_rare", -8.0, _pings([D6, FS6], 0.09, 0.6), {"room": 0.5, "jitter": 0.0})
	_add("drop_epic", -6.0, _pings([D6, FS6, A6], 0.09, 0.8), {"room": 0.6, "jitter": 0.0})
	_add(
		"drop_legendary",
		-3.0,
		(
			_pings([A5, D6, FS6, A6, 2349.3], 0.1, 1.3)
			+ ([
				_tone("sine", 146.8, 146.8, 1.6, 0.7, {"a": 0.05, "p": 1.8}),
				_tone("saw", 293.7, 293.7, 1.5, 0.22, {"lp": [500, 1600], "a": 0.2, "p": 1.8})
			])
		),
		{"room": 0.8, "jitter": 0.0}
	)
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
		"gather_ore",
		-8.0,
		[
			_tone("tri", 1150, 1080, 0.22, 0.7, {"fm": [2.41, 0.9], "p": 4}),
			_dust(2600, 500, 0.07, 1.0),
			_dust(1500, 400, 0.16, 0.7, {"at": 0.1})
		],
		{"takes": 2}
	)


func _world() -> void:
	_add(
		"travel",
		-7.0,
		[
			_tone("sine", 180, 540, 0.8, 0.8, {"a": 0.2, "p": 1.5, "vib": [6.0, 0.02]}),
			_air(300, 2600, 0.8, 0.7, {"a": 0.3})
		],
		{"room": 0.8, "jitter": 0.0}
	)
	_add(
		"door",
		-11.0,
		[
			_tone("saw", 95, 150, 0.35, 0.6, {"lp": [700, 1100], "trem": [34.0, 0.9], "p": 1.5}),
			_dust(700, 160, 0.12, 1.0, {"at": 0.32})
		],
		{"gap": 0.5}
	)
	_add(
		"gate_shut",
		-3.0,
		[
			_tone("tri", 190, 180, 0.5, 0.7, {"fm": [2.41, 1.2], "p": 3}),
			_dust(1700, 130, 0.35, 1.1),
			_tone("sine", 90, 42, 0.4, 1.2)
		],
		{"room": 0.6, "jitter": 0.02}
	)
	_add(
		"gate_open",
		-6.0,
		[
			_dust(300, 700, 0.8, 1.0, {"trem": [15.0, 0.8], "a": 0.05, "p": 1.3}),
			_tone("tri", 210, 280, 0.6, 0.3, {"fm": [2.41, 1.0], "trem": [15.0, 0.8]})
		],
		{"room": 0.6, "jitter": 0.02}
	)
	_add(
		"locked",
		-10.0,
		[
			_tone("tri", 240, 230, 0.1, 0.8, {"fm": [2.41, 1.0], "p": 4}),
			_tone("tri", 220, 210, 0.12, 0.8, {"at": 0.12, "fm": [2.41, 1.0], "p": 4})
		]
	)
	_add("rest", -8.0, _pings([FS5, E5, D5, A4], 0.22, 1.0), {"room": 0.8, "jitter": 0.0})


# --- Jingles -------------------------------------------------------------


func _jingles() -> void:
	var clean: Dictionary = {"room": 0.6, "jitter": 0.0, "gap": 0.3}
	_add("level_up", -3.0, _fanfare([A4, D5, E5, FS5, A5], 0.1, 0.9), clean)
	_add("skill_up", -9.0, _pings([D5, A5], 0.09, 0.5), clean)
	_add("skill_unlocked", -7.0, _pings([D5, FS5, A5, D6], 0.07, 0.7), clean)
	_add("quest_new", -7.0, _fanfare([A4, D5, E5], 0.12, 0.6), clean)
	_add("quest_done", -4.0, _fanfare([D5, D5, FS5, A5], 0.13, 0.9), clean)
	_add("boss_won", -2.0, _fanfare([A4, D5, E5, FS5, FS5, A5, D6], 0.15, 1.4), clean)
	_add("discover", -8.0, _pings([A4, D5, E5, A5], 0.13, 0.8), clean)
	_add(
		"waystone",
		-6.0,
		(
			_pings([D5, A5, D6, FS6], 0.12, 1.0)
			+ [_tone("sine", 293.7, 293.7, 1.4, 0.5, {"a": 0.3, "p": 1.6})]
		),
		clean
	)


## A tune on soft brass: every note short, the last one long and in harmony.
func _fanfare(notes: Array[float], every: float, last: float) -> Array[Dictionary]:
	var layers: Array[Dictionary] = []
	for i: int in notes.size():
		var ends: bool = i == notes.size() - 1
		var seconds: float = last if ends else every * 1.4
		var how: Dictionary = {"at": i * every, "a": 0.012, "p": 1.6, "lp": [3200, 1300]}
		layers.append(_tone("saw", notes[i], notes[i], seconds, 0.6, how))
		layers.append(_tone("sine", notes[i], notes[i], seconds, 0.6, how))
		if ends:
			for part: float in [0.5, 0.6667]:
				layers.append(_tone("saw", notes[i] * part, notes[i] * part, seconds, 0.35, how))
	return layers


# --- Menus ---------------------------------------------------------------


func _menus() -> void:
	var ui: Dictionary = {"ui": true, "jitter": 0.03}
	_add("ui_move", -23.0, [_tone("tri", 660, 640, 0.035, 1.0, {"p": 3})], ui.merged({"gap": 0.04}))
	_add(
		"ui_press",
		-15.0,
		[_tone("tri", 440, 660, 0.06, 1.0, {"bend": 1}), _dust(1800, 500, 0.03, 0.5)],
		ui
	)
	_add(
		"denied",
		-13.0,
		[
			_tone("tri", 208, 196, 0.08, 1.0, {"p": 2}),
			_tone("tri", 165, 156, 0.13, 1.0, {"at": 0.09, "p": 2})
		],
		ui.merged({"gap": 0.15})
	)
	_add(
		"book_open",
		-11.0,
		[_dust(700, 220, 0.1, 1.0), _air(1500, 3600, 0.2, 0.8, {"at": 0.05, "a": 0.08, "q": 1})],
		ui
	)
	_add(
		"book_close",
		-11.0,
		[_air(3000, 1400, 0.12, 0.6, {"a": 0.04, "q": 1}), _dust(900, 160, 0.12, 1.2, {"at": 0.1})],
		ui
	)
	_add(
		"page_turn",
		-13.0,
		[_air(2200, 4200, 0.2, 1.0, {"a": 0.09, "q": 1.0, "trem": [23.0, 0.3], "p": 1.6})],
		ui.merged({"takes": 3})
	)
	_add("talk", -17.0, [_tone("tri", 392, 440, 0.05, 1.0, {"p": 2})], ui.merged({"jitter": 0.12}))
	_add("trade", -11.0, _ping(2350, 0.0, 0.14) + _ping(3140, 0.05, 0.2), ui)
	_add(
		"equip",
		-11.0,
		[
			_dust(1300, 300, 0.09, 1.0),
			_tone("tri", 820, 790, 0.14, 0.5, {"at": 0.04, "fm": [2.41, 0.8], "p": 4})
		],
		ui
	)
	_add("unequip", -13.0, [_dust(900, 300, 0.12, 1.0), _tone("tri", 300, 220, 0.07, 0.5)], ui)
	_add(
		"sort",
		-13.0,
		[
			_dust(1800, 700, 0.05, 1.0),
			_dust(2000, 700, 0.05, 1.0, {"at": 0.07}),
			_dust(2200, 700, 0.06, 1.0, {"at": 0.14})
		],
		ui
	)
	_add("talent", -8.0, _pings([E5, A5, 1318.5], 0.05, 0.5), ui.merged({"room": 0.5}))
	_add("talent_back", -11.0, _pings([A5, E5], 0.06, 0.35), ui)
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
	_add("craft_brew", -9.0, bubbles, ui)
