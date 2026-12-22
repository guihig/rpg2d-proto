extends RefCounted
## Gathering and Alchemy (open world phase 6) for tools/build_content.gd: the
## herbs, the two new potions, the gathering nodes (data/gathering/), Wren's
## cauldron (a RecipeBook on the Alchemy skill) and Wren's quests.
##
## Balance: one herb per zone, each a zone's worth of Gathering later
## (Sunleaf 1 in the meadow, Glowcap 3 in the wood, Bogbloom 5 in the marsh,
## Emberroot 7 on the ridge); iron veins (level 1) in rocky spots. A harvest
## gives 1–2 and regrows in 2 minutes (veins 3). About 14 Sunleaf picks take
## Gathering to 3, and the same Sunleaf brewed as health potions takes Alchemy
## to 3. Each potion tier needs the next zone's herb, so brewing keeps pace
## with the zones. Brewing is cheaper than buying but costs the walk.
## Moonpetals (phase 7) open only at night, in the meadow and around the
## Moonpool: Gathering 2, more XP than sunleaf, and they make the Moonlit
## Draught (45 HP, Alchemy 4), between the greater and superior potions.

## [id, name, icon (atlas cell), rarity, value, description]
const HERBS: Array[Array] = [
	[&"sunleaf", "Sunleaf", Vector2i(4, 31), 0, 2, "A meadow herb. Wren brews it into potions."],
	[&"glowcap", "Glowcap", Vector2i(5, 31), 0, 4, "A mushroom from Whisperwood that glows."],
	[&"bogbloom", "Bogbloom", Vector2i(6, 31), 1, 7, "A violet marsh flower, bitter and strong."],
	[&"emberroot", "Emberroot", Vector2i(7, 31), 1, 10, "A root from the ash. Still warm."],
	[&"moonpetal", "Moonpetal", Vector2i(10, 31), 1, 8, "A pale flower that opens only at night."],
]
## [id, name, icon, rarity, value, heal]
const POTIONS: Array[Array] = [
	[&"superior_potion", "Superior Potion", Vector2i(8, 31), 2, 30, 55],
	[&"ember_elixir", "Ember Elixir", Vector2i(9, 31), 3, 60, 90],
	[&"moonlit_draught", "Moonlit Draught", Vector2i(11, 31), 2, 24, 45],
]
## Spent looks (atlas cells): a picked herb patch, a mined-out vein.
const PICKED: Vector2i = Vector2i(11, 30)
const SPENT_VEIN: Vector2i = Vector2i(9, 30)
## Night-only nodes and their closed look by day.
const CLOSED: Dictionary[StringName, Vector2i] = {&"moonpetal": Vector2i(13, 30)}
## [id, name, verb, item, gathering level, xp, node cell, respawn s]
const NODES: Array[Array] = [
	[&"sunleaf", "Sunleaf", "Pick", &"sunleaf", 1, 12, Vector2i(4, 30), 120.0],
	[&"glowcap", "Glowcap", "Pick", &"glowcap", 3, 22, Vector2i(5, 30), 120.0],
	[&"bogbloom", "Bogbloom", "Pick", &"bogbloom", 5, 35, Vector2i(6, 30), 120.0],
	[&"emberroot", "Emberroot", "Dig up", &"emberroot", 7, 50, Vector2i(7, 30), 120.0],
	[&"iron_vein", "Iron Vein", "Mine", &"iron_ore", 1, 15, Vector2i(8, 30), 180.0],
	[&"moonpetal", "Moonpetal", "Pick", &"moonpetal", 2, 24, Vector2i(12, 30), 120.0],
]
## [output, count, alchemy level, gold, xp, {herb: count}]
const RECIPES: Array[Array] = [
	[&"health_potion", 2, 1, 2, 25, {&"sunleaf": 3}],
	[&"greater_potion", 2, 3, 5, 40, {&"glowcap": 2, &"sunleaf": 2}],
	[&"moonlit_draught", 2, 4, 6, 50, {&"moonpetal": 2, &"sunleaf": 1}],
	[&"superior_potion", 2, 5, 10, 60, {&"bogbloom": 2, &"glowcap": 1}],
	[&"ember_elixir", 1, 7, 20, 90, {&"emberroot": 2, &"bogbloom": 1}],
]
const GIVER: String = "Wren the Herbalist"

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the herbs and the new potions to `items` (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in HERBS:
		var herb: ItemData = _new_item(def)
		herb.stack_size = 99
		items[herb.id] = _builder.call(&"_save", herb, "res://data/items/%s.tres" % herb.id)
	for def: Array in POTIONS:
		var potion: ItemData = _new_item(def)
		potion.stack_size = 10
		potion.heal_amount = def[5]
		potion.description = "Restores %d HP." % potion.heal_amount
		items[potion.id] = _builder.call(&"_save", potion, "res://data/items/%s.tres" % potion.id)


## Gathering nodes (data/gathering/<id>.tres), Wren's cauldron and quests.
func build_rest(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in NODES:
		var node: GatherData = GatherData.new()
		node.id = def[0]
		node.display_name = def[1]
		node.verb = def[2]
		node.item = items[def[3]]
		node.skill_level = def[4]
		node.xp = def[5]
		node.region = _region(def[6])
		node.spent_region = _region(SPENT_VEIN if node.id == &"iron_vein" else PICKED)
		node.respawn_time = def[7]
		if CLOSED.has(node.id):
			node.night_only = true
			node.closed_region = _region(CLOSED[node.id])
		_builder.call(&"_save", node, "res://data/gathering/%s.tres" % node.id)
	var book: RecipeBook = RecipeBook.new()
	book.id = &"haven_cauldron"
	book.display_name = "Wren's Cauldron"
	book.skill = &"alchemy"
	book.greeting = "Herbs in, potions out. Mind the steam."
	for def: Array in RECIPES:
		var recipe: RecipeData = RecipeData.new()
		recipe.id = StringName("brew_%s" % def[0])
		recipe.output = items[def[0]]
		recipe.output_count = def[1]
		recipe.skill = &"alchemy"
		recipe.skill_level = def[2]
		recipe.gold_cost = def[3]
		recipe.xp = def[4]
		var inputs: Dictionary = def[5]
		for herb: StringName in inputs:
			recipe.ingredients.append(RecipeIngredient.create(items[herb], inputs[herb]))
		book.recipes.append(
			_builder.call(&"_save", recipe, "res://data/crafting/recipes/%s.tres" % recipe.id)
		)
	_builder.call(&"_save", book, "res://data/crafting/haven_cauldron.tres")
	_build_quests(items)


func _build_quests(items: Dictionary[StringName, ItemData]) -> void:
	var sunleaf: QuestData = _quest(&"herb_1_sunleaf", "A Fistful of Sunleaf")
	sunleaf.objectives = [_objective(QuestObjective.Kind.COLLECT, &"sunleaf", 6, "Sunleaf")]
	sunleaf.offer_lines = [
		"Potions don't grow in bottles, you know. They grow in the meadow.",
		"Sunleaf: low, broad leaves with a golden bud. Bring me six.",
	]
	sunleaf.reminder_lines = ["Six sunleaf. Walk up to a patch outside the walls and pick it."]
	sunleaf.complete_lines = ["Lovely and fresh. Here, a bottle from the last batch."]
	sunleaf.reward_gold = 15
	sunleaf.reward_xp = 25
	sunleaf.reward_items = [items[&"greater_potion"]]
	_builder.call(&"_save", sunleaf, "res://data/quests/herb_1_sunleaf.tres")

	var brew: QuestData = _quest(&"herb_2_brew", "First Brew")
	brew.requires = [&"herb_1_sunleaf"]
	brew.objectives = [
		_objective(QuestObjective.Kind.CRAFT, &"health_potion", 2, "Health potions brewed")
	]
	brew.offer_lines = [
		"Now you try. The cauldron's right here.",
		"Three sunleaf and a couple of coins make two potions. Brew twice.",
	]
	brew.reminder_lines = ["Brew health potions at my cauldron, twice. Sunleaf goes in first."]
	brew.complete_lines = ["Not bad! Keep at it and you'll be brewing the strong stuff."]
	brew.reward_gold = 30
	brew.reward_xp = 40
	brew.reward_items = [items[&"superior_potion"]]
	_builder.call(&"_save", brew, "res://data/quests/herb_2_brew.tres")

	var glow: QuestData = _quest(&"herb_3_glowcaps", "Lights Under the Leaves")
	glow.requires = [&"herb_2_brew"]
	glow.objectives = [_objective(QuestObjective.Kind.COLLECT, &"glowcap", 5, "Glowcaps")]
	glow.offer_lines = [
		"Greater potions need glowcaps. They grow in the dark of Whisperwood.",
		"You'll need a practiced hand to pick them: Gathering 3. Bring me five.",
	]
	glow.reminder_lines = ["Five glowcaps from Whisperwood. They glow; you can't miss them."]
	glow.complete_lines = ["Oh, they're still glowing. Take these, and my thanks."]
	glow.reward_gold = 60
	glow.reward_xp = 80
	glow.reward_items = [items[&"superior_potion"]]
	_builder.call(&"_save", glow, "res://data/quests/herb_3_glowcaps.tres")

	var moon: QuestData = _quest(&"herb_4_moonpetals", "Petals by Moonlight")
	moon.requires = [&"herb_3_glowcaps"]
	moon.objectives = [_objective(QuestObjective.Kind.COLLECT, &"moonpetal", 4, "Moonpetals")]
	moon.offer_lines = [
		"Have you been out after dark? The meadow grows a flower that sleeps all day.",
		"Moonpetals. They open when night falls and glow pale blue. Bring me four.",
	]
	moon.reminder_lines = [
		"Four moonpetals. Wait for night; look in the meadow and by the Moonpool.",
	]
	moon.complete_lines = ["Still cool to the touch. Two parts petal, one sunleaf: try it."]
	moon.reward_gold = 45
	moon.reward_xp = 70
	moon.reward_items = [items[&"moonlit_draught"]]
	_builder.call(&"_save", moon, "res://data/quests/herb_4_moonpetals.tres")


func _new_item(def: Array) -> ItemData:
	var item: ItemData = ItemData.new()
	item.id = def[0]
	item.display_name = def[1]
	item.icon = _builder.call(&"_icon", def[2].x, def[2].y)
	item.rarity = def[3]
	item.value = def[4]
	if def.size() > 5 and def[5] is String:
		item.description = def[5]
	return item


func _region(cell: Vector2i) -> Rect2:
	return Rect2(cell * 16, Vector2(16, 16))


func _quest(id: StringName, title: String) -> QuestData:
	var quest: QuestData = QuestData.new()
	quest.id = id
	quest.title = title
	quest.giver = GIVER
	return quest


func _objective(
	kind: QuestObjective.Kind, target: StringName, count: int, label: String
) -> QuestObjective:
	var objective: QuestObjective = QuestObjective.new()
	objective.kind = kind
	objective.target = target
	objective.count = count
	objective.label = label
	return objective
