class_name ToolBelt
extends RefCounted
## The tools a hero carries, one of each kind, apart from the bag. Everybody
## starts with the plainest ones (STARTERS), so a tool can only be swapped for
## another, never taken off.

const KINDS: Array[StringName] = [&"pickaxe"]
const STARTERS: Dictionary[StringName, StringName] = {&"pickaxe": &"worn_pickaxe"}

var inventory: Inventory
var tools: Dictionary[StringName, ItemStack] = {}


func _init(p_inventory: Inventory = null) -> void:
	inventory = p_inventory
	for kind: StringName in KINDS:
		tools[kind] = ItemStack.new(ItemDB.get_item(STARTERS[kind]), 1)


func tool(kind: StringName) -> ToolData:
	return tools[kind].item as ToolData if tools.has(kind) else null


## Puts the tool in inventory slot `index` on the belt; the old one takes its
## place in the bag. False if that isn't a tool.
func equip_from(index: int) -> bool:
	var stack: ItemStack = inventory.slots[index]
	var new_tool: ToolData = stack.item as ToolData if stack != null else null
	if new_tool == null or not tools.has(new_tool.kind):
		return false
	inventory.slots[index] = tools[new_tool.kind]
	tools[new_tool.kind] = stack
	inventory.changed.emit()
	return true


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for kind: StringName in tools:
		out[String(kind)] = tools[kind].to_dict()
	return out


## Kinds that are missing or unknown keep the starter.
func load_dict(d: Dictionary) -> void:
	for kind: StringName in KINDS:
		if not d.get(String(kind)) is Dictionary:
			continue
		var stack: ItemStack = ItemStack.from_dict(d[String(kind)])
		if stack != null and stack.item is ToolData and (stack.item as ToolData).kind == kind:
			tools[kind] = stack
