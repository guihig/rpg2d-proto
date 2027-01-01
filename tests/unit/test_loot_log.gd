extends GutTest
## The loot feed's rows (LootLog): the same thing adds up, gold has its own row,
## rows leave after a while and there are never too many.


func _item(id: StringName) -> ItemData:
	var item: ItemData = ItemData.new()
	item.id = id
	item.display_name = String(id)
	return item


func test_the_same_item_adds_up_and_moves_to_the_bottom() -> void:
	var log_rows: LootLog = LootLog.new()
	var ore: ItemData = _item(&"ore")
	log_rows.add_stack(ItemStack.new(ore, 2))
	log_rows.add_stack(ItemStack.new(_item(&"herb"), 1))
	log_rows.tick(3.0)
	log_rows.add_stack(ItemStack.new(ore, 3))
	assert_eq(log_rows.rows.size(), 2)
	assert_eq(log_rows.rows[1].key, &"ore", "the row that grew is newest")
	assert_eq(log_rows.rows[1].count, 5)
	assert_eq(log_rows.rows[1].age, 0.0, "and its time starts over")
	log_rows.tick(LootLog.HOLD - 1.0)
	assert_eq(log_rows.rows.size(), 1, "the herb's time is up")


func test_gold_has_one_row_and_affixed_gear_never_merges() -> void:
	var log_rows: LootLog = LootLog.new()
	log_rows.add_gold(12)
	log_rows.add_gold(30)
	var sword: ItemData = _item(&"sword")
	var sharp: ItemStack = ItemStack.new(sword, 1)
	sharp.upgrade = 1
	log_rows.add_stack(sharp)
	log_rows.add_stack(sharp.copy(1))
	assert_eq(log_rows.rows.size(), 3)
	assert_eq(log_rows.rows[0].count, 42)
	assert_eq(LootFeed.row_text(log_rows.rows[0]), "+42 gold")


func test_never_more_than_most() -> void:
	var log_rows: LootLog = LootLog.new()
	for i: int in LootLog.MOST + 3:
		log_rows.add_stack(ItemStack.new(_item(StringName("thing_%d" % i)), 1))
	assert_eq(log_rows.rows.size(), LootLog.MOST)
	assert_eq(log_rows.rows[0].key, &"thing_3", "the oldest left first")
