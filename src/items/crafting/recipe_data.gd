class_name RecipeData
extends Resource
## A crafting recipe: ingredients from the bag + gold -> `output`. The rules are
## here (pure, testable); CraftScreen only shows them.
## The skill is Blacksmithing at the forge, Alchemy at the cauldron.
## Crafted gear rolls affixes like a drop. Each level of the skill above
## `skill_level` adds MASTERWORK_PER_LEVEL chance (up to MASTERWORK_MAX) of a
## masterwork: one extra affix.

enum Result { OK, LOW_SKILL, MISSING, NO_GOLD, BAG_FULL }

const MASTERWORK_PER_LEVEL: float = 0.1
const MASTERWORK_MAX: float = 0.5

@export var id: StringName
@export var output: ItemData
@export_range(1, 99) var output_count: int = 1
@export var ingredients: Array[RecipeIngredient] = []
@export var gold_cost: int = 0
## The crafting skill this recipe uses and trains.
@export var skill: StringName = &"smithing"
## Level of `skill` needed.
@export_range(1, 50) var skill_level: int = 1
## Skill XP for each craft.
@export var xp: int = 40


func check(character: Character) -> Result:
	if character.skill_level(skill) < skill_level:
		return Result.LOW_SKILL
	for ingredient: RecipeIngredient in ingredients:
		if character.inventory.count_of(ingredient.item.id) < ingredient.count:
			return Result.MISSING
	if character.gold < gold_cost:
		return Result.NO_GOLD
	if not _has_room(character.inventory):
		return Result.BAG_FULL
	return Result.OK


func masterwork_chance(character: Character) -> float:
	if not output is EquipmentData:
		return 0.0
	var above: int = character.skill_level(skill) - skill_level
	return clampf(above * MASTERWORK_PER_LEVEL, 0.0, MASTERWORK_MAX)


## Crafts once if check() is OK: takes ingredients and gold, gives skill XP
## and puts the result in the bag. Returns the crafted stack, or null.
func craft(character: Character, rng: RandomNumberGenerator) -> ItemStack:
	if check(character) != Result.OK:
		return null
	for ingredient: RecipeIngredient in ingredients:
		character.inventory.remove(ingredient.item.id, ingredient.count)
	character.spend_gold(gold_cost)
	var stack: ItemStack = ItemStack.new(output, output_count)
	var equipment: EquipmentData = output as EquipmentData
	if equipment != null and equipment.affix_pool != null:
		var count: int = equipment.affix_count()
		if rng.randf() < masterwork_chance(character):
			count += 1
		stack.affixes = equipment.affix_pool.roll(count, rng)
	# Checked before taking anything, so this always fits.
	character.inventory.add_stack(stack)
	character.add_skill_xp(skill, xp)
	return stack


## True if the result fits, counting the slots the ingredients free up.
func _has_room(inventory: Inventory) -> bool:
	if inventory.free_slot() >= 0 or inventory.goes_in_pouch(output):
		return true
	# Using up every one of an ingredient in the bag empties at least one slot.
	for ingredient: RecipeIngredient in ingredients:
		if inventory.goes_in_pouch(ingredient.item):
			continue
		if inventory.count_of(ingredient.item.id) == ingredient.count:
			return true
	if output is EquipmentData or output.stack_size <= 1:
		return false
	for stack: ItemStack in inventory.slots:
		if stack != null and stack.item == output and not stack.is_unique():
			if stack.count + output_count <= output.stack_size:
				return true
	return false
