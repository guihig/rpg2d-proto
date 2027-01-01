extends RefCounted
## Where everything is in the Eye of the Storm, the Skyfold's raid, for
## tools/content/open_dungeon_builder.gd (all in map cells; format: hollow_layout.gd).
## The wind that folded the land up never stopped, and in the middle of it it doesn't blow at all.
## Everything it ever took has come down there: roofs, boats, trees, hats, letters and people. The
## people live in the Lull, in the calm, and are all called Stay.
##
## The way through is a pinwheel: in from the south at the Last Step, up into the Lull, and three
## arms that wind out from there. West down Roof Row and the Orchard That Flew to the Wrong
## Address; east through the Boatyard and up the Washing Lines to the Anvil; north to the Eyewall
## and round west to Loose End. Any two of their masters thin the Eyewall, and behind it is the
## place where the wind starts. The raid's run lasts one in-game day.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "gyre"
const TITLE: String = "The Eye of the Storm"
const FLAG: String = "reached_gyre"
const EXIT: String = "FromGyre"
const LEVELS: Vector2i = Vector2i(49, 50)
const SIZE: Vector2i = Vector2i(172, 138)
const SHOP: String = "res://data/shops/gyre_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/skyfold.tscn"
const DARKNESS: Color = Color(0.72, 0.75, 0.82)
const THEME: String = "gyre"
const TOWN: String = "The Lull"
const LIQUID: String = "sky"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "lull_tent"
const BANNER: String = "gyre_banner"

const REGIONS: Array[Array] = [
	["The Last Step", Vector2i(86, 126), Vector2(12, 6), "ruin"],
	["The Lull", Vector2i(86, 88), Vector2(19, 9), "town"],
	["Roof Row", Vector2i(44, 76), Vector2(14, 9), "ruin"],
	["The Orchard That Flew", Vector2i(22, 98), Vector2(13, 8), "ruin"],
	["The Boatyard", Vector2i(130, 96), Vector2(15, 9), "ruin"],
	["The Washing Lines", Vector2i(150, 62), Vector2(13, 10), "ruin"],
	["The Eyewall", Vector2i(86, 48), Vector2(18, 7), "ruin"],
]
const LAIRS: Array[Array] = [
	[
		"WrongAddress",
		"The Wrong Address",
		Rect2i(10, 114, 27, 17),
		"number_nine",
		49,
		Vector2i(23, 122)
	],
	["Anvil", "The Anvil", Rect2i(136, 22, 27, 17), "the_thunderhead", 49, Vector2i(150, 29)],
	["LooseEnd", "Loose End", Rect2i(12, 18, 28, 17), "runaway_kite", 49, Vector2i(25, 26)],
	["Heart", "Where It Starts", Rect2i(68, 6, 37, 21), "the_long_wind", 50, Vector2i(86, 15)],
]
const LIEUTENANTS: Array[String] = ["number_nine", "the_thunderhead", "runaway_kite"]
const FINAL: String = "the_long_wind"
const WAYS: Array[Array] = [
	[4, Vector2i(86, 126), Vector2i(86, 88)],
	[4, Vector2i(70, 88), Vector2i(58, 84), Vector2i(44, 76)],
	[4, Vector2i(36, 78), Vector2i(26, 86), Vector2i(22, 98)],
	[4, Vector2i(22, 98), Vector2i(22, 118)],
	[4, Vector2i(102, 88), Vector2i(114, 92), Vector2i(130, 96)],
	[4, Vector2i(138, 94), Vector2i(148, 84), Vector2i(150, 62)],
	[4, Vector2i(150, 62), Vector2i(150, 34)],
	[4, Vector2i(86, 88), Vector2i(86, 48)],
	[4, Vector2i(72, 47), Vector2i(50, 42), Vector2i(36, 30)],
	[4, Vector2i(86, 48), Vector2i(86, 22)],
	# Short ways round, arm to arm, the way the wind goes
	[3, Vector2i(44, 72), Vector2i(50, 56), Vector2i(50, 42)],
	[3, Vector2i(142, 58), Vector2i(122, 50), Vector2i(98, 48)],
]
const ROADS: Array[Array] = [
	[Vector2i(86, 129), Vector2i(86, 28)],
	[Vector2i(86, 88), Vector2i(70, 88), Vector2i(58, 84), Vector2i(44, 76), Vector2i(36, 78)],
	[Vector2i(36, 78), Vector2i(26, 86), Vector2i(22, 98), Vector2i(22, 113)],
	[Vector2i(86, 88), Vector2i(102, 88), Vector2i(114, 92), Vector2i(130, 96), Vector2i(138, 94)],
	[Vector2i(138, 94), Vector2i(148, 84), Vector2i(150, 62), Vector2i(150, 40)],
	[Vector2i(86, 48), Vector2i(72, 47), Vector2i(50, 42), Vector2i(41, 34)],
]
const POOLS: Array[Array] = [
	# Holes, with sky in them (none in the lairs: a hero backing away from a boss should not back
	# into one)
	[Vector2i(37, 70), Vector2(2.8, 1.6)],
	[Vector2i(52, 80), Vector2(2.4, 1.4)],
	[Vector2i(14, 94), Vector2(2.6, 1.5)],
	[Vector2i(136, 102), Vector2(3.2, 1.7)],
	[Vector2i(121, 90), Vector2(2.6, 1.4)],
	[Vector2i(158, 67), Vector2(2.8, 1.6)],
	[Vector2i(143, 55), Vector2(2.4, 1.4)],
]

const VANE: String = "vane_rooster"
const HAIL: String = "hailmonger"
const CASTER: String = "forecaster"
const BROLLY: String = "stray_umbrella"
const NEST: String = "lost_heap"
const GUARD: String = "windcaller"
const ENEMIES: Dictionary[String, String] = {
	VANE: "res://src/entities/enemies/vane_rooster.tscn",
	HAIL: "res://src/entities/enemies/hailmonger.tscn",
	CASTER: "res://src/entities/enemies/forecaster.tscn",
	BROLLY: "res://src/entities/enemies/stray_umbrella.tscn",
	NEST: "res://src/entities/enemies/nest/lost_heap.tscn",
	GUARD: "res://src/entities/enemies/windcaller.tscn",
	"number_nine": "res://src/entities/enemies/boss/number_nine.tscn",
	"the_thunderhead": "res://src/entities/enemies/boss/the_thunderhead.tscn",
	"runaway_kite": "res://src/entities/enemies/boss/runaway_kite.tscn",
	"the_long_wind": "res://src/entities/enemies/boss/the_long_wind.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(33, 75), &"rich_zephyrite_vein"],
	[Vector2i(12, 100), &"rich_zephyrite_vein"],
	[Vector2i(141, 98), &"rich_zephyrite_vein"],
	[Vector2i(160, 60), &"rich_zephyrite_vein"],
	[Vector2i(71, 49), &"rich_zephyrite_vein"],
]
const CAMPS: Array[Array] = [
	# Roof Row: what the weathervanes came down with
	[Vector2i(38, 77), 49, [NEST, BROLLY, BROLLY], ""],
	[Vector2i(50, 73), 49, [VANE, HAIL], ""],
	[Vector2i(44, 82), 49, [CASTER, VANE], ""],
	# The Orchard That Flew
	[Vector2i(16, 99), 49, [HAIL, HAIL], ""],
	[Vector2i(29, 95), 49, [NEST, BROLLY, VANE], ""],
	[Vector2i(26, 103), 49, [CASTER, GUARD], ""],
	# The Boatyard
	[Vector2i(123, 97), 49, [VANE, CASTER], ""],
	[Vector2i(135, 92), 49, [NEST, BROLLY, BROLLY], ""],
	[Vector2i(128, 102), 49, [HAIL, VANE], ""],
	# The Washing Lines
	[Vector2i(144, 63), 49, [CASTER, HAIL], ""],
	[Vector2i(156, 60), 49, [NEST, BROLLY, VANE], ""],
	[Vector2i(149, 70), 49, [GUARD, BROLLY], ""],
	# The Eyewall
	[Vector2i(76, 46), 49, [GUARD, CASTER], ""],
	[Vector2i(96, 46), 49, [VANE, HAIL], ""],
	[Vector2i(94, 53), 49, [NEST, BROLLY, BROLLY], ""],
	# Patrols
	[Vector2i(59, 84), 49, [VANE, BROLLY], [Vector2i(63, 86), Vector2i(55, 82)]],
	[Vector2i(113, 91), 49, [HAIL, BROLLY], [Vector2i(109, 90), Vector2i(117, 93)]],
	[Vector2i(148, 84), 49, [VANE, CASTER], [Vector2i(144, 88), Vector2i(149, 78)]],
	[Vector2i(86, 64), 49, [HAIL, VANE], [Vector2i(86, 69), Vector2i(86, 59)]],
	[Vector2i(54, 43), 49, [CASTER, BROLLY], [Vector2i(60, 45), Vector2i(49, 41)]],
	[Vector2i(120, 49), 49, [GUARD, BROLLY], [Vector2i(114, 48), Vector2i(126, 52)]],
]
const WAYSTONES: Array[Array] = [
	["gyre_step", "Last Step Waystone", Vector2i(93, 123), true],
	["gyre_lull", "Lull Waystone", Vector2i(99, 92), false],
	["gyre_boats", "Boatyard Waystone", Vector2i(130, 90), false],
	["gyre_roofs", "Roof Row Waystone", Vector2i(44, 70), false],
	["gyre_wall", "Eyewall Waystone", Vector2i(80, 52), false],
]
const LANDMARKS: Array[Array] = [["the_lull", "The Lull", Vector2i(86, 88)]]
const REST: Vector2i = Vector2i(94, 91)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(86, 129), "FromHub": Vector2i(86, 129)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(79, 123),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromGyre",
		"Return",
		"Waystone: back to the Last Post",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(99, 10),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromGyre",
		"Return",
		"Waystone: back to the Last Post",
		"Heart",
		"The waystone hums, and hums, and stops to draw breath. The wind is still about."
	],
]
const SEAL_TITLE: String = "The Eyewall"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(85, 34)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(81, 44), Vector2i(91, 44), Vector2i(91, 51)]

const NPCS: Array[Array] = [
	[
		"Mother",
		"Mother Ottla Stay",
		Vector2i(80, 84),
		"ottla_stay",
		[
			"This is the Lull. Mind the line, those are somebody's. We don't know whose.",
			"I held on to my umbrella. That was the mistake. I was nineteen, and here I am.",
		]
	],
	["Trader", "Abel Stay", Vector2i(95, 84), "abel_stay", []],
	[
		"Child",
		"Dot",
		Vector2i(76, 89),
		"dot_stay",
		[
			"I came in a pram! I don't remember it. Everyone says I was very calm about it.",
			"When Number Nine's chimney goes, it's about to jump. It wants to land on your street.",
			"The Kite always swoops in a straight line. Stand by its tail and it can't see you.",
		]
	],
]
const STASH: Vector2i = Vector2i(73, 92)
const DAILY: bool = true
const RUN_STONE: Vector2i = Vector2i(92, 129)

const PLACED: Array[Array] = [
	# The Lull: everything in it came by air
	["lull_tent", Vector2i(72, 85)],
	["lull_tent", Vector2i(78, 83)],
	["lull_tent", Vector2i(100, 86)],
	["lull_tent", Vector2i(78, 94)],
	["lull_tent", Vector2i(94, 95)],
	["washing_line", Vector2i(91, 81)],
	["piled_furniture", Vector2i(84, 82)],
	["blown_door", Vector2i(69, 91)],
	["calm_lamp", Vector2i(83, 86)],
	["calm_lamp", Vector2i(90, 86)],
	["calm_lamp", Vector2i(83, 93)],
	["calm_lamp", Vector2i(90, 94)],
	# The Last Step
	["blown_door", Vector2i(77, 128)],
	["vane_post", Vector2i(95, 127)],
	["calm_lamp", Vector2i(82, 123)],
	["calm_lamp", Vector2i(90, 123)],
	# Roof Row
	["broken_roof", Vector2i(42, 71)],
	["broken_roof", Vector2i(49, 77)],
	["broken_roof", Vector2i(36, 82)],
	["broken_roof", Vector2i(50, 69)],
	["vane_post", Vector2i(46, 72)],
	["vane_post", Vector2i(54, 76)],
	["vane_post", Vector2i(40, 81)],
	["blown_door", Vector2i(33, 79)],
	["calm_lamp", Vector2i(41, 74)],
	["calm_lamp", Vector2i(48, 82)],
	# The Orchard That Flew
	["uprooted_tree", Vector2i(18, 94)],
	["uprooted_tree", Vector2i(26, 93)],
	["uprooted_tree", Vector2i(32, 99)],
	["uprooted_tree", Vector2i(18, 104)],
	["spiral_stone", Vector2i(25, 99)],
	["calm_lamp", Vector2i(19, 100)],
	["calm_lamp", Vector2i(28, 100)],
	# The Boatyard
	["wedged_boat", Vector2i(118, 95)],
	["wedged_boat", Vector2i(126, 92)],
	["wedged_boat", Vector2i(140, 95)],
	["wedged_boat", Vector2i(131, 104)],
	["wedged_boat", Vector2i(121, 102)],
	["piled_furniture", Vector2i(139, 90)],
	["calm_lamp", Vector2i(126, 98)],
	["calm_lamp", Vector2i(134, 98)],
	# The Washing Lines
	["washing_line", Vector2i(145, 59)],
	["washing_line", Vector2i(155, 56)],
	["washing_line", Vector2i(154, 64)],
	["washing_line", Vector2i(144, 68)],
	["washing_line", Vector2i(154, 69)],
	["calm_lamp", Vector2i(147, 65)],
	["calm_lamp", Vector2i(153, 59)],
	["calm_lamp", Vector2i(145, 72)],
	# The Eyewall
	["spiral_stone", Vector2i(75, 44)],
	["spiral_stone", Vector2i(99, 45)],
	["spiral_stone", Vector2i(89, 55)],
	["piled_furniture", Vector2i(75, 52)],
	["broken_roof", Vector2i(99, 50)],
	["calm_lamp", Vector2i(83, 49)],
	["calm_lamp", Vector2i(90, 47)],
	# The Wrong Address: a street, more or less
	["blown_door", Vector2i(13, 117)],
	["blown_door", Vector2i(16, 117)],
	["blown_door", Vector2i(29, 117)],
	["blown_door", Vector2i(32, 117)],
	["piled_furniture", Vector2i(14, 128)],
	["piled_furniture", Vector2i(33, 128)],
	["calm_lamp", Vector2i(19, 117)],
	["calm_lamp", Vector2i(26, 117)],
	# The Anvil
	["spiral_stone", Vector2i(139, 26)],
	["spiral_stone", Vector2i(160, 26)],
	["wedged_boat", Vector2i(140, 36)],
	["broken_roof", Vector2i(158, 36)],
	["calm_lamp", Vector2i(144, 25)],
	["calm_lamp", Vector2i(156, 25)],
	# Loose End
	["vane_post", Vector2i(16, 22)],
	["vane_post", Vector2i(35, 22)],
	["uprooted_tree", Vector2i(15, 32)],
	["washing_line", Vector2i(25, 21)],
	["calm_lamp", Vector2i(21, 21)],
	["calm_lamp", Vector2i(30, 21)],
	# Where It Starts
	["spiral_stone", Vector2i(72, 10)],
	["spiral_stone", Vector2i(101, 17)],
	["spiral_stone", Vector2i(71, 18)],
	["blown_door", Vector2i(80, 9)],
	["blown_door", Vector2i(86, 8)],
	["blown_door", Vector2i(92, 9)],
	["piled_furniture", Vector2i(73, 24)],
	["lull_tent", Vector2i(99, 24)],
	["calm_lamp", Vector2i(76, 10)],
	["calm_lamp", Vector2i(96, 10)],
	["calm_lamp", Vector2i(81, 25)],
	["calm_lamp", Vector2i(92, 25)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(17, 114),
	Vector2i(28, 114),
	Vector2i(147, 22),
	Vector2i(153, 22),
	Vector2i(22, 18),
	Vector2i(29, 18),
	Vector2i(77, 6),
	Vector2i(83, 6),
	Vector2i(89, 6),
	Vector2i(95, 6),
]
const SCATTER: Dictionary[String, Array] = {
	"The Last Step": [["loose_letters", 5], ["lost_hats", 2]],
	"The Lull": [["lost_hats", 4]],
	"Roof Row": [["lost_hats", 5], ["loose_letters", 6]],
	"The Orchard That Flew": [["loose_letters", 6], ["lost_hats", 3]],
	"The Boatyard": [["lost_hats", 6], ["loose_letters", 5]],
	"The Washing Lines": [["lost_hats", 8], ["loose_letters", 3]],
	"The Eyewall": [["loose_letters", 9], ["lost_hats", 4]],
}
