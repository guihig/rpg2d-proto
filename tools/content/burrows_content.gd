extends "res://tools/content/dungeon_content.gd"
## The Burrows' own content for tools/build_content.gd: gnawers and the mounds
## they come out of, its three bosses with their attack patterns, the trader of
## Propside and Foreman Dagna's quests. Items: burrows_items.gd; the map:
## burrows_layout.gd.
##
## Balance: a hero's first dungeon, tuned for levels 2-4 in common gear. A
## lieutenant is meant to take about 40 seconds, the Overburden about a minute
## with both dead (+30% HP for each one left alive). One new thing to learn per
## boss: Gnawjaw's charge, the Rootknot's ground, the Overburden's falling rock.

const LEVELS: Dictionary[StringName, int] = {
	&"gnawer": 2,
	&"gnawer_mound": 2,
	&"gnawjaw": 3,
	&"rootknot": 3,
	&"overburden": 4,
}
const SHOP: Array[StringName] = [
	&"health_potion", &"iron_ore", &"linen_pouch", &"leather_boots", &"kettle_helm"
]
## Atlas regions of what falls or grows on the ground in the boss fights.
const ROCK_ART: Rect2 = Rect2(224, 1216, 32, 32)
const ROOT_ART: Rect2 = Rect2(0, 1280, 32, 32)


func _init(builder: Object) -> void:
	super(builder, LEVELS, "Foreman Dagna")


func build_enemies() -> void:
	var potions: LootTable = load("res://data/loot_tables/potions.tres")
	var gear: LootTable = load("res://data/loot_tables/gear.tres")
	var loot: LootTable = LootTable.new()
	loot.nothing_weight = 18
	loot.entries = [
		_builder.call(&"_sub", potions, 3),
		_builder.call(&"_sub", gear, 1),
		_builder.call(&"_entry", &"iron_ore", 4, 1, 2),
	]
	loot = _save(loot, "res://data/loot_tables/gnawer.tres")

	var gnawer: EnemyData = _enemy(&"gnawer", "Gnawer", 4, loot)
	gnawer.stats = _stats(
		{&"max_hp": 11, &"attack": 1, &"defense": 1, &"move_speed": 58.0, &"crit_multiplier": 1.5}
	)
	gnawer.aggro_range = 100.0
	gnawer.leash_range = 200.0
	gnawer.attack_range = 40.0
	gnawer.attack_cooldown = 1.4
	_store(gnawer)

	var ore: LootTable = LootTable.new()
	ore.entries = [_builder.call(&"_entry", &"iron_ore", 1, 1, 3)]
	var mound: EnemyData = _enemy(
		&"gnawer_mound", "Gnawer Mound", 6, _save(ore, "res://data/loot_tables/gnawer_mound.tres")
	)
	mound.stats = _stats({&"max_hp": 30, &"defense": 1, &"crit_multiplier": 1.5})
	mound.gold_chance = 0.0
	mound.aggro_range = 140.0
	_store(mound)


func build_bosses() -> void:
	_gnawjaw()
	_rootknot()
	_overburden()


## Runs at you in a straight line: step aside, then hit it.
func _gnawjaw() -> void:
	var boss: BossData = _boss(&"gnawjaw", "Gnawjaw", 1700, 1, 44.0)
	boss.xp = 40
	boss.phase_thresholds = [0.5]
	boss.phase_attacks = [
		PackedStringArray(["charge", "fan", "charge", "slam"]),
		PackedStringArray(["charge", "charge", "hazard", "slam", "summon", "charge"]),
	]
	boss.phase_cooldowns = [1.5, 1.1]
	boss.phase_speed_bonus = [0.0, 0.3]
	boss.fan_pattern = _pattern(
		"gnawjaw_dirt", {"count": 5, "spread_degrees": 60.0, "speed": 85.0, "damage": 3}
	)
	boss.charge_speed = 220.0
	boss.charge_windup = 0.75
	boss.charge_time = 0.55
	boss.charge_damage = 5
	boss.slam_radius = 38.0
	boss.slam_damage = 5
	boss.slam_windup = 0.9
	boss.summon_scene = "res://src/entities/enemies/gnawer.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 3
	boss.hazard_radius = 18.0
	boss.hazard_delay = 1.1
	boss.hazard_damage = 4
	boss.hazard_spread = 60.0
	boss.hazard_region = ROCK_ART
	boss.hazard_falls = true
	_finish(boss)


## Hardly moves, but the ground around you does: don't stand where roots stir.
func _rootknot() -> void:
	var boss: BossData = _boss(&"rootknot", "The Rootknot", 1700, 2, 14.0)
	boss.xp = 40
	boss.phase_thresholds = [0.5]
	boss.phase_attacks = [
		PackedStringArray(["hazard", "ring", "fan", "hazard"]),
		PackedStringArray(["hazard", "spiral", "hazard", "fan", "ring"]),
	]
	boss.phase_cooldowns = [1.5, 1.1]
	boss.phase_speed_bonus = [0.0, 0.0]
	boss.fan_pattern = _pattern(
		"rootknot_seeds",
		{"count": 3, "spread_degrees": 30.0, "waves": 2, "speed": 90.0, "damage": 3}
	)
	boss.ring_pattern = _pattern(
		"rootknot_ring", {"count": 12, "spread_degrees": 360.0, "speed": 56.0, "damage": 3}
	)
	boss.spiral_pattern = _pattern(
		"rootknot_spiral",
		{
			"count": 2,
			"spread_degrees": 360.0,
			"waves": 12,
			"wave_delay": 0.12,
			"rotation_per_wave_degrees": 19.0,
			"speed": 64.0,
			"damage": 3
		}
	)
	boss.hazard_count = 4
	boss.hazard_radius = 19.0
	boss.hazard_delay = 1.1
	boss.hazard_lasts = 2.0
	boss.hazard_slow = 0.3
	boss.hazard_damage = 3
	boss.hazard_spread = 58.0
	boss.hazard_tint = Color(0.55, 1.0, 0.45)
	boss.hazard_region = ROOT_ART
	_finish(boss)


## Slow, and brings the roof down.
func _overburden() -> void:
	var boss: BossData = _boss(&"overburden", "The Overburden", 3200, 3, 24.0)
	boss.xp = 80
	boss.gold_min = 30
	boss.gold_max = 50
	boss.phase_thresholds = [0.6, 0.25]
	boss.phase_attacks = [
		PackedStringArray(["slam", "fan", "hazard", "slam"]),
		PackedStringArray(["hazard", "ring", "slam", "summon", "fan"]),
		PackedStringArray(["hazard", "slam", "ring", "hazard", "charge"]),
	]
	boss.phase_cooldowns = [1.5, 1.2, 0.95]
	boss.phase_speed_bonus = [0.0, 0.15, 0.4]
	boss.fan_pattern = _pattern(
		"overburden_fan", {"count": 5, "spread_degrees": 56.0, "waves": 2, "speed": 88.0}
	)
	boss.ring_pattern = _pattern(
		"overburden_ring",
		{
			"count": 14,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 13.0,
			"speed": 58.0
		}
	)
	boss.slam_radius = 48.0
	boss.slam_damage = 6
	boss.slam_windup = 0.95
	boss.charge_speed = 180.0
	boss.charge_windup = 0.8
	boss.charge_damage = 5
	boss.summon_scene = "res://src/entities/enemies/gnawer.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 19.0
	boss.hazard_delay = 1.1
	boss.hazard_damage = 5
	boss.hazard_spread = 70.0
	boss.hazard_region = ROCK_ART
	boss.hazard_falls = true
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	_shop(
		&"burrows_trader",
		"The Company Store",
		"Lamp oil's gone. Soup's gone. Everything else has a price.",
		SHOP,
		items
	)


func build_quests() -> void:
	var kill: QuestObjective.Kind = QuestObjective.Kind.KILL
	var ways: QuestData = _quest(&"burrows_1_ways", "What Got In")
	ways.objectives = [
		_builder.call(&"_objective", kill, &"gnawjaw", 1, "Gnawjaw (north-east)"),
		_builder.call(&"_objective", kill, &"rootknot", 1, "The Rootknot (north-west)"),
	]
	ways.offer_lines = [
		"We dug, and something dug back. My crew's been stuck in this camp for nine days.",
		"There's a beast up the ore road that eats props. And the old roots in the west woke up.",
		"Kill either one and we can work the winch gate. Kill both, and I'll sleep.",
	]
	ways.reminder_lines = [
		"Beast's north-east, past the Ore Cut. Roots are north-west, past the spiders."
	]
	ways.complete_lines = ["Both? Nine days, and you did it before supper."]
	ways.reward_gold = 45
	ways.reward_xp = 90
	ways.reward_gear_rarity = ItemData.Rarity.UNCOMMON
	_save(ways, "res://data/quests/burrows_1_ways.tres")

	var heap: QuestData = _quest(&"burrows_2_overburden", "The Overburden")
	heap.requires = [&"burrows_1_ways"]
	heap.objectives = [
		_builder.call(&"_objective", kill, &"overburden", 1, "The Overburden broken up")
	]
	heap.offer_lines = [
		"Forty years we've tipped our waste rock down the same pit. Overburden, it's called.",
		"Last week the pit stood up. It's between us and the lower stairs.",
		"North, through the winch gate. When its arms go up, look up too.",
	]
	heap.reminder_lines = ["North, through the winch gate."]
	heap.complete_lines = [
		"Then the pit's just a pit again. We'll be tipping somewhere else.",
		"The stairs behind it go down to the Hollow. We never dug those. Mind that.",
	]
	heap.reward_gold = 80
	heap.reward_xp = 160
	heap.reward_gear_rarity = ItemData.Rarity.RARE
	_save(heap, "res://data/quests/burrows_2_overburden.tres")
