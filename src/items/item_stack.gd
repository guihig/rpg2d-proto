class_name ItemStack
extends RefCounted
## An amount of one item (inventory slot, equipped item, loot roll result).
## Equipment stacks may carry rolled affixes; those never stack together.

## What each upgrade adds to a stat: a share of it, or at least the floor.
const UPGRADE_STEP: float = 0.04
const UPGRADE_FLOOR: float = 0.25

var item: ItemData
var count: int
var affixes: Array[AffixRoll] = []
## Times it was improved at a forge (GearWork): each step makes its stats grow.
var upgrade: int = 0
## A hide patch is sewn on (GearPatch): some defense, on any armor.
var patched: bool = false


func _init(p_item: ItemData = null, p_count: int = 1) -> void:
	item = p_item
	count = p_count


## The same item, affixes and work, `amount` of it.
func copy(amount: int) -> ItemStack:
	var out: ItemStack = ItemStack.new(item, amount)
	out.affixes = affixes.duplicate()
	out.upgrade = upgrade
	out.patched = patched
	return out


func _to_string() -> String:
	return "%s x%d" % [item.id if item else &"<none>", count]


func is_unique() -> bool:
	return not affixes.is_empty() or upgrade > 0 or patched


## Same item and both plain (affixed items never merge).
func can_stack_with(other: ItemStack) -> bool:
	return other != null and other.item.id == item.id and not is_unique() and not other.is_unique()


## "Sharp Iron Sword of Vigor +2".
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
	var steps: String = " +%d" % upgrade if upgrade > 0 else ""
	return prefix + item.display_name + suffix + steps


## `value` of a stat of this piece with its upgrades. Whole-number stats gain at
## least UPGRADE_FLOOR a step, so small ones move too; drawbacks don't grow.
func improved(value: float, stat: StringName, percent: bool) -> float:
	if upgrade == 0 or value <= 0.0:
		return value
	var step: float = value * UPGRADE_STEP
	if not percent and stat not in [&"crit_chance", &"crit_multiplier"]:
		step = maxf(step, UPGRADE_FLOOR)
	return value + step * upgrade


## A bow's, crossbow's or wand's shot damage with its upgrades.
func shot_damage() -> int:
	var weapon: EquipmentData = item as EquipmentData
	return roundi(improved(weapon.shot_damage, &"shot", false)) if weapon != null else 0


## Item modifiers + affixes + the patch (last), tagged with `source` for bulk removal.
func modifiers(source: StringName) -> Array[StatModifier]:
	var result: Array[StatModifier] = []
	var equipment: EquipmentData = item as EquipmentData
	if equipment != null:
		for mod: StatModifier in equipment.modifiers:
			var flat: float = improved(mod.flat, mod.stat, false)
			var percent: float = improved(mod.percent, mod.stat, true)
			result.append(StatModifier.create(mod.stat, flat, percent, source))
	for affix: AffixRoll in affixes:
		var bonus: StatModifier = affix.to_modifier(source)
		bonus.flat = improved(bonus.flat, bonus.stat, false)
		bonus.percent = improved(bonus.percent, bonus.stat, true)
		result.append(bonus)
	if patched:
		var guard: float = GearPatch.defense(equipment)
		result.append(StatModifier.create(&"defense", guard, 0.0, source))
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
		d["upgrade"] = upgrade
		d["patched"] = patched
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
	if item_data is EquipmentData:
		stack.upgrade = clampi(int(d.get("upgrade", 0)), 0, GearWork.MAX_UPGRADE)
		stack.patched = bool(d.get("patched", false)) and GearPatch.fits(stack)
	return stack
