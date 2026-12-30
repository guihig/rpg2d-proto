extends RefCounted
## Houses for tools/build_content.gd: timber and stone, the fallen trees that give timber
## (data/gathering/fallen_tree.tres, placed at runtime by FallenTree), data/homes/homes.tres
## (plots, rooms and furniture: HomeCatalog) and the quests. Where a plot lies is the PLOT
## of a land's layout. A new land needs a row in PLOTS.
##
## Balance (history 104, tools/economy.gd): a plot costs about ten minutes of hunting at its
## land's level, everything sold (the hunt bot's gold_min); the quests of the Hearthlands pay
## about 1500 gold by level 9, the plot and the cabin. The five rooms are 12000 gold, an hour
## or two of hunting in the twenties. A fallen tree gives 2-3 timber, a vein 1-2 stone.

const ROW: int = 177
## [id, name, column, rarity, value, text]
const MATERIALS: Array[Array] = [
	[&"timber", "Timber", 0, 0, 3, "A tree that has decided to be useful."],
	[&"stone", "Stone", 1, 0, 1, "Heavy, grey, patient. Every vein comes wrapped in it."],
]
const AXE: Vector2i = Vector2i(2, ROW)
const TRUNK: Vector2i = Vector2i(3, ROW)
const CHIPS: Vector2i = Vector2i(5, ROW)
const REGROW: float = 240.0
const CHOP_TIME: float = 2.4
const STONE_MAX: int = 2
const SHOPS: Array[StringName] = [
	&"haven_merchant",
	&"skerry_merchant",
	&"midwater_chandlery",
	&"amber_merchant",
	&"maw_merchant",
	&"marches_merchant",
	&"rime_merchant",
	&"tide_merchant",
	&"dusk_merchant",
	&"brass_merchant",
	&"giant_merchant",
	&"sky_merchant",
]
## Land -> [title, text, price, whose books the workshop has]
const PLOTS: Dictionary[StringName, Array] = {
	&"hearthlands":
	[
		"Land behind the farm",
		"Twelve paces of good meadow north of the farm, with Haven's wall to keep the wind off.",
		900,
		"haven"
	],
	&"skerrows":
	[
		"Land under the town wall",
		"Springy turf south of Driftholm. The sheep say it is theirs. The sheep say that a lot.",
		1200,
		"skerry"
	],
	&"midwater":
	[
		"The green by the hayfield",
		"The last free green on the island. Every ship passes, so does everybody's news.",
		4000,
		"midwater"
	],
	&"amberlands":
	[
		"Land above the port",
		"Warm ground north of Port Amber, with palms for neighbors and the sea in the window.",
		3000,
		"amber"
	],
	&"greenmaw":
	[
		"The cleared acre",
		"East of Vinewharf, by the Root Road. The jungle has been asked nicely to stay off it.",
		2000,
		"maw"
	],
	&"russet_marches":
	[
		"The old cider garden",
		"A walled plot outside Windfall. It rains leaves, all day, in the best colors.",
		6500,
		"marches"
	],
	&"rimelands":
	[
		"The old steam garden",
		"A plot by the Wool Road, over warm ground. The snow melts before it lands.",
		7000,
		"rime"
	],
	&"undertide":
	[
		"The terrace over the pier",
		"A flat step of coral above Hangwater. It grows an inch a year. Free of charge.",
		9000,
		"tide"
	],
	&"duskmere":
	[
		"The lamplit yard",
		"A walled yard north of Lampwick, with a lamppost of its own. The town keeps it lit.",
		13000,
		"dusk"
	],
	&"brass_reach":
	[
		"The yard by the clock",
		"A walled yard under the Town Clock. It is never quiet, and it is never late.",
		15000,
		"brass"
	],
	&"giantsfall":
	[
		"The yard in the palm",
		"A yard in the hollow of the giant's palm, above Knucklebay. Warm ground, soft turf.",
		16000,
		"giant"
	],
	&"skyfold":
	[
		"The yard on the edge",
		"A yard on the east side of Kitewharf, staked down against the wind. The view goes on forever.",
		19000,
		"sky"
	],
}
const MOVING_GOLD: int = 500
## [id, name, needs, floor, doorway, stone?, gold, materials, text]
const ROOMS: Array[Array] = [
	[
		Homestead.CABIN,
		"Cabin",
		&"",
		Rect2i(0, 0, 11, 7),
		Rect2i(5, 7, 1, 1),
		false,
		800,
		{&"timber": 12, &"stone": 10, &"iron_bar": 2},
		(
			"Four walls and a roof that are yours. A bed to rest in without firewood, always"
			+ " well rested, your stash, and a desk for the plans."
		)
	],
	[
		Homestead.KITCHEN,
		"Kitchen",
		Homestead.CABIN,
		Rect2i(-9, 0, 8, 7),
		Rect2i(-1, 3, 1, 2),
		true,
		1500,
		{&"timber": 10, &"stone": 16, &"iron_bar": 2},
		"A hearth to cook at. Meals eaten at home last 15 minutes instead of 10."
	],
	[
		Homestead.STOREROOM,
		"Storeroom",
		Homestead.KITCHEN,
		Rect2i(-9, -9, 8, 6),
		Rect2i(-3, -3, 1, 3),
		false,
		2000,
		{&"timber": 18, &"stone": 6, &"iron_bar": 3},
		"Shelves up to the ceiling: 24 more places in your stash, in every town too."
	],
	[
		Homestead.WORKSHOP,
		"Workshop",
		Homestead.CABIN,
		Rect2i(12, 0, 9, 7),
		Rect2i(11, 3, 1, 2),
		true,
		3200,
		{&"timber": 14, &"stone": 20, &"steel_bar": 3},
		"A forge, a workbench and a cauldron, with the recipes of the nearest town."
	],
	[
		Homestead.HALL,
		"Trophy hall",
		Homestead.CABIN,
		Rect2i(0, -9, 12, 6),
		Rect2i(5, -3, 2, 3),
		false,
		4500,
		{&"timber": 20, &"stone": 14, &"steel_bar": 2, &"garnet": 2},
		"Six frames for the bosses you have beaten. You choose who hangs where."
	],
]
## [id, name, ground, flat?, light, gold, materials, text]
const FURNITURE: Array[Array] = [
	[
		&"table",
		"Table",
		Rect2(-15, -15, 30, 15),
		false,
		0,
		75,
		{&"timber": 3},
		"Comes with two apples. The apples are painted."
	],
	[
		&"chair",
		"Chair",
		Rect2(-6, -9, 12, 9),
		false,
		0,
		40,
		{&"timber": 1},
		"For sitting. For putting coats on, mostly."
	],
	[
		&"armchair",
		"Armchair",
		Rect2(-11, -13, 22, 13),
		false,
		0,
		275,
		{&"timber": 2},
		"It has eaten three coins and a spoon already."
	],
	[
		&"rug_red",
		"Red rug",
		Rect2(-23, -30, 46, 28),
		true,
		0,
		300,
		{},
		"Really ties the cabin together."
	],
	[
		&"rug_blue",
		"Blue rug",
		Rect2(-15, -30, 30, 28),
		true,
		0,
		225,
		{},
		"Woven by someone who misses the sea."
	],
	[
		&"bookshelf",
		"Bookshelf",
		Rect2(-15, -11, 30, 11),
		false,
		0,
		225,
		{&"timber": 4},
		"Forty books. Twelve are about fish."
	],
	[
		&"potted_fern",
		"Potted fern",
		Rect2(-6, -8, 12, 8),
		false,
		0,
		75,
		{&"stone": 1},
		"Don't name it. Fine. Name it."
	],
	[
		&"cider_barrel",
		"Cider barrel",
		Rect2(-7, -9, 14, 9),
		false,
		0,
		100,
		{&"timber": 2},
		"Half full, or so it was when you last looked."
	],
	[
		&"floor_lamp",
		"Floor lamp",
		Rect2(-5, -6, 10, 6),
		false,
		80,
		150,
		{&"iron_bar": 1},
		"A small sun on a stick."
	],
	[
		&"weapon_rack",
		"Weapon rack",
		Rect2(-15, -10, 30, 10),
		false,
		0,
		250,
		{&"timber": 2, &"iron_bar": 2},
		"The ones you couldn't bear to sell."
	],
	[
		&"fish_tank",
		"Fish tank",
		Rect2(-15, -11, 30, 11),
		false,
		0,
		450,
		{&"stone": 4},
		"Two fish. They don't get along, but they're used to each other."
	],
	[
		&"tall_clock",
		"Tall clock",
		Rect2(-7, -9, 14, 9),
		false,
		0,
		600,
		{&"timber": 3, &"iron_bar": 1},
		"Always right about the hour, never about the day."
	],
]
const EXPLORE: int = QuestObjective.Kind.EXPLORE
const COLLECT: int = QuestObjective.Kind.COLLECT
## Same form as MiningContent.QUESTS. Buying a plot "reaches" own_plot, building a room
## own_<room>, and every room after the cabin own_room (HomeScreen).
const QUESTS: Dictionary[StringName, Array] = {
	&"home_1_plot":
	[
		"A Door of Your Own",
		"Elder Maribel",
		[&"elder_1_brood"],
		[
			[COLLECT, &"timber", 6, "Timber"],
			[EXPLORE, &"own_plot", 1, "Plot of land bought"],
			[EXPLORE, &"own_cabin", 1, "Cabin built"]
		],
		[
			"You come, you go, you sleep by the wall. A town should have a door for you.",
			"There is land for sale behind the farm. Fallen trees give timber, and the rock",
			"around any ore gives stone. Bring me six timber too: my roof has opinions."
		],
		["The sign stands north of the farm. A cabin takes timber, stone and two iron bars."],
		["Smoke from your own chimney. There. Now you're from here."],
		60,
		160,
		-1,
		1,
		{&"stone": 8, &"iron_bar": 2}
	],
	&"home_2_room":
	[
		"Room to Swing a Ladle",
		"Elder Maribel",
		[&"home_1_plot"],
		[[EXPLORE, &"own_room", 1, "Another room built"]],
		[
			"One room is a cabin. Two rooms is a house. Three rooms is showing off.",
			"Go on, show off. The plans are on your desk."
		],
		["The desk in your cabin has the plans. A kitchen is a good start."],
		["I looked in. I approve. The curtains, less so. You have no curtains."],
		100,
		320,
		-1,
		1,
		{&"timber": 10, &"spices": 3}
	],
	&"reeve_home":
	[
		"Off the Net Loft Floor",
		"Reeve Osk",
		[&"reeve_1_wrack"],
		[
			[EXPLORE, &"own_plot", 1, "Plot of land bought"],
			[EXPLORE, &"own_cabin", 1, "Cabin built"]
		],
		[
			"The net loft isn't an inn. The net-makers have asked me to mention it.",
			"There's turf for sale under the south wall. Build something. Chop what the wind",
			"knocks over, keep the stone when you mine, and get two iron bars from Dagny."
		],
		["South of the town wall, by the road. Mind the sheep."],
		["That'll stand in a gale. We'll know by Thursday."],
		60,
		160,
		-1,
		1,
		{&"timber": 6, &"stone": 6}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds timber and stone to `items`, and the fallen trees.
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in MATERIALS:
		var item: ItemData = ItemData.new()
		item.id = def[0]
		item.display_name = def[1]
		item.icon = _builder.call(&"_icon", def[2], ROW)
		item.rarity = def[3]
		item.value = def[4]
		item.description = def[5]
		item.stack_size = 99
		items[item.id] = _save(item, "res://data/items/%s.tres" % item.id)
	var tree: GatherData = GatherData.new()
	tree.id = &"fallen_tree"
	tree.display_name = "Fallen Tree"
	tree.verb = "Chop"
	tree.item = items[&"timber"]
	tree.min_yield = 2
	tree.max_yield = 3
	tree.skill = &""
	tree.xp = 0
	tree.work_time = CHOP_TIME
	tree.hand = _builder.call(&"_icon", AXE.x, AXE.y)
	tree.respawn_time = REGROW
	tree.region = Rect2(TRUNK * 16, Vector2(32, 16))
	tree.spent_region = Rect2(CHIPS * 16, Vector2(32, 16))
	_save(tree, "res://data/gathering/fallen_tree.tres")


## Stone in every ore vein, and on the shelves with timber. Runs after both are built.
func build_rest(items: Dictionary[StringName, ItemData]) -> void:
	for file: String in DirAccess.get_files_at("res://data/gathering/"):
		var path: String = "res://data/gathering/" + file
		var vein: GatherData = load(path)
		if vein.skill == &"mining":
			vein.extra = items[&"stone"]
			vein.extra_max = STONE_MAX
			_save(vein, path)
	for id: StringName in SHOPS:
		var path: String = "res://data/shops/%s.tres" % id
		var shop: ShopData = load(path)
		shop.stock.append(items[&"timber"])
		shop.stock.append(items[&"stone"])
		_save(shop, path)
	_build_catalog(items)


func _build_catalog(items: Dictionary[StringName, ItemData]) -> void:
	var catalog: HomeCatalog = HomeCatalog.new()
	catalog.moving_gold = MOVING_GOLD
	for land: StringName in PLOTS:
		var def: Array = PLOTS[land]
		var plot: HomePlotData = HomePlotData.new()
		plot.land = land
		plot.title = def[0]
		plot.description = def[1]
		plot.price = def[2]
		plot.forge = load("res://data/crafting/%s_forge.tres" % def[3])
		plot.workbench = load("res://data/crafting/%s_workbench.tres" % def[3])
		plot.cauldron = load("res://data/crafting/%s_cauldron.tres" % def[3])
		catalog.plots.append(plot)
	for def: Array in ROOMS:
		var room: HomeRoomData = HomeRoomData.new()
		room.id = def[0]
		room.display_name = def[1]
		room.needs = def[2]
		room.floor_area = def[3]
		room.doorway = def[4]
		room.stone = def[5]
		room.gold = def[6]
		room.cost = _cost(def[7], items)
		room.description = def[8]
		catalog.rooms.append(room)
	for def: Array in FURNITURE:
		var piece: FurnitureData = FurnitureData.new()
		piece.id = def[0]
		piece.display_name = def[1]
		piece.ground = def[2]
		piece.flat = def[3]
		piece.light = def[4]
		piece.gold = def[5]
		piece.cost = _cost(def[6], items)
		piece.description = def[7]
		piece.picture = HomeSheet.picture(piece.id)
		catalog.furniture.append(piece)
	DirAccess.make_dir_recursive_absolute(HomeCatalog.PATH.get_base_dir())
	_save(catalog, HomeCatalog.PATH)


func _cost(parts: Dictionary, items: Dictionary[StringName, ItemData]) -> Array[RecipeIngredient]:
	var out: Array[RecipeIngredient] = []
	for id: StringName in parts:
		out.append(RecipeIngredient.create(items[id], parts[id]))
	return out


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
