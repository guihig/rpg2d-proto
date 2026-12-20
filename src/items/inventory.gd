class_name Inventory
extends RefCounted
## Fixed-size slot inventory with stacking. Pure data: UI listens to `changed`.

signal changed

var slots: Array[ItemStack] = []


func _init(size: int = 24) -> void:
	slots.resize(size)


func size() -> int:
	return slots.size()


## Adds items, filling existing stacks first. Returns how many did NOT fit.
func add(item: ItemData, count: int = 1) -> int:
	var left: int = count
	for stack: ItemStack in slots:
		if left == 0:
			break
		if stack != null and stack.item.id == item.id and stack.count < item.stack_size:
			var moved: int = mini(left, item.stack_size - stack.count)
			stack.count += moved
			left -= moved
	for i: int in slots.size():
		if left == 0:
			break
		if slots[i] == null:
			var moved: int = mini(left, item.stack_size)
			slots[i] = ItemStack.new(item, moved)
			left -= moved
	if left != count:
		changed.emit()
	return left


## Removes up to `count` of an item. Returns how many were removed.
func remove(item_id: StringName, count: int = 1) -> int:
	var removed: int = 0
	for i: int in range(slots.size() - 1, -1, -1):
		if removed == count:
			break
		var stack: ItemStack = slots[i]
		if stack != null and stack.item.id == item_id:
			var taken: int = mini(count - removed, stack.count)
			stack.count -= taken
			removed += taken
			if stack.count == 0:
				slots[i] = null
	if removed > 0:
		changed.emit()
	return removed


func count_of(item_id: StringName) -> int:
	var total: int = 0
	for stack: ItemStack in slots:
		if stack != null and stack.item.id == item_id:
			total += stack.count
	return total


func used_slots() -> int:
	return slots.size() - slots.count(null)


func clear() -> void:
	slots.fill(null)
	changed.emit()
