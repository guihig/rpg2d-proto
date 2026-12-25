extends RefCounted
## Midwater's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): the harbor
## city on a small green island in the middle of the sea, where all ships meet. Same
## constants as world_layout.gd, which explains them. The city is at (0, -7)–(43, 25) on the
## south shore; the lighthouse stands on the north-east cape. Nothing here attacks you.

const World = preload("res://tools/content/world_layout.gd")

const SEED: int = 31
const MAP_PATH: String = "res://src/world/overworld/midwater_map.tscn"
const TOWN: GDScript = preload("res://tools/content/midwater_painter.gd")
const SHOP: String = "res://data/shops/midwater_chandlery.tres"
const FORGE: String = "res://data/crafting/midwater_forge.tres"
const CAULDRON: String = "res://data/crafting/midwater_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/midwater_workbench.tres"
const GROUND: String = World.GROUND
const GROUND_ROW: int = World.GROUND_ROW
const PLATEAU: int = World.PLATEAU
const EARTH: Array[Vector2i] = World.EARTH

const LAMP: StringName = &"street_lamp"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const ISLE_STYLE: Dictionary = {
	"trees": [[&"oak", 4.0], [&"fruit", 2.5], [&"pine", 1.5], [&"golden", 1.0]],
	"tree_base": 0.012,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[&"bush", 0.014], [&"stone", 0.006]],
	"decor": [[&"flowers", 0.09], [&"tall_grass", 0.08]],
}
const ZONES: Array[Dictionary] = [
	# With its piers, so that a ship puts you ashore "in Midwater".
	{
		"id": &"midwater",
		"name": "Midwater",
		"rect": Rect2i(0, -7, 44, 50),
		"levels": Vector2i.ZERO,
	},
	{
		"id": &"midwater_isle",
		"name": "Midwater Isle",
		"hearts": [Vector3(22, 0, 60)],
		"label": Vector2i(22, -20),
		"levels": Vector2i.ZERO,
		"style": ISLE_STYLE,
	},
]
const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-46, -56, 136, 108)
const COAST: PackedVector2Array = [
	Vector2(-20, -10),
	Vector2(-14, -26),
	Vector2(4, -34),
	Vector2(22, -36),
	Vector2(38, -34),
	Vector2(52, -42),
	Vector2(64, -36),
	Vector2(64, -22),
	Vector2(60, -8),
	Vector2(64, 6),
	Vector2(56, 18),
	Vector2(44, 21),
	Vector2(22, 21),
	Vector2(0, 21),
	Vector2(-14, 20),
	Vector2(-22, 6),
]
const ISLANDS: Array[Array] = [
	[Vector2(-34, 20), Vector2(4, 3)],
	[Vector2(78, 24), Vector2(4, 5)],
	[Vector2(-30, -42), Vector2(5, 3)],
]
const RANGES: Array[Dictionary] = [
	{"points": [Vector2(6, -22), Vector2(14, -26), Vector2(24, -26)], "width": 7.0},
	{"points": [Vector2(-10, -12), Vector2(-6, -18)], "width": 6.0},
]
const PATHS: Array[Dictionary] = [
	# From the city's north end to the lighthouse.
	{
		"points":
		[Vector2(21, -8), Vector2(24, -13), Vector2(36, -18), Vector2(48, -24), Vector2(54, -28)],
		"width": 2.0,
	},
	# West to Drift Cove, east to the mill pond.
	{"points": [Vector2(-1, 12), Vector2(-8, 10), Vector2(-15, 6)], "width": 1.8},
	{"points": [Vector2(44, 12), Vector2(50, 8), Vector2(52, 2)], "width": 1.8},
	{"points": [Vector2(52, 2), Vector2(48, -10), Vector2(48, -24)], "width": 1.6},
	# To the plot of land for sale.
	{"points": [Vector2(39, -7.8), Vector2(23, -8.4)], "width": 2.4, "straight": true},
]
## The boardwalk along the quay, and three piers.
const PIERS: Array[Rect2i] = [
	Rect2i(1, 26, 42, 2), Rect2i(9, 28, 3, 13), Rect2i(21, 28, 3, 15), Rect2i(33, 28, 3, 13)
]
const FERRIES: Array[Dictionary] = [
	{"name": "WestShip", "cell": Vector2i(9, 37), "title": "The Green Wake"},
	{"name": "MiddleShip", "cell": Vector2i(21, 39), "title": "The Sleeping Moon"},
	{"name": "EastShip", "cell": Vector2i(33, 37), "title": "The Sun Sail"},
	{"name": "FarShip", "cell": Vector2i(35, 38), "title": "The Long Night"},
]
const HOUSES: Array[Array] = [
	[Vector2i(4, 37), &"ship_wave"],
	[Vector2i(16, 40), &"ship_moon"],
	[Vector2i(28, 38), &"ship"],
	[Vector2i(40, 40), &"ship_moon"],
	# Along Lamp Street, facing the square.
	[Vector2i(4, 8), &"house_slate"],
	[Vector2i(12, 8), &"inn"],
	[Vector2i(28, 8), &"house_teal"],
	[Vector2i(34, 8), &"house_brick"],
	[Vector2i(40, 8), &"house_slate"],
	# Behind it, along Rope Lane.
	[Vector2i(4, -2), &"house_teal"],
	[Vector2i(10, -2), &"house_brick"],
	[Vector2i(16, -2), &"house_slate"],
	[Vector2i(27, -2), &"house_brick"],
	[Vector2i(33, -2), &"house_teal"],
	[Vector2i(39, -2), &"house_brick"],
	# Along the quay.
	[Vector2i(4, 19), &"house_brick"],
	[Vector2i(10, 19), &"house_teal"],
	[Vector2i(16, 19), &"house_slate"],
	[Vector2i(27, 19), &"house_brick"],
	[Vector2i(33, 19), &"house_slate"],
	[Vector2i(39, 19), &"house_teal"],
	# The square.
	[Vector2i(21, 14), &"fountain"],
	[Vector2i(16, 11), &"stall_blue"],
	[Vector2i(27, 11), &"stall_red"],
	[Vector2i(14, 14), LAMP],
	[Vector2i(29, 14), LAMP],
	[Vector2i(9, 10), LAMP],
	[Vector2i(31, 10), LAMP],
	[Vector2i(7, 22), LAMP],
	[Vector2i(17, 22), LAMP],
	[Vector2i(26, 22), LAMP],
	[Vector2i(36, 22), LAMP],
	[Vector2i(54, -31), &"lighthouse"],
	# The mill pond.
	[Vector2i(56, 8), &"house_brick"],
]
const PONDS: Array[Array] = [[Vector2(57, 1), Vector2(4, 3)]]
const CREEKS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(35, -17)
const FIELDS: Array[Dictionary] = [
	{"rect": Rect2i(5, -17, 11, 7), "gap": [Vector2i(10, -11)]},
]
const OUTCROPS: Array[Array] = [
	[Vector2(38, -28), Vector2(4, 3)],
	[Vector2(-4, -26), Vector2(4, 2.5)],
]
const SIGNS: Array[Vector2i] = [Vector2i(24, -9), Vector2i(-4, 9)]
const ENTRANCES: Array[Dictionary] = []

const WAYSTONES: Array[Dictionary] = [
	{"id": &"midwater", "cell": Vector2i(24, 19), "title": "Midwater Waystone", "known": true},
	{"id": &"lighthouse", "cell": Vector2i(49, -27), "title": "Lighthouse Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"midwater_square", "cell": Vector2i(21, 16), "title": "Fountain Square"},
	{"id": &"midwater_light", "cell": Vector2i(54, -28), "title": "The Midwater Light"},
	{"id": &"drift_cove", "cell": Vector2i(-15, 6), "title": "Drift Cove"},
]
const PROPS: Array[Array] = [
	[Vector2i(-13, 9), CAMPFIRE],
	[Vector2i(-15, 9), &"log"],
	[Vector2i(-17, 3), &"driftwood"],
	[Vector2i(1, 15), &"bush"],
	[Vector2i(24, 7), &"bush"],
	[Vector2i(18, 7), &"bush"],
]
const LAMPLIGHT: Color = Color(1.0, 0.74, 0.42)
const LIGHTS: Array[Array] = [
	[Vector2i(14, 12), 72, LAMPLIGHT],
	[Vector2i(29, 12), 72, LAMPLIGHT],
	[Vector2i(9, 8), 64, LAMPLIGHT],
	[Vector2i(31, 8), 64, LAMPLIGHT],
	[Vector2i(7, 20), 72, LAMPLIGHT],
	[Vector2i(17, 20), 72, LAMPLIGHT],
	[Vector2i(26, 20), 72, LAMPLIGHT],
	[Vector2i(36, 20), 72, LAMPLIGHT],
	[Vector2i(12, 7), 72, LAMPLIGHT],
	[Vector2i(10, 39), 64, LAMPLIGHT],
	[Vector2i(22, 41), 64, LAMPLIGHT],
	[Vector2i(34, 39), 64, LAMPLIGHT],
	[Vector2i(54, -39), 130, Color(1.0, 0.92, 0.66)],
	[Vector2i(-13, 9), 80, Color(1.0, 0.7, 0.4)],
]
const RESTS: Array[Vector2i] = [Vector2i(-13, 9)]
const GATHER: Array[Array] = []
## See world_layout.gd. Herring off the piers, snapper on the far shores.
const FISHING: Array[Array] = [
	[&"fish_herring", "sea", 3, Rect2i(-4, 22, 52, 24)],
	[&"fish_snapper", "sea", 3, Rect2i(-40, -50, 124, 44)],
]
const CAMPS: Array[Dictionary] = []
const ENEMY_SCENES: Dictionary[StringName, String] = {}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(21, 18),
	"Revive": Vector2(23, 20),
	"Harbor": Vector2(22, 38),
}
const PLAYER_START: Vector2 = Vector2(344, 296)
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(296, 184),
		"display": "Odalys",
		"row": 38,
		"prompt": "Trade",
	},
	{
		"name": "Smith",
		"pos": Vector2(552, 168),
		"display": "Shipwright Bram",
		"row": 39,
		"lines":
		[
			"Nails, hinges, swords. It's all the same fire.",
			"I trained in Haven and in Port Amber. Ask me for either kind of steel.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(568, 168),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(104, 168),
		"display": "Saltwife Nerys",
		"row": 40,
		"lines":
		[
			"Every ship brings me a leaf I've never seen. Half of them bite.",
			"Meadow herbs or desert herbs, the pot takes both.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(88, 168),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(640, 168),
		"display": "Runa Sailstitch",
		"row": 46,
		"lines":
		[
			"A sail, a boot, a bag. It's all one stitch, only the swearing changes.",
			"Hides from either shore will do. The bench is there, mind the needles.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(656, 168),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "StashChest",
		"pos": Vector2(264, 264),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	{
		"name": "Dockmaster",
		"pos": Vector2(312, 376),
		"display": "Dockmaster Corvane",
		"row": 37,
		"lines":
		[
			"Every ship in the world ties up here sooner or later. Pick one and step aboard.",
			"New shores get charted all the time. Keep an eye on the captains' maps.",
		],
	},
	{
		"name": "Innkeeper",
		"pos": Vector2(232, 152),
		"display": "Marrok of the Whale's Rest",
		"row": 42,
		"lines":
		[
			"Soup's on. It's always on. I think it's the same soup.",
			"Sailors say the sea has no middle. Then what's this, I ask them.",
		],
	},
	{
		"name": "Sailor",
		"pos": Vector2(520, 376),
		"display": "Tamlin the Deckhand",
		"row": 43,
		"lines":
		[
			"West for meadows, east for sand. That's all the charting anyone needs.",
			"If the captain frowns at you, take the hint and get a better hat first.",
		],
	},
	{
		"name": "Lightkeeper",
		"pos": Vector2(824, -456),
		"display": "Keeper Ysolde",
		"row": 41,
		"lines":
		[
			"Forty years, and it has never once gone out. I'd like to keep it dull.",
			"On a clear night you can see it from both shores.",
		],
	},
]
