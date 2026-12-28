extends "res://tools/content/dungeon_content.gd"
## The Marrow Well's own content for tools/build_content.gd: deep sleepers, splinter throwers,
## dreamspeakers, marrowmites and the marrow buds they grow from, its three bosses with their
## attack patterns, Mother Murl's shop and Sleepwarden Agna Hollis's quests. Items:
## well_items.gd; the map: well_layout.gd.
##
## Balance: Giantsfall's first dungeon, for levels 35-36 in tier 5 gear, between the Assembly
## and the Firebox.

const LEVELS: Dictionary[StringName, int] = {
	&"deep_sleeper": 35,
	&"splinter_thrower": 35,
	&"dreamspeaker": 35,
	&"marrowmite": 35,
	&"marrow_bud": 35,
	&"marrow_mother": 35,
	&"old_nightmare": 35,
	&"the_long_fall": 36,
}
const SHOP: Array[StringName] = [&"steam_tonic", &"marrow_tonic", &"heartbeat_draught"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"deep_sleeper":
	[
		"Deep Sleeper",
		112,
		{&"attack": 57, &"defense": 33, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[48, 86, 0.55],
		[12, {&"giant_bone": 1, &"skyiron_ore": 1}],
	],
	&"splinter_thrower":
	[
		"Splinter Thrower",
		100,
		{&"attack": 22, &"defense": 16, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[48, 86, 0.65],
		[13, {&"marrowcap": 1, &"giant_bone": 1}],
	],
	&"dreamspeaker":
	[
		"Dreamspeaker",
		104,
		{&"attack": 21, &"defense": 15, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[50, 88, 0.6],
		[11, {&"giant_marrow": 1, &"marrowcap": 1}],
	],
	&"marrowmite":
	[
		"Marrowmite",
		68,
		{&"attack": 43, &"defense": 17, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[13, 30, 0.3],
		[18, {&"giant_marrow": 1}],
	],
	&"marrow_bud":
	[
		"Marrow Bud",
		96,
		{&"defense": 18},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"giant_marrow": 2, &"giant_bone": 1}],
	],
}
const MARROW_TINT: Color = Color(1.0, 0.55, 0.62)
const DREAM_TINT: Color = Color(0.78, 0.62, 1.0)
## Atlas regions of the marrow that wells up and the dream that pools on the floor.
const MARROW_ART: Rect2 = Rect2(64, 3152, 32, 32)
const DREAM_ART: Rect2 = Rect2(96, 3152, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"well_1_buds":
	[
		"Weeding",
		[],
		[
			[KILL, &"marrow_bud", 4, "Marrow buds cut"],
			[KILL, &"marrowmite", 10, "Marrowmites put to sleep"]
		],
		[
			"The marrow is still making blood. Nobody needs it, so it makes little things instead.",
			"Buds on the bone, and what drops off them runs about and bites. Marrowmites.",
			"Cut four buds and put ten mites to sleep. Then the dreamers can lie down in peace.",
		],
		[
			"The buds are all over the Spongework, west, and the Red Galleries, east, and further down.",
		],
		[
			"Ten. Pim counted. Pim counts in his sleep, so I'll believe him.",
		],
		1800,
		6200,
		ItemData.Rarity.RARE,
	],
	&"well_2_two":
	[
		"Two Bad Dreams",
		[&"well_1_buds"],
		[
			[KILL, &"marrow_mother", 1, "The Marrow Mother (south-west)"],
			[KILL, &"old_nightmare", 1, "The Old Nightmare (south-east)"]
		],
		[
			"Two things keep the well awake. The Marrow Mother makes, and makes, and makes.",
			"The Old Nightmare is the dream the giant always had. With nobody to wake it, it's out.",
			"Put either one to rest and the Soft Door opens. Both, and I'll sleep for a week.",
		],
		[
			"The Mother is down the west side, past the Pools; the Nightmare down the east, past the Run.",
		],
		[
			"The well's gone quiet. You can hear the dreamers breathing. That's how it should be.",
		],
		2300,
		8000,
		ItemData.Rarity.EPIC,
	],
	&"well_3_fall":
	[
		"Landing",
		[&"well_2_two"],
		[[KILL, &"the_long_fall", 1, "The Long Fall landed"]],
		[
			"At the bottom is the last thing the giant dreamt. It fell out of the sky, you know.",
			"It's still falling, down there. Every dreamer in the well feels it, at the edge of sleep.",
			"Make it land. Gently, if you can. Then all of us can stop waking up with a jolt.",
		],
		[
			"Through the Soft Door, under the Narrows, down to the Bottom of the Well.",
		],
		[
			"I slept. All night, and nobody fell. It landed, didn't it? Thank you.",
			"Take this. It was on the bottom, where the giant's dream came to rest.",
		],
		3200,
		11000,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Sleepwarden Agna Hollis")


func build_enemies() -> void:
	_pattern(
		"splinter_toss",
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
		"dream_murmur",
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
		"dream_bloom",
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
		_enemy_row(id, ENEMIES[id], 5)


func build_bosses() -> void:
	_mother()
	_nightmare()
	_fall()


## What makes the giant's blood, down in the marrow: a soft pink mass as big as a barn, budding
## marrowmites. Since the giant fell it has gone on making blood for nobody.
func _mother() -> void:
	var boss: BossData = _tier_5_boss(&"marrow_mother", "The Marrow Mother", 67000, 26, 26.0)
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
		"mother_spatter",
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
		"mother_swell",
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
		"mother_flow",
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
	boss.summon_scene = "res://src/entities/enemies/marrowmite.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.4
	boss.hazard_slow = 0.4
	boss.hazard_damage = 23
	boss.hazard_spread = 84.0
	boss.hazard_tint = MARROW_TINT
	boss.hazard_region = MARROW_ART
	_finish(boss)


## The dream the giant has had since it was small: something long, with too many teeth, coming
## up out of the dark. Down here, with nobody awake to stop it, it came all the way up.
func _nightmare() -> void:
	var boss: BossData = _tier_5_boss(&"old_nightmare", "The Old Nightmare", 62300, 22, 42.0)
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
		"nightmare_teeth",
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
		"nightmare_wake",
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
		"nightmare_whisper",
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
	boss.hazard_tint = DREAM_TINT
	boss.hazard_region = DREAM_ART
	_finish(boss)


## The last thing the giant dreamt: falling. It is still falling, at the bottom of the well, a
## shape of sky and broken bone that never lands.
func _fall() -> void:
	var boss: BossData = _tier_5_boss(&"the_long_fall", "The Long Fall", 70700, 26, 26.0)
	boss.stats.attack = 12
	boss.gold_min = 760
	boss.gold_max = 1080
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["charge", "spiral", "hazard", "ring", "slam"]),
		PackedStringArray(["hazard", "spiral", "ring", "charge", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25]
	boss.fan_pattern = _pattern(
		"fall_shards",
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
		"fall_rush",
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
		"fall_tumble",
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
	boss.hazard_tint = MARROW_TINT
	boss.hazard_region = MARROW_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"well_trader",
		"Murl's Comforts",
		"Tonics, blankets and something warm to drink. Nobody in the well sleeps badly on purpose.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 5)
