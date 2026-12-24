class_name Quiver
extends RefCounted
## The arrows a hero shoots: which kind is next, how many are left, and taking
## them. Pure rules over the bag; arrows are plain stacks in it, or in its pouch once
## a quiver is worn (ToolBelt).


## The bow, crossbow or wand worn (null = none).
static func weapon(character: Character) -> EquipmentData:
	var stack: ItemStack = character.equipped(EquipmentData.Slot.RANGED)
	return stack.item as EquipmentData if stack != null else null


## Damage the upgrades of the ranged weapon worn add to its shots.
static func upgrade_damage(character: Character) -> int:
	var stack: ItemStack = character.equipped(EquipmentData.Slot.RANGED)
	return stack.shot_damage() - weapon(character).shot_damage if stack != null else 0


## True when the ranged weapon worn needs arrows (wands don't).
static func needs_arrows(character: Character) -> bool:
	var worn: EquipmentData = weapon(character)
	return worn != null and worn.uses_arrows()


## The kind to shoot next: the one the player picked while there are any, else the
## strongest in the bag. Null when there are none.
static func next(character: Character) -> AmmoData:
	var best: AmmoData = null
	for stack: ItemStack in character.inventory.all_stacks():
		var ammo: AmmoData = stack.item as AmmoData
		if ammo == null:
			continue
		if ammo.id == character.nocked:
			return ammo
		if best == null or ammo.shot_damage > best.shot_damage:
			best = ammo
	return best


## All the arrows in the bag, of every kind.
static func count(character: Character) -> int:
	var total: int = 0
	for stack: ItemStack in character.inventory.all_stacks():
		if stack.item is AmmoData:
			total += stack.count
	return total


## Takes up to `amount` arrows of the next kind. Returns that kind, null if none.
static func take(character: Character, amount: int = 1) -> AmmoData:
	var ammo: AmmoData = next(character)
	if ammo != null:
		character.inventory.remove(ammo.id, amount)
	return ammo


## Why the ranged weapon can't shoot right now ("" = it can).
static func problem(character: Character) -> String:
	if weapon(character) == null:
		return "No ranged weapon"
	if needs_arrows(character) and next(character) == null:
		return "No arrows"
	return ""
