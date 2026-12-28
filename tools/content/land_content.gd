extends RefCounted
## What every land after the Amberlands builds the same way, for its <land>_content.gd:
## materials and potions, enemies with their loot, herb nodes, recipes, a merchant and
## quests, each from a table of the land's own script. The formats are given at each
## function; skerry_content.gd is the example to copy.

const PICKED: Vector2i = Vector2i(11, 30)

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## [id, name, icon (atlas cell), rarity, value, description or HP it restores]
func make_items(defs: Array[Array], items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in defs:
		var item: ItemData = ItemData.new()
		item.id = def[0]
		item.display_name = def[1]
		item.icon = _builder.call(&"_icon", def[2].x, def[2].y)
		item.rarity = def[3]
		item.value = def[4]
		if def[5] is int:
			item.heal_amount = def[5]
			item.description = "Restores %d HP." % item.heal_amount
			item.stack_size = 10
		else:
			item.description = def[5]
			item.stack_size = 99
		items[item.id] = save(item, "res://data/items/%s.tres" % item.id)


## Pattern file -> its values.
func make_patterns(patterns: Dictionary[String, Dictionary]) -> void:
	for id: String in patterns:
		save(_builder.call(&"_pattern", patterns[id]), "res://data/patterns/%s.tres" % id)


## Id -> [name, level, XP, {stat: value}, {EnemyData field: value}, gold (low, high,
## chance), loot: weight of nothing, of gear, {item: weight}, elite?]. EnemyRoles sets the
## roles, shots, spells and the real HP. The gear and potions fit the level.
func make_enemies(defs: Dictionary[StringName, Array]) -> void:
	for id: StringName in defs:
		var def: Array = defs[id]
		var level: int = def[1]
		var loot: LootTable = LootTable.new()
		loot.nothing_weight = def[6][0]
		loot.entries = [
			_builder.call(&"_sub", _table(_potion_table(level)), 3),
			_builder.call(&"_sub", _table(_gear_table(level)), def[6][1]),
		]
		for item: StringName in def[6][2]:
			loot.entries.append(_builder.call(&"_entry", item, def[6][2][item], 1, 2))
		var data: EnemyData = EnemyData.new()
		data.id = id
		data.display_name = def[0]
		data.level = level
		data.xp = def[2]
		data.stats = _builder.call(&"_stats", def[3])
		# Stands for the skill XP of a kill: EnemyRoles.TOUGHNESS sets the real HP.
		data.stats.max_hp = level * (8 if def.size() > 7 else 4) + 4
		data.stats.crit_multiplier = 1.5
		for field: String in def[4]:
			data.set(field, def[4][field])
		data.gold_min = def[5][0]
		data.gold_max = def[5][1]
		data.gold_chance = def[5][2]
		data.loot_table = save(loot, "res://data/loot_tables/%s.tres" % id)
		save(data, "res://data/enemies/%s.tres" % id)


## [id, name, verb, item, herbalism level, xp, node cell, respawn s]
func make_nodes(defs: Array[Array], items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in defs:
		var node: GatherData = GatherData.new()
		node.id = def[0]
		node.display_name = def[1]
		node.verb = def[2]
		node.item = items[def[3]]
		node.skill_level = def[4]
		node.xp = def[5]
		node.region = _region(def[6])
		node.spent_region = _region(PICKED)
		node.respawn_time = def[7]
		save(node, "res://data/gathering/%s.tres" % node.id)


## [output, skill level, gold, xp, {material: count}, how many (1)]; the file is named
## `prefix` + the output.
func make_recipe(
	items: Dictionary[StringName, ItemData], prefix: String, skill: StringName, def: Array
) -> RecipeData:
	var recipe: RecipeData = RecipeData.new()
	recipe.id = StringName(prefix + def[0])
	recipe.output = items[def[0]]
	recipe.output_count = def[5] if def.size() > 5 else 1
	recipe.skill = skill
	recipe.skill_level = def[1]
	recipe.gold_cost = def[2]
	recipe.xp = def[3]
	for material: StringName in def[4]:
		recipe.ingredients.append(RecipeIngredient.create(items[material], def[4][material]))
	return save(recipe, "res://data/crafting/recipes/%s.tres" % recipe.id)


## The recipes for `outputs` in another land's book, in the order given.
func borrow_recipes(book_id: String, outputs: Array[StringName]) -> Array[RecipeData]:
	var book: RecipeBook = load("res://data/crafting/%s.tres" % book_id)
	var out: Array[RecipeData] = []
	for id: StringName in outputs:
		var found: Array[RecipeData] = book.recipes.filter(
			func(recipe: RecipeData) -> bool: return recipe.output.id == id
		)
		assert(found.size() == 1, "%s has no recipe for %s" % [book_id, id])
		out.append(found[0])
	return out


## Id -> [title, giver, needs, goals [[kind, target, count, label], ..], offer, reminder,
## done, gold, xp, gear rarity (-1: none), gear tier, [items]].
func make_quests(
	defs: Dictionary[StringName, Array], items: Dictionary[StringName, ItemData]
) -> void:
	for id: StringName in defs:
		var def: Array = defs[id]
		var quest: QuestData = QuestData.new()
		quest.id = id
		quest.title = def[0]
		quest.giver = def[1]
		quest.requires.assign(def[2])
		for goal: Array in def[3]:
			quest.objectives.append(
				_builder.call(&"_objective", goal[0], goal[1], goal[2], goal[3])
			)
		quest.offer_lines = PackedStringArray(def[4])
		quest.reminder_lines = PackedStringArray(def[5])
		quest.complete_lines = PackedStringArray(def[6])
		quest.reward_gold = def[7]
		quest.reward_xp = def[8]
		quest.reward_gear_rarity = def[9]
		quest.reward_gear_tier = def[10]
		for item: StringName in def[11]:
			quest.reward_items.append(items[item])
		save(quest, "res://data/quests/%s.tres" % id)


func save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)


static func _gear_table(level: int) -> String:
	if level < 5:
		return "gear"
	var tables: Array[String] = [
		"gear_fine", "gear_amber", "gear_marches", "gear_tide", "gear_brass", "gear_sky"
	]
	return tables[mini(GearTiers.for_level(level), tables.size()) - 1]


static func _potion_table(level: int) -> String:
	if level < 9:
		return "potions"
	if level < 25:
		return "potions_amber" if level < 16 else "potions_marches"
	if level >= 33:
		if level >= 42:
			return "potions_sky"
		return "potions_giant" if level >= 36 else "potions_brass"
	return "potions_tide" if level < 28 else "potions_dusk"


func _table(id: String) -> LootTable:
	return load("res://data/loot_tables/%s.tres" % id)


func _region(cell: Vector2i) -> Rect2:
	return Rect2(cell * 16, Vector2(16, 16))
