class_name LootTable
extends Resource
## Weighted loot table. roll() is pure given an RNG, so drops are reproducible.
##
## Each of `rolls` picks one entry by weight; `nothing_weight` is the weight of
## "no drop". `guaranteed` entries always drop. Entries may point to sub-tables.

const MAX_DEPTH: int = 8

## A boss's fixed list (dungeon bosses): exactly one of the entries that
## suit the hero's class (is_for) drops, and nothing is swapped for something off the list.
@export var personal: bool = false
@export_range(0, 20) var rolls: int = 1
@export_range(0, 100000) var nothing_weight: int = 0
@export var entries: Array[LootEntry] = []
@export var guaranteed: Array[LootEntry] = []


func roll(rng: RandomNumberGenerator) -> Array[ItemStack]:
	var out: Array[ItemStack] = []
	_roll_into(rng, out, 0)
	return merge_stacks(out)


## What drops for a hero of `class_data`.
func roll_for(class_data: ClassData, rng: RandomNumberGenerator) -> Array[ItemStack]:
	if not personal:
		return roll(rng)
	var usable: LootTable = LootTable.new()
	usable.entries = entries_for(class_data)
	return usable.roll(rng)


## The entries a hero of `class_data` can use.
func entries_for(class_data: ClassData) -> Array[LootEntry]:
	return entries.filter(func(e: LootEntry) -> bool: return is_for(e.item, class_data))


## Whether `item` is worth dropping for the class: gear it can use and that wasn't
## made for another one, or anything that isn't gear.
static func is_for(item: ItemData, class_data: ClassData) -> bool:
	var gear: EquipmentData = item as EquipmentData
	if gear == null:
		return true
	return gear.made_for in [&"", class_data.id] and class_data.can_use(gear)


func _roll_into(rng: RandomNumberGenerator, out: Array[ItemStack], depth: int) -> void:
	if depth > MAX_DEPTH:
		push_error("LootTable: sub-table nesting deeper than %d (cycle?)" % MAX_DEPTH)
		return
	for entry: LootEntry in guaranteed:
		_resolve(entry, rng, out, depth)
	for i: int in rolls:
		var entry: LootEntry = pick_entry(rng)
		if entry != null:
			_resolve(entry, rng, out, depth)


## Picks one entry by weight, or null for "nothing".
func pick_entry(rng: RandomNumberGenerator) -> LootEntry:
	var total: int = nothing_weight
	for entry: LootEntry in entries:
		total += entry.weight
	if total <= 0:
		return null
	var r: int = rng.randi_range(0, total - 1)
	if r < nothing_weight:
		return null
	r -= nothing_weight
	for entry: LootEntry in entries:
		if r < entry.weight:
			return entry
		r -= entry.weight
	return null


func _resolve(
	entry: LootEntry, rng: RandomNumberGenerator, out: Array[ItemStack], depth: int
) -> void:
	if entry.sub_table != null:
		entry.sub_table._roll_into(rng, out, depth + 1)
	elif entry.item != null:
		var count: int = rng.randi_range(entry.min_count, maxi(entry.min_count, entry.max_count))
		out.append(ItemStack.new(entry.item, count))


## Combines stacks of the same item id (order of first appearance is kept).
static func merge_stacks(stacks: Array[ItemStack]) -> Array[ItemStack]:
	var merged: Array[ItemStack] = []
	var by_id: Dictionary[StringName, ItemStack] = {}
	for stack: ItemStack in stacks:
		if by_id.has(stack.item.id):
			by_id[stack.item.id].count += stack.count
		else:
			var copy: ItemStack = ItemStack.new(stack.item, stack.count)
			by_id[stack.item.id] = copy
			merged.append(copy)
	return merged


## Returns human-readable problems (empty = valid). Run from tests over data/.
func validate(path: Array[LootTable] = []) -> Array[String]:
	var errors: Array[String] = []
	if self in path:
		errors.append("cycle through %s" % resource_path)
		return errors
	var next_path: Array[LootTable] = path.duplicate()
	next_path.append(self)
	for entry: LootEntry in entries + guaranteed:
		if entry == null:
			errors.append("%s: null entry" % resource_path)
			continue
		if entry.item == null and entry.sub_table == null:
			errors.append("%s: entry with neither item nor sub_table" % resource_path)
		if entry.min_count > entry.max_count:
			errors.append("%s: min_count > max_count" % resource_path)
		if entry.sub_table != null:
			errors.append_array(entry.sub_table.validate(next_path))
	return errors
