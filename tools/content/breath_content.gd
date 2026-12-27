extends "res://tools/content/dungeon_content.gd"
## The Breathing Hole's own content for tools/build_content.gd: ice divers, line anglers,
## breathkeepers, icefry and the frozen roe they hatch from, its three bosses with their
## attack patterns, Airpocket's shop and Diver Gerda's quests. Items: breath_items.gd;
## the map: breath_layout.gd.
##
## Balance: for levels 20-21 in rare gear of tier 3, between the Muster Barrow and the
## Crownless Hall. Bot fights last 21-53 s, the Breather 26-62 s; the mage needs
## the most tries (docs/DEV_NOTES.md has the table).

const LEVELS: Dictionary[StringName, int] = {
	&"ice_diver": 20,
	&"line_angler": 20,
	&"breathkeeper": 20,
	&"icefry": 20,
	&"frozen_roe": 20,
	&"skipper_below": 20,
	&"got_away": 20,
	&"slow_breather": 21,
}
const SHOP: Array[StringName] = [&"superior_potion", &"rimewine", &"stormroot_tonic"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"ice_diver":
	[
		"Ice Diver",
		54,
		{&"attack": 30, &"defense": 17, &"move_speed": 46.0},
		{
			"steady": true,
			"aggro_range": 122.0,
			"leash_range": 240.0,
			"attack_range": 72.0,
			"attack_cooldown": 1.45
		},
		[20, 38, 0.5],
		[13, {&"wolfram_ore": 2, &"glasswort": 1}],
	],
	&"line_angler":
	[
		"Line Angler",
		49,
		{&"attack": 11, &"defense": 10, &"move_speed": 47.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 108.0
		},
		[18, 34, 0.5],
		[14, {&"glasswort": 1, &"spider_silk": 1}],
	],
	&"breathkeeper":
	[
		"Breathkeeper",
		54,
		{&"attack": 11, &"defense": 9, &"move_speed": 41.0},
		{
			"aggro_range": 158.0,
			"leash_range": 253.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 102.0
		},
		[22, 42, 0.6],
		[12, {&"spirit_shard": 2, &"hushmoss": 1}],
	],
	&"icefry":
	[
		"Icefry",
		35,
		{&"attack": 23, &"defense": 9, &"move_speed": 76.0},
		{"aggro_range": 132.0, "leash_range": 250.0, "attack_range": 66.0, "attack_cooldown": 1.2},
		[6, 14, 0.3],
		[18, {}],
	],
	&"frozen_roe":
	[
		"Frozen Roe",
		50,
		{&"defense": 10},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"wolfram_ore": 2}],
	],
}
const WATER_TINT: Color = Color(0.55, 0.85, 1.0)
const ICE_TINT: Color = Color(0.8, 1.0, 1.0)
## Atlas region of the ice that comes up out of the floor.
const TEETH_ART: Rect2 = Rect2(64, 5360, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"breath_1_roe":
	[
		"Small Fry",
		[],
		[
			[KILL, &"frozen_roe", 4, "Frozen roe broken up"],
			[KILL, &"icefry", 10, "Icefry thrown back"]
		],
		[
			"You came down the ladder? On purpose? Sit. Breathe when it breathes, it's easier.",
			"It's been waking up. When it stirs, the cold gets in, and then the roe freezes where it lies.",
			"And it hatches anyway, that's what I don't like. Break up four. Throw the little ones back.",
		],
		[
			"The roe is west, in the Nets, and in the middle, and east. Break it before it hatches again.",
		],
		[
			"Good. That's one tide I'll sleep through. Aslaug still upstairs? Tell her I'm not cold.",
		],
		700,
		2150,
		ItemData.Rarity.RARE,
	],
	&"breath_2_old":
	[
		"The Ones That Got Down",
		[&"breath_1_roe"],
		[
			[KILL, &"skipper_below", 1, "The Skipper Below (north-east)"],
			[KILL, &"got_away", 1, "The One That Got Away (south-west)"]
		],
		[
			"There's two won't have it that they're under a lake. The Skipper's one. He's still sailing.",
			"He gives orders all night. You can hear the anchor go. My brother's in his crew.",
			"And the fish. Everybody upstairs has lost it once. It's every size they said it was.",
		],
		[
			"The Skipper is north-east, the fish south-west. Either way opens the plug to the bottom.",
		],
		[
			"Both? How big was it, then? No, don't tell me. Hold your hands apart. ...Goodness.",
		],
		930,
		3150,
		ItemData.Rarity.EPIC,
	],
	&"breath_3_breather":
	[
		"In, and Out",
		[&"breath_2_old"],
		[[KILL, &"slow_breather", 1, "The Slow Breather put back to sleep"]],
		[
			"In. And out. That's how the lake moves. That's who's doing it. It lay down before the ice did.",
			"Every one of us down here lives on its breath. And people threw things in its back for luck.",
			"Now it's waking up, all of it, and it's sore. We can't have that. Nor can they, upstairs.",
		],
		[
			"Down through the Undertow. When it breathes in, stop it. It means to say something.",
		],
		[
			"There. Slower than that. Slower. ...You could set a clock by it again.",
			"Go up and tell Aslaug who. She's been wanting to know. Tell her it's somebody kind.",
		],
		1240,
		4400,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Diver Gerda Undertow")


func build_enemies() -> void:
	_pattern(
		"angler_cast",
		{
			"count": 2,
			"spread_degrees": 16.0,
			"waves": 2,
			"wave_delay": 0.2,
			"speed": 158.0,
			"damage": 12,
			"windup": 0.5
		}
	)
	_pattern(
		"keeper_hiccup",
		{
			"count": 3,
			"spread_degrees": 34.0,
			"waves": 2,
			"wave_delay": 0.24,
			"speed": 106.0,
			"damage": 11
		}
	)
	_pattern(
		"keeper_exhale",
		{
			"count": 10,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.32,
			"rotation_per_wave_degrees": 18.0,
			"speed": 72.0,
			"damage": 12
		}
	)
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 3)


func build_bosses() -> void:
	_skipper()
	_got_away()
	_breather()


## Went through the ice with the boat and all hands. Carry on, he said.
func _skipper() -> void:
	var boss: BossData = _tier_3_boss(&"skipper_below", "The Skipper Below", 27000, 15, 38.0)
	boss.stats.attack = 10
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "ring"]),
		PackedStringArray(["summon", "slam", "fan", "charge", "ring"]),
		PackedStringArray(["charge", "slam", "spiral", "summon", "ring", "slam"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"skipper_orders",
		{
			"count": 5,
			"spread_degrees": 40.0,
			"waves": 3,
			"wave_delay": 0.26,
			"speed": 138.0,
			"damage": 12
		}
	)
	boss.ring_pattern = _pattern(
		"skipper_wake",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 10.0,
			"speed": 78.0,
			"damage": 12
		}
	)
	boss.spiral_pattern = _pattern(
		"skipper_wheel",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 16,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 14.0,
			"speed": 80.0,
			"damage": 12
		}
	)
	boss.slam_radius = 52.0
	boss.slam_damage = 37
	boss.slam_windup = 0.85
	boss.charge_speed = 255.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.5
	boss.charge_damage = 33
	boss.summon_scene = "res://src/entities/enemies/icefry.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	_finish(boss)


## Eighty years of teeth, and a hook for every story.
func _got_away() -> void:
	var boss: BossData = _tier_3_boss(&"got_away", "The One That Got Away", 25500, 11, 56.0)
	boss.stats.attack = 10
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "charge"]),
		PackedStringArray(["ring", "charge", "fan", "slam", "charge"]),
		PackedStringArray(["charge", "charge", "hazard", "ring", "charge", "fan"]),
	]
	boss.phase_cooldowns = [1.25, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.2, 0.4]
	boss.fan_pattern = _pattern(
		"pike_teeth",
		{
			"count": 7,
			"spread_degrees": 56.0,
			"waves": 2,
			"wave_delay": 0.3,
			"speed": 140.0,
			"damage": 11
		}
	)
	boss.ring_pattern = _pattern(
		"pike_splash",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 9.0,
			"speed": 86.0,
			"damage": 11
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 34
	boss.slam_windup = 0.75
	boss.charge_speed = 330.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.5
	boss.charge_damage = 34
	boss.hazard_count = 4
	boss.hazard_radius = 23.0
	boss.hazard_lasts = 1.8
	boss.hazard_slow = 0.4
	boss.hazard_damage = 17
	boss.hazard_spread = 72.0
	boss.hazard_tint = WATER_TINT
	_finish(boss)


## The lake goes up and down because of this. In. And out.
func _breather() -> void:
	var boss: BossData = _tier_3_boss(&"slow_breather", "The Slow Breather", 33000, 13, 24.0)
	boss.stats.attack = 9
	boss.xp = 2150
	boss.gold_min = 380
	boss.gold_max = 580
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "fan", "hazard"]),
		PackedStringArray(["summon", "spiral", "hazard", "slam", "ring"]),
		PackedStringArray(["hazard", "ring", "charge", "spiral", "summon", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.4, 1.2, 1.0]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"breather_sigh",
		{
			"count": 6,
			"spread_degrees": 70.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 108.0,
			"damage": 9
		}
	)
	boss.ring_pattern = _pattern(
		"breather_tide",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.46,
			"rotation_per_wave_degrees": 9.0,
			"speed": 66.0,
			"damage": 9
		}
	)
	boss.spiral_pattern = _pattern(
		"breather_whirl",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 74.0,
			"damage": 9
		}
	)
	boss.slam_radius = 58.0
	boss.slam_damage = 33
	boss.slam_windup = 0.9
	boss.charge_speed = 225.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 30
	boss.summon_scene = "res://src/entities/enemies/icefry.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.2
	boss.hazard_damage = 18
	boss.hazard_spread = 78.0
	boss.hazard_tint = ICE_TINT
	boss.hazard_region = TEETH_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"breath_trader",
		"Cork's Flotsam",
		"Everything floats down in the end. Dry, it's extra. It's all extra.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 3)
