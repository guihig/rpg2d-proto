class_name Inventory
extends RefCounted
## Fixed-size slot inventory with stacking. Pure data: UI listens to `changed`.
## Items with rolled affixes are unique and always take their own slot.

signal changed

var slots: Array[ItemStack] = []


func _init(size: int = 24) -> void:
	slots.resize(size)


func size() -> int:
	return slots.size()


## Adds plain items, filling existing stacks first. Returns how many did NOT fit.
func add(item: ItemData, count: int = 1) -> int:
	return add_stack(ItemStack.new(item, count))


## Adds a stack (plain or unique). Returns how many did NOT fit.
func add_stack(stack: ItemStack) -> int:
	var left: int = stack.count
	if stack.is_unique():
		var index: int = free_slot()
		if index < 0:
			return left
		slots[index] = stack
		changed.emit()
		return 0
	var item: ItemData = stack.item
	for existing: ItemStack in slots:
		if left == 0:
			break
		if existing != null and existing.can_stack_with(stack) and existing.count < item.stack_size:
			var moved: int = mini(left, item.stack_size - existing.count)
			existing.count += moved
			left -= moved
	for i: int in slots.size():
		if left == 0:
			break
		if slots[i] == null:
			var moved: int = mini(left, item.stack_size)
			slots[i] = ItemStack.new(item, moved)
			left -= moved
	if left != stack.count:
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


## Removes and returns `count` items from slot `index` (whole stack if count <= 0).
func take(index: int, count: int = 0) -> ItemStack:
	var stack: ItemStack = slots[index]
	if stack == null:
		return null
	if count <= 0 or count >= stack.count:
		slots[index] = null
		changed.emit()
		return stack
	stack.count -= count
	var part: ItemStack = ItemStack.new(stack.item, count)
	changed.emit()
	return part


func count_of(item_id: StringName) -> int:
	var total: int = 0
	for stack: ItemStack in slots:
		if stack != null and stack.item.id == item_id:
			total += stack.count
	return total


## Index of the first slot holding `item_id`, or -1.
func find(item_id: StringName) -> int:
	for i: int in slots.size():
		if slots[i] != null and slots[i].item.id == item_id:
			return i
	return -1


## Index of the first empty slot, or -1 if full.
func free_slot() -> int:
	return slots.find(null)


func used_slots() -> int:
	return slots.size() - slots.count(null)


func clear() -> void:
	slots.fill(null)
	changed.emit()


## Save data: one entry per slot (null for empty).
func to_array() -> Array:
	var result: Array = []
	for stack: ItemStack in slots:
		result.append(stack.to_dict() if stack != null else null)
	return result


## Restores slots from to_array() data; unknown items are skipped.
func load_array(data: Array) -> void:
	slots.fill(null)
	for i: int in mini(data.size(), slots.size()):
		if data[i] is Dictionary:
			slots[i] = ItemStack.from_dict(data[i])
	changed.emit()
