extends RefCounted
## The Brass Reach's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): levels
## 25-37. The Makers built a city that would build itself, wound it up and lay down in the
## middle of it to wait until it was finished. It is not finished. Tinkers came to live in
## its gaps and keep it oiled, because nobody wants to find out what happens when it
## stops. Same constants as world_layout.gd, which explains them. Tinwhistle is at
## (0, 0)-(33, 21) on the western shore.
##
## Regions: Cogwater (25-28), the canals around Tinwhistle, with their locks and wheels;
## the Smokeflats (28-31) in the north, where the chimneys stand; the Idle Works (31-34) in
## the east, the factories that stopped; Boilerheart (34-37) in the far northeast, the hot
## middle of it all. Roads run from Tinwhistle north to Flue End, east to Lockside and
## Last Shift, and on up to Gauge Hill. Camps and gathering spots were placed by
## .tmp/brass1/gen_layout.py, by rule; move them here by hand if they need it.

const SEED: int = 113
const MAP_PATH: String = "res://src/world/overworld/brass_reach_map.tscn"
const Folk = preload("res://tools/content/brass_folk.gd")
const TOWN: GDScript = preload("res://tools/content/tinwhistle_painter.gd")
const SHOP: String = "res://data/shops/brass_merchant.tres"
const FORGE: String = "res://data/crafting/brass_forge.tres"
const CAULDRON: String = "res://data/crafting/brass_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/brass_workbench.tres"
const GROUND: String = "Verdigris"
const GROUND_ROW: int = 460
const PLATEAU: int = 464
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const SOOT_ROW: int = 461
const RUSTDUST_ROW: int = 462
const CLINKER_ROW: int = 463
const SOOT_PLATEAU_ROW: int = 466
const RUSTDUST_PLATEAU_ROW: int = 467
const CLINKER_PLATEAU_ROW: int = 468
## Map cells per pixel of its picture on the sea chart (world_minimap.gd; 4 elsewhere):
## the chart has run out of room for full-size lands.
const CHART_CELL: int = 6

const PIPETREE: StringName = &"pipetree"
const CANALWILLOW: StringName = &"canalwillow"
const SMOKESTACK: StringName = &"smokestack"
const SOOTPINE: StringName = &"sootpine"
const GANTRY: StringName = &"gantry"
const VENTSTACK: StringName = &"ventstack"
const COGPILE: StringName = &"cogpile"
const SLAGHEAP: StringName = &"slagheap"
const GEARWRECK: StringName = &"gearwreck"
const STEAMVENT: StringName = &"steamvent"
const COALCART: StringName = &"coalcart"
const AUTOMATON: StringName = &"automaton"
const GAUGE: StringName = &"gauge"
const BRICKSTONE: StringName = &"brickstone"
const RUSTSTONE: StringName = &"ruststone"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const COG_STYLE: Dictionary = {
	"trees": [[CANALWILLOW, 3.0], [PIPETREE, 2.0]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[BRICKSTONE, 0.01], [COGPILE, 0.005], [GAUGE, 0.003], [LOG, 0.004]],
	"decor": [[&"copperreed", 0.05], [&"rivets", 0.02]],
	"water_decor": [[&"oilslick", 0.03]],
}
const SMOKE_STYLE: Dictionary = {
	"trees": [[SOOTPINE, 4.0], [SMOKESTACK, 1.2]],
	"tree_base": 0.04,
	"tree_grove": 0.4,
	"tree_edge": 0.34,
	"clutter": [[SLAGHEAP, 0.01], [COALCART, 0.003], [BRICKSTONE, 0.005], [STUMP, 0.004]],
	"decor": [[&"sootgrass", 0.06], [&"cinders", 0.02]],
	"grass_row": SOOT_ROW,
	"plateau_row": SOOT_PLATEAU_ROW,
}
const WORKS_STYLE: Dictionary = {
	"trees": [[GANTRY, 2.0], [SOOTPINE, 1.0], [PIPETREE, 0.8]],
	"tree_base": 0.025,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[GEARWRECK, 0.012], [RUSTSTONE, 0.01], [AUTOMATON, 0.004], [COGPILE, 0.004]],
	"decor": [[&"springs", 0.05], [&"rivets", 0.04]],
	"water_decor": [[&"oilslick", 0.05]],
	"grass_row": RUSTDUST_ROW,
	"plateau_row": RUSTDUST_PLATEAU_ROW,
}
const BOILER_STYLE: Dictionary = {
	"trees": [[VENTSTACK, 3.0], [PIPETREE, 1.5]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[STEAMVENT, 0.01], [BRICKSTONE, 0.008], [GAUGE, 0.004]],
	"decor": [[&"steamwisp", 0.04], [&"cinders", 0.04]],
	"grass_row": CLINKER_ROW,
	"plateau_row": CLINKER_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"tinwhistle",
		"name": "Tinwhistle",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"cogwater",
		"name": "Cogwater",
		"hearts": [Vector3(20, 46, 36), Vector3(62, 44, 32), Vector3(6, -30, 22)],
		"label": Vector2i(24, 64),
		"levels": Vector2i(25, 28),
		"tint": Color(0.86, 0.96, 0.92),
		"fog": 0.08,
		"style": COG_STYLE,
	},
	{
		"id": &"smokeflats",
		"name": "The Smokeflats",
		"hearts": [Vector3(40, -48, 36), Vector3(84, -62, 34), Vector3(14, -68, 22)],
		"label": Vector2i(64, -76),
		"levels": Vector2i(28, 31),
		"tint": Color(0.8, 0.78, 0.76),
		"fog": 0.34,
		"style": SMOKE_STYLE,
	},
	{
		"id": &"idle_works",
		"name": "The Idle Works",
		"hearts": [Vector3(108, 24, 36), Vector3(148, 50, 32), Vector3(120, -14, 24)],
		"label": Vector2i(150, 64),
		"levels": Vector2i(31, 34),
		"tint": Color(0.96, 0.86, 0.76),
		"fog": 0.06,
		"style": WORKS_STYLE,
	},
	{
		"id": &"boilerheart",
		"name": "Boilerheart",
		"hearts":
		[Vector3(166, -40, 36), Vector3(192, -8, 32), Vector3(142, -66, 22), Vector3(194, 30, 20)],
		"label": Vector2i(176, -62),
		"levels": Vector2i(34, 37),
		"tint": Color(1.0, 0.84, 0.76),
		"fog": 0.22,
		"style": BOILER_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-60, -112, 300, 220)
const COAST: PackedVector2Array = [
	Vector2(-5, -4),
	Vector2(-5, 24),
	Vector2(-12, 36),
	Vector2(-6, 50),
	Vector2(-14, 62),
	Vector2(0, 76),
	Vector2(20, 72),
	Vector2(38, 80),
	Vector2(58, 74),
	Vector2(80, 80),
	Vector2(100, 74),
	Vector2(122, 82),
	Vector2(144, 76),
	Vector2(166, 80),
	Vector2(188, 72),
	Vector2(206, 60),
	Vector2(214, 40),
	Vector2(208, 22),
	Vector2(218, 4),
	Vector2(210, -16),
	Vector2(218, -36),
	Vector2(206, -56),
	Vector2(190, -74),
	Vector2(170, -70),
	Vector2(156, -84),
	Vector2(134, -78),
	Vector2(112, -88),
	Vector2(90, -82),
	Vector2(68, -92),
	Vector2(46, -86),
	Vector2(24, -92),
	Vector2(6, -80),
	Vector2(-6, -66),
	Vector2(-12, -50),
	Vector2(-4, -36),
	Vector2(-10, -20),
	Vector2(4, -12),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Old buoys and a sunk dredger, off the shore.
	[Vector2(-34, -24), Vector2(5, 3)],
	[Vector2(-40, 46), Vector2(5, 3)],
	[Vector2(80, 94), Vector2(6, 3)],
	[Vector2(230, 8), Vector2(4, 3)],
	[Vector2(60, -104), Vector2(6, 3)],
]
const RANGES: Array[Dictionary] = [
	{"points": [Vector2(6, 34), Vector2(14, 38)], "width": 7.0},
	{"points": [Vector2(38, 26), Vector2(46, 24)], "width": 6.0},
	{"points": [Vector2(26, 60), Vector2(34, 64)], "width": 6.0},
	{"points": [Vector2(76, 58), Vector2(84, 62)], "width": 7.0},
	{"points": [Vector2(-4, 52), Vector2(2, 56)], "width": 6.0},
	{"points": [Vector2(8, -38), Vector2(14, -42)], "width": 6.0},
	{"points": [Vector2(28, -30), Vector2(34, -34)], "width": 6.0},
	{"points": [Vector2(62, -52), Vector2(70, -56)], "width": 7.0},
	{"points": [Vector2(94, -46), Vector2(100, -50)], "width": 7.0},
	{"points": [Vector2(36, -74), Vector2(44, -78)], "width": 7.0},
	{"points": [Vector2(102, -70), Vector2(108, -72)], "width": 7.0},
	{"points": [Vector2(10, -54), Vector2(16, -58)], "width": 6.0},
	{"points": [Vector2(92, 42), Vector2(100, 46)], "width": 8.0},
	{"points": [Vector2(126, 32), Vector2(134, 28)], "width": 8.0},
	{"points": [Vector2(160, 60), Vector2(168, 64)], "width": 7.0},
	{"points": [Vector2(132, 6), Vector2(140, 2)], "width": 7.0},
	{"points": [Vector2(104, -24), Vector2(112, -28)], "width": 7.0},
	{"points": [Vector2(118, 62), Vector2(126, 66)], "width": 7.0},
	{"points": [Vector2(146, -50), Vector2(154, -54)], "width": 8.0},
	{"points": [Vector2(178, -26), Vector2(186, -30)], "width": 8.0},
	{"points": [Vector2(196, 12), Vector2(202, 16)], "width": 7.0},
	{"points": [Vector2(172, -66), Vector2(180, -64)], "width": 7.0},
	{"points": [Vector2(198, -40), Vector2(204, -46)], "width": 7.0},
	{"points": [Vector2(130, -58), Vector2(136, -54)], "width": 6.0},
]
const PATHS: Array[Dictionary] = [
	{
		"points":
		[Vector2(33, 11), Vector2(46, 14), Vector2(56, 24), Vector2(62, 34), Vector2(64, 42)],
		# The Harbor Road: Tinwhistle -> Lockside.
		"width": 2.0
	},
	# From the plot for sale to the road.
	{"points": [Vector2(44.5, 4), Vector2(45, 13)], "width": 1.4, "straight": true},
	{
		"points":
		[Vector2(17, -1), Vector2(19, -12), Vector2(28, -22), Vector2(40, -30), Vector2(50, -38)],
		# North out of town, onto the Smokeflats.
		"width": 1.8
	},
	# Flue End -> the Tall Stack.
	{
		"points": [Vector2(50, -38), Vector2(42, -50), Vector2(32, -58), Vector2(26, -60)],
		"width": 1.5
	},
	# Lockside -> along the Old Cut to the Great Wheel.
	{"points": [Vector2(64, 42), Vector2(52, 50), Vector2(40, 54), Vector2(34, 58)], "width": 1.6},
	{
		"points":
		[Vector2(64, 42), Vector2(76, 36), Vector2(90, 28), Vector2(102, 20), Vector2(110, 16)],
		# Lockside -> the Idle Works.
		"width": 1.9
	},
	{
		"points":
		[
			# Flue End -> across the flats to Last Shift.
			Vector2(50, -38),
			Vector2(64, -34),
			Vector2(80, -26),
			Vector2(94, -14),
			Vector2(104, 2),
			Vector2(110, 16)
		],
		"width": 1.7
	},
	# From the Boiler's firebox door to the Gauge Hill road.
	{
		"points": [Vector2(194, -4), Vector2(188, -3), Vector2(185, -6), Vector2(186, -11)],
		"width": 1.3
	},
	# From the Assembly's doors to the Foreman road.
	{
		"points": [Vector2(126, 48), Vector2(129, 50), Vector2(134, 48), Vector2(138, 46)],
		"width": 1.3
	},
	# Last Shift -> the Foreman.
	{
		"points": [Vector2(110, 16), Vector2(122, 30), Vector2(134, 42), Vector2(142, 46)],
		"width": 1.6
	},
	{
		"points":
		[
			# Last Shift -> up to Gauge Hill.
			Vector2(110, 16),
			Vector2(126, 4),
			Vector2(140, -10),
			Vector2(152, -22),
			Vector2(160, -30)
		],
		"width": 1.8
	},
	# Gauge Hill -> the Boiler.
	{
		"points": [Vector2(160, -30), Vector2(172, -20), Vector2(184, -14), Vector2(190, -12)],
		"width": 1.5
	},
]
## The quay.
const PIERS: Array[Rect2i] = [Rect2i(-22, 9, 33, 3)]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(-15, 9), "title": "The Mainspring"}
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_brass"],
	# Tinwhistle, around the Town Clock.
	[Vector2i(17, 12), &"town_clock"],
	[Vector2i(6, 6), &"house_cog"],
	[Vector2i(12, 4), &"house_plate"],
	[Vector2i(23, 4), &"house_cog"],
	[Vector2i(30, 6), &"house_plate"],
	[Vector2i(4, 19), &"house_plate"],
	[Vector2i(11, 20), &"house_cog"],
	[Vector2i(23, 20), &"house_tank"],
	[Vector2i(30, 18), &"house_cog"],
	[Vector2i(10, 8), &"stall_brass"],
	[Vector2i(19, 4), &"gaslamp"],
	# Lockside, where the Long Cut climbs through its locks.
	[Vector2i(56, 36), &"house_cog"],
	[Vector2i(68, 34), &"house_tank"],
	[Vector2i(54, 43), &"house_plate"],
	[Vector2i(71, 47), &"house_cog"],
	[Vector2i(66, 31), &"gaslamp"],
	# The Great Wheel.
	[Vector2i(40, 62), &"great_wheel"],
	# Flue End, at the foot of the chimneys.
	[Vector2i(42, -39), &"house_plate"],
	[Vector2i(58, -45), &"house_cog"],
	[Vector2i(48, -29), &"house_cog"],
	[Vector2i(56, -31), &"house_plate"],
	[Vector2i(53, -47), &"gaslamp"],
	# The Tall Stack.
	[Vector2i(24, -63), &"tall_stack"],
	# Last Shift, the works' own village, where the last shift lives.
	[Vector2i(102, 12), &"house_tank"],
	[Vector2i(115, 6), &"house_plate"],
	[Vector2i(100, 16), &"house_cog"],
	[Vector2i(120, 20), &"house_tank"],
	[Vector2i(112, 8), &"gaslamp"],
	# The Foreman.
	[Vector2i(146, 52), &"the_foreman"],
	# Gauge Hill, where they watch the needles.
	[Vector2i(153, -33), &"house_tank"],
	[Vector2i(167, -33), &"house_plate"],
	[Vector2i(150, -27), &"house_plate"],
	[Vector2i(163, -20), &"house_tank"],
	[Vector2i(160, -37), &"gaslamp"],
	# The Boiler.
	[Vector2i(194, -6), &"the_boiler"],
	# The Assembly's doors, off the Foreman road.
	[Vector2i(126, 46), &"assembly_hall"],
]
const PONDS: Array[Array] = [
	# Turning basins and old lock pools.
	[Vector2(26, 36), Vector2(6, 4)],
	[Vector2(84, -40), Vector2(7, 4)],
	[Vector2(70, -70), Vector2(6, 4)],
	[Vector2(112, 44), Vector2(6, 4)],
	[Vector2(176, -48), Vector2(7, 4)],
	[Vector2(196, -28), Vector2(6, 4)],
	[Vector2(6, -46), Vector2(6, 4)],
	[Vector2(150, 30), Vector2(6, 4)],
]
const CREEKS: Array[Dictionary] = [
	{
		"points":
		[Vector2(60, 76), Vector2(58, 62), Vector2(62, 50), Vector2(70, 34), Vector2(84, 30)],
		# The Long Cut: from the sea up past Lockside to the works.
		"width": 3.2
	},
	# The Old Cut, along the shore to the Great Wheel.
	{"points": [Vector2(-10, 46), Vector2(8, 44), Vector2(24, 50), Vector2(36, 56)], "width": 2.6},
]
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(38, -7)
const OUTCROPS: Array[Array] = [
	[Vector2(38, 36), Vector2(3.5, 3)],
	[Vector2(-3, -48), Vector2(3.5, 3)],
	[Vector2(84, 69), Vector2(3.5, 3)],
	[Vector2(3, 70), Vector2(3.5, 3)],
	[Vector2(80, 26), Vector2(3.5, 3)],
	[Vector2(13, -11), Vector2(3.5, 3)],
	[Vector2(18, -26), Vector2(3.5, 3)],
	[Vector2(110, -79), Vector2(3.5, 3)],
	[Vector2(51, -76), Vector2(3.5, 3)],
	[Vector2(84, -30), Vector2(3.5, 3)],
	[Vector2(2, -67), Vector2(3.5, 3)],
	[Vector2(53, -4), Vector2(3.5, 3)],
	[Vector2(96, 31), Vector2(3.5, 3)],
	[Vector2(176, 66), Vector2(3.5, 3)],
	[Vector2(124, -32), Vector2(3.5, 3)],
	[Vector2(149, 18), Vector2(3.5, 3)],
	[Vector2(115, 74), Vector2(3.5, 3)],
	[Vector2(83, -14), Vector2(3.5, 3)],
	[Vector2(134, -28), Vector2(3.5, 3)],
	[Vector2(198, 59), Vector2(3.5, 3)],
	[Vector2(210, -31), Vector2(3.5, 3)],
	[Vector2(174, 10), Vector2(3.5, 3)],
	[Vector2(150, -77), Vector2(3.5, 3)],
	[Vector2(187, -63), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(36, 9),
	Vector2i(20, -3),
	Vector2i(58, 30),
	Vector2i(48, -34),
	Vector2i(106, 24),
	Vector2i(150, -24)
]
## The Assembly is the long shed off the Foreman road, in the Idle Works; the Firebox is the
## Boiler's own firebox door.
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "AssemblyEntrance",
		"cell": Vector2i(126, 46),
		"scene": "res://src/world/dungeons/assembly.tscn",
		"spawn": "FromHub",
		"outside": "FromAssembly",
		"title": "Assembly",
		"house": &"assembly_hall",
	},
	{
		"name": "FireboxEntrance",
		"cell": Vector2i(194, -6),
		"scene": "res://src/world/dungeons/firebox.tscn",
		"spawn": "FromHub",
		"outside": "FromFirebox",
		"title": "Firebox",
		"house": &"the_boiler",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"tinwhistle", "cell": Vector2i(22, 14), "title": "Tinwhistle Waystone", "known": true},
	{"id": &"lockside", "cell": Vector2i(68, 41), "title": "Lockside Waystone"},
	{"id": &"great_wheel", "cell": Vector2i(46, 56), "title": "Great Wheel Waystone"},
	{"id": &"flue_end", "cell": Vector2i(49, -36), "title": "Flue End Waystone"},
	{"id": &"tall_stack", "cell": Vector2i(30, -57), "title": "Tall Stack Waystone"},
	{"id": &"last_shift", "cell": Vector2i(115, 17), "title": "Last Shift Waystone"},
	{"id": &"foreman", "cell": Vector2i(136, 45), "title": "Foreman Waystone"},
	{"id": &"gauge_hill", "cell": Vector2i(163, -27), "title": "Gauge Hill Waystone"},
	{"id": &"boiler", "cell": Vector2i(184, -11), "title": "Boiler Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"tinwhistle_quay", "cell": Vector2i(2, 10), "title": "Tinwhistle"},
	{"id": &"town_clock", "cell": Vector2i(17, 9), "title": "The Town Clock"},
	{"id": &"lockside", "cell": Vector2i(64, 40), "title": "Lockside"},
	{"id": &"great_wheel", "cell": Vector2i(40, 58), "title": "The Great Wheel"},
	{"id": &"flue_end", "cell": Vector2i(52, -40), "title": "Flue End"},
	{"id": &"tall_stack", "cell": Vector2i(26, -60), "title": "The Tall Stack"},
	{"id": &"last_shift", "cell": Vector2i(112, 14), "title": "Last Shift"},
	{"id": &"foreman", "cell": Vector2i(142, 48), "title": "The Foreman"},
	{"id": &"gauge_hill", "cell": Vector2i(160, -30), "title": "Gauge Hill"},
	{"id": &"boiler", "cell": Vector2i(190, -10), "title": "The Boiler"},
]
const PROPS: Array[Array] = [
	# Tinwhistle.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(33, 21), CANALWILLOW],
	[Vector2i(2, 15), PIPETREE],
	[Vector2i(26, 13), COGPILE],
	[Vector2i(8, 14), GAUGE],
	# Lockside.
	[Vector2i(61, 41), CAMPFIRE],
	[Vector2i(59, 42), LOG],
	[Vector2i(53, 40), COGPILE],
	[Vector2i(75, 40), BRICKSTONE],
	# Flue End.
	[Vector2i(51, -40), CAMPFIRE],
	[Vector2i(47, -39), LOG],
	[Vector2i(40, -37), COALCART],
	[Vector2i(64, -40), SLAGHEAP],
	# Last Shift.
	[Vector2i(107, 14), CAMPFIRE],
	[Vector2i(105, 15), LOG],
	[Vector2i(124, 14), GEARWRECK],
	[Vector2i(99, 14), AUTOMATON],
	# Gauge Hill.
	[Vector2i(156, -29), CAMPFIRE],
	[Vector2i(154, -28), LOG],
	[Vector2i(147, -29), GAUGE],
	[Vector2i(172, -28), STEAMVENT],
	# Around the landmarks.
	[Vector2i(52, 62), COGPILE],
	[Vector2i(36, -62), SLAGHEAP],
	[Vector2i(132, 50), AUTOMATON],
	[Vector2i(160, 50), GEARWRECK],
	[Vector2i(200, -2), STEAMVENT],
	[Vector2i(180, -2), GAUGE],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const GAS: Color = Color(0.85, 0.95, 1.0)
const FURNACE: Color = Color(1.0, 0.5, 0.25)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(61, 41), 80, FIRE],
	[Vector2i(51, -40), 80, FIRE],
	[Vector2i(107, 14), 80, FIRE],
	[Vector2i(156, -29), 80, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 3), 56, WINDOW],
	[Vector2i(23, 3), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(19, 0), 96, GAS],
	[Vector2i(56, 35), 56, WINDOW],
	[Vector2i(68, 33), 56, WINDOW],
	[Vector2i(54, 42), 56, WINDOW],
	[Vector2i(71, 46), 56, WINDOW],
	[Vector2i(66, 27), 96, GAS],
	[Vector2i(42, -40), 56, WINDOW],
	[Vector2i(58, -46), 56, WINDOW],
	[Vector2i(48, -30), 56, WINDOW],
	[Vector2i(56, -32), 56, WINDOW],
	[Vector2i(53, -51), 96, GAS],
	[Vector2i(102, 11), 56, WINDOW],
	[Vector2i(115, 5), 56, WINDOW],
	[Vector2i(100, 15), 56, WINDOW],
	[Vector2i(120, 19), 56, WINDOW],
	[Vector2i(112, 4), 96, GAS],
	[Vector2i(153, -34), 56, WINDOW],
	[Vector2i(167, -34), 56, WINDOW],
	[Vector2i(150, -28), 56, WINDOW],
	[Vector2i(163, -21), 56, WINDOW],
	[Vector2i(160, -41), 96, GAS],
	[Vector2i(17, 8), 110, WINDOW],
	[Vector2i(194, -9), 150, FURNACE],
	[Vector2i(24, -66), 90, FURNACE],
	[Vector2i(172, -28), 48, FURNACE],
	[Vector2i(200, -2), 48, FURNACE],
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15), Vector2i(61, 41), Vector2i(51, -40), Vector2i(107, 14), Vector2i(156, -29)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_cod", "sea", 2, Rect2i(-30, -30, 30, 60)],
	[&"fish_canalperch", "sea", 3, Rect2i(-34, 24, 40, 56)],
	[&"fish_slickfin", "sea", 3, Rect2i(140, 74, 60, 24)],
	[&"fish_canalperch", "fresh", 3, Rect2i(54, 48, 14, 28)],
	[&"fish_canalperch", "fresh", 2, Rect2i(-8, 40, 40, 18)],
	[&"fish_canalperch", "fresh", 2, Rect2i(17, 29, 18, 14)],
	[&"fish_sootloach", "fresh", 2, Rect2i(74, -47, 20, 14)],
	[&"fish_sootloach", "fresh", 2, Rect2i(61, -77, 18, 14)],
	[&"fish_slickfin", "fresh", 2, Rect2i(103, 37, 18, 14)],
	[&"fish_scaldchar", "fresh", 2, Rect2i(166, -55, 20, 14)],
	[&"fish_scaldchar", "fresh", 2, Rect2i(187, -35, 18, 14)],
	[&"fish_sootloach", "fresh", 2, Rect2i(-3, -53, 18, 14)],
	[&"fish_slickfin", "fresh", 2, Rect2i(141, 23, 18, 14)],
]
const GATHER: Array[Array] = [
	# Cogwater: copperleaf by the cuts; tideiron and nadir from the Undertide's seams.
	[Vector2i(36, 33), &"copperleaf"],
	[Vector2i(-6, -50), &"copperleaf"],
	[Vector2i(86, 72), &"copperleaf"],
	[Vector2i(-3, 65), &"copperleaf"],
	[Vector2i(82, 23), &"copperleaf"],
	[Vector2i(12, -7), &"copperleaf"],
	[Vector2i(43, 73), &"copperleaf"],
	[Vector2i(4, 27), &"copperleaf"],
	[Vector2i(50, 7), &"copperleaf"],
	[Vector2i(46, 31), &"tideiron_vein"],
	[Vector2i(-1, -51), &"nadir_vein"],
	[Vector2i(0, 68), &"tideiron_vein"],
	[Vector2i(82, 74), &"nadir_vein"],
	[Vector2i(9, -9), &"tideiron_vein"],
	[Vector2i(40, 70), &"nadir_vein"],
	# The Smokeflats: smokebloom in the soot; galvan where the slag is thin.
	[Vector2i(19, -22), &"smokebloom"],
	[Vector2i(112, -82), &"smokebloom"],
	[Vector2i(34, -84), &"smokebloom"],
	[Vector2i(78, -33), &"smokebloom"],
	[Vector2i(-2, -62), &"smokebloom"],
	[Vector2i(53, 0), &"smokebloom"],
	[Vector2i(73, -77), &"smokebloom"],
	[Vector2i(51, -53), &"smokebloom"],
	[Vector2i(96, -57), &"smokebloom"],
	[Vector2i(21, -30), &"nadir_vein"],
	[Vector2i(114, -76), &"galvan_vein"],
	[Vector2i(56, -78), &"nadir_vein"],
	[Vector2i(76, -22), &"galvan_vein"],
	[Vector2i(9, -75), &"nadir_vein"],
	[Vector2i(85, -56), &"galvan_vein"],
	# The Idle Works: oilthistle in the yards; galvan, and the first obdurite.
	[Vector2i(89, 35), &"oilthistle"],
	[Vector2i(177, 70), &"oilthistle"],
	[Vector2i(122, -35), &"oilthistle"],
	[Vector2i(152, 16), &"oilthistle"],
	[Vector2i(125, 75), &"oilthistle"],
	[Vector2i(81, -11), &"oilthistle"],
	[Vector2i(124, 40), &"oilthistle"],
	[Vector2i(114, 0), &"oilthistle"],
	[Vector2i(155, 47), &"oilthistle"],
	[Vector2i(93, 33), &"galvan_vein"],
	[Vector2i(179, 64), &"obdurite_vein"],
	[Vector2i(118, -35), &"galvan_vein"],
	[Vector2i(149, 14), &"obdurite_vein"],
	[Vector2i(128, 73), &"galvan_vein"],
	[Vector2i(79, -8), &"obdurite_vein"],
	# Boilerheart: kettleroot in the hot ground; obdurite.
	[Vector2i(143, -26), &"kettleroot"],
	[Vector2i(195, 61), &"kettleroot"],
	[Vector2i(208, -6), &"kettleroot"],
	[Vector2i(191, -64), &"kettleroot"],
	[Vector2i(127, -75), &"kettleroot"],
	[Vector2i(164, 21), &"kettleroot"],
	[Vector2i(199, 27), &"kettleroot"],
	[Vector2i(174, -12), &"kettleroot"],
	[Vector2i(158, -61), &"kettleroot"],
	[Vector2i(138, -27), &"obdurite_vein"],
	[Vector2i(201, 57), &"galvan_vein"],
	[Vector2i(209, -41), &"obdurite_vein"],
	[Vector2i(181, 6), &"galvan_vein"],
	[Vector2i(154, -78), &"obdurite_vein"],
	[Vector2i(172, -41), &"galvan_vein"],
]

const CAMPS: Array[Dictionary] = [
	# Cogwater (25-28).
	{"cell": Vector2i(41, 32), "members": [&"cogling"], "level": 25},
	{"cell": Vector2i(36, 49), "members": [&"cogling"], "level": 25},
	{"cell": Vector2i(20, 30), "members": [&"cogling", &"cogling"], "level": 25},
	{"cell": Vector2i(55, 8), "members": [&"cogling", &"cogling"], "level": 25},
	{"cell": Vector2i(19, 53), "members": [&"sluicer", &"cogling"], "level": 25},
	{"cell": Vector2i(65, 56), "members": [&"sluicer", &"cogling"], "level": 26},
	{"cell": Vector2i(29, -5), "members": [&"sluicer", &"sluicer"], "level": 26},
	{"cell": Vector2i(-1, 28), "members": [&"sluicer", &"sluicer"], "level": 26},
	{"cell": Vector2i(80, 40), "members": [&"oilwright", &"cogling"], "level": 26},
	{"cell": Vector2i(81, 18), "members": [&"oilwright", &"cogling"], "level": 27},
	{"cell": Vector2i(37, 74), "members": [&"oilwright", &"sluicer"], "level": 27},
	{"cell": Vector2i(6, -5), "members": [&"oilwright", &"sluicer"], "level": 27},
	{"cell": Vector2i(9, 69), "members": [&"cogling", &"sluicer", &"cogling"], "level": 27},
	{"cell": Vector2i(73, 72), "members": [&"cogling", &"sluicer", &"cogling"], "level": 27},
	{"cell": Vector2i(-7, 61), "members": [&"oilwright", &"cogling", &"sluicer"], "level": 28},
	{"cell": Vector2i(91, 71), "members": [&"oilwright", &"cogling", &"sluicer"], "level": 28},
	{"cell": Vector2i(10, -31), "members": [&"oilwright", &"sluicer", &"sluicer"], "level": 28},
	{"cell": Vector2i(-4, -55), "members": [&"oilwright", &"sluicer", &"sluicer"], "level": 28},
	# The Smokeflats (28-31).
	{"cell": Vector2i(23, -25), "members": [&"soot_hound"], "level": 28},
	{"cell": Vector2i(46, -21), "members": [&"soot_hound"], "level": 28},
	{"cell": Vector2i(19, -50), "members": [&"soot_hound", &"soot_hound"], "level": 28},
	{"cell": Vector2i(46, -53), "members": [&"soot_hound", &"soot_hound"], "level": 28},
	{"cell": Vector2i(59, -2), "members": [&"smog_wisp", &"soot_hound"], "level": 28},
	{"cell": Vector2i(67, -22), "members": [&"smog_wisp", &"soot_hound"], "level": 29},
	{"cell": Vector2i(69, -43), "members": [&"smog_wisp", &"smog_wisp"], "level": 29},
	{"cell": Vector2i(5, -71), "members": [&"smog_wisp", &"smog_wisp"], "level": 29},
	{"cell": Vector2i(63, -64), "members": [&"coalheaver", &"soot_hound"], "level": 29},
	{"cell": Vector2i(27, -85), "members": [&"coalheaver", &"soot_hound"], "level": 30},
	{"cell": Vector2i(88, -26), "members": [&"coalheaver", &"smog_wisp"], "level": 30},
	{"cell": Vector2i(53, -82), "members": [&"coalheaver", &"smog_wisp"], "level": 30},
	{
		"cell": Vector2i(84, -63),
		"members": [&"soot_hound", &"smog_wisp", &"soot_hound"],
		"level": 30
	},
	{
		"cell": Vector2i(75, -83),
		"members": [&"soot_hound", &"smog_wisp", &"soot_hound"],
		"level": 30
	},
	{
		"cell": Vector2i(102, -40),
		"members": [&"coalheaver", &"soot_hound", &"smog_wisp"],
		"level": 31
	},
	{
		"cell": Vector2i(97, -78),
		"members": [&"coalheaver", &"soot_hound", &"smog_wisp"],
		"level": 31
	},
	{
		"cell": Vector2i(118, -51),
		"members": [&"coalheaver", &"smog_wisp", &"smog_wisp"],
		"level": 31
	},
	{
		"cell": Vector2i(117, -80),
		"members": [&"coalheaver", &"smog_wisp", &"smog_wisp"],
		"level": 31
	},
	# The Idle Works (31-34).
	{"cell": Vector2i(88, 22), "members": [&"rustjack"], "level": 31},
	{"cell": Vector2i(68, 7), "members": [&"rustjack"], "level": 31},
	{"cell": Vector2i(92, 56), "members": [&"rustjack", &"rustjack"], "level": 31},
	{"cell": Vector2i(96, 0), "members": [&"rustjack", &"rustjack"], "level": 31},
	{"cell": Vector2i(116, 36), "members": [&"riveter", &"rustjack"], "level": 31},
	{"cell": Vector2i(78, -15), "members": [&"riveter", &"rustjack"], "level": 32},
	{"cell": Vector2i(119, -2), "members": [&"riveter", &"riveter"], "level": 32},
	{"cell": Vector2i(98, -20), "members": [&"riveter", &"riveter"], "level": 32},
	{"cell": Vector2i(131, 55), "members": [&"foreman", &"rustjack"], "level": 32},
	{"cell": Vector2i(139, 14), "members": [&"foreman", &"rustjack"], "level": 33},
	{"cell": Vector2i(120, 75), "members": [&"foreman", &"riveter"], "level": 33},
	{"cell": Vector2i(147, 38), "members": [&"foreman", &"riveter"], "level": 33},
	{"cell": Vector2i(111, -35), "members": [&"idle_colossus"], "level": 33},
	{"cell": Vector2i(133, -22), "members": [&"idle_colossus"], "level": 33},
	{"cell": Vector2i(153, -8), "members": [&"foreman", &"rustjack", &"riveter"], "level": 34},
	{"cell": Vector2i(151, 71), "members": [&"foreman", &"rustjack", &"riveter"], "level": 34},
	{
		"cell": Vector2i(169, 48),
		"members": [&"idle_colossus", &"rustjack", &"riveter"],
		"level": 34
	},
	{
		"cell": Vector2i(182, 68),
		"members": [&"idle_colossus", &"rustjack", &"riveter"],
		"level": 34
	},
	# Boilerheart (34-37).
	{"cell": Vector2i(154, -15), "members": [&"scaldling"], "level": 34},
	{"cell": Vector2i(155, 8), "members": [&"scaldling"], "level": 34},
	{"cell": Vector2i(134, -44), "members": [&"scaldling", &"scaldling"], "level": 34},
	{"cell": Vector2i(158, -47), "members": [&"scaldling", &"scaldling"], "level": 34},
	{"cell": Vector2i(183, 1), "members": [&"redline", &"scaldling"], "level": 34},
	{"cell": Vector2i(169, 26), "members": [&"redline", &"scaldling"], "level": 35},
	{"cell": Vector2i(179, -36), "members": [&"redline", &"redline"], "level": 35},
	{"cell": Vector2i(197, -18), "members": [&"redline", &"redline"], "level": 35},
	{"cell": Vector2i(192, 21), "members": [&"whistler", &"scaldling"], "level": 35},
	{"cell": Vector2i(155, -73), "members": [&"whistler", &"scaldling"], "level": 36},
	{"cell": Vector2i(122, -77), "members": [&"whistler", &"redline"], "level": 36},
	{"cell": Vector2i(196, -49), "members": [&"whistler", &"redline"], "level": 36},
	{"cell": Vector2i(185, 42), "members": [&"scaldling", &"redline", &"scaldling"], "level": 36},
	{"cell": Vector2i(212, 4), "members": [&"scaldling", &"redline", &"scaldling"], "level": 36},
	{"cell": Vector2i(188, -68), "members": [&"whistler", &"scaldling", &"redline"], "level": 37},
	{"cell": Vector2i(212, -36), "members": [&"whistler", &"scaldling", &"redline"], "level": 37},
	{"cell": Vector2i(207, 37), "members": [&"whistler", &"redline", &"redline"], "level": 37},
	{"cell": Vector2i(189, 65), "members": [&"whistler", &"redline", &"redline"], "level": 37},
	# Out at night only.
	{
		"cell": Vector2i(55, 55),
		"members": [&"oilwright", &"oilwright", &"sluicer"],
		"level": 27,
		"night": true
	},
	{
		"cell": Vector2i(81, -59),
		"members": [&"coalheaver", &"coalheaver", &"smog_wisp"],
		"level": 30,
		"night": true
	},
	{
		"cell": Vector2i(151, 45),
		"members": [&"foreman", &"foreman", &"riveter"],
		"level": 33,
		"night": true
	},
	{
		"cell": Vector2i(199, -13),
		"members": [&"whistler", &"whistler", &"redline"],
		"level": 36,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(76, 36),
		"route": [Vector2i(70, 34), Vector2i(76, 36), Vector2i(82, 32)],
		"members": [&"cogling", &"sluicer"],
		"level": 26
	},
	{
		"cell": Vector2i(66, -33),
		"route": [Vector2i(60, -36), Vector2i(66, -33), Vector2i(72, -30)],
		"members": [&"soot_hound", &"smog_wisp"],
		"level": 29
	},
	{
		"cell": Vector2i(121, 29),
		"route": [Vector2i(116, 24), Vector2i(121, 29), Vector2i(126, 34)],
		"members": [&"rustjack", &"riveter"],
		"level": 32
	},
	{
		"cell": Vector2i(137, -7),
		"route": [Vector2i(132, -2), Vector2i(137, -7), Vector2i(142, -12)],
		"members": [&"scaldling", &"redline"],
		"level": 35
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"cogling": "res://src/entities/enemies/cogling.tscn",
	&"sluicer": "res://src/entities/enemies/sluicer.tscn",
	&"oilwright": "res://src/entities/enemies/oilwright.tscn",
	&"soot_hound": "res://src/entities/enemies/soot_hound.tscn",
	&"smog_wisp": "res://src/entities/enemies/smog_wisp.tscn",
	&"coalheaver": "res://src/entities/enemies/coalheaver.tscn",
	&"rustjack": "res://src/entities/enemies/rustjack.tscn",
	&"riveter": "res://src/entities/enemies/riveter.tscn",
	&"foreman": "res://src/entities/enemies/foreman.tscn",
	&"idle_colossus": "res://src/entities/enemies/idle_colossus.tscn",
	&"scaldling": "res://src/entities/enemies/scaldling.tscn",
	&"redline": "res://src/entities/enemies/redline.tscn",
	&"whistler": "res://src/entities/enemies/whistler.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(13, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromAssembly": Vector2(126, 48),
	"FromFirebox": Vector2(194, -4),
}
const NPCS: Array[Dictionary] = Folk.NPCS
const PLAYER_START: Vector2 = Vector2(216, 184)
