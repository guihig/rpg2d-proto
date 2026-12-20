extends GutTest

var inv: Inventory


func _item(id: StringName, stack: int) -> ItemData:
	var item: ItemData = ItemData.new()
	item.id = id
	item.stack_size = stack
	return item


func before_each() -> void:
	inv = Inventory.new(3)


func test_add_stacks_before_new_slot() -> void:
	var potion: ItemData = _item(&"potion", 10)
	inv.add(potion, 4)
	inv.add(potion, 3)
	assert_eq(inv.used_slots(), 1)
	assert_eq(inv.count_of(&"potion"), 7)


func test_overflowing_stack_spills_to_next_slot() -> void:
	var potion: ItemData = _item(&"potion", 10)
	assert_eq(inv.add(potion, 15), 0)
	assert_eq(inv.used_slots(), 2)


func test_returns_leftover_when_full() -> void:
	var sword: ItemData = _item(&"sword", 1)
	assert_eq(inv.add(sword, 5), 2)
	assert_eq(inv.used_slots(), 3)


func test_remove_across_stacks_and_frees_slots() -> void:
	var potion: ItemData = _item(&"potion", 5)
	inv.add(potion, 8)
	assert_eq(inv.remove(&"potion", 6), 6)
	assert_eq(inv.count_of(&"potion"), 2)
	assert_eq(inv.used_slots(), 1)


func test_remove_more_than_owned() -> void:
	inv.add(_item(&"gem", 5), 2)
	assert_eq(inv.remove(&"gem", 9), 2)
	assert_eq(inv.used_slots(), 0)


func test_changed_signal() -> void:
	watch_signals(inv)
	inv.add(_item(&"gem", 5), 1)
	assert_signal_emitted(inv, "changed")


func test_no_signal_when_nothing_fits() -> void:
	var sword: ItemData = _item(&"sword", 1)
	inv.add(sword, 3)
	watch_signals(inv)
	inv.add(sword, 1)
	assert_signal_not_emitted(inv, "changed")


func test_sort_merges_compacts_and_orders() -> void:
	var warrior: ClassData = load("res://data/classes/warrior.tres")
	var inv: Inventory = Inventory.new(8)
	var potion: ItemData = ItemDB.get_item(&"health_potion")
	var ore: ItemData = ItemDB.get_item(&"iron_ore")
	inv.slots[0] = ItemStack.new(ore, 2)
	inv.slots[2] = ItemStack.new(potion, 3)
	inv.slots[3] = ItemStack.new(ItemDB.get_item(&"oak_wand"), 1)
	inv.slots[5] = ItemStack.new(potion, 4)
	inv.slots[6] = ItemStack.new(ItemDB.get_item(&"battle_axe"), 1)
	inv.slots[7] = ItemStack.new(ItemDB.get_item(&"training_sword"), 1)
	watch_signals(inv)
	inv.sort(warrior)
	assert_signal_emitted(inv, "changed")
	var ids: Array = []
	for stack: ItemStack in inv.slots:
		ids.append(stack.item.id if stack != null else &"")
	assert_eq(
		ids,
		[
			&"battle_axe",
			&"training_sword",
			&"oak_wand",
			&"health_potion",
			&"iron_ore",
			&"",
			&"",
			&""
		],
		"warrior gear (rare first), unusable gear, potions, materials, then empty"
	)
	assert_eq(inv.slots[3].count, 7, "potion stacks merged")


func test_sort_respects_stack_size_and_keeps_affixed_items_apart() -> void:
	var inv: Inventory = Inventory.new(6)
	var potion: ItemData = ItemDB.get_item(&"health_potion")
	for i: int in 3:
		inv.slots[i] = ItemStack.new(potion, potion.stack_size - 1)
	var sword: ItemData = ItemDB.get_item(&"iron_sword")
	var plain: ItemStack = ItemStack.new(sword, 1)
	var rolled: ItemStack = ItemStack.new(sword, 1)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3
	rolled.roll_affixes(rng)
	inv.slots[3] = plain
	inv.slots[4] = rolled
	inv.sort()
	assert_eq(inv.slots[0], rolled, "more affixes first")
	assert_eq(inv.slots[1], plain)
	var total: int = 0
	for i: int in range(2, 6):
		if inv.slots[i] != null:
			assert_lte(inv.slots[i].count, potion.stack_size)
			total += inv.slots[i].count
	assert_eq(total, (potion.stack_size - 1) * 3, "no potions lost")
