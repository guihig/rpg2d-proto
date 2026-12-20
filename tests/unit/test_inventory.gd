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
