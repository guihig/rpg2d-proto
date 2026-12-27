extends "res://tools/content/dungeon_content.gd"
## The Drain's own content for tools/build_content.gd: lost pipewrights, valve keepers,
## gutterspouts, sudlings and the old clogs they come out of, its four bosses with their
## attack patterns, Overflow's shop and Foreman Ferrule's quests. Items: drain_items.gd;
## the map: drain_layout.gd.
##
## Balance: for levels 28-29 in epic gear of tier 4: the end of the Undertide.

const LEVELS: Dictionary[StringName, int] = {
	&"lost_pipewright": 28,
	&"valve_keeper": 28,
	&"gutterspout": 28,
	&"sudling": 28,
	&"old_clog": 28,
	&"the_stopper": 28,
	&"mother_limescale": 28,
	&"the_tangle": 28,
	&"long_thirst": 29,
}
const SHOP: Array[StringName] = [&"pearl_cordial", &"deepwater_elixir", &"brine_tonic"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"lost_pipewright":
	[
		"Lost Pipewright",
		96,
		{&"attack": 48, &"defense": 27, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[38, 72, 0.55],
		[12, {&"nadir_ore": 2, &"aquamarine": 1}],
	],
	&"valve_keeper":
	[
		"Valve Keeper",
		92,
		{&"attack": 18, &"defense": 13, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[40, 76, 0.65],
		[11, {&"spirit_shard": 2, &"glowkelp": 1}],
	],
	&"gutterspout":
	[
		"Gutterspout",
		88,
		{&"attack": 18, &"defense": 14, &"move_speed": 48.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[34, 66, 0.55],
		[13, {&"nadir_ore": 1, &"glowkelp": 1}],
	],
	&"sudling":
	[
		"Sudling",
		60,
		{&"attack": 36, &"defense": 14, &"move_speed": 84.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[10, 24, 0.3],
		[18, {&"spider_silk": 1}],
	],
	&"old_clog":
	[
		"Old Clog",
		84,
		{&"defense": 15},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"nadir_ore": 2}],
	],
}
const HAIR_TINT: Color = Color(0.75, 0.6, 0.5)
const SCALD_TINT: Color = Color(1.0, 0.95, 0.88)
const POOL_TINT: Color = Color(0.6, 0.85, 1.0)
## Atlas region of the whirlpools that open in the floor.
const WHIRL_ART: Rect2 = Rect2(192, 6128, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"drain_1_clogs":
	[
		"A Bit Slow",
		[],
		[
			[KILL, &"old_clog", 4, "Clogs cleared"],
			[KILL, &"gutterspout", 6, "Gutterspouts turned off"]
		],
		[
			"You're not from the office, are you? No. They never send anyone. We came down about a noise.",
			"That was a while back. You take a bend out, and there's another bend behind it.",
			"Start small. Clear four clogs. And turn the spouts off, the ones that walk about.",
		],
		[
			"Clogs are in the settling tanks, the hot side and the trap. Mind what comes out of them.",
		],
		[
			"Lovely. Hear that? That's a gurgle. That's the best sound in the world, that is.",
		],
		1300,
		4500,
		ItemData.Rarity.RARE,
	],
	&"drain_2_three":
	[
		"Three Things Wrong",
		[&"drain_1_clogs"],
		[
			[KILL, &"the_stopper", 1, "The Stopper (north-west)"],
			[KILL, &"mother_limescale", 1, "Mother Limescale (north-east)"],
			[KILL, &"the_tangle", 1, "The Tangle (south-east)"]
		],
		[
			"Always three things wrong with a drain. One, the plug. Two, scale. Three, hair.",
			"The plug's gone for a walk and it's furious. The scale's got a kettle and opinions.",
			"And the hair. Listen, I've been forty years in the trade. I don't go near the hair.",
		],
		[
			"Plug north-west, scale north-east, hair south-east. Any two, and the last trap opens.",
		],
		[
			"All three? By hand? ...What was in the hair? No. No, keep it. Whatever it is, it's yours now.",
		],
		1750,
		6100,
		ItemData.Rarity.EPIC,
	],
	&"drain_3_thirst":
	[
		"Where the Sea Went",
		[&"drain_2_three"],
		[[KILL, &"long_thirst", 1, "The Long Thirst quenched"]],
		[
			"Here's what nobody upstairs asks. A sea doesn't go *up*. Water goes down. So what scared it?",
			"It's at the bottom. It's been lying there with its mouth open since before there was a bottom.",
			"It isn't wicked. It's thirsty. But it had half the sea and it didn't touch the sides.",
		],
		[
			"Down past the last trap. When it breathes in, break it off, or we'll all go down the hole.",
		],
		[
			"It's stopped? Did it say anything? ...'Thank you'? That's more than we get from the office.",
			"Tell Eluned, up there. The sea can come home when it likes. We'll leave the plug in.",
		],
		2350,
		8300,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Foreman Hob Ferrule")


func build_enemies() -> void:
	_pattern(
		"spout_jet",
		{
			"count": 2,
			"spread_degrees": 12.0,
			"waves": 4,
			"wave_delay": 0.13,
			"speed": 165.0,
			"damage": 16,
			"windup": 0.5
		}
	)
	_pattern(
		"valve_hiss",
		{
			"count": 3,
			"spread_degrees": 30.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 130.0,
			"damage": 16
		}
	)
	_pattern(
		"valve_scald",
		{
			"count": 14,
			"spread_degrees": 360.0,
			"waves": 5,
			"wave_delay": 0.34,
			"rotation_per_wave_degrees": 13.0,
			"speed": 80.0,
			"damage": 18
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 4)


func build_bosses() -> void:
	_stopper()
	_limescale()
	_tangle()
	_thirst()


## It was put there to keep something down. Then somebody pulled the chain.
func _stopper() -> void:
	var boss: BossData = _tier_4_boss(&"the_stopper", "The Stopper", 60000, 22, 30.0)
	boss.stats.attack = 12
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["slam", "charge", "slam"]),
		PackedStringArray(["ring", "slam", "charge", "fan", "slam"]),
		PackedStringArray(["charge", "ring", "slam", "slam", "charge", "ring"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.45]
	boss.fan_pattern = _pattern(
		"stopper_splash",
		{
			"count": 7,
			"spread_degrees": 64.0,
			"waves": 2,
			"wave_delay": 0.3,
			"speed": 128.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"stopper_plop",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 82.0,
			"damage": 16
		}
	)
	boss.slam_radius = 62.0
	boss.slam_damage = 52
	boss.slam_windup = 0.9
	boss.charge_speed = 285.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.55
	boss.charge_damage = 48
	_finish(boss)


## Drop by drop. She has never once been in a hurry.
func _limescale() -> void:
	var boss: BossData = _tier_4_boss(&"mother_limescale", "Mother Limescale", 56000, 20, 28.0)
	boss.stats.attack = 11
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "slam"]),
		PackedStringArray(["spiral", "fan", "hazard", "slam", "ring"]),
		PackedStringArray(["hazard", "spiral", "ring", "slam", "fan", "hazard"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"limescale_flakes",
		{
			"count": 7,
			"spread_degrees": 58.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 130.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"limescale_boil",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 80.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"limescale_kettle",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 15.0,
			"speed": 82.0,
			"damage": 15
		}
	)
	boss.slam_radius = 52.0
	boss.slam_damage = 48
	boss.slam_windup = 0.85
	boss.hazard_count = 6
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.6
	boss.hazard_slow = 0.4
	boss.hazard_damage = 19
	boss.hazard_spread = 78.0
	boss.hazard_tint = SCALD_TINT
	_finish(boss)


## Everything that ever went down a plughole, and all of it holding on.
func _tangle() -> void:
	var boss: BossData = _tier_4_boss(&"the_tangle", "The Tangle", 55000, 17, 50.0)
	boss.stats.attack = 11
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "slam"]),
		PackedStringArray(["summon", "charge", "hazard", "fan", "slam"]),
		PackedStringArray(["charge", "hazard", "ring", "charge", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.3, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"tangle_lost_things",
		{
			"count": 5,
			"spread_degrees": 50.0,
			"waves": 3,
			"wave_delay": 0.22,
			"speed": 142.0,
			"damage": 16
		}
	)
	boss.ring_pattern = _pattern(
		"tangle_shake",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.38,
			"rotation_per_wave_degrees": 12.0,
			"speed": 86.0,
			"damage": 15
		}
	)
	boss.slam_radius = 54.0
	boss.slam_damage = 49
	boss.slam_windup = 0.8
	boss.charge_speed = 320.0
	boss.charge_windup = 0.62
	boss.charge_time = 0.48
	boss.charge_damage = 46
	boss.summon_scene = "res://src/entities/enemies/sudling.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 26.0
	boss.hazard_lasts = 3.2
	boss.hazard_slow = 0.55
	boss.hazard_damage = 16
	boss.hazard_spread = 76.0
	boss.hazard_tint = HAIR_TINT
	_finish(boss)


## It lay down there with its mouth open. This is what the sea ran away from.
func _thirst() -> void:
	var boss: BossData = _tier_4_boss(&"long_thirst", "The Long Thirst", 64000, 20, 34.0)
	boss.stats.attack = 10
	boss.xp = 3300
	boss.gold_min = 560
	boss.gold_max = 860
	boss.phase_thresholds = [0.7, 0.4, 0.15]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["hazard", "spiral", "slam", "fan", "ring"]),
		PackedStringArray(["summon", "hazard", "spiral", "charge", "ring", "slam"]),
		PackedStringArray(["spiral", "hazard", "ring", "charge", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.45, 1.3, 1.15, 1.0]
	boss.phase_speed_bonus = [0.0, 0.1, 0.25, 0.45]
	boss.fan_pattern = _pattern(
		"thirst_mouthful",
		{
			"count": 7,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 114.0,
			"damage": 12
		}
	)
	boss.ring_pattern = _pattern(
		"thirst_undertow",
		{
			"count": 22,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.44,
			"rotation_per_wave_degrees": 8.0,
			"speed": 72.0,
			"damage": 12
		}
	)
	boss.spiral_pattern = _pattern(
		"thirst_down_the_hole",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 12,
			"wave_delay": 0.13,
			"rotation_per_wave_degrees": 11.0,
			"speed": 76.0,
			"damage": 11
		}
	)
	boss.slam_radius = 60.0
	boss.slam_damage = 46
	boss.slam_windup = 0.9
	boss.charge_speed = 270.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.48
	boss.charge_damage = 40
	boss.summon_scene = "res://src/entities/enemies/gutterspout.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.hazard_count = 6
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 1.8
	boss.hazard_slow = 0.45
	boss.hazard_damage = 15
	boss.hazard_spread = 80.0
	boss.hazard_tint = POOL_TINT
	boss.hazard_region = WHIRL_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"drain_trader",
		"Nan Washer's Van",
		"Call-out's free. It's everything after the call-out.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 4)
