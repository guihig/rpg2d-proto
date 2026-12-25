extends RefCounted
## Where everything is in the Drowned Belfry, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). The bell town's tower slid off
## Bellcliff in one piece and went on being a tower: you come in through a broken
## stair in the north-west and go DOWN, so its last boss is at the bottom of the map.
## Ropewalk is what the bell ringers' families made of the ropes that were left.
##
## The way through: the Broken Stair -> Ropewalk -> the Flooded Nave. Old Clapperclaw
## is down the west side past the cloister, the Drowned Organist up in the loft to the
## north-east; one dead boss opens the grate to the Bell Pit.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "belfry"
const TITLE: String = "The Drowned Belfry"
const FLAG: String = "reached_belfry"
const EXIT: String = "FromBelfry"
const LEVELS: Vector2i = Vector2i(8, 9)
const SIZE: Vector2i = Vector2i(112, 102)
const SHOP: String = "res://data/shops/belfry_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/skerrows.tscn"
const DARKNESS: Color = Color(0.42, 0.46, 0.62)
const THEME: String = "belfry"
const TOWN: String = "Ropewalk"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "ringer_hut"
const BANNER: String = "belfry_banner"

const REGIONS: Array[Array] = [
	["The Broken Stair", Vector2i(18, 13), Vector2(11, 6), "ruin"],
	["Ropewalk", Vector2i(52, 27), Vector2(17, 9), "town"],
	["The Kelp Cloister", Vector2i(19, 47), Vector2(13, 10), "moss"],
	["The Flooded Nave", Vector2i(55, 58), Vector2(20, 11), "flood"],
	["The Ringers' Gallery", Vector2i(94, 38), Vector2(13, 9), "ruin"],
	["The Barnacle Crypt", Vector2i(93, 69), Vector2(14, 10), "mud"],
]
const LAIRS: Array[Array] = [
	["Foundry", "The Bell Foundry", Rect2i(8, 74, 22, 14), "clapperclaw", 8, Vector2i(19, 82)],
	["OrganLoft", "The Organ Loft", Rect2i(84, 7, 22, 14), "drowned_organist", 8, Vector2i(95, 12)],
	["BellPit", "The Bell Pit", Rect2i(42, 81, 27, 16), "thirteenth_bell", 9, Vector2i(55, 90)],
]
const LIEUTENANTS: Array[String] = ["clapperclaw", "drowned_organist"]
const FINAL: String = "thirteenth_bell"
const WAYS: Array[Array] = [
	[4, Vector2i(18, 13), Vector2i(34, 17), Vector2i(52, 27)],
	[4, Vector2i(52, 27), Vector2i(54, 40), Vector2i(43, 50), Vector2i(41, 58)],
	[4, Vector2i(41, 58), Vector2i(46, 66), Vector2i(55, 69)],
	[4, Vector2i(54, 42), Vector2i(66, 50), Vector2i(69, 58), Vector2i(64, 66), Vector2i(55, 69)],
	[4, Vector2i(55, 69), Vector2i(55, 88)],
	[4, Vector2i(18, 13), Vector2i(15, 30), Vector2i(19, 47)],
	[4, Vector2i(19, 47), Vector2i(19, 80)],
	[4, Vector2i(52, 27), Vector2i(74, 32), Vector2i(94, 38)],
	[4, Vector2i(95, 38), Vector2i(95, 14)],
	[4, Vector2i(94, 38), Vector2i(98, 53), Vector2i(93, 69)],
	[3, Vector2i(19, 47), Vector2i(31, 53), Vector2i(41, 58)],
	[3, Vector2i(69, 58), Vector2i(82, 62), Vector2i(93, 69)],
	[3, Vector2i(29, 81), Vector2i(35, 74), Vector2i(43, 65)],
]
const ROADS: Array[Array] = [
	[Vector2i(18, 13), Vector2i(34, 17), Vector2i(52, 27)],
	[
		Vector2i(52, 27),
		Vector2i(54, 40),
		Vector2i(43, 50),
		Vector2i(41, 58),
		Vector2i(46, 66),
		Vector2i(55, 69),
		Vector2i(55, 80),
	],
]
const POOLS: Array[Array] = [
	# The nave's floor gave way: the pews stand around a lake
	[Vector2i(55, 58), Vector2(9.5, 4.8)],
	[Vector2i(12, 50), Vector2(3.2, 1.9)],
	[Vector2i(27, 42), Vector2(2.6, 1.6)],
	[Vector2i(24, 9), Vector2(2.2, 1.3)],
	[Vector2i(86, 73), Vector2(3.2, 1.9)],
	[Vector2i(101, 64), Vector2(3.0, 1.8)],
	[Vector2i(100, 75), Vector2(2.4, 1.5)],
	[Vector2i(103, 42), Vector2(2.2, 1.3)],
	[Vector2i(41, 32), Vector2(2.2, 1.3)],
	[Vector2i(12, 78), Vector2(2.2, 1.3)],
]

const DIVER: String = "bell_diver"
const LOUSE: String = "bell_louse"
const GLIMMER: String = "glimmerjaw"
const CHORISTER: String = "sunken_chorister"
const CLUTCH: String = "barnacle_clutch"
const ENEMIES: Dictionary[String, String] = {
	DIVER: "res://src/entities/enemies/bell_diver.tscn",
	LOUSE: "res://src/entities/enemies/bell_louse.tscn",
	GLIMMER: "res://src/entities/enemies/glimmerjaw.tscn",
	CHORISTER: "res://src/entities/enemies/sunken_chorister.tscn",
	CLUTCH: "res://src/entities/enemies/nest/barnacle_clutch.tscn",
	"toll": "res://src/entities/enemies/tollshade.tscn",
	"clapperclaw": "res://src/entities/enemies/boss/clapperclaw.tscn",
	"drowned_organist": "res://src/entities/enemies/boss/drowned_organist.tscn",
	"thirteenth_bell": "res://src/entities/enemies/boss/thirteenth_bell.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(28, 49), &"rich_iron_vein"],
	[Vector2i(88, 34), &"rich_obsidian_vein"],
	[Vector2i(105, 70), &"rich_obsidian_vein"],
	[Vector2i(84, 66), &"rich_coal_vein"],
	[Vector2i(13, 41), &"rich_iron_vein"],
]
## The sea came in with the tower, and the cod with the sea: see fishing_spots.gd.
const FISHING: Array[Array] = [
	[&"fish_cod", "water", 2, Rect2i(43, 51, 26, 14)],
	[&"fish_cod", "water", 1, Rect2i(82, 60, 24, 18)],
]
const CAMPS: Array[Array] = [
	# The Kelp Cloister: break the barnacles or the lice keep coming
	[Vector2i(13, 45), 8, [CLUTCH, LOUSE, LOUSE], ""],
	[Vector2i(24, 47), 8, [GLIMMER, LOUSE, LOUSE], ""],
	[Vector2i(16, 53), 8, [DIVER, GLIMMER], ""],
	# The Flooded Nave
	[Vector2i(47, 51), 8, [CHORISTER, DIVER], ""],
	[Vector2i(66, 52), 8, [GLIMMER, GLIMMER], ""],
	[Vector2i(48, 65), 8, [CHORISTER, DIVER, LOUSE], ""],
	[Vector2i(66, 63), 9, [DIVER, DIVER], ""],
	# The Ringers' Gallery
	[Vector2i(88, 39), 8, [DIVER, CHORISTER], ""],
	[Vector2i(100, 36), 8, ["toll", "toll"], ""],
	[Vector2i(96, 44), 8, [DIVER, GLIMMER, LOUSE], ""],
	# The Barnacle Crypt
	[Vector2i(87, 68), 8, [CLUTCH, CLUTCH], ""],
	[Vector2i(98, 69), 9, [CLUTCH, LOUSE, GLIMMER], ""],
	[Vector2i(92, 75), 9, [CHORISTER, "toll"], ""],
	# Patrols
	[Vector2i(15, 30), 8, [LOUSE, LOUSE], [Vector2i(16, 24), Vector2i(16, 37)]],
	[Vector2i(74, 32), 8, [DIVER, LOUSE], [Vector2i(71, 31), Vector2i(82, 34)]],
	[Vector2i(19, 65), 8, [DIVER, CHORISTER], [Vector2i(19, 60), Vector2i(19, 70)]],
	[Vector2i(35, 74), 9, [GLIMMER, LOUSE], [Vector2i(33, 77), Vector2i(41, 68)]],
]
const WAYSTONES: Array[Array] = [
	["belfry_stair", "Broken Stair Waystone", Vector2i(14, 14), true],
	["belfry_ropewalk", "Ropewalk Waystone", Vector2i(57, 30), false],
	["belfry_nave", "Flooded Nave Waystone", Vector2i(61, 67), false],
]
const LANDMARKS: Array[Array] = [["ropewalk", "Ropewalk", Vector2i(52, 27)]]
const REST: Vector2i = Vector2i(47, 30)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(18, 12), "FromHub": Vector2i(18, 12)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(20, 9),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBelfry",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(64, 86),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBelfry",
		"Return",
		"Waystone: back outside",
		"BellPit",
		"The waystone hums the same note as the bell. It will not let you go."
	],
]
const SEAL_TITLE: String = "The ringers' grate"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(54, 76)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(51, 67), Vector2i(58, 67)]

const NPCS: Array[Array] = [
	[
		"Ropemaster",
		"Ropemaster Signy",
		Vector2i(50, 24),
		"ropemaster",
		[
			"My grandmother rang the ninth. She said you hold the rope, you don't pull it.",
			"The tower went down in one night with everyone's best shoes in it. We came after the shoes.",
		]
	],
	["Trader", "Brass Bertil", Vector2i(60, 25), "bell_polisher", []],
	[
		"ChoirChild",
		"Little Runa",
		Vector2i(43, 26),
		"choir_child",
		[
			"The crab can't turn when he's running. He just hits things. It's quite musical.",
			"If the organ lady starts the long one, make her stop. Everybody falls over at the end.",
			"There were twelve bells. I counted the ropes. There are thirteen ropes.",
		]
	],
]
const STASH: Vector2i = Vector2i(64, 28)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(24, 14)

const PLACED: Array[Array] = [
	# Ropewalk
	["ringer_hut", Vector2i(41, 23)],
	["ringer_hut", Vector2i(46, 21)],
	["ringer_hut", Vector2i(57, 21)],
	["ringer_hut", Vector2i(64, 24)],
	["ringer_hut", Vector2i(62, 32)],
	["market_stall", Vector2i(60, 22)],
	["village_well", Vector2i(54, 24)],
	["bell_tower", Vector2i(50, 21)],
	["coral_lamp", Vector2i(48, 25)],
	["coral_lamp", Vector2i(57, 26)],
	["coral_lamp", Vector2i(39, 28)],
	["sea_candles", Vector2i(45, 33)],
	["coral_lamp", Vector2i(66, 29)],
	["sea_candles", Vector2i(52, 34)],
	# The Broken Stair
	["ringer_statue", Vector2i(12, 11)],
	["bell_tower", Vector2i(26, 14)],
	["coral_lamp", Vector2i(16, 9)],
	["coral_lamp", Vector2i(22, 17)],
	# The Kelp Cloister
	["ringer_statue", Vector2i(19, 41)],
	["coral_lamp", Vector2i(23, 53)],
	["coral_lamp", Vector2i(10, 47)],
	["glass_window", Vector2i(23, 43)],
	# The Flooded Nave: pews and lamps around the lake
	["choir_stall", Vector2i(51, 52)],
	["choir_stall", Vector2i(55, 52)],
	["choir_stall", Vector2i(59, 52)],
	["choir_stall", Vector2i(52, 65)],
	["choir_stall", Vector2i(57, 65)],
	["glass_window", Vector2i(51, 49)],
	["glass_window", Vector2i(59, 49)],
	["coral_lamp", Vector2i(45, 55)],
	["coral_lamp", Vector2i(65, 58)],
	["coral_lamp", Vector2i(38, 61)],
	["sea_candles", Vector2i(72, 60)],
	["sunken_bell", Vector2i(72, 55)],
	# The Ringers' Gallery
	["bell_tower", Vector2i(90, 34)],
	["bell_tower", Vector2i(99, 32)],
	["ringer_statue", Vector2i(85, 37)],
	["coral_lamp", Vector2i(92, 42)],
	["coral_lamp", Vector2i(99, 40)],
	# The Barnacle Crypt
	["ringer_statue", Vector2i(93, 63)],
	["coral_lamp", Vector2i(90, 70)],
	["coral_lamp", Vector2i(97, 73)],
	["sunken_bell", Vector2i(103, 68)],
	# The lairs
	["sunken_bell", Vector2i(12, 84)],
	["sunken_bell", Vector2i(26, 85)],
	["bell_tower", Vector2i(26, 81)],
	["coral_lamp", Vector2i(22, 77)],
	["coral_lamp", Vector2i(15, 85)],
	["organ_pipes", Vector2i(90, 11)],
	["organ_pipes", Vector2i(100, 11)],
	["choir_stall", Vector2i(88, 18)],
	["choir_stall", Vector2i(102, 18)],
	["sea_candles", Vector2i(93, 9)],
	["sea_candles", Vector2i(97, 9)],
	["coral_lamp", Vector2i(87, 14)],
	["coral_lamp", Vector2i(103, 14)],
	["ringer_statue", Vector2i(46, 86)],
	["bell_tower", Vector2i(46, 92)],
	["bell_tower", Vector2i(65, 92)],
	["coral_lamp", Vector2i(50, 84)],
	["coral_lamp", Vector2i(60, 84)],
	["coral_lamp", Vector2i(51, 95)],
	["coral_lamp", Vector2i(60, 95)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(90, 7), Vector2i(95, 7), Vector2i(100, 7), Vector2i(48, 81), Vector2i(62, 81)
]
const SCATTER: Dictionary[String, Array] = {
	"The Kelp Cloister": [["kelp", 14], ["anemone", 8], ["barnacles", 4]],
	"The Flooded Nave": [["kelp", 9], ["anemone", 7], ["sunken_bell", 2], ["rubble", 3]],
	"The Ringers' Gallery": [["kelp", 5], ["barnacles", 4], ["rubble", 4], ["sea_candles", 2]],
	"The Barnacle Crypt": [["barnacles", 10], ["anemone", 9], ["kelp", 6]],
	"The Broken Stair": [["rubble", 3], ["kelp", 3]],
	"Ropewalk": [["kelp", 4], ["anemone", 3]],
}
