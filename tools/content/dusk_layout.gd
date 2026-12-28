extends RefCounted
## The Duskmere's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): levels
## 22–33. One evening the sun went down and did not come up again. That was a long time
## ago. What light there is, people make: the lamplighters of Lampwick keep a flame from
## the last sunset and carry it out along the roads. Same constants as world_layout.gd,
## which explains them. Lampwick is at (0, 0)–(33, 21) on the western shore.
##
## Regions: the Lanternless Shore (22–25), black sand where the lamps stop; the Mothwood
## (25–28) in the north, pale trees full of moths that still look for the light; the
## Shatterfields (28–31) in the east, where the sun broke on the ground; the Quiet (30–32),
## a grey moor in the far northeast where sound does not carry. Roads run from Lampwick
## north to Silkhollow, east to Wickford and Glazemouth, and on into the Quiet to Hushby.
## Camps and gathering spots were placed by .tmp/dusk1/gen_layout.py, by rule; move them
## here by hand if they need it.

const SEED: int = 97
const MAP_PATH: String = "res://src/world/overworld/duskmere_map.tscn"
const Folk = preload("res://tools/content/dusk_folk.gd")
const TOWN: GDScript = preload("res://tools/content/lampwick_painter.gd")
const SHOP: String = "res://data/shops/dusk_merchant.tres"
const FORGE: String = "res://data/crafting/dusk_forge.tres"
const CAULDRON: String = "res://data/crafting/dusk_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/dusk_workbench.tres"
const GROUND: String = "Blacksand"
const GROUND_ROW: int = 392
const PLATEAU: int = 396
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const MOTHMOSS_ROW: int = 393
const GLASSDUST_ROW: int = 394
const HUSHGRASS_ROW: int = 395
const MOTHMOSS_PLATEAU_ROW: int = 398
const GLASSDUST_PLATEAU_ROW: int = 399
const HUSHGRASS_PLATEAU_ROW: int = 400

const WICKTREE: StringName = &"wicktree"
const LAMPSTALK: StringName = &"lampstalk"
const MOTHTREE: StringName = &"mothtree"
const SHARDSPIRE: StringName = &"shardspire"
const HUSHWILLOW: StringName = &"hushwillow"
const COCOON: StringName = &"cocoon"
const SUNSHARD: StringName = &"sunshard"
const DEADLAMP: StringName = &"deadlamp"
const DUSKSTONE: StringName = &"duskstone"
const GLASSSTONE: StringName = &"glassstone"
const STILLBELL: StringName = &"stillbell"
const CANDLECAIRN: StringName = &"candlecairn"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const DRIFTWOOD: StringName = &"driftwood"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const SHORE_STYLE: Dictionary = {
	"trees": [[WICKTREE, 3.0], [LAMPSTALK, 2.0]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[DUSKSTONE, 0.01], [CANDLECAIRN, 0.004], [DRIFTWOOD, 0.006], [DEADLAMP, 0.003]],
	"decor": [[&"wickgrass", 0.05], [&"candlestub", 0.012]],
	"water_decor": [[&"wickfloat", 0.04]],
}
const MOTH_STYLE: Dictionary = {
	"trees": [[MOTHTREE, 5.0], [WICKTREE, 0.5]],
	"tree_base": 0.05,
	"tree_grove": 0.45,
	"tree_edge": 0.38,
	"clutter": [[COCOON, 0.012], [DUSKSTONE, 0.005], [LOG, 0.005], [STUMP, 0.004]],
	"decor": [[&"palefern", 0.07], [&"restingmoth", 0.03]],
	"water_decor": [[&"wickfloat", 0.03]],
	"grass_row": MOTHMOSS_ROW,
	"plateau_row": MOTHMOSS_PLATEAU_ROW,
}
const SHARD_STYLE: Dictionary = {
	"trees": [[SHARDSPIRE, 4.0], [LAMPSTALK, 0.6]],
	"tree_base": 0.025,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[SUNSHARD, 0.012], [GLASSSTONE, 0.01], [DEADLAMP, 0.002]],
	"decor": [[&"glassbits", 0.07]],
	"grass_row": GLASSDUST_ROW,
	"plateau_row": GLASSDUST_PLATEAU_ROW,
}
const QUIET_STYLE: Dictionary = {
	"trees": [[HUSHWILLOW, 4.0], [MOTHTREE, 0.4]],
	"tree_base": 0.035,
	"tree_grove": 0.36,
	"tree_edge": 0.3,
	"clutter": [[DUSKSTONE, 0.01], [STILLBELL, 0.004], [DEADLAMP, 0.004], [LOG, 0.003]],
	"decor": [[&"hushtuft", 0.06]],
	"grass_row": HUSHGRASS_ROW,
	"plateau_row": HUSHGRASS_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{"id": &"lampwick", "name": "Lampwick", "rect": Rect2i(0, 0, 34, 22), "levels": Vector2i.ZERO},
	{
		"id": &"lanternless_shore",
		"name": "The Lanternless Shore",
		"hearts": [Vector3(18, 44, 36), Vector3(56, 48, 34), Vector3(4, -30, 24)],
		"label": Vector2i(16, 62),
		"levels": Vector2i(22, 25),
		"tint": Color(0.66, 0.7, 0.9),
		"fog": 0.15,
		"dusk": 0.8,
		"style": SHORE_STYLE,
	},
	{
		"id": &"mothwood",
		"name": "The Mothwood",
		"hearts": [Vector3(40, -46, 36), Vector3(82, -62, 34), Vector3(16, -66, 22)],
		"label": Vector2i(60, -74),
		"levels": Vector2i(25, 28),
		"tint": Color(0.62, 0.66, 0.84),
		"fog": 0.22,
		"dusk": 0.9,
		"style": MOTH_STYLE,
	},
	{
		"id": &"shatterfields",
		"name": "The Shatterfields",
		"hearts": [Vector3(106, 26, 36), Vector3(148, 52, 32), Vector3(120, -14, 24)],
		"label": Vector2i(150, 62),
		"levels": Vector2i(28, 31),
		"tint": Color(0.8, 0.72, 0.96),
		"fog": 0.05,
		"dusk": 0.85,
		"style": SHARD_STYLE,
	},
	{
		"id": &"the_quiet",
		"name": "The Quiet",
		"hearts":
		[Vector3(164, -40, 36), Vector3(192, -8, 32), Vector3(140, -68, 22), Vector3(194, 30, 20)],
		"label": Vector2i(176, -64),
		"levels": Vector2i(30, 32),
		"tint": Color(0.6, 0.6, 0.66),
		"fog": 0.3,
		"dusk": 1.0,
		"style": QUIET_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-60, -112, 300, 220)
const COAST: PackedVector2Array = [
	Vector2(-5, -4),
	Vector2(-5, 24),
	Vector2(-12, 34),
	Vector2(-8, 48),
	Vector2(-16, 60),
	Vector2(-4, 70),
	Vector2(14, 76),
	Vector2(34, 70),
	Vector2(54, 78),
	Vector2(76, 72),
	Vector2(98, 80),
	Vector2(120, 74),
	Vector2(142, 80),
	Vector2(164, 72),
	Vector2(186, 74),
	Vector2(204, 60),
	Vector2(212, 40),
	Vector2(206, 20),
	Vector2(216, 0),
	Vector2(208, -20),
	Vector2(214, -42),
	Vector2(202, -62),
	Vector2(186, -80),
	Vector2(162, -76),
	Vector2(140, -86),
	Vector2(116, -80),
	Vector2(94, -88),
	Vector2(70, -82),
	Vector2(48, -90),
	Vector2(26, -82),
	Vector2(10, -70),
	Vector2(-2, -58),
	Vector2(-10, -44),
	Vector2(-4, -30),
	Vector2(-8, -18),
	Vector2(4, -12),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Rocks off the shore, where the old buoys used to burn.
	[Vector2(-34, -24), Vector2(5, 3)],
	[Vector2(-40, 46), Vector2(5, 3)],
	[Vector2(80, 92), Vector2(6, 3)],
	[Vector2(228, 10), Vector2(4, 3)],
	[Vector2(60, -100), Vector2(6, 3)],
]
const RANGES: Array[Dictionary] = [
	{"points": [Vector2(6, 34), Vector2(14, 38)], "width": 7.0},
	{"points": [Vector2(40, 30), Vector2(48, 28)], "width": 7.0},
	{"points": [Vector2(30, 58), Vector2(40, 62)], "width": 7.0},
	{"points": [Vector2(66, 58), Vector2(74, 62)], "width": 7.0},
	{"points": [Vector2(-2, 52), Vector2(4, 56)], "width": 6.0},
	{"points": [Vector2(8, -36), Vector2(14, -40)], "width": 6.0},
	{"points": [Vector2(28, -30), Vector2(34, -34)], "width": 6.0},
	{"points": [Vector2(62, -52), Vector2(70, -56)], "width": 7.0},
	{"points": [Vector2(90, -44), Vector2(98, -48)], "width": 7.0},
	{"points": [Vector2(36, -72), Vector2(44, -76)], "width": 7.0},
	{"points": [Vector2(100, -70), Vector2(108, -72)], "width": 7.0},
	{"points": [Vector2(10, -52), Vector2(16, -56)], "width": 6.0},
	{"points": [Vector2(92, 40), Vector2(100, 44)], "width": 8.0},
	{"points": [Vector2(126, 30), Vector2(134, 26)], "width": 8.0},
	{"points": [Vector2(160, 60), Vector2(168, 64)], "width": 7.0},
	{"points": [Vector2(132, 4), Vector2(140, 0)], "width": 7.0},
	{"points": [Vector2(104, -24), Vector2(112, -28)], "width": 7.0},
	{"points": [Vector2(118, 60), Vector2(126, 64)], "width": 7.0},
	{"points": [Vector2(146, -50), Vector2(154, -54)], "width": 8.0},
	{"points": [Vector2(176, -26), Vector2(184, -30)], "width": 8.0},
	{"points": [Vector2(196, 10), Vector2(202, 14)], "width": 7.0},
	{"points": [Vector2(172, -74), Vector2(180, -72)], "width": 7.0},
	{"points": [Vector2(198, -40), Vector2(204, -46)], "width": 7.0},
	{"points": [Vector2(130, -60), Vector2(136, -56)], "width": 6.0},
]
const PATHS: Array[Dictionary] = [
	{
		"points":
		[Vector2(33, 11), Vector2(44, 14), Vector2(52, 22), Vector2(56, 32), Vector2(58, 38)],
		# The Harbor Road: Lampwick -> Wickford.
		"width": 2.0
	},
	# From the plot for sale to the road.
	{"points": [Vector2(44.5, 4), Vector2(44, 13)], "width": 1.4},
	{
		"points":
		[Vector2(17, -1), Vector2(19, -12), Vector2(28, -22), Vector2(40, -30), Vector2(50, -38)],
		# North out of town, into the Mothwood.
		"width": 1.8
	},
	# Silkhollow -> the Pale Mother.
	{
		"points": [Vector2(50, -38), Vector2(42, -50), Vector2(32, -58), Vector2(26, -60)],
		"width": 1.5
	},
	# From the crater's edge to Noonfall's door.
	{"points": [Vector2(142, 48), Vector2(146, 47), Vector2(148, 45)], "width": 1.3},
	# Off the Silkhollow road, up to the Chrysalis.
	{"points": [Vector2(35, -56), Vector2(36, -61), Vector2(36, -66)], "width": 1.3},
	{
		"points":
		[Vector2(58, 38), Vector2(44, 48), Vector2(28, 50), Vector2(14, 56), Vector2(6, 60)],
		# Wickford -> along the shore to the Cold Light.
		"width": 1.6
	},
	{
		"points":
		[Vector2(58, 38), Vector2(72, 34), Vector2(86, 28), Vector2(100, 22), Vector2(110, 16)],
		# Wickford -> the Shatterfields.
		"width": 1.9
	},
	{
		"points":
		[
			# Silkhollow -> through the wood to Glazemouth.
			Vector2(50, -38),
			Vector2(64, -34),
			Vector2(80, -26),
			Vector2(94, -14),
			Vector2(104, 2),
			Vector2(110, 16)
		],
		"width": 1.7
	},
	# Glazemouth -> Where the Sun Fell.
	{
		"points": [Vector2(110, 16), Vector2(122, 30), Vector2(132, 42), Vector2(142, 48)],
		"width": 1.6
	},
	{
		"points":
		[
			# Glazemouth -> into the Quiet.
			Vector2(110, 16),
			Vector2(126, 4),
			Vector2(140, -10),
			Vector2(152, -22),
			Vector2(160, -30)
		],
		"width": 1.8
	},
	# Hushby -> the Unrung Bell.
	{
		"points": [Vector2(160, -30), Vector2(172, -20), Vector2(184, -14), Vector2(190, -10)],
		"width": 1.5
	},
	# Hushby -> the Last Lantern.
	{
		"points": [Vector2(160, -30), Vector2(156, -44), Vector2(152, -56), Vector2(150, -60)],
		"width": 1.5
	},
]
## The quay.
const PIERS: Array[Rect2i] = [Rect2i(-22, 9, 33, 3)]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(-15, 9), "title": "The Last Evening"}
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_dusk"],
	# Lampwick, around the Kept Flame.
	[Vector2i(17, 12), &"great_lantern"],
	[Vector2i(6, 6), &"house_lamp"],
	[Vector2i(12, 4), &"house_wickstone"],
	[Vector2i(23, 4), &"house_lamp"],
	[Vector2i(30, 6), &"house_wickstone"],
	[Vector2i(4, 19), &"house_wickstone"],
	[Vector2i(11, 20), &"house_lamp"],
	[Vector2i(23, 20), &"house_wickstone"],
	[Vector2i(30, 18), &"house_lamp"],
	[Vector2i(10, 8), &"stall_lamp"],
	[Vector2i(19, 4), &"lamppost"],
	# Wickford, the shore village, where the lamplighters train.
	[Vector2i(51, 35), &"house_lamp"],
	[Vector2i(62, 32), &"house_wickstone"],
	[Vector2i(54, 48), &"house_wickstone"],
	[Vector2i(65, 46), &"house_lamp"],
	[Vector2i(59, 29), &"lamppost"],
	# The Cold Light: the lighthouse with nothing to show.
	[Vector2i(4, 64), &"dead_lighthouse"],
	# Silkhollow, spun among the moth trees.
	[Vector2i(42, -39), &"house_cocoon"],
	[Vector2i(58, -45), &"house_cocoon"],
	[Vector2i(48, -29), &"house_cocoon"],
	[Vector2i(56, -31), &"house_cocoon"],
	[Vector2i(53, -47), &"lamppost"],
	# The Pale Mother.
	[Vector2i(24, -63), &"pale_mother"],
	# Glazemouth, on the edge of the glass.
	[Vector2i(102, 12), &"house_wickstone"],
	[Vector2i(115, 6), &"house_wickstone"],
	[Vector2i(100, 16), &"house_lamp"],
	[Vector2i(120, 20), &"house_lamp"],
	[Vector2i(112, 8), &"lamppost"],
	# Where the Sun Fell.
	[Vector2i(146, 54), &"sun_crater"],
	# Hushby, where nobody talks above a whisper.
	[Vector2i(153, -33), &"house_wickstone"],
	[Vector2i(167, -33), &"house_lamp"],
	[Vector2i(150, -27), &"house_lamp"],
	[Vector2i(163, -20), &"house_wickstone"],
	[Vector2i(161, -39), &"lamppost"],
	# The Unrung Bell.
	[Vector2i(190, -6), &"unrung_bell"],
	# The Last Lantern.
	[Vector2i(150, -63), &"last_lantern"],
]
const PONDS: Array[Array] = [
	# Still water. Nothing stirs it.
	[Vector2(26, 38), Vector2(6, 4)],
	[Vector2(84, -40), Vector2(7, 4)],
	[Vector2(70, -70), Vector2(6, 4)],
	[Vector2(112, 44), Vector2(6, 4)],
	[Vector2(176, -48), Vector2(7, 4)],
	[Vector2(196, -28), Vector2(6, 4)],
	[Vector2(6, -46), Vector2(6, 4)],
	[Vector2(150, 30), Vector2(6, 4)],
]
const CREEKS: Array[Dictionary] = []
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(38, -7)
const OUTCROPS: Array[Array] = [
	[Vector2(35, 35), Vector2(3.5, 3)],
	[Vector2(-1, -37), Vector2(3.5, 3)],
	[Vector2(86, 62), Vector2(3.5, 3)],
	[Vector2(-2, 60), Vector2(3.5, 3)],
	[Vector2(51, 66), Vector2(3.5, 3)],
	[Vector2(57, 14), Vector2(3.5, 3)],
	[Vector2(18, -26), Vector2(3.5, 3)],
	[Vector2(104, -79), Vector2(3.5, 3)],
	[Vector2(38, -81), Vector2(3.5, 3)],
	[Vector2(88, -26), Vector2(3.5, 3)],
	[Vector2(53, 1), Vector2(3.5, 3)],
	[Vector2(70, -63), Vector2(3.5, 3)],
	[Vector2(94, 31), Vector2(3.5, 3)],
	[Vector2(178, 60), Vector2(3.5, 3)],
	[Vector2(118, -34), Vector2(3.5, 3)],
	[Vector2(146, 16), Vector2(3.5, 3)],
	[Vector2(132, 60), Vector2(3.5, 3)],
	[Vector2(84, -9), Vector2(3.5, 3)],
	[Vector2(157, -4), Vector2(3.5, 3)],
	[Vector2(138, -80), Vector2(3.5, 3)],
	[Vector2(200, 56), Vector2(3.5, 3)],
	[Vector2(200, -55), Vector2(3.5, 3)],
	[Vector2(210, 0), Vector2(3.5, 3)],
	[Vector2(135, -39), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(36, 9),
	Vector2i(20, -3),
	Vector2i(54, 30),
	Vector2i(48, -34),
	Vector2i(106, 24),
	Vector2i(150, -24)
]
## The Chrysalis is under the Mothwood's roots, north of the Silkhollow road; Noonfall is the
## crater beside Where the Sun Fell; the raid, the Last Lantern, is the tower at the north
## point.
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "ChrysalisEntrance",
		"cell": Vector2i(36, -68),
		"scene": "res://src/world/dungeons/chrysalis.tscn",
		"spawn": "FromHub",
		"outside": "FromChrysalis",
		"title": "Chrysalis",
		"cave": &"cave_roots",
	},
	{
		"name": "NoonfallEntrance",
		"cell": Vector2i(148, 43),
		"scene": "res://src/world/dungeons/noonfall.tscn",
		"spawn": "FromHub",
		"outside": "FromNoonfall",
		"title": "Noonfall",
		"cave": &"cave_obsidian",
	},
	{
		"name": "LanternEntrance",
		"cell": Vector2i(150, -63),
		"scene": "res://src/world/dungeons/lantern.tscn",
		"spawn": "FromHub",
		"outside": "FromLantern",
		"title": "Last Lantern",
		"house": &"last_lantern",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"lampwick", "cell": Vector2i(22, 14), "title": "Lampwick Waystone", "known": true},
	{"id": &"wickford", "cell": Vector2i(61, 41), "title": "Wickford Waystone"},
	{"id": &"cold_light", "cell": Vector2i(10, 58), "title": "Cold Light Waystone"},
	{"id": &"silkhollow", "cell": Vector2i(49, -36), "title": "Silkhollow Waystone"},
	{"id": &"pale_mother", "cell": Vector2i(30, -57), "title": "Pale Mother Waystone"},
	{"id": &"glazemouth", "cell": Vector2i(115, 17), "title": "Glazemouth Waystone"},
	{"id": &"sun_crater", "cell": Vector2i(138, 47), "title": "Sunfall Waystone"},
	{"id": &"hushby", "cell": Vector2i(163, -27), "title": "Hushby Waystone"},
	{"id": &"unrung_bell", "cell": Vector2i(184, -11), "title": "Unrung Bell Waystone"},
	{"id": &"last_lantern", "cell": Vector2i(154, -56), "title": "Last Lantern Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"lampwick_quay", "cell": Vector2i(2, 10), "title": "Lampwick"},
	{"id": &"kept_flame", "cell": Vector2i(17, 9), "title": "The Kept Flame"},
	{"id": &"wickford", "cell": Vector2i(58, 40), "title": "Wickford"},
	{"id": &"cold_light", "cell": Vector2i(6, 60), "title": "The Cold Light"},
	{"id": &"silkhollow", "cell": Vector2i(52, -40), "title": "Silkhollow"},
	{"id": &"pale_mother", "cell": Vector2i(26, -60), "title": "The Pale Mother"},
	{"id": &"glazemouth", "cell": Vector2i(112, 14), "title": "Glazemouth"},
	{"id": &"sun_crater", "cell": Vector2i(142, 48), "title": "Where the Sun Fell"},
	{"id": &"hushby", "cell": Vector2i(160, -30), "title": "Hushby"},
	{"id": &"unrung_bell", "cell": Vector2i(190, -10), "title": "The Unrung Bell"},
	{"id": &"last_lantern", "cell": Vector2i(150, -60), "title": "The Last Lantern"},
]
const PROPS: Array[Array] = [
	# Lampwick.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(33, 21), WICKTREE],
	[Vector2i(2, 15), WICKTREE],
	[Vector2i(26, 13), CANDLECAIRN],
	[Vector2i(8, 14), DUSKSTONE],
	# Wickford.
	[Vector2i(56, 42), CAMPFIRE],
	[Vector2i(53, 44), LOG],
	[Vector2i(47, 40), CANDLECAIRN],
	[Vector2i(69, 40), DUSKSTONE],
	# Silkhollow.
	[Vector2i(51, -40), CAMPFIRE],
	[Vector2i(47, -39), LOG],
	[Vector2i(40, -37), COCOON],
	[Vector2i(64, -40), COCOON],
	# Glazemouth.
	[Vector2i(107, 14), CAMPFIRE],
	[Vector2i(105, 15), LOG],
	[Vector2i(124, 14), SUNSHARD],
	[Vector2i(99, 14), GLASSSTONE],
	# Hushby.
	[Vector2i(156, -29), CAMPFIRE],
	[Vector2i(154, -28), LOG],
	[Vector2i(147, -29), STILLBELL],
	[Vector2i(172, -28), DEADLAMP],
	# Around the landmarks.
	[Vector2i(14, 63), CANDLECAIRN],
	[Vector2i(36, -62), COCOON],
	[Vector2i(132, 52), SUNSHARD],
	[Vector2i(160, 52), SUNSHARD],
	[Vector2i(198, -4), STILLBELL],
	[Vector2i(142, -60), DEADLAMP],
	[Vector2i(160, -62), DEADLAMP],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const LAMP: Color = Color(1.0, 0.82, 0.5)
const MOTH: Color = Color(0.8, 0.82, 1.0)
const SUN: Color = Color(1.0, 0.62, 0.25)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(56, 42), 80, FIRE],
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
	[Vector2i(19, 0), 96, LAMP],
	[Vector2i(51, 34), 56, WINDOW],
	[Vector2i(62, 31), 56, WINDOW],
	[Vector2i(54, 47), 56, WINDOW],
	[Vector2i(65, 45), 56, WINDOW],
	[Vector2i(59, 25), 96, LAMP],
	[Vector2i(42, -40), 56, WINDOW],
	[Vector2i(58, -46), 56, WINDOW],
	[Vector2i(48, -30), 56, WINDOW],
	[Vector2i(56, -32), 56, WINDOW],
	[Vector2i(53, -51), 96, LAMP],
	[Vector2i(102, 11), 56, WINDOW],
	[Vector2i(115, 5), 56, WINDOW],
	[Vector2i(100, 15), 56, WINDOW],
	[Vector2i(120, 19), 56, WINDOW],
	[Vector2i(112, 4), 96, LAMP],
	[Vector2i(153, -34), 56, WINDOW],
	[Vector2i(167, -34), 56, WINDOW],
	[Vector2i(150, -28), 56, WINDOW],
	[Vector2i(163, -21), 56, WINDOW],
	[Vector2i(161, -43), 96, LAMP],
	[Vector2i(17, 8), 150, LAMP],
	[Vector2i(24, -66), 130, MOTH],
	[Vector2i(146, 49), 150, SUN],
	[Vector2i(132, 52), 56, SUN],
	[Vector2i(160, 52), 56, SUN],
	[Vector2i(124, 14), 56, SUN],
	[Vector2i(26, 13), 48, FIRE],
	[Vector2i(47, 40), 48, FIRE],
	[Vector2i(14, 63), 48, FIRE],
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15), Vector2i(56, 42), Vector2i(51, -40), Vector2i(107, 14), Vector2i(156, -29)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_cod", "sea", 2, Rect2i(-30, -30, 30, 60)],
	[&"fish_lampfish", "sea", 4, Rect2i(-34, 24, 40, 56)],
	[&"fish_glasseel", "sea", 3, Rect2i(140, 74, 60, 24)],
	[&"fish_lampfish", "fresh", 2, Rect2i(17, 31, 18, 14)],
	[&"fish_mothcarp", "fresh", 2, Rect2i(74, -47, 20, 14)],
	[&"fish_mothcarp", "fresh", 2, Rect2i(61, -77, 18, 14)],
	[&"fish_glasseel", "fresh", 2, Rect2i(103, 37, 18, 14)],
	[&"fish_stillfin", "fresh", 2, Rect2i(166, -55, 20, 14)],
	[&"fish_stillfin", "fresh", 2, Rect2i(187, -35, 18, 14)],
	[&"fish_mothcarp", "fresh", 2, Rect2i(-3, -53, 18, 14)],
	[&"fish_glasseel", "fresh", 2, Rect2i(141, 23, 18, 14)],
]
const GATHER: Array[Array] = [
	# The Lanternless Shore: lampwort, and the silver the tide leaves.
	[Vector2i(40, 37), &"lampwort"],
	[Vector2i(-3, -41), &"lampwort"],
	[Vector2i(88, 65), &"lampwort"],
	[Vector2i(-5, 62), &"lampwort"],
	[Vector2i(5, 27), &"lampwort"],
	[Vector2i(52, 71), &"lampwort"],
	[Vector2i(13, -9), &"lampwort"],
	[Vector2i(50, 7), &"lampwort"],
	[Vector2i(73, 40), &"lampwort"],
	[Vector2i(39, 23), &"kingsilver_vein"],
	[Vector2i(1, -40), &"tideiron_vein"],
	[Vector2i(84, 69), &"kingsilver_vein"],
	[Vector2i(-2, 65), &"tideiron_vein"],
	[Vector2i(47, 60), &"kingsilver_vein"],
	[Vector2i(-3, 31), &"tideiron_vein"],
	# The Mothwood: moth orchids in the shade; tideiron under the roots.
	[Vector2i(19, -22), &"moth_orchid"],
	[Vector2i(115, -63), &"moth_orchid"],
	[Vector2i(44, -83), &"moth_orchid"],
	[Vector2i(72, -18), &"moth_orchid"],
	[Vector2i(8, -60), &"moth_orchid"],
	[Vector2i(77, -64), &"moth_orchid"],
	[Vector2i(100, -34), &"moth_orchid"],
	[Vector2i(37, -47), &"moth_orchid"],
	[Vector2i(45, -11), &"moth_orchid"],
	[Vector2i(21, -30), &"tideiron_vein"],
	[Vector2i(113, -60), &"kingsilver_vein"],
	[Vector2i(55, -82), &"tideiron_vein"],
	[Vector2i(72, -24), &"kingsilver_vein"],
	[Vector2i(17, -69), &"tideiron_vein"],
	[Vector2i(81, -55), &"kingsilver_vein"],
	# The Shatterfields: sunsplinter among the glass; nadir where it went deep.
	[Vector2i(87, 21), &"sunsplinter"],
	[Vector2i(179, 64), &"sunsplinter"],
	[Vector2i(149, -5), &"sunsplinter"],
	[Vector2i(120, 69), &"sunsplinter"],
	[Vector2i(108, -18), &"sunsplinter"],
	[Vector2i(147, 37), &"sunsplinter"],
	[Vector2i(88, 55), &"sunsplinter"],
	[Vector2i(115, 37), &"sunsplinter"],
	[Vector2i(78, -9), &"sunsplinter"],
	[Vector2i(85, 36), &"tideiron_vein"],
	[Vector2i(177, 68), &"nadir_vein"],
	[Vector2i(122, -35), &"tideiron_vein"],
	[Vector2i(143, 20), &"nadir_vein"],
	[Vector2i(81, -11), &"tideiron_vein"],
	[Vector2i(115, 70), &"nadir_vein"],
	# The Quiet: mutecaps, and nadir.
	[Vector2i(143, -25), &"mutecap"],
	[Vector2i(193, 62), &"mutecap"],
	[Vector2i(204, -2), &"mutecap"],
	[Vector2i(192, -65), &"mutecap"],
	[Vector2i(121, -76), &"mutecap"],
	[Vector2i(166, 24), &"mutecap"],
	[Vector2i(157, -72), &"mutecap"],
	[Vector2i(206, -35), &"mutecap"],
	[Vector2i(172, -9), &"mutecap"],
	[Vector2i(133, -28), &"nadir_vein"],
	[Vector2i(197, 59), &"nadir_vein"],
	[Vector2i(205, -14), &"nadir_vein"],
	[Vector2i(178, -65), &"nadir_vein"],
	[Vector2i(162, 15), &"nadir_vein"],
	[Vector2i(125, -77), &"nadir_vein"],
]

const CAMPS: Array[Dictionary] = [
	# The Lanternless Shore (22–25).
	{"cell": Vector2i(33, 30), "members": [&"wickwalker"], "level": 22},
	{"cell": Vector2i(39, 54), "members": [&"wickwalker"], "level": 22},
	{"cell": Vector2i(16, 31), "members": [&"wickwalker", &"wickwalker"], "level": 22},
	{"cell": Vector2i(55, 9), "members": [&"wickwalker", &"wickwalker"], "level": 22},
	{"cell": Vector2i(57, 56), "members": [&"saltghast", &"wickwalker"], "level": 22},
	{"cell": Vector2i(20, 59), "members": [&"saltghast", &"wickwalker"], "level": 23},
	{"cell": Vector2i(7, 45), "members": [&"saltghast", &"saltghast"], "level": 23},
	{"cell": Vector2i(28, -5), "members": [&"saltghast", &"saltghast"], "level": 23},
	{"cell": Vector2i(47, 69), "members": [&"dimmer", &"wickwalker"], "level": 23},
	{"cell": Vector2i(74, 51), "members": [&"dimmer", &"wickwalker"], "level": 24},
	{"cell": Vector2i(0, 27), "members": [&"dimmer", &"saltghast"], "level": 24},
	{"cell": Vector2i(80, 24), "members": [&"dimmer", &"saltghast"], "level": 24},
	{"cell": Vector2i(8, -5), "members": [&"wickwalker", &"saltghast", &"wickwalker"], "level": 24},
	{
		"cell": Vector2i(67, 69),
		"members": [&"wickwalker", &"saltghast", &"wickwalker"],
		"level": 24
	},
	{"cell": Vector2i(-9, 59), "members": [&"dimmer", &"wickwalker", &"saltghast"], "level": 25},
	{"cell": Vector2i(89, 70), "members": [&"dimmer", &"wickwalker", &"saltghast"], "level": 25},
	{"cell": Vector2i(10, -28), "members": [&"dimmer", &"saltghast", &"saltghast"], "level": 25},
	{"cell": Vector2i(-3, -46), "members": [&"dimmer", &"saltghast", &"saltghast"], "level": 25},
	# The Mothwood (25–28).
	{"cell": Vector2i(23, -25), "members": [&"pale_stag"], "level": 25},
	{"cell": Vector2i(31, -10), "members": [&"pale_stag"], "level": 25},
	{"cell": Vector2i(25, -47), "members": [&"pale_stag", &"pale_stag"], "level": 25},
	{"cell": Vector2i(49, -17), "members": [&"pale_stag", &"pale_stag"], "level": 25},
	{"cell": Vector2i(46, -53), "members": [&"dustmoth", &"pale_stag"], "level": 25},
	{"cell": Vector2i(12, -64), "members": [&"dustmoth", &"pale_stag"], "level": 26},
	{"cell": Vector2i(61, 0), "members": [&"dustmoth", &"dustmoth"], "level": 26},
	{"cell": Vector2i(68, -40), "members": [&"dustmoth", &"dustmoth"], "level": 26},
	{"cell": Vector2i(76, -21), "members": [&"cocoon_widow", &"pale_stag"], "level": 26},
	{"cell": Vector2i(54, -68), "members": [&"cocoon_widow", &"pale_stag"], "level": 27},
	{"cell": Vector2i(29, -77), "members": [&"cocoon_widow", &"dustmoth"], "level": 27},
	{"cell": Vector2i(77, -59), "members": [&"cocoon_widow", &"dustmoth"], "level": 27},
	{"cell": Vector2i(49, -84), "members": [&"pale_stag", &"dustmoth", &"pale_stag"], "level": 27},
	{"cell": Vector2i(68, -77), "members": [&"pale_stag", &"dustmoth", &"pale_stag"], "level": 27},
	{
		"cell": Vector2i(103, -38),
		"members": [&"cocoon_widow", &"pale_stag", &"dustmoth"],
		"level": 28
	},
	{
		"cell": Vector2i(97, -57),
		"members": [&"cocoon_widow", &"pale_stag", &"dustmoth"],
		"level": 28
	},
	{
		"cell": Vector2i(91, -82),
		"members": [&"cocoon_widow", &"dustmoth", &"dustmoth"],
		"level": 28
	},
	{
		"cell": Vector2i(114, -68),
		"members": [&"cocoon_widow", &"dustmoth", &"dustmoth"],
		"level": 28
	},
	# The Shatterfields (28–31).
	{"cell": Vector2i(89, 33), "members": [&"shardling"], "level": 28},
	{"cell": Vector2i(71, 23), "members": [&"shardling"], "level": 28},
	{"cell": Vector2i(109, 26), "members": [&"shardling", &"shardling"], "level": 28},
	{"cell": Vector2i(96, 6), "members": [&"shardling", &"shardling"], "level": 28},
	{"cell": Vector2i(67, 3), "members": [&"prism_eye", &"shardling"], "level": 28},
	{"cell": Vector2i(121, 44), "members": [&"prism_eye", &"shardling"], "level": 29},
	{"cell": Vector2i(95, 67), "members": [&"prism_eye", &"prism_eye"], "level": 29},
	{"cell": Vector2i(128, 16), "members": [&"prism_eye", &"prism_eye"], "level": 29},
	{"cell": Vector2i(78, -15), "members": [&"glassblower", &"shardling"], "level": 29},
	{"cell": Vector2i(117, -5), "members": [&"glassblower", &"shardling"], "level": 30},
	{"cell": Vector2i(97, -22), "members": [&"glassblower", &"prism_eye"], "level": 30},
	{"cell": Vector2i(129, 71), "members": [&"glassblower", &"prism_eye"], "level": 30},
	{"cell": Vector2i(150, 13), "members": [&"sunfall_golem"], "level": 30},
	{"cell": Vector2i(127, -27), "members": [&"sunfall_golem"], "level": 30},
	{
		"cell": Vector2i(159, 33),
		"members": [&"glassblower", &"shardling", &"prism_eye"],
		"level": 31
	},
	{
		"cell": Vector2i(152, -9),
		"members": [&"glassblower", &"shardling", &"prism_eye"],
		"level": 31
	},
	{
		"cell": Vector2i(155, 65),
		"members": [&"sunfall_golem", &"shardling", &"prism_eye"],
		"level": 31
	},
	{
		"cell": Vector2i(182, 68),
		"members": [&"sunfall_golem", &"shardling", &"prism_eye"],
		"level": 31
	},
	# The Quiet (30–32).
	{"cell": Vector2i(138, -26), "members": [&"hush"], "level": 30},
	{"cell": Vector2i(156, -13), "members": [&"hush"], "level": 30},
	{"cell": Vector2i(151, -42), "members": [&"hush", &"hush"], "level": 30},
	{"cell": Vector2i(162, 20), "members": [&"hush", &"hush"], "level": 30},
	{"cell": Vector2i(178, -5), "members": [&"unbell", &"hush"], "level": 30},
	{"cell": Vector2i(132, -50), "members": [&"unbell", &"hush"], "level": 30},
	{"cell": Vector2i(177, -35), "members": [&"unbell", &"unbell"], "level": 31},
	{"cell": Vector2i(107, -49), "members": [&"unbell", &"unbell"], "level": 31},
	{"cell": Vector2i(186, 17), "members": [&"mute_choir", &"hush"], "level": 31},
	{"cell": Vector2i(193, -21), "members": [&"mute_choir", &"hush"], "level": 31},
	{"cell": Vector2i(160, -67), "members": [&"mute_choir", &"unbell"], "level": 31},
	{"cell": Vector2i(179, 41), "members": [&"mute_choir", &"unbell"], "level": 31},
	{"cell": Vector2i(133, -79), "members": [&"hush", &"unbell", &"hush"], "level": 32},
	{"cell": Vector2i(208, -5), "members": [&"hush", &"unbell", &"hush"], "level": 32},
	{"cell": Vector2i(208, -40), "members": [&"mute_choir", &"hush", &"unbell"], "level": 32},
	{"cell": Vector2i(189, -69), "members": [&"mute_choir", &"hush", &"unbell"], "level": 32},
	{"cell": Vector2i(204, 32), "members": [&"mute_choir", &"unbell", &"unbell"], "level": 32},
	{"cell": Vector2i(188, 66), "members": [&"mute_choir", &"unbell", &"unbell"], "level": 32},
	# Out at night only.
	{
		"cell": Vector2i(52, 56),
		"members": [&"dimmer", &"dimmer", &"saltghast"],
		"level": 24,
		"night": true
	},
	{
		"cell": Vector2i(82, -62),
		"members": [&"cocoon_widow", &"cocoon_widow", &"dustmoth"],
		"level": 27,
		"night": true
	},
	{
		"cell": Vector2i(152, 48),
		"members": [&"glassblower", &"glassblower", &"prism_eye"],
		"level": 30,
		"night": true
	},
	{
		"cell": Vector2i(197, -11),
		"members": [&"mute_choir", &"mute_choir", &"unbell"],
		"level": 31,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(36, 50),
		"route": [Vector2i(28, 48), Vector2i(36, 50), Vector2i(42, 48)],
		"members": [&"wickwalker", &"saltghast"],
		"level": 23
	},
	{
		"cell": Vector2i(66, -33),
		"route": [Vector2i(60, -36), Vector2i(66, -33), Vector2i(72, -30)],
		"members": [&"pale_stag", &"dustmoth"],
		"level": 26
	},
	{
		"cell": Vector2i(121, 29),
		"route": [Vector2i(116, 24), Vector2i(121, 29), Vector2i(126, 34)],
		"members": [&"shardling", &"prism_eye"],
		"level": 29
	},
	{
		"cell": Vector2i(137, -7),
		"route": [Vector2i(132, -2), Vector2i(137, -7), Vector2i(142, -12)],
		"members": [&"hush", &"unbell"],
		"level": 31
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"wickwalker": "res://src/entities/enemies/wickwalker.tscn",
	&"saltghast": "res://src/entities/enemies/saltghast.tscn",
	&"dimmer": "res://src/entities/enemies/dimmer.tscn",
	&"pale_stag": "res://src/entities/enemies/pale_stag.tscn",
	&"dustmoth": "res://src/entities/enemies/dustmoth.tscn",
	&"cocoon_widow": "res://src/entities/enemies/cocoon_widow.tscn",
	&"shardling": "res://src/entities/enemies/shardling.tscn",
	&"prism_eye": "res://src/entities/enemies/prism_eye.tscn",
	&"glassblower": "res://src/entities/enemies/glassblower.tscn",
	&"sunfall_golem": "res://src/entities/enemies/sunfall_golem.tscn",
	&"hush": "res://src/entities/enemies/hush.tscn",
	&"unbell": "res://src/entities/enemies/unbell.tscn",
	&"mute_choir": "res://src/entities/enemies/mute_choir.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(13, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromChrysalis": Vector2(36, -65),
	"FromNoonfall": Vector2(148, 46),
	"FromLantern": Vector2(150, -61),
}
const NPCS: Array[Dictionary] = Folk.NPCS
const PLAYER_START: Vector2 = Vector2(216, 184)
