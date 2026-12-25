extends "res://tools/content/dungeon_content.gd"
## The Gullet's own content for tools/build_content.gd: bilge hands, powder keepers,
## brine witches, gorge leeches and the polyps they hatch from, its four bosses with
## their attack patterns, Lastplank's shop and Bosun Harl's quests. Items:
## gullet_items.gd; the map: gullet_layout.gd.
##
## Balance: for levels 11-12 in uncommon and rare gear of tier 2, like the Sunken
## Cistern. A lieutenant is meant to take about a minute, Old Hunger about a minute
## and a half.

const LEVELS: Dictionary[StringName, int] = {
	&"bilge_hand": 11,
	&"powder_keeper": 11,
	&"gorge_leech": 11,
	&"brine_witch": 11,
	&"polyp_clutch": 11,
	&"long_moray": 11,
	&"maiden_prow": 11,
	&"ninth_mate": 11,
	&"old_hunger": 12,
}
const SHOP: Array[StringName] = [&"superior_potion", &"ember_elixir", &"stormkelp_broth"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"bilge_hand":
	[
		"Bilge Hand",
		24,
		{&"attack": 10, &"defense": 5, &"move_speed": 56.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 230.0,
			"attack_range": 70.0,
			"attack_cooldown": 1.4
		},
		[5, 12, 0.45],
		[14, {&"iron_ore": 1}],
	],
	&"powder_keeper":
	[
		"Powder Keeper",
		25,
		{&"attack": 4, &"defense": 5, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 250.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 104.0
		},
		[6, 14, 0.5],
		[14, {&"coal": 2}],
	],
	&"gorge_leech":
	[
		"Gorge Leech",
		18,
		{&"attack": 9, &"defense": 3, &"move_speed": 66.0},
		{"aggro_range": 120.0, "leash_range": 230.0, "attack_range": 72.0, "attack_cooldown": 1.3},
		[2, 7, 0.25],
		[18, {}],
	],
	&"brine_witch":
	[
		"Brine Witch",
		27,
		{&"attack": 5, &"defense": 4, &"move_speed": 36.0},
		{
			"aggro_range": 150.0,
			"leash_range": 240.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 98.0
		},
		[8, 17, 0.55],
		[12, {&"spirit_shard": 2, &"stormkelp": 1}],
	],
	&"polyp_clutch":
	[
		"Polyp Clutch",
		28,
		{&"defense": 4},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {}],
	],
}
const BILE_TINT: Color = Color(0.6, 1.0, 0.35)
const SONG_TINT: Color = Color(0.5, 0.75, 1.0)
const POWDER_TINT: Color = Color(1.0, 0.6, 0.25)
## Atlas region of the bile Old Hunger brings up.
const SPOUT_ART: Rect2 = Rect2(224, 2656, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"gullet_1_leeches":
	[
		"Hull Rot",
		[],
		[
			[KILL, &"polyp_clutch", 4, "Polyp clutches burst"],
			[KILL, &"gorge_leech", 8, "Gorge leeches cut down"]
		],
		[
			"Watch the third plank. The third plank is not a plank.",
			"The leeches come up from the polyps and eat pitch. No pitch, no village.",
			"Burst the beds to the west and the north-east. It won't feel it. We think.",
		],
		["Polyps, then leeches. If the floor shudders, stand still a while."],
		["Dry feet! Well. Drier.", "The crews had a whip-round. Some of it is even money."],
		120,
		620,
		ItemData.Rarity.RARE,
	],
	&"gullet_2_crew":
	[
		"Bad Company",
		[&"gullet_1_leeches"],
		[
			[KILL, &"long_moray", 1, "The Long Moray (north-west)"],
			[KILL, &"maiden_prow", 1, "The Maiden Prow (north-east)"],
			[KILL, &"ninth_mate", 1, "The Ninth Mate (south-east)"],
		],
		[
			"Three things down here work for it. An eel, a figurehead and a man.",
			"The eel I understand. The lady was carved by my uncle, and she was never like that.",
			"The mate signed on. Eight mates it swallowed, and the ninth asked what it paid.",
		],
		["Eel north-west, lady north-east, mate south-east. Two of them hold the way down shut."],
		["It's gone quiet. It has noticed. Good. Let it."],
		200,
		950,
		ItemData.Rarity.EPIC,
	],
	&"gullet_3_hunger":
	[
		"What the Lantern Is For",
		[&"gullet_2_crew"],
		[[KILL, &"old_hunger", 1, "Old Hunger put to sleep"]],
		[
			"You've seen the light, at the back? Every ship follows it. We did.",
			"It isn't a light. It's the end of its tongue.",
			"Go down the Narrowing and make it wish it had only eaten fish.",
		],
		["Past the Narrowing, into the Stomach. Don't look at the lantern."],
		[
			"It coughed. The whole village moved four yards nearer the door!",
			"One more like that and we can smell the sea. Come back any time. Please do.",
		],
		280,
		1350,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Bosun Harl")


func build_enemies() -> void:
	_pattern(
		"powder_scatter",
		{"count": 4, "spread_degrees": 26.0, "speed": 146.0, "damage": 7, "windup": 0.55}
	)
	_pattern(
		"witch_bolt",
		{
			"count": 2,
			"spread_degrees": 18.0,
			"waves": 3,
			"wave_delay": 0.2,
			"speed": 104.0,
			"damage": 7
		}
	)
	_pattern(
		"witch_ring",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.26,
			"rotation_per_wave_degrees": 15.0,
			"speed": 72.0,
			"damage": 7
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id])


func build_bosses() -> void:
	_eel()
	_maiden()
	_mate()
	_hunger()


## All teeth and no patience: lunges, then lunges again from where it ended up.
func _eel() -> void:
	var boss: BossData = _tier_2_boss(&"long_moray", "The Long Moray", 7200, 7, 44.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "charge", "slam"]),
		PackedStringArray(["charge", "charge", "slam", "summon", "fan"]),
		PackedStringArray(["charge", "charge", "charge", "slam", "ring", "fan"]),
	]
	boss.phase_cooldowns = [1.25, 1.0, 0.8]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"moray_spit", {"count": 5, "spread_degrees": 40.0, "waves": 2, "speed": 116.0, "damage": 7}
	)
	boss.ring_pattern = _pattern(
		"moray_coil", {"count": 16, "spread_degrees": 360.0, "waves": 2, "speed": 74.0, "damage": 7}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 17
	boss.slam_windup = 0.75
	boss.charge_speed = 300.0
	boss.charge_windup = 0.55
	boss.charge_time = 0.5
	boss.charge_damage = 15
	boss.summon_scene = "res://src/entities/enemies/gorge_leech.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	_finish(boss)


## A figurehead that sings ships in; the floor goes soft while she does.
func _maiden() -> void:
	var boss: BossData = _tier_2_boss(&"maiden_prow", "The Maiden Prow", 7200, 7, 22.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "slam", "fan"]),
		PackedStringArray(["spiral", "hazard", "fan", "ring", "slam"]),
		PackedStringArray(["spiral", "hazard", "ring", "charge", "hazard", "fan"]),
	]
	boss.phase_cooldowns = [1.3, 1.05, 0.9]
	boss.phase_speed_bonus = [0.0, 0.1, 0.4]
	boss.fan_pattern = _pattern(
		"maiden_verse",
		{
			"count": 5,
			"spread_degrees": 52.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 98.0,
			"damage": 6
		}
	)
	boss.ring_pattern = _pattern(
		"maiden_wake",
		{
			"count": 15,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 12.0,
			"speed": 64.0,
			"damage": 6
		}
	)
	boss.spiral_pattern = _pattern(
		"maiden_song",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 70.0,
			"damage": 6
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 16
	boss.slam_windup = 0.85
	boss.charge_speed = 230.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.55
	boss.charge_damage = 14
	boss.hazard_count = 4
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 4.0
	boss.hazard_slow = 0.45
	boss.hazard_damage = 8
	boss.hazard_spread = 70.0
	boss.hazard_tint = SONG_TINT
	_finish(boss)


## Fights like a man clearing a deck: the anchor, the powder, and the hands he has left.
func _mate() -> void:
	var boss: BossData = _tier_2_boss(&"ninth_mate", "The Ninth Mate", 7600, 9, 46.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "charge"]),
		PackedStringArray(["summon", "slam", "hazard", "charge", "fan"]),
		PackedStringArray(["slam", "hazard", "charge", "slam", "summon", "fan"]),
	]
	boss.phase_cooldowns = [1.3, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"mate_grapeshot",
		{"count": 8, "spread_degrees": 60.0, "waves": 2, "speed": 124.0, "damage": 7}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 18
	boss.slam_windup = 0.75
	boss.charge_speed = 255.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.5
	boss.charge_damage = 15
	boss.summon_scene = "res://src/entities/enemies/bilge_hand.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 4
	boss.hazard_radius = 21.0
	boss.hazard_lasts = 0.8
	boss.hazard_damage = 12
	boss.hazard_spread = 64.0
	boss.hazard_tint = POWDER_TINT
	_finish(boss)


## The one the whole place belongs to. It has been eating for a long time.
func _hunger() -> void:
	var boss: BossData = _tier_2_boss(&"old_hunger", "Old Hunger", 12500, 8, 26.0)
	boss.xp = 760
	boss.gold_min = 120
	boss.gold_max = 200
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "hazard", "ring"]),
		PackedStringArray(["hazard", "spiral", "slam", "summon", "fan"]),
		PackedStringArray(["hazard", "ring", "slam", "spiral", "hazard", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.45]
	boss.fan_pattern = _pattern(
		"hunger_teeth",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 2,
			"wave_delay": 0.3,
			"speed": 104.0,
			"damage": 7
		}
	)
	boss.ring_pattern = _pattern(
		"hunger_belch",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.45,
			"rotation_per_wave_degrees": 10.0,
			"speed": 64.0,
			"damage": 6
		}
	)
	boss.spiral_pattern = _pattern(
		"hunger_lantern",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": -12.0,
			"speed": 70.0,
			"damage": 6
		}
	)
	boss.slam_radius = 54.0
	boss.slam_damage = 20
	boss.slam_windup = 0.85
	boss.summon_scene = "res://src/entities/enemies/gorge_leech.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.2
	boss.hazard_damage = 9
	boss.hazard_spread = 74.0
	boss.hazard_tint = BILE_TINT
	boss.hazard_region = SPOUT_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"gullet_trader",
		"Ottilie's Galley",
		"Soup's off. Don't ask what it was on. I've bottles, though.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id])
