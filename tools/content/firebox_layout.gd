extends RefCounted
## Where everything is in the Firebox, for tools/content/open_dungeon_builder.gd (all in map
## cells; format: hollow_layout.gd). The Boiler is the heart of the Brass Reach: its steam
## turns the shafts and its heat winds the Mainspring, which winds the city every morning.
## It has been getting hotter for years, and the firebox door is open from the inside. The
## stokers who went in to bank the fire never came out; they live in the Ashpan now, and keep
## it as low as they can.
##
## The way through is the boiler itself: in at the Firebox Door, south, up into the Ashpan.
## The Flue Wyrm coils in the Smokebox, south-west, past the Firegrate; the Bellows breathe in
## their room, north-west, past the Tube Bank; Sister Valve keeps the Valve Chamber, north-east,
## past the Steam Drum and the Superheater. Two of them let the Flue Ways' damper open, and
## below it, in the Heart, is the Mainspring.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "firebox"
const TITLE: String = "The Firebox"
const FLAG: String = "reached_firebox"
const EXIT: String = "FromFirebox"
const LEVELS: Vector2i = Vector2i(36, 37)
const SIZE: Vector2i = Vector2i(150, 130)
const SHOP: String = "res://data/shops/firebox_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/brass_reach.tscn"
const DARKNESS: Color = Color(0.5, 0.38, 0.32)
const THEME: String = "firebox"
const TOWN: String = "The Ashpan"
const LIQUID: String = "lava"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "stoker_hut"
const BANNER: String = "firebox_banner"

const REGIONS: Array[Array] = [
	["The Firebox Door", Vector2i(75, 118), Vector2(11, 6), "ruin"],
	["The Ashpan", Vector2i(75, 96), Vector2(18, 8), "town"],
	["The Firegrate", Vector2i(26, 90), Vector2(13, 10), "ruin"],
	["The Steam Drum", Vector2i(124, 90), Vector2(13, 10), "ruin"],
	["The Tube Bank", Vector2i(28, 44), Vector2(12, 10), "ruin"],
	["The Superheater", Vector2i(122, 44), Vector2(12, 10), "ruin"],
	["The Flue Ways", Vector2i(75, 22), Vector2(20, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["BellowsRoom", "The Bellows Room", Rect2i(6, 6, 26, 16), "the_bellows", 36, Vector2i(18, 13)],
	[
		"ValveChamber",
		"The Valve Chamber",
		Rect2i(118, 6, 26, 16),
		"sister_valve",
		36,
		Vector2i(130, 13)
	],
	["Smokebox", "The Smokebox", Rect2i(4, 108, 26, 16), "flue_wyrm", 36, Vector2i(16, 114)],
	[
		"Heart",
		"The Heart of the Boiler",
		Rect2i(58, 46, 34, 22),
		"the_mainspring",
		37,
		Vector2i(75, 56)
	],
]
const LIEUTENANTS: Array[String] = ["the_bellows", "sister_valve", "flue_wyrm"]
const FINAL: String = "the_mainspring"
const WAYS: Array[Array] = [
	[4, Vector2i(75, 118), Vector2i(75, 96)],
	[4, Vector2i(60, 96), Vector2i(26, 90)],
	[4, Vector2i(90, 96), Vector2i(124, 90)],
	[4, Vector2i(26, 82), Vector2i(28, 44)],
	[4, Vector2i(124, 82), Vector2i(122, 44)],
	[4, Vector2i(28, 36), Vector2i(19, 16)],
	[4, Vector2i(122, 36), Vector2i(130, 16)],
	[4, Vector2i(38, 38), Vector2i(57, 24)],
	[4, Vector2i(112, 38), Vector2i(93, 24)],
	[4, Vector2i(20, 98), Vector2i(16, 112)],
	[4, Vector2i(75, 26), Vector2i(75, 52)],
	[3, Vector2i(40, 96), Vector2i(64, 112)],
	[3, Vector2i(110, 96), Vector2i(86, 114)],
]
const ROADS: Array[Array] = [
	[Vector2i(75, 120), Vector2i(75, 96), Vector2i(57, 95), Vector2i(26, 90), Vector2i(16, 105)],
	[Vector2i(75, 96), Vector2i(124, 90), Vector2i(122, 44), Vector2i(130, 22)],
	[Vector2i(26, 90), Vector2i(28, 44), Vector2i(19, 22)],
	[Vector2i(28, 44), Vector2i(57, 24), Vector2i(93, 24), Vector2i(122, 44)],
	[Vector2i(75, 24), Vector2i(75, 45)],
]
const POOLS: Array[Array] = [
	# Where the fire has eaten through the grate (none in the lairs: a hero backing away
	# from a boss should not back into one)
	[Vector2i(16, 94), Vector2(3.0, 1.7)],
	[Vector2i(35, 96), Vector2(2.6, 1.5)],
	[Vector2i(133, 96), Vector2(3.0, 1.7)],
	[Vector2i(114, 84), Vector2(2.4, 1.4)],
	[Vector2i(20, 50), Vector2(2.8, 1.6)],
	[Vector2i(130, 50), Vector2(2.8, 1.6)],
	[Vector2i(62, 18), Vector2(2.6, 1.4)],
]

const RAKER: String = "ash_raker"
const THROWER: String = "spark_thrower"
const TENDER: String = "valve_tender"
const CLINKER: String = "clinkerling"
const NEST: String = "coal_scuttle"
const SCALD: String = "scaldling"
const ENEMIES: Dictionary[String, String] = {
	RAKER: "res://src/entities/enemies/ash_raker.tscn",
	THROWER: "res://src/entities/enemies/spark_thrower.tscn",
	TENDER: "res://src/entities/enemies/valve_tender.tscn",
	CLINKER: "res://src/entities/enemies/clinkerling.tscn",
	NEST: "res://src/entities/enemies/nest/coal_scuttle.tscn",
	SCALD: "res://src/entities/enemies/scaldling.tscn",
	"the_bellows": "res://src/entities/enemies/boss/the_bellows.tscn",
	"sister_valve": "res://src/entities/enemies/boss/sister_valve.tscn",
	"flue_wyrm": "res://src/entities/enemies/boss/flue_wyrm.tscn",
	"the_mainspring": "res://src/entities/enemies/boss/the_mainspring.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(16, 90), &"rich_obdurite_vein"],
	[Vector2i(135, 88), &"rich_obdurite_vein"],
	[Vector2i(18, 40), &"rich_galvan_vein"],
	[Vector2i(113, 40), &"rich_obdurite_vein"],
	[Vector2i(86, 18), &"rich_galvan_vein"],
]
const CAMPS: Array[Array] = [
	# The Firegrate
	[Vector2i(20, 86), 36, [NEST, CLINKER, CLINKER], ""],
	[Vector2i(32, 88), 36, [RAKER, THROWER], ""],
	[Vector2i(27, 97), 36, [TENDER, SCALD], ""],
	# The Steam Drum
	[Vector2i(118, 87), 36, [TENDER, RAKER], ""],
	[Vector2i(130, 86), 36, [THROWER, THROWER], ""],
	[Vector2i(124, 97), 36, [NEST, CLINKER, CLINKER], ""],
	# The Tube Bank
	[Vector2i(23, 41), 36, [RAKER, TENDER], ""],
	[Vector2i(34, 48), 36, [SCALD, THROWER], ""],
	# The Superheater: it is not a figure of speech
	[Vector2i(116, 42), 36, [NEST, CLINKER, SCALD], ""],
	[Vector2i(128, 46), 36, [RAKER, THROWER], ""],
	# The Flue Ways
	[Vector2i(62, 23), 36, [TENDER, THROWER], ""],
	[Vector2i(88, 21), 36, [RAKER, SCALD], ""],
	# Patrols
	[Vector2i(27, 64), 36, [RAKER, CLINKER], [Vector2i(27, 70), Vector2i(28, 58)]],
	[Vector2i(123, 64), 36, [THROWER, CLINKER], [Vector2i(123, 70), Vector2i(123, 58)]],
	[Vector2i(47, 31), 36, [TENDER, CLINKER, CLINKER], [Vector2i(43, 34), Vector2i(52, 28)]],
	[Vector2i(103, 31), 36, [SCALD, CLINKER], [Vector2i(107, 34), Vector2i(98, 28)]],
	[Vector2i(44, 94), 36, [RAKER, THROWER], [Vector2i(40, 93), Vector2i(50, 95)]],
	[Vector2i(104, 94), 36, [CLINKER, CLINKER], [Vector2i(100, 95), Vector2i(110, 93)]],
]
const WAYSTONES: Array[Array] = [
	["firebox_door", "Firebox Door Waystone", Vector2i(82, 114), true],
	["firebox_ashpan", "Ashpan Waystone", Vector2i(86, 100), false],
	["firebox_tubes", "Tube Bank Waystone", Vector2i(34, 40), false],
	["firebox_flues", "Flue Ways Waystone", Vector2i(82, 19), false],
]
const LANDMARKS: Array[Array] = [["ashpan", "The Ashpan", Vector2i(75, 96)]]
const REST: Vector2i = Vector2i(83, 98)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(75, 121), "FromHub": Vector2i(75, 121)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(68, 115),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromFirebox",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(86, 51),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromFirebox",
		"Return",
		"Waystone: back outside",
		"Heart",
		"The waystone ticks as it cools. It has been wound a little tighter than it likes."
	],
]
const SEAL_TITLE: String = "The damper"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 38)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(69, 27), Vector2i(81, 27), Vector2i(75, 18)]

const NPCS: Array[Array] = [
	[
		"Stoker",
		"Head Stoker Inga Flue",
		Vector2i(70, 92),
		"inga_flue",
		[
			"The Ashpan. Mind the grate, it's hot, and mind the ash, it's hotter. Welcome.",
			"We came in to bank the fire. Forty years ago. It's still not banked. We're still here.",
		]
	],
	["Trader", "Old Bram Cinder", Vector2i(82, 92), "bram_cinder", []],
	[
		"Child",
		"Kettle",
		Vector2i(67, 96),
		"kettle",
		[
			"I was born in here. Outside is cold, everyone says. I'd like to see cold. Once.",
			"The Bellows breathe in before they blow. When the leather fills, get behind something.",
			"Sister Valve screams when she's full. Make her stop talking and she can't let it out.",
		]
	],
]
const STASH: Vector2i = Vector2i(65, 99)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(81, 121)

const PLACED: Array[Array] = [
	# The Ashpan: the stokers' huts, built of fire brick
	["stoker_hut", Vector2i(60, 95)],
	["stoker_hut", Vector2i(89, 95)],
	["stoker_hut", Vector2i(70, 100)],
	["coal_heap_big", Vector2i(76, 92)],
	["ember_lamp", Vector2i(66, 92)],
	["ember_lamp", Vector2i(85, 92)],
	["ember_lamp", Vector2i(75, 101)],
	["ember_lamp", Vector2i(80, 101)],
	# The Firebox Door
	["grate_bars", Vector2i(68, 121)],
	["grate_bars", Vector2i(84, 120)],
	["ember_lamp", Vector2i(71, 116)],
	["ember_lamp", Vector2i(79, 116)],
	# The Firegrate
	["grate_bars", Vector2i(17, 88)],
	["grate_bars", Vector2i(35, 85)],
	["coal_heap_big", Vector2i(30, 94)],
	["ember_lamp", Vector2i(24, 85)],
	["ember_lamp", Vector2i(20, 97)],
	# The Steam Drum
	["steam_pipe", Vector2i(115, 92)],
	["steam_pipe", Vector2i(117, 97)],
	["pressure_gauge", Vector2i(127, 83)],
	["ember_lamp", Vector2i(121, 94)],
	["ember_lamp", Vector2i(130, 92)],
	# The Tube Bank
	["boiler_tubes", Vector2i(19, 44)],
	["boiler_tubes", Vector2i(36, 40)],
	["steam_pipe", Vector2i(29, 52)],
	["ember_lamp", Vector2i(26, 37)],
	["ember_lamp", Vector2i(31, 47)],
	# The Superheater
	["boiler_tubes", Vector2i(114, 48)],
	["boiler_tubes", Vector2i(128, 42)],
	["pressure_gauge", Vector2i(123, 38)],
	["ember_lamp", Vector2i(119, 51)],
	["ember_lamp", Vector2i(126, 41)],
	# The Flue Ways
	["steam_pipe", Vector2i(58, 21)],
	["steam_pipe", Vector2i(92, 24)],
	["boiler_tubes", Vector2i(68, 21)],
	["ember_lamp", Vector2i(72, 24)],
	["ember_lamp", Vector2i(78, 24)],
	# The lairs
	["coal_heap_big", Vector2i(10, 10)],
	["coal_heap_big", Vector2i(28, 10)],
	["ember_lamp", Vector2i(10, 19)],
	["ember_lamp", Vector2i(28, 19)],
	["pressure_gauge", Vector2i(122, 10)],
	["pressure_gauge", Vector2i(140, 10)],
	["ember_lamp", Vector2i(122, 19)],
	["ember_lamp", Vector2i(140, 19)],
	["grate_bars", Vector2i(8, 112)],
	["grate_bars", Vector2i(26, 112)],
	["ember_lamp", Vector2i(8, 120)],
	["ember_lamp", Vector2i(26, 120)],
	["boiler_tubes", Vector2i(61, 50)],
	["boiler_tubes", Vector2i(88, 50)],
	["mainspring_coil", Vector2i(75, 49)],
	["ember_lamp", Vector2i(64, 58)],
	["ember_lamp", Vector2i(86, 58)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(15, 6), Vector2i(130, 6), Vector2i(16, 108), Vector2i(68, 46), Vector2i(82, 46)
]
const SCATTER: Dictionary[String, Array] = {
	"The Firegrate": [["ash_drift", 10], ["live_coals", 5]],
	"The Steam Drum": [["ash_drift", 6], ["live_coals", 3]],
	"The Tube Bank": [["ash_drift", 8], ["live_coals", 4]],
	"The Superheater": [["live_coals", 8], ["ash_drift", 4]],
	"The Flue Ways": [["ash_drift", 10]],
	"The Firebox Door": [["ash_drift", 4], ["live_coals", 2]],
	"The Ashpan": [["ash_drift", 5]],
}
