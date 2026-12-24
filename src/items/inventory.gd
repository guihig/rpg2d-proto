class_name Inventory
extends RefCounted
## Fixed-size slot inventory with stacking. Pure data: UI listens to `changed`.
## Items with rolled affixes or upgrades are unique and always take their own slot.

signal changed

const POUCH_SIZE: int = 24
## A pouch grows by a row of this many slots when it is full.
const POUCH_ROW: int = 8

var slots: Array[ItemStack] = []
## Where materials go instead of the slots (the hero's bag has one, the stash
## doesn't). It grows, so it always has room; counting, removing and clearing
## include it. Null = materials take slots like everything else.
var pouch: Inventory
## With a quiver on the belt (ToolBelt) arrows go in the pouch too.
var quiver_worn: bool = false
## Adds slots instead of turning things away (pouches).
var grows: bool = false


func _init(size: int = 24) -> void:
	slots.resize(size)


func add_pouch() -> void:
	pouch = Inventory.new(POUCH_SIZE)
	pouch.grows = true
	pouch.changed.connect(changed.emit)


func size() -> int:
	return slots.size()


## Changes the number of slots. Shrinking drops whatever was past the end, so
## callers move those items first (BagSlots.unequip does).
func resize(new_size: int) -> void:
	if new_size == slots.size():
		return
	slots.resize(new_size)
	changed.emit()


## Adds plain items, filling existing stacks first. Returns how many did NOT fit.
func add(item: ItemData, count: int = 1) -> int:
	return add_stack(ItemStack.new(item, count))


## Adds a stack (plain or unique). Returns how many did NOT fit.
func add_stack(stack: ItemStack) -> int:
	if goes_in_pouch(stack.item):
		return pouch.add_stack(stack)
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
	if grows:
		_grow_for(ceili(float(left) / item.stack_size))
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


func goes_in_pouch(item: ItemData) -> bool:
	return pouch != null and (item.is_material() or (quiver_worn and item is AmmoData))


## Every stack carried, the pouch's too.
func all_stacks() -> Array[ItemStack]:
	var out: Array[ItemStack] = []
	for stack: ItemStack in slots + (pouch.slots if pouch != null else [] as Array[ItemStack]):
		if stack != null:
			out.append(stack)
	return out


## Moves the materials in the slots, and those among `others`, to the pouch.
## Returns the rest of `others`.
func stow_materials(others: Array[ItemStack] = []) -> Array[ItemStack]:
	var rest: Array[ItemStack] = []
	for stack: ItemStack in others:
		if add_stack_to_pouch(stack) > 0:
			rest.append(stack)
	for i: int in slots.size():
		if slots[i] != null and add_stack_to_pouch(slots[i]) == 0:
			slots[i] = null
	changed.emit()
	return rest


## How many of `stack` the pouch did not take (all, if it isn't a material).
func add_stack_to_pouch(stack: ItemStack) -> int:
	return pouch.add_stack(stack) if goes_in_pouch(stack.item) else stack.count


func _grow_for(stacks: int) -> void:
	while slots.count(null) < stacks:
		slots.resize(slots.size() + POUCH_ROW)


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
	if pouch != null and removed < count:
		removed += pouch.remove(item_id, count - removed)
	if removed > 0:
		changed.emit()
	return removed


## Merges partial stacks, then orders: gear `class_data` can use, other gear,
## consumables, materials; within a group by slot, rarity (best first), name.
## Empty slots end up at the back.
func sort(class_data: ClassData = null) -> void:
	var merged: Array[ItemStack] = []
	for stack: ItemStack in slots:
		if stack == null:
			continue
		if not stack.is_unique():
			for other: ItemStack in merged:
				if stack.count == 0:
					break
				if other.can_stack_with(stack) and other.count < other.item.stack_size:
					var moved: int = mini(stack.count, other.item.stack_size - other.count)
					other.count += moved
					stack.count -= moved
		if stack.count > 0:
			merged.append(stack)
	merged.sort_custom(
		func(a: ItemStack, b: ItemStack) -> bool:
			return _key_less(_sort_key(a, class_data), _sort_key(b, class_data))
	)
	for i: int in slots.size():
		slots[i] = merged[i] if i < merged.size() else null
	if pouch != null:
		pouch.sort(class_data)
	changed.emit()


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
	return total + (pouch.count_of(item_id) if pouch != null else 0)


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
	if pouch != null:
		pouch.clear()
	changed.emit()


## Save data: one entry per slot (null for empty).
func to_array() -> Array:
	var result: Array = []
	for stack: ItemStack in slots:
		result.append(stack.to_dict() if stack != null else null)
	return result


## Restores slots from to_array() data; unknown items are skipped. Returns the
## stacks that didn't fit (saved with a bigger inventory), packed into free
## slots first.
func load_array(data: Array) -> Array[ItemStack]:
	slots.fill(null)
	if grows and data.size() > slots.size():
		slots.resize(data.size())
	var overflow: Array[ItemStack] = []
	for i: int in data.size():
		if not data[i] is Dictionary:
			continue
		var stack: ItemStack = ItemStack.from_dict(data[i])
		if stack == null:
			continue
		if i < slots.size():
			slots[i] = stack
		else:
			overflow.append(stack)
	var left: Array[ItemStack] = []
	for stack: ItemStack in overflow:
		var index: int = free_slot()
		if index >= 0:
			slots[index] = stack
		else:
			left.append(stack)
	changed.emit()
	return left


static func _sort_key(stack: ItemStack, class_data: ClassData) -> Array:
	var item: ItemData = stack.item
	var equipment: EquipmentData = item as EquipmentData
	var group: int = 3
	var slot: int = 0
	if equipment != null:
		group = 0 if class_data == null or class_data.can_use(item) else 1
		slot = equipment.slot
	elif item is BagData or item is ToolData:
		group = 1
		slot = 99 if item is BagData else 98
	elif item.is_usable() or item is AmmoData:
		group = 2
	return [
		group,
		slot,
		-item.rarity,
		item.display_name,
		-stack.affixes.size() - stack.upgrade,
		-stack.count
	]


static func _key_less(a: Array, b: Array) -> bool:
	for i: int in a.size():
		if a[i] != b[i]:
			return a[i] < b[i]
	return false


## The slot of the healing item to drink when `missing` HP is gone: the weakest
## one that heals all of it, else the strongest. -1 when there is none.
func best_heal_slot(missing: int) -> int:
	var best: int = -1
	for i: int in slots.size():
		if slots[i] == null or slots[i].item.heal_amount <= 0:
			continue
		if best < 0:
			best = i
			continue
		var heal: int = slots[i].item.heal_amount
		var best_heal: int = slots[best].item.heal_amount
		var covers: bool = heal >= missing
		var best_covers: bool = best_heal >= missing
		if (
			(covers and (not best_covers or heal < best_heal))
			or (not covers and not best_covers and heal > best_heal)
		):
			best = i
	return best
