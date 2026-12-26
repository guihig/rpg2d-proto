extends "res://tools/content/dungeon_content.gd"
## The Muster Barrow's own content for tools/build_content.gd: barrow pikemen, mound
## archers, mourners, rattlebones and the unsorted heaps they climb out of, its three
## bosses with their attack patterns, Evenstead's shop and Head Sexton Ambrose's
## quests. Items: barrow_items.gd; the map: barrow_layout.gd.
##
## Balance: for levels 18-19 in uncommon and rare gear of tier 3, one step past the
## Kiln. The bots take 20 to 40 s for a lieutenant and 25 to 45 s for the Unburied War.

const LEVELS: Dictionary[StringName, int] = {
	&"barrow_pikeman": 18,
	&"mound_archer": 18,
	&"mourner": 18,
	&"rattlebone": 18,
	&"unsorted_heap": 18,
	&"sergeant_tally": 18,
	&"both_sides": 18,
	&"unburied_war": 19,
}
const SHOP: Array[StringName] = [&"superior_potion", &"autumn_draught", &"stormroot_tonic"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"barrow_pikeman":
	[
		"Barrow Pikeman",
		46,
		{&"attack": 25, &"defense": 14, &"move_speed": 48.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 240.0,
			"attack_range": 72.0,
			"attack_cooldown": 1.4
		},
		[16, 32, 0.5],
		[13, {&"wolfram_ore": 2, &"sentry_poppy": 1}],
	],
	&"mound_archer":
	[
		"Mound Archer",
		43,
		{&"attack": 9, &"defense": 9, &"move_speed": 46.0},
		{
			"aggro_range": 165.0,
			"leash_range": 260.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 108.0
		},
		[15, 30, 0.5],
		[14, {&"sentry_poppy": 1}],
	],
	&"mourner":
	[
		"Mourner",
		47,
		{&"attack": 9, &"defense": 7, &"move_speed": 42.0},
		{
			"aggro_range": 155.0,
			"leash_range": 250.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 100.0
		},
		[19, 36, 0.6],
		[12, {&"spirit_shard": 2, &"shade_essence": 1}],
	],
	&"rattlebone":
	[
		"Rattlebone",
		31,
		{&"attack": 19, &"defense": 8, &"move_speed": 74.0},
		{"aggro_range": 130.0, "leash_range": 250.0, "attack_range": 66.0, "attack_cooldown": 1.2},
		[5, 12, 0.3],
		[18, {}],
	],
	&"unsorted_heap":
	[
		"Unsorted Heap",
		44,
		{&"defense": 9},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"wolfram_ore": 2}],
	],
}
const BLOOD_TINT: Color = Color(1.0, 0.5, 0.42)
const GRAVE_TINT: Color = Color(0.62, 0.95, 0.9)
## Atlas region of the spears that come up out of the graves.
const SPEAR_ART: Rect2 = Rect2(64, 4720, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"barrow_1_heaps":
	[
		"Unsorted",
		[],
		[
			[KILL, &"unsorted_heap", 4, "Unsorted heaps laid to rest"],
			[KILL, &"rattlebone", 10, "Rattlebones put back"]
		],
		[
			"Red here, blue there, that was the arrangement. Then it was a wet week, and a long one.",
			"So some of them went in as they came. In heaps. They've been trying to sort themselves.",
			"They get it wrong. There's one with three left arms, and it's furious. Lay four to rest.",
		],
		["The heaps are east, in the Unsorted Rooms. Break them, or they go on climbing out."],
		[
			"Quiet as... well. Thank you. We'll sort them properly now. My granddaughter's good at it."
		],
		560,
		1700,
		ItemData.Rarity.RARE,
	],
	&"barrow_2_roll":
	[
		"The Roll and the Ribbon",
		[&"barrow_1_heaps"],
		[
			[KILL, &"sergeant_tally", 1, "Sergeant Tally (north-west)"],
			[KILL, &"both_sides", 1, "Both Sides (north-east)"],
		],
		[
			"Two of them won't let the rest lie down. One counts and one carries the flag.",
			"Sergeant Tally calls the roll. There's always one missing. It's him. Nobody's said.",
			"And the bearers. A red one and a blue one, on one flag. Somebody buried them in a hurry.",
		],
		["Tally is north-west, the bearers north-east. Either one opens the big door."],
		["Both? Then nobody's calling and nobody's carrying. Listen how long that is, that quiet."],
		760,
		2500,
		ItemData.Rarity.EPIC,
	],
	&"barrow_3_war":
	[
		"Peace and Quiet",
		[&"barrow_2_roll"],
		[[KILL, &"unburied_war", 1, "The Unburied War buried"]],
		[
			"We dug for the men, both sides, fair and even. That's the name of the place.",
			"But nobody ever dug one for the war. So it's sitting in there, in the good room.",
			"It's all their hands and all their spears, and it's drumming. Go and put it under.",
		],
		["North, through the Field Below. When it lifts the drum, stop it or get clear."],
		[
			"I'll cut the stone myself. No names on it. Just the dates, and then a full stop.",
			"Tell Maud, up at Parley. Tell her that was the last of them. She'll want to sit down.",
		],
		1000,
		3500,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Head Sexton Ambrose")


func build_enemies() -> void:
	_pattern(
		"mound_volley",
		{"count": 3, "spread_degrees": 22.0, "speed": 168.0, "damage": 12, "windup": 0.5}
	)
	_pattern(
		"mourner_sob",
		{
			"count": 2,
			"spread_degrees": 18.0,
			"waves": 2,
			"wave_delay": 0.22,
			"speed": 116.0,
			"damage": 11
		}
	)
	_pattern(
		"mourner_wail",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.36,
			"rotation_per_wave_degrees": 15.0,
			"speed": 74.0,
			"damage": 12
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 3)


func build_bosses() -> void:
	_tally()
	_both()
	_war()


## Calls the roll, one short every time, and marches at whoever moves.
func _tally() -> void:
	var boss: BossData = _tier_3_boss(&"sergeant_tally", "Sergeant Tally", 21000, 16, 46.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["summon", "charge", "slam", "ring", "charge"]),
		PackedStringArray(["charge", "charge", "slam", "summon", "ring", "charge"]),
	]
	boss.phase_cooldowns = [1.3, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"tally_volley",
		{
			"count": 5,
			"spread_degrees": 36.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 142.0,
			"damage": 11
		}
	)
	boss.ring_pattern = _pattern(
		"tally_salute",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 10.0,
			"speed": 92.0,
			"damage": 11
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 32
	boss.slam_windup = 0.75
	boss.charge_speed = 290.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.5
	boss.charge_damage = 29
	boss.summon_scene = "res://src/entities/enemies/rattlebone.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	_finish(boss)


## Two standard bearers under one flag. They disagree about everything but you.
func _both() -> void:
	var boss: BossData = _tier_3_boss(&"both_sides", "Both Sides", 21000, 11, 36.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["spiral", "slam", "fan", "hazard", "ring"]),
		PackedStringArray(["hazard", "spiral", "charge", "ring", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"sides_argument",
		{
			"count": 2,
			"spread_degrees": 40.0,
			"waves": 6,
			"wave_delay": 0.16,
			"speed": 118.0,
			"damage": 10
		}
	)
	boss.ring_pattern = _pattern(
		"sides_rally",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 10.0,
			"speed": 70.0,
			"damage": 10
		}
	)
	boss.spiral_pattern = _pattern(
		"sides_unravel",
		{
			"count": 2,
			"spread_degrees": 180.0,
			"waves": 26,
			"wave_delay": 0.08,
			"rotation_per_wave_degrees": 19.0,
			"speed": 80.0,
			"damage": 10
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 29
	boss.slam_windup = 0.8
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 26
	boss.hazard_count = 4
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 1.8
	boss.hazard_damage = 16
	boss.hazard_spread = 70.0
	boss.hazard_tint = BLOOD_TINT
	_finish(boss)


## Every hand and every spear that nobody dug a grave for. It keeps the time.
func _war() -> void:
	var boss: BossData = _tier_3_boss(&"unburied_war", "The Unburied War", 28000, 12, 26.0)
	boss.xp = 1900
	boss.gold_min = 340
	boss.gold_max = 520
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "slam", "ring"]),
		PackedStringArray(["summon", "hazard", "spiral", "slam", "fan"]),
		PackedStringArray(["hazard", "charge", "ring", "summon", "spiral", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.2, 1.0]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"war_spears",
		{
			"count": 7,
			"spread_degrees": 64.0,
			"waves": 2,
			"wave_delay": 0.34,
			"speed": 132.0,
			"damage": 9
		}
	)
	boss.ring_pattern = _pattern(
		"war_drumbeat",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 68.0,
			"damage": 9
		}
	)
	boss.spiral_pattern = _pattern(
		"war_roll_call",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 74.0,
			"damage": 9
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 31
	boss.slam_windup = 0.85
	boss.charge_speed = 230.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 28
	boss.summon_scene = "res://src/entities/enemies/rattlebone.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.2
	boss.hazard_damage = 19
	boss.hazard_spread = 78.0
	boss.hazard_tint = GRAVE_TINT
	boss.hazard_region = SPEAR_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"barrow_trader",
		"Hettie's Buttons",
		"Both colors, same price. Mostly I sell potions. People down here need more potions.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 3)
