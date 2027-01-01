extends RefCounted
## What the content of an open dungeon is made with (every <id>_content.gd of a
## dungeon extends this): enemies, bosses with their
## fixed loot list, bullet patterns, the village's shop and quests. Saving goes
## through tools/build_content.gd.

const DungeonGear = preload("res://tools/content/dungeon_gear.gd")
const RangedContent = preload("res://tools/content/ranged_content.gd")

## Gear tier -> the tables ordinary enemies drop from: potions, gear.
const TIER_LOOT: Dictionary[int, Array] = {
	1: ["potions", "gear_fine"],
	2: ["potions_amber", "gear_amber"],
	3: ["potions_marches", "gear_marches"],
	4: ["potions_tide", "gear_tide"],
	5: ["potions_brass", "gear_brass"],
	6: ["potions_sky", "gear_sky"],
}

var _builder: Object
## Enemy and boss id -> level.
var _levels: Dictionary[StringName, int]
## Who gives the dungeon's quests.
var _giver: String


func _init(builder: Object, levels: Dictionary[StringName, int], giver: String) -> void:
	_builder = builder
	_levels = levels
	_giver = giver


func _shop(
	id: StringName,
	title: String,
	greeting: String,
	stock: Array[StringName],
	items: Dictionary[StringName, ItemData]
) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = id
	shop.display_name = title
	shop.greeting = greeting
	for item: StringName in RangedContent.SHOP_ARROWS + stock:
		shop.stock.append(items[item])
	_save(shop, "res://data/shops/%s.tres" % id)


func _quest(id: StringName, title: String) -> QuestData:
	var quest: QuestData = QuestData.new()
	quest.id = id
	quest.title = title
	quest.giver = _giver
	return quest


func _enemy(id: StringName, label: String, xp: int, loot: LootTable) -> EnemyData:
	var data: EnemyData = EnemyData.new()
	data.id = id
	data.display_name = label
	data.level = _levels[id]
	data.xp = xp
	data.gold_min = 2
	data.gold_max = 6
	data.gold_chance = 0.4
	data.loot_table = loot
	return data


## An enemy from a row like those of amber_content.gd, whose loot fits gear `tier`:
## [name, XP, stats, {field: value}, [least gold, most gold, chance],
## [weight of nothing, {item: weight}]]. Its HP comes from EnemyRoles.TOUGHNESS.
func _enemy_row(id: StringName, def: Array, tier: int = 2) -> void:
	var finds: Array = TIER_LOOT[tier]
	var loot: LootTable = LootTable.new()
	loot.nothing_weight = def[5][0]
	loot.entries = [
		_builder.call(&"_sub", load("res://data/loot_tables/%s.tres" % finds[0]), 3),
		_builder.call(&"_sub", load("res://data/loot_tables/%s.tres" % finds[1]), 3),
	]
	for item: StringName in def[5][1]:
		loot.entries.append(_builder.call(&"_entry", item, def[5][1][item], 1, 2))
	var path: String = "res://data/loot_tables/%s.tres" % id
	var data: EnemyData = _enemy(id, def[0], def[1], _save(loot, path))
	data.stats = _stats(def[2])
	data.stats.max_hp = data.level * 4
	data.stats.crit_multiplier = 1.5
	for field: String in def[3]:
		data.set(field, def[3][field])
	data.gold_min = def[4][0]
	data.gold_max = def[4][1]
	data.gold_chance = def[4][2]
	_store(data)


## A boss of tier 2: it hits as hard as the enemies of its level do.
func _tier_2_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _boss(id, title, hp, defense, speed)
	boss.stats.attack = 6
	boss.xp = 420 + 70 * (boss.level - 11)
	boss.gold_min = 60
	boss.gold_max = 110
	return boss


## The same for tier 3.
func _tier_3_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _boss(id, title, hp, defense, speed)
	boss.stats.attack = 9
	boss.xp = 910 + 70 * (boss.level - 18)
	boss.gold_min = 110
	boss.gold_max = 190
	return boss


## The same for tier 4.
func _tier_4_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _boss(id, title, hp, defense, speed)
	boss.stats.attack = 10
	boss.xp = 1450 + 90 * (boss.level - 25)
	boss.gold_min = 170
	boss.gold_max = 280
	return boss


## The same for tier 5.
func _tier_5_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _tier_4_boss(id, title, hp, defense, speed)
	boss.gold_min = 230
	boss.gold_max = 380
	return boss


## The same for tier 6.
func _tier_6_boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = _tier_4_boss(id, title, hp, defense, speed)
	boss.gold_min = 300
	boss.gold_max = 500
	return boss


## A quest from a row, that pays in gear of `tier`.
func _quest_row(id: StringName, def: Array, tier: int = 2) -> void:
	var quest: QuestData = _quest(id, def[0])
	quest.requires.assign(def[1])
	for goal: Array in def[2]:
		quest.objectives.append(_builder.call(&"_objective", goal[0], goal[1], goal[2], goal[3]))
	quest.offer_lines = PackedStringArray(def[3])
	quest.reminder_lines = PackedStringArray(def[4])
	quest.complete_lines = PackedStringArray(def[5])
	quest.reward_gold = def[6]
	quest.reward_xp = def[7]
	quest.reward_gear_rarity = def[8]
	quest.reward_gear_tier = tier
	_save(quest, "res://data/quests/%s.tres" % id)


func _boss(id: StringName, title: String, hp: int, defense: int, speed: float) -> BossData:
	var boss: BossData = BossData.new()
	boss.id = id
	boss.display_name = title
	boss.title = title
	boss.level = _levels[id]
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
	for drop: Array in DungeonGear.drops_of(boss.id):
		loot.entries.append(_builder.call(&"_entry", drop[0], drop[1]))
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
