extends RefCounted
## The Skerrows' layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): the
## second land where a hero can start, four windy islands joined by long boardwalks,
## levels 1–12. Same constants as world_layout.gd, which explains them, and
## MORE_COASTS: the other islands (COAST is the first). Driftholm town is at
## (0, 0)–(33, 21) on the first island's west shore.
##
## Regions, one per island, against the clock from the south-west: Driftholm (1–4),
## turf, gorse and sheep; Kelpmoor (3–6), heather and dark pools; Bellcliff (6–9),
## white cliffs where the bells hang; Stormshoal (9–12), black rock and wrecks. The
## mouths of its two dungeons are landmarks until those are built.

const SEED: int = 41
const MAP_PATH: String = "res://src/world/overworld/skerrows_map.tscn"
const TOWN: GDScript = preload("res://tools/content/driftholm_painter.gd")
const SHOP: String = "res://data/shops/skerry_merchant.tres"
const FORGE: String = "res://data/crafting/skerry_forge.tres"
const CAULDRON: String = "res://data/crafting/skerry_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/skerry_workbench.tres"
const GROUND: String = "Turf"
const GROUND_ROW: int = 132
const PLATEAU: int = 135
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const HEATH_ROW: int = 133
const SHINGLE_ROW: int = 134
const SHINGLE_PLATEAU_ROW: int = 136
const BOG_ROW: int = 37
const WATER_ROW: int = 24

const WINDPINE: StringName = &"windpine"
const THORN: StringName = &"thorn"
const ROWAN: StringName = &"rowan"
const MENHIR: StringName = &"menhir"
const GORSE: StringName = &"gorse"
const HEATHER_BUSH: StringName = &"heather_bush"
const SEALSTONE: StringName = &"sealstone"
const WHALEBONE: StringName = &"whalebone"
const LOBSTER_POT: StringName = &"lobster_pot"
const KELP: StringName = &"kelp"
const DRIFTWOOD: StringName = &"driftwood"
const STONE: StringName = &"stone"
const LOG: StringName = &"log"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const DRIFT_STYLE: Dictionary = {
	"trees": [[WINDPINE, 2.0], [THORN, 3.0], [ROWAN, 2.0]],
	"tree_base": 0.012,
	"tree_grove": 0.2,
	"tree_edge": 0.16,
	"clutter": [[GORSE, 0.016], [STONE, 0.006], [DRIFTWOOD, 0.002]],
	"decor": [[&"thrift", 0.05], [&"tall_grass", 0.06], [&"flowers", 0.02]],
}
const KELP_STYLE: Dictionary = {
	"trees": [[THORN, 2.0], [ROWAN, 1.0], [&"dead", 1.0]],
	"tree_base": 0.008,
	"tree_grove": 0.12,
	"tree_edge": 0.12,
	"clutter": [[HEATHER_BUSH, 0.024], [STONE, 0.006], [KELP, 0.003]],
	"decor": [[&"heather", 0.12], [&"tall_grass", 0.03]],
	"water_decor": [[&"reeds", 0.05], [&"lilies", 0.05]],
	"grass_row": HEATH_ROW,
	"water_row": BOG_ROW,
	"pools": 0.34,
	"pool_grain": 0.85,
}
const BELL_STYLE: Dictionary = {
	"trees": [[THORN, 2.0], [MENHIR, 1.2], [WINDPINE, 1.0]],
	"tree_base": 0.008,
	"tree_grove": 0.08,
	"tree_edge": 0.12,
	"clutter": [[GORSE, 0.008], [SEALSTONE, 0.008], [HEATHER_BUSH, 0.006]],
	"decor": [[&"thrift", 0.08], [&"tall_grass", 0.04], [&"heather", 0.03]],
}
const STORM_STYLE: Dictionary = {
	"trees": [[MENHIR, 1.0], [&"dead", 2.0], [WINDPINE, 0.7]],
	"tree_base": 0.008,
	"tree_grove": 0.06,
	"tree_edge": 0.12,
	"clutter": [[SEALSTONE, 0.016], [KELP, 0.01], [DRIFTWOOD, 0.006], [WHALEBONE, 0.002]],
	"decor": [[&"shingle", 0.1], [&"seagrass", 0.06]],
	"grass_row": SHINGLE_ROW,
	"plateau_row": SHINGLE_PLATEAU_ROW,
	"water_row": WATER_ROW,
	"pools": 0.36,
	"pool_grain": 1.0,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"driftholm_town",
		"name": "Driftholm Harbor",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"driftholm",
		"name": "Driftholm",
		"hearts": [Vector3(36, 6, 46)],
		"label": Vector2i(52, -14),
		"levels": Vector2i(1, 4),
		"style": DRIFT_STYLE,
	},
	{
		"id": &"kelpmoor",
		"name": "Kelpmoor",
		"hearts": [Vector3(156, 22, 46), Vector3(186, -6, 34), Vector3(116, 4, 26)],
		"label": Vector2i(156, 40),
		"levels": Vector2i(3, 6),
		"tint": Color(0.92, 0.9, 0.98),
		"fog": 0.3,
		"style": KELP_STYLE,
	},
	{
		"id": &"bellcliff",
		"name": "Bellcliff",
		"hearts": [Vector3(184, -88, 46), Vector3(180, -66, 30)],
		"label": Vector2i(184, -102),
		"levels": Vector2i(6, 9),
		"tint": Color(0.97, 0.99, 1.0),
		"style": BELL_STYLE,
	},
	{
		"id": &"stormshoal",
		"name": "Stormshoal",
		"hearts": [Vector3(42, -94, 46), Vector3(20, -84, 34), Vector3(76, -84, 34)],
		"label": Vector2i(44, -102),
		"levels": Vector2i(9, 12),
		"tint": Color(0.78, 0.84, 0.95),
		"fog": 0.45,
		"style": STORM_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-40, -140, 288, 216)
const COAST: PackedVector2Array = [
	Vector2(-5, -4),
	Vector2(-14, -16),
	Vector2(-10, -30),
	Vector2(8, -42),
	Vector2(26, -36),
	Vector2(48, -41),
	Vector2(70, -32),
	Vector2(84, -14),
	Vector2(80, 2),
	Vector2(87, 20),
	Vector2(82, 42),
	Vector2(66, 56),
	Vector2(46, 52),
	Vector2(24, 60),
	Vector2(2, 56),
	Vector2(-12, 40),
	Vector2(-5, 24),
]
const MORE_COASTS: Array[PackedVector2Array] = [
	# Kelpmoor.
	[
		Vector2(103, 20),
		Vector2(101, -2),
		Vector2(113, -18),
		Vector2(134, -25),
		Vector2(158, -21),
		Vector2(180, -27),
		Vector2(200, -13),
		Vector2(208, 8),
		Vector2(199, 28),
		Vector2(206, 48),
		Vector2(186, 64),
		Vector2(160, 58),
		Vector2(138, 66),
		Vector2(115, 58),
		Vector2(107, 40),
	],
	# Bellcliff.
	[
		Vector2(142, -53),
		Vector2(133, -72),
		Vector2(139, -94),
		Vector2(131, -112),
		Vector2(148, -124),
		Vector2(172, -118),
		Vector2(194, -127),
		Vector2(218, -120),
		Vector2(232, -102),
		Vector2(225, -82),
		Vector2(233, -62),
		Vector2(214, -48),
		Vector2(190, -54),
		Vector2(164, -47),
	],
	# Stormshoal.
	[
		Vector2(-16, -76),
		Vector2(-23, -98),
		Vector2(-8, -117),
		Vector2(16, -124),
		Vector2(40, -119),
		Vector2(66, -127),
		Vector2(90, -118),
		Vector2(105, -104),
		Vector2(101, -86),
		Vector2(107, -72),
		Vector2(88, -62),
		Vector2(62, -68),
		Vector2(38, -60),
		Vector2(14, -66),
	],
]
const ISLANDS: Array[Array] = [
	# Halfway Rock, where the longest boardwalk rests.
	[Vector2(120, -92), Vector2(6, 5)],
	[Vector2(-28, 28), Vector2(5, 4)],
	[Vector2(-26, -50), Vector2(4, 3)],
	[Vector2(98, 66), Vector2(5, 3)],
	[Vector2(226, 30), Vector2(6, 5)],
	[Vector2(112, -46), Vector2(5, 4)],
	[Vector2(118, -124), Vector2(4, 3)],
]
const RANGES: Array[Dictionary] = [
	# Driftholm: low bluffs.
	{"points": [Vector2(18, -30), Vector2(26, -27), Vector2(34, -29)], "width": 7.0},
	{"points": [Vector2(54, 36), Vector2(62, 41), Vector2(69, 38)], "width": 7.0},
	{"points": [Vector2(60, -23), Vector2(68, -18)], "width": 7.0},
	# Kelpmoor.
	{"points": [Vector2(126, -13), Vector2(136, -16), Vector2(143, -13)], "width": 6.0},
	{"points": [Vector2(183, 46), Vector2(193, 42)], "width": 7.0},
	{"points": [Vector2(120, 47), Vector2(130, 50)], "width": 6.0},
	# Bellcliff: white steps, one behind the other.
	{"points": [Vector2(150, -106), Vector2(162, -110), Vector2(174, -106)], "width": 11.0},
	{"points": [Vector2(196, -114), Vector2(208, -110), Vector2(217, -102)], "width": 11.0},
	{"points": [Vector2(184, -66), Vector2(196, -64), Vector2(204, -68)], "width": 9.0},
	{"points": [Vector2(144, -66), Vector2(152, -64)], "width": 7.0},
	{"points": [Vector2(184, -96), Vector2(193, -98)], "width": 8.0},
	{"points": [Vector2(216, -72), Vector2(224, -76)], "width": 8.0},
	# Stormshoal: the black teeth.
	{"points": [Vector2(-10, -104), Vector2(-2, -110), Vector2(6, -110)], "width": 9.0},
	{"points": [Vector2(28, -110), Vector2(42, -110)], "width": 9.0},
	{"points": [Vector2(66, -117), Vector2(78, -112)], "width": 9.0},
	{"points": [Vector2(22, -74), Vector2(32, -73)], "width": 7.0},
	{"points": [Vector2(82, -74), Vector2(92, -77)], "width": 7.0},
	{"points": [Vector2(46, -88), Vector2(52, -87)], "width": 6.0},
]
const PATHS: Array[Dictionary] = [
	# The Boardwalk Road: the town -> Saltcroft -> the bridge to Kelpmoor.
	{
		"points":
		[Vector2(34, 10), Vector2(46, 8), Vector2(58, 5), Vector2(70, 9), Vector2(82, 13)],
		"width": 2.4,
	},
	# North to Gull Head and round to Saltcroft.
	{
		"points":
		[
			Vector2(16, -1),
			Vector2(14, -14),
			Vector2(24, -20),
			Vector2(42, -26),
			Vector2(54, -12),
			Vector2(58, 5),
		],
		"width": 1.8,
	},
	# South to the Long Bones and round.
	{
		"points":
		[
			Vector2(16, 22),
			Vector2(12, 36),
			Vector2(20, 46),
			Vector2(38, 44),
			Vector2(46, 28),
			Vector2(58, 5),
		],
		"width": 1.8,
	},
	# Kelpmoor: the landing -> Peatholm -> the Sunk Stones -> the Long Boards north.
	{
		"points": [Vector2(105, 13), Vector2(120, 16), Vector2(136, 26), Vector2(150, 24)],
		"width": 2.0,
	},
	{
		"points":
		[Vector2(150, 24), Vector2(168, 20), Vector2(182, 8), Vector2(174, -8), Vector2(160, -17)],
		"width": 1.8,
	},
	{
		"points":
		[
			Vector2(150, 24),
			Vector2(152, 40),
			Vector2(170, 50),
			Vector2(188, 34),
			Vector2(182, 8),
		],
		"width": 1.8,
	},
	{
		"points": [Vector2(136, 26), Vector2(128, 8), Vector2(140, -4), Vector2(160, -17)],
		"width": 1.6
	},
	# Bellcliff: the landing -> Bellwatch -> the Drowned Belfry.
	{
		"points": [Vector2(160, -51), Vector2(164, -64), Vector2(170, -78)],
		"width": 2.0,
	},
	{
		"points": [Vector2(170, -78), Vector2(188, -82), Vector2(204, -88), Vector2(212, -92)],
		"width": 2.0,
	},
	{"points": [Vector2(170, -78), Vector2(158, -88), Vector2(142, -92)], "width": 1.8},
	{
		"points": [Vector2(204, -88), Vector2(212, -76), Vector2(210, -58)],
		"width": 1.6,
	},
	{"points": [Vector2(188, -82), Vector2(180, -100), Vector2(186, -114)], "width": 1.6},
	# Stormshoal: the landing -> Lastlight -> the Gullet.
	{
		"points": [Vector2(100, -92), Vector2(86, -94), Vector2(68, -98), Vector2(48, -98)],
		"width": 1.8,
	},
	{"points": [Vector2(48, -98), Vector2(26, -98), Vector2(8, -92)], "width": 1.8},
	{
		"points":
		[
			Vector2(86, -94),
			Vector2(74, -82),
			Vector2(56, -76),
			Vector2(38, -82),
			Vector2(20, -86),
			Vector2(8, -92),
		],
		"width": 1.6,
	},
	# To the plot of land for sale.
	{"points": [Vector2(21, 32.4), Vector2(13, 33)], "width": 1.8, "straight": true},
]
## Quays, the town's boardwalk and the long bridges between the islands.
const PIERS: Array[Rect2i] = [
	Rect2i(-22, 9, 33, 3),
	Rect2i(23, 9, 11, 3),
	Rect2i(80, 12, 28, 3),
	Rect2i(159, -54, 3, 38),
	Rect2i(98, -93, 18, 3),
	Rect2i(124, -93, 18, 3),
]
const FERRIES: Array[Dictionary] = [
	{
		"name": "Ferry",
		"cell": Vector2i(-15, 9),
		"title": "The Patient Gull",
	},
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_gull"],
	# Driftholm.
	[Vector2i(5, 6), &"house_boat"],
	[Vector2i(11, 5), &"house_turf"],
	[Vector2i(21, 5), &"house_turf"],
	[Vector2i(29, 6), &"house_boat"],
	[Vector2i(4, 19), &"house_turf"],
	[Vector2i(11, 20), &"house_boat"],
	[Vector2i(22, 20), &"house_turf"],
	[Vector2i(29, 19), &"house_boat"],
	[Vector2i(12, 8), &"stall_fish"],
	[Vector2i(28, 14), &"net_rack"],
	[Vector2i(5, 14), &"net_rack"],
	# Saltcroft, the shepherds.
	[Vector2i(54, 0), &"house_turf"],
	[Vector2i(63, 1), &"house_turf"],
	# Gull Head's light.
	[Vector2i(46, -30), &"beacon"],
	# Peatholm.
	[Vector2i(144, 20), &"house_turf"],
	[Vector2i(153, 19), &"house_boat"],
	[Vector2i(142, 32), &"net_rack"],
	[Vector2i(158, 30), &"house_turf"],
	# Bellwatch, under its bells.
	[Vector2i(158, -77), &"house_turf"],
	[Vector2i(174, -84), &"bell_frame"],
	[Vector2i(178, -74), &"house_turf"],
	# The Drowned Belfry.
	[Vector2i(204, -93), &"bell_frame"],
	[Vector2i(221, -92), &"bell_frame"],
	# Lastlight.
	[Vector2i(84, -98), &"beacon"],
	[Vector2i(91, -98), &"house_boat"],
	# Wrecks.
	[Vector2i(66, -104), &"wreck"],
	[Vector2i(30, -90), &"wreck"],
	[Vector2i(66, -72), &"wreck"],
]
const PONDS: Array[Array] = [
	[Vector2(40, 16), Vector2(5, 3.5)],
	[Vector2(70, 26), Vector2(4, 3)],
	[Vector2(202, -106), Vector2(3, 2)],
	[Vector2(150, -78), Vector2(4, 3)],
]
const CREEKS: Array[Dictionary] = [
	{
		"points": [Vector2(4, -42), Vector2(2, -30), Vector2(-4, -20), Vector2(-16, -14)],
		"width": 2.6
	},
]
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(17, 23)
const FIELDS: Array[Dictionary] = [
	{"rect": Rect2i(61, 15, 10, 6), "gap": [Vector2i(65, 15), Vector2i(66, 15)]},
]
const OUTCROPS: Array[Array] = [
	[Vector2(-2, 38), Vector2(4, 3)],
	[Vector2(30, 36), Vector2(4, 3)],
	[Vector2(76, -6), Vector2(4, 3.5)],
	[Vector2(116, 32), Vector2(4, 3)],
	[Vector2(166, 4), Vector2(4, 3)],
	[Vector2(196, 18), Vector2(4, 3.5)],
	[Vector2(150, -92), Vector2(3.5, 3)],
	[Vector2(228, -98), Vector2(3, 4)],
	[Vector2(200, -78), Vector2(4, 3)],
	[Vector2(12, -80), Vector2(4, 3)],
	[Vector2(58, -88), Vector2(3.5, 3)],
	[Vector2(-14, -88), Vector2(4, 4)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(37, 7), Vector2i(19, -4), Vector2i(11, 30), Vector2i(109, 10), Vector2i(163, -54)
]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "BelfryEntrance",
		"cell": Vector2i(212, -94),
		"scene": "res://src/world/dungeons/belfry.tscn",
		"spawn": "FromHub",
		"outside": "FromBelfry",
		"title": "The Drowned Belfry",
		"cave": &"cave_belfry",
	},
	{
		"name": "GulletEntrance",
		"cell": Vector2i(8, -94),
		"scene": "res://src/world/dungeons/gullet.tscn",
		"spawn": "FromHub",
		"outside": "FromGullet",
		"title": "The Gullet",
		"cave": &"cave_gullet",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"driftholm", "cell": Vector2i(19, 13), "title": "Driftholm Waystone", "known": true},
	{"id": &"saltcroft", "cell": Vector2i(61, 8), "title": "Saltcroft Waystone"},
	{"id": &"gull_head", "cell": Vector2i(38, -22), "title": "Gull Head Waystone"},
	{"id": &"peatholm", "cell": Vector2i(154, 27), "title": "Peatholm Waystone"},
	{"id": &"sunk_stones", "cell": Vector2i(178, 12), "title": "Sunk Stones Waystone"},
	{"id": &"bellwatch", "cell": Vector2i(174, -75), "title": "Bellwatch Waystone"},
	{"id": &"drowned_belfry", "cell": Vector2i(206, -84), "title": "Belfry Waystone"},
	{"id": &"lastlight", "cell": Vector2i(88, -90), "title": "Lastlight Waystone"},
	{"id": &"the_gullet", "cell": Vector2i(13, -88), "title": "Gullet Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"driftholm_quay", "cell": Vector2i(2, 10), "title": "Driftholm Harbor"},
	{"id": &"saltcroft", "cell": Vector2i(58, 5), "title": "Saltcroft"},
	{"id": &"gull_head", "cell": Vector2i(43, -26), "title": "Gull Head"},
	{"id": &"long_bones", "cell": Vector2i(20, 46), "title": "The Long Bones"},
	{"id": &"peatholm", "cell": Vector2i(150, 24), "title": "Peatholm"},
	{"id": &"sunk_stones", "cell": Vector2i(182, 8), "title": "The Sunk Stones"},
	{"id": &"bellwatch", "cell": Vector2i(170, -78), "title": "Bellwatch"},
	{"id": &"drowned_belfry", "cell": Vector2i(212, -92), "title": "The Drowned Belfry"},
	{"id": &"halfway_rock", "cell": Vector2i(120, -92), "title": "Halfway Rock"},
	{"id": &"lastlight", "cell": Vector2i(86, -94), "title": "Lastlight"},
	{"id": &"the_gullet", "cell": Vector2i(8, -92), "title": "The Gullet"},
]
const PROPS: Array[Array] = [
	# Driftholm: rowans by the square, pots on the quay.
	[Vector2i(2, 15), ROWAN],
	[Vector2i(26, 16), ROWAN],
	[Vector2i(32, 13), THORN],
	[Vector2i(9, 14), LOBSTER_POT],
	[Vector2i(2, 7), LOBSTER_POT],
	[Vector2i(31, 15), LOBSTER_POT],
	[Vector2i(13, 13), CAMPFIRE],
	[Vector2i(11, 14), LOG],
	# Saltcroft.
	[Vector2i(66, 4), CAMPFIRE],
	[Vector2i(64, 4), LOG],
	# The Long Bones: a whale nobody remembers.
	[Vector2i(16, 50), WHALEBONE],
	[Vector2i(21, 51), WHALEBONE],
	[Vector2i(26, 50), WHALEBONE],
	[Vector2i(23, 41), WHALEBONE],
	# Peatholm.
	[Vector2i(147, 28), CAMPFIRE],
	[Vector2i(145, 28), LOG],
	# The Sunk Stones, in a ring.
	[Vector2i(178, 3), MENHIR],
	[Vector2i(183, 2), MENHIR],
	[Vector2i(188, 5), MENHIR],
	[Vector2i(189, 11), MENHIR],
	[Vector2i(189, 16), MENHIR],
	# Bellwatch.
	[Vector2i(164, -75), CAMPFIRE],
	[Vector2i(162, -75), LOG],
	# The Drowned Belfry.
	[Vector2i(199, -94), MENHIR],
	[Vector2i(224, -90), MENHIR],
	[Vector2i(217, -88), MENHIR],
	# Lastlight.
	[Vector2i(80, -91), CAMPFIRE],
	[Vector2i(78, -91), LOG],
	[Vector2i(94, -95), LOBSTER_POT],
	# The Gullet: ribs around a hole in the shore.
	[Vector2i(1, -93), WHALEBONE],
	[Vector2i(15, -93), WHALEBONE],
	[Vector2i(17, -91), WHALEBONE],
	[Vector2i(3, -88), WHALEBONE],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.72, 0.4)
const LIGHTS: Array[Array] = [
	[Vector2i(13, 13), 80, FIRE],
	[Vector2i(12, 7), 60, WINDOW],
	[Vector2i(5, 7), 56, WINDOW],
	[Vector2i(29, 7), 56, WINDOW],
	[Vector2i(22, 21), 56, WINDOW],
	[Vector2i(4, 20), 56, WINDOW],
	[Vector2i(-2, 8), 64, WINDOW],
	[Vector2i(-20, 8), 64, WINDOW],
	[Vector2i(66, 4), 80, FIRE],
	[Vector2i(46, -33), 110, FIRE],
	[Vector2i(147, 28), 80, FIRE],
	[Vector2i(164, -75), 80, FIRE],
	[Vector2i(209, -92), 64, Color(0.55, 0.85, 1.0)],
	[Vector2i(80, -91), 80, FIRE],
	[Vector2i(84, -101), 120, FIRE],
	[Vector2i(5, -92), 64, Color(0.45, 0.95, 0.8)],
]
const RESTS: Array[Vector2i] = [
	Vector2i(13, 13), Vector2i(66, 4), Vector2i(147, 28), Vector2i(164, -75), Vector2i(80, -91)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_dace", "fresh", 1, Rect2i(32, 10, 18, 14)],
	[&"fish_dace", "fresh", 2, Rect2i(-20, -46, 30, 38)],
	[&"fish_dace", "fresh", 1, Rect2i(62, 20, 18, 14)],
	[&"fish_herring", "sea", 3, Rect2i(-20, 6, 60, 60)],
	[&"fish_herring", "sea", 2, Rect2i(74, -20, 40, 80)],
	[&"fish_trout", "bog", 2, Rect2i(108, -20, 44, 76)],
	[&"fish_trout", "bog", 2, Rect2i(152, -30, 54, 90)],
	[&"fish_herring", "sea", 2, Rect2i(130, -124, 104, 66)],
	[&"fish_cod", "sea", 3, Rect2i(-20, -130, 60, 80)],
	[&"fish_cod", "sea", 2, Rect2i(40, -130, 60, 80)],
]
const GATHER: Array[Array] = [
	# Driftholm: sea thrift, iron in the bluffs.
	[Vector2i(38, 4), &"seathrift"],
	[Vector2i(24, -8), &"seathrift"],
	[Vector2i(6, -10), &"seathrift"],
	[Vector2i(34, 32), &"seathrift"],
	[Vector2i(8, 44), &"seathrift"],
	[Vector2i(44, 22), &"seathrift"],
	[Vector2i(52, -20), &"seathrift"],
	[Vector2i(72, 16), &"seathrift"],
	[Vector2i(50, 46), &"seathrift"],
	[Vector2i(26, -22), &"iron_vein"],
	[Vector2i(60, 47), &"iron_vein"],
	[Vector2i(4, 42), &"iron_vein"],
	[Vector2i(71, -5), &"iron_vein"],
	[Vector2i(62, -13), &"iron_vein"],
	[Vector2i(35, 38), &"iron_vein"],
	# Kelpmoor: moor cotton by the pools, coal under the peat.
	[Vector2i(114, 10), &"moorcotton"],
	[Vector2i(130, 34), &"moorcotton"],
	[Vector2i(122, -4), &"moorcotton"],
	[Vector2i(150, 4), &"moorcotton"],
	[Vector2i(170, 32), &"moorcotton"],
	[Vector2i(192, 28), &"moorcotton"],
	[Vector2i(148, 48), &"moorcotton"],
	[Vector2i(188, -12), &"moorcotton"],
	[Vector2i(121, 34), &"coal_vein"],
	[Vector2i(135, -9), &"coal_vein"],
	[Vector2i(171, 6), &"coal_vein"],
	[Vector2i(188, 51), &"coal_vein"],
	[Vector2i(125, 54), &"coal_vein"],
	[Vector2i(193, 24), &"iron_vein"],
	# Bellcliff: bell heather on the steps.
	[Vector2i(152, -58), &"bellheather"],
	[Vector2i(180, -88), &"bellheather"],
	[Vector2i(194, -88), &"bellheather"],
	[Vector2i(160, -98), &"bellheather"],
	[Vector2i(220, -86), &"bellheather"],
	[Vector2i(202, -58), &"bellheather"],
	[Vector2i(144, -80), &"bellheather"],
	[Vector2i(162, -101), &"coal_vein"],
	[Vector2i(206, -101), &"coal_vein"],
	[Vector2i(188, -90), &"iron_vein"],
	[Vector2i(152, -87), &"coal_vein"],
	[Vector2i(194, -57), &"iron_vein"],
	[Vector2i(205, -76), &"coal_vein"],
	# Stormshoal: stormkelp on the wet stones, black glass in the teeth.
	[Vector2i(94, -86), &"stormkelp"],
	[Vector2i(76, -100), &"stormkelp"],
	[Vector2i(44, -104), &"stormkelp"],
	[Vector2i(18, -102), &"stormkelp"],
	[Vector2i(-6, -92), &"stormkelp"],
	[Vector2i(48, -78), &"stormkelp"],
	[Vector2i(24, -82), &"stormkelp"],
	[Vector2i(36, -103), &"obsidian_vein"],
	[Vector2i(73, -107), &"obsidian_vein"],
	[Vector2i(2, -102), &"obsidian_vein"],
	[Vector2i(27, -67), &"obsidian_vein"],
	[Vector2i(88, -70), &"obsidian_vein"],
	[Vector2i(-9, -86), &"obsidian_vein"],
]

const CAMPS: Array[Dictionary] = [
	# Driftholm (1–4).
	{"cell": Vector2i(44, 0), "members": [&"wrackling"], "level": 1},
	{"cell": Vector2i(26, -12), "members": [&"wrackling", &"wrackling"], "level": 1},
	{"cell": Vector2i(26, 38), "members": [&"wrackling", &"wrackling"], "level": 1},
	{"cell": Vector2i(6, 32), "members": [&"wrackling", &"gull"], "level": 1},
	{"cell": Vector2i(2, -20), "members": [&"gull", &"gull"], "level": 2},
	{"cell": Vector2i(50, 24), "members": [&"gull", &"wrackling"], "level": 2},
	{"cell": Vector2i(10, 52), "members": [&"gull", &"gull"], "level": 2},
	{"cell": Vector2i(34, -34), "members": [&"gull", &"gull"], "level": 2},
	{"cell": Vector2i(32, 50), "members": [&"wrackling", &"wrackling", &"gull"], "level": 2},
	{"cell": Vector2i(70, -4), "members": [&"burrhorn"], "level": 3},
	{"cell": Vector2i(76, 24), "members": [&"burrhorn", &"burrhorn"], "level": 3},
	{"cell": Vector2i(64, 28), "members": [&"burrhorn", &"gull"], "level": 3},
	{"cell": Vector2i(56, -32), "members": [&"gull", &"gull", &"gull"], "level": 3},
	{"cell": Vector2i(70, 48), "members": [&"netter", &"burrhorn"], "level": 4},
	# Kelpmoor (3–6).
	{"cell": Vector2i(114, 0), "members": [&"burrhorn", &"wrackling"], "level": 3},
	{"cell": Vector2i(116, 24), "members": [&"burrhorn", &"burrhorn"], "level": 4},
	{"cell": Vector2i(136, 6), "members": [&"netter", &"wrackling"], "level": 4},
	{"cell": Vector2i(134, 40), "members": [&"netter", &"netter"], "level": 4},
	{"cell": Vector2i(152, -6), "members": [&"kelpwife", &"wrackling"], "level": 4},
	{"cell": Vector2i(160, 12), "members": [&"burrhorn", &"kelpwife"], "level": 5},
	{"cell": Vector2i(142, 54), "members": [&"kelpwife", &"netter"], "level": 5},
	{"cell": Vector2i(166, 40), "members": [&"netter", &"netter", &"kelpwife"], "level": 5},
	{"cell": Vector2i(176, 56), "members": [&"kelpwife", &"kelpwife"], "level": 6},
	{"cell": Vector2i(198, 48), "members": [&"netter", &"netter", &"netter"], "level": 6},
	{"cell": Vector2i(198, 4), "members": [&"kelpwife", &"burrhorn", &"burrhorn"], "level": 6},
	{"cell": Vector2i(184, -16), "members": [&"netter", &"kelpwife"], "level": 6},
	# Bellcliff (6–9).
	{"cell": Vector2i(174, -58), "members": [&"cliffjack"], "level": 6},
	{"cell": Vector2i(146, -56), "members": [&"gull", &"gull", &"cliffjack"], "level": 6},
	{"cell": Vector2i(150, -72), "members": [&"cliffjack", &"cliffjack"], "level": 7},
	{"cell": Vector2i(184, -76), "members": [&"cliffjack", &"cliffjack"], "level": 7},
	{"cell": Vector2i(214, -64), "members": [&"tollshade", &"cliffjack"], "level": 7},
	{"cell": Vector2i(144, -102), "members": [&"cliffjack", &"tollshade"], "level": 8},
	{"cell": Vector2i(168, -96), "members": [&"tollshade", &"tollshade"], "level": 8},
	{"cell": Vector2i(222, -84), "members": [&"tollshade", &"cliffjack"], "level": 8},
	{
		"cell": Vector2i(186, -118),
		"members": [&"cliffjack", &"cliffjack", &"cliffjack"],
		"level": 8
	},
	{"cell": Vector2i(202, -100), "members": [&"tollshade", &"tollshade"], "level": 9},
	{
		"cell": Vector2i(224, -110),
		"members": [&"tollshade", &"cliffjack", &"cliffjack"],
		"level": 9
	},
	# Stormshoal (9–12).
	{"cell": Vector2i(98, -78), "members": [&"galehound"], "level": 9},
	{"cell": Vector2i(98, -106), "members": [&"cliffjack", &"cliffjack"], "level": 9},
	{"cell": Vector2i(74, -88), "members": [&"galehound", &"galehound"], "level": 10},
	{"cell": Vector2i(58, -106), "members": [&"galehound", &"cliffjack"], "level": 10},
	{"cell": Vector2i(76, -68), "members": [&"tollshade", &"galehound"], "level": 10},
	{"cell": Vector2i(52, -118), "members": [&"squall", &"galehound"], "level": 11},
	{"cell": Vector2i(40, -92), "members": [&"galehound", &"galehound", &"galehound"], "level": 11},
	{"cell": Vector2i(44, -68), "members": [&"cairn"], "level": 11},
	{"cell": Vector2i(18, -116), "members": [&"squall", &"squall"], "level": 11},
	{"cell": Vector2i(16, -72), "members": [&"squall", &"cairn"], "level": 12},
	{"cell": Vector2i(-8, -78), "members": [&"cairn", &"galehound"], "level": 12},
	{"cell": Vector2i(-4, -96), "members": [&"squall", &"galehound", &"galehound"], "level": 12},
	# Out at night only.
	{"cell": Vector2i(40, -14), "members": [&"gull", &"gull"], "level": 2, "night": true},
	{"cell": Vector2i(126, 16), "members": [&"kelpwife", &"kelpwife"], "level": 5, "night": true},
	{
		"cell": Vector2i(192, -76),
		"members": [&"tollshade", &"tollshade"],
		"level": 8,
		"night": true
	},
	{"cell": Vector2i(62, -80), "members": [&"tollshade", &"squall"], "level": 11, "night": true},
	# Patrols on the roads.
	{
		"cell": Vector2i(74, 11),
		"route": [Vector2i(74, 11), Vector2i(66, 8)],
		"members": [&"burrhorn", &"gull"],
		"level": 3
	},
	{
		"cell": Vector2i(168, 20),
		"route": [Vector2i(168, 20), Vector2i(178, 15)],
		"members": [&"netter", &"netter"],
		"level": 5
	},
	{
		"cell": Vector2i(190, -83),
		"route": [Vector2i(182, -81), Vector2i(190, -83), Vector2i(200, -87)],
		"members": [&"cliffjack", &"cliffjack"],
		"level": 8
	},
	{
		"cell": Vector2i(56, -98),
		"route": [Vector2i(64, -98), Vector2i(48, -98), Vector2i(32, -98)],
		"members": [&"galehound", &"squall"],
		"level": 11
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"wrackling": "res://src/entities/enemies/wrackling.tscn",
	&"gull": "res://src/entities/enemies/gull.tscn",
	&"burrhorn": "res://src/entities/enemies/burrhorn.tscn",
	&"netter": "res://src/entities/enemies/netter.tscn",
	&"kelpwife": "res://src/entities/enemies/kelpwife.tscn",
	&"cliffjack": "res://src/entities/enemies/cliffjack.tscn",
	&"tollshade": "res://src/entities/enemies/tollshade.tscn",
	&"galehound": "res://src/entities/enemies/galehound.tscn",
	&"squall": "res://src/entities/enemies/squall.tscn",
	&"cairn": "res://src/entities/enemies/cairn.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(16, 11),
	"Revive": Vector2(19, 14),
	"Harbor": Vector2(-13, 10),
	"FromBelfry": Vector2(212, -92),
	"FromGullet": Vector2(8, -92),
}
const PLAYER_START: Vector2 = Vector2(264, 184)
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(232, 136),
		"display": "Marit Netmender",
		"row": 47,
		"prompt": "Trade"
	},
	{
		"name": "Reeve",
		"pos": Vector2(296, 200),
		"display": "Reeve Osk",
		"row": 48,
		"flip": true,
		"lines":
		[
			"Four islands, one rope of boards between them. Mind the third plank.",
			"East is Saltcroft, then the bridge to Kelpmoor. Don't cross it before you're ready.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 136),
		"display": "Dagny Ironwake",
		"row": 49,
		"flip": true,
		"lines":
		[
			"Salt eats iron. So I make it thick, and I make it twice.",
			"Bring me ore from the bluffs. Coal comes from under the peat, over the bridge.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(408, 136),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(328, 136),
		"display": "Inga Shears",
		"row": 46,
		"lines":
		[
			"Burrhorn fleece first, then ask me about the hounds. You'll know which hounds.",
			"Everything on my bench was running yesterday. Pull up a stool.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(344, 136),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(120, 216),
		"display": "Old Sunniva",
		"row": 50,
		"lines":
		[
			"Thrift on the turf, cotton on the moor, bell heather on the white steps.",
			"And stormkelp, if you're fool enough to go where it grows.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(136, 216),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "StashChest",
		"pos": Vector2(344, 200),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	# Saltcroft, the shepherds of Driftholm.
	{
		"name": "Shepherd",
		"pos": Vector2(952, 56),
		"display": "Shepherd Ylva",
		"row": 51,
		"lines":
		[
			"Forty-one sheep. I count them every night, and I never get to the end.",
			"If a burrhorn lowers its head at you, be somewhere else.",
		],
	},
	# Peatholm, in Kelpmoor.
	{
		"name": "Peatcutter",
		"pos": Vector2(2408, 344),
		"display": "Peatwarden Torvi",
		"row": 52,
		"flip": true,
		"lines":
		[
			"The moor keeps what it's given. Boots, mostly.",
			"The standing stones east of here were taller when I was small.",
		],
	},
	# Bellwatch, on the white cliffs.
	{
		"name": "Bellkeeper",
		"pos": Vector2(2760, -1240),
		"display": "Bellkeeper Hallbera",
		"row": 53,
		"flip": true,
		"lines":
		[
			"One bell for fog, two for ships. Nobody taught me what three is for.",
			"The belfry in the east went into the sea. It still rings.",
		],
	},
	# Lastlight, on Stormshoal.
	{
		"name": "Beaconkeeper",
		"pos": Vector2(1368, -1480),
		"display": "Beaconkeeper Ragn",
		"row": 54,
		"lines":
		[
			"I keep the fire. The fire keeps me. That's the whole job.",
			"West of here the shore opens like a throat. We call it the Gullet.",
		],
	},
]
