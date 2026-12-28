extends RefCounted
## Where everything is in the Last Lantern, the Duskmere's raid, for
## tools/content/open_dungeon_builder.gd (all in map cells; format: hollow_layout.gd).
## When the sun went down for the last time, the keepers of the lighthouse on the north
## point lit the great lamp from its last ray and swore to keep it. A hundred years on the
## flame has stopped needing oil. It burns the tower instead, and what it does not light
## the dark has come in to take. The keepers still live in their hall at the bottom.
##
## The way through: the Sea Door, in the south, then around in any order. The Shutter
## stands in the Shutter Room, north-west; the Night Watch walks the Outer Gallery,
## north-east; the Unlit fills the Dark Store, east. Two of them open the stair, and at
## the top is the Lamp Room. The raid's run lasts one in-game day.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "lantern"
const TITLE: String = "Last Lantern"
const FLAG: String = "reached_lantern"
const EXIT: String = "FromLantern"
const LEVELS: Vector2i = Vector2i(32, 33)
const SIZE: Vector2i = Vector2i(168, 120)
const SHOP: String = "res://data/shops/lantern_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/duskmere.tscn"
const DARKNESS: Color = Color(0.4, 0.38, 0.5)
const THEME: String = "lantern"
const TOWN: String = "The Keepers' Hall"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "keeper_bunk"
const BANNER: String = "lantern_banner"

const REGIONS: Array[Array] = [
	["The Sea Door", Vector2i(75, 107), Vector2(12, 6), "rug", "room"],
	["The Keepers' Hall", Vector2i(37, 92), Vector2(17, 9), "plain", "room"],
	["The Oil Store", Vector2i(75, 72), Vector2(18, 9), "rug", "room"],
	["The Wick Room", Vector2i(24, 57), Vector2(13, 10), "plain", "room"],
	["The Lens Gallery", Vector2i(118, 92), Vector2(15, 10), "plain", "room"],
	["The Watch Rooms", Vector2i(122, 50), Vector2(14, 10), "rug", "room"],
	["The Great Stair", Vector2i(75, 41), Vector2(16, 6), "rug", "room"],
]
const LAIRS: Array[Array] = [
	[
		"ShutterRoom",
		"The Shutter Room",
		Rect2i(12, 20, 24, 15),
		"the_shutter",
		32,
		Vector2i(24, 25)
	],
	["Gallery", "The Outer Gallery", Rect2i(110, 12, 25, 16), "night_watch", 32, Vector2i(122, 18)],
	["DarkStore", "The Dark Store", Rect2i(139, 84, 23, 16), "the_unlit", 32, Vector2i(150, 90)],
	["LampRoom", "The Lamp Room", Rect2i(58, 5, 35, 20), "last_flame", 33, Vector2i(75, 13)],
]
const LIEUTENANTS: Array[String] = ["the_shutter", "night_watch", "the_unlit"]
const FINAL: String = "last_flame"
const WAYS: Array[Array] = [
	[4, Vector2i(75, 107), Vector2i(75, 72)],
	[4, Vector2i(75, 92), Vector2i(37, 92)],
	[4, Vector2i(75, 92), Vector2i(118, 92)],
	[4, Vector2i(30, 92), Vector2i(30, 57)],
	[4, Vector2i(24, 57), Vector2i(24, 28)],
	[4, Vector2i(24, 65), Vector2i(75, 65)],
	[4, Vector2i(75, 72), Vector2i(75, 14)],
	[4, Vector2i(75, 70), Vector2i(122, 70), Vector2i(122, 50)],
	[4, Vector2i(118, 92), Vector2i(118, 70)],
	[4, Vector2i(122, 50), Vector2i(122, 20)],
	[4, Vector2i(118, 92), Vector2i(148, 92)],
	[3, Vector2i(28, 31), Vector2i(46, 31), Vector2i(46, 41), Vector2i(75, 41)],
	[3, Vector2i(116, 24), Vector2i(100, 24), Vector2i(100, 42), Vector2i(75, 42)],
]
const ROADS: Array[Array] = [
	[Vector2i(75, 109), Vector2i(75, 27)],
	[Vector2i(75, 92), Vector2i(37, 92)],
	[Vector2i(75, 92), Vector2i(118, 92), Vector2i(138, 92)],
	[Vector2i(30, 83), Vector2i(30, 57), Vector2i(24, 57), Vector2i(24, 36)],
	[Vector2i(75, 70), Vector2i(122, 70), Vector2i(122, 29)],
]
const POOLS: Array[Array] = [
	# Where the sea comes in through the floor
	[Vector2i(112, 88), Vector2(3.6, 2.0)],
	[Vector2i(125, 88), Vector2(3.2, 1.8)],
	[Vector2i(112, 97), Vector2(3.0, 1.6)],
	[Vector2i(126, 97), Vector2(3.0, 1.6)],
	[Vector2i(17, 53), Vector2(2.4, 1.4)],
]

const WARDEN: String = "wickwarden"
const SHOT: String = "sootshot"
const SAYER: String = "dimsayer"
const MITE: String = "shadowmite"
const NEST: String = "dark_well"
const GUARD: String = "hush"
const ENEMIES: Dictionary[String, String] = {
	WARDEN: "res://src/entities/enemies/wickwarden.tscn",
	SHOT: "res://src/entities/enemies/sootshot.tscn",
	SAYER: "res://src/entities/enemies/dimsayer.tscn",
	MITE: "res://src/entities/enemies/shadowmite.tscn",
	NEST: "res://src/entities/enemies/nest/dark_well.tscn",
	GUARD: "res://src/entities/enemies/hush.tscn",
	"the_shutter": "res://src/entities/enemies/boss/the_shutter.tscn",
	"night_watch": "res://src/entities/enemies/boss/night_watch.tscn",
	"the_unlit": "res://src/entities/enemies/boss/the_unlit.tscn",
	"last_flame": "res://src/entities/enemies/boss/last_flame.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(11, 62), &"rich_nadir_vein"],
	[Vector2i(37, 50), &"rich_tideiron_vein"],
	[Vector2i(133, 97), &"rich_nadir_vein"],
	[Vector2i(136, 45), &"rich_nadir_vein"],
	[Vector2i(58, 78), &"rich_tideiron_vein"],
]
const CAMPS: Array[Array] = [
	# The Oil Store
	[Vector2i(64, 75), 25, [WARDEN, SAYER], ""],
	[Vector2i(86, 68), 25, [SHOT, SHOT], ""],
	[Vector2i(66, 64), 25, [NEST, MITE, MITE], ""],
	[Vector2i(86, 80), 25, [SAYER, MITE, WARDEN], ""],
	# The Wick Room
	[Vector2i(17, 60), 25, [NEST, MITE, MITE], ""],
	[Vector2i(32, 50), 25, [WARDEN, SHOT], ""],
	[Vector2i(16, 49), 25, [SAYER, SAYER], ""],
	# The Lens Gallery: the old lenses, still pointing out to sea
	[Vector2i(108, 92), 25, [SAYER, SHOT], ""],
	[Vector2i(128, 92), 25, [NEST, WARDEN], ""],
	[Vector2i(119, 99), 25, [SAYER, MITE, MITE], ""],
	# The Watch Rooms: the night watch slept here, in turns
	[Vector2i(113, 47), 25, [GUARD, WARDEN], ""],
	[Vector2i(131, 47), 25, [SHOT, SAYER], ""],
	[Vector2i(115, 56), 25, [NEST, MITE, MITE], ""],
	[Vector2i(130, 57), 25, [WARDEN, SHOT], ""],
	# The Great Stair
	[Vector2i(66, 42), 25, [GUARD, SAYER], ""],
	[Vector2i(85, 41), 25, [WARDEN, SHOT], ""],
	# Patrols
	[Vector2i(24, 41), 25, [WARDEN, MITE], [Vector2i(24, 44), Vector2i(24, 38)]],
	[Vector2i(100, 33), 25, [SHOT, MITE], [Vector2i(100, 38), Vector2i(100, 28)]],
	[Vector2i(100, 70), 25, [WARDEN, SAYER], [Vector2i(96, 70), Vector2i(108, 70)]],
	[Vector2i(46, 65), 25, [SHOT, MITE], [Vector2i(42, 65), Vector2i(52, 65)]],
	[Vector2i(122, 35), 25, [GUARD, SAYER], [Vector2i(122, 38), Vector2i(122, 32)]],
]
const WAYSTONES: Array[Array] = [
	["lantern_sea_door", "Sea Door Waystone", Vector2i(82, 104), true],
	["lantern_hall", "Keepers' Hall Waystone", Vector2i(31, 96), false],
	["lantern_oil", "Oil Store Waystone", Vector2i(69, 79), false],
	["lantern_stair", "Great Stair Waystone", Vector2i(82, 45), false],
]
const LANDMARKS: Array[Array] = [["keepers_hall", "The Keepers' Hall", Vector2i(37, 92)]]
const REST: Vector2i = Vector2i(44, 96)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(75, 110), "FromHub": Vector2i(75, 110)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(68, 104),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromLantern",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(88, 11),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromLantern",
		"Return",
		"Waystone: back outside",
		"LampRoom",
		"The waystone is too bright to look at. Something up there has to go out first."
	],
]
const SEAL_TITLE: String = "The stair door"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 30)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(70, 45), Vector2i(79, 37), Vector2i(70, 37)]

const NPCS: Array[Array] = [
	[
		"Keeper",
		"Head Keeper Oriel Vane",
		Vector2i(40, 88),
		"oriel_vane",
		[
			"Wipe your feet. Mind the lamps. We have kept it lit a hundred years; it isn't ours now.",
			"It was the last of the sun. We'd have kept it in a teacup if we had to. Now it keeps us.",
		]
	],
	["Trader", "Wicker Hobb", Vector2i(28, 88), "wicker_hobb", []],
	[
		"Child",
		"Little Flint",
		Vector2i(47, 91),
		"little_flint",
		[
			"I'm allowed one match a year. I'm saving it.",
			"The Shutter opens before it shines. When the slats open, stand where they don't point.",
			"The Night Watch rings his bell before he asks. If you hear it, don't be anywhere.",
		]
	],
]
const STASH: Vector2i = Vector2i(22, 92)
const DAILY: bool = true
const RUN_STONE: Vector2i = Vector2i(82, 110)

const PLACED: Array[Array] = [
	# The Keepers' Hall: the keepers and their children, and one lamp each
	["keeper_bunk", Vector2i(22, 85)],
	["keeper_bunk", Vector2i(33, 85)],
	["keeper_bunk", Vector2i(43, 85)],
	["keeper_bunk", Vector2i(50, 87)],
	["keeper_bunk", Vector2i(22, 99)],
	["keeper_bunk", Vector2i(50, 99)],
	["market_stall", Vector2i(28, 85)],
	["oil_tank", Vector2i(37, 97)],
	["keeper_lamp", Vector2i(25, 87)],
	["keeper_lamp", Vector2i(37, 86)],
	["keeper_lamp", Vector2i(47, 86)],
	["keeper_lamp", Vector2i(27, 99)],
	["keeper_lamp", Vector2i(42, 99)],
	["keeper_lamp", Vector2i(53, 94)],
	# The Sea Door
	["lamp_rack", Vector2i(66, 109)],
	["lamp_rack", Vector2i(84, 107)],
	["lens_pillar", Vector2i(66, 105)],
	["keeper_lamp", Vector2i(71, 103)],
	["keeper_lamp", Vector2i(79, 103)],
	["keeper_lamp", Vector2i(70, 112)],
	["keeper_lamp", Vector2i(80, 112)],
	# The Oil Store
	["wick_spool", Vector2i(60, 68)],
	["wick_spool", Vector2i(90, 73)],
	["wick_spool", Vector2i(71, 69)],
	["oil_tank", Vector2i(80, 71)],
	["oil_tank", Vector2i(62, 79)],
	["keeper_statue", Vector2i(70, 65)],
	["keeper_statue", Vector2i(81, 65)],
	["lens_pillar", Vector2i(59, 74)],
	["lens_pillar", Vector2i(91, 80)],
	["turning_gear", Vector2i(69, 74)],
	["turning_gear", Vector2i(85, 72)],
	["keeper_lamp", Vector2i(79, 79)],
	# The Wick Room
	["lamp_rack", Vector2i(13, 50)],
	["lamp_rack", Vector2i(21, 49)],
	["lamp_rack", Vector2i(35, 55)],
	["lamp_rack", Vector2i(13, 65)],
	["oil_tank", Vector2i(27, 62)],
	["lens_pillar", Vector2i(36, 63)],
	["lens_pillar", Vector2i(12, 57)],
	["turning_gear", Vector2i(27, 52)],
	["keeper_lamp", Vector2i(20, 57)],
	["keeper_lamp", Vector2i(33, 66)],
	# The Lens Gallery
	["keeper_statue", Vector2i(106, 84)],
	["keeper_statue", Vector2i(112, 84)],
	["keeper_statue", Vector2i(123, 84)],
	["keeper_statue", Vector2i(129, 84)],
	["lens_pillar", Vector2i(105, 97)],
	["lens_pillar", Vector2i(132, 87)],
	["wick_spool", Vector2i(122, 91)],
	["turning_gear", Vector2i(115, 86)],
	["turning_gear", Vector2i(121, 96)],
	["keeper_lamp", Vector2i(106, 89)],
	# The Guest Wing
	["lamp_rack", Vector2i(110, 43)],
	["lamp_rack", Vector2i(117, 44)],
	["lamp_rack", Vector2i(134, 51)],
	["lamp_rack", Vector2i(109, 52)],
	["keeper_statue", Vector2i(128, 42)],
	["wick_spool", Vector2i(125, 59)],
	["lens_pillar", Vector2i(110, 59)],
	["lens_pillar", Vector2i(135, 58)],
	["turning_gear", Vector2i(119, 49)],
	["turning_gear", Vector2i(126, 51)],
	["keeper_lamp", Vector2i(135, 43)],
	# The Great Stair
	["lens_pillar", Vector2i(61, 37)],
	["lens_pillar", Vector2i(89, 37)],
	["wick_spool", Vector2i(70, 47)],
	["lamp_rack", Vector2i(89, 46)],
	["turning_gear", Vector2i(71, 41)],
	["keeper_lamp", Vector2i(79, 46)],
	# The lairs
	["wick_spool", Vector2i(15, 25)],
	["lamp_rack", Vector2i(32, 25)],
	["lens_pillar", Vector2i(14, 29)],
	["keeper_lamp", Vector2i(20, 24)],
	["keeper_lamp", Vector2i(28, 24)],
	["oil_tank", Vector2i(113, 17)],
	["oil_tank", Vector2i(131, 17)],
	["oil_tank", Vector2i(113, 25)],
	["lens_pillar", Vector2i(132, 25)],
	["turning_gear", Vector2i(117, 16)],
	["turning_gear", Vector2i(127, 16)],
	["keeper_statue", Vector2i(143, 87)],
	["keeper_statue", Vector2i(158, 87)],
	["lens_pillar", Vector2i(142, 97)],
	["lens_pillar", Vector2i(159, 97)],
	["turning_gear", Vector2i(146, 88)],
	["turning_gear", Vector2i(154, 88)],
	["wick_spool", Vector2i(75, 8)],
	["oil_tank", Vector2i(70, 9)],
	["keeper_statue", Vector2i(64, 9)],
	["keeper_statue", Vector2i(85, 9)],
	["lens_pillar", Vector2i(61, 14)],
	["lens_pillar", Vector2i(90, 20)],
	["turning_gear", Vector2i(79, 10)],
	["turning_gear", Vector2i(67, 13)],
	["turning_gear", Vector2i(83, 14)],
	["lamp_rack", Vector2i(62, 22)],
	["turning_gear", Vector2i(71, 23)],
	["turning_gear", Vector2i(79, 23)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(21, 20),
	Vector2i(27, 20),
	Vector2i(119, 12),
	Vector2i(125, 12),
	Vector2i(148, 84),
	Vector2i(153, 84),
	Vector2i(68, 5),
	Vector2i(72, 5),
	Vector2i(78, 5),
	Vector2i(82, 5),
]
const SCATTER: Dictionary[String, Array] = {
	"The Oil Store": [["soot", 12], ["ash_motes", 5]],
	"The Wick Room": [["soot", 7], ["ash_motes", 4]],
	"The Lens Gallery": [["soot", 9], ["ash_motes", 2]],
	"The Watch Rooms": [["ash_motes", 7], ["soot", 7]],
	"The Great Stair": [["soot", 6], ["ash_motes", 2]],
	"The Sea Door": [["soot", 4], ["ash_motes", 2]],
	"The Keepers' Hall": [["candles", 6]],
}
