extends "res://tools/content/dungeon_content.gd"
## The Eye of the Storm's own content for tools/build_content.gd: runaway weathervanes, hailmongers,
## forecasters, stray umbrellas and the heaps of lost things they get up out of, its four bosses
## with their attack patterns, Abel Stay's shop and Mother Ottla Stay's quests. Items:
## gyre_items.gd; the map: gyre_layout.gd.
##
## Balance: the raid at the level cap, 49-50: the Hundred Nights' enemies three levels up (x1.04 a
## level). Shots do the same damage as there: a boss's attack stat already grows.

const LEVELS: Dictionary[StringName, int] = {
	&"vane_rooster": 49,
	&"hailmonger": 49,
	&"forecaster": 49,
	&"stray_umbrella": 49,
	&"lost_heap": 49,
	&"number_nine": 49,
	&"the_thunderhead": 49,
	&"runaway_kite": 49,
	&"the_long_wind": 50,
}
const SHOP: Array[StringName] = [&"marrow_tonic", &"cloud_tonic", &"sunlit_draught"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"vane_rooster":
	[
		"Runaway Weathervane",
		147,
		{&"attack": 99, &"defense": 56, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[76, 138, 0.55],
		[12, {&"skystone": 1, &"zephyrite_ore": 1}],
	],
	&"hailmonger":
	[
		"Hailmonger",
		132,
		{&"attack": 38, &"defense": 28, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[76, 138, 0.65],
		[13, {&"gildpetal": 1, &"skystone": 1}],
	],
	&"forecaster":
	[
		"Forecaster",
		137,
		{&"attack": 37, &"defense": 26, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[80, 141, 0.6],
		[11, {&"windglass": 1, &"gildpetal": 1}],
	],
	&"stray_umbrella":
	[
		"Stray Umbrella",
		90,
		{&"attack": 75, &"defense": 29, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[21, 48, 0.3],
		[18, {&"windglass": 1}],
	],
	&"lost_heap":
	[
		"Heap of Lost Things",
		126,
		{&"defense": 32},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"windglass": 2, &"skystone": 1}],
	],
}
const WIND_TINT: Color = Color(0.85, 0.95, 1.0)
const STORM_TINT: Color = Color(0.7, 0.8, 1.0)
const DUST_TINT: Color = Color(1.0, 0.94, 0.82)
## Atlas regions of the little whirlwinds and the scorched, crackling floor.
const WHIRL_ART: Rect2 = Rect2(448, 3616, 32, 32)
const SCORCH_ART: Rect2 = Rect2(480, 3616, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"gyre_1_heaps":
	[
		"Lost and Found",
		[],
		[
			[KILL, &"lost_heap", 4, "Heaps of lost things sorted out"],
			[KILL, &"stray_umbrella", 10, "Stray umbrellas folded"]
		],
		[
			"Everything the wind ever took is in here. Hats, mostly. Some roofs. Us.",
			"Leave it lying long enough and it gets ideas. The umbrellas have turned on people.",
			"Sort out four of the heaps and fold ten umbrellas. Do up the little strap, if you can.",
		],
		[
			"There are heaps on Roof Row, west, in the Boatyard, east, and further round.",
		],
		[
			"Is that my blue one? It is! Sixty-one years. It was raining then, too.",
		],
		3600,
		14000,
		ItemData.Rarity.EPIC,
	],
	&"gyre_2_three":
	[
		"Return to Sender",
		[&"gyre_1_heaps"],
		[
			[KILL, &"number_nine", 1, "Number Nine (the Wrong Address, south-west)"],
			[KILL, &"the_thunderhead", 1, "The Thunderhead (the Anvil, north-east)"],
			[KILL, &"runaway_kite", 1, "The Runaway Kite (Loose End, north-west)"]
		],
		[
			"Three things out there have been going round so long that they've stopped minding.",
			"A house that forgot its street, a cloud with a grudge and a kite that won't come in.",
			"Settle two and the Eyewall thins. Settle all three and I'll put the good kettle on.",
		],
		[
			"The house south-west, the cloud north-east, the kite north-west. Any order you like.",
		],
		[
			"It's quieter. Can you hear that? No. Nor can I. Isn't it lovely.",
		],
		4500,
		18000,
		ItemData.Rarity.EPIC,
	],
	&"gyre_3_wind":
	[
		"Somebody Get the Door",
		[&"gyre_2_three"],
		[[KILL, &"the_long_wind", 1, "The Long Wind let in"]],
		[
			"The wind that folded the land up is the same one that took my umbrella. There's only one.",
			"It goes from door to door, and every door is shut, because it's the wind. So it knocks.",
			"It won't know how to stop by itself. Go through the Eyewall and help it sit down.",
		],
		[
			"North, through the Eyewall, to the place where the wind starts.",
		],
		[
			"It's in my kitchen. It's had two cups of tea and it has apologised about the roof.",
			"It brought this back. It's been trying to bring it back to somebody for a long time.",
		],
		6200,
		25000,
		ItemData.Rarity.LEGENDARY,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Mother Ottla Stay")


func build_enemies() -> void:
	_pattern(
		"monger_hail",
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
		"forecaster_drizzle",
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
		"forecaster_downpour",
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
		_enemy_row(id, ENEMIES[id], 6)


func build_bosses() -> void:
	_house()
	_cloud()
	_kite()
	_wind()


## The house from number nine, which went up with its lamps lit and its dinner on the table. It has
## been looking for its street ever since, and it is sure that you are standing on it.
func _house() -> void:
	var boss: BossData = _tier_6_boss(&"number_nine", "Number Nine", 128000, 36, 26.0)
	boss.stats.attack = 14
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "ring"]),
		PackedStringArray(["fan", "ring", "slam", "hazard", "charge"]),
		PackedStringArray(["charge", "spiral", "slam", "ring", "fan", "hazard"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"nine_shingles",
		{
			"count": 7,
			"spread_degrees": 62.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 128.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"nine_bricks",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 74.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"nine_drawers",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 14.0,
			"speed": 80.0,
			"damage": 17
		}
	)
	boss.slam_radius = 62.0
	boss.slam_damage = 50
	boss.slam_windup = 0.9
	boss.charge_speed = 250.0
	boss.charge_windup = 0.8
	boss.charge_time = 0.5
	boss.charge_damage = 44
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.3
	boss.hazard_damage = 25
	boss.hazard_spread = 84.0
	boss.hazard_tint = DUST_TINT
	boss.hazard_region = WHIRL_ART
	_finish(boss)


## The biggest cloud of the storm, and the only one that was never let rain where it liked. It has
## kept a list. It is all lightning under the lid, and the lid does not fit very well.
func _cloud() -> void:
	var boss: BossData = _tier_6_boss(&"the_thunderhead", "The Thunderhead", 124000, 28, 28.0)
	boss.stats.attack = 14
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "hazard", "fan"]),
		PackedStringArray(["spiral", "hazard", "fan", "slam", "ring"]),
		PackedStringArray(["hazard", "spiral", "ring", "slam", "fan", "hazard"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.1, 0.2]
	boss.fan_pattern = _pattern(
		"thunder_forks",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 4,
			"wave_delay": 0.24,
			"speed": 140.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"thunder_rolls",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.48,
			"rotation_per_wave_degrees": 7.5,
			"speed": 70.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"thunder_gutters",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 17,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 82.0,
			"damage": 16
		}
	)
	boss.slam_radius = 60.0
	boss.slam_damage = 46
	boss.slam_windup = 0.85
	boss.charge_speed = 240.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 42
	boss.hazard_count = 6
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 1.8
	boss.hazard_damage = 26
	boss.hazard_spread = 86.0
	boss.hazard_tint = STORM_TINT
	boss.hazard_region = SCORCH_ART
	_finish(boss)


## A kite that broke its string at a festival and has been pleased about it ever since. Nobody has
## told it that the festival is over. It does want somebody on the other end, all the same.
func _kite() -> void:
	var boss: BossData = _tier_6_boss(&"runaway_kite", "The Runaway Kite", 126000, 26, 48.0)
	boss.stats.attack = 14
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "ring"]),
		PackedStringArray(["fan", "charge", "spiral", "ring", "hazard"]),
		PackedStringArray(["charge", "spiral", "fan", "hazard", "ring", "charge"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.35]
	boss.fan_pattern = _pattern(
		"kite_tails",
		{
			"count": 6,
			"spread_degrees": 60.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 138.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"kite_loop",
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
		"kite_stunts",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 86.0,
			"damage": 16
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 42
	boss.slam_windup = 0.8
	boss.charge_speed = 310.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 41
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.8
	boss.hazard_slow = 0.35
	boss.hazard_damage = 24
	boss.hazard_spread = 82.0
	boss.hazard_tint = WIND_TINT
	boss.hazard_region = WHIRL_ART
	_finish(boss)


## The wind that came up from under the sea and folded the land. It is very old and has never been
## asked in. What it carries off it means to give back; it only never learned to put things down.
func _wind() -> void:
	var boss: BossData = _tier_6_boss(&"the_long_wind", "The Long Wind", 180000, 32, 32.0)
	boss.stats.attack = 14
	boss.gold_min = 1300
	boss.gold_max = 1950
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["spiral", "summon", "fan", "ring", "slam", "hazard"]),
		PackedStringArray(["hazard", "spiral", "ring", "summon", "charge", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25]
	boss.fan_pattern = _pattern(
		"wind_gusts",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 122.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"wind_round",
		{
			"count": 26,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 7.0,
			"speed": 72.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"wind_spiral",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 80.0,
			"damage": 15
		}
	)
	boss.slam_radius = 62.0
	boss.slam_damage = 44
	boss.slam_windup = 0.9
	boss.charge_speed = 260.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 40
	boss.summon_scene = "res://src/entities/enemies/stray_umbrella.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.3
	boss.hazard_damage = 25
	boss.hazard_spread = 88.0
	boss.hazard_tint = WIND_TINT
	boss.hazard_region = WHIRL_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"gyre_trader",
		"Stay's Returned Goods",
		"All second-hand, all blown in. If you see something of yours, it is half price.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 6)
