extends RefCounted
## Giantsfall's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): levels 28-40.
## A giant fell out of the sky so long ago that turf has grown over it, and people live on
## it now: in the curl of its fingers, under its ribs, on the moor of its belly, under its
## brow. Nobody agrees whether it is dead. Its heart still beats, somewhere under the pit
## in the east, about once a day. Same constants as world_layout.gd, which explains them.
## Knucklebay is at (0, 0)-(33, 21) on the western shore.
##
## Regions: Ribgate (28-31), around the town and north of it, where the ribs stand out of
## the turf in rows; Marrowmoor (31-34) in the south, a pink peat moor over the long bones
## where pilgrims sleep to dream the giant's dreams; the Skullcap (34-37) in the east, high
## white ground, the brow and the eye; Heartpit (37-40) in the far southeast, the red ground
## over the heart. Roads run from Knucklebay north to Rib Hollow, south to Mirestead, and on
## east to Browhold and Pulsewatch. Camps and gathering spots were placed by
## .tmp/gf1/gen_layout.py, by rule; move them here by hand if they need it.

const SEED: int = 127
const MAP_PATH: String = "res://src/world/overworld/giantsfall_map.tscn"
const Folk = preload("res://tools/content/giant_folk.gd")
const TOWN: GDScript = preload("res://tools/content/knucklebay_painter.gd")
const SHOP: String = "res://data/shops/giant_merchant.tres"
const FORGE: String = "res://data/crafting/giant_forge.tres"
const CAULDRON: String = "res://data/crafting/giant_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/giant_workbench.tres"
const GROUND: String = "Fellgrass"
const GROUND_ROW: int = 504
const PLATEAU: int = 508
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const MARROW_ROW: int = 505
const BONEDUST_ROW: int = 506
const VEINRED_ROW: int = 507
const MARROW_PLATEAU_ROW: int = 510
const BONEDUST_PLATEAU_ROW: int = 511
const VEINRED_PLATEAU_ROW: int = 184
## Map cells per pixel of its picture on the sea chart (world_minimap.gd; 4 elsewhere).
const CHART_CELL: int = 8

const RIBTREE: StringName = &"ribtree"
const BONEBIRCH: StringName = &"bonebirch"
const DREAMWILLOW: StringName = &"dreamwillow"
const PEATSTACK: StringName = &"peatstack"
const TOOTHSTONE: StringName = &"toothstone"
const FROSTPINE: StringName = &"frostpine"
const VEINTREE: StringName = &"veintree"
const BONEPILE: StringName = &"bonepile"
const VERTEBRA: StringName = &"vertebra"
const HEARTSTONE: StringName = &"heartstone"
const RIBSTONE: StringName = &"ribstone"
const VEINSTONE: StringName = &"veinstone"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const RIB_STYLE: Dictionary = {
	"trees": [[BONEBIRCH, 3.0], [RIBTREE, 1.6]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[RIBSTONE, 0.01], [BONEPILE, 0.005], [VERTEBRA, 0.003], [LOG, 0.004]],
	"decor": [[&"tallfell", 0.06], [&"bonechips", 0.02]],
}
const MOOR_STYLE: Dictionary = {
	"trees": [[DREAMWILLOW, 3.0], [BONEBIRCH, 1.0]],
	"tree_base": 0.025,
	"tree_grove": 0.32,
	"tree_edge": 0.28,
	"clutter": [[PEATSTACK, 0.008], [BONEPILE, 0.004], [STUMP, 0.004]],
	"decor": [[&"dreamflower", 0.05], [&"moortuft", 0.05]],
	"water_decor": [[&"dreamfloat", 0.04]],
	"grass_row": MARROW_ROW,
	"plateau_row": MARROW_PLATEAU_ROW,
}
const SKULL_STYLE: Dictionary = {
	"trees": [[FROSTPINE, 3.0], [TOOTHSTONE, 1.4]],
	"tree_base": 0.025,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[RIBSTONE, 0.012], [VERTEBRA, 0.006], [TOOTHSTONE, 0.002]],
	"decor": [[&"bonechips", 0.05], [&"frostmoss", 0.04]],
	"grass_row": BONEDUST_ROW,
	"plateau_row": BONEDUST_PLATEAU_ROW,
}
const HEART_STYLE: Dictionary = {
	"trees": [[VEINTREE, 3.0]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[VEINSTONE, 0.01], [HEARTSTONE, 0.006]],
	"decor": [[&"veinroot", 0.05], [&"pulsebud", 0.03]],
	"water_decor": [[&"dreamfloat", 0.02]],
	"grass_row": VEINRED_ROW,
	"plateau_row": VEINRED_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"knucklebay",
		"name": "Knucklebay",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"ribgate",
		"name": "Ribgate",
		"hearts": [Vector3(22, -24, 36), Vector3(64, -22, 32), Vector3(6, 52, 22)],
		"label": Vector2i(26, -44),
		"levels": Vector2i(28, 31),
		"tint": Color(0.98, 0.96, 0.88),
		"fog": 0.05,
		"style": RIB_STYLE,
	},
	{
		"id": &"marrowmoor",
		"name": "Marrowmoor",
		"hearts": [Vector3(40, 70, 36), Vector3(84, 84, 34), Vector3(14, 92, 22)],
		"label": Vector2i(62, 100),
		"levels": Vector2i(31, 34),
		"tint": Color(0.94, 0.84, 0.88),
		"fog": 0.32,
		"style": MOOR_STYLE,
	},
	{
		"id": &"skullcap",
		"name": "The Skullcap",
		"hearts": [Vector3(108, -2, 36), Vector3(148, -28, 32), Vector3(120, 36, 24)],
		"label": Vector2i(150, -44),
		"levels": Vector2i(34, 37),
		"tint": Color(0.92, 0.95, 1.0),
		"fog": 0.08,
		"style": SKULL_STYLE,
	},
	{
		"id": &"heartpit",
		"name": "Heartpit",
		"hearts":
		[Vector3(166, 62, 36), Vector3(192, 30, 32), Vector3(142, 88, 22), Vector3(194, -8, 20)],
		"label": Vector2i(176, 84),
		"levels": Vector2i(37, 40),
		"tint": Color(1.0, 0.8, 0.8),
		"fog": 0.24,
		"style": HEART_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-60, -90, 300, 220)
const COAST: PackedVector2Array = [
	Vector2(2, 34),
	Vector2(-12, 44),
	Vector2(-6, 60),
	Vector2(-14, 74),
	Vector2(-8, 90),
	Vector2(4, 104),
	Vector2(22, 116),
	Vector2(44, 110),
	Vector2(66, 116),
	Vector2(88, 106),
	Vector2(110, 112),
	Vector2(132, 102),
	Vector2(156, 108),
	Vector2(172, 94),
	Vector2(192, 98),
	Vector2(208, 80),
	Vector2(220, 62),
	Vector2(214, 40),
	Vector2(222, 22),
	Vector2(212, 4),
	Vector2(218, -14),
	Vector2(208, -36),
	Vector2(192, -50),
	Vector2(170, -60),
	Vector2(148, -56),
	Vector2(126, -62),
	Vector2(104, -54),
	Vector2(84, -62),
	Vector2(60, -56),
	Vector2(36, -62),
	Vector2(18, -52),
	Vector2(-2, -56),
	Vector2(-16, -42),
	Vector2(-8, -30),
	Vector2(-14, -12),
	Vector2(-6, 0),
	Vector2(-6, 28),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Knuckles and toes of the giant, off the shore.
	[Vector2(-34, 46), Vector2(5, 3)],
	[Vector2(-40, -24), Vector2(5, 3)],
	[Vector2(80, -72), Vector2(6, 3)],
	[Vector2(230, 14), Vector2(4, 3)],
	[Vector2(60, 126), Vector2(6, 3)],
]
const RANGES: Array[Dictionary] = [
	{"points": [Vector2(18, -32), Vector2(24, -38), Vector2(26, -46)], "width": 5.0},
	{"points": [Vector2(32, -34), Vector2(38, -40), Vector2(40, -48)], "width": 5.0},
	{"points": [Vector2(46, -34), Vector2(52, -40), Vector2(54, -48)], "width": 5.0},
	{"points": [Vector2(78, -34), Vector2(84, -40), Vector2(86, -48)], "width": 5.0},
	{"points": [Vector2(-4, -30), Vector2(2, -34)], "width": 6.0},
	{"points": [Vector2(8, 60), Vector2(14, 64)], "width": 6.0},
	{"points": [Vector2(28, 52), Vector2(34, 56)], "width": 6.0},
	{"points": [Vector2(62, 74), Vector2(70, 78)], "width": 7.0},
	{"points": [Vector2(94, 68), Vector2(100, 72)], "width": 7.0},
	{"points": [Vector2(36, 96), Vector2(44, 100)], "width": 7.0},
	{"points": [Vector2(102, 92), Vector2(108, 94)], "width": 7.0},
	{"points": [Vector2(10, 76), Vector2(16, 80)], "width": 6.0},
	{"points": [Vector2(92, -20), Vector2(100, -24)], "width": 8.0},
	{"points": [Vector2(126, -10), Vector2(134, -6)], "width": 8.0},
	{"points": [Vector2(160, -38), Vector2(168, -42)], "width": 7.0},
	{"points": [Vector2(132, 16), Vector2(140, 20)], "width": 7.0},
	{"points": [Vector2(104, 46), Vector2(112, 50)], "width": 7.0},
	{"points": [Vector2(118, -40), Vector2(126, -44)], "width": 7.0},
	{"points": [Vector2(146, 72), Vector2(154, 76)], "width": 8.0},
	{"points": [Vector2(178, 48), Vector2(186, 52)], "width": 8.0},
	{"points": [Vector2(196, 10), Vector2(202, 6)], "width": 7.0},
	{"points": [Vector2(172, 88), Vector2(180, 86)], "width": 7.0},
	{"points": [Vector2(198, 62), Vector2(204, 68)], "width": 7.0},
	{"points": [Vector2(130, 80), Vector2(136, 76)], "width": 6.0},
]
const PATHS: Array[Dictionary] = [
	{
		"points":
		[Vector2(33, 11), Vector2(46, 8), Vector2(56, -2), Vector2(62, -12), Vector2(64, -20)],
		# The Knuckle Road: Knucklebay -> Rib Hollow.
		"width": 2.0
	},
	# From the plot for sale to the road.
	{"points": [Vector2(42.5, 6), Vector2(42.5, 9.5)], "width": 1.4, "straight": true},
	{
		"points":
		[Vector2(17, 23), Vector2(19, 34), Vector2(28, 44), Vector2(40, 52), Vector2(50, 60)],
		# Out of town, onto Marrowmoor.
		"width": 1.8
	},
	# Mirestead -> the Marrow Well.
	{"points": [Vector2(50, 60), Vector2(42, 72), Vector2(32, 80), Vector2(26, 82)], "width": 1.5},
	# Round the well to its door, on the south side.
	{
		"points": [Vector2(26, 82), Vector2(28, 83), Vector2(28, 88), Vector2(24, 88)],
		"width": 1.4,
		"straight": true
	},
	# Rib Hollow -> under the ribs to the Great Rib.
	{
		"points": [Vector2(64, -20), Vector2(52, -26), Vector2(40, -28), Vector2(34, -30)],
		"width": 1.6
	},
	{
		"points":
		[Vector2(64, -20), Vector2(76, -14), Vector2(90, -6), Vector2(102, 2), Vector2(110, 6)],
		# Rib Hollow -> up onto the Skullcap.
		"width": 1.9
	},
	{
		"points":
		[
			# Mirestead -> across the moor to Browhold.
			Vector2(50, 60),
			Vector2(64, 56),
			Vector2(80, 48),
			Vector2(94, 36),
			Vector2(104, 20),
			Vector2(110, 6)
		],
		"width": 1.7
	},
	# Browhold -> the Eye.
	{
		"points": [Vector2(110, 6), Vector2(122, -8), Vector2(134, -20), Vector2(142, -24)],
		"width": 1.6
	},
	# Round to the Eye's door, under the brow.
	{
		"points": [Vector2(142, -24), Vector2(146, -24), Vector2(146, -27)],
		"width": 1.4,
		"straight": true
	},
	{
		"points":
		[Vector2(110, 6), Vector2(126, 18), Vector2(140, 32), Vector2(152, 44), Vector2(160, 52)],
		# Browhold -> down to Pulsewatch.
		"width": 1.8
	},
	# Pulsewatch -> the Heart.
	{
		"points": [Vector2(160, 52), Vector2(172, 42), Vector2(184, 36), Vector2(190, 34)],
		"width": 1.5
	},
	# Round to the Heart's door.
	{
		"points": [Vector2(190, 34), Vector2(194, 34), Vector2(194, 31)],
		"width": 1.4,
		"straight": true
	},
]
## The quay.
const PIERS: Array[Rect2i] = [Rect2i(-22, 9, 33, 3)]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(-15, 9), "title": "The Long Bone"}
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_giant"],
	# Knucklebay, around the Knuckle.
	[Vector2i(17, 12), &"the_knuckle"],
	[Vector2i(6, 6), &"house_rib"],
	[Vector2i(12, 4), &"house_peat"],
	[Vector2i(23, 4), &"house_rib"],
	[Vector2i(30, 6), &"house_peat"],
	[Vector2i(4, 19), &"house_peat"],
	[Vector2i(11, 20), &"house_rib"],
	[Vector2i(23, 20), &"house_hide"],
	[Vector2i(30, 18), &"house_rib"],
	[Vector2i(10, 8), &"stall_giant"],
	[Vector2i(19, 4), &"bonelamp"],
	# Rib Hollow, in the shelter of the lowest rib.
	[Vector2i(56, -15), &"house_rib"],
	[Vector2i(68, -12), &"house_hide"],
	[Vector2i(60, -27), &"house_peat"],
	[Vector2i(71, -24), &"house_rib"],
	[Vector2i(67, -10), &"bonelamp"],
	# The Great Rib, the one that still stands up.
	[Vector2i(40, -39), &"great_rib"],
	# Mirestead, on the one dry hump of the moor.
	[Vector2i(42, 62), &"house_peat"],
	[Vector2i(58, 68), &"house_rib"],
	[Vector2i(48, 52), &"house_rib"],
	[Vector2i(56, 54), &"house_peat"],
	[Vector2i(53, 69), &"bonelamp"],
	# The Marrow Well.
	[Vector2i(24, 86), &"marrow_well"],
	# Browhold, under the brow.
	[Vector2i(102, 10), &"house_hide"],
	[Vector2i(115, 17), &"house_peat"],
	[Vector2i(100, 7), &"house_rib"],
	[Vector2i(120, 3), &"house_hide"],
	[Vector2i(112, 14), &"bonelamp"],
	# The Eye, where the thoughtkeepers sit.
	[Vector2i(146, -29), &"the_eye"],
	# Pulsewatch, at the lip of the pit.
	[Vector2i(153, 56), &"house_hide"],
	[Vector2i(167, 56), &"house_peat"],
	[Vector2i(150, 50), &"house_peat"],
	[Vector2i(163, 43), &"house_hide"],
	[Vector2i(160, 59), &"bonelamp"],
	# The Heart.
	[Vector2i(194, 29), &"the_heart"],
]
const PONDS: Array[Array] = [
	# Where rain stands in the hollows of the bones.
	[Vector2(26, -12), Vector2(6, 4)],
	[Vector2(84, 62), Vector2(7, 4)],
	[Vector2(70, 92), Vector2(6, 4)],
	[Vector2(112, -22), Vector2(6, 4)],
	[Vector2(176, 70), Vector2(7, 4)],
	[Vector2(196, 50), Vector2(6, 4)],
	[Vector2(6, 68), Vector2(6, 4)],
	[Vector2(150, -8), Vector2(6, 4)],
]
const CREEKS: Array[Dictionary] = [
	{
		"points":
		[Vector2(60, -54), Vector2(58, -40), Vector2(62, -28), Vector2(70, -12), Vector2(84, -8)],
		# The Weeping Run: what still runs out of the giant's side, down to the sea.
		"width": 3.0
	},
	# The Thin Run, along the shore under the ribs.
	{
		"points": [Vector2(-10, -24), Vector2(8, -22), Vector2(24, -28), Vector2(36, -32)],
		"width": 2.4
	},
]
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(36, -4)
const OUTCROPS: Array[Array] = [
	[Vector2(36, -8), Vector2(3.5, 3)],
	[Vector2(-1, 58), Vector2(3.5, 3)],
	[Vector2(81, -52), Vector2(3.5, 3)],
	[Vector2(1, -50), Vector2(3.5, 3)],
	[Vector2(-6, -10), Vector2(3.5, 3)],
	[Vector2(71, 3), Vector2(3.5, 3)],
	[Vector2(32, 35), Vector2(3.5, 3)],
	[Vector2(111, 101), Vector2(3.5, 3)],
	[Vector2(28, 109), Vector2(3.5, 3)],
	[Vector2(88, 48), Vector2(3.5, 3)],
	[Vector2(-6, 81), Vector2(3.5, 3)],
	[Vector2(55, 76), Vector2(3.5, 3)],
	[Vector2(85, 2), Vector2(3.5, 3)],
	[Vector2(175, -52), Vector2(3.5, 3)],
	[Vector2(135, 53), Vector2(3.5, 3)],
	[Vector2(114, -52), Vector2(3.5, 3)],
	[Vector2(143, -3), Vector2(3.5, 3)],
	[Vector2(99, 38), Vector2(3.5, 3)],
	[Vector2(148, 22), Vector2(3.5, 3)],
	[Vector2(150, 101), Vector2(3.5, 3)],
	[Vector2(201, -35), Vector2(3.5, 3)],
	[Vector2(209, 60), Vector2(3.5, 3)],
	[Vector2(210, 12), Vector2(3.5, 3)],
	[Vector2(167, 63), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(36, 13),
	Vector2i(20, 25),
	Vector2i(58, -8),
	Vector2i(48, 56),
	Vector2i(106, -2),
	Vector2i(150, 46)
]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "WellEntrance",
		"cell": Vector2i(24, 86),
		"scene": "res://src/world/dungeons/well.tscn",
		"spawn": "FromHub",
		"outside": "FromWell",
		"title": "Marrow Well",
		"house": &"marrow_well",
	},
	{
		"name": "EyeEntrance",
		"cell": Vector2i(146, -29),
		"scene": "res://src/world/dungeons/eye.tscn",
		"spawn": "FromHub",
		"outside": "FromEye",
		"title": "Behind the Eye",
		"house": &"the_eye",
	},
	{
		"name": "DarkEntrance",
		"cell": Vector2i(194, 29),
		"scene": "res://src/world/dungeons/dark.tscn",
		"spawn": "FromHub",
		"outside": "FromDark",
		"title": "The Beating Dark",
		"house": &"the_heart",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"knucklebay", "cell": Vector2i(22, 14), "title": "Knucklebay Waystone", "known": true},
	{"id": &"rib_hollow", "cell": Vector2i(68, -19), "title": "Rib Hollow Waystone"},
	{"id": &"great_rib", "cell": Vector2i(46, -34), "title": "Great Rib Waystone"},
	{"id": &"mirestead", "cell": Vector2i(49, 58), "title": "Mirestead Waystone"},
	{"id": &"marrow_well", "cell": Vector2i(30, 79), "title": "Marrow Well Waystone"},
	{"id": &"browhold", "cell": Vector2i(115, 5), "title": "Browhold Waystone"},
	{"id": &"the_eye", "cell": Vector2i(136, -23), "title": "Eye Waystone"},
	{"id": &"pulsewatch", "cell": Vector2i(163, 49), "title": "Pulsewatch Waystone"},
	{"id": &"the_heart", "cell": Vector2i(184, 33), "title": "Heart Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"knucklebay_quay", "cell": Vector2i(2, 10), "title": "Knucklebay"},
	{"id": &"the_knuckle", "cell": Vector2i(17, 9), "title": "The Knuckle"},
	{"id": &"rib_hollow", "cell": Vector2i(64, -18), "title": "Rib Hollow"},
	{"id": &"great_rib", "cell": Vector2i(40, -36), "title": "The Great Rib"},
	{"id": &"mirestead", "cell": Vector2i(52, 62), "title": "Mirestead"},
	{"id": &"marrow_well", "cell": Vector2i(26, 82), "title": "The Marrow Well"},
	{"id": &"browhold", "cell": Vector2i(112, 8), "title": "Browhold"},
	{"id": &"the_eye", "cell": Vector2i(142, -26), "title": "The Eye"},
	{"id": &"pulsewatch", "cell": Vector2i(160, 52), "title": "Pulsewatch"},
	{"id": &"the_heart", "cell": Vector2i(190, 32), "title": "The Heart"},
]
const PROPS: Array[Array] = [
	# Knucklebay.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(33, 21), BONEBIRCH],
	[Vector2i(2, 15), RIBTREE],
	[Vector2i(26, 13), BONEPILE],
	[Vector2i(8, 14), VERTEBRA],
	# Rib Hollow.
	[Vector2i(61, -19), CAMPFIRE],
	[Vector2i(59, -18), LOG],
	[Vector2i(53, -18), BONEPILE],
	[Vector2i(75, -18), RIBSTONE],
	# Mirestead.
	[Vector2i(51, 62), CAMPFIRE],
	[Vector2i(50, 64), LOG],
	[Vector2i(40, 59), PEATSTACK],
	[Vector2i(64, 62), BONEPILE],
	# Browhold.
	[Vector2i(107, 7), CAMPFIRE],
	[Vector2i(105, 8), LOG],
	[Vector2i(124, 8), TOOTHSTONE],
	[Vector2i(99, 8), VERTEBRA],
	# Pulsewatch.
	[Vector2i(156, 51), CAMPFIRE],
	[Vector2i(154, 52), LOG],
	[Vector2i(147, 51), HEARTSTONE],
	[Vector2i(172, 50), VEINSTONE],
	# Around the landmarks.
	[Vector2i(52, -40), VERTEBRA],
	[Vector2i(36, 84), PEATSTACK],
	[Vector2i(132, -28), TOOTHSTONE],
	[Vector2i(160, -28), RIBSTONE],
	[Vector2i(200, 24), HEARTSTONE],
	[Vector2i(180, 24), VEINSTONE],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const GAS: Color = Color(0.85, 0.95, 1.0)
const FURNACE: Color = Color(1.0, 0.35, 0.3)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(61, -19), 80, FIRE],
	[Vector2i(51, 62), 80, FIRE],
	[Vector2i(107, 7), 80, FIRE],
	[Vector2i(156, 51), 80, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 3), 56, WINDOW],
	[Vector2i(23, 3), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(19, 0), 96, GAS],
	[Vector2i(56, -16), 56, WINDOW],
	[Vector2i(68, -13), 56, WINDOW],
	[Vector2i(60, -28), 56, WINDOW],
	[Vector2i(71, -25), 56, WINDOW],
	[Vector2i(67, -14), 96, GAS],
	[Vector2i(42, 61), 56, WINDOW],
	[Vector2i(58, 67), 56, WINDOW],
	[Vector2i(48, 51), 56, WINDOW],
	[Vector2i(56, 53), 56, WINDOW],
	[Vector2i(53, 65), 96, GAS],
	[Vector2i(102, 9), 56, WINDOW],
	[Vector2i(115, 16), 56, WINDOW],
	[Vector2i(100, 6), 56, WINDOW],
	[Vector2i(120, 2), 56, WINDOW],
	[Vector2i(112, 10), 96, GAS],
	[Vector2i(153, 55), 56, WINDOW],
	[Vector2i(167, 55), 56, WINDOW],
	[Vector2i(150, 49), 56, WINDOW],
	[Vector2i(163, 42), 56, WINDOW],
	[Vector2i(160, 55), 96, GAS],
	[Vector2i(17, 8), 110, WINDOW],
	[Vector2i(194, 29), 150, FURNACE],
	[Vector2i(24, 82), 70, GAS],
	[Vector2i(172, 50), 48, FURNACE],
	[Vector2i(200, 24), 48, FURNACE],
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15), Vector2i(61, -19), Vector2i(51, 62), Vector2i(107, 7), Vector2i(156, 51)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_cod", "sea", 2, Rect2i(-30, -8, 30, 60)],
	[&"fish_ribcarp", "sea", 3, Rect2i(-34, -58, 40, 56)],
	[&"fish_pulsefin", "sea", 3, Rect2i(140, -76, 60, 24)],
	[&"fish_ribcarp", "fresh", 3, Rect2i(54, -54, 14, 28)],
	[&"fish_ribcarp", "fresh", 2, Rect2i(-8, -36, 40, 18)],
	[&"fish_ribcarp", "fresh", 2, Rect2i(17, -19, 18, 14)],
	[&"fish_mooreel", "fresh", 2, Rect2i(74, 55, 20, 14)],
	[&"fish_mooreel", "fresh", 2, Rect2i(61, 85, 18, 14)],
	[&"fish_sockettrout", "fresh", 2, Rect2i(103, -29, 18, 14)],
	[&"fish_pulsefin", "fresh", 2, Rect2i(166, 63, 20, 14)],
	[&"fish_pulsefin", "fresh", 2, Rect2i(187, 43, 18, 14)],
	[&"fish_mooreel", "fresh", 2, Rect2i(-3, 61, 18, 14)],
	[&"fish_sockettrout", "fresh", 2, Rect2i(141, -15, 18, 14)],
]
const GATHER: Array[Array] = [
	# Ribgate: bonebell in the turf between the ribs; nadir and galvan.
	[Vector2i(40, -8), &"bonebell"],
	[Vector2i(-3, 65), &"bonebell"],
	[Vector2i(83, -56), &"bonebell"],
	[Vector2i(-5, -45), &"bonebell"],
	[Vector2i(41, -54), &"bonebell"],
	[Vector2i(24, 28), &"bonebell"],
	[Vector2i(-4, -7), &"bonebell"],
	[Vector2i(60, 23), &"bonebell"],
	[Vector2i(74, -6), &"bonebell"],
	[Vector2i(42, -11), &"nadir_vein"],
	[Vector2i(-1, 62), &"galvan_vein"],
	[Vector2i(79, -55), &"nadir_vein"],
	[Vector2i(-2, -48), &"galvan_vein"],
	[Vector2i(3, -10), &"nadir_vein"],
	[Vector2i(56, 23), &"galvan_vein"],
	# Marrowmoor: marrowcap in the peat; galvan and obdurite.
	[Vector2i(37, 43), &"marrowcap"],
	[Vector2i(120, 92), &"marrowcap"],
	[Vector2i(18, 107), &"marrowcap"],
	[Vector2i(91, 46), &"marrowcap"],
	[Vector2i(70, 108), &"marrowcap"],
	[Vector2i(45, 80), &"marrowcap"],
	[Vector2i(-2, 76), &"marrowcap"],
	[Vector2i(88, 80), &"marrowcap"],
	[Vector2i(64, 36), &"marrowcap"],
	[Vector2i(23, 57), &"galvan_vein"],
	[Vector2i(116, 92), &"obdurite_vein"],
	[Vector2i(84, 37), &"galvan_vein"],
	[Vector2i(57, 108), &"obdurite_vein"],
	[Vector2i(11, 102), &"galvan_vein"],
	[Vector2i(80, 76), &"obdurite_vein"],
	# The Skullcap: browmoss on the bone; obdurite, and the first skyiron.
	[Vector2i(88, 0), &"browmoss"],
	[Vector2i(179, -50), &"browmoss"],
	[Vector2i(124, 64), &"browmoss"],
	[Vector2i(149, 4), &"browmoss"],
	[Vector2i(118, -53), &"browmoss"],
	[Vector2i(117, 26), &"browmoss"],
	[Vector2i(120, -17), &"browmoss"],
	[Vector2i(177, -16), &"browmoss"],
	[Vector2i(148, -38), &"browmoss"],
	[Vector2i(89, -13), &"obdurite_vein"],
	[Vector2i(181, -44), &"skyiron_vein"],
	[Vector2i(133, 57), &"obdurite_vein"],
	[Vector2i(146, 1), &"skyiron_vein"],
	[Vector2i(127, -51), &"obdurite_vein"],
	[Vector2i(86, 32), &"skyiron_vein"],
	# Heartpit: heartroot in the red ground; skyiron.
	[Vector2i(149, 32), &"heartroot"],
	[Vector2i(194, -41), &"heartroot"],
	[Vector2i(190, 92), &"heartroot"],
	[Vector2i(216, 23), &"heartroot"],
	[Vector2i(124, 96), &"heartroot"],
	[Vector2i(179, 1), &"heartroot"],
	[Vector2i(213, 62), &"heartroot"],
	[Vector2i(162, 67), &"heartroot"],
	[Vector2i(211, -11), &"heartroot"],
	[Vector2i(151, 35), &"skyiron_vein"],
	[Vector2i(198, -38), &"obdurite_vein"],
	[Vector2i(193, 89), &"skyiron_vein"],
	[Vector2i(127, 98), &"obdurite_vein"],
	[Vector2i(214, 26), &"skyiron_vein"],
	[Vector2i(179, 5), &"obdurite_vein"],
]

const CAMPS: Array[Dictionary] = [
	# Ribgate (28-31).
	{"cell": Vector2i(38, -14), "members": [&"bonepicker"], "level": 28},
	{"cell": Vector2i(44, 16), "members": [&"bonepicker"], "level": 28},
	{
		"cell": Vector2i(17, -18),
		"members": [&"bonepicker", &"bonepicker", &"bonepicker"],
		"level": 28
	},
	{
		"cell": Vector2i(63, 17),
		"members": [&"bonepicker", &"bonepicker", &"bonepicker"],
		"level": 28
	},
	{"cell": Vector2i(74, -1), "members": [&"ribwing", &"bonepicker", &"ribwing"], "level": 28},
	{"cell": Vector2i(1, -5), "members": [&"ribwing", &"bonepicker", &"ribwing"], "level": 29},
	{"cell": Vector2i(16, -39), "members": [&"ribwing", &"ribwing", &"ribwing"], "level": 29},
	{"cell": Vector2i(63, -42), "members": [&"ribwing", &"ribwing", &"ribwing"], "level": 29},
	{
		"cell": Vector2i(81, -21),
		"members": [&"marrowtick", &"bonepicker", &"marrowtick"],
		"level": 29
	},
	{
		"cell": Vector2i(26, 33),
		"members": [&"marrowtick", &"bonepicker", &"marrowtick"],
		"level": 30
	},
	{"cell": Vector2i(10, 28), "members": [&"marrowtick", &"ribwing", &"marrowtick"], "level": 30},
	{"cell": Vector2i(36, -56), "members": [&"marrowtick", &"ribwing", &"marrowtick"], "level": 30},
	{"cell": Vector2i(90, -36), "members": [&"bonesetter"], "level": 30},
	{"cell": Vector2i(-9, -41), "members": [&"bonesetter"], "level": 30},
	{"cell": Vector2i(0, 42), "members": [&"marrowtick", &"bonepicker", &"ribwing"], "level": 31},
	{"cell": Vector2i(88, -54), "members": [&"marrowtick", &"bonepicker", &"ribwing"], "level": 31},
	{"cell": Vector2i(16, 55), "members": [&"bonesetter", &"bonepicker", &"ribwing"], "level": 31},
	{"cell": Vector2i(-5, 70), "members": [&"bonesetter", &"bonepicker", &"ribwing"], "level": 31},
	# Marrowmoor (31-34).
	{"cell": Vector2i(32, 40), "members": [&"gristlehound"], "level": 31},
	{"cell": Vector2i(51, 37), "members": [&"gristlehound"], "level": 31},
	{"cell": Vector2i(26, 73), "members": [&"gristlehound", &"gristlehound"], "level": 31},
	{"cell": Vector2i(41, 21), "members": [&"gristlehound", &"gristlehound"], "level": 31},
	{"cell": Vector2i(64, 50), "members": [&"dreamwisp", &"gristlehound"], "level": 31},
	{"cell": Vector2i(44, 85), "members": [&"dreamwisp", &"gristlehound"], "level": 32},
	{"cell": Vector2i(-7, 76), "members": [&"dreamwisp", &"dreamwisp"], "level": 32},
	{"cell": Vector2i(4, 96), "members": [&"dreamwisp", &"dreamwisp"], "level": 32},
	{"cell": Vector2i(66, 84), "members": [&"sleepwalker", &"gristlehound"], "level": 32},
	{"cell": Vector2i(80, 69), "members": [&"sleepwalker", &"gristlehound"], "level": 33},
	{"cell": Vector2i(23, 110), "members": [&"sleepwalker", &"dreamwisp"], "level": 33},
	{"cell": Vector2i(50, 106), "members": [&"sleepwalker", &"dreamwisp"], "level": 33},
	{
		"cell": Vector2i(96, 43),
		"members": [&"gristlehound", &"dreamwisp", &"gristlehound"],
		"level": 33
	},
	{
		"cell": Vector2i(100, 63),
		"members": [&"gristlehound", &"dreamwisp", &"gristlehound"],
		"level": 33
	},
	{
		"cell": Vector2i(94, 84),
		"members": [&"sleepwalker", &"gristlehound", &"dreamwisp"],
		"level": 34
	},
	{
		"cell": Vector2i(80, 104),
		"members": [&"sleepwalker", &"gristlehound", &"dreamwisp"],
		"level": 34
	},
	{
		"cell": Vector2i(119, 71),
		"members": [&"sleepwalker", &"dreamwisp", &"dreamwisp"],
		"level": 34
	},
	{
		"cell": Vector2i(111, 106),
		"members": [&"sleepwalker", &"dreamwisp", &"dreamwisp"],
		"level": 34
	},
	# The Skullcap (34-37).
	{"cell": Vector2i(84, -3), "members": [&"brow_ram", &"brow_ram"], "level": 34},
	{"cell": Vector2i(108, -4), "members": [&"brow_ram", &"brow_ram"], "level": 34},
	{"cell": Vector2i(89, 18), "members": [&"brow_ram", &"brow_ram", &"brow_ram"], "level": 34},
	{"cell": Vector2i(96, -35), "members": [&"brow_ram", &"brow_ram", &"brow_ram"], "level": 34},
	{"cell": Vector2i(69, 26), "members": [&"skullcrow", &"brow_ram", &"skullcrow"], "level": 34},
	{"cell": Vector2i(108, 28), "members": [&"skullcrow", &"brow_ram", &"skullcrow"], "level": 35},
	{
		"cell": Vector2i(124, -22),
		"members": [&"skullcrow", &"skullcrow", &"skullcrow"],
		"level": 35
	},
	{"cell": Vector2i(142, 4), "members": [&"skullcrow", &"skullcrow", &"skullcrow"], "level": 35},
	{
		"cell": Vector2i(145, -16),
		"members": [&"thoughtkeeper", &"brow_ram", &"thoughtkeeper"],
		"level": 35
	},
	{
		"cell": Vector2i(124, -55),
		"members": [&"thoughtkeeper", &"brow_ram", &"thoughtkeeper"],
		"level": 36
	},
	{
		"cell": Vector2i(134, 34),
		"members": [&"thoughtkeeper", &"skullcrow", &"thoughtkeeper"],
		"level": 36
	},
	{
		"cell": Vector2i(109, 57),
		"members": [&"thoughtkeeper", &"skullcrow", &"thoughtkeeper"],
		"level": 36
	},
	{"cell": Vector2i(152, -35), "members": [&"skullwarden", &"skullwarden"], "level": 36},
	{"cell": Vector2i(143, -52), "members": [&"skullwarden", &"skullwarden"], "level": 36},
	{
		"cell": Vector2i(129, 61),
		"members": [&"thoughtkeeper", &"brow_ram", &"skullcrow"],
		"level": 37
	},
	{
		"cell": Vector2i(170, -8),
		"members": [&"thoughtkeeper", &"brow_ram", &"skullcrow"],
		"level": 37
	},
	{
		"cell": Vector2i(170, -54),
		"members": [&"skullwarden", &"brow_ram", &"skullcrow"],
		"level": 37
	},
	{
		"cell": Vector2i(186, -34),
		"members": [&"skullwarden", &"brow_ram", &"skullcrow"],
		"level": 37
	},
	# Heartpit (37-40).
	{"cell": Vector2i(147, 27), "members": [&"clotling"], "level": 37},
	{"cell": Vector2i(156, 7), "members": [&"clotling"], "level": 37},
	{"cell": Vector2i(131, 67), "members": [&"clotling", &"clotling"], "level": 37},
	{"cell": Vector2i(172, 21), "members": [&"clotling", &"clotling"], "level": 37},
	{"cell": Vector2i(157, 69), "members": [&"bloodmote", &"clotling"], "level": 37},
	{"cell": Vector2i(185, 43), "members": [&"bloodmote", &"clotling"], "level": 38},
	{"cell": Vector2i(177, -4), "members": [&"bloodmote", &"bloodmote"], "level": 38},
	{"cell": Vector2i(139, 87), "members": [&"bloodmote", &"bloodmote"], "level": 38},
	{"cell": Vector2i(183, 65), "members": [&"pulsecaller", &"clotling"], "level": 38},
	{"cell": Vector2i(198, 0), "members": [&"pulsecaller", &"clotling"], "level": 39},
	{"cell": Vector2i(122, 101), "members": [&"pulsecaller", &"bloodmote"], "level": 39},
	{"cell": Vector2i(155, 102), "members": [&"pulsecaller", &"bloodmote"], "level": 39},
	{"cell": Vector2i(189, -23), "members": [&"clotling", &"bloodmote", &"clotling"], "level": 39},
	{"cell": Vector2i(214, 18), "members": [&"clotling", &"bloodmote", &"clotling"], "level": 39},
	{
		"cell": Vector2i(197, 84),
		"members": [&"pulsecaller", &"clotling", &"bloodmote"],
		"level": 40
	},
	{
		"cell": Vector2i(213, 57),
		"members": [&"pulsecaller", &"clotling", &"bloodmote"],
		"level": 40
	},
	{
		"cell": Vector2i(211, -17),
		"members": [&"pulsecaller", &"bloodmote", &"bloodmote"],
		"level": 40
	},
	{
		"cell": Vector2i(190, -45),
		"members": [&"pulsecaller", &"bloodmote", &"bloodmote"],
		"level": 40
	},
	# Out at night only.
	{
		"cell": Vector2i(67, -32),
		"members": [&"marrowtick", &"marrowtick", &"ribwing"],
		"level": 30,
		"night": true
	},
	{
		"cell": Vector2i(84, 84),
		"members": [&"sleepwalker", &"sleepwalker", &"dreamwisp"],
		"level": 33,
		"night": true
	},
	{
		"cell": Vector2i(150, -21),
		"members": [&"thoughtkeeper", &"thoughtkeeper", &"skullcrow"],
		"level": 36,
		"night": true
	},
	{
		"cell": Vector2i(188, 23),
		"members": [&"pulsecaller", &"pulsecaller", &"bloodmote"],
		"level": 39,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(76, -14),
		"route": [Vector2i(70, -12), Vector2i(76, -14), Vector2i(82, -10)],
		"members": [&"bonepicker", &"ribwing"],
		"level": 29
	},
	{
		"cell": Vector2i(66, 55),
		"route": [Vector2i(60, 58), Vector2i(66, 55), Vector2i(72, 52)],
		"members": [&"gristlehound", &"dreamwisp"],
		"level": 32
	},
	{
		"cell": Vector2i(121, -7),
		"route": [Vector2i(116, -2), Vector2i(121, -7), Vector2i(126, -12)],
		"members": [&"brow_ram", &"skullcrow"],
		"level": 35
	},
	{
		"cell": Vector2i(137, 29),
		"route": [Vector2i(132, 24), Vector2i(137, 29), Vector2i(142, 34)],
		"members": [&"clotling", &"bloodmote"],
		"level": 38
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"bonepicker": "res://src/entities/enemies/bonepicker.tscn",
	&"ribwing": "res://src/entities/enemies/ribwing.tscn",
	&"marrowtick": "res://src/entities/enemies/marrowtick.tscn",
	&"bonesetter": "res://src/entities/enemies/bonesetter.tscn",
	&"gristlehound": "res://src/entities/enemies/gristlehound.tscn",
	&"dreamwisp": "res://src/entities/enemies/dreamwisp.tscn",
	&"sleepwalker": "res://src/entities/enemies/sleepwalker.tscn",
	&"brow_ram": "res://src/entities/enemies/brow_ram.tscn",
	&"skullcrow": "res://src/entities/enemies/skullcrow.tscn",
	&"thoughtkeeper": "res://src/entities/enemies/thoughtkeeper.tscn",
	&"skullwarden": "res://src/entities/enemies/skullwarden.tscn",
	&"clotling": "res://src/entities/enemies/clotling.tscn",
	&"bloodmote": "res://src/entities/enemies/bloodmote.tscn",
	&"pulsecaller": "res://src/entities/enemies/pulsecaller.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(13, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromWell": Vector2(24, 88),
	"FromEye": Vector2(146, -27),
	"FromDark": Vector2(194, 31),
}
const NPCS: Array[Dictionary] = Folk.NPCS
const PLAYER_START: Vector2 = Vector2(216, 184)
