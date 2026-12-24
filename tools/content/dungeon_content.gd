extends RefCounted
## What the content of an open dungeon is made with (hollow_content.gd,
## burrows_content.gd, heart_content.gd extend this): enemies, bosses with their
## fixed loot list, bullet patterns, the village's shop and quests. Saving goes
## through tools/build_content.gd.

const DungeonGear = preload("res://tools/content/dungeon_gear.gd")
const RangedContent = preload("res://tools/content/ranged_content.gd")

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
