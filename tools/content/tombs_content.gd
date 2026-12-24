extends "res://tools/content/dungeon_content.gd"
## The Hourglass Tombs' own content for tools/build_content.gd: the dead king's guard,
## archers and priests, the scarabs and the urns they nest in, its four bosses with
## their attack patterns, Spadewell's shop and Surveyor Amara's quests. Items:
## tombs_items.gd; the map: tombs_layout.gd.
##
## Balance: for levels 13-14 in rare and epic gear of the Amberlands. A lieutenant is
## meant to take about a minute, the King of Hours nearly two.

const LEVELS: Dictionary[StringName, int] = {
	&"tomb_guard": 13,
	&"scarab": 13,
	&"dust_archer": 13,
	&"hour_priest": 13,
	&"scarab_urn": 13,
	&"sunroller": 13,
	&"glasswright": 13,
	&"wrapped_captain": 13,
	&"king_of_hours": 14,
}
const SHOP: Array[StringName] = [&"superior_potion", &"noonfire_elixir", &"palmheart_cordial"]
const ENEMIES: Dictionary[StringName, Array] = {
	&"tomb_guard":
	[
		"Tomb Guard",
		31,
		{&"attack": 16, &"defense": 9, &"move_speed": 54.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 240.0,
			"attack_range": 64.0,
			"attack_cooldown": 1.2
		},
		[10, 20, 0.5],
		[13, {&"iron_ore": 2}],
	],
	&"scarab":
	[
		"Scarab",
		22,
		{&"attack": 12, &"defense": 6, &"move_speed": 78.0},
		{"aggro_range": 130.0, "leash_range": 250.0, "attack_range": 56.0, "attack_cooldown": 1.1},
		[3, 8, 0.3],
		[18, {&"raw_amber": 1}],
	],
	&"dust_archer":
	[
		"Dust Archer",
		30,
		{&"attack": 5, &"defense": 4, &"move_speed": 50.0},
		{
			"aggro_range": 170.0,
			"leash_range": 270.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.3,
			"preferred_distance": 110.0
		},
		[9, 18, 0.5],
		[14, {}],
	],
	&"hour_priest":
	[
		"Hour Priest",
		34,
		{&"attack": 6, &"defense": 5, &"move_speed": 36.0},
		{
			"aggro_range": 155.0,
			"leash_range": 250.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 100.0
		},
		[13, 26, 0.6],
		[12, {&"spirit_shard": 2}],
	],
	&"scarab_urn":
	[
		"Rattling Urn",
		32,
		{&"defense": 7},
		{"aggro_range": 150.0},
		[8, 16, 0.6],
		[10, {&"raw_amber": 2}],
	],
}
const SAND_TINT: Color = Color(1.0, 0.8, 0.35)
const GLASS_TINT: Color = Color(1.0, 0.5, 0.25)
## Atlas region of the sand that bursts up under the King's visitors.
const SAND_ART: Rect2 = Rect2(96, 1888, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"tombs_1_jars":
	[
		"Handle With Care",
		[],
		[
			[KILL, &"scarab_urn", 4, "Rattling urns broken"],
			[KILL, &"tomb_guard", 6, "Tomb guards laid to rest"]
		],
		[
			"Rule one of digging: nothing in a tomb should rattle.",
			"The jar galleries, west. Break every urn that does. I will file it under accidents.",
			"And the guards have started walking their rounds again. Please make them stop.",
		],
		["Urns in the galleries to the west, guards north of them."],
		["Four urns, broken by falling rocks. Tragic. Here is your share of the tragedy."],
		160,
		900,
		ItemData.Rarity.RARE,
	],
	&"tombs_2_company":
	[
		"The King's Company",
		[&"tombs_1_jars"],
		[
			[KILL, &"sunroller", 1, "The Sunroller (south-west)"],
			[KILL, &"wrapped_captain", 1, "The Wrapped Captain (north-west)"],
			[KILL, &"glasswright", 1, "The Glasswright (north-east)"],
		],
		[
			"I can read the dial gate now. It wants two of three seals broken. I'd like all three.",
			"A beetle that pushes his sun. A captain who guards his door. A master who blew his glass.",
			"Each of them holds a little of his time. Take it back.",
		],
		["Beetle south-west, captain north-west, glass north-east. Any order."],
		["The dial moved. Lio fainted. This is the best week of my life."],
		240,
		1400,
		ItemData.Rarity.EPIC,
	],
	&"tombs_3_king":
	[
		"Until He Has Finished",
		[&"tombs_2_company"],
		[[KILL, &"king_of_hours", 1, "The King of Hours"]],
		[
			"He had an hourglass made with every hour he had left in it, and had it put in his chest.",
			"Then he lay down, so none of it would run out.",
			"It is not stealing if you only turn it over.",
		],
		["North, through the dial gate. He has all the time in the world. Take some."],
		[
			"Listen. No, exactly. Nothing is ticking.",
			"I'll put your name on the map. Small, but on the good side.",
		],
		340,
		2000,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Surveyor Amara")


func build_enemies() -> void:
	_pattern(
		"archer_volley",
		{
			"count": 3,
			"spread_degrees": 18.0,
			"speed": 170.0,
			"damage": 10,
			"windup": 0.5,
			"lifetime": 1.4
		}
	)
	_pattern(
		"priest_ring",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.36,
			"rotation_per_wave_degrees": 10.0,
			"speed": 72.0,
			"damage": 8
		}
	)
	_pattern(
		"priest_minutes", {"count": 1, "waves": 6, "wave_delay": 0.13, "speed": 128.0, "damage": 8}
	)
	for id: StringName in ENEMIES:
		_amber_enemy(id, ENEMIES[id])


func build_bosses() -> void:
	_beetle()
	_glass()
	_captain()
	_king()


## Lowers its horn and comes; what it can't reach, the little sun burns.
func _beetle() -> void:
	var boss: BossData = _amber_boss(&"sunroller", "The Sunroller", 9400, 13, 46.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam", "charge"]),
		PackedStringArray(["charge", "charge", "ring", "slam", "summon"]),
		PackedStringArray(["charge", "charge", "ring", "charge", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.2, 0.95, 0.72]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"sunroller_flare",
		{"count": 7, "spread_degrees": 70.0, "waves": 2, "speed": 110.0, "damage": 9}
	)
	boss.ring_pattern = _pattern(
		"sunroller_ring",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.45,
			"rotation_per_wave_degrees": 10.0,
			"speed": 74.0,
			"damage": 9
		}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 20
	boss.slam_windup = 0.75
	boss.charge_speed = 300.0
	boss.charge_windup = 0.55
	boss.charge_time = 0.5
	boss.charge_damage = 18
	boss.summon_scene = "res://src/entities/enemies/scarab.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	_finish(boss)


## Never where you aimed: throws shards, melts the floor and steps through the air.
func _glass() -> void:
	var boss: BossData = _amber_boss(&"glasswright", "The Glasswright", 9600, 7, 30.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "blink", "fan"]),
		PackedStringArray(["blink", "fan", "hazard", "spiral", "fan"]),
		PackedStringArray(["blink", "spiral", "hazard", "blink", "ring", "fan"]),
	]
	boss.phase_cooldowns = [1.15, 0.95, 0.75]
	boss.phase_speed_bonus = [0.0, 0.0, 0.2]
	boss.fan_pattern = _pattern(
		"glass_shards",
		{
			"count": 5,
			"spread_degrees": 40.0,
			"waves": 3,
			"wave_delay": 0.2,
			"speed": 124.0,
			"damage": 9
		}
	)
	boss.ring_pattern = _pattern(
		"glass_burst",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 11.25,
			"speed": 70.0,
			"damage": 9
		}
	)
	boss.spiral_pattern = _pattern(
		"glass_spiral",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 14.0,
			"speed": 76.0,
			"damage": 9
		}
	)
	boss.hazard_count = 5
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 3.5
	boss.hazard_damage = 11
	boss.hazard_spread = 74.0
	boss.hazard_tint = GLASS_TINT
	boss.blink_distance = 95.0
	_finish(boss)


## A swordsman: every blow is announced, and the linen gets there first.
func _captain() -> void:
	var boss: BossData = _amber_boss(&"wrapped_captain", "The Wrapped Captain", 9400, 11, 56.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["slam", "charge", "fan", "slam"]),
		PackedStringArray(["blink", "slam", "charge", "summon", "fan"]),
		PackedStringArray(["blink", "slam", "charge", "blink", "charge", "ring"]),
	]
	boss.phase_cooldowns = [1.15, 0.95, 0.7]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"captain_crescent", {"count": 9, "spread_degrees": 96.0, "speed": 116.0, "damage": 10}
	)
	boss.ring_pattern = _pattern(
		"captain_ring",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 11.25,
			"speed": 82.0,
			"damage": 9
		}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 21
	boss.slam_windup = 0.7
	boss.charge_speed = 280.0
	boss.charge_windup = 0.5
	boss.charge_time = 0.45
	boss.charge_damage = 18
	boss.summon_scene = "res://src/entities/enemies/tomb_guard.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.blink_distance = 58.0
	_finish(boss)


## Twelve rays, a floor that runs like sand, and no hurry at all until the end.
func _king() -> void:
	var boss: BossData = _amber_boss(&"king_of_hours", "The King of Hours", 15000, 7, 32.0)
	boss.xp = 1050
	boss.gold_min = 180
	boss.gold_max = 300
	boss.phase_thresholds = [0.7, 0.4, 0.15]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "slam", "fan"]),
		PackedStringArray(["summon", "hazard", "spiral", "slam", "fan", "ring"]),
		PackedStringArray(["blink", "hazard", "spiral", "charge", "ring", "slam"]),
		PackedStringArray(["blink", "spiral", "hazard", "blink", "ring", "slam", "charge"]),
	]
	boss.phase_cooldowns = [1.45, 1.25, 1.05, 0.8]
	boss.phase_speed_bonus = [0.0, 0.0, 0.3, 0.7]
	boss.fan_pattern = _pattern(
		"king_minutes",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 4,
			"wave_delay": 0.22,
			"speed": 106.0,
			"damage": 5
		}
	)
	boss.ring_pattern = _pattern(
		"king_dial",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 6.0,
			"speed": 68.0,
			"damage": 5
		}
	)
	boss.spiral_pattern = _pattern(
		"king_hands",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.1,
			"rotation_per_wave_degrees": 11.0,
			"speed": 74.0,
			"damage": 5
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 18
	boss.slam_windup = 0.85
	boss.charge_speed = 240.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 15
	boss.summon_scene = "res://src/entities/enemies/tomb_guard.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.8
	boss.hazard_slow = 0.35
	boss.hazard_damage = 9
	boss.hazard_spread = 80.0
	boss.hazard_tint = SAND_TINT
	boss.hazard_region = SAND_ART
	boss.blink_distance = 85.0
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"tombs_trader",
		"Halfprice Relics",
		"Half price! Because it's half of a thing. Usually the top half.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_amber_quest(id, QUESTS[id])
