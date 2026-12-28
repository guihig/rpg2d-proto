extends "res://tools/content/dungeon_content.gd"
## The Firebox's own content for tools/build_content.gd: ash rakers, spark throwers, valve
## tenders, clinkerlings and the coal scuttles they tumble out of, its four bosses with their
## attack patterns, Old Bram Cinder's shop and Head Stoker Inga Flue's quests. Items:
## firebox_items.gd; the map: firebox_layout.gd.
##
## Balance: the Brass Reach's second dungeon, for levels 36-37 in tier 5 gear, a step past the
## Assembly.

const LEVELS: Dictionary[StringName, int] = {
	&"ash_raker": 36,
	&"spark_thrower": 36,
	&"valve_tender": 36,
	&"clinkerling": 36,
	&"coal_scuttle": 36,
	&"the_bellows": 36,
	&"sister_valve": 36,
	&"flue_wyrm": 36,
	&"the_mainspring": 37,
}
const SHOP: Array[StringName] = [&"steam_tonic", &"boiler_draught", &"wickwater"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"ash_raker":
	[
		"Ash Raker",
		112,
		{&"attack": 57, &"defense": 33, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[48, 86, 0.55],
		[12, {&"cogwork": 1, &"obdurite_ore": 1}],
	],
	&"spark_thrower":
	[
		"Spark Thrower",
		100,
		{&"attack": 22, &"defense": 16, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[48, 86, 0.65],
		[13, {&"kettleroot": 1, &"obdurite_ore": 1}],
	],
	&"valve_tender":
	[
		"Valve Tender",
		104,
		{&"attack": 21, &"defense": 15, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[50, 88, 0.6],
		[11, {&"mainspring": 1, &"kettleroot": 1}],
	],
	&"clinkerling":
	[
		"Clinkerling",
		68,
		{&"attack": 43, &"defense": 17, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[13, 30, 0.3],
		[18, {&"cogwork": 1}],
	],
	&"coal_scuttle":
	[
		"Coal Scuttle",
		96,
		{&"defense": 18},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"mainspring": 1, &"obdurite_ore": 2}],
	],
}
const ASH_TINT: Color = Color(1.0, 0.5, 0.28)
const STEAM_TINT: Color = Color(0.85, 0.92, 1.0)
## Atlas regions of the hot ash and the scalding steam that land on the floor.
const ASH_ART: Rect2 = Rect2(96, 8016, 32, 32)
const STEAM_ART: Rect2 = Rect2(64, 8016, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"firebox_1_scuttles":
	[
		"Bank the Fire",
		[],
		[
			[KILL, &"coal_scuttle", 4, "Coal scuttles turned over"],
			[KILL, &"clinkerling", 10, "Clinkerlings raked out"]
		],
		[
			"We came in to bank the fire. You bank it by taking the coal away. The coal disagrees.",
			"The scuttles fill themselves, and what climbs out of them is lit. Little clinkers, biting.",
			"Turn four scuttles over and rake out ten clinkerlings. Then we can breathe for an hour.",
		],
		[
			"The scuttles are all over the Firegrate, west, and the Steam Drum, east.",
		],
		[
			"Ten. Kettle counted them going out. She likes watching things go out.",
		],
		1900,
		6600,
		ItemData.Rarity.RARE,
	],
	&"firebox_2_three":
	[
		"Who Keeps the Fire",
		[&"firebox_1_scuttles"],
		[
			[KILL, &"the_bellows", 1, "The Bellows (north-west)"],
			[KILL, &"sister_valve", 1, "Sister Valve (north-east)"],
			[KILL, &"flue_wyrm", 1, "The Flue Wyrm (south-west)"]
		],
		[
			"Three of them keep it burning. The Bellows give it air. Sister Valve lets it scream.",
			"And the Wyrm goes up and down the flues, so the smoke always has somewhere to go.",
			"Two of them down and the damper drops open. Then you can get to the Heart.",
		],
		[
			"The Bellows Room is past the Tube Bank, the Valve Chamber past the Superheater.",
			"The Smokebox is down past the Firegrate, south-west.",
		],
		[
			"I heard the damper go. Like a door in a house where nobody's lived for forty years.",
		],
		2500,
		8800,
		ItemData.Rarity.EPIC,
	],
	&"firebox_3_spring":
	[
		"Unwound",
		[&"firebox_2_three"],
		[[KILL, &"the_mainspring", 1, "The Mainspring let down"]],
		[
			"In the Heart is the Mainspring. Every morning it winds the city: every clock, every lock.",
			"The fire's been winding it tighter. Forty years tighter. When it lets go, all at once,",
			"the Reach goes with it. Let it down gently, if you can. If you can't, let it down.",
		],
		[
			"Through the damper, down from the Flue Ways into the Heart.",
		],
		[
			"Hear that? It's ticking. Slow. Like it should. The city will wind itself tomorrow, gently.",
			"Here. A turn off the old spring. Wind it once and it'll keep you going.",
		],
		3400,
		11600,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Head Stoker Inga Flue")


func build_enemies() -> void:
	_pattern(
		"spark_toss",
		{
			"count": 3,
			"spread_degrees": 24.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 166.0,
			"damage": 17,
			"windup": 0.45
		}
	)
	_pattern(
		"tender_hiss",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 132.0,
			"damage": 17
		}
	)
	_pattern(
		"tender_blowoff",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 19
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 5)


func build_bosses() -> void:
	_bellows()
	_valve()
	_wyrm()
	_mainspring()


## Two hides of leather the size of sails, that fed the fire its air. Now they breathe for it.
func _bellows() -> void:
	var boss: BossData = _tier_5_boss(&"the_bellows", "The Bellows", 72000, 26, 26.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "hazard"]),
		PackedStringArray(["fan", "ring", "hazard", "slam", "spiral"]),
		PackedStringArray(["hazard", "spiral", "ring", "slam", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"bellows_gust",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 130.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"bellows_exhale",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 72.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"bellows_draught",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 17
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 43
	boss.slam_windup = 0.85
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 41
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = ASH_TINT
	boss.hazard_region = ASH_ART
	_finish(boss)


## The safety valve: an iron sister who lets the pressure out when it gets too much. It is too much.
func _valve() -> void:
	var boss: BossData = _tier_5_boss(&"sister_valve", "Sister Valve", 67000, 22, 42.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "spiral", "ring"]),
		PackedStringArray(["spiral", "fan", "hazard", "ring", "fan"]),
		PackedStringArray(["fan", "spiral", "hazard", "charge", "ring", "spiral"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"sister_scald",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 136.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"sister_blowoff",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 84.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"sister_whistle",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 84.0,
			"damage": 16
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 39
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 39
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 23
	boss.hazard_spread = 80.0
	boss.hazard_tint = STEAM_TINT
	boss.hazard_region = STEAM_ART
	_finish(boss)


## A serpent of stovepipe that lives in the smokebox and goes up and down the flues as it pleases.
func _wyrm() -> void:
	var boss: BossData = _tier_5_boss(&"flue_wyrm", "The Flue Wyrm", 67000, 20, 56.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["charge", "hazard", "summon", "charge", "slam"]),
		PackedStringArray(["charge", "hazard", "fan", "charge", "ring", "summon", "slam"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"wyrm_soot",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.2,
			"speed": 154.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"wyrm_coil",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 96.0,
			"damage": 17
		}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 38
	boss.slam_windup = 0.7
	boss.charge_speed = 300.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.summon_scene = "res://src/entities/enemies/clinkerling.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 23
	boss.hazard_spread = 70.0
	boss.hazard_tint = ASH_TINT
	boss.hazard_region = ASH_ART
	_finish(boss)


## The great spring that winds the city every morning. The fire has been winding it tighter,
## and tighter, and tighter.
func _mainspring() -> void:
	var boss: BossData = _tier_5_boss(&"the_mainspring", "The Mainspring", 76000, 26, 26.0)
	boss.stats.attack = 12
	boss.gold_min = 800
	boss.gold_max = 1150
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["summon", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25]
	boss.fan_pattern = _pattern(
		"spring_snap",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 116.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"spring_unwind",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 7.5,
			"speed": 70.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"spring_wind",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 13,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 78.0,
			"damage": 15
		}
	)
	boss.slam_radius = 60.0
	boss.slam_damage = 40
	boss.slam_windup = 0.9
	boss.charge_speed = 240.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.summon_scene = "res://src/entities/enemies/clinkerling.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = STEAM_TINT
	boss.hazard_region = STEAM_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"firebox_trader",
		"Cinder's Coal & Cordial",
		"Coal by the scuttle, tonics by the bottle. Everything here is warm; nothing is cool.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 5)
