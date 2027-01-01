extends RefCounted
## The Skyfold's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): levels 32-50.
## Long ago a wind came up from under the sea and never stopped; it folded the land up into
## the sky, and it holds it there still, in pieces. People came up after it on kites. Same
## constants as world_layout.gd, which explains them, and MORE_COASTS (the other islands; COAST
## is the first) and SEA_ROW (open sky instead of sea). Kitewharf is at (0, 0)-(33, 21), on the
## lowest island, moored to the sea floor by the Tether.
##
## Regions, one per island: the Kite Isles (32-35) around the town, turf and kites; the Cloud
## Gardens (35-38) north over the long bridge, orchards growing on cloud; the Tempest Stair
## (39-42) east, rock steps in the weather; Zenith (43-46) high in the north-east, gold in the
## sun that never sets up there; the Open Blue (47-50) in the south-east, the last islands
## before there is nothing. Rope bridges (PIERS) join them. Camps and gathering spots were
## placed by .tmp/sky1/gen_layout.py, by rule; move them here by hand if they need it.

const SEED: int = 151
const MAP_PATH: String = "res://src/world/overworld/skyfold_map.tscn"
const Folk = preload("res://tools/content/sky_folk.gd")
const TOWN: GDScript = preload("res://tools/content/kitewharf_painter.gd")
const SHOP: String = "res://data/shops/sky_merchant.tres"
const FORGE: String = "res://data/crafting/sky_forge.tres"
const CAULDRON: String = "res://data/crafting/sky_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/sky_workbench.tres"
const GROUND: String = "Turf"
const GROUND_ROW: int = 132
const PLATEAU: int = 135
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const CLOUDMOSS_ROW: int = 389
const STORMSLATE_ROW: int = 391
const GILDGRASS_ROW: int = 407
const CLOUDMOSS_PLATEAU_ROW: int = 390
const STORMSLATE_PLATEAU_ROW: int = 303
## Open sky under the islands (art_outdoor.gd SKY_ROW) where other lands have the sea.
const SEA_ROW: int = 277
## Map cells per pixel of its picture on the sea chart (world_minimap.gd; 4 elsewhere).
const CHART_CELL: int = 8

const GALEPINE: StringName = &"galepine"
const CLOUDTREE: StringName = &"cloudtree"
const STORMOAK: StringName = &"stormoak"
const GILTTREE: StringName = &"gilttree"
const BLUEBIRCH: StringName = &"bluebirch"
const WINDSTONE: StringName = &"windstone"
const KITEPOST: StringName = &"kitepost"
const CLOUDTUFT: StringName = &"cloudtuft"
const STORMSTONE: StringName = &"stormstone"
const SUNSPAR: StringName = &"sunspar"
const WINDPINE: StringName = &"galepine"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const KITE_STYLE: Dictionary = {
	"trees": [[GALEPINE, 3.0], [BLUEBIRCH, 0.6]],
	"tree_base": 0.025,
	"tree_grove": 0.32,
	"tree_edge": 0.28,
	"clutter": [[WINDSTONE, 0.01], [KITEPOST, 0.004], [LOG, 0.004]],
	"decor":
	[[&"kitegrass", 0.08], [&"windflower", 0.04], [&"featherfall", 0.025], [&"skystones", 0.02]],
}
const GARDEN_STYLE: Dictionary = {
	"trees": [[CLOUDTREE, 3.0], [GALEPINE, 0.6]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[CLOUDTUFT, 0.01], [WINDSTONE, 0.004], [STUMP, 0.003]],
	"decor": [[&"cloudclover", 0.08], [&"windflower", 0.04], [&"skystones", 0.02]],
	"water_decor": [[&"skylily", 0.04]],
	"grass_row": CLOUDMOSS_ROW,
	"plateau_row": CLOUDMOSS_PLATEAU_ROW,
}
const STAIR_STYLE: Dictionary = {
	"trees": [[STORMOAK, 3.0]],
	"tree_base": 0.022,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[STORMSTONE, 0.014], [STUMP, 0.004]],
	"decor": [[&"stormgrass", 0.07], [&"rainpebbles", 0.04], [&"skystones", 0.015]],
	"grass_row": STORMSLATE_ROW,
	"plateau_row": STORMSLATE_PLATEAU_ROW,
}
const ZENITH_STYLE: Dictionary = {
	"trees": [[GILTTREE, 3.0]],
	"tree_base": 0.025,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[SUNSPAR, 0.01], [WINDSTONE, 0.005]],
	"decor":
	[[&"giltblades", 0.08], [&"gildbloom", 0.05], [&"sunmotes", 0.03], [&"skystones", 0.015]],
	"grass_row": GILDGRASS_ROW,
	"plateau_row": CLOUDMOSS_PLATEAU_ROW,
}
const BLUE_STYLE: Dictionary = {
	"trees": [[BLUEBIRCH, 3.0], [CLOUDTREE, 0.8]],
	"tree_base": 0.02,
	"tree_grove": 0.3,
	"tree_edge": 0.26,
	"clutter": [[CLOUDTUFT, 0.012], [WINDSTONE, 0.004]],
	"decor":
	[[&"bluetuft", 0.08], [&"cloudclover", 0.04], [&"featherfall", 0.03], [&"skystones", 0.02]],
	"water_decor": [[&"skylily", 0.03]],
	"grass_row": CLOUDMOSS_ROW,
	"plateau_row": CLOUDMOSS_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"kitewharf",
		"name": "Kitewharf",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"kite_isles",
		"name": "The Kite Isles",
		"hearts":
		[Vector3(30, 14, 40), Vector3(46, 30, 30), Vector3(6, 36, 22), Vector3(50, -6, 22)],
		"label": Vector2i(30, 42),
		"levels": Vector2i(32, 35),
		"tint": Color(1.0, 1.0, 0.96),
		"fog": 0.0,
		"clouds": 1.0,
		"style": KITE_STYLE,
	},
	{
		"id": &"cloud_gardens",
		"name": "The Cloud Gardens",
		"hearts": [Vector3(40, -66, 36), Vector3(70, -62, 28), Vector3(10, -70, 24)],
		"label": Vector2i(40, -92),
		"levels": Vector2i(35, 38),
		"tint": Color(0.98, 0.97, 1.0),
		"fog": 0.22,
		"clouds": 1.0,
		"style": GARDEN_STYLE,
	},
	{
		"id": &"tempest_stair",
		"name": "The Tempest Stair",
		"hearts": [Vector3(124, 0, 40), Vector3(150, -12, 26), Vector3(110, 22, 24)],
		"label": Vector2i(126, 28),
		"levels": Vector2i(39, 42),
		"tint": Color(0.84, 0.88, 0.98),
		"fog": 0.12,
		"clouds": 1.0,
		"style": STAIR_STYLE,
	},
	{
		"id": &"zenith",
		"name": "Zenith",
		"hearts": [Vector3(160, -80, 38), Vector3(196, -80, 26), Vector3(126, -80, 24)],
		"label": Vector2i(160, -100),
		"levels": Vector2i(43, 46),
		"tint": Color(1.0, 0.97, 0.86),
		"fog": 0.0,
		"clouds": 1.0,
		"style": ZENITH_STYLE,
	},
	{
		"id": &"open_blue",
		"name": "The Open Blue",
		"hearts": [Vector3(166, 74, 38), Vector3(200, 74, 26), Vector3(136, 76, 24)],
		"label": Vector2i(166, 100),
		"levels": Vector2i(47, 50),
		"tint": Color(0.9, 0.95, 1.04),
		"fog": 0.18,
		"clouds": 1.0,
		"style": BLUE_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-40, -120, 280, 236)
const COAST: PackedVector2Array = [
	Vector2(-6, -10),
	Vector2(10, -16),
	Vector2(30, -14),
	Vector2(48, -20),
	Vector2(62, -10),
	Vector2(66, 6),
	Vector2(60, 22),
	Vector2(66, 36),
	Vector2(52, 48),
	Vector2(30, 44),
	Vector2(12, 50),
	Vector2(-4, 40),
	Vector2(-10, 26),
	Vector2(-6, 22),
	Vector2(-6, 0),
]
const MORE_COASTS: Array[PackedVector2Array] = [
	[
		Vector2(-4, -40),
		Vector2(14, -36),
		Vector2(36, -38),
		Vector2(58, -34),
		Vector2(80, -40),
		Vector2(92, -56),
		Vector2(86, -78),
		Vector2(66, -92),
		Vector2(40, -96),
		Vector2(16, -90),
		Vector2(-2, -78),
		Vector2(-10, -58)
	],
	[
		Vector2(80, 2),
		Vector2(84, -20),
		Vector2(100, -30),
		Vector2(124, -26),
		Vector2(146, -34),
		Vector2(164, -20),
		Vector2(170, 4),
		Vector2(162, 26),
		Vector2(140, 34),
		Vector2(116, 30),
		Vector2(96, 36),
		Vector2(84, 22)
	],
	[
		Vector2(142, -50),
		Vector2(112, -56),
		Vector2(108, -76),
		Vector2(124, -96),
		Vector2(150, -104),
		Vector2(176, -98),
		Vector2(200, -104),
		Vector2(216, -88),
		Vector2(212, -66),
		Vector2(194, -54),
		Vector2(168, -58)
	],
	[
		Vector2(120, 52),
		Vector2(142, 46),
		Vector2(168, 52),
		Vector2(190, 44),
		Vector2(212, 56),
		Vector2(216, 78),
		Vector2(200, 94),
		Vector2(176, 98),
		Vector2(150, 104),
		Vector2(128, 96),
		Vector2(116, 78)
	],
]
const ISLANDS: Array[Array] = [
	# Rocks too small to live on, adrift.
	[Vector2(-28, 40), Vector2(4, 3)],
	[Vector2(-26, -30), Vector2(4, 3)],
	[Vector2(104, -44), Vector2(4, 3)],
	[Vector2(230, 30), Vector2(5, 4)],
	[Vector2(100, 92), Vector2(5, 3)],
	[Vector2(230, 96), Vector2(4, 3)],
	[Vector2(110, -110), Vector2(4, 3)],
]
const RANGES: Array[Dictionary] = [
	{"points": [Vector2(54, -4), Vector2(58, 6)], "width": 5.0},
	{"points": [Vector2(6, 40), Vector2(14, 44)], "width": 5.0},
	{"points": [Vector2(26, -80), Vector2(36, -84)], "width": 6.0},
	{"points": [Vector2(70, -74), Vector2(78, -70)], "width": 6.0},
	{"points": [Vector2(6, -60), Vector2(10, -66)], "width": 5.0},
	{"points": [Vector2(98, -14), Vector2(108, -18)], "width": 7.0},
	{"points": [Vector2(124, -14), Vector2(136, -18)], "width": 7.0},
	{"points": [Vector2(148, 0), Vector2(156, -4)], "width": 7.0},
	{"points": [Vector2(118, 20), Vector2(128, 16)], "width": 6.0},
	{"points": [Vector2(144, 18), Vector2(152, 14)], "width": 6.0},
	{"points": [Vector2(144, -92), Vector2(154, -94)], "width": 7.0},
	{"points": [Vector2(186, -90), Vector2(194, -86)], "width": 7.0},
	{"points": [Vector2(124, -66), Vector2(130, -70)], "width": 6.0},
	{"points": [Vector2(178, 84), Vector2(188, 88)], "width": 6.0},
	{"points": [Vector2(196, 60), Vector2(204, 64)], "width": 5.0},
]
const PATHS: Array[Dictionary] = [
	# The Line Road: Kitewharf -> Tailwind.
	{"points": [Vector2(33, 11), Vector2(42, 14), Vector2(48, 22), Vector2(48, 26)], "width": 2.0},
	# From the plot for sale to the road.
	{"points": [Vector2(42.5, 6), Vector2(42.5, 9.5)], "width": 1.4, "straight": true},
	# Out of town north, to the long bridge.
	{"points": [Vector2(17, -1), Vector2(22, -8), Vector2(29, -14)], "width": 1.8},
	# Over the long bridge to the Cloud Gardens.
	{"points": [Vector2(29, -14), Vector2(29, -37)], "width": 1.8, "straight": true},
	# Up through the orchards to Cloudrest.
	{
		"points": [Vector2(29, -37), Vector2(34, -48), Vector2(40, -58), Vector2(44, -62)],
		"width": 1.8
	},
	# The east road, to the Stair bridge.
	{"points": [Vector2(33, 10), Vector2(50, 8), Vector2(64, 8)], "width": 1.9},
	# Over the Stair bridge.
	{"points": [Vector2(64, 8), Vector2(84, 8)], "width": 1.8, "straight": true},
	# On to Rodholm, on the first step.
	{"points": [Vector2(84, 8), Vector2(100, 8), Vector2(116, 8)], "width": 1.9},
	# Rodholm -> up the steps to the Zenith bridge.
	{
		"points": [Vector2(120, 4), Vector2(132, -8), Vector2(142, -20), Vector2(151, -33)],
		"width": 1.8
	},
	# Round to the Rod's door: the Stormloft.
	{
		"points": [Vector2(146, -8), Vector2(152, -8), Vector2(156, -9)],
		"width": 1.4,
		"straight": true
	},
	# Over the Zenith bridge.
	{"points": [Vector2(151, -33), Vector2(151, -53)], "width": 1.8, "straight": true},
	# Up to Sunstep.
	{"points": [Vector2(151, -53), Vector2(156, -68), Vector2(160, -78)], "width": 1.7},
	# From Sunstep to the Zenith Gate, where the sunwardens stand.
	{
		"points":
		[
			Vector2(158, -72),
			Vector2(176, -71),
			Vector2(188, -68),
			Vector2(195, -69),
			Vector2(196, -72)
		],
		"width": 1.5
	},
	# Rodholm -> down to the Blue bridge.
	{"points": [Vector2(120, 12), Vector2(132, 24), Vector2(141, 33)], "width": 1.8},
	# Over the Blue bridge.
	{"points": [Vector2(141, 33), Vector2(141, 47)], "width": 1.8, "straight": true},
	# Out to Driftmoor.
	{"points": [Vector2(141, 47), Vector2(150, 60), Vector2(162, 70)], "width": 1.7},
]
## The quay and the rope bridges between the islands.
const PIERS: Array[Rect2i] = [
	Rect2i(-22, 9, 33, 3),
	Rect2i(28, -38, 3, 26),
	Rect2i(63, 7, 22, 3),
	Rect2i(150, -55, 3, 24),
	Rect2i(140, 31, 3, 18)
]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(-15, 9), "title": "The Updraft"}
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_sky"],
	# Kitewharf, moored to the Tether.
	[Vector2i(17, 12), &"the_tether"],
	[Vector2i(6, 6), &"house_kite"],
	[Vector2i(12, 4), &"house_mill"],
	[Vector2i(23, 4), &"house_kite"],
	[Vector2i(30, 6), &"house_cloud"],
	[Vector2i(4, 19), &"house_cloud"],
	[Vector2i(11, 20), &"house_kite"],
	[Vector2i(23, 20), &"house_mill"],
	[Vector2i(30, 18), &"house_kite"],
	[Vector2i(10, 8), &"stall_sky"],
	[Vector2i(19, 4), &"skylamp"],
	# Tailwind, where the kites go up.
	[Vector2i(42, 24), &"house_kite"],
	[Vector2i(54, 24), &"house_mill"],
	[Vector2i(42, 35), &"house_cloud"],
	[Vector2i(55, 35), &"house_kite"],
	[Vector2i(51, 20), &"skylamp"],
	# The Great Kite, tied down on the south shore.
	[Vector2i(22, 40), &"great_kite"],
	# Cloudrest, among the orchards.
	[Vector2i(38, -66), &"house_cloud"],
	[Vector2i(51, -68), &"house_mill"],
	[Vector2i(34, -60), &"house_cloud"],
	[Vector2i(51, -57), &"house_kite"],
	[Vector2i(45, -71), &"skylamp"],
	# Rodholm, on the first step.
	[Vector2i(111, 4), &"house_mill"],
	[Vector2i(126, 6), &"house_kite"],
	[Vector2i(111, 14), &"house_cloud"],
	[Vector2i(127, 12), &"house_mill"],
	[Vector2i(118, 0), &"skylamp"],
	# The Rod, on the top step.
	[Vector2i(156, -12), &"storm_rod"],
	# Sunstep, under the high crags.
	[Vector2i(153, -84), &"house_cloud"],
	[Vector2i(167, -84), &"house_kite"],
	[Vector2i(153, -75), &"house_cloud"],
	[Vector2i(167, -75), &"house_mill"],
	[Vector2i(160, -88), &"skylamp"],
	# The Zenith Gate.
	[Vector2i(196, -74), &"zenith_gate"],
	# Driftmoor, at the edge of everything.
	[Vector2i(154, 71), &"house_kite"],
	[Vector2i(171, 68), &"house_cloud"],
	[Vector2i(158, 78), &"house_mill"],
	[Vector2i(171, 78), &"house_cloud"],
	[Vector2i(164, 64), &"skylamp"],
	# The Last Post.
	[Vector2i(204, 82), &"last_post"],
]
const PONDS: Array[Array] = [
	# Rain that stayed.
	[Vector2(22, 30), Vector2(5, 3)],
	[Vector2(58, -80), Vector2(6, 4)],
	[Vector2(16, -70), Vector2(5, 3)],
	[Vector2(132, -6), Vector2(5, 3)],
	[Vector2(106, 24), Vector2(5, 3)],
	[Vector2(176, -84), Vector2(6, 4)],
	[Vector2(136, -70), Vector2(5, 3)],
	[Vector2(190, 76), Vector2(6, 4)],
	[Vector2(150, 86), Vector2(5, 3)],
]
const CREEKS: Array[Dictionary] = [
	# The Spill: a stream that runs off the edge of the Gardens and falls as rain on the Kite Isles.
	{
		"points": [Vector2(50, -72), Vector2(58, -58), Vector2(62, -46), Vector2(64, -37)],
		"width": 3.0
	},
	# The Tail, down to the south shore of the Kite Isles.
	{"points": [Vector2(40, 26), Vector2(50, 36), Vector2(54, 47)], "width": 2.4},
]
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(36, -4)
const OUTCROPS: Array[Array] = [
	[Vector2(40, -8), Vector2(3.5, 3)],
	[Vector2(5, 34), Vector2(3.5, 3)],
	[Vector2(6, -8), Vector2(3.5, 3)],
	[Vector2(38, -43), Vector2(3.5, 3)],
	[Vector2(59, -88), Vector2(3.5, 3)],
	[Vector2(12, -81), Vector2(3.5, 3)],
	[Vector2(82, -51), Vector2(3.5, 3)],
	[Vector2(2, -44), Vector2(3.5, 3)],
	[Vector2(37, -74), Vector2(3.5, 3)],
	[Vector2(93, 14), Vector2(3.5, 3)],
	[Vector2(161, 1), Vector2(3.5, 3)],
	[Vector2(104, -24), Vector2(3.5, 3)],
	[Vector2(136, 12), Vector2(3.5, 3)],
	[Vector2(148, -19), Vector2(3.5, 3)],
	[Vector2(155, 23), Vector2(3.5, 3)],
	[Vector2(144, -62), Vector2(3.5, 3)],
	[Vector2(205, -86), Vector2(3.5, 3)],
	[Vector2(177, -65), Vector2(3.5, 3)],
	[Vector2(121, -84), Vector2(3.5, 3)],
	[Vector2(174, -93), Vector2(3.5, 3)],
	[Vector2(121, -60), Vector2(3.5, 3)],
	[Vector2(138, 59), Vector2(3.5, 3)],
	[Vector2(204, 70), Vector2(3.5, 3)],
	[Vector2(167, 90), Vector2(3.5, 3)],
	[Vector2(170, 58), Vector2(3.5, 3)],
	[Vector2(135, 89), Vector2(3.5, 3)],
	[Vector2(192, 51), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(36, 13),
	Vector2i(20, -6),
	Vector2i(56, 6),
	Vector2i(102, 4),
	Vector2i(138, -22),
	Vector2i(136, 28)
]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "LoftEntrance",
		"cell": Vector2i(156, -12),
		"scene": "res://src/world/dungeons/loft.tscn",
		"spawn": "FromHub",
		"outside": "FromLoft",
		"title": "The Stormloft",
		"house": &"storm_rod",
	},
	{
		"name": "NightsEntrance",
		"cell": Vector2i(196, -74),
		"scene": "res://src/world/dungeons/nights.tscn",
		"spawn": "FromHub",
		"outside": "FromNights",
		"title": "The Hundred Nights",
		"house": &"zenith_gate",
	},
	{
		"name": "GyreEntrance",
		"cell": Vector2i(204, 82),
		"scene": "res://src/world/dungeons/gyre.tscn",
		"spawn": "FromHub",
		"outside": "FromGyre",
		"title": "The Eye of the Storm",
		"house": &"last_post",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"kitewharf", "cell": Vector2i(22, 14), "title": "Kitewharf Waystone", "known": true},
	{"id": &"tailwind", "cell": Vector2i(52, 30), "title": "Tailwind Waystone"},
	{"id": &"great_kite", "cell": Vector2i(30, 38), "title": "Great Kite Waystone"},
	{"id": &"cloudrest", "cell": Vector2i(47, -60), "title": "Cloudrest Waystone"},
	{"id": &"rodholm", "cell": Vector2i(122, 11), "title": "Rodholm Waystone"},
	{"id": &"the_rod", "cell": Vector2i(146, -8), "title": "Rod Waystone"},
	{"id": &"sunstep", "cell": Vector2i(163, -77), "title": "Sunstep Waystone"},
	{"id": &"zenith_gate", "cell": Vector2i(188, -70), "title": "Zenith Gate Waystone"},
	{"id": &"driftmoor", "cell": Vector2i(167, 74), "title": "Driftmoor Waystone"},
	{"id": &"last_post", "cell": Vector2i(196, 86), "title": "Last Post Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"kitewharf_quay", "cell": Vector2i(2, 10), "title": "Kitewharf"},
	{"id": &"the_tether", "cell": Vector2i(17, 9), "title": "The Tether"},
	{"id": &"tailwind", "cell": Vector2i(48, 28), "title": "Tailwind"},
	{"id": &"great_kite", "cell": Vector2i(22, 36), "title": "The Great Kite"},
	{"id": &"cloudrest", "cell": Vector2i(44, -64), "title": "Cloudrest"},
	{"id": &"rodholm", "cell": Vector2i(118, 8), "title": "Rodholm"},
	{"id": &"the_rod", "cell": Vector2i(156, -10), "title": "The Rod"},
	{"id": &"sunstep", "cell": Vector2i(160, -80), "title": "Sunstep"},
	{"id": &"zenith_gate", "cell": Vector2i(196, -72), "title": "The Zenith Gate"},
	{"id": &"driftmoor", "cell": Vector2i(164, 72), "title": "Driftmoor"},
	{"id": &"last_post", "cell": Vector2i(204, 84), "title": "The Last Post"},
]
const PROPS: Array[Array] = [
	# Kitewharf.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(33, 21), WINDPINE],
	[Vector2i(2, 15), KITEPOST],
	[Vector2i(26, 13), WINDSTONE],
	[Vector2i(8, 14), KITEPOST],
	# Tailwind.
	[Vector2i(47, 31), CAMPFIRE],
	[Vector2i(45, 32), LOG],
	[Vector2i(38, 28), KITEPOST],
	[Vector2i(60, 30), WINDSTONE],
	# Cloudrest.
	[Vector2i(45, -60), CAMPFIRE],
	[Vector2i(43, -58), LOG],
	[Vector2i(32, -64), CLOUDTUFT],
	[Vector2i(58, -62), WINDSTONE],
	# Rodholm.
	[Vector2i(117, 11), CAMPFIRE],
	[Vector2i(115, 12), LOG],
	[Vector2i(104, 6), STORMSTONE],
	[Vector2i(132, 10), KITEPOST],
	# Sunstep.
	[Vector2i(158, -80), CAMPFIRE],
	[Vector2i(156, -79), LOG],
	[Vector2i(148, -80), SUNSPAR],
	[Vector2i(172, -80), SUNSPAR],
	# Driftmoor.
	[Vector2i(163, 74), CAMPFIRE],
	[Vector2i(161, 75), LOG],
	[Vector2i(152, 72), CLOUDTUFT],
	[Vector2i(176, 72), WINDSTONE],
	# Around the landmarks.
	[Vector2i(14, 36), KITEPOST],
	[Vector2i(166, -10), STORMSTONE],
	[Vector2i(206, -70), SUNSPAR],
	[Vector2i(212, 84), CLOUDTUFT],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const GAS: Color = Color(0.85, 0.95, 1.0)
const FURNACE: Color = Color(1.0, 0.35, 0.3)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(47, 31), 80, FIRE],
	[Vector2i(45, -60), 80, FIRE],
	[Vector2i(117, 11), 80, FIRE],
	[Vector2i(158, -80), 80, FIRE],
	[Vector2i(163, 74), 80, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 3), 56, WINDOW],
	[Vector2i(23, 3), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(42, 23), 56, WINDOW],
	[Vector2i(54, 23), 56, WINDOW],
	[Vector2i(42, 34), 56, WINDOW],
	[Vector2i(55, 34), 56, WINDOW],
	[Vector2i(38, -67), 56, WINDOW],
	[Vector2i(51, -69), 56, WINDOW],
	[Vector2i(34, -61), 56, WINDOW],
	[Vector2i(51, -58), 56, WINDOW],
	[Vector2i(111, 3), 56, WINDOW],
	[Vector2i(126, 5), 56, WINDOW],
	[Vector2i(111, 13), 56, WINDOW],
	[Vector2i(127, 11), 56, WINDOW],
	[Vector2i(153, -85), 56, WINDOW],
	[Vector2i(167, -85), 56, WINDOW],
	[Vector2i(153, -76), 56, WINDOW],
	[Vector2i(167, -76), 56, WINDOW],
	[Vector2i(154, 70), 56, WINDOW],
	[Vector2i(171, 67), 56, WINDOW],
	[Vector2i(158, 77), 56, WINDOW],
	[Vector2i(171, 77), 56, WINDOW],
	[Vector2i(17, 8), 110, WINDOW],
	[Vector2i(156, -14), 120, GAS],
	[Vector2i(196, -76), 110, WINDOW],
	[Vector2i(204, 80), 70, GAS],
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15),
	Vector2i(47, 31),
	Vector2i(45, -60),
	Vector2i(117, 11),
	Vector2i(158, -80),
	Vector2i(163, 74)
]

## See world_layout.gd. Nobody fishes the sky; the ponds and the Spill have fish.
const FISHING: Array[Array] = [
	[&"fish_cloudcarp", "fresh", 3, Rect2i(46, -76, 22, 42)],
	[&"fish_kitefin", "fresh", 2, Rect2i(36, 22, 22, 28)],
	[&"fish_kitefin", "fresh", 2, Rect2i(14, 24, 16, 12)],
	[&"fish_cloudcarp", "fresh", 2, Rect2i(49, -87, 18, 14)],
	[&"fish_cloudcarp", "fresh", 2, Rect2i(8, -76, 16, 12)],
	[&"fish_stormpike", "fresh", 2, Rect2i(124, -12, 16, 12)],
	[&"fish_stormpike", "fresh", 2, Rect2i(98, 18, 16, 12)],
	[&"fish_sunscale", "fresh", 2, Rect2i(167, -91, 18, 14)],
	[&"fish_sunscale", "fresh", 2, Rect2i(128, -76, 16, 12)],
	[&"fish_sunscale", "fresh", 2, Rect2i(181, 69, 18, 14)],
	[&"fish_sunscale", "fresh", 2, Rect2i(142, 80, 16, 12)],
]
const GATHER: Array[Array] = [
	# The Kite Isles: windthistle in the turf; obdurite and skyiron.
	[Vector2i(49, 14), &"windthistle"],
	[Vector2i(-3, 29), &"windthistle"],
	[Vector2i(9, -10), &"windthistle"],
	[Vector2i(27, 35), &"windthistle"],
	[Vector2i(46, -14), &"windthistle"],
	[Vector2i(47, 42), &"windthistle"],
	[Vector2i(32, -8), &"windthistle"],
	[Vector2i(11, 33), &"windthistle"],
	[Vector2i(34, 27), &"windthistle"],
	[Vector2i(36, -8), &"obdurite_vein"],
	[Vector2i(0, 31), &"skyiron_vein"],
	[Vector2i(44, 40), &"obdurite_vein"],
	[Vector2i(4, -5), &"skyiron_vein"],
	[Vector2i(18, 37), &"obdurite_vein"],
	[Vector2i(48, -11), &"skyiron_vein"],
	# The Cloud Gardens: cloudbloom in the orchards; skyiron and obdurite.
	[Vector2i(21, -42), &"cloudbloom"],
	[Vector2i(85, -61), &"cloudbloom"],
	[Vector2i(46, -90), &"cloudbloom"],
	[Vector2i(9, -79), &"cloudbloom"],
	[Vector2i(54, -48), &"cloudbloom"],
	[Vector2i(-3, -55), &"cloudbloom"],
	[Vector2i(32, -68), &"cloudbloom"],
	[Vector2i(70, -82), &"cloudbloom"],
	[Vector2i(73, -44), &"cloudbloom"],
	[Vector2i(28, -49), &"skyiron_vein"],
	[Vector2i(85, -56), &"obdurite_vein"],
	[Vector2i(52, -89), &"skyiron_vein"],
	[Vector2i(15, -83), &"obdurite_vein"],
	[Vector2i(0, -58), &"skyiron_vein"],
	[Vector2i(55, -52), &"obdurite_vein"],
	# The Tempest Stair: stormcap on the steps; skyiron, and the first zephyrite.
	[Vector2i(89, 14), &"stormcap"],
	[Vector2i(160, -15), &"stormcap"],
	[Vector2i(143, 27), &"stormcap"],
	[Vector2i(116, -22), &"stormcap"],
	[Vector2i(132, 1), &"stormcap"],
	[Vector2i(89, -17), &"stormcap"],
	[Vector2i(162, 10), &"stormcap"],
	[Vector2i(107, 0), &"stormcap"],
	[Vector2i(111, 19), &"stormcap"],
	[Vector2i(92, 2), &"skyiron_vein"],
	[Vector2i(163, -3), &"zephyrite_vein"],
	[Vector2i(140, 24), &"skyiron_vein"],
	[Vector2i(118, -18), &"zephyrite_vein"],
	[Vector2i(139, -3), &"skyiron_vein"],
	[Vector2i(94, 25), &"zephyrite_vein"],
	# Zenith: gildpetal in the sun; zephyrite and skyiron.
	[Vector2i(148, -63), &"gildpetal"],
	[Vector2i(206, -90), &"gildpetal"],
	[Vector2i(162, -96), &"gildpetal"],
	[Vector2i(114, -74), &"gildpetal"],
	[Vector2i(189, -60), &"gildpetal"],
	[Vector2i(134, -93), &"gildpetal"],
	[Vector2i(169, -70), &"gildpetal"],
	[Vector2i(128, -58), &"gildpetal"],
	[Vector2i(188, -81), &"gildpetal"],
	[Vector2i(142, -56), &"zephyrite_vein"],
	[Vector2i(209, -81), &"skyiron_vein"],
	[Vector2i(164, -93), &"zephyrite_vein"],
	[Vector2i(124, -87), &"skyiron_vein"],
	[Vector2i(179, -62), &"zephyrite_vein"],
	[Vector2i(115, -67), &"skyiron_vein"],
	# The Open Blue: skybell at the edges; zephyrite.
	[Vector2i(142, 58), &"skybell"],
	[Vector2i(209, 71), &"skybell"],
	[Vector2i(170, 94), &"skybell"],
	[Vector2i(135, 93), &"skybell"],
	[Vector2i(177, 59), &"skybell"],
	[Vector2i(122, 73), &"skybell"],
	[Vector2i(152, 76), &"skybell"],
	[Vector2i(193, 83), &"skybell"],
	[Vector2i(152, 98), &"skybell"],
	[Vector2i(135, 57), &"zephyrite_vein"],
	[Vector2i(206, 73), &"zephyrite_vein"],
	[Vector2i(160, 96), &"zephyrite_vein"],
	[Vector2i(173, 56), &"zephyrite_vein"],
	[Vector2i(127, 85), &"zephyrite_vein"],
	[Vector2i(147, 74), &"zephyrite_vein"],
]

const CAMPS: Array[Dictionary] = [
	# The Kite Isles (32-35).
	{"cell": Vector2i(28, -5), "members": [&"kite_reaver", &"gustwing"], "level": 32},
	{
		"cell": Vector2i(57, 14),
		"members": [&"kite_reaver", &"kite_reaver", &"gustwing"],
		"level": 32
	},
	{"cell": Vector2i(31, 31), "members": [&"gustwing", &"kite_reaver"], "level": 33},
	{"cell": Vector2i(53, -10), "members": [&"gustwing", &"gustwing", &"kite_reaver"], "level": 33},
	{"cell": Vector2i(14, 28), "members": [&"thistle_beetle", &"kite_reaver"], "level": 34},
	{"cell": Vector2i(14, -10), "members": [&"thistle_beetle", &"gustwing"], "level": 34},
	{"cell": Vector2i(-1, -6), "members": [&"windwright", &"kite_reaver"], "level": 35},
	# More of them on the open turf at the island's edges (history 102: the bot ran out of camps).
	{"cell": Vector2i(-1, 23), "members": [&"thistle_beetle", &"thistle_beetle"], "level": 34},
	{
		"cell": Vector2i(44, 39),
		"members": [&"kite_reaver", &"windwright", &"gustwing"],
		"level": 35
	},
	{
		"cell": Vector2i(0, 36),
		"members": [&"thistle_beetle", &"kite_reaver", &"gustwing"],
		"level": 35
	},
	# The Cloud Gardens (35-38).
	{"cell": Vector2i(26, -44), "members": [&"mistfox"], "level": 35},
	{"cell": Vector2i(12, -42), "members": [&"mistfox"], "level": 35},
	{"cell": Vector2i(43, -51), "members": [&"mistfox", &"mistfox"], "level": 35},
	{"cell": Vector2i(14, -57), "members": [&"mistfox", &"mistfox"], "level": 35},
	{"cell": Vector2i(58, -42), "members": [&"cloudling", &"mistfox"], "level": 35},
	{"cell": Vector2i(27, -69), "members": [&"cloudling", &"mistfox"], "level": 36},
	{"cell": Vector2i(-1, -48), "members": [&"cloudling", &"cloudling"], "level": 36},
	{"cell": Vector2i(-3, -62), "members": [&"cloudling", &"cloudling"], "level": 36},
	{"cell": Vector2i(62, -64), "members": [&"bloomwarden", &"mistfox"], "level": 36},
	{"cell": Vector2i(3, -75), "members": [&"bloomwarden", &"mistfox"], "level": 37},
	{"cell": Vector2i(49, -79), "members": [&"bloomwarden", &"cloudling"], "level": 37},
	{"cell": Vector2i(21, -86), "members": [&"bloomwarden", &"cloudling"], "level": 37},
	{"cell": Vector2i(74, -58), "members": [&"mistfox", &"cloudling", &"mistfox"], "level": 37},
	{"cell": Vector2i(78, -46), "members": [&"mistfox", &"cloudling", &"mistfox"], "level": 37},
	{"cell": Vector2i(41, -90), "members": [&"bloomwarden", &"mistfox", &"cloudling"], "level": 38},
	{"cell": Vector2i(66, -85), "members": [&"bloomwarden", &"mistfox", &"cloudling"], "level": 38},
	{
		"cell": Vector2i(84, -66),
		"members": [&"bloomwarden", &"cloudling", &"cloudling"],
		"level": 38
	},
	{
		"cell": Vector2i(77, -78),
		"members": [&"bloomwarden", &"cloudling", &"cloudling"],
		"level": 38
	},
	# The Tempest Stair (39-42).
	{"cell": Vector2i(87, 2), "members": [&"storm_goat"], "level": 39},
	{"cell": Vector2i(89, 19), "members": [&"storm_goat"], "level": 39},
	{"cell": Vector2i(101, 14), "members": [&"storm_goat", &"storm_goat"], "level": 39},
	{"cell": Vector2i(88, -12), "members": [&"storm_goat", &"storm_goat"], "level": 39},
	{"cell": Vector2i(97, 29), "members": [&"stormcrow", &"storm_goat"], "level": 39},
	{"cell": Vector2i(109, -5), "members": [&"stormcrow", &"storm_goat"], "level": 40},
	{"cell": Vector2i(97, -22), "members": [&"stormcrow", &"stormcrow"], "level": 40},
	{"cell": Vector2i(123, -7), "members": [&"stormcrow", &"stormcrow"], "level": 40},
	{"cell": Vector2i(125, 26), "members": [&"rodkeeper", &"storm_goat"], "level": 40},
	{"cell": Vector2i(122, -21), "members": [&"rodkeeper", &"storm_goat"], "level": 41},
	{"cell": Vector2i(137, 2), "members": [&"rodkeeper", &"stormcrow"], "level": 41},
	{"cell": Vector2i(137, 17), "members": [&"rodkeeper", &"stormcrow"], "level": 41},
	{
		"cell": Vector2i(137, -25),
		"members": [&"storm_goat", &"stormcrow", &"storm_goat"],
		"level": 41
	},
	{
		"cell": Vector2i(150, 7),
		"members": [&"storm_goat", &"stormcrow", &"storm_goat"],
		"level": 41
	},
	{
		"cell": Vector2i(150, 25),
		"members": [&"rodkeeper", &"storm_goat", &"stormcrow"],
		"level": 42
	},
	{
		"cell": Vector2i(152, -22),
		"members": [&"rodkeeper", &"storm_goat", &"stormcrow"],
		"level": 42
	},
	{"cell": Vector2i(159, 16), "members": [&"rodkeeper", &"stormcrow", &"stormcrow"], "level": 42},
	{"cell": Vector2i(164, 5), "members": [&"rodkeeper", &"stormcrow", &"stormcrow"], "level": 42},
	# Zenith (43-46).
	{"cell": Vector2i(147, -58), "members": [&"sunmite"], "level": 43},
	{"cell": Vector2i(165, -67), "members": [&"sunmite"], "level": 43},
	{"cell": Vector2i(132, -63), "members": [&"sunmite", &"sunmite"], "level": 43},
	{"cell": Vector2i(144, -79), "members": [&"sunmite", &"sunmite"], "level": 43},
	{"cell": Vector2i(176, -70), "members": [&"gildhawk", &"sunmite"], "level": 43},
	{"cell": Vector2i(131, -77), "members": [&"gildhawk", &"sunmite"], "level": 44},
	{"cell": Vector2i(184, -61), "members": [&"gildhawk", &"gildhawk"], "level": 44},
	{"cell": Vector2i(138, -88), "members": [&"gildhawk", &"gildhawk"], "level": 44},
	{"cell": Vector2i(116, -62), "members": [&"sunwarden", &"sunmite"], "level": 44},
	{"cell": Vector2i(183, -79), "members": [&"sunwarden", &"sunmite"], "level": 45},
	{"cell": Vector2i(117, -78), "members": [&"sunwarden", &"gildhawk"], "level": 45},
	{"cell": Vector2i(169, -94), "members": [&"sunwarden", &"gildhawk"], "level": 45},
	{"cell": Vector2i(127, -91), "members": [&"sunmite", &"gildhawk", &"sunmite"], "level": 45},
	{"cell": Vector2i(202, -66), "members": [&"sunmite", &"gildhawk", &"sunmite"], "level": 45},
	{"cell": Vector2i(191, -96), "members": [&"sunwarden", &"sunmite", &"gildhawk"], "level": 46},
	{"cell": Vector2i(208, -75), "members": [&"sunwarden", &"sunmite", &"gildhawk"], "level": 46},
	{"cell": Vector2i(202, -94), "members": [&"sunwarden", &"gildhawk", &"gildhawk"], "level": 46},
	{"cell": Vector2i(210, -86), "members": [&"sunwarden", &"gildhawk", &"gildhawk"], "level": 46},
	# The Open Blue (47-50).
	{"cell": Vector2i(139, 54), "members": [&"zephyr"], "level": 47},
	{"cell": Vector2i(126, 57), "members": [&"zephyr"], "level": 47},
	{"cell": Vector2i(158, 58), "members": [&"zephyr", &"zephyr"], "level": 47},
	{"cell": Vector2i(138, 69), "members": [&"zephyr", &"zephyr"], "level": 47},
	{"cell": Vector2i(123, 68), "members": [&"driftray", &"zephyr"], "level": 47},
	{"cell": Vector2i(130, 77), "members": [&"driftray", &"zephyr"], "level": 48},
	{"cell": Vector2i(148, 79), "members": [&"driftray", &"driftray"], "level": 48},
	{"cell": Vector2i(178, 54), "members": [&"driftray", &"driftray"], "level": 48},
	{"cell": Vector2i(158, 86), "members": [&"windcaller", &"zephyr"], "level": 48},
	{"cell": Vector2i(130, 89), "members": [&"windcaller", &"zephyr"], "level": 49},
	{"cell": Vector2i(183, 66), "members": [&"windcaller", &"driftray"], "level": 49},
	{"cell": Vector2i(147, 97), "members": [&"windcaller", &"driftray"], "level": 49},
	{"cell": Vector2i(181, 78), "members": [&"zephyr", &"driftray", &"zephyr"], "level": 49},
	{"cell": Vector2i(165, 95), "members": [&"zephyr", &"driftray", &"zephyr"], "level": 49},
	{"cell": Vector2i(197, 54), "members": [&"windcaller", &"zephyr", &"driftray"], "level": 50},
	{"cell": Vector2i(179, 92), "members": [&"windcaller", &"zephyr", &"driftray"], "level": 50},
	{"cell": Vector2i(195, 70), "members": [&"windcaller", &"driftray", &"driftray"], "level": 50},
	{"cell": Vector2i(210, 76), "members": [&"windcaller", &"driftray", &"driftray"], "level": 50},
	# Out at night only.
	{
		"cell": Vector2i(9, 29),
		"members": [&"thistle_beetle", &"thistle_beetle", &"gustwing"],
		"level": 34,
		"night": true
	},
	{
		"cell": Vector2i(70, -62),
		"members": [&"bloomwarden", &"bloomwarden", &"cloudling"],
		"level": 37,
		"night": true
	},
	{
		"cell": Vector2i(155, 5),
		"members": [&"rodkeeper", &"rodkeeper", &"stormcrow"],
		"level": 41,
		"night": true
	},
	{
		"cell": Vector2i(200, -82),
		"members": [&"sunwarden", &"sunwarden", &"gildhawk"],
		"level": 45,
		"night": true
	},
	{
		"cell": Vector2i(199, 74),
		"members": [&"windcaller", &"windcaller", &"driftray"],
		"level": 49,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(14, 28),
		"route": [Vector2i(8, 30), Vector2i(14, 28), Vector2i(18, 26)],
		"members": [&"kite_reaver", &"gustwing"],
		"level": 33
	},
	{
		"cell": Vector2i(34, -50),
		"route": [Vector2i(30, -52), Vector2i(34, -50), Vector2i(38, -48)],
		"members": [&"mistfox", &"cloudling"],
		"level": 36
	},
	{
		"cell": Vector2i(106, 2),
		"route": [Vector2i(100, 4), Vector2i(106, 2), Vector2i(112, 0)],
		"members": [&"storm_goat", &"stormcrow"],
		"level": 40
	},
	{
		"cell": Vector2i(155, -66),
		"route": [Vector2i(152, -62), Vector2i(155, -66), Vector2i(158, -70)],
		"members": [&"sunmite", &"gildhawk"],
		"level": 44
	},
	{
		"cell": Vector2i(148, 60),
		"route": [Vector2i(144, 56), Vector2i(148, 60), Vector2i(152, 64)],
		"members": [&"zephyr", &"driftray"],
		"level": 48
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"kite_reaver": "res://src/entities/enemies/kite_reaver.tscn",
	&"gustwing": "res://src/entities/enemies/gustwing.tscn",
	&"thistle_beetle": "res://src/entities/enemies/thistle_beetle.tscn",
	&"windwright": "res://src/entities/enemies/windwright.tscn",
	&"mistfox": "res://src/entities/enemies/mistfox.tscn",
	&"cloudling": "res://src/entities/enemies/cloudling.tscn",
	&"bloomwarden": "res://src/entities/enemies/bloomwarden.tscn",
	&"storm_goat": "res://src/entities/enemies/storm_goat.tscn",
	&"stormcrow": "res://src/entities/enemies/stormcrow.tscn",
	&"rodkeeper": "res://src/entities/enemies/rodkeeper.tscn",
	&"sunmite": "res://src/entities/enemies/sunmite.tscn",
	&"gildhawk": "res://src/entities/enemies/gildhawk.tscn",
	&"sunwarden": "res://src/entities/enemies/sunwarden.tscn",
	&"zephyr": "res://src/entities/enemies/zephyr.tscn",
	&"driftray": "res://src/entities/enemies/driftray.tscn",
	&"windcaller": "res://src/entities/enemies/windcaller.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(13, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromLoft": Vector2(156, -10),
	"FromNights": Vector2(196, -72),
	"FromGyre": Vector2(204, 84),
}
const NPCS: Array[Dictionary] = Folk.NPCS
const PLAYER_START: Vector2 = Vector2(216, 184)
