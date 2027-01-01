extends "res://tools/content/dungeon_content.gd"
## The Hundred Nights' own content for tools/build_content.gd: night porters, star pitchers, moon
## clerks, nightcaps and the tied-up nights they get out of, its four bosses with their attack
## patterns, Osric Nod's shop and Stargazer Ione Farrow's quests. Items: nights_items.gd; the
## map: nights_layout.gd.
##
## Balance: the Skyfold's second dungeon, for levels 46-47: the Stormloft's enemies four levels
## up (x1.04 a level). Shots do the Stormloft's damage: a boss's attack stat already grows.

const LEVELS: Dictionary[StringName, int] = {
	&"night_porter": 46,
	&"star_pitcher": 46,
	&"moon_clerk": 46,
	&"nightcap": 46,
	&"bundled_night": 46,
	&"unrisen_moon": 46,
	&"star_heron": 46,
	&"late_comet": 46,
	&"hundredth_night": 47,
}
const SHOP: Array[StringName] = [&"marrow_tonic", &"cloud_tonic", &"sunlit_draught"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"night_porter":
	[
		"Night Porter",
		131,
		{&"attack": 88, &"defense": 50, &"move_speed": 45.0},
		{
			"steady": true,
			"aggro_range": 118.0,
			"leash_range": 240.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.45
		},
		[69, 125, 0.55],
		[12, {&"skystone": 1, &"zephyrite_ore": 1}],
	],
	&"star_pitcher":
	[
		"Star Pitcher",
		117,
		{&"attack": 34, &"defense": 25, &"move_speed": 50.0},
		{
			"aggro_range": 168.0,
			"leash_range": 263.0,
			"attack_range": 155.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 108.0
		},
		[69, 125, 0.65],
		[13, {&"gildpetal": 1, &"skystone": 1}],
	],
	&"moon_clerk":
	[
		"Moon Clerk",
		122,
		{&"attack": 33, &"defense": 23, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 255.0,
			"attack_range": 147.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 104.0
		},
		[73, 128, 0.6],
		[11, {&"windglass": 1, &"gildpetal": 1}],
	],
	&"nightcap":
	[
		"Nightcap",
		80,
		{&"attack": 67, &"defense": 26, &"move_speed": 86.0},
		{"aggro_range": 136.0, "leash_range": 255.0, "attack_range": 68.0, "attack_cooldown": 1.2},
		[19, 44, 0.3],
		[18, {&"windglass": 1}],
	],
	&"bundled_night":
	[
		"Tied-Up Night",
		112,
		{&"defense": 28},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {&"windglass": 2, &"skystone": 1}],
	],
}
const NIGHT_TINT: Color = Color(0.72, 0.66, 1.0)
const MOON_TINT: Color = Color(1.0, 0.98, 0.9)
const ICE_TINT: Color = Color(0.6, 0.9, 1.0)
## Atlas regions of the night that is spilled on the floor and the patches of cold light.
const NIGHT_ART: Rect2 = Rect2(416, 3248, 32, 32)
const LIGHT_ART: Rect2 = Rect2(448, 3248, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"nights_1_bundles":
	[
		"Loose Ends",
		[],
		[
			[KILL, &"bundled_night", 4, "Tied-up nights cut open"],
			[KILL, &"nightcap", 10, "Nightcaps sent to bed"]
		],
		[
			"A night is meant to be used the day it's made. These have been tied up for a century.",
			"Things grow in them. Little things in caps. They bite, and they will not go to bed.",
			"Cut four of the bundles and see to ten nightcaps. I have only the one good lens left.",
		],
		[
			"There are bundles in the Folded Nights, west, and the Star Store, east, and further on.",
		],
		[
			"Ten! Pin has kept one. It lives in the boot. I'm told its name is Gerald.",
		],
		3200,
		12500,
		ItemData.Rarity.RARE,
	],
	&"nights_2_three":
	[
		"Overdue",
		[&"nights_1_bundles"],
		[
			[KILL, &"unrisen_moon", 1, "The Unrisen Moon (the Moon's Berth, west)"],
			[KILL, &"star_heron", 1, "The Nine-Star Heron (the Star Reeds, north)"],
			[KILL, &"late_comet", 1, "The Late Comet (the Long Platform, east)"]
		],
		[
			"Three things in here had somewhere to be a hundred years ago, and they are not calm.",
			"A moon that never rose, a heron with nowhere to fish and a comet that missed its sky.",
			"Settle two and the Evening Door gives. Settle all three and I can draw them properly.",
		],
		[
			"The Moon west, the Comet east, the Heron past the Evening Hall. Any order you like.",
		],
		[
			"I saw it! Just for a moment, over the tents. The Moon, going up like anybody else's.",
		],
		4000,
		16000,
		ItemData.Rarity.EPIC,
	],
	&"nights_3_night":
	[
		"Good Night",
		[&"nights_2_three"],
		[[KILL, &"hundredth_night", 1, "The Hundredth Night let out"]],
		[
			"They all go to her in the end, every night that's put away. She's wearing most of them.",
			"She has the key to the gate. She's always had it. She only wants to be asked out.",
			"She won't take it kindly at first. Would you? Go on, through the Evening Door.",
		],
		[
			"Through the Evening Door, south of the Evening Hall, into the middle of it all.",
		],
		[
			"It got dark at Sunstep! For nearly a minute! Aurel cried. They're asking for another.",
			"This was on the floor where she'd been. I think she left it for you.",
		],
		5600,
		22000,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Stargazer Ione Farrow")


func build_enemies() -> void:
	_pattern(
		"pitcher_star",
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
		"clerk_tally",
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
		"clerk_tide",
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
	_moon()
	_heron()
	_comet()
	_night()


## A moon that was due up a hundred years ago. They tied it to its berth when the sun would not
## go down, and it has been sulking ever since: a crescent, until it loses its temper.
func _moon() -> void:
	var boss: BossData = _tier_6_boss(&"unrisen_moon", "The Unrisen Moon", 104000, 30, 24.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "slam", "hazard"]),
		PackedStringArray(["fan", "ring", "hazard", "slam", "spiral"]),
		PackedStringArray(["hazard", "spiral", "ring", "slam", "fan", "charge"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.2]
	boss.fan_pattern = _pattern(
		"moon_beams",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.28,
			"speed": 126.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"moon_tide",
		{
			"count": 24,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 7.5,
			"speed": 68.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"moon_phases",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 18,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 14.0,
			"speed": 78.0,
			"damage": 17
		}
	)
	boss.slam_radius = 62.0
	boss.slam_damage = 46
	boss.slam_windup = 0.9
	boss.charge_speed = 230.0
	boss.charge_windup = 0.8
	boss.charge_time = 0.5
	boss.charge_damage = 42
	boss.hazard_count = 5
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.2
	boss.hazard_damage = 24
	boss.hazard_spread = 84.0
	boss.hazard_tint = MOON_TINT
	boss.hazard_region = LIGHT_ART
	_finish(boss)


## Nine stars that somebody looked at once and saw a heron in. The stars do not mind. The heron
## has been standing in a dark full of reeds ever since with nothing at all to fish for.
func _heron() -> void:
	var boss: BossData = _tier_6_boss(&"star_heron", "The Nine-Star Heron", 97000, 26, 40.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "slam"]),
		PackedStringArray(["spiral", "fan", "slam", "hazard", "ring"]),
		PackedStringArray(["fan", "spiral", "hazard", "slam", "ring", "charge"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"heron_quills",
		{
			"count": 7,
			"spread_degrees": 64.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 138.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"heron_ripple",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 10.0,
			"speed": 82.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"heron_wheel",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 17,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 84.0,
			"damage": 16
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 42
	boss.slam_windup = 0.75
	boss.charge_speed = 270.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.45
	boss.charge_damage = 39
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.35
	boss.hazard_damage = 23
	boss.hazard_spread = 82.0
	boss.hazard_tint = NIGHT_TINT
	boss.hazard_region = NIGHT_ART
	_finish(boss)


## A comet that was expected a hundred years ago, in a dark sky that never came. It has been
## running up and down the platform ever since with its luggage, and it will not be told.
func _comet() -> void:
	var boss: BossData = _tier_6_boss(&"late_comet", "The Late Comet", 100000, 24, 46.0)
	boss.stats.attack = 13
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "ring"]),
		PackedStringArray(["spiral", "charge", "hazard", "fan", "ring"]),
		PackedStringArray(["fan", "charge", "hazard", "spiral", "ring", "charge"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2, 0.35]
	boss.fan_pattern = _pattern(
		"comet_ice",
		{
			"count": 6,
			"spread_degrees": 58.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 140.0,
			"damage": 17
		}
	)
	boss.ring_pattern = _pattern(
		"comet_whistle",
		{
			"count": 20,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 9.0,
			"speed": 86.0,
			"damage": 17
		}
	)
	boss.spiral_pattern = _pattern(
		"comet_tail",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 86.0,
			"damage": 16
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 40
	boss.slam_windup = 0.8
	boss.charge_speed = 310.0
	boss.charge_windup = 0.7
	boss.charge_time = 0.5
	boss.charge_damage = 39
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_slow = 0.4
	boss.hazard_damage = 23
	boss.hazard_spread = 82.0
	boss.hazard_tint = ICE_TINT
	boss.hazard_region = LIGHT_ART
	_finish(boss)


## The last night that was put away, and by now all the others too: they have gone into her gown
## one by one. The key to the gate was on her side all along; nobody thought to ask her out.
func _night() -> void:
	var boss: BossData = _tier_6_boss(&"hundredth_night", "The Hundredth Night", 126000, 30, 28.0)
	boss.stats.attack = 12
	boss.gold_min = 1120
	boss.gold_max = 1600
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["ring", "fan", "hazard", "slam"]),
		PackedStringArray(["spiral", "summon", "hazard", "ring", "slam", "fan"]),
		PackedStringArray(["hazard", "spiral", "ring", "summon", "fan", "slam"]),
	]
	boss.phase_cooldowns = [1.4, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.2]
	boss.fan_pattern = _pattern(
		"night_stars",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 3,
			"wave_delay": 0.3,
			"speed": 116.0,
			"damage": 15
		}
	)
	boss.ring_pattern = _pattern(
		"night_falls",
		{
			"count": 26,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 7.0,
			"speed": 70.0,
			"damage": 15
		}
	)
	boss.spiral_pattern = _pattern(
		"night_turning",
		{
			"count": 6,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 78.0,
			"damage": 15
		}
	)
	boss.slam_radius = 62.0
	boss.slam_damage = 42
	boss.slam_windup = 0.9
	boss.charge_speed = 240.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.5
	boss.charge_damage = 38
	boss.summon_scene = "res://src/entities/enemies/nightcap.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 6
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.3
	boss.hazard_damage = 24
	boss.hazard_spread = 88.0
	boss.hazard_tint = NIGHT_TINT
	boss.hazard_region = NIGHT_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"nights_trader",
		"Nod's Night Goods",
		"Tonics, arrows, something warm. Keep your voice down; people come here to sleep.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 6)
