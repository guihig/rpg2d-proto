extends "res://tools/content/dungeon_content.gd"
## Noonfall's own content for tools/build_content.gd: shard miners, glint slingers,
## sunwatchers, cinderlings and the glow seams they crawl out of, its four bosses with their
## attack patterns, Shardrest's shop and Forewoman Ada Glaze's quests. Items:
## noonfall_items.gd; the map: noonfall_layout.gd.
##
## Balance: the Duskmere's second dungeon, for levels 29-30 in tier 4 gear, a step past the
## Drain.

const LEVELS: Dictionary[StringName, int] = {
	&"shard_miner": 29,
	&"glint_slinger": 29,
	&"sunwatcher": 29,
	&"cinderling": 29,
	&"glow_seam": 29,
	&"the_gaffer": 29,
	&"lady_facet": 29,
	&"the_last_spark": 29,
	&"high_noon": 30,
}
const SHOP: Array[StringName] = [&"pearl_cordial", &"deepwater_elixir", &"wickwater"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"shard_miner":
	[
		"Shard Miner",
		98,
		{&"attack": 49, &"defense": 28, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[38, 70, 0.55],
		[12, {&"sunglass_shard": 2, &"nadir_ore": 1}],
	],
	&"glint_slinger":
	[
		"Glint Slinger",
		88,
		{&"attack": 19, &"defense": 13, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[38, 70, 0.65],
		[13, {&"sunglass_shard": 1, &"sunsplinter": 1}],
	],
	&"sunwatcher":
	[
		"Sunwatcher",
		92,
		{&"attack": 18, &"defense": 12, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[40, 72, 0.6],
		[11, {&"spirit_shard": 2, &"sunsplinter": 1}],
	],
	&"cinderling":
	[
		"Cinderling",
		60,
		{&"attack": 37, &"defense": 14, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[10, 24, 0.3],
		[18, {&"sunglass_shard": 1}],
	],
	&"glow_seam":
	[
		"Glow Seam",
		84,
		{&"defense": 15},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"sunglass_shard": 2, &"sunstone": 1}],
	],
}
const MOLTEN_TINT: Color = Color(1.0, 0.6, 0.3)
const PRISM_TINT: Color = Color(0.7, 0.95, 1.0)
const EMBER_TINT: Color = Color(1.0, 0.45, 0.25)
const NOON_TINT: Color = Color(1.0, 0.95, 0.65)
## Atlas regions of the molten glass and the sunspots that land on the floor.
const MOLTEN_ART: Rect2 = Rect2(64, 6896, 32, 32)
const SUNSPOT_ART: Rect2 = Rect2(96, 6896, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"noonfall_1_seams":
	[
		"Mind the Cracks",
		[],
		[
			[KILL, &"glow_seam", 4, "Glow seams stamped shut"],
			[KILL, &"cinderling", 10, "Cinderlings put out"]
		],
		[
			"Boots on? Good soles? Then you can stand in Shardrest. Anywhere else, don't stand still.",
			"The glass cracks and fire comes up through it. Little coals with legs, and hungry.",
			"Stamp four seams shut and put out ten of what comes out. Then we can dig again.",
		],
		[
			"The seams glow in the Glass Galleries, north, and all over the Cooling Floor.",
		],
		[
			"Ten! Your boots are smoking. That's normal. Mostly.",
		],
		1350,
		4700,
		ItemData.Rarity.RARE,
	],
	&"noonfall_2_three":
	[
		"Who Keeps the Crater",
		[&"noonfall_1_seams"],
		[
			[KILL, &"the_gaffer", 1, "The Gaffer (north-west)"],
			[KILL, &"lady_facet", 1, "Lady Facet (north-east)"],
			[KILL, &"the_last_spark", 1, "The Last Spark (south-east)"]
		],
		[
			"Three of them sit round the middle like the points of a crown. The Gaffer blows glass:",
			"bottles, bubbles, people, if they stand close. Lady Facet throws your light back at you.",
			"And the Last Spark runs and runs and never burns out. Two of them down and the rim cracks.",
		],
		[
			"The Gaffer's shop is north-west, Lady Facet's hall north-east, the kennel south-east.",
		],
		[
			"I heard the rim go from here. Like a bell dropped in a well. The middle's open.",
		],
		1800,
		6300,
		ItemData.Rarity.EPIC,
	],
	&"noonfall_3_noon":
	[
		"High Noon",
		[&"noonfall_2_three"],
		[[KILL, &"high_noon", 1, "High Noon set"]],
		[
			"When the sun broke, this piece came down here, burning. It's been burning ever since.",
			"We dig the cold glass off the edge and sell it for light. That's all Shardrest is.",
			"But it's woken up. It wants to go back up, and it wants to take the whole sky with it.",
		],
		[
			"Through the cracked rim, down to the bottom. Don't look at it. Hit it.",
		],
		[
			"It's cooling. Listen: it ticks, like a stove at night. We'll have glass for a hundred years.",
			"Here. Out of the first cold piece. It's still a little warm. It'll stay that way.",
		],
		2450,
		8700,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Forewoman Ada Glaze")


func build_enemies() -> void:
	_pattern(
		"slinger_glints",
		{
			"count": 3,
			"spread_degrees": 24.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 166.0,
			"damage": 16,
			"windup": 0.45
		}
	)
	_pattern(
		"watcher_rays",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 132.0,
			"damage": 16
		}
	)
	_pattern(
		"watcher_glare",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 18
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 4)


func build_bosses() -> void:
	_gaffer()
	_facet()
	_spark()
	_noon()


## The master of the furnace, who blew the first bottle out of the fallen sun and never stopped.
func _gaffer() -> void:
	var boss: BossData = _tier_4_boss(&"the_gaffer", "The Gaffer", 61000, 22, 30.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "hazard"]),
		PackedStringArray(["fan", "ring", "hazard", "slam", "spiral"]),
		PackedStringArray(["hazard", "spiral", "ring", "slam", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"gaffer_gather",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 130.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"gaffer_bubble",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 8.0,
			"speed": 72.0,
			"damage": 16
		}
	)
	boss.spiral_pattern = _pattern(
		"gaffer_spin",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 15.0,
			"speed": 80.0,
			"damage": 16
		}
	)
	boss.slam_radius = 56.0
	boss.slam_damage = 40
	boss.slam_windup = 0.85
	boss.charge_speed = 250.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 38
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 20
	boss.hazard_spread = 84.0
	boss.hazard_tint = MOLTEN_TINT
	boss.hazard_region = MOLTEN_ART
	_finish(boss)


## Cut from the clearest piece of the fall. Light goes into her white and comes out sharp.
func _facet() -> void:
	var boss: BossData = _tier_4_boss(&"lady_facet", "Lady Facet", 57000, 18, 44.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "spiral", "ring"]),
		PackedStringArray(["spiral", "fan", "hazard", "ring", "fan"]),
		PackedStringArray(["fan", "spiral", "hazard", "charge", "ring", "spiral"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"facet_split",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 136.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"facet_halo",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 84.0,
			"damage": 16
		}
	)
	boss.spiral_pattern = _pattern(
		"facet_spectrum",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 84.0,
			"damage": 15
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 36
	boss.charge_speed = 300.0
	boss.charge_windup = 0.6
	boss.charge_time = 0.45
	boss.charge_damage = 36
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 20
	boss.hazard_spread = 80.0
	boss.hazard_tint = PRISM_TINT
	boss.hazard_region = SUNSPOT_ART
	_finish(boss)


## The last coal of the fall, gone dog-shaped. It runs because it would go out if it stopped.
func _spark() -> void:
	var boss: BossData = _tier_4_boss(&"the_last_spark", "The Last Spark", 56000, 16, 60.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["charge", "hazard", "summon", "charge", "slam"]),
		PackedStringArray(["charge", "hazard", "fan", "charge", "ring", "summon", "slam"]),
	]
	boss.phase_cooldowns = [1.2, 1.0, 0.8]
	boss.phase_speed_bonus = [0.0, 0.25, 0.5]
	boss.fan_pattern = _pattern(
		"spark_snap",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.2,
			"speed": 154.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"spark_shake",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 96.0,
			"damage": 16
		}
	)
	boss.slam_radius = 46.0
	boss.slam_damage = 38
	boss.slam_windup = 0.7
	boss.charge_speed = 360.0
	boss.charge_windup = 0.55
	boss.charge_time = 0.5
	boss.charge_damage = 38
	boss.summon_scene = "res://src/entities/enemies/cinderling.tscn"
	boss.summon_count = 2
	boss.max_adds = 3
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 20
	boss.hazard_spread = 70.0
	boss.hazard_tint = EMBER_TINT
	boss.hazard_region = MOLTEN_ART
	_finish(boss)


## The piece of the sun that fell. It has been burning down here for a hundred years, and it
## wants to go home.
func _noon() -> void:
	var boss: BossData = _tier_4_boss(&"high_noon", "High Noon", 66000, 22, 26.0)
	boss.stats.attack = 12
	boss.gold_min = 600
	boss.gold_max = 900
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["summon", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "charge", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"noon_glare",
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
		"noon_flare",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 7.5,
			"speed": 70.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"noon_wheel",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 16,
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
	boss.summon_scene = "res://src/entities/enemies/cinderling.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.4
	boss.hazard_damage = 20
	boss.hazard_spread = 84.0
	boss.hazard_tint = NOON_TINT
	boss.hazard_region = SUNSPOT_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"noonfall_trader",
		"Fritt's Cullet",
		"Broken glass, bought and sold. Hold it up to a lamp: every piece remembers noon.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 4)
