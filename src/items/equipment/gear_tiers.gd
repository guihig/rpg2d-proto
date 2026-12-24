class_name GearTiers
extends RefCounted
## Which gear (EquipmentData.tier) belongs to which levels. Zones of the same level
## sit in different lands, so the strength of what drops follows the enemy's level and
## not its land (docs/OPEN_WORLD.md, "Lands").

## The last enemy level of tier 1, 2, 3...
const LAST_LEVEL: Array[int] = [9, 15, 24, 32, 41, 50]


static func for_level(level: int) -> int:
	for i: int in LAST_LEVEL.size():
		if level <= LAST_LEVEL[i]:
			return i + 1
	return LAST_LEVEL.size()


## `stack`, or as good a piece of the tier for `level` when it is of a lower one: a
## weapon for a weapon, armor for armor, of the same rarity. Never a lower tier; boss
## loot and Echoes stay what they are, and so does a piece with no match (a tier that
## isn't made yet).
static func raise(stack: ItemStack, level: int, rng: RandomNumberGenerator) -> ItemStack:
	var gear: EquipmentData = stack.item as EquipmentData
	if gear == null or gear is EchoData or gear.is_boss_only() or gear.tier >= for_level(level):
		return stack
	var pool: Array[EquipmentData] = []
	for item: ItemData in ItemDB.all_items():
		var other: EquipmentData = item as EquipmentData
		if other == null or other is EchoData or other.is_boss_only():
			continue
		var alike: bool = other.is_armor() == gear.is_armor() and other.rarity == gear.rarity
		if alike and other.tier == for_level(level):
			pool.append(other)
	if pool.is_empty():
		return stack
	return ItemStack.new(pool[rng.randi_range(0, pool.size() - 1)], 1)
