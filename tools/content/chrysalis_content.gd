extends "res://tools/content/dungeon_content.gd"
## The Chrysalis's own content for tools/build_content.gd: silk tenders, wick thieves, dust
## readers, glowgrubs and the silk cocoons they hatch from, its three bosses with their
## attack patterns, Lampblack's shop and Wickmistress Orla's quests. Items:
## chrysalis_items.gd; the map: chrysalis_layout.gd.
##
## Balance: the Duskmere's first dungeon, for levels 26-27 in tier 4 gear, between the
## Unsinkable and the Drain.

const LEVELS: Dictionary[StringName, int] = {
	&"silk_tender": 26,
	&"wick_thief": 26,
	&"dust_reader": 26,
	&"glowgrub": 26,
	&"silk_cocoon": 26,
	&"dame_dustwing": 26,
	&"candle_thief": 26,
	&"the_unhatched": 27,
}
const SHOP: Array[StringName] = [&"pearl_cordial", &"deepwater_elixir", &"wickwater"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"silk_tender":
	[
		"Silk Tender",
		86,
		{&"attack": 45, &"defense": 25, &"move_speed": 44.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[34, 64, 0.55],
		[12, {&"moth_silk": 2, &"nadir_ore": 1}],
	],
	&"wick_thief":
	[
		"Wick Thief",
		76,
		{&"attack": 17, &"defense": 12, &"move_speed": 52.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[34, 64, 0.65],
		[13, {&"lampwort": 1, &"moth_silk": 1}],
	],
	&"dust_reader":
	[
		"Dust Reader",
		80,
		{&"attack": 16, &"defense": 11, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[36, 66, 0.6],
		[11, {&"spirit_shard": 2, &"moth_orchid": 1}],
	],
	&"glowgrub":
	[
		"Glowgrub",
		52,
		{&"attack": 34, &"defense": 13, &"move_speed": 82.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[9, 22, 0.3],
		[18, {&"moth_silk": 1}],
	],
	&"silk_cocoon":
	[
		"Silk Cocoon",
		76,
		{&"defense": 14},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"moth_silk": 3}],
	],
}
const DUST_TINT: Color = Color(0.85, 0.75, 1.0)
const WAX_TINT: Color = Color(1.0, 0.92, 0.75)
const DAWN_TINT: Color = Color(1.0, 0.8, 0.45)
## Atlas regions of the moth dust and the hot wax that land on the floor.
const DUST_ART: Rect2 = Rect2(64, 6752, 32, 32)
const WAX_ART: Rect2 = Rect2(96, 6752, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"chrysalis_1_cocoons":
	[
		"Too Many Wings",
		[],
		[
			[KILL, &"silk_cocoon", 4, "Silk cocoons cut open"],
			[KILL, &"glowgrub", 10, "Glowgrubs kept off the wicks"]
		],
		[
			"Come in, come in, and shut the silk behind you. Every draught is a candle lost.",
			"The moths are laying faster than we can trim. Cocoons in the lofts, in the halls, in my bed.",
			"And what hatches eats light. Cut open four. Keep the grubs off our wicks, ten will do.",
		],
		[
			"The cocoons are in the Spinning Rooms, west, and on the Soft Floor.",
			"Cut them while they're cold.",
		],
		[
			"Ten! You'll have them writing songs about you. Well. They'd eat the paper first.",
		],
		1150,
		3900,
		ItemData.Rarity.RARE,
	],
	&"chrysalis_2_old":
	[
		"Dust and Thieves",
		[&"chrysalis_1_cocoons"],
		[
			[KILL, &"dame_dustwing", 1, "Dame Dustwing (north-west)"],
			[KILL, &"candle_thief", 1, "The Candle Thief (south-east)"]
		],
		[
			"Two of them keep this cocoon shut. The Dame up in the loft, oldest moth there ever was.",
			"She sheds dust that puts you to sleep standing. And down in the wick room, the Thief.",
			"Took my mother's candle, my mother's mother's. Open either and the inner skin will give.",
		],
		[
			"The Moth Loft is north-west, over the Dust Loft. The Wick Room is south-east, past the looms.",
		],
		[
			"Both! Then the skin is soft as a sleeve. ...You brought the candle back. You didn't have to.",
		],
		1550,
		5400,
		ItemData.Rarity.EPIC,
	],
	&"chrysalis_3_unhatched":
	[
		"The Second Sun",
		[&"chrysalis_2_old"],
		[[KILL, &"the_unhatched", 1, "The Unhatched put out"]],
		[
			"In the middle, where the warm comes from, the moths are hatching a sun. A new one, their own.",
			"We thought it was lovely. We moved closer every winter. Then it started to look back.",
			"It isn't a sun. It's hungry and bright and it has never been told no. Tell it.",
		],
		[
			"Down through the Soft Floor, past the inner skin. When it opens, don't look straight at it.",
		],
		[
			"Dark again. Proper dark, the kind you can sleep in. I'd forgotten I missed it.",
			"Take this. We'll light the wicks ourselves from now on, one at a time, like people.",
		],
		2000,
		7000,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Wickmistress Orla Snuff")


func build_enemies() -> void:
	_pattern(
		"thief_wicks",
		{
			"count": 3,
			"spread_degrees": 22.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 162.0,
			"damage": 15,
			"windup": 0.45
		}
	)
	_pattern(
		"reader_scales",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 128.0,
			"damage": 15
		}
	)
	_pattern(
		"reader_dustfall",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 15.0,
			"speed": 78.0,
			"damage": 17
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 4)


func build_bosses() -> void:
	_dustwing()
	_thief()
	_unhatched()


## The oldest moth in the wood, grey to the tips. She has been to the moon and back, she says.
func _dustwing() -> void:
	var boss: BossData = _tier_4_boss(&"dame_dustwing", "Dame Dustwing", 56000, 18, 40.0)
	boss.stats.attack = 11
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "hazard"]),
		PackedStringArray(["summon", "spiral", "fan", "hazard", "ring"]),
		PackedStringArray(["spiral", "hazard", "ring", "summon", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"dustwing_scales",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 124.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"dustwing_storm",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 9.0,
			"speed": 76.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"dustwing_flutter",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 16.0,
			"speed": 82.0,
			"damage": 15
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 38
	boss.charge_speed = 280.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.summon_scene = "res://src/entities/enemies/glowgrub.tscn"
	boss.summon_count = 2
	boss.max_adds = 3
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.45
	boss.hazard_damage = 18
	boss.hazard_spread = 84.0
	boss.hazard_tint = DUST_TINT
	boss.hazard_region = DUST_ART
	_finish(boss)


## Long fingers, soft shoes, and a coat lined with every light anybody ever left alone.
func _thief() -> void:
	var boss: BossData = _tier_4_boss(&"candle_thief", "The Candle Thief", 52000, 14, 54.0)
	boss.stats.attack = 11
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["fan", "charge", "hazard", "slam", "charge"]),
		PackedStringArray(["charge", "hazard", "fan", "charge", "ring", "slam"]),
	]
	boss.phase_cooldowns = [1.25, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.25, 0.45]
	boss.fan_pattern = _pattern(
		"thief_handful",
		{
			"count": 5,
			"spread_degrees": 44.0,
			"waves": 3,
			"wave_delay": 0.22,
			"speed": 150.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"thief_coat",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 92.0,
			"damage": 15
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 36
	boss.slam_windup = 0.75
	boss.charge_speed = 340.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.5
	boss.charge_damage = 36
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.4
	boss.hazard_damage = 19
	boss.hazard_spread = 70.0
	boss.hazard_tint = WAX_TINT
	boss.hazard_region = WAX_ART
	_finish(boss)


## What the moths are making in the middle: a sun of their own, nearly ready, and wrong.
func _unhatched() -> void:
	var boss: BossData = _tier_4_boss(&"the_unhatched", "The Unhatched", 60000, 20, 24.0)
	boss.stats.attack = 11
	boss.gold_min = 420
	boss.gold_max = 640
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "fan", "hazard"]),
		PackedStringArray(["summon", "spiral", "hazard", "slam", "ring"]),
		PackedStringArray(["hazard", "ring", "charge", "spiral", "summon", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"unhatched_glare",
		{
			"count": 6,
			"spread_degrees": 66.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 112.0,
			"damage": 14
		}
	)
	boss.ring_pattern = _pattern(
		"unhatched_pulse",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 68.0,
			"damage": 14
		}
	)
	boss.spiral_pattern = _pattern(
		"unhatched_corona",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 76.0,
			"damage": 14
		}
	)
	boss.slam_radius = 58.0
	boss.slam_damage = 38
	boss.slam_windup = 0.9
	boss.charge_speed = 230.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 34
	boss.summon_scene = "res://src/entities/enemies/glowgrub.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 19
	boss.hazard_spread = 80.0
	boss.hazard_tint = DAWN_TINT
	boss.hazard_region = WAX_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"chrysalis_trader",
		"Tallow's Ends",
		"Candle ends, wick ends, the ends of things. Light by the inch, and it's all inches.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 4)
