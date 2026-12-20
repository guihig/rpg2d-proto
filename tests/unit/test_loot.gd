extends GutTest
## LootTable rolls and validation, including the real tables in data/.


func _item(id: StringName, stack: int = 99) -> ItemData:
	var item: ItemData = ItemData.new()
	item.id = id
	item.stack_size = stack
	return item


func _entry(item: ItemData, weight: int, lo: int = 1, hi: int = 1) -> LootEntry:
	var entry: LootEntry = LootEntry.new()
	entry.item = item
	entry.weight = weight
	entry.min_count = lo
	entry.max_count = hi
	return entry


func _rng(seed_value: int = 7) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_empty_table_drops_nothing() -> void:
	assert_eq(LootTable.new().roll(_rng()).size(), 0)


func test_guaranteed_always_drops() -> void:
	var table: LootTable = LootTable.new()
	table.rolls = 0
	table.guaranteed = [_entry(_item(&"key"), 1)]
	for i: int in 20:
		assert_eq(table.roll(_rng(i)).size(), 1)


func test_only_nothing_weight_drops_nothing() -> void:
	var table: LootTable = LootTable.new()
	table.nothing_weight = 10
	assert_eq(table.roll(_rng()).size(), 0)


func test_same_seed_same_result() -> void:
	var table: LootTable = LootTable.new()
	table.rolls = 5
	table.entries = [_entry(_item(&"a"), 1), _entry(_item(&"b"), 1), _entry(_item(&"c"), 1)]
	assert_eq(str(table.roll(_rng(42))), str(table.roll(_rng(42))))


func test_weights_are_respected() -> void:
	var table: LootTable = LootTable.new()
	table.nothing_weight = 1
	table.entries = [_entry(_item(&"common"), 3)]
	var rng: RandomNumberGenerator = _rng()
	var hits: int = 0
	for i: int in 4000:
		hits += table.roll(rng).size()
	# Expected 75%; allow a generous margin.
	assert_between(hits, 2800, 3200)


func test_counts_within_range() -> void:
	var table: LootTable = LootTable.new()
	table.entries = [_entry(_item(&"gold"), 1, 2, 5)]
	var rng: RandomNumberGenerator = _rng()
	for i: int in 50:
		var count: int = table.roll(rng)[0].count
		assert_between(count, 2, 5)


func test_sub_table_and_merge() -> void:
	var potion: ItemData = _item(&"potion")
	var sub: LootTable = LootTable.new()
	sub.entries = [_entry(potion, 1)]
	var table: LootTable = LootTable.new()
	table.rolls = 3
	var sub_entry: LootEntry = LootEntry.new()
	sub_entry.sub_table = sub
	table.entries = [sub_entry]
	var drops: Array[ItemStack] = table.roll(_rng())
	assert_eq(drops.size(), 1, "three potion rolls merge into one stack")
	assert_eq(drops[0].count, 3)


func test_validate_finds_problems() -> void:
	var table: LootTable = LootTable.new()
	var bad: LootEntry = LootEntry.new()
	bad.min_count = 3
	bad.max_count = 1
	table.entries = [bad]
	assert_eq(table.validate().size(), 2)


func test_validate_finds_cycles() -> void:
	var a: LootTable = LootTable.new()
	var b: LootTable = LootTable.new()
	var to_b: LootEntry = LootEntry.new()
	to_b.sub_table = b
	var to_a: LootEntry = LootEntry.new()
	to_a.sub_table = a
	a.entries = [to_b]
	b.entries = [to_a]
	assert_gt(a.validate().size(), 0)


func test_all_data_loot_tables_are_valid() -> void:
	var dir: String = "res://data/loot_tables/"
	var files: PackedStringArray = DirAccess.get_files_at(dir)
	assert_gt(files.size(), 0)
	for file: String in files:
		if not file.ends_with(".tres"):
			continue
		var table: LootTable = load(dir + file)
		assert_not_null(table, file)
		assert_eq(table.validate(), [] as Array[String], file)


## Small enemies drop items rarely; gear is rarer still (polish pass).
func test_regular_enemy_drop_rates_are_low() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	for id: String in ["cave_spider", "cave_bat", "wisp", "hollow_shade"]:
		var table: LootTable = load("res://data/loot_tables/%s.tres" % id)
		var drops: int = 0
		var gear: int = 0
		for i: int in 2000:
			var rolled: Array = table.roll(rng)
			drops += rolled.size()
			for stack: ItemStack in rolled:
				if stack.item is EquipmentData:
					gear += 1
		assert_lt(drops / 2000.0, 0.5, "%s items per kill" % id)
		assert_lt(gear / 2000.0, 0.17, "%s gear per kill" % id)
	var data: EnemyData = load("res://data/enemies/cave_spider.tres")
	assert_lt(data.gold_chance, 1.0, "gold is not guaranteed")
