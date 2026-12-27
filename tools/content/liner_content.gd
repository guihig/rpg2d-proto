extends "res://tools/content/dungeon_content.gd"
## The Unsinkable's own content for tools/build_content.gd: drowned stokers, night
## stewards, bandsmen, ship's rats and the trunks they nest in, its three bosses with
## their attack patterns, Steerage's shop and Bridey's quests. Items: liner_items.gd;
## the map: liner_layout.gd.
##
## Balance: the first dungeon of tier 4, for levels 25-26 in the best of tier 3 or what
## Wreckwall drops.

const LEVELS: Dictionary[StringName, int] = {
	&"drowned_stoker": 25,
	&"night_steward": 25,
	&"bandsman": 25,
	&"ships_rat": 25,
	&"rat_trunk": 25,
	&"old_clinker": 25,
	&"madame_encore": 25,
	&"captain_who_stayed": 26,
}
const SHOP: Array[StringName] = [&"pearl_cordial", &"deepwater_elixir", &"brine_tonic"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"drowned_stoker":
	[
		"Drowned Stoker",
		80,
		{&"attack": 43, &"defense": 24, &"move_speed": 43.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.5
		},
		[32, 60, 0.55],
		[12, {&"tideiron_ore": 2, &"coal": 2}],
	],
	&"night_steward":
	[
		"Night Steward",
		72,
		{&"attack": 16, &"defense": 12, &"move_speed": 50.0},
		{
			"aggro_range": 166.0,
			"leash_range": 261.0,
			"attack_range": 153.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 106.0
		},
		[30, 58, 0.6],
		[13, {&"reefbloom": 1, &"spider_silk": 1}],
	],
	&"bandsman":
	[
		"Bandsman",
		76,
		{&"attack": 15, &"defense": 11, &"move_speed": 43.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[34, 62, 0.65],
		[11, {&"spirit_shard": 2, &"nacre_lily": 1}],
	],
	&"ships_rat":
	[
		"Ship's Rat",
		49,
		{&"attack": 32, &"defense": 13, &"move_speed": 82.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[8, 20, 0.3],
		[18, {&"spider_silk": 1}],
	],
	&"rat_trunk":
	[
		"Gnawed Trunk",
		70,
		{&"defense": 13},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"tideiron_ore": 2}],
	],
}
const COAL_TINT: Color = Color(1.0, 0.72, 0.45)
const TEAR_TINT: Color = Color(0.7, 0.85, 1.0)
const SEA_TINT: Color = Color(0.45, 0.75, 0.95)
## Atlas region of the coals that fall out of the fire.
const COALS_ART: Rect2 = Rect2(64, 6128, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"liner_1_trunks":
	[
		"Unaccompanied Luggage",
		[],
		[
			[KILL, &"rat_trunk", 4, "Gnawed trunks thrown out"],
			[KILL, &"drowned_stoker", 6, "Stokers relieved of their shift"]
		],
		[
			"Mind the step, it's new. Are you off the relief boat? Is there a relief boat?",
			"They told us to stay below till we were called. Well, we stayed. Nobody called.",
			"And there's rats in the first-class luggage. Throw out four trunks. Send some stokers to bed.",
		],
		[
			"The trunks are in the hold, on the promenade, by the grand stair. You'll hear the gnawing.",
		],
		[
			"Wearing what? Little sweaters? Who's *knitting* for them? ...Oh. Oh, it's Gran, isn't it.",
		],
		1050,
		3500,
		ItemData.Rarity.RARE,
	],
	&"liner_2_shift":
	[
		"Below and Above",
		[&"liner_1_trunks"],
		[
			[KILL, &"old_clinker", 1, "Old Clinker (north-west)"],
			[KILL, &"madame_encore", 1, "Madame Encore (north-east)"]
		],
		[
			"The ship thinks it's still going. That's the chief stoker's fault, he won't let the fires out.",
			"And Madame up in the ballroom has been on the last verse since Tuesday. Some Tuesday.",
			"Stop the one or the other and the bridge door ought to give. Stop both and I might sleep.",
		],
		[
			"The boiler room is north-west, past the hold. The ballroom's north-east, up the promenade.",
		],
		[
			"Listen. No, listen! Nothing! I'd forgotten what the water sounds like.",
		],
		1400,
		4900,
		ItemData.Rarity.EPIC,
	],
	&"liner_3_captain":
	[
		"Abandon Ship",
		[&"liner_2_shift"],
		[[KILL, &"captain_who_stayed", 1, "The Captain Who Stayed relieved"]],
		[
			"Captain Wick's alive, you say? In a boat, at Keelover? Then who have we been saluting?",
			"Because somebody's on that bridge. White gloves, good posture. He salutes back.",
			"He'll say she can't sink. Don't argue, it gives him strength. Just get him off the wheel.",
		],
		[
			"East, past the officers' deck, to the bridge. When he calls all hands, don't let him finish.",
		],
		[
			"An empty coat. Forty years of yes sir, no sir, to a coat. ...It *was* a very good coat.",
			"Right. Everybody up! We're forty years late, but we're going to be late *outside*.",
		],
		1850,
		6400,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Bridey Moss, third class")


func build_enemies() -> void:
	_pattern(
		"steward_plates",
		{
			"count": 3,
			"spread_degrees": 26.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 160.0,
			"damage": 15,
			"windup": 0.45
		}
	)
	_pattern(
		"bandsman_toot",
		{
			"count": 3,
			"spread_degrees": 28.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 126.0,
			"damage": 14
		}
	)
	_pattern(
		"bandsman_waltz",
		{
			"count": 3,
			"spread_degrees": 360.0,
			"waves": 9,
			"wave_delay": 0.16,
			"rotation_per_wave_degrees": 20.0,
			"speed": 80.0,
			"damage": 15
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 4)


func build_bosses() -> void:
	_clinker()
	_encore()
	_captain()


## They told him to keep the steam up. The sea came in, and he kept the steam up.
func _clinker() -> void:
	var boss: BossData = _tier_4_boss(&"old_clinker", "Old Clinker", 54000, 17, 34.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "slam"]),
		PackedStringArray(["hazard", "slam", "charge", "fan", "slam"]),
		PackedStringArray(["charge", "hazard", "ring", "slam", "charge", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"clinker_shovelful",
		{
			"count": 6,
			"spread_degrees": 52.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 132.0,
			"damage": 14
		}
	)
	boss.ring_pattern = _pattern(
		"clinker_blowback",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 10.0,
			"speed": 78.0,
			"damage": 14
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 45
	boss.slam_windup = 0.85
	boss.charge_speed = 265.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.5
	boss.charge_damage = 41
	boss.hazard_count = 6
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 18
	boss.hazard_spread = 76.0
	boss.hazard_tint = COAL_TINT
	boss.hazard_region = COALS_ART
	_finish(boss)


## She was in the middle of a song. She will take it from the top.
func _encore() -> void:
	var boss: BossData = _tier_4_boss(&"madame_encore", "Madame Encore", 50000, 14, 38.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "slam"]),
		PackedStringArray(["spiral", "hazard", "fan", "ring"]),
		PackedStringArray(["spiral", "ring", "hazard", "slam", "spiral", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"encore_verse",
		{
			"count": 5,
			"spread_degrees": 48.0,
			"waves": 4,
			"wave_delay": 0.22,
			"speed": 128.0,
			"damage": 13
		}
	)
	boss.ring_pattern = _pattern(
		"encore_chorus",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 9.0,
			"speed": 76.0,
			"damage": 13
		}
	)
	boss.spiral_pattern = _pattern(
		"encore_trill",
		{
			"count": 3,
			"spread_degrees": 360.0,
			"waves": 24,
			"wave_delay": 0.09,
			"rotation_per_wave_degrees": 13.0,
			"speed": 84.0,
			"damage": 13
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 41
	boss.slam_windup = 0.8
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 3.0
	boss.hazard_slow = 0.4
	boss.hazard_damage = 16
	boss.hazard_spread = 74.0
	boss.hazard_tint = TEAR_TINT
	_finish(boss)


## The captain walked away. The uniform would not hear of it.
func _captain() -> void:
	var boss: BossData = _tier_4_boss(
		&"captain_who_stayed", "The Captain Who Stayed", 66000, 16, 36.0
	)
	boss.xp = 2500
	boss.gold_min = 420
	boss.gold_max = 660
	boss.phase_thresholds = [0.7, 0.4, 0.15]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["summon", "charge", "fan", "slam", "ring"]),
		PackedStringArray(["hazard", "spiral", "charge", "ring", "slam", "fan"]),
		PackedStringArray(["spiral", "hazard", "ring", "charge", "slam", "summon"]),
	]
	boss.phase_cooldowns = [1.4, 1.25, 1.1, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3, 0.45]
	boss.fan_pattern = _pattern(
		"captain_orders",
		{
			"count": 5,
			"spread_degrees": 44.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 130.0,
			"damage": 13
		}
	)
	boss.ring_pattern = _pattern(
		"captain_buoys",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 11.0,
			"speed": 72.0,
			"damage": 13
		}
	)
	boss.spiral_pattern = _pattern(
		"captain_hard_over",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 78.0,
			"damage": 12
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 45
	boss.slam_windup = 0.9
	boss.charge_speed = 290.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.48
	boss.charge_damage = 41
	boss.summon_scene = "res://src/entities/enemies/ships_rat.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 25.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 17
	boss.hazard_spread = 78.0
	boss.hazard_tint = SEA_TINT
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"liner_trader",
		"The Third-Class Bar",
		"It's on the house. The house is on the sea bed. So, cash.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 4)
