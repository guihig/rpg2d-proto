extends "res://tools/content/dungeon_content.gd"
## The Sunken Cistern's own content for tools/build_content.gd: gulpers and the spawn
## they hatch from, spoutlings and drowned keepers, its three bosses with their attack
## patterns, Dryfoot's shop and Wellwarden Ishka's quests. Items: cistern_items.gd; the
## map: cistern_layout.gd.
##
## Balance: for levels 11-12 in the Amberlands' uncommon and rare gear. A lieutenant is
## meant to take about a minute, the Cupbearer about a minute and a half.

const LEVELS: Dictionary[StringName, int] = {
	&"gulper": 11,
	&"spoutling": 11,
	&"drowned_keeper": 11,
	&"spawn_clutch": 11,
	&"brassback": 11,
	&"lotus_matron": 11,
	&"cupbearer": 12,
}
const SHOP: Array[StringName] = [&"superior_potion", &"ember_elixir", &"brine_tonic"]
const ENEMIES: Dictionary[StringName, Array] = {
	&"gulper":
	[
		"Gulper",
		24,
		{&"attack": 11, &"defense": 5, &"move_speed": 60.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 230.0,
			"attack_range": 72.0,
			"attack_cooldown": 1.3
		},
		[4, 10, 0.35],
		[16, {}],
	],
	&"spoutling":
	[
		"Spoutling",
		24,
		{&"attack": 4, &"defense": 6, &"move_speed": 44.0},
		{
			"aggro_range": 160.0,
			"leash_range": 250.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.3,
			"preferred_distance": 100.0
		},
		[6, 13, 0.45],
		[15, {&"iron_ore": 2}],
	],
	&"drowned_keeper":
	[
		"Drowned Keeper",
		27,
		{&"attack": 5, &"defense": 4, &"move_speed": 36.0},
		{
			"aggro_range": 150.0,
			"leash_range": 240.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 98.0
		},
		[9, 18, 0.55],
		[12, {&"spirit_shard": 2}],
	],
	&"spawn_clutch":
	[
		"Gulper Spawn",
		28,
		{&"defense": 4},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {}],
	],
}
const WATER_TINT: Color = Color(0.35, 0.75, 1.0)
const MIRE_TINT: Color = Color(0.45, 0.9, 0.55)
## Atlas region of the water the Cupbearer pours.
const POUR_ART: Rect2 = Rect2(224, 1808, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"cistern_1_spawn":
	[
		"Something in the Water",
		[],
		[
			[KILL, &"spawn_clutch", 4, "Gulper spawn burst"],
			[KILL, &"gulper", 8, "Gulpers thinned out"]
		],
		[
			"You came down the Long Steps? Nobody does that for fun.",
			"The gulpers used to be this big. Then something started singing to them, east of the lake.",
			"Burst the spawn before it hatches. Then the frogs. Then wash your boots.",
		],
		["Spawn first, frogs second. The Reed Halls, east side."],
		["The children can hear themselves think again. So can I. It's awful.", "Take this."],
		120,
		620,
		ItemData.Rarity.RARE,
	],
	&"cistern_2_sluices":
	[
		"High Water",
		[&"cistern_1_spawn"],
		[
			[KILL, &"brassback", 1, "Old Brassback (north-west)"],
			[KILL, &"lotus_matron", 1, "The Lotus Matron (north-east)"],
		],
		[
			"The lake comes up a finger every week. Two things keep it from draining.",
			"The kings bolted a sluice wheel to a turtle, so it would never be in the wrong place.",
			"And the lily lady sits on the other drain. She was asked to move. Once.",
		],
		["The turtle north-west, the lady north-east. Either order."],
		["Hear that? No, listen. It's going down."],
		180,
		900,
		ItemData.Rarity.EPIC,
	],
	&"cistern_3_cup":
	[
		"The Last Pour",
		[&"cistern_2_sluices"],
		[[KILL, &"cupbearer", 1, "The Cupbearer silenced"]],
		[
			"There's a statue behind the water gate. It filled the king's cup.",
			"The king has been dead three hundred years and it has not stopped pouring.",
			"I'd ask it nicely, but my aunt tried that.",
		],
		["Past the King's Stair, behind the gate. Stay out of the puddles."],
		[
			"Dry stone. I had never seen the floor. There are fish painted on it.",
			"We'll have to change the name of the village. Wetfoot was never funny either.",
		],
		260,
		1300,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Wellwarden Ishka")


func build_enemies() -> void:
	_pattern(
		"spoutling_jet",
		{"count": 1, "waves": 3, "wave_delay": 0.12, "speed": 150.0, "damage": 7, "windup": 0.45}
	)
	_pattern(
		"keeper_bolt",
		{
			"count": 3,
			"spread_degrees": 28.0,
			"waves": 2,
			"wave_delay": 0.22,
			"speed": 104.0,
			"damage": 7
		}
	)
	_pattern(
		"keeper_ring",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.4,
			"rotation_per_wave_degrees": 15.0,
			"speed": 74.0,
			"damage": 7
		}
	)
	for id: StringName in ENEMIES:
		_amber_enemy(id, ENEMIES[id])


func build_bosses() -> void:
	_turtle()
	_lily()
	_statue()


## Runs at you until it meets a wall, then turns around and does it again.
func _turtle() -> void:
	var boss: BossData = _amber_boss(&"brassback", "Old Brassback", 7600, 10, 34.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["charge", "slam", "fan", "charge"]),
		PackedStringArray(["charge", "ring", "charge", "slam", "fan"]),
		PackedStringArray(["charge", "charge", "slam", "ring", "charge", "fan"]),
	]
	boss.phase_cooldowns = [1.3, 1.05, 0.8]
	boss.phase_speed_bonus = [0.0, 0.15, 0.35]
	boss.fan_pattern = _pattern(
		"brassback_spray",
		{"count": 7, "spread_degrees": 64.0, "waves": 2, "speed": 104.0, "damage": 8}
	)
	boss.ring_pattern = _pattern(
		"brassback_ring",
		{
			"count": 16,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 11.25,
			"speed": 70.0,
			"damage": 8
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 18
	boss.slam_windup = 0.8
	boss.charge_speed = 285.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.6
	boss.charge_damage = 16
	_finish(boss)


## Sings the spawn awake and floods the ground under you.
func _lily() -> void:
	var boss: BossData = _amber_boss(&"lotus_matron", "The Lotus Matron", 7000, 6, 16.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "hazard", "ring", "fan"]),
		PackedStringArray(["summon", "spiral", "hazard", "fan", "ring"]),
		PackedStringArray(["spiral", "hazard", "summon", "ring", "hazard", "fan"]),
	]
	boss.phase_cooldowns = [1.25, 1.05, 0.85]
	boss.phase_speed_bonus = [0.0, 0.0, 0.3]
	boss.fan_pattern = _pattern(
		"matron_petals",
		{
			"count": 5,
			"spread_degrees": 46.0,
			"waves": 3,
			"wave_delay": 0.24,
			"speed": 98.0,
			"damage": 6
		}
	)
	boss.ring_pattern = _pattern(
		"matron_bloom",
		{
			"count": 14,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 12.8,
			"speed": 62.0,
			"damage": 6
		}
	)
	boss.spiral_pattern = _pattern(
		"matron_spiral",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 13.0,
			"speed": 70.0,
			"damage": 6
		}
	)
	boss.summon_scene = "res://src/entities/enemies/gulper.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 4
	boss.hazard_radius = 24.0
	boss.hazard_lasts = 4.0
	boss.hazard_slow = 0.4
	boss.hazard_damage = 8
	boss.hazard_spread = 70.0
	boss.hazard_tint = MIRE_TINT
	_finish(boss)


## Pours for a king who isn't there: columns of water, then the whole jar.
func _statue() -> void:
	var boss: BossData = _amber_boss(&"cupbearer", "The Cupbearer", 12500, 9, 30.0)
	boss.xp = 760
	boss.gold_min = 120
	boss.gold_max = 200
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "hazard", "fan", "ring"]),
		PackedStringArray(["hazard", "ring", "slam", "spiral", "fan"]),
		PackedStringArray(["hazard", "spiral", "slam", "ring", "hazard", "summon", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.15, 0.95]
	boss.phase_speed_bonus = [0.0, 0.1, 0.4]
	boss.fan_pattern = _pattern(
		"cup_splash",
		{
			"count": 7,
			"spread_degrees": 72.0,
			"waves": 2,
			"wave_delay": 0.3,
			"speed": 100.0,
			"damage": 6
		}
	)
	boss.ring_pattern = _pattern(
		"cup_overflow",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.45,
			"rotation_per_wave_degrees": 10.0,
			"speed": 64.0,
			"damage": 6
		}
	)
	boss.spiral_pattern = _pattern(
		"cup_whirl",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 12.0,
			"speed": 70.0,
			"damage": 5
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 20
	boss.slam_windup = 0.85
	boss.summon_scene = "res://src/entities/enemies/spoutling.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 1.6
	boss.hazard_damage = 9
	boss.hazard_spread = 72.0
	boss.hazard_tint = WATER_TINT
	boss.hazard_region = POUR_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"cistern_trader",
		"Pell's Buckets",
		"Buckets are sold out. Everything else is only a little damp.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_amber_quest(id, QUESTS[id])
