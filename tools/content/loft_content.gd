extends "res://tools/content/dungeon_content.gd"
## The Stormloft's own content for tools/build_content.gd: coil wardens, spark slingers,
## stormsingers, gustlets and the storm jars they get out of, its three bosses with their
## attack patterns, Wenna Strake's shop and Loftmaster Ivo Brand's quests. Items:
## loft_items.gd; the map: loft_layout.gd.
##
## Balance: the Skyfold's first dungeon, for levels 42-43, the first with tier 6 gear: the
## Marrow Well's numbers seven levels up (x1.04 a level), bosses' life x1.35.

const LEVELS: Dictionary[StringName, int] = {
	&"coil_warden": 42,
	&"spark_slinger": 42,
	&"stormsinger": 42,
	&"gustlet": 42,
	&"storm_jar": 42,
	&"jarred_gale": 42,
	&"thunder_ram": 42,
	&"the_bolt": 43,
}
const SHOP: Array[StringName] = [&"marrow_tonic", &"cloud_tonic", &"sunlit_draught"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"coil_warden":
	[
		"Coil Warden",
		112,
		{&"attack": 75, &"defense": 43, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[62, 112, 0.55],
		[12, {&"skystone": 1, &"zephyrite_ore": 1}],
	],
	&"spark_slinger":
	[
		"Spark Slinger",
		100,
		{&"attack": 29, &"defense": 21, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[62, 112, 0.65],
		[13, {&"stormcap": 1, &"skystone": 1}],
	],
	&"stormsinger":
	[
		"Stormsinger",
		104,
		{&"attack": 28, &"defense": 20, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[65, 114, 0.6],
		[11, {&"windglass": 1, &"stormcap": 1}],
	],
	&"gustlet":
	[
		"Gustlet",
		68,
		{&"attack": 57, &"defense": 22, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[17, 39, 0.3],
		[18, {&"windglass": 1}],
	],
	&"storm_jar":
	[
		"Storm Jar",
		96,
		{&"defense": 24},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"windglass": 2, &"skystone": 1}],
	],
}
const STATIC_TINT: Color = Color(0.62, 0.82, 1.0)
const GUST_TINT: Color = Color(0.86, 0.96, 1.0)
## Atlas regions of the static that crawls over the boards and the gusts that spin on them.
const STATIC_ART: Rect2 = Rect2(320, 3152, 32, 32)
const GUST_ART: Rect2 = Rect2(352, 3152, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"loft_1_jars":
	[
		"Loose Weather",
		[],
		[
			[KILL, &"storm_jar", 4, "Cracked storm jars broken"],
			[KILL, &"gustlet", 10, "Gustlets caught"]
		],
		[
			"We catch storms up here. Bottle them, keep them, let them out on the dry farms below.",
			"But the jars are old and some have cracked. What gets out comes out small and mean.",
			"Break four cracked jars and catch ten gustlets. Then we can work the racks again.",
		],
		[
			"The cracked jars are in the Jar Racks, west, and the Wind Gallery, east, and further up.",
		],
		[
			"Ten! Kip keeps a jar for the ones she catches. It is getting rather full.",
		],
		2600,
		9000,
		ItemData.Rarity.RARE,
	],
	&"loft_2_two":
	[
		"Two Bad Storms",
		[&"loft_1_jars"],
		[
			[KILL, &"jarred_gale", 1, "The Jarred Gale (up the west side)"],
			[KILL, &"thunder_ram", 1, "The Thunder Ram (up the east side)"]
		],
		[
			"Two things are keeping us off the top of the rod. The Gale is in the biggest jar we have.",
			"The Ram was a goat. Lightning made it something else. It charges anything that moves.",
			"Settle either one and the Copper Door can open. Both, and I'll buy you a jar of sunshine.",
		],
		[
			"The Gale is up the west side, past the Open Floor; the Ram up the east, past the Rafters.",
		],
		[
			"Quiet up there. You can hear the rod singing again. That's how it should sound.",
		],
		3300,
		11600,
		ItemData.Rarity.EPIC,
	],
	&"loft_3_bolt":
	[
		"Grounding",
		[&"loft_2_two"],
		[[KILL, &"the_bolt", 1, "The Bolt That Stayed grounded"]],
		[
			"A rod is meant to take the lightning down to the ground. That's all it is for.",
			"One bolt never went. It stayed at the top in the coil cage, and every storm feeds it.",
			"Ground it. Then the rod works again, and the Stair stops getting struck every night.",
		],
		[
			"Through the Copper Door, past the Catwalk, up to the Top of the Rod.",
		],
		[
			"I felt it go. Down the rod and into the sea, every bit of it. Thank you.",
			"Take this. It was in the cage, where the bolt had been sitting all this time.",
		],
		4600,
		16000,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Loftmaster Ivo Brand")


func build_enemies() -> void:
	_pattern(
		"slinger_spark",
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
		"storm_hum",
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
		"singer_squall",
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
	_gale()
	_ram()
	_bolt()


## The biggest storm the rodkeepers ever caught, in the biggest jar they ever blew. The jar
## cracked a year ago, and the gale has been getting out of it a breath at a time: gustlets.
func _gale() -> void:
	var boss: BossData = _tier_6_boss(&"jarred_gale", "The Jarred Gale", 90400, 26, 26.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "hazard"]),
		PackedStringArray(["fan", "ring", "summon", "hazard", "slam", "spiral"]),
		PackedStringArray(["hazard", "spiral", "summon", "ring", "slam", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"gale_gust",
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
		"gale_burst",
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
		"gale_spin",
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
	boss.summon_scene = "res://src/entities/enemies/gustlet.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = STATIC_TINT
	boss.hazard_region = STATIC_ART
	_finish(boss)


## A storm goat that grazed too near the rod in a thunderstorm and took a bolt between the
## horns. It came down the stair afterwards made of cloud, and it has never stopped charging.
func _ram() -> void:
	var boss: BossData = _tier_6_boss(&"thunder_ram", "The Thunder Ram", 84100, 22, 42.0)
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
		"ram_horns",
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
		"ram_thunder",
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
		"ram_rumble",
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
	boss.hazard_tint = GUST_TINT
	boss.hazard_region = GUST_ART
	_finish(boss)


## A bolt of lightning that struck the rod and never went down it to the ground: it stayed at
## the top, in the cage of coils the rodkeepers built to hold it, and it has been thinking.
func _bolt() -> void:
	var boss: BossData = _tier_6_boss(&"the_bolt", "The Bolt That Stayed", 95400, 26, 26.0)
	boss.stats.attack = 12
	boss.gold_min = 980
	boss.gold_max = 1400
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["charge", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "charge", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25]
	boss.fan_pattern = _pattern(
		"bolt_forks",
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
		"bolt_flash",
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
		"bolt_arc",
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
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = STATIC_TINT
	boss.hazard_region = STATIC_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"loft_trader",
		"Strake's Jars & Tonics",
		"Tonics for the climb and jars for what you catch. Don't open the blue ones.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 6)
