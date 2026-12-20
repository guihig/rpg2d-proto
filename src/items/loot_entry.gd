class_name LootEntry
extends Resource
## One weighted line of a LootTable: either an item or a nested sub-table.

@export var item: ItemData
## If set, rolling this entry rolls the sub-table instead of dropping `item`.
@export var sub_table: LootTable
@export_range(1, 10000) var weight: int = 1
@export_range(1, 999) var min_count: int = 1
@export_range(1, 999) var max_count: int = 1
