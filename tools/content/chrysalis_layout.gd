extends RefCounted
## Where everything is in the Chrysalis, for tools/content/open_dungeon_builder.gd (all in
## map cells; format: hollow_layout.gd). When the sun went down for good, the moths of the
## Mothwood carried what light they could into the biggest dead tree and began to spin.
## Inside the cocoon it is warm and soft and lit, and some people followed the glow in and
## stayed: Lampblack, where they trim the wicks.
##
## The way through: in at the knot, north-east. Dame Dustwing keeps the Moth Loft, north-west;
## the Candle Thief has the Wick Room, south-east. Either one opens the way down to what
## the moths are hatching, at the bottom. (The map is the Breathing Hole's, mirrored.)

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "chrysalis"
const TITLE: String = "Chrysalis"
const FLAG: String = "reached_chrysalis"
const EXIT: String = "FromChrysalis"
const LEVELS: Vector2i = Vector2i(26, 27)
const SIZE: Vector2i = Vector2i(126, 114)
const SHOP: String = "res://data/shops/chrysalis_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/duskmere.tscn"
const DARKNESS: Color = Color(0.42, 0.36, 0.5)
const THEME: String = "chrysalis"
const TOWN: String = "Lampblack"
const LIQUID: String = "honey"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "silk_tent"
const BANNER: String = "chrysalis_banner"

const REGIONS: Array[Array] = [
	["The Way In", Vector2i(101, 15), Vector2(11, 6), "ruin"],
	["Lampblack", Vector2i(65, 33), Vector2(18, 10), "town"],
	["The Dust Loft", Vector2i(23, 38), Vector2(14, 10), "ruin"],
	["The Spinning Rooms", Vector2i(105, 57), Vector2(13, 10), "ruin"],
	["The Soft Floor", Vector2i(65, 69), Vector2(19, 9), "ruin"],
	["The Snuffed Hall", Vector2i(23, 76), Vector2(14, 10), "ruin"],
]
const LAIRS: Array[Array] = [
	["Loft", "The Moth Loft", Rect2i(12, 5, 23, 15), "dame_dustwing", 26, Vector2i(23, 10)],
	["Wickroom", "The Wick Room", Rect2i(94, 84, 23, 15), "candle_thief", 26, Vector2i(105, 90)],
	[
		"Heart",
		"The Heart of the Cocoon",
		Rect2i(50, 89, 31, 19),
		"the_unhatched",
		27,
		Vector2i(65, 97)
	],
]
const LIEUTENANTS: Array[String] = ["dame_dustwing", "candle_thief"]
const FINAL: String = "the_unhatched"
const WAYS: Array[Array] = [
	[4, Vector2i(101, 15), Vector2i(83, 22), Vector2i(65, 33)],
	[4, Vector2i(65, 33), Vector2i(43, 37), Vector2i(23, 38)],
	[4, Vector2i(23, 38), Vector2i(23, 13)],
	[4, Vector2i(65, 33), Vector2i(87, 44), Vector2i(105, 57)],
	[4, Vector2i(105, 57), Vector2i(105, 92)],
	[4, Vector2i(65, 33), Vector2i(65, 52), Vector2i(65, 69)],
	[4, Vector2i(65, 69), Vector2i(65, 98)],
	[4, Vector2i(23, 38), Vector2i(21, 58), Vector2i(23, 76)],
	[4, Vector2i(23, 76), Vector2i(43, 73), Vector2i(65, 69)],
	[4, Vector2i(99, 91), Vector2i(89, 88), Vector2i(83, 76), Vector2i(65, 69)],
	[3, Vector2i(101, 15), Vector2i(113, 30), Vector2i(111, 44), Vector2i(105, 57)],
]
const ROADS: Array[Array] = [
	[
		Vector2i(101, 15),
		Vector2i(83, 22),
		Vector2i(65, 33),
		Vector2i(65, 52),
		Vector2i(65, 69),
		Vector2i(65, 87)
	],
	[Vector2i(65, 33), Vector2i(43, 37), Vector2i(23, 38), Vector2i(23, 21)],
	[Vector2i(65, 33), Vector2i(87, 44), Vector2i(105, 57), Vector2i(105, 83)],
]
const POOLS: Array[Array] = [
	# Where the cocoon weeps
	[Vector2i(31, 43), Vector2(3.4, 2.0)],
	[Vector2i(15, 41), Vector2(3.0, 1.8)],
	[Vector2i(27, 31), Vector2(2.4, 1.4)],
	[Vector2i(77, 71), Vector2(3.6, 2.1)],
	[Vector2i(54, 65), Vector2(3.4, 2.0)],
	[Vector2i(51, 74), Vector2(2.6, 1.5)],
	[Vector2i(113, 53), Vector2(2.8, 1.7)],
	[Vector2i(98, 62), Vector2(3.0, 1.8)],
	[Vector2i(31, 72), Vector2(2.8, 1.6)],
	[Vector2i(14, 80), Vector2(3.2, 1.8)],
	[Vector2i(77, 38), Vector2(2.4, 1.3)],
	[Vector2i(112, 95), Vector2(2.6, 1.4)],
	[Vector2i(98, 96), Vector2(2.4, 1.3)],
	[Vector2i(75, 103), Vector2(3.0, 1.6)],
	[Vector2i(55, 103), Vector2(3.0, 1.6)],
]

const TENDER: String = "silk_tender"
const THIEF: String = "wick_thief"
const READER: String = "dust_reader"
const GRUB: String = "glowgrub"
const NEST: String = "silk_cocoon"
const WIDOW: String = "cocoon_widow"
const ENEMIES: Dictionary[String, String] = {
	TENDER: "res://src/entities/enemies/silk_tender.tscn",
	THIEF: "res://src/entities/enemies/wick_thief.tscn",
	READER: "res://src/entities/enemies/dust_reader.tscn",
	GRUB: "res://src/entities/enemies/glowgrub.tscn",
	NEST: "res://src/entities/enemies/nest/silk_cocoon.tscn",
	WIDOW: "res://src/entities/enemies/cocoon_widow.tscn",
	"dame_dustwing": "res://src/entities/enemies/boss/dame_dustwing.tscn",
	"candle_thief": "res://src/entities/enemies/boss/candle_thief.tscn",
	"the_unhatched": "res://src/entities/enemies/boss/the_unhatched.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(117, 60), &"rich_nadir_vein"],
	[Vector2i(93, 55), &"rich_nadir_vein"],
	[Vector2i(11, 38), &"rich_tideiron_vein"],
	[Vector2i(32, 69), &"rich_nadir_vein"],
	[Vector2i(33, 80), &"rich_tideiron_vein"],
]
## What the moths could not resist: see fishing_spots.gd.
const FISHING: Array[Array] = [
	[&"fish_mothcarp", "water", 2, Rect2i(46, 60, 40, 20)],
	[&"fish_mothcarp", "water", 1, Rect2i(10, 28, 28, 20)],
	[&"fish_lampfish", "water", 1, Rect2i(10, 66, 28, 20)],
]
const CAMPS: Array[Array] = [
	# The Dust Loft: the old moths keep it
	[Vector2i(31, 36), 26, [TENDER, TENDER], ""],
	[Vector2i(15, 35), 26, [TENDER, READER], ""],
	[Vector2i(22, 45), 26, [WIDOW, TENDER, GRUB], ""],
	# The Spinning Rooms: the silk never stops
	[Vector2i(113, 60), 26, [THIEF, THIEF], ""],
	[Vector2i(97, 55), 26, [NEST, GRUB, GRUB], ""],
	[Vector2i(106, 51), 26, [THIEF, READER], ""],
	# The Soft Floor
	[Vector2i(75, 65), 26, [NEST, READER], ""],
	[Vector2i(56, 70), 26, [TENDER, THIEF], ""],
	[Vector2i(70, 74), 26, [GRUB, GRUB, THIEF], ""],
	# The Snuffed Hall
	[Vector2i(30, 78), 26, [READER, TENDER], ""],
	[Vector2i(15, 73), 26, [NEST, GRUB, GRUB], ""],
	[Vector2i(23, 83), 26, [THIEF, TENDER], ""],
	# Patrols
	[Vector2i(105, 73), 26, [THIEF, GRUB], [Vector2i(105, 70), Vector2i(105, 79)]],
	[Vector2i(23, 25), 26, [TENDER, READER], [Vector2i(23, 28), Vector2i(23, 22)]],
	[Vector2i(43, 74), 26, [GRUB, GRUB], [Vector2i(46, 73), Vector2i(38, 74)]],
	[Vector2i(113, 34), 26, [GRUB, THIEF], [Vector2i(113, 30), Vector2i(112, 40)]],
]
const WAYSTONES: Array[Array] = [
	["chrysalis_way", "Way In Waystone", Vector2i(96, 12), true],
	["chrysalis_lampblack", "Lampblack Waystone", Vector2i(72, 37), false],
	["chrysalis_floor", "Soft Floor Waystone", Vector2i(59, 63), false],
]
const LANDMARKS: Array[Array] = [["lampblack", "Lampblack", Vector2i(65, 33)]]
const REST: Vector2i = Vector2i(59, 36)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(101, 17), "FromHub": Vector2i(101, 17)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(106, 12),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromChrysalis",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(54, 95),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromChrysalis",
		"Return",
		"Waystone: back outside",
		"Heart",
		"The waystone is wrapped in silk. Something below still wants it."
	],
]
const SEAL_TITLE: String = "The inner skin"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(63, 83)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(68, 76), Vector2i(61, 76)]

const NPCS: Array[Array] = [
	[
		"Wickmistress",
		"Wickmistress Orla Snuff",
		Vector2i(62, 30),
		"orla_snuff",
		[
			"Lampblack. We came in after the light, like everything else. Mind the silk: it's still wet.",
			"Trim the wick, never blow it out. In here a breath is a terrible thing to waste.",
		]
	],
	["Trader", "Tallow", Vector2i(73, 30), "tallow", []],
	[
		"Child",
		"Pip",
		Vector2i(55, 33),
		"pip_wick",
		[
			"The moths aren't mean. They just love the light more than they love you. Who doesn't?",
			"The Dame shakes her wings before the dust comes. Shut your eyes and run sideways!",
			"Something's growing in the middle. It's warm when you put your ear on the wall.",
		]
	],
]
const STASH: Vector2i = Vector2i(77, 32)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(96, 18)

const PLACED: Array[Array] = [
	# Lampblack: silk tents around a borrowed light
	["silk_tent", Vector2i(77, 27)],
	["silk_tent", Vector2i(69, 26)],
	["silk_tent", Vector2i(59, 26)],
	["silk_tent", Vector2i(52, 29)],
	["silk_tent", Vector2i(76, 40)],
	["silk_tent", Vector2i(54, 39)],
	["market_stall", Vector2i(73, 27)],
	["lamp_cage", Vector2i(64, 38)],
	["loom_frame", Vector2i(69, 40)],
	["wick_lamp", Vector2i(66, 30)],
	["wick_lamp", Vector2i(56, 29)],
	["wick_lamp", Vector2i(80, 33)],
	["wick_lamp", Vector2i(71, 41)],
	["wick_lamp", Vector2i(50, 34)],
	# The Way In
	["moth_idol", Vector2i(107, 14)],
	["silk_pillar", Vector2i(93, 15)],
	["wick_lamp", Vector2i(104, 18)],
	["wick_lamp", Vector2i(98, 12)],
	["wax_crate", Vector2i(107, 19)],
	# The Dust Loft: where the old moths hang
	["hung_cocoon", Vector2i(30, 35)],
	["hung_cocoon", Vector2i(19, 33)],
	["hung_cocoon", Vector2i(18, 46)],
	["moth_idol", Vector2i(27, 39)],
	["moth_idol", Vector2i(11, 37)],
	["lamp_cage", Vector2i(20, 41)],
	["wax_crate", Vector2i(33, 40)],
	["wax_crate", Vector2i(27, 47)],
	["wick_lamp", Vector2i(24, 34)],
	["wick_lamp", Vector2i(21, 34)],
	["wick_lamp", Vector2i(35, 35)],
	# The Spinning Rooms
	["loom_frame", Vector2i(111, 49)],
	["loom_frame", Vector2i(100, 51)],
	["loom_frame", Vector2i(113, 63)],
	["loom_frame", Vector2i(102, 64)],
	["hung_cocoon", Vector2i(94, 60)],
	["silk_pillar", Vector2i(115, 57)],
	["wax_crate", Vector2i(109, 65)],
	["wick_lamp", Vector2i(108, 55)],
	["wick_lamp", Vector2i(101, 58)],
	["wick_lamp", Vector2i(95, 51)],
	# The Soft Floor
	["silk_pillar", Vector2i(78, 66)],
	["silk_pillar", Vector2i(49, 69)],
	["silk_pillar", Vector2i(61, 76)],
	["moth_idol", Vector2i(70, 64)],
	["hung_cocoon", Vector2i(55, 75)],
	["wax_crate", Vector2i(74, 76)],
	["wick_lamp", Vector2i(68, 67)],
	["wick_lamp", Vector2i(60, 72)],
	["wick_lamp", Vector2i(80, 74)],
	# The Snuffed Hall
	["silk_pillar", Vector2i(33, 75)],
	["silk_pillar", Vector2i(19, 71)],
	["silk_pillar", Vector2i(12, 77)],
	["silk_pillar", Vector2i(26, 85)],
	["moth_idol", Vector2i(27, 69)],
	["lamp_cage", Vector2i(20, 82)],
	["wick_lamp", Vector2i(26, 74)],
	["wick_lamp", Vector2i(20, 77)],
	["wick_lamp", Vector2i(30, 83)],
	# The lairs
	["hung_cocoon", Vector2i(31, 10)],
	["hung_cocoon", Vector2i(15, 10)],
	["moth_idol", Vector2i(31, 17)],
	["lamp_cage", Vector2i(15, 17)],
	["wick_lamp", Vector2i(27, 8)],
	["wick_lamp", Vector2i(19, 8)],
	["loom_frame", Vector2i(112, 88)],
	["loom_frame", Vector2i(98, 88)],
	["wax_crate", Vector2i(97, 92)],
	["silk_pillar", Vector2i(113, 92)],
	["wick_lamp", Vector2i(109, 87)],
	["wick_lamp", Vector2i(101, 87)],
	["silk_pillar", Vector2i(77, 94)],
	["silk_pillar", Vector2i(53, 94)],
	["hung_cocoon", Vector2i(77, 100)],
	["moth_idol", Vector2i(52, 100)],
	["wax_crate", Vector2i(69, 105)],
	["loom_frame", Vector2i(61, 105)],
	["wick_lamp", Vector2i(72, 92)],
	["wick_lamp", Vector2i(58, 92)],
	["wick_lamp", Vector2i(79, 104)],
	["wick_lamp", Vector2i(51, 104)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(28, 5),
	Vector2i(18, 5),
	Vector2i(111, 84),
	Vector2i(99, 84),
	Vector2i(73, 89),
	Vector2i(69, 89),
	Vector2i(61, 89),
	Vector2i(57, 89),
]
const SCATTER: Dictionary[String, Array] = {
	"The Dust Loft": [["shed_wings", 6], ["dust_motes", 8]],
	"The Spinning Rooms": [["shed_wings", 8], ["dust_motes", 5]],
	"The Soft Floor": [["dust_motes", 10], ["shed_wings", 5]],
	"The Snuffed Hall": [["dust_motes", 7], ["shed_wings", 3]],
	"The Way In": [["dust_motes", 3], ["shed_wings", 2]],
	"Lampblack": [["dust_motes", 4], ["candles", 4]],
}
