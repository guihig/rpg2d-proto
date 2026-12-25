extends RefCounted
## Where everything is in the Sunken Cistern, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). The old kings kept a year of rain down
## here: the Great Basin in the middle with its lake, Dryfoot (the well folk's village)
## to the south-west, the sluices in the north-west and the lily pond in the north-east.
##
## The way through: the Long Steps -> the Basin, then around the lake either way. Old
## Brassback is up the west side, the Lotus Matron up the east; one dead boss opens the
## gate to the Cupbearer.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "cistern"
const TITLE: String = "The Sunken Cistern"
const FLAG: String = "reached_cistern"
const EXIT: String = "FromCistern"
const LEVELS: Vector2i = Vector2i(11, 12)
const SIZE: Vector2i = Vector2i(116, 98)
const SHOP: String = "res://data/shops/cistern_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/amberlands.tscn"
const DARKNESS: Color = Color(0.4, 0.5, 0.56)
const THEME: String = "cistern"
const TOWN: String = "Dryfoot"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "reed_hut"
const BANNER: String = "cup_banner"

const REGIONS: Array[Array] = [
	["The Long Steps", Vector2i(58, 88), Vector2(10, 5), "ruin"],
	["Dryfoot", Vector2i(26, 74), Vector2(15, 9), "town"],
	["The Great Basin", Vector2i(58, 54), Vector2(20, 12), "flood"],
	["The Reed Halls", Vector2i(94, 72), Vector2(14, 10), "moss"],
	["The Dripping Colonnade", Vector2i(19, 42), Vector2(13, 9), "flood"],
	["The Lotus Court", Vector2i(96, 40), Vector2(13, 8), "moss"],
	["The King's Stair", Vector2i(58, 31), Vector2(12, 5), "ruin"],
]
const LAIRS: Array[Array] = [
	["SluiceHall", "The Sluice Hall", Rect2i(6, 8, 22, 14), "brassback", 11, Vector2i(17, 13)],
	["LilyPond", "The Lily Pond", Rect2i(86, 7, 22, 14), "lotus_matron", 11, Vector2i(97, 12)],
	["CupRoom", "The Cup Room", Rect2i(46, 4, 25, 15), "cupbearer", 12, Vector2i(58, 10)],
]
const LIEUTENANTS: Array[String] = ["brassback", "lotus_matron"]
const FINAL: String = "cupbearer"
const WAYS: Array[Array] = [
	[4, Vector2i(58, 88), Vector2i(58, 72), Vector2i(46, 62), Vector2i(43, 54)],
	[4, Vector2i(43, 54), Vector2i(49, 45), Vector2i(58, 38), Vector2i(58, 31)],
	[4, Vector2i(58, 72), Vector2i(70, 62), Vector2i(73, 54), Vector2i(67, 45), Vector2i(58, 38)],
	[4, Vector2i(58, 31), Vector2i(58, 13)],
	[4, Vector2i(46, 62), Vector2i(36, 69), Vector2i(26, 74)],
	[4, Vector2i(70, 62), Vector2i(82, 68), Vector2i(94, 72)],
	[4, Vector2i(26, 74), Vector2i(22, 58), Vector2i(19, 42)],
	[4, Vector2i(94, 72), Vector2i(98, 56), Vector2i(96, 40)],
	[4, Vector2i(17, 40), Vector2i(17, 17)],
	[4, Vector2i(97, 38), Vector2i(97, 16)],
	[3, Vector2i(19, 42), Vector2i(32, 47), Vector2i(43, 54)],
	[3, Vector2i(96, 40), Vector2i(84, 47), Vector2i(73, 54)],
	[3, Vector2i(58, 88), Vector2i(42, 88), Vector2i(29, 80)],
	[3, Vector2i(58, 88), Vector2i(76, 87), Vector2i(90, 78)],
]
const ROADS: Array[Array] = [
	[
		Vector2i(58, 88),
		Vector2i(58, 72),
		Vector2i(46, 62),
		Vector2i(43, 54),
		Vector2i(49, 45),
		Vector2i(58, 38),
		Vector2i(58, 23),
	],
	[Vector2i(46, 62), Vector2i(36, 69), Vector2i(26, 74)],
]
const POOLS: Array[Array] = [
	# The lake in the Great Basin
	[Vector2i(58, 54), Vector2(10.0, 5.2)],
	[Vector2i(83, 76), Vector2(2.6, 1.7)],
	[Vector2i(101, 78), Vector2(3.4, 1.9)],
	[Vector2i(103, 67), Vector2(2.6, 1.8)],
	[Vector2i(12, 47), Vector2(3.0, 1.8)],
	[Vector2i(27, 37), Vector2(2.6, 1.6)],
	[Vector2i(103, 44), Vector2(3.0, 1.7)],
	[Vector2i(88, 36), Vector2(2.6, 1.6)],
	[Vector2i(90, 18), Vector2(2.4, 1.4)],
	[Vector2i(104, 18), Vector2(2.4, 1.4)],
	[Vector2i(14, 80), Vector2(2.4, 1.4)],
]

const GULPER: String = "gulper"
const SPOUTLING: String = "spoutling"
const KEEPER: String = "drowned_keeper"
const CLUTCH: String = "spawn_clutch"
const ENEMIES: Dictionary[String, String] = {
	GULPER: "res://src/entities/enemies/gulper.tscn",
	SPOUTLING: "res://src/entities/enemies/spoutling.tscn",
	KEEPER: "res://src/entities/enemies/drowned_keeper.tscn",
	CLUTCH: "res://src/entities/enemies/nest/spawn_clutch.tscn",
	"crab": "res://src/entities/enemies/tide_crab.tscn",
	"brassback": "res://src/entities/enemies/boss/brassback.tscn",
	"lotus_matron": "res://src/entities/enemies/boss/lotus_matron.tscn",
	"cupbearer": "res://src/entities/enemies/boss/cupbearer.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(8, 37), &"rich_amber_vein"],
	[Vector2i(87, 65), &"rich_amber_vein"],
	[Vector2i(55, 27), &"rich_amber_vein"],
	[Vector2i(105, 35), &"rich_amber_vein"],
	[Vector2i(101, 63), &"rich_amber_vein"],
]
## Blind carp, in water nobody has seen the bottom of: see fishing_spots.gd.
const FISHING: Array[Array] = [
	[&"fish_carp", "water", 2, Rect2i(46, 47, 26, 15)],
	[&"fish_carp", "water", 2, Rect2i(78, 62, 32, 20)],
	[&"fish_carp", "water", 1, Rect2i(6, 34, 26, 18)],
]
const CAMPS: Array[Array] = [
	# The Reed Halls: break the spawn or the gulpers keep coming
	[Vector2i(88, 71), 11, [GULPER, GULPER, SPOUTLING], ""],
	[Vector2i(100, 72), 11, [CLUTCH, GULPER], ""],
	[Vector2i(93, 79), 11, [CLUTCH, GULPER, GULPER], ""],
	# The Lotus Court
	[Vector2i(91, 42), 11, [KEEPER, GULPER, GULPER], ""],
	[Vector2i(102, 39), 11, [CLUTCH, CLUTCH], ""],
	# The Dripping Colonnade
	[Vector2i(24, 44), 11, [KEEPER, SPOUTLING], ""],
	[Vector2i(12, 40), 11, [SPOUTLING, SPOUTLING, "crab"], ""],
	# The Great Basin
	[Vector2i(66, 63), 11, ["crab", "crab"], ""],
	[Vector2i(77, 57), 11, [KEEPER, SPOUTLING, GULPER], ""],
	[Vector2i(50, 60), 11, [SPOUTLING, SPOUTLING], ""],
	# The King's Stair
	[Vector2i(52, 32), 12, [KEEPER, KEEPER, GULPER], ""],
	# Patrols
	[Vector2i(76, 87), 11, [GULPER, GULPER], [Vector2i(74, 87), Vector2i(86, 81)]],
	[Vector2i(22, 58), 11, [KEEPER, "crab"], [Vector2i(22, 58), Vector2i(20, 48)]],
	[Vector2i(84, 47), 11, [KEEPER, GULPER], [Vector2i(86, 46), Vector2i(76, 52)]],
]
const WAYSTONES: Array[Array] = [
	["cistern_steps", "Long Steps Waystone", Vector2i(54, 87), true],
	["cistern_dryfoot", "Dryfoot Waystone", Vector2i(29, 77), false],
	["cistern_stair", "King's Stair Waystone", Vector2i(64, 32), false],
]
const LANDMARKS: Array[Array] = [["dryfoot", "Dryfoot", Vector2i(26, 74)]]
const REST: Vector2i = Vector2i(22, 76)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(58, 90), "FromHub": Vector2i(58, 90)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(62, 86),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromCistern",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(66, 7),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromCistern",
		"Return",
		"Waystone: back outside",
		"CupRoom",
		"The waystone is under water while the Cupbearer pours."
	],
]
const SEAL_TITLE: String = "The king's water gate"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(57, 23)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(55, 28), Vector2i(62, 28)]

const NPCS: Array[Array] = [
	[
		"Wellwarden",
		"Wellwarden Ishka",
		Vector2i(24, 71),
		"wellwarden",
		[
			"Every well in the Amberlands drinks from this room. Remember that before you spit.",
			"The water was knee-deep when I was a girl. Dryfoot was a joke then.",
		]
	],
	["Trader", "Pell of the Buckets", Vector2i(33, 73), "bucketeer", []],
	[
		"Frogger",
		"Little Osk",
		Vector2i(18, 73),
		"frogger",
		[
			"If the jelly shivers, pop it. It is about to be a frog, and then three frogs.",
			"The big turtle can't turn when he runs. Let him hit the wall. I do.",
			"When the lily lady puffs up, stop her or stand somewhere dry.",
		]
	],
]
const STASH: Vector2i = Vector2i(35, 76)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(65, 89)

const PLACED: Array[Array] = [
	# Dryfoot
	["reed_hut", Vector2i(16, 70)],
	["reed_hut", Vector2i(21, 69)],
	["reed_hut", Vector2i(17, 78)],
	["reed_hut", Vector2i(35, 79)],
	["market_stall", Vector2i(33, 70)],
	["village_well", Vector2i(29, 71)],
	["great_jar", Vector2i(36, 73)],
	["great_jar", Vector2i(31, 68)],
	["tile_lamp", Vector2i(23, 74)],
	["tile_lamp", Vector2i(29, 74)],
	["tile_lamp", Vector2i(20, 80)],
	["tile_lamp", Vector2i(32, 80)],
	["tile_lamp", Vector2i(38, 70)],
	["tile_lamp", Vector2i(13, 74)],
	# The Long Steps
	["water_king", Vector2i(65, 88)],
	["water_king", Vector2i(51, 88)],
	["tile_lamp", Vector2i(54, 91)],
	["tile_lamp", Vector2i(62, 91)],
	# The Great Basin: columns around the lake
	["cistern_pillar", Vector2i(46, 52)],
	["cistern_pillar", Vector2i(46, 57)],
	["cistern_pillar", Vector2i(70, 52)],
	["cistern_pillar", Vector2i(69, 58)],
	["cistern_pillar", Vector2i(53, 47)],
	["cistern_pillar", Vector2i(63, 47)],
	["cistern_pillar", Vector2i(53, 62)],
	["cistern_pillar", Vector2i(63, 62)],
	["tile_lamp", Vector2i(58, 47)],
	["tile_lamp", Vector2i(58, 62)],
	["tile_lamp", Vector2i(40, 57)],
	["tile_lamp", Vector2i(76, 52)],
	# The Dripping Colonnade
	["cistern_pillar", Vector2i(13, 37)],
	["cistern_pillar", Vector2i(22, 37)],
	["cistern_pillar", Vector2i(13, 44)],
	["cistern_pillar", Vector2i(22, 47)],
	["sluice_wheel", Vector2i(27, 42)],
	["tile_lamp", Vector2i(17, 48)],
	# The Reed Halls and the Lotus Court
	["tile_lamp", Vector2i(90, 67)],
	["tile_lamp", Vector2i(98, 66)],
	["broken_pillar", Vector2i(88, 79)],
	["cistern_pillar", Vector2i(92, 37)],
	["cistern_pillar", Vector2i(102, 36)],
	["tile_lamp", Vector2i(93, 45)],
	# The King's Stair
	["water_king", Vector2i(50, 31)],
	["water_king", Vector2i(66, 30)],
	["tile_lamp", Vector2i(53, 28)],
	["tile_lamp", Vector2i(63, 29)],
	# The lairs
	["sluice_wheel", Vector2i(9, 11)],
	["sluice_wheel", Vector2i(25, 11)],
	["cistern_pillar", Vector2i(9, 18)],
	["cistern_pillar", Vector2i(25, 18)],
	["tile_lamp", Vector2i(13, 10)],
	["tile_lamp", Vector2i(21, 10)],
	["reeds", Vector2i(88, 14)],
	["reeds", Vector2i(106, 14)],
	["lily_pads", Vector2i(90, 10)],
	["lily_pads", Vector2i(104, 10)],
	["glow_lily", Vector2i(94, 9)],
	["glow_lily", Vector2i(100, 9)],
	["glow_lily", Vector2i(93, 18)],
	["glow_lily", Vector2i(101, 18)],
	["water_king", Vector2i(49, 9)],
	["great_jar", Vector2i(53, 6)],
	["great_jar", Vector2i(55, 6)],
	["great_jar", Vector2i(61, 6)],
	["great_jar", Vector2i(63, 6)],
	["cistern_pillar", Vector2i(49, 16)],
	["cistern_pillar", Vector2i(68, 16)],
	["tile_lamp", Vector2i(58, 6)],
	["tile_lamp", Vector2i(54, 17)],
	["tile_lamp", Vector2i(63, 17)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(52, 4), Vector2i(56, 4), Vector2i(60, 4), Vector2i(64, 4)
]
const SCATTER: Dictionary[String, Array] = {
	"The Reed Halls": [["reeds", 16], ["glow_lily", 9], ["lily_pads", 4], ["broken_pillar", 2]],
	"The Lotus Court": [["glow_lily", 12], ["reeds", 7], ["lily_pads", 5]],
	"The Dripping Colonnade": [["broken_pillar", 3], ["great_jar", 4], ["reeds", 5], ["rubble", 3]],
	"The Great Basin": [["broken_pillar", 3], ["reeds", 8], ["glow_lily", 5], ["great_jar", 3]],
	"The King's Stair": [["great_jar", 2], ["rubble", 2], ["reeds", 2]],
	"The Long Steps": [["rubble", 2], ["reeds", 3]],
	"Dryfoot": [["reeds", 4]],
}
