extends "res://tools/content/dungeon_content.gd"
## The Crownless Hall's own content for tools/build_content.gd: standing armors,
## footmen, courtiers, footstools and the stacked chairs they hop out of, its four
## bosses with their attack patterns, Belowstairs' shop and Housekeeper Winifred's
## quests. Items: hall_items.gd; the map: hall_layout.gd.
##
## Balance: for levels 24-25 in epic gear of tier 3, the top of the Marches. The bots
## take 15 to 65 s for a lieutenant and 25 to 75 s for Nobody the First.

const LEVELS: Dictionary[StringName, int] = {
	&"standing_armor": 24,
	&"footman": 24,
	&"courtier": 24,
	&"footstool": 24,
	&"stacked_chairs": 24,
	&"master_sippet": 24,
	&"herald_of_nobody": 24,
	&"family_portrait": 24,
	&"nobody_first": 25,
}
const SHOP: Array[StringName] = [&"autumn_draught", &"crownleaf_elixir", &"stormroot_tonic"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"standing_armor":
	[
		"Standing Armor",
		70,
		{&"attack": 40, &"defense": 21, &"move_speed": 44.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.5
		},
		[28, 52, 0.55],
		[12, {&"kingsilver_ore": 2, &"jacinth": 1}],
	],
	&"footman":
	[
		"Footman",
		62,
		{&"attack": 14, &"defense": 11, &"move_speed": 52.0},
		{
			"aggro_range": 165.0,
			"leash_range": 265.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[24, 46, 0.55],
		[13, {&"crownleaf": 1}],
	],
	&"courtier":
	[
		"Courtier",
		67,
		{&"attack": 15, &"defense": 10, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 260.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 102.0
		},
		[30, 56, 0.65],
		[11, {&"spirit_shard": 2, &"crownleaf": 1}],
	],
	&"footstool":
	[
		"Footstool",
		44,
		{&"attack": 30, &"defense": 11, &"move_speed": 78.0},
		{"aggro_range": 135.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[8, 18, 0.3],
		[18, {}],
	],
	&"stacked_chairs":
	[
		"Stacked Chairs",
		62,
		{&"defense": 12},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"kingsilver_ore": 2}],
	],
}
const WINE_TINT: Color = Color(1.0, 0.42, 0.55)
const PAINT_TINT: Color = Color(1.0, 0.78, 0.42)
const CROWN_TINT: Color = Color(1.0, 0.86, 0.4)
## Atlas region of the crown points that come up through Nobody's carpet.
const POINTS_ART: Rect2 = Rect2(96, 4720, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"hall_1_chairs":
	[
		"Seating Arrangements",
		[],
		[
			[KILL, &"stacked_chairs", 4, "Stacks of chairs unstacked"],
			[KILL, &"courtier", 6, "Courtiers shown out"]
		],
		[
			"We're Belowstairs, dear. We dust, we lay the table, and we don't look at the big chair.",
			"But since that one was taken, the others have ideas. The footstools bite.",
			"Unstack four of the stacks, and show some courtiers the door. They've been here since May.",
		],
		["The stacks are in the Long Gallery and the Ballroom. Unstack them first, they breed."],
		["I sat down this morning. For a whole minute! I'd forgotten what it was like."],
		900,
		3000,
		ItemData.Rarity.RARE,
	],
	&"hall_2_household":
	[
		"Notice to the Household",
		[&"hall_1_chairs"],
		[
			[KILL, &"master_sippet", 1, "Master Sippet (west)"],
			[KILL, &"herald_of_nobody", 1, "The Herald of Nobody (north-east)"],
			[KILL, &"family_portrait", 1, "The Family Portrait (east)"],
		],
		[
			"Three of them are for it, whoever it is up there. The rest of us only work here.",
			"Sippet tasted the king's wine for him. All of it. The Herald announces him, hourly.",
			"And the family had itself painted, waiting. It's still waiting. Mind the frame.",
		],
		["Sippet west, the portrait east, the Herald north-east. Two will get you the doors."],
		["All three? I'll have to do the wages again. Don't you dare apologize."],
		1200,
		4200,
		ItemData.Rarity.EPIC,
	],
	&"hall_3_nobody":
	[
		"Nobody May Sit in the Chair",
		[&"hall_2_household"],
		[[KILL, &"nobody_first", 1, "Nobody the First deposed"]],
		[
			"It was carved over the door when the old king died. Nobody may sit in the chair.",
			"A hundred and forty years it said that. And then, dear, one evening, Nobody did.",
			"He's in there now, with the crown on, and there's nothing under it. Do tell him to get up.",
		],
		["Up the red carpet, through the great doors. Interrupt him. Nobody else would dare."],
		[
			"It's empty? Really empty this time? Oh, thank goodness. I'll put a sheet over it.",
			'Do tell Philippa. She\'s been saying "shortly" for so long. She can stop.',
		],
		1600,
		6000,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Housekeeper Winifred")


func build_enemies() -> void:
	_pattern(
		"footman_plates",
		{
			"count": 1,
			"waves": 3,
			"wave_delay": 0.16,
			"rotation_per_wave_degrees": 9.0,
			"speed": 162.0,
			"damage": 15,
			"windup": 0.45
		}
	)
	_pattern(
		"courtier_toast",
		{
			"count": 3,
			"spread_degrees": 28.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 124.0,
			"damage": 13
		}
	)
	_pattern(
		"courtier_gossip",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 6,
			"wave_delay": 0.22,
			"rotation_per_wave_degrees": 14.0,
			"speed": 80.0,
			"damage": 15
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 3)


func build_bosses() -> void:
	_sippet()
	_herald()
	_portrait()
	_nobody()


## Drank for the king for thirty years. It has to go somewhere.
func _sippet() -> void:
	var boss: BossData = _tier_3_boss(&"master_sippet", "Master Sippet", 42000, 15, 34.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "hazard"]),
		PackedStringArray(["hazard", "slam", "spiral", "fan", "charge"]),
		PackedStringArray(["spiral", "hazard", "slam", "charge", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"sippet_spit",
		{
			"count": 7,
			"spread_degrees": 58.0,
			"waves": 2,
			"wave_delay": 0.32,
			"speed": 114.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"sippet_refill",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 15.0,
			"speed": 72.0,
			"damage": 15
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 46
	boss.slam_windup = 0.85
	boss.charge_speed = 240.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.55
	boss.charge_damage = 40
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 3.2
	boss.hazard_slow = 0.4
	boss.hazard_damage = 17
	boss.hazard_spread = 74.0
	boss.hazard_tint = WINE_TINT
	_finish(boss)


## Announces you. It is not a compliment.
func _herald() -> void:
	var boss: BossData = _tier_3_boss(&"herald_of_nobody", "The Herald of Nobody", 40000, 13, 46.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "charge"]),
		PackedStringArray(["summon", "fan", "spiral", "charge", "ring"]),
		PackedStringArray(["spiral", "charge", "fan", "summon", "ring", "slam"]),
	]
	boss.phase_cooldowns = [1.3, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"herald_fanfare",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 5,
			"wave_delay": 0.18,
			"speed": 134.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"herald_hear_ye",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 76.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"herald_titles",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": -13.0,
			"speed": 78.0,
			"damage": 15
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 43
	boss.slam_windup = 0.75
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.42
	boss.charge_damage = 39
	boss.summon_scene = "res://src/entities/enemies/footstool.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	_finish(boss)


## They sat for it for eleven years. They would like to get up now.
func _portrait() -> void:
	var boss: BossData = _tier_3_boss(&"family_portrait", "The Family Portrait", 38000, 14, 30.0)
	boss.stats.attack = 9
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "slam"]),
		PackedStringArray(["hazard", "fan", "ring", "slam", "charge"]),
		PackedStringArray(["hazard", "ring", "charge", "fan", "hazard", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"portrait_glare",
		{
			"count": 4,
			"spread_degrees": 54.0,
			"waves": 4,
			"wave_delay": 0.24,
			"speed": 120.0,
			"damage": 12
		}
	)
	boss.ring_pattern = _pattern(
		"portrait_frame",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 9.0,
			"speed": 70.0,
			"damage": 12
		}
	)
	boss.slam_radius = 54.0
	boss.slam_damage = 40
	boss.slam_windup = 0.9
	boss.charge_speed = 260.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 34
	boss.hazard_count = 5
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 15
	boss.hazard_spread = 74.0
	boss.hazard_tint = PAINT_TINT
	_finish(boss)


## A crown, a coat and a great deal of authority, with nothing inside.
func _nobody() -> void:
	var boss: BossData = _tier_3_boss(&"nobody_first", "Nobody the First", 52000, 15, 34.0)
	boss.stats.attack = 9
	boss.xp = 2800
	boss.gold_min = 480
	boss.gold_max = 760
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "hazard", "ring"]),
		PackedStringArray(["summon", "spiral", "hazard", "slam", "fan"]),
		PackedStringArray(["spiral", "charge", "hazard", "ring", "summon", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.4, 1.2, 1.0]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"nobody_decree",
		{
			"count": 7,
			"spread_degrees": 66.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 116.0,
			"damage": 10
		}
	)
	boss.ring_pattern = _pattern(
		"nobody_coronation",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 70.0,
			"damage": 10
		}
	)
	boss.spiral_pattern = _pattern(
		"nobody_court",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.13,
			"rotation_per_wave_degrees": 11.0,
			"speed": 74.0,
			"damage": 10
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 45
	boss.slam_windup = 0.85
	boss.charge_speed = 280.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.45
	boss.charge_damage = 37
	boss.summon_scene = "res://src/entities/enemies/footstool.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.2
	boss.hazard_damage = 15
	boss.hazard_spread = 78.0
	boss.hazard_tint = CROWN_TINT
	boss.hazard_region = POINTS_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"hall_trader",
		"Mr. Crumb's Pantry",
		"It's all been tasted. By me, I mean. Not by him.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 3)
