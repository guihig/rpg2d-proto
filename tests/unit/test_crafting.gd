extends GutTest
## RecipeData rules (skill, materials, gold, bag room, masterwork), the Haven
## forge's RecipeBook and the Blacksmithing skill.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const MAGE: ClassData = preload("res://data/classes/mage.tres")
const FORGE: RecipeBook = preload("res://data/crafting/haven_forge.tres")
const IRON_SWORD_RECIPE: RecipeData = preload("res://data/crafting/recipes/iron_sword.tres")
const HIDE: ItemData = preload("res://data/items/boar_hide.tres")
const POUCH_RECIPE: RecipeData = preload("res://data/crafting/recipes/linen_pouch.tres")
const AXE_RECIPE: RecipeData = preload("res://data/crafting/recipes/battle_axe.tres")
const BAR: ItemData = preload("res://data/items/iron_bar.tres")
const STEEL: ItemData = preload("res://data/items/steel_bar.tres")
const SILK: ItemData = preload("res://data/items/spider_silk.tres")
const ESSENCE: ItemData = preload("res://data/items/shade_essence.tres")
const POTION: ItemData = preload("res://data/items/health_potion.tres")

var character: Character
var rng: RandomNumberGenerator


func before_each() -> void:
	character = Character.create(WARRIOR)
	character.inventory.clear()
	rng = RandomNumberGenerator.new()
	rng.seed = 7


func _set_smithing(level: int) -> void:
	character.skill_xp[&"smithing"] = XpCurve.skill_xp_for_level(level)


func _fill_bag() -> void:
	while character.inventory.free_slot() >= 0:
		character.inventory.add(POTION, POTION.stack_size)


func test_craft_takes_materials_and_gold_and_gives_xp() -> void:
	character.inventory.add(BAR, 5)
	character.add_gold(25)
	assert_eq(IRON_SWORD_RECIPE.check(character), RecipeData.Result.OK)
	var stack: ItemStack = IRON_SWORD_RECIPE.craft(character, rng)
	assert_not_null(stack)
	assert_eq(stack.item.id, &"iron_sword")
	assert_eq(character.inventory.count_of(&"iron_bar"), 2)
	assert_eq(character.inventory.count_of(&"iron_sword"), 1)
	assert_eq(character.gold, 15)
	assert_eq(character.skill_xp[&"smithing"], IRON_SWORD_RECIPE.xp)


func test_crafted_gear_rolls_affixes_like_a_drop() -> void:
	var sword: EquipmentData = IRON_SWORD_RECIPE.output
	character.inventory.add(BAR, 3)
	character.add_gold(10)
	var stack: ItemStack = IRON_SWORD_RECIPE.craft(character, rng)
	assert_eq(stack.affixes.size(), sword.affix_count(), "no masterwork at the recipe's level")


func test_check_reports_what_is_missing() -> void:
	assert_eq(IRON_SWORD_RECIPE.check(character), RecipeData.Result.MISSING)
	character.inventory.add(BAR, 3)
	assert_eq(IRON_SWORD_RECIPE.check(character), RecipeData.Result.NO_GOLD)
	assert_null(IRON_SWORD_RECIPE.craft(character, rng), "nothing crafted")
	assert_eq(character.inventory.count_of(&"iron_bar"), 3, "nothing taken")


func test_rare_recipes_need_smithing() -> void:
	character.inventory.add(STEEL, 3)
	character.inventory.add(ESSENCE, 3)
	character.add_gold(100)
	assert_eq(AXE_RECIPE.check(character), RecipeData.Result.LOW_SKILL)
	_set_smithing(AXE_RECIPE.skill_level)
	assert_eq(AXE_RECIPE.check(character), RecipeData.Result.OK)


func test_full_bag_blocks_unless_an_ingredient_frees_a_slot() -> void:
	character.add_gold(100)
	character.inventory.add(SILK, 4)
	character.inventory.add(HIDE, 3)
	_fill_bag()
	assert_eq(POUCH_RECIPE.check(character), RecipeData.Result.BAG_FULL, "silk is in the pouch")
	character.inventory.clear()
	character.inventory.pouch = null
	character.inventory.add(SILK, 4)
	character.inventory.add(HIDE, 3)
	_fill_bag()
	assert_eq(POUCH_RECIPE.check(character), RecipeData.Result.BAG_FULL, "1 silk would stay")
	character.inventory.remove(&"spider_silk", 1)
	assert_eq(POUCH_RECIPE.check(character), RecipeData.Result.OK, "the silk slot empties")
	assert_not_null(POUCH_RECIPE.craft(character, rng))
	assert_eq(character.inventory.count_of(&"linen_pouch"), 1)


func test_masterwork_chance_grows_with_smithing() -> void:
	assert_eq(IRON_SWORD_RECIPE.masterwork_chance(character), 0.0)
	_set_smithing(3)
	assert_almost_eq(IRON_SWORD_RECIPE.masterwork_chance(character), 0.2, 0.001)
	_set_smithing(20)
	assert_eq(IRON_SWORD_RECIPE.masterwork_chance(character), RecipeData.MASTERWORK_MAX)
	assert_eq(POUCH_RECIPE.masterwork_chance(character), 0.0, "bags are never masterworks")


func test_masterwork_adds_an_affix() -> void:
	_set_smithing(20)
	var sword: EquipmentData = IRON_SWORD_RECIPE.output
	var extra: int = 0
	for i: int in 40:
		character.inventory.add(BAR, 3)
		character.add_gold(10)
		var stack: ItemStack = IRON_SWORD_RECIPE.craft(character, rng)
		character.inventory.remove(&"iron_sword", 1)
		assert_true(stack.affixes.size() in [sword.affix_count(), sword.affix_count() + 1])
		if stack.affixes.size() > sword.affix_count():
			extra += 1
	assert_between(extra, 8, 32, "about half are masterworks at the cap")


func test_smithing_is_saved_and_gives_no_stats() -> void:
	_set_smithing(5)
	for mod: StatModifier in character.modifiers():
		assert_ne(mod.source, Character.SOURCE_SKILLS, "Smithing adds no stat modifier")
	var lookup: Callable = func(_id: StringName) -> ClassData: return WARRIOR
	var copy: Character = Character.from_dict(character.to_dict(), lookup)
	assert_eq(copy.skill_level(&"smithing"), 5)


func test_forge_recipes_are_valid() -> void:
	assert_gt(FORGE.recipes.size(), 10)
	var ids: Array[StringName] = []
	for recipe: RecipeData in FORGE.recipes:
		assert_not_null(recipe.output, "%s has an output" % recipe.id)
		assert_false(recipe.ingredients.is_empty(), "%s has ingredients" % recipe.id)
		assert_false(recipe.id in ids, "unique id %s" % recipe.id)
		ids.append(recipe.id)
		for ingredient: RecipeIngredient in recipe.ingredients:
			assert_not_null(ItemDB.get_item(ingredient.item.id), "ingredient is in ItemDB")


func test_every_class_has_a_starter_recipe() -> void:
	for class_id: StringName in GameState.CLASSES:
		var class_data: ClassData = load(GameState.CLASSES[class_id])
		var found: bool = false
		for recipe: RecipeData in FORGE.recipes:
			if recipe.skill_level == 1 and recipe.output is EquipmentData:
				found = found or class_data.can_use(recipe.output)
		assert_true(found, "%s can craft a weapon at Smithing 1" % class_id)


func test_book_lists_own_class_gear_first() -> void:
	var sorted: Array[RecipeData] = FORGE.sorted_for(MAGE)
	assert_true(MAGE.can_use(sorted[0].output))
	assert_false(sorted.back().output is EquipmentData and MAGE.can_use(sorted.back().output))
