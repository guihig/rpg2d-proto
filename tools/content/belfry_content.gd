extends "res://tools/content/dungeon_content.gd"
## The Drowned Belfry's own content for tools/build_content.gd: bell divers, bell lice
## and the barnacles they hatch from, glimmerjaws and sunken choristers, its three
## bosses with their attack patterns, Ropewalk's shop and Ropemaster Signy's quests.
## Items: belfry_items.gd; the map: belfry_layout.gd.
##
## Balance: for levels 8-9 in rare gear, the same as the Warden's Heart but for one
## boss less and no lockout. A lieutenant is meant to take about a minute, the
## Thirteenth Bell about a minute and a half.

const LEVELS: Dictionary[StringName, int] = {
	&"bell_diver": 8,
	&"bell_louse": 8,
	&"glimmerjaw": 8,
	&"sunken_chorister": 8,
	&"barnacle_clutch": 8,
	&"clapperclaw": 8,
	&"drowned_organist": 8,
	&"thirteenth_bell": 9,
}
const SHOP: Array[StringName] = [&"health_potion", &"greater_potion", &"mana_potion"]
## As in cistern_content.gd.
const ENEMIES: Dictionary[StringName, Array] = {
	&"bell_diver":
	[
		"Bell Diver",
		19,
		{&"attack": 7, &"defense": 5, &"move_speed": 46.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 230.0,
			"attack_range": 64.0,
			"attack_cooldown": 1.5
		},
		[3, 9, 0.4],
		[14, {&"iron_ore": 2}],
	],
	&"bell_louse":
	[
		"Bell Louse",
		12,
		{&"attack": 6, &"defense": 3, &"move_speed": 72.0},
		{"aggro_range": 120.0, "leash_range": 230.0, "attack_range": 62.0, "attack_cooldown": 1.3},
		[2, 6, 0.25],
		[18, {}],
	],
	&"glimmerjaw":
	[
		"Glimmerjaw",
		18,
		{&"attack": 2, &"defense": 2, &"move_speed": 44.0},
		{
			"aggro_range": 145.0,
			"leash_range": 240.0,
			"attack_range": 132.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 90.0
		},
		[3, 8, 0.35],
		[13, {&"shade_essence": 2}],
	],
	&"sunken_chorister":
	[
		"Sunken Chorister",
		19,
		{&"attack": 2, &"defense": 2, &"move_speed": 32.0},
		{
			"aggro_range": 145.0,
			"leash_range": 240.0,
			"attack_range": 136.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 96.0
		},
		[4, 10, 0.45],
		[12, {&"spirit_shard": 1, &"shade_essence": 2}],
	],
	&"barnacle_clutch":
	[
		"Barnacle Clutch",
		20,
		{&"defense": 5},
		{"aggro_range": 150.0},
		[0, 0, 0.0],
		[10, {}],
	],
}
const BRINE_TINT: Color = Color(0.4, 0.8, 0.95)
const BRONZE_TINT: Color = Color(1.0, 0.78, 0.4)
## Atlas region of the bells that fall from the dark over the pit.
const BELL_ART: Rect2 = Rect2(224, 2624, 32, 32)
const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const QUESTS: Dictionary[StringName, Array] = {
	&"belfry_1_lice":
	[
		"Bats in the Belfry",
		[],
		[
			[KILL, &"barnacle_clutch", 3, "Barnacle clutches broken"],
			[KILL, &"bell_louse", 8, "Bell lice squashed"]
		],
		[
			"We had bats, when the tower was up there. I miss the bats.",
			"Down here it's lice. Big as a boot, and they chew rope. This village IS rope.",
			"Break the barnacles in the cloister and the crypt, or you'll be at it all week.",
		],
		["Barnacles first. The cloister is west, the crypt is down east."],
		["Not a nibble all morning. You can hear the knots relax.", "Here. It was my mother's."],
		70,
		420,
		ItemData.Rarity.RARE,
	],
	&"belfry_2_voices":
	[
		"Two Wrong Notes",
		[&"belfry_1_lice"],
		[
			[KILL, &"clapperclaw", 1, "Old Clapperclaw (south-west)"],
			[KILL, &"drowned_organist", 1, "The Drowned Organist (north-east)"],
		],
		[
			"Something down here is still keeping time. Hear it? Under the water?",
			"There's a crab in the foundry who wears the tenor bell and thinks he's the parish.",
			"And the organist never left. We held a funeral. She played at it.",
		],
		["The crab is south-west, the organist up in the loft. Either order."],
		["Two quiet. Now it's only the one. I'd hoped it was only two."],
		110,
		600,
		ItemData.Rarity.EPIC,
	],
	&"belfry_3_thirteenth":
	[
		"The Thirteenth Rope",
		[&"belfry_2_voices"],
		[[KILL, &"thirteenth_bell", 1, "The Thirteenth Bell silenced"]],
		[
			"Twelve bells were hung in this tower. My family has rung them for two hundred years.",
			"There was always a thirteenth rope. You were told not to ask, and not to pull.",
			"The night it went down, somebody rang it. Go and stop it ringing back.",
		],
		["Under the nave, behind the ringers' grate. Mind what's hanging over you."],
		[
			"I cut the rope myself. It was warm.",
			"We might stay, you know. It's a good tower. It only wanted to be let alone.",
		],
		160,
		850,
		ItemData.Rarity.EPIC,
	],
}


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Ropemaster Signy")


func build_enemies() -> void:
	_pattern("glimmer_spit", {"count": 1, "waves": 2, "wave_delay": 0.16, "speed": 118.0})
	_pattern(
		"glimmer_lure",
		{
			"count": 5,
			"spread_degrees": 360.0,
			"waves": 4,
			"wave_delay": 0.2,
			"rotation_per_wave_degrees": 18.0,
			"speed": 62.0
		}
	)
	_pattern("chorister_verse", {"count": 3, "spread_degrees": 34.0, "waves": 2, "speed": 88.0})
	for id: StringName in ENEMIES:
		_enemy_row(id, ENEMIES[id], 1)


func build_bosses() -> void:
	_crab()
	_organist()
	_bell()


## It hits as hard as the raid's bosses of the same level, and pays the same.
func _bell_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _boss(id, title, hp, defense, speed)
	boss.stats.attack = 4
	boss.xp = 240
	boss.gold_min = 35
	boss.gold_max = 65
	return boss


## A hermit crab in a bell: runs sideways into things, and the bell rings.
func _crab() -> void:
	var boss: BossData = _bell_boss(&"clapperclaw", "Old Clapperclaw", 7000, 7, 40.0)
	boss.phase_thresholds = [0.6, 0.3]
	boss.phase_attacks = [
		PackedStringArray(["charge", "slam", "fan"]),
		PackedStringArray(["charge", "ring", "slam", "charge", "fan"]),
		PackedStringArray(["charge", "charge", "ring", "slam", "charge", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.85]
	boss.phase_speed_bonus = [0.0, 0.15, 0.3]
	boss.fan_pattern = _pattern(
		"clapperclaw_spray",
		{"count": 6, "spread_degrees": 58.0, "waves": 2, "speed": 102.0, "damage": 5}
	)
	boss.ring_pattern = _pattern(
		"clapperclaw_peal",
		{
			"count": 15,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 12.0,
			"speed": 72.0,
			"damage": 5
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 10
	boss.slam_windup = 0.8
	boss.charge_speed = 265.0
	boss.charge_windup = 0.65
	boss.charge_time = 0.55
	boss.charge_damage = 9
	_finish(boss)


## Plays the room: pillars of brine underfoot, and the choir answers.
func _organist() -> void:
	var boss: BossData = _bell_boss(&"drowned_organist", "The Drowned Organist", 7000, 4, 14.0)
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "hazard", "fan"]),
		PackedStringArray(["spiral", "fan", "hazard", "ring"]),
		PackedStringArray(["summon", "spiral", "hazard", "fan", "ring", "hazard"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.95]
	boss.phase_speed_bonus = [0.0, 0.0, 0.2]
	boss.fan_pattern = _pattern(
		"organist_arpeggio",
		{
			"count": 4,
			"spread_degrees": 42.0,
			"waves": 4,
			"wave_delay": 0.17,
			"rotation_per_wave_degrees": 5.0,
			"speed": 98.0,
			"damage": 4
		}
	)
	boss.ring_pattern = _pattern(
		"organist_chord",
		{
			"count": 15,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.42,
			"rotation_per_wave_degrees": 12.0,
			"speed": 64.0,
			"damage": 4
		}
	)
	boss.spiral_pattern = _pattern(
		"organist_fugue",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 14,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": -14.0,
			"speed": 70.0,
			"damage": 4
		}
	)
	boss.summon_scene = "res://src/entities/enemies/sunken_chorister.tscn"
	boss.summon_count = 1
	boss.max_adds = 1
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 3.0
	boss.hazard_slow = 0.3
	boss.hazard_damage = 5
	boss.hazard_spread = 66.0
	boss.hazard_tint = BRINE_TINT
	_finish(boss)


## The one that was never on the list: it falls on you, and other bells do too.
func _bell() -> void:
	var boss: BossData = _bell_boss(&"thirteenth_bell", "The Thirteenth Bell", 9500, 6, 32.0)
	boss.xp = 420
	boss.gold_min = 70
	boss.gold_max = 120
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "slam", "hazard", "ring"]),
		PackedStringArray(["hazard", "slam", "spiral", "fan", "slam", "ring"]),
		PackedStringArray(["hazard", "ring", "slam", "spiral", "hazard", "slam", "fan"]),
	]
	boss.phase_cooldowns = [1.35, 1.1, 0.9]
	boss.phase_speed_bonus = [0.0, 0.15, 0.4]
	boss.fan_pattern = _pattern(
		"bell_shards", {"count": 7, "spread_degrees": 70.0, "waves": 2, "speed": 100.0, "damage": 5}
	)
	boss.ring_pattern = _pattern(
		"bell_toll",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 10.0,
			"speed": 66.0,
			"damage": 5
		}
	)
	boss.spiral_pattern = _pattern(
		"bell_changes",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 15,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 12.0,
			"speed": 70.0,
			"damage": 5
		}
	)
	boss.slam_radius = 50.0
	boss.slam_damage = 11
	boss.slam_windup = 0.85
	boss.hazard_count = 5
	boss.hazard_radius = 20.0
	boss.hazard_lasts = 0.8
	boss.hazard_damage = 7
	boss.hazard_spread = 72.0
	boss.hazard_tint = BRONZE_TINT
	boss.hazard_region = BELL_ART
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"belfry_trader",
		"Bertil's Brass",
		"Polished this morning. Under water, that's an achievement.",
		SHOP,
		items
	)


func build_quests() -> void:
	for id: StringName in QUESTS:
		_quest_row(id, QUESTS[id], 1)
