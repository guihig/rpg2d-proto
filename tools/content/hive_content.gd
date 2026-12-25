extends "res://tools/content/dungeon_content.gd"
## The Honeyed Door's own content for tools/build_content.gd: combguards, nectar sots,
## candlewives, grublings and the brood comb they hatch from, its three bosses with
## their attack patterns, Waxwick's shop and Chandler Odile's quests. Items:
## hive_items.gd; the map: hive_layout.gd.
##
## Balance: for levels 9-10 in rare gear of tier 1, one step past the Drowned Belfry.
## A lieutenant is meant to take about a minute, the Humming Queen about a minute and
## a half.

const LEVELS: Dictionary[StringName, int] = {
	&"combguard": 9,
	&"nectar_sot": 9,
	&"candlewife": 9,
	&"grubling": 9,
	&"brood_comb": 9,
	&"waxwright": 9,
	&"sugarpaw": 9,
	&"humming_queen": 10,
}
const SHOP: Array[StringName] = [&"greater_potion", &"superior_potion", &"mana_potion"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"combguard":
	[
		"Combguard",
		20,
		{&"attack": 8, &"defense": 5, &"move_speed": 50.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 230.0,
			"attack_range": 66.0,
			"attack_cooldown": 1.4
		},
		[4, 10, 0.4],
		[14, {&"iron_ore": 1}],
	],
	&"nectar_sot":
	[
		"Nectar Sot",
		20,
		{&"attack": 3, &"defense": 2, &"move_speed": 44.0},
		{
			"aggro_range": 150.0,
			"leash_range": 240.0,
			"attack_range": 138.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 96.0
		},
		[4, 10, 0.4],
		[14, {&"nectarcup": 1}],
	],
	&"candlewife":
	[
		"Candlewife",
		21,
		{&"attack": 3, &"defense": 2, &"move_speed": 34.0},
		{
			"aggro_range": 145.0,
			"leash_range": 240.0,
			"attack_range": 136.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 96.0
		},
		[5, 12, 0.5],
		[12, {&"spirit_shard": 1, &"shade_essence": 2}],
	],
	&"grubling":
	[
		"Grubling",
		13,
		{&"attack": 7, &"defense": 3, &"move_speed": 60.0},
		{"aggro_range": 120.0, "leash_range": 230.0, "attack_range": 64.0, "attack_cooldown": 1.4},
		[2, 6, 0.25],
		[18, {}],
	],
	&"brood_comb":
	[
		"Brood Comb",
		22,
		{&"defense": 4},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"nectarcup": 2}],
	],
}
const WAX_TINT: Color = Color(1.0, 0.88, 0.66)
const HONEY_TINT: Color = Color(1.0, 0.76, 0.3)
## Atlas region of the honey that falls from the Queen's ceiling.
const DROP_ART: Rect2 = Rect2(64, 3712, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"hive_1_brood":
	[
		"Spare the Candles",
		[],
		[
			[KILL, &"brood_comb", 3, "Brood combs broken"],
			[KILL, &"grubling", 8, "Grublings stopped"]
		],
		[
			"Bees I can work with. Bees are neighbors. It's the grubs.",
			"They eat wax. Do you know how many candles that is? I do. I count them in the dark.",
			"The brood combs are east, with one or two in the press room. Break those first.",
		],
		["The combs first, or they hatch faster than you can swing."],
		["Not a tooth mark all night! Here. I'd have given you candles, but you look sensible."],
		80,
		460,
		ItemData.Rarity.RARE,
	],
	&"hive_2_household":
	[
		"The Household",
		[&"hive_1_brood"],
		[
			[KILL, &"waxwright", 1, "The Waxwright (north-west)"],
			[KILL, &"sugarpaw", 1, "Sugarpaw (north-east)"],
		],
		[
			"There's a staff up there still. The palace never let them go.",
			"The candle maker fell in his own vat, and got up, and went on dipping. Guests, now.",
			"And something big got into the cellars for the honey. A hundred years ago. It's happy.",
		],
		["The candle man is north-west, the bear north-east. Either one opens her gate."],
		["Both? Well. I feel bad about the bear. I'll light him a good one."],
		120,
		660,
		ItemData.Rarity.EPIC,
	],
	&"hive_3_queen":
	[
		"An Audience",
		[&"hive_2_household"],
		[[KILL, &"humming_queen", 1, "The Humming Queen unseated"]],
		[
			"Our wax is hers. We used to say so as a joke.",
			"Last week a bee came down with a letter. Sealed, polite. She'd like us to move in.",
			"Up past the Long Table, through the comb. Tell her we have plans.",
		],
		["Past the Long Table. When she hums, stop her, or be somewhere else."],
		[
			"Listen to that. No hum! I've had that note in my teeth since I was a girl.",
			"There'll be another queen by spring. There always is. Perhaps a smaller one.",
		],
		180,
		960,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Chandler Odile")


func build_enemies() -> void:
	_pattern(
		"sot_spit", {"count": 3, "spread_degrees": 24.0, "speed": 118.0, "damage": 6, "windup": 0.5}
	)
	_pattern(
		"wife_flames",
		{"count": 1, "waves": 4, "wave_delay": 0.16, "speed": 112.0, "damage": 6, "windup": 0.5}
	)
	_pattern(
		"wife_halo",
		{
			"count": 8,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 22.0,
			"speed": 70.0,
			"damage": 6
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 1)


func build_bosses() -> void:
	_waxwright()
	_bear()
	_queen()


## Like the Belfry's bosses, a level up.
func _hive_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _boss(id, title, hp, defense, speed)
	boss.stats.attack = 4
	boss.xp = 300
	boss.gold_min = 45
	boss.gold_max = 80
	return boss


## Pours wax on the floor and walks you into it: slow, and never in a hurry.
func _waxwright() -> void:
	var boss: BossData = _hive_boss(&"waxwright", "The Waxwright", 7200, 4, 20.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "slam"]),
		PackedStringArray(["hazard", "ring", "fan", "slam", "hazard"]),
		PackedStringArray(["hazard", "spiral", "slam", "hazard", "ring", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"wright_tapers",
		{"count": 5, "spread_degrees": 48.0, "waves": 2, "speed": 100.0, "damage": 4}
	)
	boss.ring_pattern = _pattern(
		"wright_candelabra",
		{
			"count": 14,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 13.0,
			"speed": 64.0,
			"damage": 4
		}
	)
	boss.spiral_pattern = _pattern(
		"wright_gutter",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 13,
			"wave_delay": 0.13,
			"rotation_per_wave_degrees": 14.0,
			"speed": 68.0,
			"damage": 4
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 12
	boss.slam_windup = 0.85
	boss.hazard_count = 4
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 3.6
	boss.hazard_slow = 0.4
	boss.hazard_damage = 5
	boss.hazard_spread = 70.0
	boss.hazard_tint = WAX_TINT
	_finish(boss)


## Big, sweet-natured and coming through that wall. Turns badly when it runs.
func _bear() -> void:
	var boss: BossData = _hive_boss(&"sugarpaw", "Sugarpaw", 7400, 5, 42.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["slam", "charge", "fan"]),
		PackedStringArray(["charge", "slam", "charge", "fan", "ring"]),
		PackedStringArray(["charge", "charge", "slam", "ring", "charge", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.85]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"bear_shake", {"count": 7, "spread_degrees": 80.0, "waves": 2, "speed": 96.0, "damage": 5}
	)
	boss.ring_pattern = _pattern(
		"bear_roar", {"count": 14, "spread_degrees": 360.0, "waves": 2, "speed": 74.0, "damage": 5}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 12
	boss.slam_windup = 0.8
	boss.charge_speed = 270.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.55
	boss.charge_damage = 10
	_finish(boss)


## Grubs, honey from the ceiling, and a note you would do well to interrupt.
func _queen() -> void:
	var boss: BossData = _hive_boss(&"humming_queen", "The Humming Queen", 10500, 4, 34.0)
	boss.xp = 520
	boss.gold_min = 85
	boss.gold_max = 145
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "slam", "ring"]),
		PackedStringArray(["summon", "spiral", "fan", "hazard", "slam"]),
		PackedStringArray(["spiral", "hazard", "charge", "summon", "ring", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"queen_heralds",
		{"count": 7, "spread_degrees": 66.0, "waves": 2, "speed": 112.0, "damage": 5}
	)
	boss.ring_pattern = _pattern(
		"queen_court",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 11.0,
			"speed": 64.0,
			"damage": 5
		}
	)
	boss.spiral_pattern = _pattern(
		"queen_hum",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.13,
			"rotation_per_wave_degrees": 10.0,
			"speed": 68.0,
			"damage": 5
		}
	)
	boss.slam_radius = 42.0
	boss.slam_damage = 13
	boss.slam_windup = 0.8
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 11
	boss.summon_scene = "res://src/entities/enemies/grubling.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.35
	boss.hazard_damage = 7
	boss.hazard_spread = 74.0
	boss.hazard_tint = HONEY_TINT
	boss.hazard_region = DROP_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"hive_trader",
		"Barnaby's Comfits",
		"Sugared, salted or restorative? Please don't touch the walls, they're stock.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 1)
