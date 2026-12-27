extends RefCounted
## The Undertide's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): a sea
## floor, levels 16–29. One afternoon the sea went up instead of out, and stayed there,
## overhead, like a ceiling with weather in it. One landmass, sloping down from the west
## shore to the bottom of everything in the southeast. Same constants as world_layout.gd,
## which explains them. Hangwater is at (0, 0)–(33, 21) on the western shore.
##
## Regions: the Coral Steps (16–19), terraces that are still growing; the Pearlfields
## (19–22), white sand in the northeast; Wreckwall (23–26), everything that ever sank, in
## the south; the Long Trench (26–29), where the light gives up. From Hangwater one road
## goes east to Branchwick and Openshell, another south to Keelover; both end at Plumb,
## where a rope from above comes down.

const SEED: int = 89
const MAP_PATH: String = "res://src/world/overworld/undertide_map.tscn"
const Folk = preload("res://tools/content/tide_folk.gd")
const TOWN: GDScript = preload("res://tools/content/hangwater_painter.gd")
const SHOP: String = "res://data/shops/tide_merchant.tres"
const FORGE: String = "res://data/crafting/tide_forge.tres"
const CAULDRON: String = "res://data/crafting/tide_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/tide_workbench.tres"
const GROUND: String = "Coralsand"
const GROUND_ROW: int = 344
const PLATEAU: int = 348
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const PEARLSAND_ROW: int = 345
const WRECKSILT_ROW: int = 346
const OOZE_ROW: int = 347
const PEARLSAND_PLATEAU_ROW: int = 350
const WRECKSILT_PLATEAU_ROW: int = 351
const OOZE_PLATEAU_ROW: int = 352
const WATER_ROW: int = 24

const CORALTREE: StringName = &"coraltree"
const TUBESPONGE: StringName = &"tubesponge"
const KELPTREE: StringName = &"kelptree"
const MASTWOOD: StringName = &"mastwood"
const VENTSPIRE: StringName = &"ventspire"
const BRAINCORAL: StringName = &"braincoral"
const GIANTCLAM: StringName = &"giantclam"
const JETSAM: StringName = &"jetsam"
const SEARIB: StringName = &"searib"
const GLOWPOD: StringName = &"glowpod"
const TIDESTONE: StringName = &"tidestone"
const TRENCHSTONE: StringName = &"trenchstone"
const LOSTANCHOR: StringName = &"lostanchor"
const LOSTCANNON: StringName = &"lostcannon"
const NETRACK: StringName = &"netrack"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const DRIFTWOOD: StringName = &"driftwood"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const CORAL_STYLE: Dictionary = {
	"trees": [[CORALTREE, 5.0], [TUBESPONGE, 1.6], [KELPTREE, 0.8]],
	"tree_base": 0.045,
	"tree_grove": 0.42,
	"tree_edge": 0.36,
	"clutter": [[BRAINCORAL, 0.014], [TIDESTONE, 0.007], [GIANTCLAM, 0.003], [STUMP, 0.003]],
	"decor": [[&"starfish", 0.018], [&"seashell", 0.03], [&"tidegrass", 0.06]],
	"water_decor": [[&"bubbles", 0.05]],
}
const PEARL_STYLE: Dictionary = {
	"trees": [[KELPTREE, 4.0], [CORALTREE, 0.6]],
	"tree_base": 0.02,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[GIANTCLAM, 0.014], [TIDESTONE, 0.005], [BRAINCORAL, 0.003], [LOG, 0.003]],
	"decor": [[&"loosepearl", 0.02], [&"seashell", 0.035], [&"tidegrass", 0.05]],
	"water_decor": [[&"bubbles", 0.08]],
	"grass_row": PEARLSAND_ROW,
	"plateau_row": PEARLSAND_PLATEAU_ROW,
}
const WRECK_STYLE: Dictionary = {
	"trees": [[MASTWOOD, 4.0], [KELPTREE, 1.4]],
	"tree_base": 0.028,
	"tree_grove": 0.32,
	"tree_edge": 0.28,
	"clutter":
	[
		[JETSAM, 0.013],
		[LOSTANCHOR, 0.004],
		[LOSTCANNON, 0.004],
		[SEARIB, 0.004],
		[DRIFTWOOD, 0.004]
	],
	"decor": [[&"plank", 0.05], [&"tidegrass", 0.04], [&"seashell", 0.01]],
	"grass_row": WRECKSILT_ROW,
	"plateau_row": WRECKSILT_PLATEAU_ROW,
}
const TRENCH_STYLE: Dictionary = {
	"trees": [[VENTSPIRE, 5.0], [KELPTREE, 0.5]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.32,
	"clutter": [[GLOWPOD, 0.014], [TRENCHSTONE, 0.01], [SEARIB, 0.006], [DRIFTWOOD, 0.002]],
	"decor": [[&"seaglow", 0.05], [&"plank", 0.004]],
	"water_decor": [[&"bubbles", 0.05]],
	"grass_row": OOZE_ROW,
	"plateau_row": OOZE_PLATEAU_ROW,
	"water_row": WATER_ROW,
	"pools": 0.05,
	"pool_grain": 0.8,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"hangwater",
		"name": "Hangwater",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"coral_steps",
		"name": "The Coral Steps",
		"hearts": [Vector3(20, 12, 38), Vector3(52, -22, 40), Vector3(62, 30, 38)],
		"label": Vector2i(56, -32),
		"levels": Vector2i(16, 19),
		"tint": Color(0.94, 1.0, 1.04),
		"fog": 0.0,
		"sea": 1.0,
		"style": CORAL_STYLE,
	},
	{
		"id": &"pearlfields",
		"name": "The Pearlfields",
		"hearts": [Vector3(112, -38, 44), Vector3(156, -24, 42), Vector3(84, -58, 28)],
		"label": Vector2i(140, -12),
		"levels": Vector2i(19, 22),
		"tint": Color(0.9, 0.97, 1.08),
		"fog": 0.1,
		"sea": 0.85,
		"style": PEARL_STYLE,
	},
	{
		"id": &"wreckwall",
		"name": "Wreckwall",
		"hearts": [Vector3(38, 84, 42), Vector3(82, 98, 42), Vector3(16, 108, 28)],
		"label": Vector2i(60, 124),
		"levels": Vector2i(23, 26),
		"tint": Color(0.84, 0.93, 0.97),
		"fog": 0.35,
		"sea": 0.5,
		"style": WRECK_STYLE,
	},
	{
		"id": &"long_trench",
		"name": "The Long Trench",
		"hearts": [Vector3(150, 56, 44), Vector3(178, 88, 42), Vector3(138, 104, 34)],
		"label": Vector2i(168, 78),
		"levels": Vector2i(26, 29),
		"tint": Color(0.66, 0.74, 1.02),
		"fog": 0.2,
		"sea": 0.12,
		"style": TRENCH_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-60, -92, 290, 240)
const COAST: PackedVector2Array = [
	Vector2(-5, -4),
	Vector2(-5, 23),
	Vector2(-14, 32),
	Vector2(-8, 46),
	Vector2(-18, 58),
	Vector2(-10, 72),
	Vector2(-22, 86),
	Vector2(-16, 102),
	Vector2(-24, 116),
	Vector2(-6, 128),
	Vector2(16, 136),
	Vector2(40, 130),
	Vector2(62, 138),
	Vector2(86, 132),
	Vector2(106, 138),
	Vector2(128, 130),
	Vector2(150, 136),
	Vector2(172, 126),
	Vector2(196, 130),
	Vector2(212, 112),
	Vector2(206, 92),
	Vector2(216, 72),
	Vector2(208, 50),
	Vector2(214, 28),
	Vector2(200, 8),
	Vector2(206, -14),
	Vector2(196, -34),
	Vector2(202, -52),
	Vector2(184, -68),
	Vector2(160, -64),
	Vector2(140, -78),
	Vector2(116, -72),
	Vector2(94, -82),
	Vector2(72, -74),
	Vector2(52, -66),
	Vector2(36, -52),
	Vector2(22, -44),
	Vector2(10, -34),
	Vector2(14, -20),
	Vector2(4, -12),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Where the bottom comes up for a look at the wall of water.
	[Vector2(-34, -30), Vector2(6, 4)],
	[Vector2(-42, 44), Vector2(5, 3)],
	[Vector2(-44, 100), Vector2(6, 4)],
	[Vector2(220, -20), Vector2(4, 3)],
	[Vector2(34, -76), Vector2(6, 3)],
]
const RANGES: Array[Dictionary] = [
	# Coral Steps: the steps, which the coral built and nobody has finished.
	{"points": [Vector2(26, -28), Vector2(34, -34)], "width": 7.0},
	{"points": [Vector2(44, 26), Vector2(54, 22)], "width": 7.0},
	{"points": [Vector2(82, 8), Vector2(88, 16)], "width": 7.0},
	{"points": [Vector2(74, -46), Vector2(84, -50)], "width": 8.0},
	{"points": [Vector2(8, 48), Vector2(18, 52)], "width": 7.0},
	{"points": [Vector2(78, 40), Vector2(88, 44)], "width": 7.0},
	{"points": [Vector2(36, -10), Vector2(44, -13)], "width": 6.0},
	# Pearlfields: low white ridges.
	{"points": [Vector2(114, -60), Vector2(124, -62)], "width": 8.0},
	{"points": [Vector2(174, -52), Vector2(184, -50)], "width": 7.0},
	{"points": [Vector2(150, -24), Vector2(160, -20)], "width": 7.0},
	{"points": [Vector2(186, -10), Vector2(192, -2)], "width": 7.0},
	{"points": [Vector2(110, -10), Vector2(116, -4)], "width": 7.0},
	{"points": [Vector2(146, 20), Vector2(156, 18)], "width": 7.0},
	{"points": [Vector2(80, -64), Vector2(88, -61)], "width": 7.0},
	# Wreckwall: silt banked up against what sank.
	{"points": [Vector2(0, 72), Vector2(6, 78)], "width": 7.0},
	{"points": [Vector2(66, 72), Vector2(76, 68)], "width": 8.0},
	{"points": [Vector2(2, 98), Vector2(10, 94)], "width": 7.0},
	{"points": [Vector2(56, 103), Vector2(64, 101)], "width": 7.0},
	{"points": [Vector2(98, 106), Vector2(106, 112)], "width": 8.0},
	{"points": [Vector2(102, 56), Vector2(110, 52)], "width": 7.0},
	{"points": [Vector2(12, 122), Vector2(22, 126)], "width": 7.0},
	# The Long Trench: its walls.
	{"points": [Vector2(112, 82), Vector2(122, 88)], "width": 8.0},
	{"points": [Vector2(160, 42), Vector2(170, 38)], "width": 8.0},
	{"points": [Vector2(188, 70), Vector2(196, 74)], "width": 8.0},
	{"points": [Vector2(152, 88), Vector2(160, 92)], "width": 8.0},
	{"points": [Vector2(144, 118), Vector2(156, 121)], "width": 8.0},
	{"points": [Vector2(116, 38), Vector2(124, 34)], "width": 7.0},
	{"points": [Vector2(184, 46), Vector2(192, 42)], "width": 7.0},
	{"points": [Vector2(186, 114), Vector2(194, 110)], "width": 7.0},
	{"points": [Vector2(124, 110), Vector2(130, 116)], "width": 7.0},
]
const PATHS: Array[Dictionary] = [
	# The Tide Road: Hangwater -> Branchwick.
	{"points": [Vector2(33, 11), Vector2(46, 12), Vector2(58, 8), Vector2(66, -6)], "width": 2.0},
	# From the plot for sale to the road.
	{"points": [Vector2(44.5, 4), Vector2(44, 12)], "width": 1.4},
	# North out of town, by the Coral Organ.
	{
		"points":
		[
			Vector2(17, -1),
			Vector2(18, -10),
			Vector2(28, -18),
			Vector2(42, -24),
			Vector2(54, -20),
			Vector2(66, -6)
		],
		"width": 1.6
	},
	# Branchwick -> over the Leftover -> Openshell.
	{
		"points":
		[
			Vector2(66, -6),
			Vector2(72, -18),
			Vector2(84, -30),
			Vector2(102, -30),
			Vector2(118, -30),
			Vector2(124, -30)
		],
		"width": 2.0
	},
	# South: Hangwater -> Keelover.
	{
		"points":
		[
			Vector2(17, 22),
			Vector2(20, 34),
			Vector2(28, 48),
			Vector2(34, 62),
			Vector2(40, 74),
			Vector2(46, 86)
		],
		"width": 1.9
	},
	# Branchwick -> Keelover.
	{
		"points":
		[
			Vector2(66, -6),
			Vector2(72, 12),
			Vector2(70, 34),
			Vector2(62, 50),
			Vector2(52, 66),
			Vector2(46, 86)
		],
		"width": 1.7
	},
	# Openshell -> the Plumbline.
	{
		"points":
		[
			Vector2(124, -30),
			Vector2(126, -14),
			Vector2(134, 6),
			Vector2(130, 26),
			Vector2(138, 44),
			Vector2(148, 58)
		],
		"width": 1.9
	},
	# To Old Mother.
	{
		"points": [Vector2(124, -30), Vector2(142, -32), Vector2(156, -40), Vector2(166, -43)],
		"width": 1.7
	},
	# Round the pearl beds.
	{
		"points":
		[
			Vector2(166, -43),
			Vector2(180, -34),
			Vector2(176, -14),
			Vector2(162, -6),
			Vector2(144, 2),
			Vector2(134, 6)
		],
		"width": 1.5
	},
	# Keelover -> the Plumbline, along the wall of wrecks.
	{
		"points":
		[
			Vector2(46, 86),
			Vector2(66, 90),
			Vector2(88, 88),
			Vector2(106, 76),
			Vector2(126, 66),
			Vector2(140, 60),
			Vector2(148, 58)
		],
		"width": 1.9
	},
	# The wreckers' round, past the Unsinkable.
	{
		"points":
		[
			Vector2(46, 86),
			Vector2(34, 98),
			Vector2(22, 110),
			Vector2(40, 118),
			Vector2(62, 114),
			Vector2(78, 107),
			Vector2(88, 88)
		],
		"width": 1.6
	},
	# Down, and then further down.
	{
		"points":
		[Vector2(148, 58), Vector2(162, 68), Vector2(170, 82), Vector2(172, 96), Vector2(180, 100)],
		"width": 1.8
	},
	# The long way down.
	{
		"points":
		[
			Vector2(148, 58),
			Vector2(142, 76),
			Vector2(136, 94),
			Vector2(148, 106),
			Vector2(166, 104),
			Vector2(180, 100)
		],
		"width": 1.5
	},
]
## The quay and the bridge over the Leftover.
const PIERS: Array[Rect2i] = [Rect2i(-22, 9, 33, 3), Rect2i(92, -31, 21, 3)]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(-15, 9), "title": "The Long Way Down"}
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_longway"],
	# Hangwater, around the anchor it is named for.
	[Vector2i(17, 12), &"great_anchor"],
	[Vector2i(6, 6), &"house_conch"],
	[Vector2i(12, 4), &"house_hull"],
	[Vector2i(23, 4), &"house_bell"],
	[Vector2i(30, 6), &"house_conch"],
	[Vector2i(4, 19), &"house_hull"],
	[Vector2i(11, 20), &"house_conch"],
	[Vector2i(23, 20), &"house_hull"],
	[Vector2i(30, 18), &"house_bell"],
	[Vector2i(10, 8), &"stall_net"],
	[Vector2i(19, 4), &"buoylamp"],
	# The Coral Organ.
	[Vector2i(42, -27), &"coral_organ"],
	# Branchwick, which grows.
	[Vector2i(53, -6), &"house_conch"],
	[Vector2i(52, 3), &"house_conch"],
	[Vector2i(78, -6), &"house_conch"],
	[Vector2i(82, -16), &"house_conch"],
	[Vector2i(78, 2), &"stall_net"],
	[Vector2i(58, -9), &"buoylamp"],
	# Openshell, on the pearl beds.
	[Vector2i(117, -37), &"house_conch"],
	[Vector2i(131, -38), &"house_conch"],
	[Vector2i(115, -21), &"house_hull"],
	[Vector2i(135, -23), &"house_conch"],
	[Vector2i(128, -33), &"buoylamp"],
	# Old Mother.
	[Vector2i(166, -46), &"old_mother"],
	# Keelover, where the boats live upside down.
	[Vector2i(35, 83), &"house_hull"],
	[Vector2i(56, 82), &"house_hull"],
	[Vector2i(53, 96), &"house_hull"],
	[Vector2i(30, 92), &"house_hull"],
	[Vector2i(49, 82), &"buoylamp"],
	# What is left of two ships that disagreed.
	[Vector2i(22, 103), &"standing_bow"],
	[Vector2i(74, 101), &"unsinkable"],
	# Plumb, at the end of the rope.
	[Vector2i(151, 66), &"plumb_weight"],
	[Vector2i(155, 50), &"house_bell"],
	[Vector2i(133, 56), &"house_bell"],
	[Vector2i(140, 70), &"house_bell"],
	[Vector2i(162, 58), &"house_bell"],
	[Vector2i(151, 54), &"buoylamp"],
	# The Grate.
	[Vector2i(180, 97), &"the_grate"],
]
const PONDS: Array[Array] = [
	# Water too heavy to go up with the rest.
	[Vector2(48, 44), Vector2(5, 3)],
	[Vector2(100, 10), Vector2(7, 5)],
	[Vector2(140, -54), Vector2(6, 4)],
	[Vector2(67, 81), Vector2(5, 3)],
	[Vector2(122, 102), Vector2(6, 4)],
	[Vector2(200, 86), Vector2(6, 4)],
	[Vector2(24, 84), Vector2(5, 3)],
]
const CREEKS: Array[Dictionary] = [
	# The Leftover: the one river that was asked to come along and said it was busy.
	{
		"points":
		[
			Vector2(104, -90),
			Vector2(100, -56),
			Vector2(102, -30),
			Vector2(98, -10),
			Vector2(100, 6)
		],
		"width": 4.5
	},
]
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(38, -7)
const OUTCROPS: Array[Array] = [
	[Vector2(6, 34), Vector2(4, 3)],
	[Vector2(44, 51), Vector2(3.5, 3)],
	[Vector2(37, 32), Vector2(3.5, 3)],
	[Vector2(55, -43), Vector2(3.5, 3)],
	[Vector2(74, -33), Vector2(3.5, 3)],
	[Vector2(61, 25), Vector2(4, 3)],
	[Vector2(191, -44), Vector2(4, 3)],
	[Vector2(118, 4), Vector2(3.5, 3)],
	[Vector2(65, -57), Vector2(3.5, 3)],
	[Vector2(138, -47), Vector2(4, 3)],
	[Vector2(189, -17), Vector2(3.5, 3)],
	[Vector2(107, -49), Vector2(3.5, 3)],
	[Vector2(55, 127), Vector2(3.5, 3)],
	[Vector2(-2, 61), Vector2(3.5, 3)],
	[Vector2(88, 73), Vector2(3.5, 3)],
	[Vector2(103, 124), Vector2(3.5, 3)],
	[Vector2(77, 120), Vector2(3.5, 3)],
	[Vector2(10, 114), Vector2(3.5, 3)],
	[Vector2(143, 90), Vector2(3.5, 3)],
	[Vector2(163, 29), Vector2(4, 3)],
	[Vector2(203, 58), Vector2(3.5, 3)],
	[Vector2(179, 77), Vector2(3.5, 3)],
	[Vector2(204, 34), Vector2(3.5, 3)],
	[Vector2(132, 107), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(36, 9),
	Vector2i(20, -3),
	Vector2i(62, -8),
	Vector2i(127, -33),
	Vector2i(43, 89),
	Vector2i(151, 55)
]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "LinerEntrance",
		"cell": Vector2i(74, 101),
		"scene": "res://src/world/dungeons/liner.tscn",
		"spawn": "FromHub",
		"outside": "FromLiner",
		"title": "The Unsinkable",
		"house": &"unsinkable",
	},
	{
		"name": "DrainEntrance",
		"cell": Vector2i(180, 97),
		"scene": "res://src/world/dungeons/drain.tscn",
		"spawn": "FromHub",
		"outside": "FromDrain",
		"title": "The Drain",
		"house": &"the_grate",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"hangwater", "cell": Vector2i(22, 14), "title": "Hangwater Waystone", "known": true},
	{"id": &"coral_organ", "cell": Vector2i(47, -21), "title": "Coral Organ Waystone"},
	{"id": &"branchwick", "cell": Vector2i(60, -4), "title": "Branchwick Waystone"},
	{"id": &"openshell", "cell": Vector2i(121, -33), "title": "Openshell Waystone"},
	{"id": &"old_mother", "cell": Vector2i(158, -44), "title": "Old Mother Waystone"},
	{"id": &"keelover", "cell": Vector2i(42, 82), "title": "Keelover Waystone"},
	{"id": &"unsinkable", "cell": Vector2i(71, 107), "title": "Unsinkable Waystone"},
	{"id": &"plumb", "cell": Vector2i(156, 56), "title": "Plumbline Waystone"},
	{"id": &"the_grate", "cell": Vector2i(173, 100), "title": "Grate Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"hangwater_quay", "cell": Vector2i(2, 10), "title": "Hangwater"},
	{"id": &"coral_organ", "cell": Vector2i(42, -24), "title": "The Coral Organ"},
	{"id": &"branchwick", "cell": Vector2i(66, -6), "title": "Branchwick"},
	{"id": &"openshell", "cell": Vector2i(124, -30), "title": "Openshell"},
	{"id": &"old_mother", "cell": Vector2i(166, -43), "title": "Old Mother"},
	{"id": &"keelover", "cell": Vector2i(46, 86), "title": "Keelover"},
	{"id": &"standing_bow", "cell": Vector2i(22, 110), "title": "The Standing Bow"},
	{"id": &"unsinkable", "cell": Vector2i(78, 107), "title": "The Unsinkable"},
	{"id": &"plumb", "cell": Vector2i(148, 58), "title": "The Plumbline"},
	{"id": &"the_grate", "cell": Vector2i(180, 100), "title": "The Grate"},
]
const PROPS: Array[Array] = [
	# Hangwater.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(33, 21), CORALTREE],
	[Vector2i(2, 15), CORALTREE],
	[Vector2i(26, 13), NETRACK],
	[Vector2i(8, 14), GIANTCLAM],
	# Branchwick.
	[Vector2i(72, -1), CAMPFIRE],
	[Vector2i(74, 0), LOG],
	[Vector2i(59, 3), BRAINCORAL],
	[Vector2i(74, -12), GIANTCLAM],
	# Around the Organ.
	[Vector2i(35, -28), BRAINCORAL],
	[Vector2i(49, -29), BRAINCORAL],
	# Openshell.
	[Vector2i(120, -26), CAMPFIRE],
	[Vector2i(118, -25), LOG],
	[Vector2i(129, -24), GIANTCLAM],
	[Vector2i(111, -34), GIANTCLAM],
	[Vector2i(136, -29), NETRACK],
	# Old Mother, and her many children.
	[Vector2i(159, -48), GIANTCLAM],
	[Vector2i(173, -46), GIANTCLAM],
	[Vector2i(175, -41), GIANTCLAM],
	# Keelover.
	[Vector2i(50, 91), CAMPFIRE],
	[Vector2i(52, 92), DRIFTWOOD],
	[Vector2i(40, 90), LOSTCANNON],
	[Vector2i(58, 86), JETSAM],
	[Vector2i(36, 88), NETRACK],
	# Around the wrecks.
	[Vector2i(28, 104), LOSTANCHOR],
	[Vector2i(16, 106), JETSAM],
	[Vector2i(86, 102), JETSAM],
	[Vector2i(86, 99), LOSTCANNON],
	# Plumb.
	[Vector2i(144, 63), CAMPFIRE],
	[Vector2i(142, 62), DRIFTWOOD],
	[Vector2i(156, 70), GLOWPOD],
	[Vector2i(146, 68), GLOWPOD],
	# The Grate.
	[Vector2i(173, 94), GLOWPOD],
	[Vector2i(187, 95), GLOWPOD],
	[Vector2i(187, 99), SEARIB],
	[Vector2i(172, 91), SEARIB],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const PEARL: Color = Color(0.85, 0.8, 1.0)
const GLOW: Color = Color(0.4, 1.0, 0.95)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(72, -1), 80, FIRE],
	[Vector2i(120, -26), 80, FIRE],
	[Vector2i(50, 91), 80, FIRE],
	[Vector2i(144, 63), 80, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 3), 56, WINDOW],
	[Vector2i(23, 3), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(19, 0), 88, WINDOW],
	[Vector2i(53, -7), 56, WINDOW],
	[Vector2i(52, 2), 56, WINDOW],
	[Vector2i(78, -7), 56, WINDOW],
	[Vector2i(82, -17), 56, WINDOW],
	[Vector2i(58, -13), 88, WINDOW],
	[Vector2i(117, -38), 56, WINDOW],
	[Vector2i(131, -39), 56, WINDOW],
	[Vector2i(115, -22), 56, WINDOW],
	[Vector2i(135, -24), 56, WINDOW],
	[Vector2i(128, -37), 88, WINDOW],
	[Vector2i(166, -49), 130, PEARL],
	[Vector2i(35, 82), 56, WINDOW],
	[Vector2i(56, 81), 56, WINDOW],
	[Vector2i(53, 95), 56, WINDOW],
	[Vector2i(30, 91), 56, WINDOW],
	[Vector2i(49, 78), 88, WINDOW],
	[Vector2i(155, 49), 56, WINDOW],
	[Vector2i(133, 55), 56, WINDOW],
	[Vector2i(140, 69), 56, WINDOW],
	[Vector2i(162, 57), 56, WINDOW],
	[Vector2i(151, 50), 88, WINDOW],
	[Vector2i(180, 95), 120, GLOW],
	[Vector2i(156, 69), 60, GLOW],
	[Vector2i(146, 67), 60, GLOW],
	[Vector2i(173, 93), 60, GLOW],
	[Vector2i(187, 94), 60, GLOW],
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15), Vector2i(72, -1), Vector2i(120, -26), Vector2i(50, 91), Vector2i(144, 63)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_cod", "sea", 2, Rect2i(-30, -30, 34, 60)],
	[&"fish_wrasse", "sea", 4, Rect2i(-30, 24, 34, 50)],
	[&"fish_wrasse", "fresh", 2, Rect2i(40, 38, 16, 12)],
	[&"fish_ray", "fresh", 3, Rect2i(90, -76, 24, 94)],
	[&"fish_ray", "fresh", 3, Rect2i(130, -62, 20, 16)],
	[&"fish_grouper", "fresh", 2, Rect2i(59, 75, 16, 12)],
	[&"fish_grouper", "fresh", 1, Rect2i(16, 78, 16, 12)],
	[&"fish_grouper", "sea", 3, Rect2i(-30, 76, 30, 60)],
	[&"fish_supper", "fresh", 3, Rect2i(112, 94, 20, 16)],
	[&"fish_supper", "fresh", 2, Rect2i(192, 80, 16, 12)],
]
const GATHER: Array[Array] = [
	# Coral Steps: reefbloom by the road; wolfram in the steps.
	[Vector2i(59, 37), &"reefbloom"],
	[Vector2i(68, 13), &"reefbloom"],
	[Vector2i(60, -20), &"reefbloom"],
	[Vector2i(40, 17), &"reefbloom"],
	[Vector2i(31, 35), &"reefbloom"],
	[Vector2i(14, -7), &"reefbloom"],
	[Vector2i(55, 50), &"reefbloom"],
	[Vector2i(74, -25), &"reefbloom"],
	[Vector2i(73, 48), &"reefbloom"],
	[Vector2i(30, -24), &"wolfram_vein"],
	[Vector2i(49, 31), &"wolfram_vein"],
	[Vector2i(85, 19), &"wolfram_vein"],
	[Vector2i(79, -41), &"wolfram_vein"],
	[Vector2i(13, 57), &"red_gold_vein"],
	[Vector2i(83, 49), &"wolfram_vein"],
	[Vector2i(40, -6), &"wolfram_vein"],
	# Pearlfields: nacre lilies between the beds, kingsilver in the ridges.
	[Vector2i(83, -38), &"nacre_lily"],
	[Vector2i(155, -7), &"nacre_lily"],
	[Vector2i(169, -14), &"nacre_lily"],
	[Vector2i(185, -21), &"nacre_lily"],
	[Vector2i(138, -39), &"nacre_lily"],
	[Vector2i(122, -14), &"nacre_lily"],
	[Vector2i(170, -27), &"nacre_lily"],
	[Vector2i(152, -33), &"nacre_lily"],
	[Vector2i(139, -8), &"nacre_lily"],
	[Vector2i(119, -54), &"wolfram_vein"],
	[Vector2i(179, -44), &"wolfram_vein"],
	[Vector2i(155, -15), &"wolfram_vein"],
	[Vector2i(189, 1), &"kingsilver_vein"],
	[Vector2i(113, 0), &"kingsilver_vein"],
	[Vector2i(151, 26), &"kingsilver_vein"],
	[Vector2i(84, -55), &"kingsilver_vein"],
	# Wreckwall: rustweed on anything iron, and iron that sank and thought better of it.
	[Vector2i(98, 75), &"rustweed"],
	[Vector2i(61, 110), &"rustweed"],
	[Vector2i(30, 65), &"rustweed"],
	[Vector2i(44, 67), &"rustweed"],
	[Vector2i(79, 115), &"rustweed"],
	[Vector2i(48, 108), &"rustweed"],
	[Vector2i(105, 87), &"rustweed"],
	[Vector2i(61, 124), &"rustweed"],
	[Vector2i(44, 93), &"rustweed"],
	[Vector2i(3, 82), &"kingsilver_vein"],
	[Vector2i(71, 77), &"tideiron_vein"],
	[Vector2i(6, 103), &"tideiron_vein"],
	[Vector2i(60, 109), &"tideiron_vein"],
	[Vector2i(102, 116), &"tideiron_vein"],
	[Vector2i(106, 61), &"kingsilver_vein"],
	[Vector2i(17, 131), &"tideiron_vein"],
	# The Long Trench: glowkelp, and nadir, which is as deep as metal goes.
	[Vector2i(144, 85), &"glowkelp"],
	[Vector2i(174, 73), &"glowkelp"],
	[Vector2i(142, 30), &"glowkelp"],
	[Vector2i(124, 18), &"glowkelp"],
	[Vector2i(121, 77), &"glowkelp"],
	[Vector2i(179, 85), &"glowkelp"],
	[Vector2i(175, 107), &"glowkelp"],
	[Vector2i(117, 62), &"glowkelp"],
	[Vector2i(157, 100), &"glowkelp"],
	[Vector2i(117, 92), &"nadir_vein"],
	[Vector2i(165, 47), &"tideiron_vein"],
	[Vector2i(192, 79), &"nadir_vein"],
	[Vector2i(156, 97), &"nadir_vein"],
	[Vector2i(150, 127), &"nadir_vein"],
	[Vector2i(120, 43), &"tideiron_vein"],
	[Vector2i(188, 51), &"nadir_vein"],
	[Vector2i(190, 119), &"nadir_vein"],
	[Vector2i(127, 120), &"tideiron_vein"],
]

const CAMPS: Array[Dictionary] = [
	# The Coral Steps (16–19).
	{"cell": Vector2i(-3, 37), "members": [&"chimneycrab", &"chimneycrab"], "level": 16},
	{"cell": Vector2i(15, 40), "members": [&"chimneycrab", &"chimneycrab"], "level": 16},
	{"cell": Vector2i(34, 42), "members": [&"chimneycrab"], "level": 16},
	{"cell": Vector2i(21, -20), "members": [&"chimneycrab"], "level": 16},
	{"cell": Vector2i(58, 15), "members": [&"chimneycrab", &"pufferling"], "level": 17},
	{"cell": Vector2i(59, 32), "members": [&"chimneycrab", &"pufferling"], "level": 17},
	{"cell": Vector2i(0, 51), "members": [&"pufferling", &"pufferling"], "level": 17},
	{"cell": Vector2i(21, -34), "members": [&"pufferling", &"pufferling"], "level": 17},
	{
		"cell": Vector2i(44, -34),
		"members": [&"chimneycrab", &"chimneycrab", &"pufferling"],
		"level": 17
	},
	{"cell": Vector2i(51, 55), "members": [&"reefsinger", &"chimneycrab"], "level": 18},
	{"cell": Vector2i(64, -34), "members": [&"reefsinger", &"chimneycrab"], "level": 18},
	{"cell": Vector2i(67, 55), "members": [&"reefsinger", &"pufferling"], "level": 18},
	{"cell": Vector2i(81, 28), "members": [&"reefsinger", &"pufferling"], "level": 18},
	{
		"cell": Vector2i(47, -51),
		"members": [&"pufferling", &"chimneycrab", &"pufferling"],
		"level": 18
	},
	{
		"cell": Vector2i(90, -3),
		"members": [&"pufferling", &"chimneycrab", &"pufferling"],
		"level": 18
	},
	{
		"cell": Vector2i(61, -53),
		"members": [&"reefsinger", &"chimneycrab", &"pufferling"],
		"level": 19
	},
	{
		"cell": Vector2i(95, 35),
		"members": [&"reefsinger", &"chimneycrab", &"pufferling"],
		"level": 19
	},
	{
		"cell": Vector2i(98, 18),
		"members": [&"reefsinger", &"pufferling", &"pufferling"],
		"level": 19
	},
	# The Pearlfields (19–22).
	{"cell": Vector2i(111, -43), "members": [&"oysterman", &"oysterman"], "level": 19},
	{"cell": Vector2i(107, -21), "members": [&"oysterman", &"oysterman"], "level": 19},
	{"cell": Vector2i(128, -50), "members": [&"oysterman", &"oysterman"], "level": 19},
	{"cell": Vector2i(136, -13), "members": [&"oysterman"], "level": 19},
	{"cell": Vector2i(143, -43), "members": [&"oysterman"], "level": 19},
	{"cell": Vector2i(94, -42), "members": [&"oysterman", &"seahorse"], "level": 20},
	{"cell": Vector2i(157, -31), "members": [&"oysterman", &"seahorse"], "level": 20},
	{"cell": Vector2i(108, 2), "members": [&"seahorse", &"seahorse"], "level": 20},
	{"cell": Vector2i(125, 7), "members": [&"seahorse", &"seahorse"], "level": 20},
	{"cell": Vector2i(137, -65), "members": [&"oysterman", &"oysterman", &"seahorse"], "level": 20},
	{"cell": Vector2i(85, -21), "members": [&"oysterman", &"oysterman", &"seahorse"], "level": 20},
	{"cell": Vector2i(163, 0), "members": [&"pearlkeeper", &"oysterman"], "level": 21},
	{"cell": Vector2i(166, -57), "members": [&"pearlkeeper", &"oysterman"], "level": 21},
	{"cell": Vector2i(87, -72), "members": [&"pearlkeeper", &"seahorse"], "level": 21},
	{"cell": Vector2i(180, -5), "members": [&"pearlkeeper", &"seahorse"], "level": 21},
	{"cell": Vector2i(72, -63), "members": [&"oysterman", &"seahorse", &"seahorse"], "level": 21},
	{"cell": Vector2i(187, -27), "members": [&"oysterman", &"seahorse", &"seahorse"], "level": 21},
	{
		"cell": Vector2i(166, 19),
		"members": [&"pearlkeeper", &"oysterman", &"seahorse"],
		"level": 22
	},
	{
		"cell": Vector2i(178, 10),
		"members": [&"pearlkeeper", &"oysterman", &"seahorse"],
		"level": 22
	},
	{
		"cell": Vector2i(194, -15),
		"members": [&"pearlkeeper", &"oysterman", &"oysterman"],
		"level": 22
	},
	{
		"cell": Vector2i(193, -51),
		"members": [&"pearlkeeper", &"oysterman", &"oysterman"],
		"level": 22
	},
	# Wreckwall (23–26).
	{"cell": Vector2i(58, 69), "members": [&"figurehead"], "level": 23},
	{"cell": Vector2i(26, 72), "members": [&"figurehead"], "level": 23},
	{"cell": Vector2i(14, 59), "members": [&"figurehead"], "level": 23},
	{"cell": Vector2i(12, 73), "members": [&"figurehead", &"cannoneer"], "level": 23},
	{"cell": Vector2i(77, 82), "members": [&"figurehead", &"cannoneer"], "level": 23},
	{"cell": Vector2i(18, 90), "members": [&"figurehead", &"figurehead"], "level": 23},
	{"cell": Vector2i(87, 54), "members": [&"figurehead", &"figurehead"], "level": 23},
	{"cell": Vector2i(57, 100), "members": [&"cannoneer", &"figurehead"], "level": 24},
	{"cell": Vector2i(93, 68), "members": [&"cannoneer", &"figurehead"], "level": 24},
	{"cell": Vector2i(40, 109), "members": [&"cannoneer", &"cannoneer"], "level": 24},
	{"cell": Vector2i(-5, 81), "members": [&"cannoneer", &"cannoneer"], "level": 24},
	{
		"cell": Vector2i(7, 108),
		"members": [&"figurehead", &"figurehead", &"cannoneer"],
		"level": 24
	},
	{
		"cell": Vector2i(51, 122),
		"members": [&"figurehead", &"figurehead", &"cannoneer"],
		"level": 24
	},
	{"cell": Vector2i(28, 121), "members": [&"logkeeper", &"figurehead"], "level": 25},
	{"cell": Vector2i(71, 121), "members": [&"logkeeper", &"figurehead"], "level": 25},
	{"cell": Vector2i(-11, 94), "members": [&"logkeeper", &"cannoneer"], "level": 25},
	{"cell": Vector2i(103, 97), "members": [&"logkeeper", &"cannoneer"], "level": 25},
	{
		"cell": Vector2i(93, 113),
		"members": [&"logkeeper", &"figurehead", &"cannoneer"],
		"level": 25
	},
	{
		"cell": Vector2i(-8, 119),
		"members": [&"logkeeper", &"figurehead", &"cannoneer"],
		"level": 25
	},
	{
		"cell": Vector2i(97, 129),
		"members": [&"logkeeper", &"figurehead", &"cannoneer"],
		"level": 26
	},
	{
		"cell": Vector2i(112, 129),
		"members": [&"logkeeper", &"figurehead", &"cannoneer"],
		"level": 26
	},
	# The Long Trench (26–29).
	{"cell": Vector2i(125, 54), "members": [&"gulpjaw"], "level": 26},
	{"cell": Vector2i(155, 28), "members": [&"gulpjaw"], "level": 26},
	{"cell": Vector2i(167, 54), "members": [&"gulpjaw", &"gulpjaw"], "level": 26},
	{"cell": Vector2i(126, 73), "members": [&"gulpjaw", &"gulpjaw"], "level": 26},
	{"cell": Vector2i(108, 36), "members": [&"lanternjelly", &"gulpjaw"], "level": 27},
	{"cell": Vector2i(154, 78), "members": [&"lanternjelly", &"gulpjaw"], "level": 27},
	{"cell": Vector2i(170, 70), "members": [&"lanternjelly", &"lanternjelly"], "level": 27},
	{"cell": Vector2i(173, 24), "members": [&"lanternjelly", &"lanternjelly"], "level": 27},
	{"cell": Vector2i(110, 19), "members": [&"deepwarden"], "level": 27},
	{"cell": Vector2i(186, 31), "members": [&"deepwarden"], "level": 27},
	{"cell": Vector2i(192, 62), "members": [&"deepwarden", &"lanternjelly"], "level": 28},
	{"cell": Vector2i(137, 105), "members": [&"deepwarden", &"lanternjelly"], "level": 28},
	{"cell": Vector2i(166, 88), "members": [&"depthspeaker", &"gulpjaw"], "level": 28},
	{"cell": Vector2i(200, 39), "members": [&"depthspeaker", &"gulpjaw"], "level": 28},
	{"cell": Vector2i(194, 18), "members": [&"depthspeaker", &"lanternjelly"], "level": 28},
	{"cell": Vector2i(160, 112), "members": [&"depthspeaker", &"lanternjelly"], "level": 28},
	{"cell": Vector2i(205, 75), "members": [&"deepwarden", &"depthspeaker"], "level": 29},
	{"cell": Vector2i(200, 98), "members": [&"deepwarden", &"depthspeaker"], "level": 29},
	{
		"cell": Vector2i(133, 124),
		"members": [&"depthspeaker", &"gulpjaw", &"lanternjelly"],
		"level": 29
	},
	{
		"cell": Vector2i(181, 121),
		"members": [&"depthspeaker", &"gulpjaw", &"lanternjelly"],
		"level": 29
	},
	{
		"cell": Vector2i(205, 110),
		"members": [&"deepwarden", &"depthspeaker", &"gulpjaw"],
		"level": 29
	},
	# Out at night only.
	{
		"cell": Vector2i(83, 0),
		"members": [&"reefsinger", &"reefsinger"],
		"level": 18,
		"night": true
	},
	{
		"cell": Vector2i(180, -40),
		"members": [&"pearlkeeper", &"pearlkeeper", &"seahorse"],
		"level": 21,
		"night": true
	},
	{
		"cell": Vector2i(95, 92),
		"members": [&"logkeeper", &"logkeeper", &"cannoneer"],
		"level": 25,
		"night": true
	},
	{
		"cell": Vector2i(192, 85),
		"members": [&"deepwarden", &"depthspeaker", &"depthspeaker"],
		"level": 28,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(71, 26),
		"route": [Vector2i(72, 16), Vector2i(71, 26), Vector2i(69, 36)],
		"members": [&"chimneycrab", &"pufferling"],
		"level": 17
	},
	{
		"cell": Vector2i(151, -37),
		"route": [Vector2i(144, -33), Vector2i(151, -37), Vector2i(158, -41)],
		"members": [&"oysterman", &"seahorse"],
		"level": 20
	},
	{
		"cell": Vector2i(104, 77),
		"route": [Vector2i(96, 82), Vector2i(104, 77), Vector2i(112, 73)],
		"members": [&"figurehead", &"logkeeper"],
		"level": 25
	},
	{
		"cell": Vector2i(124, 3),
		"route": [Vector2i(130, 8), Vector2i(124, 3), Vector2i(127, -9)],
		"members": [&"oysterman", &"pearlkeeper"],
		"level": 22
	},
	{
		"cell": Vector2i(139, 86),
		"route": [Vector2i(142, 78), Vector2i(139, 86), Vector2i(137, 94)],
		"members": [&"deepwarden", &"lanternjelly"],
		"level": 28
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"chimneycrab": "res://src/entities/enemies/chimneycrab.tscn",
	&"pufferling": "res://src/entities/enemies/pufferling.tscn",
	&"reefsinger": "res://src/entities/enemies/reefsinger.tscn",
	&"oysterman": "res://src/entities/enemies/oysterman.tscn",
	&"seahorse": "res://src/entities/enemies/seahorse.tscn",
	&"pearlkeeper": "res://src/entities/enemies/pearlkeeper.tscn",
	&"figurehead": "res://src/entities/enemies/figurehead.tscn",
	&"cannoneer": "res://src/entities/enemies/cannoneer.tscn",
	&"logkeeper": "res://src/entities/enemies/logkeeper.tscn",
	&"gulpjaw": "res://src/entities/enemies/gulpjaw.tscn",
	&"lanternjelly": "res://src/entities/enemies/lanternjelly.tscn",
	&"deepwarden": "res://src/entities/enemies/deepwarden.tscn",
	&"depthspeaker": "res://src/entities/enemies/depthspeaker.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(13, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromLiner": Vector2(74, 103),
	"FromDrain": Vector2(180, 99),
}
const NPCS: Array[Dictionary] = Folk.NPCS
const PLAYER_START: Vector2 = Vector2(216, 184)
