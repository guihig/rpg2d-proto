class_name ItemStack
extends RefCounted
## An amount of one item (inventory slot, equipped item, loot roll result).
## Equipment stacks may carry rolled affixes; those never stack together.

var item: ItemData
var count: int
var affixes: Array[AffixRoll] = []


func _init(p_item: ItemData = null, p_count: int = 1) -> void:
	item = p_item
	count = p_count


func _to_string() -> String:
	return "%s x%d" % [item.id if item else &"<none>", count]


func is_unique() -> bool:
	return not affixes.is_empty()


## Same item and both plain (affixed items never merge).
func can_stack_with(other: ItemStack) -> bool:
	return other != null and other.item.id == item.id and not is_unique() and not other.is_unique()


## "Sharp Iron Sword of Vigor".
func display_name() -> String:
	var prefix: String = ""
	var suffix: String = ""
	for affix: AffixRoll in affixes:
		if not affix.named:
			continue
		if affix.is_prefix:
			prefix = affix.label + " "
		else:
			suffix = " " + affix.label
	return prefix + item.display_name + suffix


## Item modifiers + affixes, tagged with `source` for bulk removal.
func modifiers(source: StringName) -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	var equipment: EquipmentData = item as EquipmentData
	if equipment != null:
		for mod: StatModifier in equipment.modifiers:
			result.append(StatModifier.create(mod.stat, mod.flat, mod.percent, source))
	for affix: AffixRoll in affixes:
		result.append(affix.to_modifier(source))
	return result


## Rolls affixes for equipment according to its rarity (no-op for other items).
func roll_affixes(rng: RandomNumberGenerator) -> void:
	var equipment: EquipmentData = item as EquipmentData
	if equipment == null or equipment.affix_pool == null:
		return
	affixes = equipment.affix_pool.roll(equipment.affix_count(), rng)


func to_dict() -> Dictionary:
	var d: Dictionary = {"id": String(item.id), "count": count}
	if is_unique():
		d["affixes"] = affixes.map(func(a: AffixRoll) -> Dictionary: return a.to_dict())
	return d


## Returns null if the item id no longer exists (e.g. removed from data/).
static func from_dict(d: Dictionary) -> ItemStack:
	var item_data: ItemData = ItemDB.get_item(StringName(d.get("id", "")))
	if item_data == null:
		push_warning("ItemStack: unknown item id '%s', dropping it" % d.get("id", ""))
		return null
	var stack: ItemStack = ItemStack.new(item_data, int(d.get("count", 1)))
	for a: Dictionary in d.get("affixes", []):
		stack.affixes.append(AffixRoll.from_dict(a))
	return stack
