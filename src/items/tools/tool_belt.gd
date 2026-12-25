class_name ToolBelt
extends RefCounted
## The tools a hero carries, one of each kind, apart from the bag. Everybody
## starts with the plainest pickaxe, knife and rod (STARTERS), so a tool can only be
## swapped for another, never taken off. The quiver has to be made first; from
## then on arrows go in the pouch and take no bag space.

const QUIVER: StringName = &"quiver"
const KINDS: Array[StringName] = [&"pickaxe", &"knife", &"rod", QUIVER]
const STARTERS: Dictionary[StringName, StringName] = {
	&"pickaxe": &"worn_pickaxe", &"knife": &"worn_knife", &"rod": &"old_rod"
}

var inventory: Inventory
var tools: Dictionary[StringName, ItemStack] = {}


func _init(p_inventory: Inventory = null) -> void:
	inventory = p_inventory
	for kind: StringName in STARTERS:
		tools[kind] = ItemStack.new(ItemDB.get_item(STARTERS[kind]), 1)


func tool(kind: StringName) -> ToolData:
	return tools[kind].item as ToolData if tools.has(kind) else null


## What is worn of each of KINDS, in that order (null = nothing yet).
func stacks() -> Array[ItemStack]:
	var out: Array[ItemStack] = []
	for kind: StringName in KINDS:
		out.append(tools.get(kind))
	return out


## Puts the tool in inventory slot `index` on the belt; the old one takes its
## place in the bag. False if that isn't a tool.
func equip_from(index: int) -> bool:
	var stack: ItemStack = inventory.slots[index]
	var new_tool: ToolData = stack.item as ToolData if stack != null else null
	if new_tool == null or not KINDS.has(new_tool.kind):
		return false
	inventory.slots[index] = tools.get(new_tool.kind)
	tools[new_tool.kind] = stack
	if new_tool.kind == QUIVER:
		_use_quiver()
	inventory.changed.emit()
	return true


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for kind: StringName in tools:
		out[String(kind)] = tools[kind].to_dict()
	return out


## Kinds that are missing or unknown keep the starter. Call it before
## Inventory.stow_materials: that puts loose arrows in a quiver worn here.
func load_dict(d: Dictionary) -> void:
	for kind: StringName in KINDS:
		if not d.get(String(kind)) is Dictionary:
			continue
		var stack: ItemStack = ItemStack.from_dict(d[String(kind)])
		if stack != null and stack.item is ToolData and (stack.item as ToolData).kind == kind:
			tools[kind] = stack
			inventory.quiver_worn = inventory.quiver_worn or kind == QUIVER


func _use_quiver() -> void:
	inventory.quiver_worn = true
	inventory.stow_materials()
