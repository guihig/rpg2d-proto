class_name GearPatch
extends RefCounted
## Sewing a hide patch on a piece of armor at a workbench: a little defense, one
## time a piece (ItemStack.patched), for any hides of the armor's tier. Pure rules
## on the Leatherworking skill; PatchBench shows them.

enum Result { OK, NOT_ARMOR, PATCHED, LOW_SKILL, MISSING }

const SKILL: StringName = &"leatherworking"
const COUNT: int = 2
## Tier -> [defense, Leatherworking level, XP, the hides that do, cheapest first].
const TIERS: Dictionary[int, Array] = {
	1:
	[
		2.0,
		3,
		40,
		[&"boar_hide", &"gnawer_pelt", &"duskfang_pelt", &"lurker_skin", &"ashscale_hide"]
	],
	2: [4.0, 9, 150, [&"palmcat_pelt", &"skitter_shell"]],
	3:
	[
		7.0,
		15,
		320,
		[
			&"bramblehog_hide",
			&"crownhart_hide",
			&"woolram_fleece",
			&"snowmaw_pelt",
			&"seahorse_hide"
		]
	],
	4: [12.0, 22, 700, [&"gulpjaw_hide", &"motheaten_hide", &"hushhound_hide"]],
}


static func fits(stack: ItemStack) -> bool:
	var armor: EquipmentData = stack.item as EquipmentData if stack != null else null
	return armor != null and armor.is_armor()


static func defense(armor: EquipmentData) -> float:
	return _row(armor)[0]


static func level(armor: EquipmentData) -> int:
	return _row(armor)[1]


static func xp(armor: EquipmentData) -> int:
	return _row(armor)[2]


## How many hides `character` carries that would do for `armor`.
static func hides(character: Character, armor: EquipmentData) -> int:
	var total: int = 0
	for id: StringName in _row(armor)[3]:
		total += character.inventory.count_of(id)
	return total


static func check(character: Character, stack: ItemStack) -> Result:
	if not fits(stack):
		return Result.NOT_ARMOR
	if stack.patched:
		return Result.PATCHED
	var armor: EquipmentData = stack.item as EquipmentData
	if character.skill_level(SKILL) < level(armor):
		return Result.LOW_SKILL
	return Result.OK if hides(character, armor) >= COUNT else Result.MISSING


## Patches `stack` (worn or in the bag), with the cheapest hides first.
static func patch(character: Character, stack: ItemStack) -> Result:
	var result: Result = check(character, stack)
	if result != Result.OK:
		return result
	var armor: EquipmentData = stack.item as EquipmentData
	var left: int = COUNT
	for id: StringName in _row(armor)[3]:
		left -= character.inventory.remove(id, left)
		if left == 0:
			break
	stack.patched = true
	character.add_skill_xp(SKILL, xp(armor))
	character.inventory.changed.emit()
	character.stats_changed.emit()
	return result


static func _row(armor: EquipmentData) -> Array:
	return TIERS[clampi(armor.tier, 1, TIERS.size())]
