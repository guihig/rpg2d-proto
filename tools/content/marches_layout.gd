extends RefCounted
## The Russet Marches' layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"):
## endless autumn and an old war that nobody has called off, levels 13–24. One landmass
## with four lobes, like a leaf. Same constants as world_layout.gd, which explains them.
## Windfall is at (0, 0)–(33, 21) on the south-western lobe.
##
## Regions: Applemere (13–16), orchards around a lake; then two ways on. East over the
## Tally, a river: Bannerfield (16–19), stubble full of what two armies dropped. North
## past the lake: Crowgate (19–22), black soil, bare trees, crows. Both roads end in the
## Broken Crown (22–25), maple highlands around a castle nobody sits in. Its
## two dungeons: the Muster Barrow (18-19) under a mound south of Bannerfield, and the
## Crownless Hall (24-25) behind the castle's own door.

const SEED: int = 61
const MAP_PATH: String = "res://src/world/overworld/russet_marches_map.tscn"
const TOWN: GDScript = preload("res://tools/content/windfall_painter.gd")
const SHOP: String = "res://data/shops/marches_merchant.tres"
const FORGE: String = "res://data/crafting/marches_forge.tres"
const CAULDRON: String = "res://data/crafting/marches_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/marches_workbench.tres"
const GROUND: String = "Auburn"
const GROUND_ROW: int = 256
const PLATEAU: int = 260
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const STUBBLE_ROW: int = 257
const CROWSOIL_ROW: int = 258
const CRIMSON_ROW: int = 259
const STUBBLE_PLATEAU_ROW: int = 262
const CROWSOIL_PLATEAU_ROW: int = 263
const CRIMSON_PLATEAU_ROW: int = 264
const BOG_ROW: int = 37
const WATER_ROW: int = 24

const APPLETREE: StringName = &"appletree"
const RUSSETOAK: StringName = &"russetoak"
const MAPLE: StringName = &"maple"
const CROWTREE: StringName = &"crowtree"
const BIRCH: StringName = &"birch"
const DEADBANNER: StringName = &"deadbanner"
const HAYBALE: StringName = &"haybale"
const PUMPKIN: StringName = &"pumpkin"
const APPLECRATE: StringName = &"applecrate"
const LEAFPILE: StringName = &"leafpile"
const SPEARS: StringName = &"spears"
const OLDSHIELDS: StringName = &"oldshields"
const GRAVE: StringName = &"grave"
const MARCHROCK: StringName = &"marchrock"
const CROWNSHARD: StringName = &"crownshard"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const APPLE_STYLE: Dictionary = {
	"trees": [[APPLETREE, 5.0], [RUSSETOAK, 2.0], [BIRCH, 1.4]],
	"tree_base": 0.05,
	"tree_grove": 0.5,
	"tree_edge": 0.38,
	"clutter": [[LEAFPILE, 0.014], [MARCHROCK, 0.005], [PUMPKIN, 0.004], [STUMP, 0.003]],
	"decor": [[&"fallen", 0.09], [&"straw", 0.05], [&"aster", 0.04]],
	"water_decor": [[&"lilies", 0.05]],
}
const BANNER_STYLE: Dictionary = {
	"trees": [[RUSSETOAK, 2.0], [BIRCH, 1.0], [DEADBANNER, 2.2]],
	"tree_base": 0.014,
	"tree_grove": 0.2,
	"tree_edge": 0.3,
	"clutter": [[SPEARS, 0.012], [OLDSHIELDS, 0.005], [HAYBALE, 0.008], [MARCHROCK, 0.005]],
	"decor": [[&"straw", 0.12], [&"oldarrow", 0.03], [&"fallen", 0.02]],
	"grass_row": STUBBLE_ROW,
	"plateau_row": STUBBLE_PLATEAU_ROW,
}
const CROW_STYLE: Dictionary = {
	"trees": [[CROWTREE, 5.0], [BIRCH, 0.6], [DEADBANNER, 0.4]],
	"tree_base": 0.05,
	"tree_grove": 0.4,
	"tree_edge": 0.36,
	"clutter": [[GRAVE, 0.012], [MARCHROCK, 0.01], [STUMP, 0.005], [LEAFPILE, 0.004]],
	"decor": [[&"feather", 0.06], [&"russula", 0.05], [&"straw", 0.03]],
	"water_decor": [[&"lilies", 0.03]],
	"grass_row": CROWSOIL_ROW,
	"plateau_row": CROWSOIL_PLATEAU_ROW,
	"water_row": BOG_ROW,
	"pools": 0.27,
	"pool_grain": 0.9,
}
const CROWN_STYLE: Dictionary = {
	"trees": [[MAPLE, 6.0], [BIRCH, 1.0]],
	"tree_base": 0.05,
	"tree_grove": 0.5,
	"tree_edge": 0.36,
	"clutter": [[CROWNSHARD, 0.011], [LEAFPILE, 0.007], [MARCHROCK, 0.004]],
	"decor": [[&"maplefall", 0.13], [&"aster", 0.03], [&"russula", 0.02]],
	"grass_row": CRIMSON_ROW,
	"plateau_row": CRIMSON_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{"id": &"windfall", "name": "Windfall", "rect": Rect2i(0, 0, 34, 22), "levels": Vector2i.ZERO},
	{
		"id": &"applemere",
		"name": "Applemere",
		"hearts": [Vector3(26, 16, 44), Vector3(72, 18, 42), Vector3(54, -18, 30)],
		"label": Vector2i(58, 26),
		"levels": Vector2i(13, 16),
		"tint": Color(1.0, 0.97, 0.9),
		"style": APPLE_STYLE,
	},
	{
		"id": &"bannerfield",
		"name": "Bannerfield",
		"hearts": [Vector3(158, 18, 46), Vector3(200, 6, 40), Vector3(134, 24, 28)],
		"label": Vector2i(172, 34),
		"levels": Vector2i(16, 19),
		"tint": Color(1.0, 0.95, 0.86),
		"fog": 0.15,
		"style": BANNER_STYLE,
	},
	{
		"id": &"crowgate",
		"name": "Crowgate",
		"hearts": [Vector3(38, -78, 44), Vector3(4, -74, 34), Vector3(76, -88, 32)],
		"label": Vector2i(40, -104),
		"levels": Vector2i(19, 22),
		"tint": Color(0.78, 0.78, 0.88),
		"fog": 0.4,
		"style": CROW_STYLE,
	},
	{
		"id": &"broken_crown",
		"name": "The Broken Crown",
		"hearts": [Vector3(172, -90, 46), Vector3(208, -78, 34), Vector3(134, -92, 32)],
		"label": Vector2i(176, -60),
		"levels": Vector2i(22, 25),
		"tint": Color(1.0, 0.9, 0.86),
		"fog": 0.12,
		"style": CROWN_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-40, -146, 292, 220)
const COAST: PackedVector2Array = [
	Vector2(-5, -4),
	Vector2(-13, -14),
	Vector2(-6, -26),
	Vector2(8, -31),
	Vector2(22, -39),
	Vector2(8, -46),
	Vector2(-10, -47),
	Vector2(-24, -58),
	Vector2(-28, -76),
	Vector2(-18, -95),
	Vector2(0, -107),
	Vector2(22, -115),
	Vector2(46, -121),
	Vector2(68, -115),
	Vector2(88, -119),
	Vector2(103, -108),
	Vector2(112, -100),
	Vector2(121, -109),
	Vector2(136, -123),
	Vector2(156, -129),
	Vector2(178, -135),
	Vector2(200, -127),
	Vector2(219, -113),
	Vector2(233, -95),
	Vector2(229, -73),
	Vector2(235, -56),
	Vector2(221, -43),
	Vector2(209, -36),
	Vector2(223, -27),
	Vector2(238, -12),
	Vector2(232, 8),
	Vector2(240, 26),
	Vector2(224, 43),
	Vector2(203, 51),
	Vector2(180, 61),
	Vector2(156, 55),
	Vector2(134, 59),
	Vector2(119, 47),
	Vector2(109, 37),
	Vector2(98, 49),
	Vector2(80, 59),
	Vector2(56, 55),
	Vector2(34, 63),
	Vector2(12, 55),
	Vector2(-9, 46),
	Vector2(-14, 32),
	Vector2(-5, 23),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Leaves the land has dropped.
	[Vector2(-26, -30), Vector2(6, 4)],
	[Vector2(108, 58), Vector2(6, 4)],
	[Vector2(236, -34), Vector2(5, 4)],
	[Vector2(112, -126), Vector2(5, 3)],
]
const RANGES: Array[Dictionary] = [
	# Applemere: low hills between the orchards.
	{"points": [Vector2(26, 44), Vector2(36, 48), Vector2(46, 46)], "width": 7.0},
	{"points": [Vector2(88, -4), Vector2(96, -10)], "width": 7.0},
	{"points": [Vector2(62, 46), Vector2(72, 48)], "width": 7.0},
	{"points": [Vector2(90, 34), Vector2(98, 32)], "width": 6.0},
	# The Old Front, in the middle of everything: the hills both armies wanted.
	{"points": [Vector2(98, -42), Vector2(110, -52), Vector2(122, -58)], "width": 10.0},
	{"points": [Vector2(132, -36), Vector2(144, -44), Vector2(156, -46)], "width": 9.0},
	{"points": [Vector2(84, -52), Vector2(92, -62)], "width": 8.0},
	{"points": [Vector2(128, -72), Vector2(140, -68)], "width": 7.0},
	# Bannerfield.
	{"points": [Vector2(158, 44), Vector2(170, 48), Vector2(180, 46)], "width": 8.0},
	{"points": [Vector2(214, -12), Vector2(224, -8)], "width": 7.0},
	{"points": [Vector2(212, 34), Vector2(222, 28)], "width": 7.0},
	{"points": [Vector2(136, -8), Vector2(144, -14)], "width": 7.0},
	# Crowgate.
	{"points": [Vector2(-16, -62), Vector2(-14, -74), Vector2(-8, -84)], "width": 7.0},
	{"points": [Vector2(4, -98), Vector2(16, -104), Vector2(28, -104)], "width": 8.0},
	{"points": [Vector2(60, -106), Vector2(72, -104)], "width": 8.0},
	{"points": [Vector2(44, -52), Vector2(56, -54)], "width": 7.0},
	{"points": [Vector2(88, -106), Vector2(96, -102)], "width": 7.0},
	# The Broken Crown: the points of the crown.
	{"points": [Vector2(132, -112), Vector2(142, -118)], "width": 8.0},
	{"points": [Vector2(160, -122), Vector2(174, -126), Vector2(186, -122)], "width": 9.0},
	{"points": [Vector2(210, -108), Vector2(220, -98)], "width": 8.0},
	{"points": [Vector2(218, -70), Vector2(222, -60)], "width": 7.0},
	{"points": [Vector2(158, -62), Vector2(168, -58)], "width": 7.0},
]
const PATHS: Array[Dictionary] = [
	# From the plot for sale to the road.
	{"points": [Vector2(41.5, 7), Vector2(42, 11)], "width": 1.4},
	# The King's Road: Windfall -> Pressfold -> the Tally Bridge -> Parley.
	{
		"points":
		[
			Vector2(34, 11),
			Vector2(48, 12),
			Vector2(66, 14),
			Vector2(84, 12),
			Vector2(102, 13),
			Vector2(126, 13),
			Vector2(138, 11),
			Vector2(150, 14),
		],
		"width": 2.2,
	},
	# North between the lake and the sea, to Rookrest.
	{
		"points":
		[
			Vector2(17, -1),
			Vector2(18, -14),
			Vector2(30, -20),
			Vector2(35, -34),
			Vector2(32, -48),
			Vector2(28, -60),
			Vector2(30, -66),
		],
		"width": 1.9,
	},
	# The orchards south of the town.
	{
		"points":
		[
			Vector2(17, 22),
			Vector2(16, 34),
			Vector2(34, 37),
			Vector2(54, 34),
			Vector2(72, 38),
			Vector2(82, 28),
			Vector2(84, 12),
		],
		"width": 1.7,
	},
	# Pressfold to the shore of the Mere.
	{"points": [Vector2(66, 14), Vector2(64, 0), Vector2(60, -11)], "width": 1.6},
	# Bannerfield: Parley -> the Last Line.
	{
		"points":
		[Vector2(150, 14), Vector2(166, 20), Vector2(184, 23), Vector2(200, 15), Vector2(206, 4)],
		"width": 1.9,
	},
	# Parley -> the Muster Barrow.
	{
		"points":
		[Vector2(150, 14), Vector2(139, 22), Vector2(135, 31), Vector2(139, 37), Vector2(145, 36)],
		"width": 1.7
	},
	# Up out of the fields, to Regent's Rest.
	{
		"points":
		[
			Vector2(150, 14),
			Vector2(160, -4),
			Vector2(176, -12),
			Vector2(190, -18),
			Vector2(194, -34),
			Vector2(196, -50),
			Vector2(204, -64),
		],
		"width": 1.9,
	},
	{"points": [Vector2(206, 4), Vector2(200, -8), Vector2(190, -18)], "width": 1.6},
	# The Broken Crown: Regent's Rest -> the moat bridge -> the gate.
	{
		"points":
		[
			Vector2(204, -64),
			Vector2(190, -70),
			Vector2(173, -72),
			Vector2(172, -80),
			Vector2(172, -94),
		],
		"width": 2.0,
	},
	# Round the back, where the leaves are deepest.
	{
		"points":
		[
			Vector2(204, -64),
			Vector2(208, -84),
			Vector2(200, -106),
			Vector2(180, -112),
			Vector2(154, -110),
			Vector2(144, -98),
			Vector2(146, -84),
		],
		"width": 1.5,
	},
	# West over the old border to the Crow Gate.
	{
		"points":
		[
			Vector2(173, -72),
			Vector2(158, -76),
			Vector2(146, -84),
			Vector2(128, -86),
			Vector2(112, -84),
			Vector2(94, -84),
			Vector2(76, -78),
			Vector2(58, -76),
			Vector2(46, -73),
		],
		"width": 1.8,
	},
	{"points": [Vector2(30, -66), Vector2(38, -72), Vector2(46, -73)], "width": 1.8},
	# Crowgate's graves.
	{
		"points":
		[
			Vector2(30, -66),
			Vector2(12, -68),
			Vector2(0, -78),
			Vector2(10, -90),
			Vector2(32, -96),
			Vector2(56, -92),
			Vector2(58, -76),
		],
		"width": 1.5,
	},
]
## The quay, the Tally Bridge, the bridge over the moat and a jetty into the Mere.
const PIERS: Array[Rect2i] = [
	Rect2i(-22, 9, 33, 3),
	Rect2i(105, 12, 20, 3),
	Rect2i(171, -89, 3, 12),
	Rect2i(59, -21, 3, 10),
]
const FERRIES: Array[Dictionary] = [
	{
		"name": "Ferry",
		"cell": Vector2i(-15, 9),
		"title": "The Bruised Apple",
	},
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_apple"],
	# Windfall.
	[Vector2i(6, 6), &"house_timber"],
	[Vector2i(12, 3), &"house_barn"],
	[Vector2i(23, 3), &"house_timber"],
	[Vector2i(30, 6), &"house_barn"],
	[Vector2i(4, 19), &"house_barn"],
	[Vector2i(11, 20), &"house_timber"],
	[Vector2i(23, 20), &"house_timber"],
	[Vector2i(30, 18), &"house_barn"],
	[Vector2i(10, 8), &"stall_apple"],
	# Pressfold, around the Old Press.
	[Vector2i(74, 8), &"windmill"],
	[Vector2i(58, 8), &"house_timber"],
	[Vector2i(56, 20), &"house_barn"],
	[Vector2i(67, 20), &"stall_apple"],
	[Vector2i(79, 20), &"scarecrow"],
	# Parley: the inn both armies agreed on.
	[Vector2i(143, 8), &"house_barn"],
	[Vector2i(156, 9), &"house_timber"],
	[Vector2i(158, 19), &"stall_apple"],
	[Vector2i(150, 9), &"warbanner"],
	# The Last Line.
	[Vector2i(200, 0), &"warbanner"],
	[Vector2i(206, 0), &"warbanner"],
	[Vector2i(212, 0), &"warbanner"],
	# Rookrest.
	[Vector2i(22, -70), &"house_timber"],
	[Vector2i(36, -64), &"house_barn"],
	[Vector2i(14, -73), &"scarecrow"],
	# The Crow Gate.
	[Vector2i(46, -77), &"crow_gate"],
	[Vector2i(70, -84), &"scarecrow"],
	# Regent's Rest.
	[Vector2i(198, -70), &"house_timber"],
	[Vector2i(211, -68), &"house_barn"],
	# The Broken Crown.
	[Vector2i(172, -95), &"broken_crown"],
	[Vector2i(164, -91), &"warbanner"],
	[Vector2i(180, -91), &"warbanner"],
]
const PONDS: Array[Array] = [
	# The Mere.
	[Vector2(60, -25), Vector2(17, 8)],
	[Vector2(36, 27), Vector2(5, 3)],
	[Vector2(178, 36), Vector2(5, 3)],
	[Vector2(152, -98), Vector2(4, 3)],
]
const CREEKS: Array[Dictionary] = [
	# The Tally, from the Old Front to the sea in the south.
	{
		"points":
		[
			Vector2(116, -44),
			Vector2(112, -30),
			Vector2(118, -14),
			Vector2(115, 4),
			Vector2(115, 20),
			Vector2(108, 32),
			Vector2(109, 46),
		],
		"width": 5.0
	},
	# The moat, or what is left of it.
	{
		"points":
		[
			Vector2(152, -92),
			Vector2(156, -84),
			Vector2(166, -82),
			Vector2(178, -82),
			Vector2(188, -84),
			Vector2(192, -92),
		],
		"width": 3.6
	},
]
const FIELDS: Array[Dictionary] = [
	{"rect": Rect2i(76, 17, 10, 6), "gap": [Vector2i(80, 17), Vector2i(81, 17)]},
	{"rect": Rect2i(130, 14, 9, 5), "gap": [Vector2i(134, 14), Vector2i(135, 14)]},
]
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(38, -3)
const OUTCROPS: Array[Array] = [
	[Vector2(0, 38), Vector2(4, 3)],
	[Vector2(50, 0), Vector2(3.5, 3)],
	[Vector2(96, 22), Vector2(4, 3)],
	[Vector2(6, -14), Vector2(3.5, 3)],
	[Vector2(84, -30), Vector2(4, 3)],
	[Vector2(130, 44), Vector2(4, 3)],
	[Vector2(172, 4), Vector2(4, 3)],
	[Vector2(196, 34), Vector2(4, 3)],
	[Vector2(222, 12), Vector2(3.5, 3)],
	[Vector2(12, -56), Vector2(4, 3)],
	[Vector2(44, -86), Vector2(3.5, 3)],
	[Vector2(78, -68), Vector2(4, 3)],
	[Vector2(24, -84), Vector2(4, 3)],
	[Vector2(186, -52), Vector2(4, 3)],
	[Vector2(130, -98), Vector2(4, 3)],
	[Vector2(192, -96), Vector2(3.5, 3)],
	[Vector2(166, -108), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(37, 8), Vector2i(20, -3), Vector2i(20, 25), Vector2i(153, 18), Vector2i(33, -69)
]
## The Crownless Hall is behind the castle's own door: "house" instead of a "cave".
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "BarrowEntrance",
		"cell": Vector2i(145, 33),
		"scene": "res://src/world/dungeons/barrow.tscn",
		"spawn": "FromHub",
		"outside": "FromBarrow",
		"title": "Muster Barrow",
		"cave": &"cave_barrow",
	},
	{
		"name": "HallEntrance",
		"cell": Vector2i(172, -95),
		"scene": "res://src/world/dungeons/hall.tscn",
		"spawn": "FromHub",
		"outside": "FromHall",
		"title": "Crownless Hall",
		"house": &"broken_crown",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"windfall", "cell": Vector2i(21, 14), "title": "Windfall Waystone", "known": true},
	{"id": &"old_press", "cell": Vector2i(69, 11), "title": "Old Press Waystone"},
	{"id": &"the_mere", "cell": Vector2i(64, -8), "title": "Mere Waystone"},
	{"id": &"parley", "cell": Vector2i(147, 17), "title": "Parley Waystone"},
	{"id": &"last_line", "cell": Vector2i(203, 7), "title": "Last Line Waystone"},
	{"id": &"muster_barrow", "cell": Vector2i(149, 37), "title": "Muster Barrow Waystone"},
	{"id": &"rookrest", "cell": Vector2i(26, -62), "title": "Rookrest Waystone"},
	{"id": &"crow_gate", "cell": Vector2i(52, -71), "title": "Crow Gate Waystone"},
	{"id": &"regents_rest", "cell": Vector2i(200, -61), "title": "Regent's Rest Waystone"},
	{"id": &"broken_crown", "cell": Vector2i(176, -75), "title": "Broken Crown Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"windfall_quay", "cell": Vector2i(2, 10), "title": "Windfall"},
	{"id": &"old_press", "cell": Vector2i(72, 13), "title": "The Old Press"},
	{"id": &"the_mere", "cell": Vector2i(60, -12), "title": "The Mere"},
	{"id": &"parley", "cell": Vector2i(150, 14), "title": "Parley"},
	{"id": &"last_line", "cell": Vector2i(206, 4), "title": "The Last Line"},
	{"id": &"muster_barrow", "cell": Vector2i(145, 37), "title": "Muster Barrow"},
	{"id": &"rookrest", "cell": Vector2i(30, -66), "title": "Rookrest"},
	{"id": &"crow_gate", "cell": Vector2i(46, -73), "title": "The Crow Gate"},
	{"id": &"regents_rest", "cell": Vector2i(204, -64), "title": "Regent's Rest"},
	{"id": &"crownless_gate", "cell": Vector2i(172, -92), "title": "The Broken Crown"},
]
const PROPS: Array[Array] = [
	# Windfall: the first tree, and what fell off it this morning.
	[Vector2i(16, 11), APPLETREE],
	[Vector2i(18, 12), APPLECRATE],
	[Vector2i(27, 15), RUSSETOAK],
	[Vector2i(2, 16), BIRCH],
	[Vector2i(33, 21), APPLETREE],
	[Vector2i(8, 14), APPLECRATE],
	[Vector2i(13, 15), CAMPFIRE],
	[Vector2i(11, 16), LOG],
	# Pressfold.
	[Vector2i(62, 18), CAMPFIRE],
	[Vector2i(60, 19), LOG],
	[Vector2i(78, 10), APPLECRATE],
	[Vector2i(70, 9), PUMPKIN],
	[Vector2i(53, 16), HAYBALE],
	# The shore of the Mere.
	[Vector2i(56, -12), BIRCH],
	[Vector2i(66, -12), BIRCH],
	# Parley: one fire, two sides.
	[Vector2i(152, 18), CAMPFIRE],
	[Vector2i(154, 19), LOG],
	[Vector2i(146, 11), OLDSHIELDS],
	[Vector2i(162, 12), HAYBALE],
	# The Last Line: spears where the men stood.
	[Vector2i(197, 3), SPEARS],
	[Vector2i(215, 3), SPEARS],
	[Vector2i(210, 5), OLDSHIELDS],
	[Vector2i(199, 9), SPEARS],
	[Vector2i(195, -2), DEADBANNER],
	[Vector2i(217, -2), DEADBANNER],
	# The Muster Barrow: a long mound, a stone at each end.
	[Vector2i(138, 41), GRAVE],
	[Vector2i(153, 35), GRAVE],
	[Vector2i(141, 40), SPEARS],
	[Vector2i(152, 37), SPEARS],
	[Vector2i(136, 38), DEADBANNER],
	[Vector2i(154, 39), DEADBANNER],
	[Vector2i(148, 41), OLDSHIELDS],
	# Rookrest.
	[Vector2i(24, -65), CAMPFIRE],
	[Vector2i(25, -65), LOG],
	[Vector2i(40, -68), GRAVE],
	# The Crow Gate.
	[Vector2i(40, -75), CROWTREE],
	[Vector2i(50, -77), CROWTREE],
	[Vector2i(56, -73), GRAVE],
	# Regent's Rest.
	[Vector2i(207, -61), CAMPFIRE],
	[Vector2i(209, -60), LOG],
	# The Broken Crown: what fell off it.
	[Vector2i(166, -75), CROWNSHARD],
	[Vector2i(180, -76), CROWNSHARD],
	[Vector2i(161, -88), MAPLE],
	[Vector2i(184, -88), MAPLE],
	[Vector2i(168, -90), CROWNSHARD],
	[Vector2i(177, -90), CROWNSHARD],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const EMBER: Color = Color(1.0, 0.45, 0.3)
const LIGHTS: Array[Array] = [
	[Vector2i(13, 15), 80, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 2), 56, WINDOW],
	[Vector2i(23, 2), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(-2, 8), 64, WINDOW],
	[Vector2i(-20, 8), 64, WINDOW],
	[Vector2i(62, 18), 80, FIRE],
	[Vector2i(74, 5), 72, WINDOW],
	[Vector2i(58, 7), 56, WINDOW],
	[Vector2i(152, 18), 80, FIRE],
	[Vector2i(156, 8), 56, WINDOW],
	[Vector2i(143, 7), 56, WINDOW],
	[Vector2i(24, -65), 80, FIRE],
	[Vector2i(22, -71), 56, WINDOW],
	[Vector2i(46, -79), 90, EMBER],
	[Vector2i(207, -61), 80, FIRE],
	[Vector2i(198, -71), 56, WINDOW],
	[Vector2i(172, -94), 110, WINDOW],
]
const RESTS: Array[Vector2i] = [
	Vector2i(13, 15), Vector2i(62, 18), Vector2i(152, 18), Vector2i(24, -65), Vector2i(207, -61)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_herring", "sea", 2, Rect2i(-24, -26, 60, 60)],
	[&"fish_salmon", "fresh", 5, Rect2i(40, -38, 42, 26)],
	[&"fish_salmon", "fresh", 3, Rect2i(102, -44, 24, 90)],
	[&"fish_salmon", "fresh", 1, Rect2i(28, 20, 16, 14)],
	[&"fish_tench", "bog", 3, Rect2i(-28, -112, 130, 70)],
	[&"fish_tench", "fresh", 4, Rect2i(146, -100, 52, 26)],
	[&"fish_cod", "sea", 3, Rect2i(200, -50, 50, 100)],
]
const GATHER: Array[Array] = [
	# Applemere: goldenrod by the roads; amber and red gold in the low hills.
	[Vector2i(44, 16), &"goldenrod"],
	[Vector2i(22, -10), &"goldenrod"],
	[Vector2i(10, 34), &"goldenrod"],
	[Vector2i(28, 34), &"goldenrod"],
	[Vector2i(48, 38), &"goldenrod"],
	[Vector2i(66, 30), &"goldenrod"],
	[Vector2i(90, 16), &"goldenrod"],
	[Vector2i(76, -4), &"goldenrod"],
	[Vector2i(40, -28), &"goldenrod"],
	[Vector2i(36, 53), &"red_gold_vein"],
	[Vector2i(68, 52), &"red_gold_vein"],
	[Vector2i(94, -4), &"wolfram_vein"],
	[Vector2i(94, 37), &"red_gold_vein"],
	[Vector2i(50, 5), &"amber_vein"],
	[Vector2i(84, -25), &"wolfram_vein"],
	# Bannerfield: poppies where the line was; wolfram, which is why there was a line.
	[Vector2i(130, 8), &"sentry_poppy"],
	[Vector2i(146, 24), &"sentry_poppy"],
	[Vector2i(168, 14), &"sentry_poppy"],
	[Vector2i(188, 18), &"sentry_poppy"],
	[Vector2i(210, 12), &"sentry_poppy"],
	[Vector2i(166, -4), &"sentry_poppy"],
	[Vector2i(192, -8), &"sentry_poppy"],
	[Vector2i(160, 34), &"sentry_poppy"],
	[Vector2i(168, 53), &"wolfram_vein"],
	[Vector2i(221, -4), &"wolfram_vein"],
	[Vector2i(216, 37), &"wolfram_vein"],
	[Vector2i(140, -5), &"wolfram_vein"],
	[Vector2i(172, 9), &"wolfram_vein"],
	[Vector2i(196, 39), &"wolfram_vein"],
	# Crowgate: crowfoot between the graves; the first kingsilver.
	[Vector2i(24, -56), &"crowfoot"],
	[Vector2i(8, -72), &"crowfoot"],
	[Vector2i(4, -86), &"crowfoot"],
	[Vector2i(20, -92), &"crowfoot"],
	[Vector2i(42, -92), &"crowfoot"],
	[Vector2i(62, -84), &"crowfoot"],
	[Vector2i(84, -78), &"crowfoot"],
	[Vector2i(66, -70), &"crowfoot"],
	[Vector2i(16, -99), &"wolfram_vein"],
	[Vector2i(66, -99), &"kingsilver_vein"],
	[Vector2i(-13, -67), &"wolfram_vein"],
	[Vector2i(50, -47), &"wolfram_vein"],
	[Vector2i(92, -97), &"kingsilver_vein"],
	[Vector2i(24, -79), &"kingsilver_vein"],
	# The Broken Crown: leaves that never fell; kingsilver.
	[Vector2i(138, -88), &"crownleaf"],
	[Vector2i(158, -72), &"crownleaf"],
	[Vector2i(186, -74), &"crownleaf"],
	[Vector2i(202, -76), &"crownleaf"],
	[Vector2i(204, -98), &"crownleaf"],
	[Vector2i(174, -108), &"crownleaf"],
	[Vector2i(150, -106), &"crownleaf"],
	[Vector2i(198, -54), &"crownleaf"],
	[Vector2i(138, -110), &"kingsilver_vein"],
	[Vector2i(174, -117), &"kingsilver_vein"],
	[Vector2i(214, -99), &"kingsilver_vein"],
	[Vector2i(163, -55), &"kingsilver_vein"],
	[Vector2i(186, -47), &"wolfram_vein"],
	[Vector2i(219, -57), &"kingsilver_vein"],
]

const CAMPS: Array[Dictionary] = [
	# Applemere (13–16).
	{"cell": Vector2i(46, 20), "members": [&"bramblehog"], "level": 13},
	{"cell": Vector2i(26, -8), "members": [&"bramblehog"], "level": 13},
	{"cell": Vector2i(8, 28), "members": [&"bramblehog", &"bramblehog"], "level": 13},
	{"cell": Vector2i(4, 48), "members": [&"pipkin", &"bramblehog"], "level": 13},
	{"cell": Vector2i(24, 40), "members": [&"pipkin", &"pipkin"], "level": 14},
	{"cell": Vector2i(48, 27), "members": [&"pipkin", &"bramblehog"], "level": 14},
	{"cell": Vector2i(54, 44), "members": [&"pipkin", &"pipkin"], "level": 14},
	{"cell": Vector2i(78, 0), "members": [&"bramblehog", &"bramblehog"], "level": 14},
	{"cell": Vector2i(42, -12), "members": [&"pipkin", &"bramblehog"], "level": 14},
	{"cell": Vector2i(78, 44), "members": [&"hedgewitch"], "level": 15},
	{"cell": Vector2i(92, 26), "members": [&"hedgewitch", &"pipkin"], "level": 15},
	{"cell": Vector2i(84, -18), "members": [&"hedgewitch", &"bramblehog"], "level": 15},
	{"cell": Vector2i(100, 2), "members": [&"hedgewitch", &"pipkin"], "level": 15},
	{"cell": Vector2i(86, 50), "members": [&"hedgewitch", &"pipkin", &"pipkin"], "level": 16},
	{"cell": Vector2i(100, -20), "members": [&"hedgewitch", &"bramblehog"], "level": 16},
	# Bannerfield (16–19).
	{"cell": Vector2i(130, 2), "members": [&"levyman", &"levyman"], "level": 16},
	{"cell": Vector2i(128, 26), "members": [&"levyman", &"volleyer"], "level": 16},
	{"cell": Vector2i(168, 28), "members": [&"levyman", &"volleyer"], "level": 17},
	{"cell": Vector2i(152, 28), "members": [&"volleyer", &"volleyer"], "level": 17},
	{"cell": Vector2i(164, 8), "members": [&"levyman", &"levyman"], "level": 17},
	{"cell": Vector2i(128, -20), "members": [&"levyman", &"volleyer"], "level": 17},
	{"cell": Vector2i(150, 46), "members": [&"levyman", &"levyman", &"volleyer"], "level": 18},
	{"cell": Vector2i(186, 8), "members": [&"bannerman", &"levyman"], "level": 18},
	{"cell": Vector2i(190, 44), "members": [&"bannerman", &"volleyer"], "level": 18},
	{"cell": Vector2i(210, 22), "members": [&"levyman", &"levyman", &"volleyer"], "level": 18},
	{"cell": Vector2i(170, -24), "members": [&"bannerman", &"levyman"], "level": 18},
	{"cell": Vector2i(224, 0), "members": [&"bannerman", &"levyman", &"levyman"], "level": 19},
	{"cell": Vector2i(210, -18), "members": [&"bannerman", &"volleyer"], "level": 19},
	{"cell": Vector2i(230, 28), "members": [&"bannerman", &"levyman", &"volleyer"], "level": 19},
	# Crowgate (19–22).
	{"cell": Vector2i(38, -53), "members": [&"gallowcrow"], "level": 19},
	{
		"cell": Vector2i(18, -52),
		"members": [&"gallowcrow", &"gallowcrow", &"gallowcrow"],
		"level": 19
	},
	{"cell": Vector2i(2, -62), "members": [&"strawman"], "level": 20},
	{"cell": Vector2i(68, -62), "members": [&"strawman", &"gallowcrow"], "level": 20},
	{"cell": Vector2i(14, -78), "members": [&"strawman", &"strawman", &"strawman"], "level": 20},
	{"cell": Vector2i(82, -88), "members": [&"gallowcrow", &"strawman"], "level": 20},
	{
		"cell": Vector2i(-12, -92),
		"members": [&"crowcaller", &"gallowcrow", &"crowcaller"],
		"level": 21
	},
	{"cell": Vector2i(48, -102), "members": [&"crowcaller", &"strawman"], "level": 21},
	{"cell": Vector2i(34, -88), "members": [&"strawman", &"strawman", &"strawman"], "level": 21},
	{"cell": Vector2i(72, -94), "members": [&"crowcaller", &"gallowcrow"], "level": 21},
	{
		"cell": Vector2i(100, -94),
		"members": [&"crowcaller", &"strawman", &"gallowcrow"],
		"level": 22
	},
	{
		"cell": Vector2i(32, -110),
		"members": [&"crowcaller", &"crowcaller", &"crowcaller"],
		"level": 22
	},
	# The Broken Crown (22–24).
	{"cell": Vector2i(178, -52), "members": [&"crownhart"], "level": 22},
	{"cell": Vector2i(208, -50), "members": [&"crownhart", &"crownhart"], "level": 22},
	{"cell": Vector2i(120, -92), "members": [&"crownhart"], "level": 22},
	{"cell": Vector2i(180, -62), "members": [&"crownhart", &"crownhart"], "level": 22},
	{"cell": Vector2i(148, -76), "members": [&"kingless"], "level": 23},
	{"cell": Vector2i(214, -84), "members": [&"magister", &"crownhart"], "level": 23},
	{"cell": Vector2i(138, -102), "members": [&"magister", &"crownhart"], "level": 23},
	{"cell": Vector2i(190, -104), "members": [&"kingless", &"magister"], "level": 23},
	{"cell": Vector2i(162, -114), "members": [&"magister", &"magister"], "level": 24},
	{"cell": Vector2i(192, -116), "members": [&"kingless", &"crownhart"], "level": 24},
	{"cell": Vector2i(220, -88), "members": [&"kingless", &"magister"], "level": 24},
	{"cell": Vector2i(148, -120), "members": [&"kingless", &"magister"], "level": 24},
	# Out at night only.
	{
		"cell": Vector2i(62, 38),
		"members": [&"hedgewitch", &"hedgewitch"],
		"level": 15,
		"night": true
	},
	{"cell": Vector2i(180, 14), "members": [&"bannerman", &"levyman"], "level": 18, "night": true},
	{
		"cell": Vector2i(20, -72),
		"members": [&"crowcaller", &"gallowcrow", &"gallowcrow"],
		"level": 21,
		"night": true
	},
	{"cell": Vector2i(164, -68), "members": [&"kingless", &"kingless"], "level": 23, "night": true},
	# Patrols on the roads.
	{
		"cell": Vector2i(94, 13),
		"route": [Vector2i(86, 12), Vector2i(94, 13), Vector2i(102, 13)],
		"members": [&"pipkin", &"bramblehog"],
		"level": 14
	},
	{
		"cell": Vector2i(176, 22),
		"route": [Vector2i(168, 20), Vector2i(184, 23), Vector2i(196, 18)],
		"members": [&"levyman", &"levyman", &"volleyer"],
		"level": 17
	},
	{
		"cell": Vector2i(194, -34),
		"route": [Vector2i(188, -18), Vector2i(194, -34), Vector2i(196, -48)],
		"members": [&"bannerman", &"levyman"],
		"level": 19
	},
	{
		"cell": Vector2i(66, -77),
		"route": [Vector2i(60, -76), Vector2i(76, -78), Vector2i(90, -84)],
		"members": [&"strawman", &"gallowcrow"],
		"level": 21
	},
	{
		"cell": Vector2i(130, -86),
		"route": [Vector2i(144, -85), Vector2i(130, -86), Vector2i(116, -84)],
		"members": [&"kingless", &"crownhart"],
		"level": 23
	},
	{"cell": Vector2i(160, -58), "members": [&"crownhart", &"crownhart"], "level": 22},
	{"cell": Vector2i(212, -76), "members": [&"magister", &"crownhart"], "level": 23},
	{"cell": Vector2i(206, -104), "members": [&"magister", &"magister"], "level": 24},
	{"cell": Vector2i(172, -104), "members": [&"kingless"], "level": 23},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"bramblehog": "res://src/entities/enemies/bramblehog.tscn",
	&"pipkin": "res://src/entities/enemies/pipkin.tscn",
	&"hedgewitch": "res://src/entities/enemies/hedgewitch.tscn",
	&"levyman": "res://src/entities/enemies/levyman.tscn",
	&"volleyer": "res://src/entities/enemies/volleyer.tscn",
	&"bannerman": "res://src/entities/enemies/bannerman.tscn",
	&"gallowcrow": "res://src/entities/enemies/gallowcrow.tscn",
	&"strawman": "res://src/entities/enemies/strawman.tscn",
	&"crowcaller": "res://src/entities/enemies/crowcaller.tscn",
	&"crownhart": "res://src/entities/enemies/crownhart.tscn",
	&"kingless": "res://src/entities/enemies/kingless.tscn",
	&"magister": "res://src/entities/enemies/magister.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(12, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromBarrow": Vector2(145, 36),
	"FromHall": Vector2(172, -93),
}
## The first of the Marches' folk in art_puppets.gd BAKED.
const NPC_ROW: int = 80
const PLAYER_START: Vector2 = Vector2(200, 184)
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Tilda Corewell",
		"row": NPC_ROW,
		"prompt": "Trade"
	},
	{
		"name": "HarborReeve",
		"pos": Vector2(104, 188),
		"display": "Harbor Reeve Osmund",
		"row": NPC_ROW + 1,
		"lines":
		[
			"Windfall. It has been October here for as long as anyone has kept a calendar.",
			"The King's Road goes east. There's no king at the end of it. That's the trouble.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Hessa Nailwright",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"Both armies had their nails from me. I charged them the same.",
			"Wolfram, that's what they fought for. It takes a hot fire and a cool head.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(408, 152),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(360, 88),
		"display": "Old Fenwick",
		"row": NPC_ROW + 3,
		"lines":
		[
			"A bramblehog hide comes with the pins already in. You're welcome.",
			"Harts with gold on their heads, up north. I saw one once. It saw me first.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(376, 88),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(120, 248),
		"display": "Sister Quince",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Goldenrod for the sneezes, poppies for the pain, crowfoot for the crows.",
			"Everything here is just about to fall. Pick it one moment before.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(136, 248),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "StashChest",
		"pos": Vector2(312, 232),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	# Pressfold, in Applemere.
	{
		"name": "Pressmaster",
		"pos": Vector2(1040, 184),
		"display": "Pressmaster Odo",
		"row": NPC_ROW + 5,
		"lines":
		[
			"The mill turns, the press presses, and the apples keep coming. Send help.",
			"Some of the apples have started to walk. I blame the hedgewitches.",
		],
	},
	# Parley, in Bannerfield.
	{
		"name": "Sergeant",
		"pos": Vector2(2424, 200),
		"display": "Sergeant Maud",
		"row": NPC_ROW + 6,
		"flip": true,
		"lines":
		[
			"I've served on both sides. The soup is worse on the left.",
			"Nobody told the levies it's over. I tried. They asked for my papers.",
		],
	},
	# Rookrest, in Crowgate.
	{
		"name": "CrowReader",
		"pos": Vector2(520, -1080),
		"display": "Crow-Reader Wystan",
		"row": NPC_ROW + 7,
		"lines":
		[
			"One for sorrow, two for joy. I stopped counting at nine hundred.",
			"The Gate is east of here. It's shut. The crows go over it and laugh.",
		],
	},
	# Regent's Rest, in the Broken Crown.
	{
		"name": "Steward",
		"pos": Vector2(3192, -1040),
		"display": "Steward Philippa",
		"row": NPC_ROW + 8,
		"lines":
		[
			"His Majesty will be with you shortly. He has been with us shortly for ninety years.",
			"The knights still guard the chair. Whoever sits down in it, they serve. Don't.",
		],
	},
]
