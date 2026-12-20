class_name ItemDB
extends RefCounted
## Lookup of ItemData by id, built by scanning data/items/ once.
## Save files store item ids, so loading goes through here.

const ITEMS_DIR: String = "res://data/items/"

static var _items: Dictionary[StringName, ItemData] = {}


static func get_item(id: StringName) -> ItemData:
	if _items.is_empty():
		_scan()
	return _items.get(id)


static func all_items() -> Array[ItemData]:
	if _items.is_empty():
		_scan()
	return _items.values()


static func _scan() -> void:
	for file: String in DirAccess.get_files_at(ITEMS_DIR):
		# Exported builds list "x.tres.remap"; load() resolves the remap itself.
		file = file.trim_suffix(".remap")
		if not file.ends_with(".tres"):
			continue
		var item: ItemData = load(ITEMS_DIR + file) as ItemData
		if item == null:
			continue
		if _items.has(item.id):
			push_error("ItemDB: duplicate item id '%s' (%s)" % [item.id, file])
		_items[item.id] = item
