extends RefCounted
## Farming for tools/build_content.gd: what the garden beds of a plot grow (src/home/garden/),
## the seeds, compost, the beds' price, the dishes made of it all (cooking_content.gd builds
## them) and the quests. A new land's herb needs a row in HERBS; its merchant one in SHOPS.
##
## Balance: a bed is busy for 10 to 30 minutes of play, half that if watered, and six potato
## beds pay almost two levels at the start. A harvest sells for two to four times what its
## seeds cost, 8 to 30 gold a bed: a side income next to hunting or mining. Herbs come
## 2-4 a bed, two or three wild patches' worth without the walk, but their seeds only
## drop from the wild ones.

const ROW: int = 178
const GROWING: int = 179
const DISH_ROW: int = 180
## The first column of DISH_ROW with a dish.
const DISH_COLUMN: int = 4
const SEED_ROW: int = 181
const COMPOST_COLUMN: int = 9
const CAN: Vector2i = Vector2i(8, ROW)
## What each looks like half grown: columns of GROWING.
const LEAFY: int = 1
const VINE: int = 2
const GRAIN: int = 3
const YOUNG_HERB: int = 15
const HEARTH: StringName = &"hearthlands"
const SKERRY: StringName = &"skerrows"
const AMBER: StringName = &"amberlands"
const MAW: StringName = &"greenmaw"
const MARCHES: StringName = &"russet_marches"
const RIME: StringName = &"rimelands"
const TIDE: StringName = &"undertide"
const DUSK: StringName = &"duskmere"
const BRASS: StringName = &"brass_reach"
const GIANT: StringName = &"giantsfall"
const SKY: StringName = &"skyfold"
## [id, name, rarity, value, text], in the order of the icons.
const CROPS: Array[Array] = [
	[&"potato", "Potato", 0, 2, "Plain, round and always there for you."],
	[&"carrot", "Carrot", 0, 3, "Good for the eyes, says everyone who grows carrots."],
	[&"turnip", "Turnip", 0, 3, "People have opinions about turnips."],
	[&"beans", "Beans", 0, 4, "They climb anything that stands still."],
	[&"strawberry", "Strawberry", 0, 6, "Half of them never reach the basket."],
	[&"pumpkin", "Pumpkin", 1, 14, "Knock on it. If it answers, it's ripe."],
	[&"corn", "Corn", 1, 8, "Every row has an even number. Go on, count."],
	[&"melon", "Melon", 1, 20, "Mostly water, and all of it good."],
]
## [crop, name, farming level, xp, hours, min, max, the lands it likes, value of the seeds,
## young, ripe (columns of GROWING)], in the order of the bags.
const VEGETABLES: Array[Array] = [
	[&"flour", "Wheat Seeds", 2, 30, 10.0, 3, 5, [HEARTH], 1, GRAIN, 6],
	[&"potato", "Seed Potatoes", 1, 25, 12.0, 3, 5, [HEARTH], 1, LEAFY, 4],
	[&"onion", "Onion Sets", 2, 30, 12.0, 3, 5, [SKERRY], 1, LEAFY, 5],
	[&"carrot", "Carrot Seeds", 3, 36, 14.0, 3, 5, [HEARTH], 1, LEAFY, 7],
	[&"turnip", "Turnip Seeds", 4, 42, 16.0, 3, 5, [SKERRY], 1, LEAFY, 8],
	[&"beans", "Bean Seeds", 5, 50, 18.0, 3, 5, [SKERRY, MAW], 2, VINE, 9],
	[&"strawberry", "Strawberry Seeds", 6, 58, 18.0, 3, 5, [HEARTH, MAW], 2, VINE, 10],
	[&"spices", "Pepper Seeds", 7, 68, 20.0, 3, 5, [AMBER, MAW], 2, LEAFY, 11],
	[&"pumpkin", "Pumpkin Seeds", 8, 90, 30.0, 1, 2, [HEARTH], 3, VINE, 12],
	[&"corn", "Corn Seeds", 10, 110, 24.0, 3, 4, [AMBER], 3, GRAIN, 13],
	[&"melon", "Melon Seeds", 12, 145, 32.0, 1, 2, [AMBER], 4, VINE, 14],
]
## [herb, name, farming level, xp, the lands it grows in], bags after the vegetables'.
const HERBS: Array[Array] = [
	[&"sunleaf", "Sunleaf Seeds", 2, 30, [HEARTH]],
	[&"glowcap", "Glowcap Spores", 4, 45, [HEARTH]],
	[&"bogbloom", "Bogbloom Seeds", 6, 62, [HEARTH]],
	[&"emberroot", "Emberroot Cuttings", 8, 85, [HEARTH]],
	[&"moonpetal", "Moonpetal Seeds", 5, 55, [HEARTH]],
	[&"palmheart", "Palmheart Seeds", 11, 125, [AMBER]],
	[&"brinebell", "Brinebell Seeds", 9, 98, [AMBER]],
	[&"sunspine", "Sunspine Cuttings", 13, 160, [AMBER]],
	[&"rustroot", "Rustroot Cuttings", 15, 200, [AMBER]],
	[&"seathrift", "Sea Thrift Seeds", 2, 30, [SKERRY]],
	[&"bellheather", "Bell Heather Seeds", 7, 72, [SKERRY]],
	[&"stormkelp", "Stormkelp Spores", 9, 98, [SKERRY]],
	[&"moorcotton", "Moor Cotton Seeds", 4, 45, [SKERRY]],
	[&"fiddlehead", "Fiddlehead Spores", 4, 45, [MAW]],
	[&"nectarcup", "Nectarcup Seeds", 7, 72, [MAW]],
	[&"hushcap", "Hushcap Spores", 10, 110, [MAW]],
	[&"stormroot", "Stormroot Cuttings", 14, 180, [MAW]],
	[&"goldenrod", "Goldenrod Seeds", 14, 180, [MARCHES]],
	[&"sentry_poppy", "Sentry Poppy Seeds", 17, 240, [MARCHES]],
	[&"crowfoot", "Crowfoot Cuttings", 20, 310, [MARCHES]],
	[&"crownleaf", "Crownleaf Seeds", 23, 390, [MARCHES]],
	[&"frostberry", "Frostberry Seeds", 14, 180, [RIME]],
	[&"glasswort", "Glasswort Seeds", 17, 240, [RIME]],
	[&"hushmoss", "Hushmoss Cuttings", 20, 310, [RIME]],
	[&"skybloom", "Skybloom Seeds", 23, 390, [RIME]],
	[&"reefbloom", "Reefbloom Buds", 16, 220, [TIDE]],
	[&"nacre_lily", "Nacre Lily Bulbs", 19, 290, [TIDE]],
	[&"rustweed", "Rustweed Cuttings", 23, 390, [TIDE]],
	[&"glowkelp", "Glowkelp Spores", 26, 480, [TIDE]],
	[&"lampwort", "Lampwort Seeds", 22, 420, [DUSK]],
	[&"moth_orchid", "Moth Orchid Bulbs", 25, 500, [DUSK]],
	[&"sunsplinter", "Sunsplinter Cuttings", 28, 580, [DUSK]],
	[&"mutecap", "Mutecap Spores", 30, 660, [DUSK]],
	[&"copperleaf", "Copperleaf Cuttings", 25, 500, [BRASS]],
	[&"smokebloom", "Smokebloom Seeds", 28, 580, [BRASS]],
	[&"oilthistle", "Oilthistle Seeds", 31, 660, [BRASS]],
	[&"kettleroot", "Kettleroot Sets", 34, 740, [BRASS]],
	[&"bonebell", "Bonebell Seeds", 28, 600, [GIANT]],
	[&"marrowcap", "Marrowcap Spores", 31, 680, [GIANT]],
	[&"browmoss", "Browmoss Cuttings", 34, 760, [GIANT]],
	[&"heartroot", "Heartroot Sets", 37, 840, [GIANT]],
	[&"windthistle", "Windthistle Seeds", 39, 900, [SKY]],
	[&"cloudbloom", "Cloudbloom Bulbs", 41, 960, [SKY]],
	[&"stormcap", "Stormcap Spores", 43, 1020, [SKY]],
	[&"gildpetal", "Gildpetal Seeds", 45, 1080, [SKY]],
	[&"skybell", "Skybell Seeds", 47, 1140, [SKY]],
]
## Seed bags drawn away from the others.
const SEED_ICONS: Dictionary[StringName, Vector2i] = {
	&"goldenrod": Vector2i(10, 271),
	&"sentry_poppy": Vector2i(11, 271),
	&"crowfoot": Vector2i(12, 271),
	&"crownleaf": Vector2i(13, 271),
	&"frostberry": Vector2i(10, 319),
	&"glasswort": Vector2i(11, 319),
	&"hushmoss": Vector2i(12, 319),
	&"skybloom": Vector2i(13, 319),
	&"reefbloom": Vector2i(7, 354),
	&"nacre_lily": Vector2i(8, 354),
	&"rustweed": Vector2i(9, 354),
	&"glowkelp": Vector2i(10, 354),
	&"lampwort": Vector2i(4, 402),
	&"moth_orchid": Vector2i(5, 402),
	&"sunsplinter": Vector2i(6, 402),
	&"mutecap": Vector2i(7, 402),
	&"copperleaf": Vector2i(4, 470),
	&"smokebloom": Vector2i(5, 470),
	&"oilthistle": Vector2i(6, 470),
	&"kettleroot": Vector2i(7, 470),
	&"bonebell": Vector2i(4, 186),
	&"marrowcap": Vector2i(5, 186),
	&"browmoss": Vector2i(6, 186),
	&"heartroot": Vector2i(7, 186),
	&"windthistle": Vector2i(20, 186),
	&"cloudbloom": Vector2i(21, 186),
	&"stormcap": Vector2i(22, 186),
	&"gildpetal": Vector2i(23, 186),
	&"skybell": Vector2i(24, 186),
}
## Plants with another name than what they give.
const PLANTS: Dictionary[StringName, String] = {&"flour": "Wheat", &"spices": "Peppers"}
const HERB_HOURS: float = 24.0
const HERB_YIELD: Array[int] = [2, 4]
## How often a wild herb drops its seeds.
const SEED_CHANCE: float = 0.12
const SEED_VALUE: int = 4
const COMPOST_VALUE: int = 2
const WATER_TIME: float = 0.9
## A bed: materials, and gold for the first to the sixth.
const BED_COST: Dictionary[StringName, int] = {&"timber": 3, &"stone": 2}
const BED_GOLD: Array[int] = [75, 125, 200, 300, 450, 650]
const SHOPS: Dictionary[StringName, Array] = {
	&"haven_merchant": [&"potato", &"flour", &"onion", &"carrot", &"strawberry", &"pumpkin"],
	&"skerry_merchant": [&"potato", &"flour", &"onion", &"turnip", &"beans", &"strawberry"],
	&"midwater_chandlery":
	[
		&"potato",
		&"flour",
		&"onion",
		&"carrot",
		&"turnip",
		&"beans",
		&"strawberry",
		&"spices",
		&"pumpkin",
		&"corn",
		&"melon"
	],
	&"maw_merchant": [&"potato", &"flour", &"onion", &"beans", &"strawberry", &"spices"],
	&"marches_merchant": [&"onion", &"carrot", &"turnip", &"flour", &"pumpkin", &"corn"],
	&"rime_merchant": [&"onion", &"carrot", &"turnip", &"flour", &"potato", &"beans"],
	&"tide_merchant": [&"onion", &"carrot", &"flour", &"potato", &"beans", &"melon"],
	&"dusk_merchant": [&"onion", &"carrot", &"flour", &"potato", &"beans", &"melon"],
	&"brass_merchant": [&"onion", &"carrot", &"flour", &"potato", &"beans", &"turnip"],
	&"giant_merchant": [&"onion", &"carrot", &"flour", &"potato", &"beans", &"turnip"],
	&"sky_merchant": [&"onion", &"carrot", &"flour", &"potato", &"beans", &"turnip"],
	&"amber_merchant": [&"onion", &"flour", &"spices", &"pumpkin", &"corn", &"melon"],
}
const HP: StringName = &"max_hp"
const MP: StringName = &"max_mp"
## Same form as CookingContent.DISHES.
const DISHES: Array[Array] = [
	[
		&"potato_hash",
		"Potato Hash",
		0,
		1,
		{HP: 4},
		{&"potato": 2, &"onion": 1},
		"The brown bits are the best bits."
	],
	[
		&"carrot_soup",
		"Carrot Soup",
		0,
		3,
		{HP: 3, MP: 3},
		{&"carrot": 2, &"onion": 1, &"salt": 1},
		"You can see it in the dark."
	],
	[
		&"garden_salad",
		"Garden Salad",
		0,
		5,
		{&"defense": 3, HP: 3},
		{&"turnip": 1, &"carrot": 1, &"beans": 1},
		"The only dish that has never burned."
	],
	[
		&"strawberry_tart",
		"Strawberry Tart",
		1,
		6,
		{&"crit_chance": 0.03, MP: 4},
		{&"strawberry": 2, &"flour": 1, &"egg": 1},
		"Cut it in eight. Count again: seven."
	],
	[
		&"bean_chili",
		"Bean Chili",
		1,
		7,
		{&"attack": 1.5, HP: 4},
		{&"beans": 2, &"onion": 1, &"spices": 1},
		"It bites back."
	],
	[
		&"pumpkin_pie",
		"Pumpkin Pie",
		1,
		8,
		{HP: 8, &"defense": 2},
		{&"pumpkin": 1, &"flour": 1, &"egg": 1},
		"Leave it on the sill and count your neighbors."
	],
	[
		&"corn_chowder",
		"Corn Chowder",
		1,
		11,
		{&"magic": 2.5, HP: 6},
		{&"corn": 2, &"potato": 1, &"salt": 1},
		"Yellow, thick and slow. Like a good afternoon."
	],
	[
		&"honeyed_melon",
		"Honeyed Melon",
		1,
		13,
		{&"move_speed": 0.06, MP: 8},
		{&"melon": 1, &"barkling_sap": 1},
		"Spit the seeds as far as you can. It's tradition."
	],
	[
		&"harvest_supper",
		"Harvest Supper",
		2,
		15,
		{HP: 12, &"defense": 8},
		{&"pumpkin": 1, &"corn": 1, &"turnip": 1, &"boar_meat": 1},
		"Everything you grew, on one plate, with somebody who tried to eat it first."
	],
]
const EXPLORE: int = QuestObjective.Kind.EXPLORE
const COLLECT: int = QuestObjective.Kind.COLLECT
## Same form as MiningContent.QUESTS. Harvesting "reaches" grown_<crop>, and grown_herb
## for any herb (GardenPatch).
const QUESTS: Dictionary[StringName, Array] = {
	&"farm_1_potatoes":
	[
		"Something in the Ground",
		"Elder Maribel",
		[&"home_1_plot"],
		[[EXPLORE, &"own_bed", 1, "Garden bed dug"], [COLLECT, &"potato", 6, "Potatoes"]],
		[
			"You have land, and nothing grows on it but grass. My mother would weep.",
			"The sign on your plot has a page for the garden. Dig a bed, plant potatoes, and",
			"water them: they come up twice as fast. Then bring me six."
		],
		["Dig a bed at your sign. Brannoc sells seed potatoes. Water helps."],
		["Look at the dirt on you. That suits you. Here, carrots next."],
		35,
		90,
		-1,
		1,
		{&"seed_carrot": 3, &"compost": 2}
	],
	&"farm_wren":
	[
		"The Tame and the Wild",
		"Wren the Herbalist",
		[&"herb_2_brew"],
		[[EXPLORE, &"grown_herb", 1, "Herb grown in your garden"]],
		[
			"Now and then a wild herb drops its seeds in your hand when you pick it.",
			"Most people shake them off. Don't! Put them in a bed of your own.",
			"They're homesick plants, mind. Each only grows in the land it comes from."
		],
		["Pick wild herbs until one gives you seeds, then grow it on your own land."],
		["You grew that? It's smug. Garden herbs always are. These open at night."],
		50,
		130,
		-1,
		1,
		{&"seed_moonpetal": 2, &"compost": 3}
	],
	&"farm_osk":
	[
		"In Defense of the Turnip",
		"Reeve Osk",
		[&"reeve_home"],
		[[COLLECT, &"turnip", 5, "Turnips"]],
		[
			"Ylva says turnip has no place in a hotpot. I say Ylva has no place in a kitchen.",
			"Nobody will sell me any. She got to them. But you have land, and Farming 4 or near it?",
			"Five turnips. Tell nobody."
		],
		["Five turnips from your own garden. The merchant has the seeds. Hush."],
		["Beautiful. Look at the shoulders on this one. She'll never know. She'll know."],
		55,
		140,
		-1,
		1,
		{&"seed_beans": 3, &"boar_meat": 2}
	],
	&"farm_quill":
	[
		"Doctor's Orders",
		"Mother Quill",
		[&"quill_1_bells"],
		[[COLLECT, &"melon", 2, "Melons"]],
		[
			"Three sailors, too much sun, one empty barrel. They need water they'll eat.",
			"Two melons. They like this ground, if you have a piece of it and Farming 12."
		],
		["Two melons, cool ones. They grow well above the port."],
		["Good and heavy. The sailors will live, and complain, in that order."],
		160,
		700,
		ItemData.Rarity.UNCOMMON,
		2,
		{&"seed_sunspine": 2}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## What the beds give. Runs before the dishes are built.
func build_crops(items: Dictionary[StringName, ItemData]) -> void:
	for i: int in CROPS.size():
		var def: Array = CROPS[i]
		items[def[0]] = _item(
			ItemData.new(), def[0], def[1], Vector2i(i, ROW), def[2], def[3], def[4]
		)
	items[&"compost"] = _item(
		ItemData.new(),
		&"compost",
		"Compost",
		Vector2i(COMPOST_COLUMN, ROW),
		0,
		COMPOST_VALUE,
		"Last year's garden, helping with this year's. Two more from a bed."
	)


## The seeds and the watering. Runs after the kitchen's shelf and the herbs are built.
func build_seeds(items: Dictionary[StringName, ItemData]) -> void:
	for i: int in VEGETABLES.size():
		var def: Array = VEGETABLES[i]
		var seeds: SeedData = _seeds(def, items)
		seeds.hours = def[4]
		seeds.min_yield = def[5]
		seeds.max_yield = def[6]
		seeds.lands.assign(def[7])
		seeds.young = _cell(Vector2i(def[9], GROWING))
		seeds.ripe = _cell(Vector2i(def[10], GROWING))
		items[_seed_id(def[0])] = _bag(seeds, def, i, def[8])
	for i: int in HERBS.size():
		var def: Array = HERBS[i]
		var seeds: SeedData = _seeds(def, items)
		seeds.hours = HERB_HOURS
		seeds.min_yield = HERB_YIELD[0]
		seeds.max_yield = HERB_YIELD[1]
		seeds.lands.assign(def[4])
		seeds.only_there = true
		seeds.young = _cell(Vector2i(YOUNG_HERB, GROWING))
		seeds.ripe = Rect2()
		items[_seed_id(def[0])] = _bag(seeds, def, VEGETABLES.size() + i, SEED_VALUE)
	var can: GatherData = GatherData.new()
	can.id = &"watering"
	can.display_name = "Garden bed"
	can.verb = "Water"
	can.item = items[&"compost"]
	can.skill = &"farming"
	can.xp = 0
	can.work_time = WATER_TIME
	can.hand = _builder.call(&"_icon", CAN.x, CAN.y)
	_save(can, "res://data/gathering/watering.tres")


## Seeds from wild herbs (they lend the ripe ones their looks) and in the shops, and the
## price of a bed. Runs after the gathering nodes, shops and homes are built.
func build_rest(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in HERBS:
		var path: String = "res://data/gathering/%s.tres" % def[0]
		var wild: GatherData = load(path)
		var seeds: SeedData = items[_seed_id(def[0])]
		seeds.ripe = wild.region
		_save(seeds, "res://data/items/%s.tres" % seeds.id)
		wild.gem = seeds
		wild.gem_chance = SEED_CHANCE
		_save(wild, path)
	for id: StringName in SHOPS:
		var path: String = "res://data/shops/%s.tres" % id
		var shop: ShopData = load(path)
		for crop: StringName in SHOPS[id]:
			shop.stock.append(items[_seed_id(crop)])
		shop.stock.append(items[&"compost"])
		_save(shop, path)
	var catalog: HomeCatalog = HomeCatalog.open()
	catalog.bed_gold = BED_GOLD
	for id: StringName in BED_COST:
		catalog.bed_cost.append(RecipeIngredient.create(items[id], BED_COST[id]))
	_save(catalog, HomeCatalog.PATH)


## Flour comes from wheat, spices from peppers: the bags say so.
func _seed_id(crop: StringName) -> StringName:
	var names: Dictionary[StringName, StringName] = {&"flour": &"wheat", &"spices": &"pepper"}
	return StringName("seed_%s" % names.get(crop, crop))


func _seeds(def: Array, items: Dictionary[StringName, ItemData]) -> SeedData:
	var seeds: SeedData = SeedData.new()
	seeds.crop = items[def[0]]
	seeds.plant_name = PLANTS.get(def[0], seeds.crop.display_name)
	seeds.level = def[2]
	seeds.xp = def[3]
	return seeds


func _bag(seeds: SeedData, def: Array, index: int, value: int) -> ItemData:
	var cell: Vector2i = SEED_ICONS.get(def[0], Vector2i(index % 16, SEED_ROW + index / 16))
	return _item(seeds, _seed_id(def[0]), def[1], cell, 0, value, "")


func _item(
	item: ItemData,
	id: StringName,
	title: String,
	cell: Vector2i,
	rarity: int,
	value: int,
	text: String
) -> ItemData:
	item.id = id
	item.display_name = title
	item.icon = _builder.call(&"_icon", cell.x, cell.y)
	item.rarity = rarity
	item.value = value
	item.description = text
	item.stack_size = 99
	return _save(item, "res://data/items/%s.tres" % id)


func _cell(at: Vector2i) -> Rect2:
	return Rect2(at * 16, Vector2(16, 16))


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
