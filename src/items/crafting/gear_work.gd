class_name GearWork
extends RefCounted
## What a forge does to gear you already have: improving a piece with bars
## (ItemStack.upgrade, up to MAX_UPGRADE steps) and rerolling one of its bonuses
## with a gem. Pure rules on the Blacksmithing skill; GearBench shows them.

enum Result { OK, NOT_GEAR, MAXED, LOW_SKILL, MISSING, NO_GOLD }

const SKILL: StringName = &"smithing"
const MAX_UPGRADE: int = 3
## Metal -> [Blacksmithing level, gold and XP of the first step, how many for it].
## Later steps cost two and three times that.
const METALS: Dictionary[StringName, Array] = {
	&"iron_bar": [1, 10, 20, 1],
	&"steel_bar": [3, 25, 40, 1],
	&"obsidian_bar": [6, 60, 70, 1],
	&"raw_amber": [8, 80, 90, 2],
	&"red_gold_bar": [11, 150, 130, 1],
	&"wolfram_bar": [14, 240, 220, 1],
	&"kingsilver_bar": [19, 420, 380, 1],
	&"tideiron_bar": [22, 700, 650, 1],
	&"nadir_bar": [27, 1100, 1050, 1],
}
## The metal gear is improved with, by its tier and rarity (common to legendary).
const METAL_FOR: Dictionary[int, Array] = {
	1: [&"iron_bar", &"iron_bar", &"steel_bar", &"obsidian_bar", &"obsidian_bar"],
	2: [&"raw_amber", &"raw_amber", &"raw_amber", &"red_gold_bar", &"red_gold_bar"],
	3: [&"wolfram_bar", &"wolfram_bar", &"wolfram_bar", &"kingsilver_bar", &"kingsilver_bar"],
	4: [&"tideiron_bar", &"tideiron_bar", &"tideiron_bar", &"nadir_bar", &"nadir_bar"],
}
## Tier -> [gem, Blacksmithing level, gold, XP] of a reroll.
const GEMS: Dictionary[int, Array] = {
	1: [&"garnet", 3, 40, 40],
	2: [&"opal", 8, 120, 100],
	3: [&"jacinth", 15, 320, 260],
	4: [&"aquamarine", 23, 800, 700],
}


## What the next step needs: {"item": ItemData, "count", "gold", "level", "xp"}.
static func upgrade_cost(stack: ItemStack) -> Dictionary:
	var gear: EquipmentData = stack.item as EquipmentData
	var metal: StringName = METAL_FOR[clampi(gear.tier, 1, METAL_FOR.size())][gear.rarity]
	var row: Array = METALS[metal]
	var step: int = stack.upgrade + 1
	return {
		"item": ItemDB.get_item(metal),
		"count": row[3] * step,
		"gold": row[1] * step,
		"level": row[0],
		"xp": row[2] * step,
	}


## What rerolling one bonus needs, in the same form.
static func reroll_cost(stack: ItemStack) -> Dictionary:
	var gear: EquipmentData = stack.item as EquipmentData
	var row: Array = GEMS[clampi(gear.tier, 1, GEMS.size())]
	return {
		"item": ItemDB.get_item(row[0]),
		"count": 1,
		"gold": row[2],
		"level": row[1],
		"xp": row[3],
	}


## Echoes are spirits, not metal; everything else worn can be worked on.
static func is_gear(stack: ItemStack) -> bool:
	return stack != null and stack.item is EquipmentData and not stack.item is EchoData


## Whether a step would change anything: plain pieces have no numbers to raise.
static func can_grow(stack: ItemStack) -> bool:
	if not is_gear(stack):
		return false
	var gear: EquipmentData = stack.item as EquipmentData
	return gear.shot_damage > 0 or not gear.modifiers.is_empty() or not stack.affixes.is_empty()


static func check_upgrade(character: Character, stack: ItemStack) -> Result:
	if not can_grow(stack):
		return Result.NOT_GEAR
	if stack.upgrade >= MAX_UPGRADE:
		return Result.MAXED
	return _can_pay(character, upgrade_cost(stack))


## Improves `stack` (worn or in the bag) by one step.
static func upgrade(character: Character, stack: ItemStack) -> Result:
	var result: Result = check_upgrade(character, stack)
	if result == Result.OK:
		_pay(character, upgrade_cost(stack))
		stack.upgrade += 1
		_tell(character)
	return result


static func check_reroll(character: Character, stack: ItemStack, index: int) -> Result:
	if not is_gear(stack) or index < 0 or index >= stack.affixes.size():
		return Result.NOT_GEAR
	if (stack.item as EquipmentData).affix_pool == null:
		return Result.NOT_GEAR
	return _can_pay(character, reroll_cost(stack))


## Swaps bonus `index` for a new roll that is none of the piece's bonuses, the
## old one included, so a gem always changes something.
static func reroll(
	character: Character, stack: ItemStack, index: int, rng: RandomNumberGenerator
) -> Result:
	var result: Result = check_reroll(character, stack, index)
	if result != Result.OK:
		return result
	var pool: AffixPool = AffixPool.new()
	for affix: AffixData in (stack.item as EquipmentData).affix_pool.affixes:
		if not _has(stack, affix):
			pool.affixes.append(affix)
	if pool.affixes.is_empty():
		return Result.NOT_GEAR
	_pay(character, reroll_cost(stack))
	var fresh: AffixRoll = pool.roll(1, rng)[0]
	stack.affixes[index] = fresh
	# One prefix and one suffix make the name, as in AffixPool.roll.
	var seen: Array[bool] = []
	for roll: AffixRoll in stack.affixes:
		roll.named = roll.is_prefix not in seen
		seen.append(roll.is_prefix)
	_tell(character)
	return result


static func _has(stack: ItemStack, affix: AffixData) -> bool:
	for roll: AffixRoll in stack.affixes:
		if roll.label == affix.label and roll.stat == affix.stat:
			return true
	return false


static func _can_pay(character: Character, cost: Dictionary) -> Result:
	if character.skill_level(SKILL) < cost.level:
		return Result.LOW_SKILL
	if character.inventory.count_of((cost.item as ItemData).id) < cost.count:
		return Result.MISSING
	return Result.OK if character.gold >= cost.gold else Result.NO_GOLD


static func _pay(character: Character, cost: Dictionary) -> void:
	character.inventory.remove((cost.item as ItemData).id, cost.count)
	character.spend_gold(cost.gold)
	character.add_skill_xp(SKILL, cost.xp)


static func _tell(character: Character) -> void:
	character.inventory.changed.emit()
	character.stats_changed.emit()
