extends RefCounted
## Open-world content for tools/build_content.gd (docs/OPEN_WORLD.md): the
## meadow enemies (Thornback Boar, Dewling) with their loot, and the base
## level of every enemy (EnemyData.level; camps field them at other levels).
##
## Balance: Hearthmeadow is levels 1–3. A boar is a slow, hard-hitting charger
## (telegraphed 0.6 s, so it can be dodged); dewlings are weak and keep their
## distance, spitting slow rings. Both give a little less XP than cave enemies,
## since camps respawn.

## Enemy id -> base level. Dungeon enemies sit at their dungeon's range.
const LEVELS: Dictionary[StringName, int] = {
	&"dewling": 1,
	&"thornback_boar": 2,
	&"cave_spider": 2,
	&"cave_bat": 2,
	&"wisp": 4,
	&"hollow_shade": 5,
	&"hollow_warden": 6,
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func build_enemies() -> void:
	var potions: LootTable = load("res://data/loot_tables/potions.tres")
	var gear: LootTable = load("res://data/loot_tables/gear.tres")

	var boar_loot: LootTable = LootTable.new()
	boar_loot.nothing_weight = 22
	boar_loot.entries = [_sub(potions, 3), _sub(gear, 1)]
	var boar: EnemyData = EnemyData.new()
	boar.id = &"thornback_boar"
	boar.display_name = "Thornback Boar"
	boar.stats = _builder.call(
		&"_stats", {&"max_hp": 14, &"attack": 2, &"move_speed": 52.0, &"crit_multiplier": 1.5}
	)
	boar.xp = 4
	boar.gold_min = 1
	boar.gold_max = 4
	boar.gold_chance = 0.3
	boar.loot_table = _save(boar_loot, "res://data/loot_tables/thornback_boar.tres")
	boar.aggro_range = 100.0
	boar.leash_range = 220.0
	boar.attack_range = 60.0
	boar.attack_cooldown = 1.8
	_save(boar, "res://data/enemies/thornback_boar.tres")

	var rings: BulletPattern = _save(
		(
			_builder
			. call(
				&"_pattern",
				{
					"count": 6,
					"spread_degrees": 360.0,
					"speed": 50.0,
					"damage": 2,
					"waves": 1,
					"windup": 0.5,
				}
			)
		),
		"res://data/patterns/dewling_ring.tres"
	)
	var dew_loot: LootTable = LootTable.new()
	dew_loot.nothing_weight = 24
	dew_loot.entries = [_sub(potions, 3), _sub(gear, 1)]
	var dewling: EnemyData = EnemyData.new()
	dewling.id = &"dewling"
	dewling.display_name = "Dewling"
	dewling.stats = _builder.call(
		&"_stats", {&"max_hp": 7, &"attack": 1, &"move_speed": 38.0, &"crit_multiplier": 1.5}
	)
	dewling.xp = 2
	dewling.gold_min = 1
	dewling.gold_max = 2
	dewling.gold_chance = 0.3
	dewling.loot_table = _save(dew_loot, "res://data/loot_tables/dewling.tres")
	dewling.aggro_range = 120.0
	dewling.leash_range = 200.0
	dewling.attack_range = 110.0
	dewling.attack_cooldown = 2.0
	dewling.preferred_distance = 70.0
	dewling.patterns = [rings]
	_save(dewling, "res://data/enemies/dewling.tres")


## Sets EnemyData.level on every saved enemy (call after all are built).
func apply_levels() -> void:
	for id: StringName in LEVELS:
		var path: String = "res://data/enemies/%s.tres" % id
		var data: EnemyData = load(path)
		if data == null:
			push_error("World content: no enemy %s" % id)
			continue
		data.level = LEVELS[id]
		ResourceSaver.save(data, path)


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)


func _sub(table: LootTable, weight: int) -> LootEntry:
	return _builder.call(&"_sub", table, weight)
