class_name BagSlots
extends RefCounted
## The backpack (BASE_SIZE slots) plus four bag slots, WoW style. Equipping a
## bag grows `inventory`; removing one shrinks it, which only works if what
## was stored past the new end fits in the space that stays (plus room for
## the bag itself). Equipping with all four slots full swaps out the smallest.

signal changed

const COUNT: int = 4
const BASE_SIZE: int = 16
## Largest possible backpack (four of the biggest bags).
const MAX_SIZE: int = BASE_SIZE + COUNT * 10

var inventory: Inventory
var bags: Array[ItemStack] = []


func _init(p_inventory: Inventory = null) -> void:
	inventory = p_inventory
	bags.resize(COUNT)


func bag(index: int) -> BagData:
	return bags[index].item as BagData if bags[index] != null else null


func capacity() -> int:
	var total: int = BASE_SIZE
	for i: int in COUNT:
		if bags[i] != null:
			total += bag(i).slots
	return total


## Equips the bag in inventory slot `index`. Returns "" or why it can't.
func equip_from(index: int) -> String:
	var stack: ItemStack = inventory.slots[index]
	var new_bag: BagData = stack.item as BagData if stack != null else null
	if new_bag == null:
		return "That's not a bag."
	var target: int = bags.find(null)
	if target < 0:
		target = _smallest()
		if bag(target).slots >= new_bag.slots:
			return "All your bags are at least that big."
	inventory.slots[index] = bags[target]  # swap out (null if the slot was empty)
	bags[target] = stack
	inventory.resize(capacity())
	changed.emit()
	return ""


## Moves bag `index` back into the backpack. Returns "" or why it can't.
func unequip(index: int) -> String:
	if bags[index] == null:
		return "No bag there."
	var new_size: int = capacity() - bag(index).slots
	var outside: Array[ItemStack] = []
	for i: int in range(new_size, inventory.size()):
		if inventory.slots[i] != null:
			outside.append(inventory.slots[i])
	var free: Array[int] = []
	for i: int in new_size:
		if inventory.slots[i] == null:
			free.append(i)
	var needed: int = outside.size() + 1
	if free.size() < needed:
		return (
			"Free %d more slot%s first."
			% [needed - free.size(), "" if needed - free.size() == 1 else "s"]
		)
	for stack: ItemStack in outside:
		inventory.slots[free.pop_front()] = stack
	inventory.slots[free.pop_front()] = bags[index]
	bags[index] = null
	inventory.resize(new_size)
	changed.emit()
	return ""


func to_array() -> Array:
	return bags.map(func(s: ItemStack) -> Variant: return s.to_dict() if s != null else null)


## Restores bags (non-bags and unknown ids are dropped) and sizes the inventory.
func load_array(data: Array) -> void:
	bags.fill(null)
	for i: int in mini(data.size(), COUNT):
		if data[i] is Dictionary:
			var stack: ItemStack = ItemStack.from_dict(data[i])
			if stack != null and stack.item is BagData:
				bags[i] = stack
	inventory.resize(capacity())
	changed.emit()


func _smallest() -> int:
	var best: int = 0
	for i: int in COUNT:
		if bag(i).slots < bag(best).slots:
			best = i
	return best
