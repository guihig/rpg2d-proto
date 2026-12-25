extends GutTest
## Cooking's rules: the recipes and where their ingredients come from, and what a meal does.

const BOOK: RecipeBook = preload("res://data/crafting/campfire.tres")

var hero: Character


func before_each() -> void:
	hero = Character.create(load("res://data/classes/warrior.tres"))


func _dish(id: StringName) -> MealData:
	return ItemDB.get_item(id) as MealData


func _files(folder: String) -> Array[Resource]:
	var out: Array[Resource] = []
	for file: String in DirAccess.get_files_at(folder):
		out.append(load(folder + file.trim_suffix(".remap")))
	return out


func test_every_dish_has_one_recipe_and_a_bonus() -> void:
	var made: Dictionary[StringName, bool] = {}
	for recipe: RecipeData in BOOK.recipes:
		assert_eq(recipe.skill, &"cooking")
		assert_true(recipe.output is MealData, "%s" % recipe.id)
		assert_false(made.has(recipe.output.id))
		made[recipe.output.id] = true
		assert_ne((recipe.output as MealData).describe(), "")
	for item: ItemData in ItemDB.all_items():
		if item is MealData:
			assert_true(made.has(item.id), "%s can be cooked" % item.id)


func test_every_ingredient_can_be_found() -> void:
	var found: Dictionary[StringName, bool] = {}
	for enemy: EnemyData in _files("res://data/enemies/"):
		if enemy.food != null:
			assert_gt(enemy.food_chance, 0.0)
			found[enemy.food.id] = true
	for shop: ShopData in _files("res://data/shops/"):
		for item: ItemData in shop.stock:
			found[item.id] = true
			if item is SeedData:
				found[(item as SeedData).crop.id] = true
	for node: GatherData in _files("res://data/gathering/"):
		found[node.item.id] = true
		if node is FishingData:
			for kind: FishKind in (node as FishingData).others:
				found[kind.item.id] = true
	for recipe: RecipeData in BOOK.recipes:
		for part: RecipeIngredient in recipe.ingredients:
			assert_true(found.has(part.item.id), "%s for %s" % [part.item.id, recipe.id])


func test_every_fish_and_every_cut_has_a_dish() -> void:
	var used: Dictionary[StringName, bool] = {}
	for recipe: RecipeData in BOOK.recipes:
		for part: RecipeIngredient in recipe.ingredients:
			used[part.item.id] = true
	for node: GatherData in _files("res://data/gathering/"):
		if node is FishingData:
			assert_true(used.has(node.item.id), "%s" % node.item.id)
			for kind: FishKind in (node as FishingData).others:
				assert_true(used.has(kind.item.id), "%s" % kind.item.id)
	for enemy: EnemyData in _files("res://data/enemies/"):
		if enemy.food != null:
			assert_true(used.has(enemy.food.id), "%s" % enemy.food.id)


func test_the_best_dish_of_a_stat_comes_later() -> void:
	for stat: StringName in [&"max_hp", &"attack", &"magic", &"defense"]:
		var best: Array[float] = [0.0, 0.0]
		for recipe: RecipeData in BOOK.recipes:
			for mod: StatModifier in (recipe.output as MealData).modifiers:
				if mod.stat == stat:
					var late: int = int(recipe.skill_level >= 9)
					best[late] = maxf(best[late], mod.flat)
		assert_gt(best[1], best[0], "%s" % stat)


func test_cooking_costs_the_ingredients_and_trains() -> void:
	var recipe: RecipeData = load("res://data/crafting/recipes/cook_grilled_dace.tres")
	assert_eq(recipe.check(hero), RecipeData.Result.MISSING)
	hero.inventory.add(ItemDB.get_item(&"meadow_dace"), 1)
	hero.inventory.add(ItemDB.get_item(&"salt"), 1)
	assert_not_null(recipe.craft(hero, RandomNumberGenerator.new()))
	assert_eq(hero.inventory.count_of(&"meadow_dace"), 0)
	assert_eq(hero.inventory.count_of(&"grilled_dace"), 1)
	assert_eq(hero.skill_xp[&"cooking"], recipe.xp)


func test_a_meal_is_no_potion_and_no_material() -> void:
	hero.inventory.clear()
	hero.inventory.add(_dish(&"grilled_dace"), 2)
	assert_eq(hero.inventory.best_heal_slot(50), -1)
	assert_eq(hero.inventory.find(&"grilled_dace"), 0, "in the bag, not the pouch")


func test_one_meal_at_a_time_until_it_wears_off() -> void:
	watch_signals(hero)
	hero.meal.eat(_dish(&"grilled_dace"))
	assert_signal_emitted(hero, "stats_changed")
	assert_eq(_meal_stats(), [&"max_hp"])
	hero.meal.eat(_dish(&"boar_roast"))
	assert_eq(_meal_stats(), [&"attack"])
	hero.meal.tick(599.0)
	assert_true(hero.meal.is_active())
	hero.meal.tick(1.5)
	assert_false(hero.meal.is_active())
	assert_eq(_meal_stats(), [])


func _meal_stats() -> Array:
	var out: Array = []
	for mod: StatModifier in hero.modifiers():
		if mod.source == Meal.SOURCE:
			out.append(mod.stat)
	return out


func test_the_meal_is_saved() -> void:
	hero.meal.eat(_dish(&"hunters_stew"))
	hero.meal.tick(100.0)
	var look: Callable = func(_id: StringName) -> ClassData: return hero.class_data
	var back: Character = Character.from_dict(hero.to_dict(), look)
	assert_eq(back.meal.item.id, &"hunters_stew")
	assert_almost_eq(back.meal.left, 500.0, 0.01)
	var old: Dictionary = hero.to_dict()
	old.erase("meal")
	assert_false(Character.from_dict(old, look).meal.is_active())
