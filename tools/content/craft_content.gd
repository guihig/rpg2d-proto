extends RefCounted
## Crafting materials, recipes and the Haven forge's RecipeBook for
## tools/build_content.gd. Calls back into the builder for _save/_icon.
##
## Balance: a tier-1 class weapon is ~2 iron bars (4 ore) + 2 silk + 10 g (40 xp) and
## is open at Blacksmithing 1. Rare weapons need Blacksmithing 3 (174 xp, about 3
## crafts with their bars), steel, and Shade Essence from the Hollow. Recipe outputs
## are things that also drop, so crafting is a reliable path, not the only one.

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the new materials to `items` (saved to data/items/).
func build_materials(items: Dictionary[StringName, ItemData]) -> void:
	var defs: Array[Array] = [
		[&"spider_silk", "Spider Silk", Vector2i(6, 4), 0, 4, "Tough thread from cave spiders."],
		[
			&"shade_essence",
			"Shade Essence",
			Vector2i(8, 4),
			1,
			12,
			"A cold crystal left by shades and wisps."
		],
	]
	for def: Array in defs:
		var item: ItemData = ItemData.new()
		item.id = def[0]
		item.display_name = def[1]
		item.icon = _builder.call(&"_icon", def[2].x, def[2].y)
		item.rarity = def[3]
		item.value = def[4]
		item.description = def[5]
		item.stack_size = 99
		items[item.id] = _builder.call(&"_save", item, "res://data/items/%s.tres" % item.id)


## Saves every recipe and the forge's book. Needs the items built first.
func build_recipes(items: Dictionary[StringName, ItemData]) -> void:
	# [output, smithing level, gold, xp, {material: count}, how many (default 1)]
	var defs: Array[Array] = [
		# Tier 1: a step up from the starting weapon, for every class.
		[&"iron_sword", 1, 10, 40, {&"iron_bar": 3}],
		[&"round_shield", 1, 10, 40, {&"iron_bar": 2, &"spider_silk": 1}],
		[&"ash_spear", 1, 10, 40, {&"iron_bar": 2, &"spider_silk": 2}],
		[&"twin_fang", 1, 10, 40, {&"iron_bar": 2, &"spider_silk": 1}],
		[&"apprentice_staff", 1, 10, 40, {&"iron_bar": 1, &"spider_silk": 3}],
		[&"binders_rod", 1, 10, 40, {&"iron_bar": 1, &"spider_silk": 3}],
		[&"mossbound_totem", 1, 10, 40, {&"iron_bar": 1, &"spider_silk": 3}],
		[&"linen_pouch", 1, 5, 30, {&"spider_silk": 5}],
		# Tier 2: rare weapons, Hollow materials.
		[&"travelers_satchel", 2, 20, 60, {&"spider_silk": 10, &"shade_essence": 2}],
		[&"battle_axe", 3, 40, 90, {&"steel_bar": 3, &"shade_essence": 3}],
		[&"war_pike", 3, 40, 90, {&"steel_bar": 2, &"spider_silk": 2, &"shade_essence": 3}],
		[&"nightglass_kris", 3, 40, 90, {&"steel_bar": 2, &"shade_essence": 4}],
		[&"crystal_staff", 3, 40, 90, {&"steel_bar": 1, &"spider_silk": 3, &"shade_essence": 4}],
		[&"rod_of_many", 3, 40, 90, {&"steel_bar": 1, &"spider_silk": 3, &"shade_essence": 4}],
		[&"heartwood_totem", 3, 40, 90, {&"steel_bar": 1, &"spider_silk": 3, &"shade_essence": 4}],
		[&"delvers_pack", 4, 60, 120, {&"spider_silk": 16, &"shade_essence": 4, &"iron_bar": 2}],
	]
	defs.append_array(preload("res://tools/content/weapon_content.gd").RECIPES)
	defs.append_array(preload("res://tools/content/ranged_content.gd").RECIPES)
	defs.append_array(preload("res://tools/content/armor_content.gd").RECIPES)
	defs.append_array(preload("res://tools/content/armor_loot.gd").RECIPES)
	defs.append_array(preload("res://tools/content/mining_content.gd").haven_recipes())
	var book: RecipeBook = RecipeBook.new()
	book.id = &"haven_forge"
	book.display_name = "Tovin's Forge"
	book.greeting = "Bring me ore, coal, silk and whatever the shades leave behind."
	for def: Array in defs:
		var recipe: RecipeData = RecipeData.new()
		recipe.id = def[0]
		recipe.output = items[def[0]]
		recipe.skill_level = def[1]
		recipe.gold_cost = def[2]
		recipe.xp = def[3]
		recipe.output_count = def[5] if def.size() > 5 else 1
		var inputs: Dictionary = def[4]
		for material: StringName in inputs:
			recipe.ingredients.append(RecipeIngredient.create(items[material], inputs[material]))
		book.recipes.append(
			_builder.call(&"_save", recipe, "res://data/crafting/recipes/%s.tres" % recipe.id)
		)
	_builder.call(&"_save", book, "res://data/crafting/haven_forge.tres")
