class_name GearSets
extends RefCounted
## The set bonuses of the gear worn. Pure rules: `worn` is the equipment of a
## Character (slot -> stack).


static func count(worn: Dictionary[EquipmentData.Slot, ItemStack], set_id: StringName) -> int:
	var result: int = 0
	for stack: ItemStack in worn.values():
		if stack != null and (stack.item as EquipmentData).set_id == set_id:
			result += 1
	return result


static func active(worn: Dictionary[EquipmentData.Slot, ItemStack]) -> Array[SetBonus]:
	var seen: Dictionary[StringName, bool] = {}
	var result: Array[SetBonus] = []
	for stack: ItemStack in worn.values():
		var id: StringName = (stack.item as EquipmentData).set_id if stack != null else &""
		if id == &"" or seen.has(id):
			continue
		seen[id] = true
		var have: int = count(worn, id)
		for bonus: SetBonus in GearSetData.get_set(id).bonuses:
			if have >= bonus.pieces:
				result.append(bonus)
	return result


## `worn` with `stack` put in its slot (a copy).
static func with_piece(
	worn: Dictionary[EquipmentData.Slot, ItemStack], stack: ItemStack
) -> Dictionary[EquipmentData.Slot, ItemStack]:
	var result: Dictionary[EquipmentData.Slot, ItemStack] = worn.duplicate()
	result[(stack.item as EquipmentData).slot] = stack
	return result


## The powers of the gear worn: each piece's own and the set bonuses, summed.
static func specials(
	worn: Dictionary[EquipmentData.Slot, ItemStack]
) -> Dictionary[StringName, float]:
	var sources: Array[Dictionary] = []
	for stack: ItemStack in worn.values():
		sources.append((stack.item as EquipmentData).specials)
	for bonus: SetBonus in active(worn):
		sources.append(bonus.specials)
	var result: Dictionary[StringName, float] = {}
	for source: Dictionary in sources:
		for special: StringName in source:
			result[special] = result.get(special, 0.0) + source[special]
	return result
