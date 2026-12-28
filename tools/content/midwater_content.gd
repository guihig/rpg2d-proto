extends RefCounted
## Midwater (tools/content/midwater_layout.gd) for tools/build_content.gd: the
## chandlery's stock, a forge, a cauldron and a workbench that know the recipes of every other town,
## and the lightkeeper's quests. Runs after the lands it collects from.

const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFTING: String = "res://data/crafting/%s.tres"
const STOCK: Array[StringName] = [
	&"health_potion",
	&"greater_potion",
	&"superior_potion",
	&"ember_elixir",
	&"plain_arrow",
	&"barbed_arrow",
	&"iron_ore",
	&"spider_silk",
	&"linen_pouch",
	&"delvers_pack",
]

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func build(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"midwater_chandlery"
	shop.display_name = "Odalys' Chandlery"
	shop.greeting = "Rope, tar, potions. You look like potions."
	for id: StringName in STOCK:
		shop.stock.append(items[id])
	_save(shop, "res://data/shops/midwater_chandlery.tres")
	_book(
		&"midwater_forge",
		"Bram's Forge",
		&"smithing",
		"Eleven towns' worth of tricks and one hammer. What'll it be?",
		[
			"haven_forge",
			"skerry_forge",
			"amber_forge",
			"maw_forge",
			"marches_forge",
			"rime_forge",
			"tide_forge",
			"dusk_forge",
			"brass_forge",
			"giant_forge",
			"sky_forge"
		]
	)
	_book(
		&"midwater_cauldron",
		"Nerys' Cauldron",
		&"alchemy",
		"Sweet water in the kettle, salt water in the sea. Don't mix them up.",
		[
			"haven_cauldron",
			"skerry_cauldron",
			"amber_cauldron",
			"maw_cauldron",
			"marches_cauldron",
			"rime_cauldron",
			"tide_cauldron",
			"dusk_cauldron",
			"brass_cauldron",
			"giant_cauldron",
			"sky_cauldron"
		]
	)
	_book(
		&"midwater_workbench",
		"Runa's Workbench",
		&"leatherworking",
		"I sew sails for ships that come back. Mostly. Sit, there's room.",
		[
			"haven_workbench",
			"skerry_workbench",
			"amber_workbench",
			"maw_workbench",
			"marches_workbench",
			"rime_workbench",
			"tide_workbench",
			"dusk_workbench",
			"brass_workbench",
			"giant_workbench",
			"sky_workbench"
		]
	)
	_quests(items)


## A recipe book with everything in the `from` books, each recipe once.
func _book(
	id: StringName, title: String, skill: StringName, greeting: String, from: Array[String]
) -> void:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	book.greeting = greeting
	var made: Array[StringName] = []
	for other: String in from:
		for recipe: RecipeData in (load(CRAFTING % other) as RecipeBook).recipes:
			var key: StringName = recipe.output.id
			if not made.has(key):
				made.append(key)
				book.recipes.append(recipe)
	_save(book, CRAFTING % id)


func _quests(items: Dictionary[StringName, ItemData]) -> void:
	var first: QuestData = QuestData.new()
	first.id = &"midwater_1_light"
	first.title = "The Light in the Middle"
	first.giver = "Dockmaster Corvane"
	first.objectives.append(_goal(&"midwater_light", "Climb to the lighthouse"))
	first.offer_lines = PackedStringArray(
		[
			"First time in Midwater? Then you owe the light a visit. Custom, that is.",
			"North road, then follow the shore east. The keeper likes company. She won't say so.",
		]
	)
	first.reminder_lines = PackedStringArray(
		["North out of the city, then east. You can't miss it."]
	)
	first.complete_lines = PackedStringArray(
		["Seen it? Good. Now you'll always know which way is home. Sort of."]
	)
	first.reward_gold = 30
	first.reward_xp = 60
	first.reward_items.append(items[&"greater_potion"])
	_save(first, "res://data/quests/midwater_1_light.tres")
	var second: QuestData = QuestData.new()
	second.id = &"midwater_2_shores"
	second.title = "Seen from Both Shores"
	second.giver = "Keeper Ysolde"
	second.requires.assign([&"midwater_1_light"])
	second.objectives.append(_goal(&"gull_point", "Look out from Gull Point (Hearthlands)"))
	second.objectives.append(_goal(&"port_quay", "Look out from Port Amber's quay"))
	second.offer_lines = PackedStringArray(
		[
			"Forty years I've lit this lamp, and nobody ever tells me if it can be seen.",
			"Stand on Gull Point, west of Haven. Then on the quay in Port Amber. Look for me.",
		]
	)
	second.reminder_lines = PackedStringArray(
		["Gull Point in the Hearthlands, and the quay in Port Amber. Take your time."]
	)
	second.complete_lines = PackedStringArray(
		["Both? You saw it from both? ...Well. Good. That's all. Mind the stairs."]
	)
	second.reward_gold = 120
	second.reward_xp = 300
	second.reward_items.append(items[&"superior_potion"])
	_save(second, "res://data/quests/midwater_2_shores.tres")


func _goal(place: StringName, text: String) -> QuestObjective:
	return _builder.call(&"_objective", EXPLORE, place, 1, text)


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
