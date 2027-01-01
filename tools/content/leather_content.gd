extends RefCounted
## Skinning and Leatherworking for tools/build_content.gd: the hides, the bodies beasts
## leave (GatherData in data/gathering/, EnemyData.carcass), the knives, the quiver, what
## the workbenches of Haven and Port Amber make and the tanners' quests.
## The armor itself: armor_hide.gd.
##
## Balance: beasts are fought anyway, so a skin pays about half the XP a vein of its
## level does, and a hide a body (2 at times). Six pieces of a set are 24-30 hides.
## Epic leather needs a fine hide each (two for the chest): 5% of the skins of its
## land, up to four times that with the best knife, and one a run from every beast
## that is a dungeon's boss. Robes and bags are made here too: cloth is needlework.

const FINE: StringName = &"fine_hide"
const SUNFAST: StringName = &"sunfast_hide"
const ROW: int = 124
## [id, name, rarity, value, text], in the order of the icons.
const HIDES: Array[Array] = [
	[&"boar_hide", "Boar Hide", 0, 5, "Tough, bristly and honest."],
	[&"gnawer_pelt", "Gnawer Pelt", 0, 6, "Soft, once you get the burrow out of it."],
	[&"duskfang_pelt", "Duskfang Pelt", 1, 10, "It darkens a little every evening."],
	[&"lurker_skin", "Lurker Skin", 1, 14, "Never dries. That is the point of it."],
	[&"ashscale_hide", "Ashscale Hide", 1, 18, "Folds along the embers."],
	[&"palmcat_pelt", "Palmcat Pelt", 1, 26, "Gold, with shade sewn in."],
	[&"skitter_shell", "Skitter Shell", 1, 32, "Lighter than it has any right to be."],
	[FINE, "Fine Hide", 2, 60, "Not a scratch on it. Epic leather starts with one."],
	[
		SUNFAST,
		"Sunfast Hide",
		2,
		120,
		"The desert tried to fade it for years. Epic leather starts with one."
	],
]
## [id, name, rarity, value, speed, chance of one more, fine hides, text]
const KNIVES: Array[Array] = [
	[&"worn_knife", "Worn Knife", 0, 1, 1.0, 0.0, 1.0, "Good for bread, and for this."],
	[&"iron_knife", "Iron Knife", 1, 20, 1.2, 0.0, 1.5, "It cuts where you mean it to."],
	[&"steel_knife", "Steel Knife", 2, 60, 1.35, 0.1, 2.0, "Hold still. Oh. You are."],
	[&"obsidian_knife", "Obsidian Knife", 3, 140, 1.5, 0.2, 3.0, "The hide lets go by itself."],
	[
		&"red_gold_knife",
		"Red Gold Knife",
		3,
		380,
		1.65,
		0.3,
		4.0,
		"Tanners leave these to their best apprentice."
	],
	[
		&"kingsilver_knife",
		"Kingsilver Knife",
		3,
		760,
		1.8,
		0.4,
		5.0,
		"It bows, a little, before the first cut."
	],
	[
		&"nadir_knife",
		"Nadir Knife",
		3,
		1600,
		1.95,
		0.5,
		6.0,
		"Drop it and it goes into the floor. All of it. Don't drop it."
	],
	[
		&"obdurite_knife",
		"Obdurite Knife",
		3,
		3200,
		2.1,
		0.6,
		7.0,
		"It does not cut so much as tell the hide where to part."
	],
]
## Knives drawn away from the others (the quiver's cell comes after those).
const KNIFE_ICONS: Dictionary[StringName, Vector2i] = {
	&"kingsilver_knife": Vector2i(12, 272),
	&"nadir_knife": Vector2i(12, 353),
	&"obdurite_knife": Vector2i(12, 471),
}
const WORK_TIME: float = 1.0
## Seconds a body lies there, and a boss's.
const LASTS: float = 60.0
const BOSS_LASTS: float = 600.0
const FINE_CHANCE: float = 0.05
## [enemy, hide, skinning level, xp, fine hide]
const BODIES: Array[Array] = [
	[&"thornback_boar", &"boar_hide", 1, 8, FINE],
	[&"gnawer", &"gnawer_pelt", 2, 11, FINE],
	[&"duskfang", &"duskfang_pelt", 3, 14, FINE],
	[&"bog_lurker", &"lurker_skin", 5, 22, FINE],
	[&"ashscale", &"ashscale_hide", 7, 32, FINE],
	[&"palmcat", &"palmcat_pelt", 10, 45, SUNFAST],
	[&"dune_skitter", &"skitter_shell", 12, 60, SUNFAST],
	[&"burrhorn", &"burrhorn_fleece", 2, 11, FINE],
	[&"galehound", &"galehound_pelt", 9, 38, FINE],
	[&"mudsnout", &"mudsnout_hide", 3, 14, FINE],
	[&"sparktoad", &"sparktoad_skin", 13, 66, SUNFAST],
	[&"bramblehog", &"bramblehog_hide", 14, 74, SUNFAST],
	[&"crownhart", &"crownhart_hide", 20, 150, SUNFAST],
	[&"woolram", &"woolram_fleece", 14, 76, SUNFAST],
	[&"snowmaw", &"snowmaw_pelt", 20, 152, SUNFAST],
	[&"floetusk", &"snowmaw_pelt", 17, 110, SUNFAST],
	[&"seahorse", &"seahorse_hide", 19, 140, SUNFAST],
	[&"gulpjaw", &"gulpjaw_hide", 26, 260, SUNFAST],
	[&"pale_stag", &"pale_stag_hide", 25, 290, SUNFAST],
	[&"soot_hound", &"soot_hound_hide", 28, 330, SUNFAST],
	[&"gristlehound", &"gristle_hide", 31, 380, SUNFAST],
	[&"brow_ram", &"ram_fleece", 34, 440, SUNFAST],
	[&"mistfox", &"mistfox_pelt", 36, 500, SUNFAST],
	[&"storm_goat", &"stormgoat_fleece", 39, 560, SUNFAST],
]
## Beasts that are bosses always give the fine hide.
const BOSS_BODIES: Array[Array] = [
	[&"gnawjaw", FINE, 2, 60],
	[&"brassback", SUNFAST, 10, 220],
	[&"lotus_matron", SUNFAST, 10, 220],
	[&"long_moray", SUNFAST, 10, 220],
	[&"sugarpaw", SUNFAST, 10, 220],
	[&"mother_static", SUNFAST, 14, 300],
	[&"white_hound", SUNFAST, 20, 320],
]
## Knives, for the forges: [output, blacksmithing level, gold, xp, {material: count}].
const HAVEN_KNIVES: Array[Array] = [
	[&"iron_knife", 1, 10, 40, {&"iron_bar": 2, &"boar_hide": 1}],
	[&"steel_knife", 4, 40, 100, {&"steel_bar": 2, &"duskfang_pelt": 2}],
	[&"obsidian_knife", 6, 130, 200, {&"obsidian_bar": 2, &"lurker_skin": 2, &"garnet": 1}],
]
const PORT_KNIVES: Array[Array] = [
	[&"red_gold_knife", 11, 360, 500, {&"red_gold_bar": 2, &"palmcat_pelt": 3, &"opal": 1}],
]
## The workbench in Haven, on Leatherworking, in the same form.
const HAVEN: Array[Array] = [
	[&"leather_boots", 1, 5, 30, {&"boar_hide": 2}],
	[&"leather_jerkin", 1, 8, 45, {&"boar_hide": 4}],
	[&"linen_pouch", 1, 5, 35, {&"boar_hide": 2, &"spider_silk": 3}],
	[&"adept_robe", 2, 20, 60, {&"spider_silk": 8, &"shade_essence": 1}],
	[&"travelers_satchel", 2, 20, 60, {&"gnawer_pelt": 3, &"spider_silk": 8}],
	[&"tent_kit", 2, 15, 60, {&"boar_hide": 3, &"spider_silk": 4, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"lurker_skin": 6, &"spider_silk": 8, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"gnawer_pelt": 2, &"duskfang_pelt": 3, &"spider_silk": 3}],
	[&"delvers_pack", 4, 60, 120, {&"duskfang_pelt": 5, &"spider_silk": 12, &"shade_essence": 2}],
	[&"shadestitched_leathers", 4, 60, 120, {&"duskfang_pelt": 4, &"shade_essence": 6}],
	[&"moonsilk_robe", 4, 60, 120, {&"spider_silk": 14, &"moonpetal": 3}],
	[&"voidsilk_robe", 6, 200, 220, {&"spider_silk": 24, &"shade_essence": 8, &"spirit_shard": 3}],
	[&"duskfang_hood", 4, 50, 100, {&"duskfang_pelt": 4, &"shade_essence": 1}],
	[&"duskfang_mantle", 4, 50, 100, {&"duskfang_pelt": 4, &"shade_essence": 1}],
	[&"duskfang_jerkin", 5, 60, 120, {&"duskfang_pelt": 6, &"shade_essence": 2}],
	[&"duskfang_cloak", 4, 50, 100, {&"duskfang_pelt": 5, &"shade_essence": 1}],
	[&"duskfang_leggings", 5, 50, 100, {&"duskfang_pelt": 5, &"shade_essence": 1}],
	[&"duskfang_boots", 4, 45, 90, {&"duskfang_pelt": 3, &"shade_essence": 1}],
	[&"lurkerskin_hood", 6, 80, 150, {&"lurker_skin": 4, &"spirit_shard": 1}],
	[&"lurkerskin_mantle", 6, 80, 150, {&"lurker_skin": 4, &"spirit_shard": 1}],
	[&"lurkerskin_jerkin", 6, 100, 180, {&"lurker_skin": 6, &"spirit_shard": 2}],
	[&"lurkerskin_cloak", 6, 80, 150, {&"lurker_skin": 5, &"spirit_shard": 1}],
	[&"lurkerskin_leggings", 6, 80, 150, {&"lurker_skin": 5, &"spirit_shard": 1}],
	[&"lurkerskin_boots", 6, 70, 140, {&"lurker_skin": 3, &"spirit_shard": 1}],
	[&"ashscale_hood", 7, 180, 200, {FINE: 1, &"ashscale_hide": 4, &"emberroot": 2}],
	[&"ashscale_mantle", 7, 180, 200, {FINE: 1, &"ashscale_hide": 4, &"emberroot": 2}],
	[&"ashscale_jerkin", 8, 220, 240, {FINE: 2, &"ashscale_hide": 6, &"emberroot": 4}],
	[&"ashscale_cloak", 7, 180, 200, {FINE: 1, &"ashscale_hide": 5, &"emberroot": 2}],
	[&"ashscale_leggings", 8, 180, 200, {FINE: 1, &"ashscale_hide": 5, &"emberroot": 2}],
	[&"ashscale_boots", 7, 160, 190, {FINE: 1, &"ashscale_hide": 3, &"emberroot": 2}],
]
## And in Port Amber.
const PORT: Array[Array] = [
	[&"palmweave_robe", 8, 220, 320, {&"raw_amber": 6, &"palmheart": 6, &"spider_silk": 8}],
	[&"noonsilk_robe", 11, 700, 700, {&"raw_amber": 12, &"rustroot": 6, &"spider_silk": 20}],
	[&"palmcat_hood", 10, 140, 260, {&"palmcat_pelt": 4, &"raw_amber": 2}],
	[&"palmcat_mantle", 10, 140, 260, {&"palmcat_pelt": 4, &"raw_amber": 2}],
	[&"palmcat_jerkin", 10, 220, 330, {&"palmcat_pelt": 6, &"raw_amber": 4}],
	[&"palmcat_cloak", 10, 140, 260, {&"palmcat_pelt": 5, &"raw_amber": 2}],
	[&"palmcat_leggings", 10, 140, 260, {&"palmcat_pelt": 5, &"raw_amber": 2}],
	[&"palmcat_boots", 10, 120, 240, {&"palmcat_pelt": 3, &"raw_amber": 2}],
	[&"skittershell_helm", 12, 450, 560, {SUNFAST: 1, &"skitter_shell": 4, &"red_gold_bar": 1}],
	[
		&"skittershell_pauldrons",
		12,
		450,
		560,
		{SUNFAST: 1, &"skitter_shell": 4, &"red_gold_bar": 1}
	],
	[&"skittershell_cuirass", 13, 700, 700, {SUNFAST: 2, &"skitter_shell": 7, &"red_gold_bar": 2}],
	[&"skittershell_cloak", 12, 420, 540, {SUNFAST: 1, &"skitter_shell": 5, &"red_gold_bar": 1}],
	[&"skittershell_leggings", 13, 480, 580, {SUNFAST: 1, &"skitter_shell": 5, &"red_gold_bar": 1}],
	[&"skittershell_boots", 12, 450, 560, {SUNFAST: 1, &"skitter_shell": 3, &"red_gold_bar": 1}],
]
## What Port Amber's bench makes too.
const SHARED: Array[StringName] = [
	&"linen_pouch", &"travelers_satchel", &"delvers_pack", &"hide_quiver", &"tent_kit", &"camp_kit"
]
const COLLECT: int = QuestObjective.Kind.COLLECT
const CRAFT: int = QuestObjective.Kind.CRAFT
const TANNER: String = "Ansel the Tanner"
const FURRIER: String = "Zarifa Softhand"
## Same form as MiningContent.QUESTS.
const QUESTS: Dictionary[StringName, Array] = {
	&"tanner_1_hides":
	[
		"Waste Nothing",
		TANNER,
		[],
		[
			[COLLECT, &"boar_hide", 4, "Boar hides"],
			[CRAFT, &"leather_boots", 1, "Leather boots made"]
		],
		[
			"You fight boars and leave them lying there? With those hides on?",
			"You have a knife. Kneel by the body, hold on and keep cutting. They lie a minute.",
			"Four hides for me. And a pair of boots, made by you, at my workbench."
		],
		["Four hides, and the boots. Boars dig all over the meadow."],
		["Look at that seam. Crooked as a boar's tail. You'll do. Here, a real knife."],
		20,
		45,
		-1,
		1,
		{&"iron_knife": 1}
	],
	&"tanner_2_quiver":
	[
		"Where Arrows Sleep",
		TANNER,
		[&"tanner_1_hides"],
		[
			[COLLECT, &"duskfang_pelt", 5, "Duskfang pelts"],
			[CRAFT, &"hide_quiver", 1, "Quiver made"]
		],
		[
			"There are duskfangs in Whisperwood. Grey, quick, and never alone.",
			"Bring me five pelts, and sew yourself a quiver from the next ones.",
			"Wear it, and your arrows stay out of your bag. You'll need Leatherworking 3."
		],
		["Five pelts and a quiver. Watch for the crouch, then get out of the way."],
		[
			"Not one stitch too many. You're better than my last apprentice.",
			"Take these. Fine hides. Don't practice on them."
		],
		60,
		100,
		ItemData.Rarity.RARE,
		1,
		{FINE: 2}
	],
	&"furrier_1_pelts":
	[
		"Softer Than Sand",
		FURRIER,
		[&"elder_across"],
		[[COLLECT, &"palmcat_pelt", 6, "Palmcat pelts"]],
		[
			"Everything here is sand. The beds, the bread, my mood.",
			"Six palmcat pelts, from Palmshade, and I'll remember what soft is.",
			"Skinning 10, or you'll only ruin them."
		],
		["Six palmcat pelts. Follow the shade south of the road."],
		["Oh. Oh, yes. Take this one, the sun couldn't. It deserves a hero, not a cushion."],
		180,
		800,
		-1,
		2,
		{SUNFAST: 2}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the hides, the knives and the quiver to `items` (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	var cell: int = 0
	for def: Array in HIDES:
		var hide: ItemData = _fill(ItemData.new(), def, cell)
		hide.stack_size = 99
		hide.description = def[4]
		items[hide.id] = _save(hide, "res://data/items/%s.tres" % hide.id)
		cell += 1
	for def: Array in KNIVES:
		var knife: ToolData = _fill(ToolData.new(), def, cell)
		knife.kind = &"knife"
		knife.speed = def[4]
		knife.bonus_yield = def[5]
		knife.luck = def[6]
		knife.description = def[7]
		if KNIFE_ICONS.has(knife.id):
			var at: Vector2i = KNIFE_ICONS[knife.id]
			knife.icon = _builder.call(&"_icon", at.x, at.y)
		else:
			cell += 1
		items[knife.id] = _save(knife, "res://data/items/%s.tres" % knife.id)
	var quiver: ToolData = _fill(
		ToolData.new(), [&"hide_quiver", "Hide Quiver", ItemData.Rarity.UNCOMMON, 45], cell
	)
	quiver.kind = &"quiver"
	quiver.description = "Room for every arrow you'll ever need."
	items[quiver.id] = _save(quiver, "res://data/items/%s.tres" % quiver.id)


## The bodies, given to their beasts. Runs after every enemy is built.
func build_bodies(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in BODIES + BOSS_BODIES:
		var enemy: EnemyData = load("res://data/enemies/%s.tres" % def[0])
		var body: GatherData = GatherData.new()
		body.id = StringName("body_%s" % def[0])
		body.display_name = enemy.display_name
		body.verb = "Skin"
		body.item = items[def[1]]
		body.skill = &"skinning"
		body.tool = &"knife"
		body.skill_level = def[2]
		body.xp = def[3]
		var boss: bool = def.size() < 5
		body.max_yield = 1 if boss else 2
		body.work_time = WORK_TIME * (2.0 if boss else 1.0)
		body.respawn_time = BOSS_LASTS if boss else LASTS
		if not boss:
			body.gem = items[def[4]]
			body.gem_chance = FINE_CHANCE
		enemy.carcass = _save(body, "res://data/gathering/%s.tres" % body.id)
		_save(enemy, "res://data/enemies/%s.tres" % def[0])


func build_workbenches(items: Dictionary[StringName, ItemData]) -> void:
	var haven: RecipeBook = _book(&"haven_workbench", "Ansel's Workbench")
	haven.greeting = "Hides, silk and patience. You bring all three."
	for def: Array in HAVEN:
		haven.recipes.append(_recipe(items, def, ""))
	_save(haven, "res://data/crafting/haven_workbench.tres")
	var port: RecipeBook = _book(&"amber_workbench", "Zarifa's Workbench")
	port.greeting = "Wash your hands. Sand ruins everything it loves."
	for def: Array in HAVEN:
		if def[0] in SHARED:
			port.recipes.append(load("res://data/crafting/recipes/%s.tres" % def[0]))
	for def: Array in PORT:
		port.recipes.append(_recipe(items, def, "amber_"))
	_save(port, "res://data/crafting/amber_workbench.tres")


func _book(id: StringName, title: String) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = &"leatherworking"
	return book


func _recipe(items: Dictionary[StringName, ItemData], def: Array, prefix: String) -> RecipeData:
	var recipe: RecipeData = RecipeData.new()
	recipe.id = StringName(prefix + def[0])
	recipe.output = items[def[0]]
	recipe.skill = &"leatherworking"
	recipe.skill_level = def[1]
	recipe.gold_cost = def[2]
	recipe.xp = def[3]
	for material: StringName in def[4]:
		recipe.ingredients.append(RecipeIngredient.create(items[material], def[4][material]))
	return _save(recipe, "res://data/crafting/recipes/%s.tres" % recipe.id)


func _fill(item: ItemData, def: Array, cell: int) -> ItemData:
	item.id = def[0]
	item.display_name = def[1]
	item.icon = _builder.call(&"_icon", cell, ROW)
	item.rarity = def[2]
	item.value = def[3]
	return item


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
