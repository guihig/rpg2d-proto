extends RefCounted
## Where everything is in the Stormloft, for tools/content/open_dungeon_builder.gd (all in map
## cells; format: hollow_layout.gd). The great lightning rod on the Tempest Stair is hollow:
## the rodkeepers who catch storms in jars work inside it, on floor after floor of old boards,
## with the sky showing through the gaps. They live in the Coilhouse.
##
## The way through goes up: in at the Rod Foot, up into the Coilhouse. The Jar Racks and the
## Open Floor go up the west side to the Jar Room, where the Jarred Gale has cracked its jar;
## the Wind Gallery and the Rafters go up the east to the Ram's Pen. Either one lets the Copper
## Door open, past the Catwalk, and at the Top of the Rod is the Bolt That Stayed.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "loft"
const TITLE: String = "The Stormloft"
const FLAG: String = "reached_loft"
const EXIT: String = "FromLoft"
const LEVELS: Vector2i = Vector2i(42, 43)
const SIZE: Vector2i = Vector2i(140, 120)
const SHOP: String = "res://data/shops/loft_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/skyfold.tscn"
const DARKNESS: Color = Color(0.4, 0.44, 0.58)
const THEME: String = "loft"
const TOWN: String = "The Coilhouse"
const LIQUID: String = "sky"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "rodkeeper_hut"
const BANNER: String = "loft_banner"

const REGIONS: Array[Array] = [
	["The Rod Foot", Vector2i(70, 10), Vector2(11, 6), "ruin"],
	["The Coilhouse", Vector2i(70, 30), Vector2(18, 9), "town"],
	["The Jar Racks", Vector2i(24, 40), Vector2(14, 10), "ruin"],
	["The Wind Gallery", Vector2i(116, 40), Vector2(14, 10), "ruin"],
	["The Open Floor", Vector2i(24, 80), Vector2(13, 10), "ruin"],
	["The Rafters", Vector2i(116, 80), Vector2(13, 10), "ruin"],
	["The Catwalk", Vector2i(70, 74), Vector2(16, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["JarRoom", "The Jar Room", Rect2i(4, 98, 26, 16), "jarred_gale", 42, Vector2i(17, 107)],
	["RamPen", "The Ram's Pen", Rect2i(110, 98, 26, 16), "thunder_ram", 42, Vector2i(123, 107)],
	["Heart", "The Top of the Rod", Rect2i(53, 92, 34, 22), "the_bolt", 43, Vector2i(70, 103)],
]
const LIEUTENANTS: Array[String] = ["jarred_gale", "thunder_ram"]
const FINAL: String = "the_bolt"
const WAYS: Array[Array] = [
	[4, Vector2i(70, 10), Vector2i(70, 30)],
	[4, Vector2i(55, 31), Vector2i(24, 40)],
	[4, Vector2i(85, 31), Vector2i(116, 40)],
	[4, Vector2i(24, 48), Vector2i(24, 80)],
	[4, Vector2i(116, 48), Vector2i(116, 80)],
	[4, Vector2i(24, 88), Vector2i(16, 100)],
	[4, Vector2i(116, 88), Vector2i(124, 100)],
	[4, Vector2i(36, 78), Vector2i(56, 74)],
	[4, Vector2i(104, 78), Vector2i(84, 74)],
	[4, Vector2i(70, 78), Vector2i(70, 96)],
	[3, Vector2i(70, 38), Vector2i(70, 70)],
]
const ROADS: Array[Array] = [
	[Vector2i(70, 6), Vector2i(70, 30), Vector2i(55, 31), Vector2i(24, 40), Vector2i(24, 80)],
	[Vector2i(70, 30), Vector2i(85, 31), Vector2i(116, 40), Vector2i(116, 80)],
	[Vector2i(24, 80), Vector2i(16, 98)],
	[Vector2i(116, 80), Vector2i(124, 98)],
	[Vector2i(70, 38), Vector2i(70, 90)],
]
const POOLS: Array[Array] = [
	# Gaps in the boards where the sky shows through (none in the lairs: a hero backing away
	# from a boss should not back into one)
	[Vector2i(14, 45), Vector2(2.8, 1.6)],
	[Vector2i(33, 46), Vector2(2.6, 1.5)],
	[Vector2i(126, 45), Vector2(2.8, 1.6)],
	[Vector2i(107, 46), Vector2(2.6, 1.5)],
	[Vector2i(15, 76), Vector2(3.4, 1.9)],
	[Vector2i(31, 85), Vector2(3.0, 1.7)],
	[Vector2i(14, 86), Vector2(2.4, 1.4)],
	[Vector2i(125, 76), Vector2(3.0, 1.7)],
	[Vector2i(109, 85), Vector2(2.6, 1.5)],
]

const WARDEN: String = "coil_warden"
const SLINGER: String = "spark_slinger"
const SINGER: String = "stormsinger"
const GUST: String = "gustlet"
const NEST: String = "storm_jar"
const ENEMIES: Dictionary[String, String] = {
	WARDEN: "res://src/entities/enemies/coil_warden.tscn",
	SLINGER: "res://src/entities/enemies/spark_slinger.tscn",
	SINGER: "res://src/entities/enemies/stormsinger.tscn",
	GUST: "res://src/entities/enemies/gustlet.tscn",
	NEST: "res://src/entities/enemies/nest/storm_jar.tscn",
	"jarred_gale": "res://src/entities/enemies/boss/jarred_gale.tscn",
	"thunder_ram": "res://src/entities/enemies/boss/thunder_ram.tscn",
	"the_bolt": "res://src/entities/enemies/boss/the_bolt.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(12, 38), &"rich_zephyrite_vein"],
	[Vector2i(128, 38), &"rich_zephyrite_vein"],
	[Vector2i(35, 80), &"rich_zephyrite_vein"],
	[Vector2i(127, 81), &"rich_zephyrite_vein"],
	[Vector2i(83, 72), &"rich_zephyrite_vein"],
]
const CAMPS: Array[Array] = [
	# The Jar Racks
	[Vector2i(17, 38), 42, [NEST, GUST, GUST], ""],
	[Vector2i(31, 39), 42, [WARDEN, SLINGER], ""],
	[Vector2i(20, 47), 42, [SINGER, WARDEN], ""],
	# The Wind Gallery
	[Vector2i(109, 39), 42, [SINGER, WARDEN], ""],
	[Vector2i(123, 38), 42, [SLINGER, SLINGER], ""],
	[Vector2i(120, 47), 42, [NEST, GUST, GUST], ""],
	# The Open Floor: rodkeepers the storms took
	[Vector2i(18, 80), 42, [WARDEN, SINGER], ""],
	[Vector2i(29, 77), 42, [NEST, GUST, SLINGER], ""],
	# The Rafters
	[Vector2i(111, 77), 42, [SLINGER, WARDEN], ""],
	[Vector2i(122, 81), 42, [NEST, GUST, SINGER], ""],
	# The Catwalk
	[Vector2i(62, 73), 42, [SINGER, SLINGER], ""],
	[Vector2i(78, 75), 42, [WARDEN, GUST], ""],
	# Patrols
	[Vector2i(24, 62), 42, [WARDEN, GUST], [Vector2i(24, 56), Vector2i(24, 70)]],
	[Vector2i(116, 62), 42, [SLINGER, GUST], [Vector2i(116, 56), Vector2i(116, 70)]],
	[Vector2i(41, 35), 42, [GUST, GUST], [Vector2i(37, 37), Vector2i(48, 33)]],
	[Vector2i(99, 35), 42, [SINGER, GUST], [Vector2i(103, 37), Vector2i(92, 33)]],
	[Vector2i(46, 76), 42, [WARDEN, SLINGER], [Vector2i(42, 77), Vector2i(52, 75)]],
	[Vector2i(94, 76), 42, [GUST, GUST], [Vector2i(98, 77), Vector2i(88, 75)]],
]
const WAYSTONES: Array[Array] = [
	["loft_foot", "Rod Foot Waystone", Vector2i(77, 13), true],
	["loft_coilhouse", "Coilhouse Waystone", Vector2i(80, 33), false],
	["loft_catwalk", "Catwalk Waystone", Vector2i(60, 77), false],
]
const LANDMARKS: Array[Array] = [["the_coilhouse", "The Coilhouse", Vector2i(70, 30)]]
const REST: Vector2i = Vector2i(76, 32)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(70, 7), "FromHub": Vector2i(70, 7)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(62, 10),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromLoft",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(81, 97),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromLoft",
		"Return",
		"Waystone: back outside",
		"Heart",
		"The waystone hums. Your hair stands up, and so does everyone else's."
	],
]
const SEAL_TITLE: String = "The Copper Door"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(69, 86)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(64, 79), Vector2i(76, 79)]

const NPCS: Array[Array] = [
	[
		"Loftmaster",
		"Loftmaster Ivo Brand",
		Vector2i(65, 27),
		"ivo_brand",
		[
			"The Coilhouse. Mind the jars; the blue ones are full, and the cracked ones are worse.",
			"We catch storms up the rod and send them down as rain. Lately they've been catching us.",
		]
	],
	["Trader", "Wenna Strake", Vector2i(77, 27), "wenna_strake", []],
	[
		"Child",
		"Kip",
		Vector2i(61, 31),
		"kip_brand",
		[
			"I caught a gustlet in a jam jar! It got out. It took the jam.",
			"The Gale puffs right up before it blows. Don't be in front of it then.",
			"The Ram paws the boards before it charges. Count to two and jump sideways!",
		]
	],
]
const STASH: Vector2i = Vector2i(63, 33)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(76, 7)

const PLACED: Array[Array] = [
	# The Coilhouse: huts and benches for the rodkeepers, a rod over the way up
	["rodkeeper_hut", Vector2i(61, 26)],
	["rodkeeper_hut", Vector2i(80, 26)],
	["rodkeeper_hut", Vector2i(59, 36)],
	["canteen_table", Vector2i(64, 37)],
	["canteen_table", Vector2i(76, 37)],
	["lightning_rod", Vector2i(75, 26)],
	["storm_lamp", Vector2i(66, 24)],
	["storm_lamp", Vector2i(78, 24)],
	["storm_lamp", Vector2i(81, 30)],
	# The Rod Foot
	["pressure_gauge", Vector2i(79, 10)],
	["storm_lamp", Vector2i(66, 13)],
	["storm_lamp", Vector2i(74, 13)],
	# The Jar Racks
	["steam_pipe", Vector2i(16, 35)],
	["steam_pipe", Vector2i(27, 33)],
	["storm_jar_big", Vector2i(35, 43)],
	["storm_lamp", Vector2i(21, 36)],
	["storm_lamp", Vector2i(28, 47)],
	# The Wind Gallery
	["steam_pipe", Vector2i(114, 37)],
	["steam_pipe", Vector2i(112, 33)],
	["storm_jar_big", Vector2i(106, 42)],
	["storm_lamp", Vector2i(118, 36)],
	["storm_lamp", Vector2i(111, 47)],
	# The Open Floor
	["lightning_rod", Vector2i(13, 81)],
	["canteen_table", Vector2i(30, 73)],
	["steam_pipe", Vector2i(20, 85)],
	["storm_lamp", Vector2i(20, 75)],
	["storm_lamp", Vector2i(28, 81)],
	# The Rafters
	["storm_jar_big", Vector2i(121, 74)],
	["steam_pipe", Vector2i(108, 75)],
	["pressure_gauge", Vector2i(121, 87)],
	["storm_lamp", Vector2i(119, 76)],
	["storm_lamp", Vector2i(112, 82)],
	# The Catwalk
	["pressure_gauge", Vector2i(85, 77)],
	["storm_lamp", Vector2i(67, 76)],
	["storm_lamp", Vector2i(73, 76)],
	# The lairs
	["storm_jar_big", Vector2i(8, 102)],
	["storm_jar_big", Vector2i(26, 102)],
	["storm_lamp", Vector2i(8, 111)],
	["storm_lamp", Vector2i(26, 111)],
	["lightning_rod", Vector2i(114, 102)],
	["lightning_rod", Vector2i(132, 102)],
	["storm_lamp", Vector2i(114, 111)],
	["storm_lamp", Vector2i(132, 111)],
	["steam_pipe", Vector2i(57, 98)],
	["steam_pipe", Vector2i(83, 98)],
	["caught_bolt", Vector2i(70, 110)],
	["storm_lamp", Vector2i(59, 108)],
	["storm_lamp", Vector2i(81, 108)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(12, 98),
	Vector2i(22, 98),
	Vector2i(118, 98),
	Vector2i(128, 98),
	Vector2i(64, 92),
	Vector2i(76, 92),
]
const SCATTER: Dictionary[String, Array] = {
	"The Jar Racks": [["copper_scraps", 10], ["scorch_marks", 4]],
	"The Wind Gallery": [["scorch_marks", 8], ["copper_scraps", 5]],
	"The Open Floor": [["scorch_marks", 6], ["copper_scraps", 4]],
	"The Rafters": [["scorch_marks", 9], ["copper_scraps", 4]],
	"The Catwalk": [["copper_scraps", 8]],
	"The Rod Foot": [["copper_scraps", 4]],
	"The Coilhouse": [["copper_scraps", 3]],
}
