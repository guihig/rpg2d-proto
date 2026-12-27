extends RefCounted
## Where everything is in the Drain, for tools/content/open_dungeon_builder.gd (all in map
## cells; format: hollow_layout.gd). Under the Grate, where the Long Trench ends, there is
## plumbing: pipes a street wide, tiled bends, and a smell of old soap. Nobody knows who
## put it in. The plumbers who went down about a noise live in Overflow and are still on
## the job.
##
## The way through: the ladder, in the north, and then around in any order. The Stopper has
## got loose in the Socket, north-west; Mother Limescale sits in the Kettle, north-east;
## the Tangle has the Plughole, south-east. Two of them open the way down to what the sea
## ran away from.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "drain"
const TITLE: String = "The Drain"
const FLAG: String = "reached_drain"
const EXIT: String = "FromDrain"
const LEVELS: Vector2i = Vector2i(28, 29)
const SIZE: Vector2i = Vector2i(150, 132)
const SHOP: String = "res://data/shops/drain_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/undertide.tscn"
const DARKNESS: Color = Color(0.4, 0.5, 0.52)
const THEME: String = "drain"
const TOWN: String = "Overflow"
const LIQUID: String = "lake"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "pipe_hut"
const BANNER: String = "drain_banner"

const REGIONS: Array[Array] = [
	["The Ladder Down", Vector2i(75, 15), Vector2(12, 6), "ruin"],
	["Overflow", Vector2i(75, 42), Vector2(18, 10), "town"],
	["The Settling Tanks", Vector2i(28, 48), Vector2(14, 11), "ruin"],
	["The Hot Side", Vector2i(122, 48), Vector2(14, 11), "ruin"],
	["The Long Bend", Vector2i(75, 77), Vector2(19, 10), "ruin"],
	["The Trap", Vector2i(120, 84), Vector2(14, 9), "ruin"],
	["The Downpipe", Vector2i(31, 85), Vector2(13, 10), "ruin"],
]
const LAIRS: Array[Array] = [
	["Socket", "The Socket", Rect2i(9, 8, 25, 16), "the_stopper", 28, Vector2i(21, 14)],
	["Kettle", "The Kettle", Rect2i(112, 8, 25, 16), "mother_limescale", 28, Vector2i(124, 14)],
	["Plughole", "The Plughole", Rect2i(108, 106, 25, 16), "the_tangle", 28, Vector2i(120, 113)],
	["Bottom", "The Bottom", Rect2i(58, 105, 34, 21), "long_thirst", 29, Vector2i(75, 114)],
]
const LIEUTENANTS: Array[String] = ["the_stopper", "mother_limescale", "the_tangle"]
const FINAL: String = "long_thirst"
const WAYS: Array[Array] = [
	[4, Vector2i(75, 15), Vector2i(75, 42)],
	[4, Vector2i(75, 42), Vector2i(50, 50), Vector2i(28, 48)],
	[4, Vector2i(75, 42), Vector2i(100, 50), Vector2i(122, 48)],
	[4, Vector2i(75, 42), Vector2i(75, 77)],
	[4, Vector2i(28, 48), Vector2i(21, 34), Vector2i(21, 16)],
	[4, Vector2i(122, 48), Vector2i(124, 16)],
	[4, Vector2i(75, 77), Vector2i(98, 86), Vector2i(120, 84)],
	[4, Vector2i(120, 84), Vector2i(120, 113)],
	[4, Vector2i(75, 77), Vector2i(54, 86), Vector2i(31, 85)],
	[4, Vector2i(31, 85), Vector2i(22, 66), Vector2i(28, 48)],
	[4, Vector2i(75, 77), Vector2i(75, 114)],
	[3, Vector2i(122, 48), Vector2i(134, 66), Vector2i(120, 84)],
	[3, Vector2i(75, 15), Vector2i(46, 18), Vector2i(28, 40)],
]
const ROADS: Array[Array] = [
	[Vector2i(75, 17), Vector2i(75, 42), Vector2i(75, 77), Vector2i(75, 104)],
	[Vector2i(75, 42), Vector2i(50, 50), Vector2i(28, 48), Vector2i(21, 34), Vector2i(21, 25)],
	[Vector2i(75, 42), Vector2i(100, 50), Vector2i(122, 48), Vector2i(124, 25)],
	[Vector2i(75, 77), Vector2i(98, 86), Vector2i(120, 84), Vector2i(120, 105)],
]
const POOLS: Array[Array] = [
	# What did not get out in time
	[Vector2i(22, 43), Vector2(3.4, 2.0)],
	[Vector2i(36, 53), Vector2(3.6, 2.1)],
	[Vector2i(24, 55), Vector2(2.6, 1.5)],
	[Vector2i(115, 43), Vector2(3.0, 1.7)],
	[Vector2i(130, 54), Vector2(3.0, 1.7)],
	[Vector2i(63, 72), Vector2(3.4, 1.9)],
	[Vector2i(87, 81), Vector2(3.4, 2.0)],
	[Vector2i(66, 83), Vector2(2.6, 1.4)],
	[Vector2i(113, 80), Vector2(2.8, 1.6)],
	[Vector2i(127, 89), Vector2(3.0, 1.7)],
	[Vector2i(24, 81), Vector2(3.0, 1.8)],
	[Vector2i(38, 90), Vector2(3.2, 1.8)],
	[Vector2i(63, 35), Vector2(2.4, 1.3)],
	[Vector2i(63, 119), Vector2(3.0, 1.6)],
	[Vector2i(87, 119), Vector2(3.0, 1.6)],
]

const FITTER: String = "lost_pipewright"
const KEEPER: String = "valve_keeper"
const SPOUT: String = "gutterspout"
const SUD: String = "sudling"
const NEST: String = "old_clog"
const WARDEN: String = "deepwarden"
const ENEMIES: Dictionary[String, String] = {
	FITTER: "res://src/entities/enemies/lost_pipewright.tscn",
	KEEPER: "res://src/entities/enemies/valve_keeper.tscn",
	SPOUT: "res://src/entities/enemies/gutterspout.tscn",
	SUD: "res://src/entities/enemies/sudling.tscn",
	NEST: "res://src/entities/enemies/nest/old_clog.tscn",
	WARDEN: "res://src/entities/enemies/deepwarden.tscn",
	"the_stopper": "res://src/entities/enemies/boss/the_stopper.tscn",
	"mother_limescale": "res://src/entities/enemies/boss/mother_limescale.tscn",
	"the_tangle": "res://src/entities/enemies/boss/the_tangle.tscn",
	"long_thirst": "res://src/entities/enemies/boss/long_thirst.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(16, 50), &"rich_tideiron_vein"],
	[Vector2i(40, 45), &"rich_nadir_vein"],
	[Vector2i(133, 51), &"rich_nadir_vein"],
	[Vector2i(108, 88), &"rich_nadir_vein"],
	[Vector2i(20, 90), &"rich_tideiron_vein"],
]
## Some of the sea got in: see fishing_spots.gd.
const FISHING: Array[Array] = [
	[&"fish_supper", "water", 1, Rect2i(14, 36, 28, 24)],
	[&"fish_grouper", "water", 1, Rect2i(56, 66, 38, 22)],
	[&"fish_supper", "water", 1, Rect2i(18, 74, 26, 22)],
]
const CAMPS: Array[Array] = [
	# The Settling Tanks
	[Vector2i(20, 48), 28, [NEST, SUD, SUD], ""],
	[Vector2i(34, 44), 28, [FITTER, SPOUT], ""],
	[Vector2i(29, 57), 28, [SPOUT, SPOUT], ""],
	# The Hot Side: do not touch the hot side
	[Vector2i(115, 50), 28, [KEEPER, FITTER], ""],
	[Vector2i(130, 46), 28, [KEEPER, SPOUT], ""],
	[Vector2i(122, 56), 28, [NEST, SUD, SUD], ""],
	# The Long Bend
	[Vector2i(64, 78), 28, [FITTER, KEEPER], ""],
	[Vector2i(86, 73), 28, [SPOUT, SUD, SUD], ""],
	[Vector2i(83, 85), 28, [FITTER, FITTER], ""],
	# The Trap: it is called that for a reason, but not that one
	[Vector2i(112, 86), 28, [NEST, SUD, SUD], ""],
	[Vector2i(128, 82), 28, [KEEPER, SPOUT], ""],
	[Vector2i(119, 90), 28, [FITTER, SPOUT], ""],
	# The Downpipe
	[Vector2i(24, 88), 28, [WARDEN, KEEPER], ""],
	[Vector2i(37, 82), 28, [NEST, SUD, SPOUT], ""],
	[Vector2i(30, 78), 28, [FITTER, KEEPER], ""],
	# Patrols
	[Vector2i(21, 31), 28, [FITTER, SUD], [Vector2i(21, 34), Vector2i(21, 28)]],
	[Vector2i(123, 32), 28, [KEEPER, SUD, SUD], [Vector2i(123, 36), Vector2i(124, 28)]],
	[Vector2i(98, 86), 28, [SPOUT, FITTER], [Vector2i(94, 84), Vector2i(104, 86)]],
	[Vector2i(120, 99), 28, [SUD, SUD], [Vector2i(120, 96), Vector2i(120, 102)]],
	[Vector2i(46, 18), 28, [SPOUT, SUD], [Vector2i(42, 20), Vector2i(52, 18)]],
	[Vector2i(133, 66), 28, [FITTER, KEEPER], [Vector2i(133, 63), Vector2i(132, 69)]],
]
const WAYSTONES: Array[Array] = [
	["drain_ladder", "Ladder Waystone", Vector2i(81, 12), true],
	["drain_overflow", "Overflow Waystone", Vector2i(68, 46), false],
	["drain_bend", "Long Bend Waystone", Vector2i(69, 72), false],
	["drain_trap", "Trap Waystone", Vector2i(125, 78), false],
]
const LANDMARKS: Array[Array] = [["overflow", "Overflow", Vector2i(75, 42)]]
const REST: Vector2i = Vector2i(82, 46)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(75, 17), "FromHub": Vector2i(75, 17)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(69, 12),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromDrain",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(86, 110),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromDrain",
		"Return",
		"Waystone: back outside",
		"Bottom",
		"The waystone gurgles. Something below is pulling at it."
	],
]
const SEAL_TITLE: String = "The last trap"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 99)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(70, 84), Vector2i(79, 84), Vector2i(70, 79)]

const NPCS: Array[Array] = [
	[
		"Foreman",
		"Foreman Hob Ferrule",
		Vector2i(79, 38),
		"hob_ferrule",
		[
			"Watch your head, watch your feet, and don't lean on that. That's holding up the sea.",
			"Nobody fitted this. You find a maker's plate and it's just got a mouth on it.",
		]
	],
	["Trader", "Nan Washer", Vector2i(66, 39), "nan_washer", []],
	[
		"Apprentice",
		"Dot, the apprentice",
		Vector2i(85, 41),
		"dot_apprentice",
		[
			"I've been sent for a left-handed spanner, a long weight and a bucket of steam. Got the steam.",
			"The scale has a kettle for a head. When it whistles, that's when you hit it.",
			"Did you see a duck? A yellow one? It went down in the first year. I still look.",
		]
	],
]
const STASH: Vector2i = Vector2i(61, 42)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(82, 18)

const PLACED: Array[Array] = [
	# Overflow: a van, six pipes and a kettle
	["pipe_hut", Vector2i(60, 38)],
	["pipe_hut", Vector2i(72, 35)],
	["pipe_hut", Vector2i(81, 35)],
	["pipe_hut", Vector2i(88, 38)],
	["pipe_hut", Vector2i(62, 47)],
	["pipe_hut", Vector2i(88, 47)],
	["market_stall", Vector2i(67, 36)],
	["toolbox", Vector2i(82, 40)],
	["wash_basin", Vector2i(72, 50)],
	["pilot_light", Vector2i(77, 37)],
	["pilot_light", Vector2i(70, 42)],
	["pilot_light", Vector2i(80, 48)],
	["pilot_light", Vector2i(58, 41)],
	["pilot_light", Vector2i(91, 42)],
	# The Ladder Down
	["pipe_stack", Vector2i(66, 16)],
	["pipe_stack", Vector2i(84, 16)],
	["toolbox", Vector2i(70, 18)],
	["drain_grate", Vector2i(78, 12)],
	["pilot_light", Vector2i(72, 11)],
	["pilot_light", Vector2i(79, 17)],
	# The Settling Tanks
	["hot_tank", Vector2i(28, 40)],
	["bathtub", Vector2i(18, 55)],
	["bathtub", Vector2i(31, 48)],
	["valve_wheel", Vector2i(38, 48)],
	["pipe_stack", Vector2i(18, 51)],
	["pipe_stack", Vector2i(33, 57)],
	["lime_column", Vector2i(23, 59)],
	["toolbox", Vector2i(22, 38)],
	["pilot_light", Vector2i(26, 46)],
	["pilot_light", Vector2i(32, 53)],
	["pilot_light", Vector2i(18, 45)],
	# The Hot Side
	["hot_tank", Vector2i(118, 41)],
	["hot_tank", Vector2i(125, 41)],
	["hot_tank", Vector2i(133, 48)],
	["hot_tank", Vector2i(111, 48)],
	["pipe_stack", Vector2i(130, 44)],
	["pipe_stack", Vector2i(115, 55)],
	["valve_wheel", Vector2i(123, 43)],
	["valve_wheel", Vector2i(117, 47)],
	["lime_column", Vector2i(127, 58)],
	["pilot_light", Vector2i(125, 46)],
	["pilot_light", Vector2i(119, 52)],
	["pilot_light", Vector2i(131, 50)],
	# The Long Bend
	["lime_column", Vector2i(60, 77)],
	["lime_column", Vector2i(90, 77)],
	["pipe_stack", Vector2i(70, 71)],
	["pipe_stack", Vector2i(82, 71)],
	["valve_wheel", Vector2i(59, 82)],
	["wash_basin", Vector2i(79, 72)],
	["drain_grate", Vector2i(80, 79)],
	["bathtub", Vector2i(91, 83)],
	["toolbox", Vector2i(71, 86)],
	["pilot_light", Vector2i(68, 76)],
	["pilot_light", Vector2i(82, 76)],
	["pilot_light", Vector2i(76, 86)],
	# The Trap
	["bathtub", Vector2i(121, 77)],
	["bathtub", Vector2i(131, 86)],
	["wash_basin", Vector2i(117, 79)],
	["pipe_stack", Vector2i(110, 85)],
	["lime_column", Vector2i(129, 81)],
	["drain_grate", Vector2i(117, 85)],
	["pilot_light", Vector2i(110, 80)],
	["pilot_light", Vector2i(123, 86)],
	["pilot_light", Vector2i(115, 91)],
	# The Downpipe
	["pipe_stack", Vector2i(21, 85)],
	["pipe_stack", Vector2i(42, 86)],
	["hot_tank", Vector2i(33, 78)],
	["lime_column", Vector2i(27, 92)],
	["valve_wheel", Vector2i(26, 77)],
	["drain_grate", Vector2i(32, 86)],
	["wash_basin", Vector2i(40, 83)],
	["pilot_light", Vector2i(28, 83)],
	["pilot_light", Vector2i(35, 87)],
	["pilot_light", Vector2i(33, 94)],
	# The lairs
	["pipe_stack", Vector2i(12, 12)],
	["pipe_stack", Vector2i(30, 12)],
	["drain_grate", Vector2i(17, 10)],
	["drain_grate", Vector2i(25, 10)],
	["toolbox", Vector2i(12, 20)],
	["pilot_light", Vector2i(15, 10)],
	["pilot_light", Vector2i(28, 10)],
	["hot_tank", Vector2i(115, 12)],
	["hot_tank", Vector2i(134, 12)],
	["lime_column", Vector2i(115, 20)],
	["lime_column", Vector2i(133, 20)],
	["valve_wheel", Vector2i(119, 11)],
	["pilot_light", Vector2i(121, 10)],
	["pilot_light", Vector2i(128, 10)],
	["bathtub", Vector2i(111, 111)],
	["bathtub", Vector2i(129, 111)],
	["wash_basin", Vector2i(111, 119)],
	["wash_basin", Vector2i(129, 119)],
	["pilot_light", Vector2i(116, 109)],
	["pilot_light", Vector2i(125, 109)],
	["lime_column", Vector2i(61, 110)],
	["lime_column", Vector2i(89, 111)],
	["pipe_stack", Vector2i(65, 109)],
	["pipe_stack", Vector2i(82, 109)],
	["valve_wheel", Vector2i(62, 115)],
	["valve_wheel", Vector2i(88, 116)],
	["drain_grate", Vector2i(70, 121)],
	["drain_grate", Vector2i(80, 121)],
	["pilot_light", Vector2i(69, 109)],
	["pilot_light", Vector2i(80, 109)],
	["pilot_light", Vector2i(66, 121)],
	["pilot_light", Vector2i(84, 121)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(18, 8),
	Vector2i(24, 8),
	Vector2i(120, 8),
	Vector2i(127, 8),
	Vector2i(115, 106),
	Vector2i(125, 106),
	Vector2i(66, 105),
	Vector2i(70, 105),
	Vector2i(79, 105),
	Vector2i(83, 105),
]
const SCATTER: Dictionary[String, Array] = {
	"The Settling Tanks": [["drain_puddle", 8], ["soap_bar", 3]],
	"The Hot Side": [["drain_puddle", 5], ["soap_bar", 3]],
	"The Long Bend": [["drain_puddle", 9], ["soap_bar", 4]],
	"The Trap": [["soap_bar", 7], ["drain_puddle", 5]],
	"The Downpipe": [["drain_puddle", 8], ["soap_bar", 2]],
	"The Ladder Down": [["drain_puddle", 4]],
	"Overflow": [["drain_puddle", 3], ["candles", 4]],
}
