extends RefCounted
## Where everything is in the Burrows, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). A mine that dug into something
## else's home: Propside, the camp of the crew that got stuck, in the middle;
## the ore workings of Gnawjaw to the east, the spiders' nest and the old roots
## to the west; and the spoil pit behind the winch gate in the north, with the
## stairs down to the Hollow.
##
## The way through: the Mouth -> Propside, then west or east in any order (each
## side also has a way around the camp). One dead boss opens the gate.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "burrows"
const TITLE: String = "The Burrows"
const FLAG: String = "reached_burrows"
const EXIT: String = "FromBurrows"
const LEVELS: Vector2i = Vector2i(2, 4)
const SIZE: Vector2i = Vector2i(100, 86)
const SHOP: String = "res://data/shops/burrows_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/overworld.tscn"
const DARKNESS: Color = Color(0.46, 0.42, 0.52)
const TOWN: String = "Propside"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "camp_tent"
const BANNER: String = "regent_banner"

const REGIONS: Array[Array] = [
	["The Mouth", Vector2i(50, 76), Vector2(10, 5), "mud"],
	["Propside", Vector2i(50, 54), Vector2(15, 8), "town"],
	["The Old Nest", Vector2i(18, 60), Vector2(12, 10), "mud"],
	["The Root Galleries", Vector2i(19, 33), Vector2(13, 8), "moss"],
	["The Ore Cut", Vector2i(81, 60), Vector2(13, 10), "mud"],
	["The Long Drift", Vector2i(81, 34), Vector2(13, 7), "mud"],
	["The Winch", Vector2i(50, 32), Vector2(11, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["TaprootHall", "The Taproot", Rect2i(8, 6, 20, 13), "rootknot", 3, Vector2i(18, 11)],
	["GnawedHall", "The Gnawed Hall", Rect2i(71, 6, 21, 13), "gnawjaw", 3, Vector2i(81, 11)],
	["SpoilPit", "The Spoil Pit", Rect2i(38, 5, 25, 15), "overburden", 4, Vector2i(50, 11)],
]
const LIEUTENANTS: Array[String] = ["rootknot", "gnawjaw"]
const FINAL: String = "overburden"
const WAYS: Array[Array] = [
	[4, Vector2i(50, 76), Vector2i(51, 66), Vector2i(50, 54)],
	[4, Vector2i(50, 54), Vector2i(49, 43), Vector2i(50, 32)],
	[4, Vector2i(50, 32), Vector2i(50, 14)],
	[4, Vector2i(50, 54), Vector2i(34, 57), Vector2i(18, 60)],
	[4, Vector2i(50, 54), Vector2i(66, 57), Vector2i(81, 60)],
	[4, Vector2i(18, 60), Vector2i(16, 46), Vector2i(19, 33)],
	[4, Vector2i(81, 60), Vector2i(84, 47), Vector2i(81, 34)],
	[4, Vector2i(18, 31), Vector2i(18, 14)],
	[4, Vector2i(81, 32), Vector2i(81, 14)],
	[3, Vector2i(19, 33), Vector2i(35, 35), Vector2i(50, 32)],
	[3, Vector2i(81, 34), Vector2i(66, 34), Vector2i(50, 32)],
	[3, Vector2i(50, 76), Vector2i(32, 75), Vector2i(20, 65)],
	[3, Vector2i(50, 76), Vector2i(68, 76), Vector2i(80, 65)],
]
const ROADS: Array[Array] = [
	[Vector2i(50, 76), Vector2i(51, 66), Vector2i(50, 54), Vector2i(49, 43), Vector2i(50, 24)],
	[Vector2i(50, 54), Vector2i(66, 57), Vector2i(76, 59)],
]
const POOLS: Array[Array] = [
	[Vector2i(11, 38), Vector2(2.6, 1.6)],
	[Vector2i(27, 29), Vector2(2.4, 1.5)],
	[Vector2i(90, 37), Vector2(2.4, 1.5)],
]

const ENEMIES: Dictionary[String, String] = {
	"spider": "res://src/entities/enemies/cave_spider.tscn",
	"bat": "res://src/entities/enemies/cave_bat.tscn",
	"wisp": "res://src/entities/enemies/wisp.tscn",
	"gnawer": "res://src/entities/enemies/gnawer.tscn",
	"silk_clutch": "res://src/entities/enemies/nest/silk_clutch.tscn",
	"gnawer_mound": "res://src/entities/enemies/nest/gnawer_mound.tscn",
	"rootknot": "res://src/entities/enemies/boss/rootknot.tscn",
	"gnawjaw": "res://src/entities/enemies/boss/gnawjaw.tscn",
	"overburden": "res://src/entities/enemies/boss/overburden.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(76, 50), &"rich_iron_vein"],
	[Vector2i(12, 26), &"rich_iron_vein"],
	[Vector2i(46, 27), &"rich_iron_vein"],
	[Vector2i(25, 53), &"rich_iron_vein"],
	[Vector2i(91, 30), &"rich_iron_vein"],
]
const CAMPS: Array[Array] = [
	# The Old Nest
	[Vector2i(24, 56), 2, ["spider", "spider", "spider"], ""],
	[Vector2i(12, 57), 2, ["silk_clutch", "spider", "spider"], ""],
	[Vector2i(17, 66), 2, ["silk_clutch", "spider"], ""],
	# The Root Galleries
	[Vector2i(24, 36), 2, ["spider", "bat", "bat"], ""],
	[Vector2i(13, 32), 3, ["wisp", "bat"], ""],
	# The Ore Cut: close the mounds or the gnawers keep coming
	[Vector2i(76, 64), 2, ["gnawer_mound", "gnawer"], ""],
	[Vector2i(87, 57), 2, ["gnawer_mound", "gnawer", "gnawer"], ""],
	# The Long Drift
	[Vector2i(75, 36), 3, ["gnawer", "gnawer", "gnawer"], ""],
	[Vector2i(87, 32), 3, ["gnawer_mound", "bat", "bat"], ""],
	# The Winch
	[Vector2i(44, 33), 3, ["gnawer", "spider", "spider"], ""],
	# Patrols
	[Vector2i(33, 75), 2, ["bat", "bat"], [Vector2i(33, 75), Vector2i(25, 69)]],
	[Vector2i(67, 76), 2, ["gnawer", "gnawer"], [Vector2i(67, 76), Vector2i(76, 69)]],
	[Vector2i(66, 34), 3, ["bat", "bat"], [Vector2i(70, 34), Vector2i(58, 33)]],
]
const WAYSTONES: Array[Array] = [
	["burrows_mouth", "Mouth Waystone", Vector2i(46, 74), true],
	["burrows_propside", "Propside Waystone", Vector2i(53, 58), false],
	["burrows_winch", "Winch Waystone", Vector2i(56, 33), false],
]
const LANDMARKS: Array[Array] = [["propside", "Propside", Vector2i(50, 54)]]
const REST: Vector2i = Vector2i(46, 56)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(50, 78), "FromHub": Vector2i(50, 78), "FromBelow": Vector2i(53, 78)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(54, 74),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBurrows",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"StairsDown",
		Vector2i(43, 8),
		Rect2i(9, 3, 1, 1),
		"res://src/world/dungeons/hollow.tscn",
		"FromAbove",
		"Descend",
		"Down to the Hollow",
		"SpoilPit",
		"The spoil has buried the stairs. It would have to get up first."
	],
	[
		"WaystoneDeep",
		Vector2i(57, 8),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBurrows",
		"Return",
		"Waystone: back outside",
		"SpoilPit",
		"The waystone is dark while the Overburden stands."
	],
]
const SEAL_TITLE: String = "The winch gate"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(49, 23)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(47, 28), Vector2i(54, 28)]

const NPCS: Array[Array] = [
	[
		"Foreman",
		"Foreman Dagna",
		Vector2i(48, 51),
		"foreman",
		[
			"Props on the left, props on the right, and pray for the middle.",
			"Nobody digs until I say so. I haven't said so.",
		]
	],
	["Trader", "Bram the Cook", Vector2i(57, 53), "cook", []],
	[
		"Miner",
		"Ives",
		Vector2i(42, 53),
		"miner",
		[
			"Hear the scratching? When the ground heaps up, break the heap. More come out of it.",
			"The big one can't see. It runs at noise. Stand still, step aside, hit it in the back.",
			"Either beast dead frees the winch. You choose which.",
		]
	],
]
const STASH: Vector2i = Vector2i(59, 56)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(57, 77)

const PLACED: Array[Array] = [
	# Propside
	["mine_timber", Vector2i(51, 63)],
	["mine_timber", Vector2i(49, 46)],
	["village_tent", Vector2i(40, 52)],
	["village_tent", Vector2i(40, 58)],
	["village_tent", Vector2i(61, 54)],
	["market_stall", Vector2i(57, 50)],
	["mine_crates", Vector2i(44, 49)],
	["mine_crates", Vector2i(59, 59)],
	["mine_cart", Vector2i(56, 61)],
	["pit_lamp", Vector2i(47, 60)],
	["pit_lamp", Vector2i(53, 49)],
	["pit_lamp", Vector2i(45, 52)],
	["pit_lamp", Vector2i(55, 55)],
	["pit_lamp", Vector2i(37, 55)],
	["pit_lamp", Vector2i(63, 58)],
	["pit_lamp", Vector2i(44, 60)],
	# The Mouth
	["mourner_statue", Vector2i(57, 76)],
	["pit_lamp", Vector2i(48, 72)],
	["mine_crates", Vector2i(43, 78)],
	# The Ore Cut and the Long Drift
	["mine_cart", Vector2i(72, 62)],
	["mine_timber", Vector2i(83, 50)],
	["pit_lamp", Vector2i(79, 58)],
	["ore_lode", Vector2i(90, 61)],
	["ore_lode", Vector2i(82, 67)],
	["mine_cart", Vector2i(80, 38)],
	# The Winch
	["mine_timber", Vector2i(43, 29)],
	["mine_crates", Vector2i(58, 30)],
	["pit_lamp", Vector2i(53, 37)],
	# The lairs
	["great_root", Vector2i(10, 9)],
	["great_root", Vector2i(25, 9)],
	["great_root", Vector2i(10, 17)],
	["pale_bloom", Vector2i(24, 17)],
	["pale_bloom", Vector2i(13, 8)],
	["ore_lode", Vector2i(73, 9)],
	["spoil_heap", Vector2i(89, 9)],
	["mine_cart", Vector2i(74, 17)],
	["spoil_heap", Vector2i(40, 14)],
	["spoil_heap", Vector2i(60, 14)],
	["mine_cart", Vector2i(41, 18)],
	["ore_lode", Vector2i(59, 18)],
]
const BANNERS: Array[Vector2i] = []
const SCATTER: Dictionary[String, Array] = {
	"The Old Nest": [["cocoon", 7], ["floor_web", 7], ["rubble", 4], ["mine_timber", 1]],
	"The Root Galleries":
	[["great_root", 5], ["pale_bloom", 8], ["glowcap_small", 6], ["rubble", 3]],
	"The Ore Cut": [["ore_lode", 3], ["spoil_heap", 3], ["mine_crates", 2], ["rubble", 5]],
	"The Long Drift": [["ore_lode", 3], ["spoil_heap", 2], ["pit_lamp", 2], ["rubble", 4]],
	"The Winch": [["rubble", 4], ["spoil_heap", 1]],
	"The Mouth": [["rubble", 3], ["glowcap_small", 2]],
}
