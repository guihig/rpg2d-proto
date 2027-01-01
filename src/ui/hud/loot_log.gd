class_name LootLog
extends RefCounted
## What the loot feed (LootFeed) shows, without drawing it: one row per thing gained,
## newest last. Gaining the same thing again while its row is up adds to its count and
## starts its time over, as the loot-feed addons of big online games do; gold has one
## row of its own. Rows leave after HOLD seconds, oldest first when there are too many.

const HOLD: float = 5.0
const MOST: int = 6
## The key of the gold row.
const GOLD: StringName = &"_gold"


class Row:
	extends RefCounted
	## Item id, or GOLD.
	var key: StringName
	var stack: ItemStack
	var count: int = 0
	## Seconds since it last grew.
	var age: float = 0.0
	## Seconds since it first came up.
	var shown: float = 0.0

	func is_gold() -> bool:
		return key == GOLD


var rows: Array[Row] = []


func add_stack(stack: ItemStack) -> void:
	if stack == null or stack.item == null or stack.count <= 0:
		return
	# Affixed or improved gear is its own thing: it never adds to another row.
	var key: StringName = stack.item.id if not stack.is_unique() else StringName()
	_grow(key, stack.count, stack)


func add_gold(amount: int) -> void:
	if amount > 0:
		_grow(GOLD, amount, null)


func tick(delta: float) -> void:
	for row: Row in rows:
		row.age += delta
		row.shown += delta
	rows = rows.filter(func(row: Row) -> bool: return row.age < HOLD)


func _grow(key: StringName, count: int, stack: ItemStack) -> void:
	if key != StringName():
		for row: Row in rows:
			if row.key == key:
				row.count += count
				row.age = 0.0
				rows.erase(row)
				rows.append(row)
				return
	var row: Row = Row.new()
	row.key = key
	row.stack = stack
	row.count = count
	rows.append(row)
	while rows.size() > MOST:
		rows.pop_front()
