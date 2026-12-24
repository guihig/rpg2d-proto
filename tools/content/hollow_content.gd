extends RefCounted
## The Hollow's own content for tools/build_content.gd: the Lampless and the silk
## clutches that hatch spiders, its four bosses with their attack patterns and
## fixed loot lists (items: hollow_items.gd), the trader of Lanternrest and
## Lampkeeper Wyn's quests. The map is in hollow_layout.gd.
##
## Balance: tuned for levels 4-6. A lieutenant is meant to take a hero of its
## level about a minute, the Pale Regent about a minute and a half with every
## lieutenant dead (+30% HP for each one left alive).

const HollowItems = preload("res://tools/content/hollow_items.gd")
const LEVELS: Dictionary[StringName, int] = {
	&"lampless_cutter": 4,
	&"lampless_chanter": 4,
	&"silk_clutch": 4,
	&"threadmother": 5,
	&"lantern_eater": 5,
	&"drowned_bellringer": 5,
	&"pale_regent": 6,
}
const SHOP: Array[StringName] = [
	&"health_potion", &"greater_potion", &"iron_ore", &"spider_silk", &"travelers_satchel"
]
## Atlas regions of what falls or grows on the ground in the boss fights.
const WEB_ART: Rect2 = Rect2(160, 1024, 32, 32)
const BELL_ART: Rect2 = Rect2(0, 1024, 32, 32)

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func build_enemies() -> void:
	var potions: LootTable = load("res://data/loot_tables/potions.tres")
	var gear: LootTable = load("res://data/loot_tables/gear.tres")
	var folk_loot: LootTable = LootTable.new()
	folk_loot.nothing_weight = 17
	folk_loot.entries = [
		_builder.call(&"_sub", potions, 3),
		_builder.call(&"_sub", gear, 1),
		_builder.call(&"_entry", &"iron_ore", 2, 1, 2),
		_builder.call(&"_entry", &"shade_essence", 1),
	]
	folk_loot = _save(folk_loot, "res://data/loot_tables/lampless.tres")

	var cutter: EnemyData = _enemy(&"lampless_cutter", "Lampless Cutter", 9, folk_loot)
	cutter.stats = _stats(
		{&"max_hp": 22, &"attack": 2, &"defense": 1, &"move_speed": 56.0, &"crit_multiplier": 1.5}
	)
	cutter.aggro_range = 105.0
	cutter.leash_range = 220.0
	cutter.attack_range = 52.0
	cutter.attack_cooldown = 1.5
	_store(cutter)

	var chanter: EnemyData = _enemy(&"lampless_chanter", "Lampless Chanter", 10, folk_loot)
	chanter.stats = _stats(
		{&"max_hp": 18, &"attack": 1, &"defense": 1, &"move_speed": 34.0, &"crit_multiplier": 1.5}
	)
	chanter.aggro_range = 135.0
	chanter.leash_range = 230.0
	chanter.attack_range = 130.0
	chanter.attack_cooldown = 1.9
	chanter.preferred_distance = 90.0
	chanter.patterns = [
		_pattern("chanter_hymn", {"count": 2, "spread_degrees": 14.0, "waves": 3, "speed": 90.0}),
		_pattern("chanter_ring", {"count": 8, "spread_degrees": 360.0, "speed": 58.0}),
	]
	_store(chanter)

	var silk: LootTable = LootTable.new()
	silk.entries = [_builder.call(&"_entry", &"spider_silk", 1, 1, 3)]
	var clutch: EnemyData = _enemy(
		&"silk_clutch", "Silk Clutch", 8, _save(silk, "res://data/loot_tables/silk_clutch.tres")
	)
	clutch.stats = _stats({&"max_hp": 45, &"defense": 1, &"crit_multiplier": 1.5})
	clutch.gold_chance = 0.0
	clutch.aggro_range = 150.0
	_store(clutch)


func build_bosses() -> void:
	_threadmother()
	_lantern_eater()
	_bellringer()
	_regent()


## Webs that hold you while spiders come: fight in the clear.
func _threadmother() -> void:
	var boss: BossData = _boss(&"threadmother", "The Threadmother", 2900, 3, 42.0)
	boss.phase_thresholds = [0.5]
	boss.phase_attacks = [
		PackedStringArray(["hazard", "fan", "charge", "fan"]),
		PackedStringArray(["summon", "hazard", "charge", "ring", "fan"]),
	]
	boss.phase_cooldowns = [1.3, 1.0]
	boss.phase_speed_bonus = [0.0, 0.25]
	boss.fan_pattern = _pattern(
		"threadmother_fan", {"count": 5, "spread_degrees": 50.0, "waves": 2, "speed": 100.0}
	)
	boss.ring_pattern = _pattern(
		"threadmother_ring", {"count": 14, "spread_degrees": 360.0, "waves": 2, "speed": 62.0}
	)
	boss.charge_speed = 210.0
	boss.charge_damage = 6
	boss.summon_scene = "res://src/entities/enemies/cave_spider.tscn"
	boss.summon_count = 2
	boss.max_adds = 4
	boss.hazard_count = 4
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 5.0
	boss.hazard_slow = 0.45
	boss.hazard_damage = 2
	boss.hazard_spread = 70.0
	boss.hazard_tint = Color(0.9, 0.9, 1.0)
	boss.hazard_region = WEB_ART
	_finish(boss)


## Blinks out of reach and leaves pools of dark where you stood: keep moving.
func _lantern_eater() -> void:
	var boss: BossData = _boss(&"lantern_eater", "The Lantern Eater", 3300, 2, 40.0)
	boss.phase_thresholds = [0.5]
	boss.phase_attacks = [
		PackedStringArray(["fan", "blink", "ring", "hazard"]),
		PackedStringArray(["blink", "spiral", "hazard", "blink", "fan", "summon"]),
	]
	boss.phase_cooldowns = [1.2, 0.9]
	boss.phase_speed_bonus = [0.0, 0.2]
	boss.fan_pattern = _pattern(
		"lantern_eater_fan", {"count": 3, "spread_degrees": 26.0, "waves": 3, "speed": 110.0}
	)
	boss.ring_pattern = _pattern(
		"lantern_eater_ring", {"count": 16, "spread_degrees": 360.0, "speed": 66.0}
	)
	boss.spiral_pattern = _pattern(
		"lantern_eater_spiral",
		{
			"count": 3,
			"spread_degrees": 360.0,
			"waves": 12,
			"wave_delay": 0.1,
			"rotation_per_wave_degrees": 17.0,
			"speed": 72.0
		}
	)
	boss.summon_scene = "res://src/entities/enemies/wisp.tscn"
	boss.summon_count = 1
	boss.max_adds = 2
	boss.hazard_count = 3
	boss.hazard_radius = 26.0
	boss.hazard_lasts = 4.0
	boss.hazard_damage = 4
	boss.hazard_spread = 55.0
	boss.hazard_tint = Color(0.6, 0.35, 1.0)
	_finish(boss)


## Bells fall where you stand: watch the shadows. Slow, but its slam is wide.
func _bellringer() -> void:
	var boss: BossData = _boss(&"drowned_bellringer", "The Drowned Bellringer", 3000, 5, 30.0)
	boss.phase_thresholds = [0.5]
	boss.phase_attacks = [
		PackedStringArray(["hazard", "ring", "slam", "fan"]),
		PackedStringArray(["hazard", "ring", "hazard", "slam", "ring"]),
	]
	boss.phase_cooldowns = [1.4, 1.0]
	boss.phase_speed_bonus = [0.0, 0.3]
	boss.fan_pattern = _pattern(
		"bellringer_fan", {"count": 7, "spread_degrees": 80.0, "waves": 1, "speed": 85.0}
	)
	boss.ring_pattern = _pattern(
		"bellringer_toll",
		{
			"count": 12,
			"spread_degrees": 360.0,
			"waves": 3,
			"wave_delay": 0.5,
			"rotation_per_wave_degrees": 15.0,
			"speed": 56.0
		}
	)
	boss.slam_radius = 52.0
	boss.slam_damage = 7
	boss.slam_windup = 0.9
	boss.hazard_count = 5
	boss.hazard_radius = 20.0
	boss.hazard_delay = 1.0
	boss.hazard_damage = 6
	boss.hazard_spread = 64.0
	boss.hazard_region = BELL_ART
	boss.hazard_falls = true
	_finish(boss)


## A bit of everything, in three phases.
func _regent() -> void:
	var boss: BossData = _boss(&"pale_regent", "The Pale Regent", 4800, 4, 34.0)
	boss.xp = 220
	boss.gold_min = 40
	boss.gold_max = 70
	boss.phase_thresholds = [0.66, 0.33]
	boss.phase_attacks = [
		PackedStringArray(["fan", "ring", "slam", "fan"]),
		PackedStringArray(["summon", "spiral", "hazard", "fan", "slam"]),
		PackedStringArray(["hazard", "blink", "ring", "charge", "spiral", "blink", "fan"]),
	]
	boss.phase_cooldowns = [1.3, 1.1, 0.85]
	boss.phase_speed_bonus = [0.0, 0.1, 0.4]
	boss.fan_pattern = _pattern(
		"regent_fan", {"count": 7, "spread_degrees": 64.0, "waves": 2, "speed": 98.0}
	)
	boss.ring_pattern = _pattern(
		"regent_ring",
		{
			"count": 18,
			"spread_degrees": 360.0,
			"waves": 2,
			"wave_delay": 0.45,
			"rotation_per_wave_degrees": 10.0,
			"speed": 64.0
		}
	)
	boss.spiral_pattern = _pattern(
		"regent_spiral",
		{
			"count": 4,
			"spread_degrees": 360.0,
			"waves": 12,
			"wave_delay": 0.11,
			"rotation_per_wave_degrees": 13.0,
			"speed": 72.0
		}
	)
	boss.slam_radius = 44.0
	boss.slam_damage = 7
	boss.charge_speed = 220.0
	boss.charge_damage = 6
	boss.summon_scene = "res://src/entities/enemies/lampless_cutter.tscn"
	boss.summon_count = 2
	boss.max_adds = 2
	boss.hazard_count = 5
	boss.hazard_radius = 22.0
	boss.hazard_lasts = 2.5
	boss.hazard_damage = 5
	boss.hazard_spread = 75.0
	boss.hazard_tint = Color(0.85, 0.75, 1.0)
	_finish(boss)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var trader: ShopData = ShopData.new()
	trader.id = &"hollow_trader"
	trader.display_name = "Moss's Barrow"
	trader.greeting = "Potions, mostly. Nobody down here buys hats."
	for id: StringName in SHOP:
		trader.stock.append(items[id])
	_save(trader, "res://data/shops/hollow_trader.tres")


func build_quests() -> void:
	var kill: QuestObjective.Kind = QuestObjective.Kind.KILL
	var lamps: QuestData = _quest(&"hollow_1_lamps", "Three Lamps Out")
	lamps.objectives = [
		_builder.call(&"_objective", kill, &"threadmother", 1, "The Threadmother (west)"),
		_builder.call(&"_objective", kill, &"lantern_eater", 1, "The Lantern Eater (north-west)"),
		_builder.call(&"_objective", kill, &"drowned_bellringer", 1, "The Bellringer (north-east)"),
	]
	lamps.offer_lines = [
		"This was a town of four lamps. The Regent put out three, and set something on each.",
		"A weaver in the west. A thing that eats light, past the garden. A bellringer, drowned.",
		"Go in any order you like. Two of them hold his gate shut; all three keep him strong.",
	]
	lamps.reminder_lines = [
		"West, north-west, north-east. The map shows them, and what they carry."
	]
	lamps.complete_lines = ["I saw the posts light up from here. Three! I had stopped counting."]
	lamps.reward_gold = 80
	lamps.reward_xp = 180
	lamps.reward_gear_rarity = ItemData.Rarity.RARE
	_save(lamps, "res://data/quests/hollow_1_lamps.tres")

	var regent: QuestData = _quest(&"hollow_2_regent", "The Pale Regent")
	regent.requires = [&"hollow_1_lamps"]
	regent.objectives = [
		_builder.call(&"_objective", kill, &"pale_regent", 1, "The Pale Regent slain")
	]
	regent.offer_lines = [
		"He asked us to put the lights out so the dark would not look for us. We believed him.",
		"His hall is up the stair, past the gate. Put him out.",
	]
	regent.reminder_lines = ["North, up the Regent's Stair."]
	regent.complete_lines = [
		"It is quiet. I had forgotten that quiet can be good.",
		"He will be back. The Hollow forgets things, even endings. But so will you.",
	]
	regent.reward_gold = 150
	regent.reward_xp = 350
	regent.reward_gear_rarity = ItemData.Rarity.EPIC
	_save(regent, "res://data/quests/hollow_2_regent.tres")


func _quest(id: StringName, title: String) -> QuestData:
	var quest: QuestData = QuestData.new()
	quest.id = id
	quest.title = title
	quest.giver = "Lampkeeper Wyn"
	return quest


func _enemy(id: StringName, label: String, xp: int, loot: LootTable) -> EnemyData:
	var data: EnemyData = EnemyData.new()
	data.id = id
	data.display_name = label
	data.level = LEVELS[id]
	data.xp = xp
	data.gold_min = 2
	data.gold_max = 6
	data.gold_chance = 0.4
	data.loot_table = loot
	return data


func _boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = BossData.new()
	boss.id = id
	boss.display_name = title
	boss.title = title
	boss.level = LEVELS[id]
	boss.stats = _stats(
		{
			&"max_hp": hp,
			&"attack": 2,
			&"defense": defense,
			&"move_speed": speed,
			&"crit_multiplier": 1.5
		}
	)
	boss.xp = 110
	boss.skill_xp_scale = 0.25
	boss.gold_min = 20
	boss.gold_max = 40
	boss.aggro_range = 400.0
	boss.leash_range = 9999.0
	return boss


## Adds the boss's fixed loot list and saves it.
func _finish(boss: BossData) -> void:
	var loot: LootTable = LootTable.new()
	loot.personal = true
	for id: StringName in HollowItems.drops_of(boss.id):
		loot.entries.append(_builder.call(&"_entry", id, 1))
	boss.loot_table = _save(loot, "res://data/loot_tables/%s.tres" % boss.id)
	_store(boss)


func _store(data: EnemyData) -> void:
	_save(data, "res://data/enemies/%s.tres" % data.id)


func _stats(values: Dictionary) -> StatBlock:
	return _builder.call(&"_stats", values)


## A saved pattern; damage 4 and a short wind-up unless `values` say otherwise.
func _pattern(id: String, values: Dictionary) -> BulletPattern:
	var all: Dictionary = {"damage": 4, "wave_delay": 0.28, "windup": 0.45}
	all.merge(values, true)
	return _save(_builder.call(&"_pattern", all), "res://data/patterns/%s.tres" % id)


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
