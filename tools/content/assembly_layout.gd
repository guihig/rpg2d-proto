extends RefCounted
## Where everything is in the Assembly, for tools/content/open_dungeon_builder.gd (all in
## map cells; format: hollow_layout.gd). Under the Idle Works is the hall where the Makers
## put the city's machines together. When the works stopped, the line did not: it has been
## building ever since, out of whatever it can find, and lately it has run short of brass.
## The night shift from Last Shift went down to switch it off and are camped in the Canteen.
##
## The way through: in at the Loading Dock, south-west, to the Canteen, then up to the Long
## Line in the middle. Mother Press keeps the Press Room, north-west, past the Sorting
## Floor; the Timekeeper the Time Office, north-east, past the Drawing Office. Either one
## lets the Test Floor's door open, and behind it, at the First Bench, is the Prototype.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "assembly"
const TITLE: String = "The Assembly"
const FLAG: String = "reached_assembly"
const EXIT: String = "FromAssembly"
const LEVELS: Vector2i = Vector2i(33, 34)
const SIZE: Vector2i = Vector2i(178, 100)
const SHOP: String = "res://data/shops/assembly_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/brass_reach.tscn"
const DARKNESS: Color = Color(0.46, 0.42, 0.38)
const THEME: String = "assembly"
const TOWN: String = "The Canteen"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "shift_hut"
const BANNER: String = "assembly_banner"

const REGIONS: Array[Array] = [
	["The Loading Dock", Vector2i(16, 86), Vector2(11, 7), "plain", "room"],
	["The Canteen", Vector2i(56, 84), Vector2(17, 9), "plain", "room"],
	["The Sorting Floor", Vector2i(30, 50), Vector2(14, 10), "plain", "room"],
	["The Long Line", Vector2i(92, 52), Vector2(28, 6), "plain", "room"],
	["The Drawing Office", Vector2i(92, 18), Vector2(20, 7), "plain", "room"],
	["The Paint Shop", Vector2i(120, 84), Vector2(13, 9), "plain", "room"],
	["The Test Floor", Vector2i(152, 50), Vector2(11, 9), "plain", "room"],
]
const LAIRS: Array[Array] = [
	["PressRoom", "The Press Room", Rect2i(10, 8, 26, 16), "mother_press", 33, Vector2i(23, 14)],
	[
		"TimeOffice",
		"The Time Office",
		Rect2i(140, 8, 26, 16),
		"the_timekeeper",
		33,
		Vector2i(153, 14)
	],
	[
		"FirstBench",
		"The First Bench",
		Rect2i(140, 68, 32, 22),
		"the_prototype",
		34,
		Vector2i(156, 77)
	],
]
const LIEUTENANTS: Array[String] = ["mother_press", "the_timekeeper"]
const FINAL: String = "the_prototype"
const WAYS: Array[Array] = [
	[4, Vector2i(16, 86), Vector2i(56, 84)],
	[4, Vector2i(56, 84), Vector2i(120, 84)],
	[4, Vector2i(84, 84), Vector2i(84, 52)],
	[4, Vector2i(64, 52), Vector2i(30, 52)],
	[4, Vector2i(23, 40), Vector2i(23, 16)],
	[4, Vector2i(92, 46), Vector2i(92, 18)],
	[4, Vector2i(112, 16), Vector2i(153, 16)],
	[4, Vector2i(120, 52), Vector2i(152, 50)],
	[4, Vector2i(124, 76), Vector2i(144, 56)],
	[4, Vector2i(152, 56), Vector2i(152, 78)],
	[3, Vector2i(16, 80), Vector2i(18, 58)],
	[3, Vector2i(106, 24), Vector2i(144, 44)],
]
const ROADS: Array[Array] = [
	[Vector2i(16, 86), Vector2i(56, 84), Vector2i(84, 84), Vector2i(84, 52), Vector2i(120, 52)],
	[Vector2i(84, 52), Vector2i(30, 52), Vector2i(23, 40), Vector2i(23, 25)],
	[Vector2i(92, 52), Vector2i(92, 18), Vector2i(139, 16)],
	[Vector2i(120, 52), Vector2i(152, 50), Vector2i(152, 67)],
]
const POOLS: Array[Array] = [
	# Cooling tanks, sunk in the floor, still full.
	[Vector2i(36, 58), Vector2(2.8, 1.5)],
	[Vector2i(108, 56), Vector2(2.6, 1.4)],
	[Vector2i(76, 12), Vector2(2.6, 1.4)],
	[Vector2i(112, 91), Vector2(2.8, 1.5)],
	[Vector2i(160, 56), Vector2(2.4, 1.3)],
	[Vector2i(166, 86), Vector2(2.6, 1.4)],
]

const HAND: String = "line_hand"
const GUNNER: String = "rivet_gunner"
const INSPECTOR: String = "inspector"
const MITE: String = "scrapmite"
const NEST: String = "parts_bin"
const RUST: String = "rustjack"
const ENEMIES: Dictionary[String, String] = {
	HAND: "res://src/entities/enemies/line_hand.tscn",
	GUNNER: "res://src/entities/enemies/rivet_gunner.tscn",
	INSPECTOR: "res://src/entities/enemies/inspector.tscn",
	MITE: "res://src/entities/enemies/scrapmite.tscn",
	NEST: "res://src/entities/enemies/nest/parts_bin.tscn",
	RUST: "res://src/entities/enemies/rustjack.tscn",
	"mother_press": "res://src/entities/enemies/boss/mother_press.tscn",
	"the_timekeeper": "res://src/entities/enemies/boss/the_timekeeper.tscn",
	"the_prototype": "res://src/entities/enemies/boss/the_prototype.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(17, 41), &"rich_galvan_vein"],
	[Vector2i(43, 41), &"rich_obdurite_vein"],
	[Vector2i(111, 12), &"rich_galvan_vein"],
	[Vector2i(132, 76), &"rich_obdurite_vein"],
	[Vector2i(161, 42), &"rich_galvan_vein"],
]
const CAMPS: Array[Array] = [
	# The Sorting Floor: everything in its bin, and some of the bins walk
	[Vector2i(24, 47), 33, [NEST, MITE, MITE], ""],
	[Vector2i(38, 46), 33, [HAND, GUNNER], ""],
	[Vector2i(31, 56), 33, [GUNNER, INSPECTOR], ""],
	# The Long Line
	[Vector2i(72, 50), 33, [HAND, HAND], ""],
	[Vector2i(99, 49), 33, [INSPECTOR, GUNNER], ""],
	[Vector2i(113, 54), 33, [NEST, MITE, MITE], ""],
	# The Drawing Office: the plans are still being drawn
	[Vector2i(80, 15), 33, [INSPECTOR, HAND], ""],
	[Vector2i(103, 21), 33, [GUNNER, RUST], ""],
	[Vector2i(105, 13), 33, [NEST, MITE, HAND], ""],
	# The Paint Shop
	[Vector2i(113, 80), 33, [HAND, INSPECTOR], ""],
	[Vector2i(129, 88), 33, [NEST, MITE, MITE], ""],
	[Vector2i(123, 80), 33, [RUST, GUNNER], ""],
	# The Test Floor
	[Vector2i(146, 46), 33, [RUST, HAND], ""],
	[Vector2i(158, 46), 33, [GUNNER, INSPECTOR], ""],
	# Patrols
	[Vector2i(23, 30), 33, [HAND, MITE], [Vector2i(23, 34), Vector2i(23, 26)]],
	[Vector2i(92, 34), 33, [GUNNER, MITE], [Vector2i(92, 38), Vector2i(92, 28)]],
	[Vector2i(130, 16), 33, [INSPECTOR, MITE, MITE], [Vector2i(124, 16), Vector2i(136, 16)]],
	[Vector2i(98, 84), 33, [HAND, GUNNER], [Vector2i(92, 84), Vector2i(104, 84)]],
	[Vector2i(135, 51), 33, [MITE, MITE], [Vector2i(130, 51), Vector2i(140, 50)]],
	[Vector2i(17, 70), 33, [RUST, MITE], [Vector2i(17, 74), Vector2i(18, 64)]],
]
const WAYSTONES: Array[Array] = [
	["assembly_dock", "Loading Dock Waystone", Vector2i(21, 82), true],
	["assembly_canteen", "Canteen Waystone", Vector2i(49, 90), false],
	["assembly_line", "Long Line Waystone", Vector2i(100, 56), false],
	["assembly_test", "Test Floor Waystone", Vector2i(157, 43), false],
]
const LANDMARKS: Array[Array] = [["canteen", "The Canteen", Vector2i(56, 84)]]
const REST: Vector2i = Vector2i(62, 88)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(14, 88), "FromHub": Vector2i(14, 88)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(10, 82),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromAssembly",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(166, 74),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromAssembly",
		"Return",
		"Waystone: back outside",
		"FirstBench",
		"The waystone has a label on it: NOT YET PASSED. Somebody crossed out the NOT."
	],
]
const SEAL_TITLE: String = "The test floor door"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(151, 63)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(146, 57), Vector2i(158, 57)]

const NPCS: Array[Array] = [
	[
		"Captain",
		"Shift Captain Dorrit Hale",
		Vector2i(60, 79),
		"dorrit_hale",
		[
			"The Canteen. Tea's stewed, the stew's tea, and the line hasn't stopped once since we came.",
			"Every machine in the Reach was made down here. Now it's making things nobody asked for.",
		]
	],
	["Trader", "Penny Spanner", Vector2i(47, 79), "penny_spanner", []],
	[
		"Child",
		"Tick",
		Vector2i(67, 82),
		"tick",
		[
			"I'm not supposed to be down here. I'm the shift's youngest. I count the bolts.",
			"Mother Press lifts up before she comes down. When her shadow gets big, get out of it.",
			"The Timekeeper rings when he's angry. Make him stop talking and he can't ring.",
		]
	],
]
const STASH: Vector2i = Vector2i(43, 88)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(20, 90)

const PLACED: Array[Array] = [
	# The Canteen: long tables, one urn, the night shift's bunks
	["shift_hut", Vector2i(42, 78)],
	["shift_hut", Vector2i(70, 78)],
	["shift_hut", Vector2i(42, 92)],
	["shift_hut", Vector2i(70, 91)],
	["canteen_table", Vector2i(52, 80)],
	["canteen_table", Vector2i(52, 88)],
	["crate_stack", Vector2i(62, 92)],
	["work_lamp", Vector2i(47, 84)],
	["work_lamp", Vector2i(65, 85)],
	["work_lamp", Vector2i(57, 77)],
	["work_lamp", Vector2i(56, 92)],
	# The Loading Dock
	["crate_stack", Vector2i(8, 81)],
	["crate_stack", Vector2i(24, 92)],
	["parts_rack", Vector2i(8, 90)],
	["work_lamp", Vector2i(14, 80)],
	["work_lamp", Vector2i(24, 84)],
	# The Sorting Floor
	["parts_rack", Vector2i(19, 44)],
	["parts_rack", Vector2i(28, 43)],
	["crate_stack", Vector2i(41, 54)],
	["crate_stack", Vector2i(19, 57)],
	["conveyor", Vector2i(34, 50)],
	["work_lamp", Vector2i(26, 52)],
	["work_lamp", Vector2i(36, 44)],
	# The Long Line: the conveyor runs its whole length
	["conveyor", Vector2i(68, 54)],
	["conveyor", Vector2i(76, 55)],
	["conveyor", Vector2i(90, 55)],
	["conveyor", Vector2i(104, 52)],
	["line_robot", Vector2i(80, 49)],
	["line_robot", Vector2i(95, 48)],
	["line_robot", Vector2i(108, 49)],
	["gantry_crane", Vector2i(116, 48)],
	["work_lamp", Vector2i(70, 47)],
	["work_lamp", Vector2i(87, 48)],
	["work_lamp", Vector2i(102, 47)],
	["work_lamp", Vector2i(117, 56)],
	# The Drawing Office
	["canteen_table", Vector2i(85, 13)],
	["canteen_table", Vector2i(98, 13)],
	["parts_rack", Vector2i(110, 20)],
	["crate_stack", Vector2i(75, 21)],
	["work_lamp", Vector2i(88, 20)],
	["work_lamp", Vector2i(96, 22)],
	["work_lamp", Vector2i(108, 15)],
	# The Paint Shop
	["line_robot", Vector2i(110, 87)],
	["line_robot", Vector2i(119, 89)],
	["gantry_crane", Vector2i(128, 79)],
	["crate_stack", Vector2i(126, 91)],
	["work_lamp", Vector2i(116, 84)],
	["work_lamp", Vector2i(129, 84)],
	["work_lamp", Vector2i(121, 78)],
	# The Test Floor
	["gantry_crane", Vector2i(143, 52)],
	["line_robot", Vector2i(160, 49)],
	["work_lamp", Vector2i(149, 44)],
	["work_lamp", Vector2i(155, 53)],
	# The lairs
	["gantry_crane", Vector2i(13, 12)],
	["gantry_crane", Vector2i(33, 12)],
	["crate_stack", Vector2i(13, 21)],
	["crate_stack", Vector2i(32, 21)],
	["work_lamp", Vector2i(18, 11)],
	["work_lamp", Vector2i(28, 11)],
	["parts_rack", Vector2i(143, 12)],
	["parts_rack", Vector2i(163, 12)],
	["canteen_table", Vector2i(160, 20)],
	["work_lamp", Vector2i(148, 11)],
	["work_lamp", Vector2i(158, 11)],
	["work_lamp", Vector2i(146, 21)],
	["line_robot", Vector2i(145, 72)],
	["line_robot", Vector2i(168, 72)],
	["line_robot", Vector2i(145, 86)],
	["parts_rack", Vector2i(160, 71)],
	["conveyor", Vector2i(151, 86)],
	["work_lamp", Vector2i(150, 73)],
	["work_lamp", Vector2i(162, 73)],
	["work_lamp", Vector2i(150, 83)],
	["work_lamp", Vector2i(162, 83)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(20, 8),
	Vector2i(26, 8),
	Vector2i(150, 8),
	Vector2i(156, 8),
	Vector2i(150, 68),
	Vector2i(156, 68),
	Vector2i(162, 68),
]
const SCATTER: Dictionary[String, Array] = {
	"The Sorting Floor": [["bolts", 9], ["oil_drips", 4]],
	"The Long Line": [["bolts", 10], ["oil_drips", 6]],
	"The Drawing Office": [["bolts", 4], ["oil_drips", 2]],
	"The Paint Shop": [["oil_drips", 8], ["bolts", 4]],
	"The Test Floor": [["bolts", 6], ["oil_drips", 4]],
	"The Loading Dock": [["bolts", 4]],
	"The Canteen": [["oil_drips", 3]],
}
