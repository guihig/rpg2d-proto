extends GutTest
## Herbalism, Mining and Alchemy (open world phase 6): GatherData rules, Wren's
## cauldron (RecipeData on the Alchemy skill), CRAFT quest goals and which
## potion Q drinks.

const WARRIOR: ClassData = preload("res://data/classes/warrior.tres")
const SUNLEAF_NODE: GatherData = preload("res://data/gathering/sunleaf.tres")
const GLOWCAP_NODE: GatherData = preload("res://data/gathering/glowcap.tres")
const VEIN: GatherData = preload("res://data/gathering/iron_vein.tres")
const CAULDRON: RecipeBook = preload("res://data/crafting/haven_cauldron.tres")
const FORGE: RecipeBook = preload("res://data/crafting/haven_forge.tres")
const SUNLEAF: ItemData = preload("res://data/items/sunleaf.tres")
const POTION: ItemData = preload("res://data/items/health_potion.tres")
const GREATER: ItemData = preload("res://data/items/greater_potion.tres")
const SUPERIOR: ItemData = preload("res://data/items/superior_potion.tres")
const ELIXIR: ItemData = preload("res://data/items/ember_elixir.tres")
const ORE: ItemData = preload("res://data/items/iron_ore.tres")

var character: Character
var rng: RandomNumberGenerator


func before_each() -> void:
	character = Character.create(WARRIOR)
	character.inventory.clear()
	rng = RandomNumberGenerator.new()
	rng.seed = 3


func _recipe(output: ItemData) -> RecipeData:
	for recipe: RecipeData in CAULDRON.recipes:
		if recipe.output == output:
			return recipe
	return null


func test_gathering_gives_herbs_and_xp() -> void:
	var got: int = SUNLEAF_NODE.gather(character, rng)
	assert_between(got, 1, 2, "a harvest gives 1-2")
	assert_eq(character.inventory.count_of(&"sunleaf"), got)
	assert_eq(character.skill_xp[&"gathering"], SUNLEAF_NODE.xp)
	assert_eq(VEIN.item, ORE, "veins give iron ore")
	assert_gt(VEIN.gather(character, rng), 0)
	assert_eq(character.skill_xp[&"mining"], VEIN.xp, "veins train Mining")
	assert_eq(character.skill_xp[&"gathering"], SUNLEAF_NODE.xp, "not Herbalism")


func test_harder_herbs_need_gathering_levels() -> void:
	assert_eq(GLOWCAP_NODE.check(character), GatherData.Result.LOW_SKILL)
	assert_eq(GLOWCAP_NODE.gather(character, rng), 0, "nothing below the level")
	character.add_skill_xp(&"gathering", XpCurve.skill_xp_for_level(3))
	assert_eq(GLOWCAP_NODE.check(character), GatherData.Result.OK)


func test_a_full_bag_never_stops_gathering() -> void:
	for i: int in character.inventory.size():
		character.inventory.slots[i] = ItemStack.new(POTION, POTION.stack_size)
	assert_eq(SUNLEAF_NODE.check(character), GatherData.Result.OK, "it goes in the pouch")
	assert_gt(SUNLEAF_NODE.gather(character, rng), 0)
	assert_gt(character.inventory.pouch.count_of(&"sunleaf"), 0)
	character.inventory.pouch = null
	assert_eq(SUNLEAF_NODE.check(character), GatherData.Result.BAG_FULL, "without one it does")
	character.inventory.slots[0] = ItemStack.new(SUNLEAF, 3)
	assert_eq(SUNLEAF_NODE.check(character), GatherData.Result.OK)


func test_each_zone_herb_unlocks_with_the_zone() -> void:
	var levels: Array[int] = []
	for id: StringName in [&"sunleaf", &"glowcap", &"bogbloom", &"emberroot"]:
		var node: GatherData = load("res://data/gathering/%s.tres" % id)
		assert_not_null(node.item, "%s gives an item" % id)
		assert_ne(node.region, node.spent_region, "%s looks different when picked" % id)
		levels.append(node.skill_level)
	assert_eq(levels, [1, 3, 5, 7])


func test_brewing_trains_alchemy_not_smithing() -> void:
	var recipe: RecipeData = _recipe(POTION)
	assert_eq(recipe.skill, &"alchemy")
	character.inventory.add(SUNLEAF, 3)
	character.add_gold(recipe.gold_cost)
	assert_eq(recipe.check(character), RecipeData.Result.OK)
	recipe.craft(character, rng)
	assert_eq(character.inventory.count_of(&"health_potion"), 2, "a brew makes two")
	assert_eq(character.skill_xp[&"alchemy"], recipe.xp)
	assert_eq(character.skill_xp[&"smithing"], 0)


func test_stronger_potions_need_alchemy_levels() -> void:
	var recipe: RecipeData = _recipe(GREATER)
	for ingredient: RecipeIngredient in recipe.ingredients:
		character.inventory.add(ingredient.item, ingredient.count)
	character.add_gold(100)
	assert_eq(recipe.check(character), RecipeData.Result.LOW_SKILL)
	character.add_skill_xp(&"smithing", 10000)
	assert_eq(recipe.check(character), RecipeData.Result.LOW_SKILL, "smithing doesn't count")
	character.add_skill_xp(&"alchemy", XpCurve.skill_xp_for_level(3))
	assert_eq(recipe.check(character), RecipeData.Result.OK)


func test_cauldron_recipes_are_valid_and_forge_is_still_smithing() -> void:
	assert_eq(CAULDRON.skill, &"alchemy")
	assert_eq(FORGE.skill, &"smithing")
	for recipe: RecipeData in FORGE.recipes:
		assert_eq(recipe.skill, &"smithing", "%s is smithing" % recipe.id)
	var heals: Array[int] = []
	for recipe: RecipeData in CAULDRON.recipes:
		assert_eq(recipe.skill, &"alchemy")
		assert_false(recipe.ingredients.is_empty())
		heals.append(recipe.output.heal_amount)
	assert_eq(heals, [POTION.heal_amount, GREATER.heal_amount, 45, 55, 90], "tiers grow")
	assert_eq(SUPERIOR.heal_amount, 55)
	assert_eq(ELIXIR.heal_amount, 90)


func test_craft_quest_counts_brews_after_accepting() -> void:
	var quest: QuestData = QuestDB.get_quest(&"herb_2_brew")
	character.quests.done.append(&"herb_1_sunleaf")
	character.quests.record_craft(&"health_potion")
	assert_true(character.quests.accept(quest))
	assert_eq(character.quest_state(quest), QuestLog.Status.ACTIVE, "earlier brews don't count")
	character.quests.record_craft(&"iron_sword")
	character.quests.record_craft(&"health_potion")
	character.quests.record_craft(&"health_potion")
	assert_eq(character.quest_state(quest), QuestLog.Status.READY)


func test_q_drinks_the_potion_that_fits() -> void:
	var bag: Inventory = character.inventory
	assert_eq(bag.best_heal_slot(10), -1, "no potions")
	bag.slots[0] = ItemStack.new(ELIXIR, 1)
	bag.slots[1] = ItemStack.new(POTION, 3)
	bag.slots[2] = ItemStack.new(GREATER, 2)
	bag.slots[3] = ItemStack.new(ORE, 5)
	assert_eq(bag.best_heal_slot(10), 1, "a small wound: the small potion")
	assert_eq(bag.best_heal_slot(30), 2, "the weakest that heals it all")
	assert_eq(bag.best_heal_slot(200), 0, "nothing heals it all: the strongest")


func test_new_skills_are_saved() -> void:
	character.add_skill_xp(&"gathering", 50)
	character.add_skill_xp(&"alchemy", 90)
	var loaded: Character = Character.from_dict(
		character.to_dict(), func(_id: StringName) -> ClassData: return WARRIOR
	)
	assert_eq(loaded.skill_xp[&"gathering"], 50)
	assert_eq(loaded.skill_xp[&"alchemy"], 90)
	var old: Dictionary = character.to_dict()
	old.skills.erase("alchemy")
	var from_old: Character = Character.from_dict(
		old, func(_id: StringName) -> ClassData: return WARRIOR
	)
	assert_eq(from_old.skill_xp[&"alchemy"], 0, "old saves start at 0")
