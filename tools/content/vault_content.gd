extends "res://tools/content/dungeon_content.gd"
## The Rootvault's own content for tools/build_content.gd: copper sentries, coilbacks,
## stormwicks, knotlings and the spark knots they drop from, its four bosses with
## their attack patterns, Earthing's shop and Grounder Maeve's quests. Items:
## vault_items.gd; the map: vault_layout.gd.
##
## Balance: for levels 15-16 in rare and epic gear of tier 2, one step past the
## Hourglass Tombs. The bots take 15 to 40 s for a lieutenant and 20 to 75 s for
## the Taproot.

const LEVELS: Dictionary[StringName, int] = {
	&"copper_sentry": 15,
	&"coilback": 15,
	&"stormwick": 15,
	&"knotling": 15,
	&"spark_knot": 15,
	&"lockkeeper": 15,
	&"mother_static": 15,
	&"twice_struck": 15,
	&"taproot": 16,
}
const SHOP: Array[StringName] = [&"superior_potion", &"noonfire_elixir", &"palmheart_cordial"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"copper_sentry":
	[
		"Copper Sentry",
		36,
		{&"attack": 18, &"defense": 11, &"move_speed": 46.0},
		{
			"steady": true,
			"aggro_range": 125.0,
			"leash_range": 240.0,
			"attack_range": 66.0,
			"attack_cooldown": 1.4
		},
		[12, 24, 0.5],
		[13, {&"iron_ore": 2, &"red_gold_ore": 1}],
	],
	&"coilback":
	[
		"Coilback",
		35,
		{&"attack": 6, &"defense": 7, &"move_speed": 44.0},
		{
			"aggro_range": 165.0,
			"leash_range": 260.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 106.0
		},
		[11, 22, 0.5],
		[14, {&"stormroot": 1}],
	],
	&"stormwick":
	[
		"Stormwick",
		39,
		{&"attack": 7, &"defense": 5, &"move_speed": 44.0},
		{
			"aggro_range": 155.0,
			"leash_range": 250.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 100.0
		},
		[15, 30, 0.6],
		[12, {&"spirit_shard": 2}],
	],
	&"knotling":
	[
		"Knotling",
		25,
		{&"attack": 14, &"defense": 6, &"move_speed": 72.0},
		{"aggro_range": 130.0, "leash_range": 250.0, "attack_range": 66.0, "attack_cooldown": 1.2},
		[4, 9, 0.3],
		[18, {&"stormroot": 1}],
	],
	&"spark_knot":
	[
		"Spark Knot",
		36,
		{&"defense": 7},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"stormroot": 2}],
	],
}
const SPARK_TINT: Color = Color(0.5, 0.82, 1.0)
const ROOT_TINT: Color = Color(0.85, 0.62, 0.42)
## Atlas region of the roots that come up under the Taproot's visitors.
const SPIKE_ART: Rect2 = Rect2(96, 3712, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"vault_1_knots":
	[
		"Loose Wiring",
		[],
		[
			[KILL, &"spark_knot", 4, "Spark knots cut out"],
			[KILL, &"copper_sentry", 6, "Copper sentries stopped"]
		],
		[
			"First rule: if a root hums, leave it. Second rule: if it stops humming, run.",
			"There are knots in the galleries, up north, where the roots cross. They spit things.",
			"Cut out four, and quiet the sentries. They still ask for a ticket. Nobody has a ticket.",
		],
		["Knots in the Root Galleries and the Rod Garden. Sentries wherever there's a door."],
		["I felt that in my fillings. In a good way. Take this, it's been tested. Mostly on Fuse."],
		200,
		1150,
		ItemData.Rarity.RARE,
	],
	&"vault_2_charge":
	[
		"Three Bad Connections",
		[&"vault_1_knots"],
		[
			[KILL, &"lockkeeper", 1, "The Lockkeeper (north)"],
			[KILL, &"mother_static", 1, "Mother Static (east)"],
			[KILL, &"twice_struck", 1, "Ashlar the Twice-Struck (north-east)"],
		],
		[
			"The big root drinks through three things, and each of them thinks it's in charge.",
			"The Lockkeeper guards a room that's been empty since the flood. Don't tell it.",
			"The toad sat in the engine till she was the engine. And Ashlar. Ashlar was a friend.",
		],
		["Lockkeeper north, Ashlar north-east, the toad east. Any two will open the middle."],
		["He's down? He's really down? ... Good. He'd have hated what he was doing to the roof."],
		300,
		1700,
		ItemData.Rarity.EPIC,
	],
	&"vault_3_taproot":
	[
		"Off at the Root",
		[&"vault_2_charge"],
		[[KILL, &"taproot", 1, "The Taproot put out"]],
		[
			"The city kept every storm it ever caught, in jars, in the middle, under the best lock.",
			"One root got in. It had one drink. You'll have noticed the weather since.",
			"Go in from the Tumbler Halls and cut it off. Not at the top. At the eye.",
		],
		["In by the Tumbler Halls, through the vault door. Aim for the eye."],
		[
			"Do you hear that? Rain. Just rain! No drums in it at all.",
			"Up in Rodwatch they'll be standing outside with their hats off. Go and stand with them.",
		],
		400,
		2400,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Grounder Maeve")


func build_enemies() -> void:
	_pattern(
		"coil_arcs",
		{"count": 3, "spread_degrees": 26.0, "speed": 132.0, "damage": 11, "windup": 0.5}
	)
	_pattern(
		"wick_flicker",
		{
			"count": 2,
			"spread_degrees": 16.0,
			"waves": 3,
			"wave_delay": 0.18,
			"speed": 122.0,
			"damage": 9
		}
	)
	_pattern(
		"wick_surge",
		{
			"count": 7,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.26,
			"rotation_per_wave_degrees": 13.0,
			"speed": 76.0,
			"damage": 9
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id])


func build_bosses() -> void:
	_lockkeeper()
	_mother()
	_ashlar()
	_taproot()


## A strongbox with legs. Slow until it decides you are a burglar.
func _lockkeeper() -> void:
	var boss: BossData = _tier_2_boss(&"lockkeeper", "The Lockkeeper", 11200, 14, 38.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "charge"]),
		PackedStringArray(["slam", "charge", "ring", "slam", "fan"]),
		PackedStringArray(["charge", "slam", "hazard", "charge", "ring", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.85]
	boss.phase_speed_bonus = [0.0, 0.2, 0.45]
	boss.fan_pattern = _pattern(
		"lock_rivets",
		{"count": 7, "spread_degrees": 64.0, "waves": 2, "speed": 118.0, "damage": 10}
	)
	boss.ring_pattern = _pattern(
		"lock_tumblers",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 11.0,
			"speed": 70.0,
			"damage": 10
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 23
	boss.slam_windup = 0.8
	boss.charge_speed = 240.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.55
	boss.charge_damage = 20
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 0.8
	boss.hazard_damage = 15
	boss.hazard_spread = 64.0
	boss.hazard_tint = SPARK_TINT
	_finish(boss)


## She hops, she lands, and then the floor finds out what she had for dinner.
func _mother() -> void:
	var boss: BossData = _tier_2_boss(&"mother_static", "Mother Static", 9200, 8, 34.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["slam", "ring", "fan"]),
		PackedStringArray(["spiral", "slam", "hazard", "ring", "fan"]),
		PackedStringArray(["charge", "ring", "spiral", "slam", "hazard", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.12, 0.3]
	boss.fan_pattern = _pattern(
		"mother_tongue",
		{
			"count": 5,
			"spread_degrees": 44.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 112.0,
			"damage": 6
		}
	)
	boss.ring_pattern = _pattern(
		"mother_discharge",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 70.0,
			"damage": 6
		}
	)
	boss.spiral_pattern = _pattern(
		"mother_dynamo",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 74.0,
			"damage": 6
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 18
	boss.slam_windup = 0.85
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 19
	boss.hazard_count = 4
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 1.8
	boss.hazard_damage = 9
	boss.hazard_spread = 72.0
	boss.hazard_tint = SPARK_TINT
	_finish(boss)


## The third strike is for you.
func _ashlar() -> void:
	var boss: BossData = _tier_2_boss(&"twice_struck", "Ashlar the Twice-Struck", 10600, 8, 50.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "charge"]),
		PackedStringArray(["spiral", "charge", "fan", "hazard", "slam"]),
		PackedStringArray(["charge", "fan", "charge", "spiral", "hazard", "slam"]),
	]
	boss.phase_cooldowns = [1.25, 1.0, 0.8]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"ashlar_fork",
		{
			"count": 5,
			"spread_degrees": 40.0,
			"waves": 3,
			"wave_delay": 0.22,
			"speed": 126.0,
			"damage": 10
		}
	)
	boss.spiral_pattern = _pattern(
		"ashlar_storm",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": -14.0,
			"speed": 78.0,
			"damage": 9
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 21
	boss.slam_windup = 0.75
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.42
	boss.charge_damage = 18
	boss.hazard_count = 5
	boss.hazard_radius = 21.0
	boss.hazard_lasts = 0.8
	boss.hazard_damage = 15
	boss.hazard_spread = 70.0
	boss.hazard_tint = SPARK_TINT
	_finish(boss)


## The root of the whole jungle's bad weather. It hardly moves. The floor does.
func _taproot() -> void:
	var boss: BossData = _tier_2_boss(&"taproot", "The Taproot", 13200, 9, 18.0)
	boss.xp = 1350
	boss.gold_min = 220
	boss.gold_max = 360
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "slam", "ring"]),
		PackedStringArray(["summon", "hazard", "spiral", "slam", "fan"]),
		PackedStringArray(["hazard", "ring", "slam", "summon", "spiral", "fan"]),
	]
	boss.phase_cooldowns = [1.45, 1.25, 1.05]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"taproot_bolts",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 112.0,
			"damage": 5
		}
	)
	boss.ring_pattern = _pattern(
		"taproot_thunder",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 9.0,
			"speed": 66.0,
			"damage": 5
		}
	)
	boss.spiral_pattern = _pattern(
		"taproot_gaze",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 12,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 11.0,
			"speed": 72.0,
			"damage": 5
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 18
	boss.slam_windup = 0.9
	boss.summon_scene = "res://src/entities/enemies/knotling.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 9
	boss.hazard_spread = 78.0
	boss.hazard_tint = ROOT_TINT
	boss.hazard_region = SPIKE_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"vault_trader",
		"Ansel's Odds and Ohms",
		"Everything's earthed. Put your money on the wooden plate, please, not in my hand.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id])
