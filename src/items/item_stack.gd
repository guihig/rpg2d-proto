class_name ItemStack
extends RefCounted
## An amount of one item (an inventory slot, or a loot roll result).

var item: ItemData
var count: int


func _init(p_item: ItemData = null, p_count: int = 1) -> void:
	item = p_item
	count = p_count


func _to_string() -> String:
	return "%s x%d" % [item.id if item else &"<none>", count]
