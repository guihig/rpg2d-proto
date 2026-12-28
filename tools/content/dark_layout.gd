extends RefCounted
## Where everything is in the Beating Dark, Giantsfall's raid, for
## tools/content/open_dungeon_builder.gd (all in map cells; format: hollow_layout.gd).
## The giant has been dead three hundred years and its heart is still beating. Something
## rode down from the sky inside it and works the heart to keep its ride alive. The
## Pulsehold folk live in the Right Atrium, in time with the beat.
##
## The way through: the Pulse Door, in the south, then around in any order. The Valve
## stands in the Valve Room, north-west; the Murmur walks the Outer Wall, north-east; the
## Clot King blocks the Blocked Vein, east. Two of them slacken the Heartstrings, and at
## the top is the Top of the Heart. The raid's run lasts one in-game day.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "dark"
const TITLE: String = "The Beating Dark"
const FLAG: String = "reached_dark"
const EXIT: String = "FromDark"
const LEVELS: Vector2i = Vector2i(39, 40)
const SIZE: Vector2i = Vector2i(168, 120)
const SHOP: String = "res://data/shops/dark_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/giantsfall.tscn"
const DARKNESS: Color = Color(0.5, 0.3, 0.34)
const THEME: String = "gullet"
const TOWN: String = "The Right Atrium"
const LIQUID: String = "wine"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "pulse_cot"
const BANNER: String = "pulse_banner"

const REGIONS: Array[Array] = [
	["The Pulse Door", Vector2i(75, 107), Vector2(12, 6), "rug", "room"],
	["The Right Atrium", Vector2i(37, 92), Vector2(17, 9), "plain", "room"],
	["The Bloodways", Vector2i(75, 72), Vector2(18, 9), "rug", "room"],
	["The Left Chamber", Vector2i(24, 57), Vector2(13, 10), "plain", "room"],
	["The Drum", Vector2i(118, 92), Vector2(15, 10), "plain", "room"],
	["The Right Chamber", Vector2i(122, 50), Vector2(14, 10), "rug", "room"],
	["The Heartstrings", Vector2i(75, 41), Vector2(16, 6), "rug", "room"],
]
const LAIRS: Array[Array] = [
	["ValveRoom", "The Valve Room", Rect2i(12, 20, 24, 15), "the_valve", 39, Vector2i(24, 25)],
	["OuterWall", "The Outer Wall", Rect2i(110, 12, 25, 16), "the_murmur", 39, Vector2i(122, 18)],
	[
		"BlockedVein",
		"The Blocked Vein",
		Rect2i(139, 84, 23, 16),
		"clot_king",
		39,
		Vector2i(150, 90)
	],
	[
		"TopOfHeart",
		"The Top of the Heart",
		Rect2i(58, 5, 35, 20),
		"the_stowaway",
		40,
		Vector2i(75, 13)
	],
]
const LIEUTENANTS: Array[String] = ["the_valve", "the_murmur", "clot_king"]
const FINAL: String = "the_stowaway"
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
	# Where the blood pools on the floor
	[Vector2i(112, 88), Vector2(3.6, 2.0)],
	[Vector2i(125, 88), Vector2(3.2, 1.8)],
	[Vector2i(112, 97), Vector2(3.0, 1.6)],
	[Vector2i(126, 97), Vector2(3.0, 1.6)],
	[Vector2i(17, 53), Vector2(2.4, 1.4)],
]

const WARDEN: String = "valve_warden"
const SHOT: String = "clot_slinger"
const SAYER: String = "pulse_singer"
const MITE: String = "clotmite"
const NEST: String = "bleeding_vein"
const GUARD: String = "pulsecaller"
const ENEMIES: Dictionary[String, String] = {
	WARDEN: "res://src/entities/enemies/valve_warden.tscn",
	SHOT: "res://src/entities/enemies/clot_slinger.tscn",
	SAYER: "res://src/entities/enemies/pulse_singer.tscn",
	MITE: "res://src/entities/enemies/clotmite.tscn",
	NEST: "res://src/entities/enemies/nest/bleeding_vein.tscn",
	GUARD: "res://src/entities/enemies/pulsecaller.tscn",
	"the_valve": "res://src/entities/enemies/boss/the_valve.tscn",
	"the_murmur": "res://src/entities/enemies/boss/the_murmur.tscn",
	"clot_king": "res://src/entities/enemies/boss/clot_king.tscn",
	"the_stowaway": "res://src/entities/enemies/boss/the_stowaway.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(11, 62), &"rich_skyiron_vein"],
	[Vector2i(37, 50), &"rich_skyiron_vein"],
	[Vector2i(133, 97), &"rich_skyiron_vein"],
	[Vector2i(136, 45), &"rich_skyiron_vein"],
	[Vector2i(58, 78), &"rich_skyiron_vein"],
]
const CAMPS: Array[Array] = [
	# The Bloodways
	[Vector2i(64, 75), 39, [WARDEN, SAYER], ""],
	[Vector2i(86, 68), 39, [SHOT, SHOT], ""],
	[Vector2i(66, 64), 39, [NEST, MITE, MITE], ""],
	[Vector2i(86, 80), 39, [SAYER, MITE, WARDEN], ""],
	# The Left Chamber
	[Vector2i(17, 60), 39, [NEST, MITE, MITE], ""],
	[Vector2i(32, 50), 39, [WARDEN, SHOT], ""],
	[Vector2i(16, 49), 39, [SAYER, SAYER], ""],
	# The Drum: where the beat is loudest
	[Vector2i(108, 92), 39, [SAYER, SHOT], ""],
	[Vector2i(128, 92), 39, [NEST, WARDEN], ""],
	[Vector2i(119, 99), 39, [SAYER, MITE, MITE], ""],
	# The Right Chamber
	[Vector2i(113, 47), 39, [GUARD, WARDEN], ""],
	[Vector2i(131, 47), 39, [SHOT, SAYER], ""],
	[Vector2i(115, 56), 39, [NEST, MITE, MITE], ""],
	[Vector2i(130, 57), 39, [WARDEN, SHOT], ""],
	# The Heartstrings
	[Vector2i(66, 42), 39, [GUARD, SAYER], ""],
	[Vector2i(85, 41), 39, [WARDEN, SHOT], ""],
	# Patrols
	[Vector2i(24, 41), 39, [WARDEN, MITE], [Vector2i(24, 44), Vector2i(24, 38)]],
	[Vector2i(100, 33), 39, [SHOT, MITE], [Vector2i(100, 38), Vector2i(100, 28)]],
	[Vector2i(100, 70), 39, [WARDEN, SAYER], [Vector2i(96, 70), Vector2i(108, 70)]],
	[Vector2i(46, 65), 39, [SHOT, MITE], [Vector2i(42, 65), Vector2i(52, 65)]],
	[Vector2i(122, 35), 39, [GUARD, SAYER], [Vector2i(122, 38), Vector2i(122, 32)]],
]
const WAYSTONES: Array[Array] = [
	["dark_door", "Pulse Door Waystone", Vector2i(82, 104), true],
	["dark_atrium", "Right Atrium Waystone", Vector2i(31, 96), false],
	["dark_bloodways", "Bloodways Waystone", Vector2i(69, 79), false],
	["dark_strings", "Heartstrings Waystone", Vector2i(82, 45), false],
]
const LANDMARKS: Array[Array] = [["right_atrium", "The Right Atrium", Vector2i(37, 92)]]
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
		"FromDark",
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
		"FromDark",
		"Return",
		"Waystone: back outside",
		"TopOfHeart",
		"The waystone beats in time with the heart. Something up there is keeping it going."
	],
]
const SEAL_TITLE: String = "The Heartstrings"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 30)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(70, 45), Vector2i(79, 37), Vector2i(70, 37)]

const NPCS: Array[Array] = [
	[
		"Pulsekeeper",
		"Pulsekeeper Odile Thrum",
		Vector2i(40, 88),
		"odile_thrum",
		[
			"Welcome to the Pulsehold. Step in time, please; it's rude not to.",
			"We came down to hear it beat. Our grandmothers did. Nobody has ever gone back up.",
		]
	],
	["Trader", "Hollin Thrum", Vector2i(28, 88), "hollin_thrum", []],
	[
		"Child",
		"Tock",
		Vector2i(47, 91),
		"tock_thrum",
		[
			"I was born on the downbeat. Mum says that's lucky. Ba-dum.",
			"The Valve opens before it pushes. When the flaps go wide, get out of the way of them.",
			"The Murmur skips before it shouts. Count the beats; when one is missing, run.",
		]
	],
]
const STASH: Vector2i = Vector2i(22, 92)
const DAILY: bool = true
const RUN_STONE: Vector2i = Vector2i(82, 110)

const PLACED: Array[Array] = [
	# The Right Atrium: the Pulsehold's cots, a vein-lamp each
	["pulse_cot", Vector2i(22, 85)],
	["pulse_cot", Vector2i(33, 85)],
	["pulse_cot", Vector2i(43, 85)],
	["pulse_cot", Vector2i(50, 87)],
	["pulse_cot", Vector2i(22, 99)],
	["pulse_cot", Vector2i(50, 99)],
	["market_stall", Vector2i(28, 85)],
	["bone_cask", Vector2i(37, 97)],
	["vein_lamp", Vector2i(25, 87)],
	["vein_lamp", Vector2i(37, 86)],
	["vein_lamp", Vector2i(47, 86)],
	["vein_lamp", Vector2i(27, 99)],
	["vein_lamp", Vector2i(42, 99)],
	["vein_lamp", Vector2i(53, 94)],
	# The Pulse Door
	["drum_rack", Vector2i(66, 109)],
	["drum_rack", Vector2i(84, 107)],
	["artery_column", Vector2i(66, 105)],
	["vein_lamp", Vector2i(71, 103)],
	["vein_lamp", Vector2i(79, 103)],
	["vein_lamp", Vector2i(70, 112)],
	["vein_lamp", Vector2i(80, 112)],
	# The Bloodways
	["sinew_coil", Vector2i(60, 68)],
	["sinew_coil", Vector2i(90, 73)],
	["sinew_coil", Vector2i(71, 69)],
	["bone_cask", Vector2i(80, 71)],
	["bone_cask", Vector2i(62, 79)],
	["pulse_totem", Vector2i(70, 65)],
	["pulse_totem", Vector2i(81, 65)],
	["artery_column", Vector2i(59, 74)],
	["artery_column", Vector2i(91, 80)],
	["heart_strings", Vector2i(69, 74)],
	["heart_strings", Vector2i(85, 72)],
	["vein_lamp", Vector2i(79, 79)],
	# The Left Chamber
	["drum_rack", Vector2i(13, 50)],
	["drum_rack", Vector2i(21, 49)],
	["drum_rack", Vector2i(35, 55)],
	["drum_rack", Vector2i(13, 65)],
	["bone_cask", Vector2i(27, 62)],
	["artery_column", Vector2i(36, 63)],
	["artery_column", Vector2i(12, 57)],
	["heart_strings", Vector2i(27, 52)],
	["vein_lamp", Vector2i(20, 57)],
	["vein_lamp", Vector2i(33, 66)],
	# The Lens Gallery
	["pulse_totem", Vector2i(106, 84)],
	["pulse_totem", Vector2i(112, 84)],
	["pulse_totem", Vector2i(123, 84)],
	["pulse_totem", Vector2i(129, 84)],
	["artery_column", Vector2i(105, 97)],
	["artery_column", Vector2i(132, 87)],
	["sinew_coil", Vector2i(122, 91)],
	["heart_strings", Vector2i(115, 86)],
	["heart_strings", Vector2i(121, 96)],
	["vein_lamp", Vector2i(106, 89)],
	# The Guest Wing
	["drum_rack", Vector2i(110, 43)],
	["drum_rack", Vector2i(117, 44)],
	["drum_rack", Vector2i(134, 51)],
	["drum_rack", Vector2i(109, 52)],
	["pulse_totem", Vector2i(128, 42)],
	["sinew_coil", Vector2i(125, 59)],
	["artery_column", Vector2i(110, 59)],
	["artery_column", Vector2i(135, 58)],
	["heart_strings", Vector2i(119, 49)],
	["heart_strings", Vector2i(126, 51)],
	["vein_lamp", Vector2i(135, 43)],
	# The Heartstrings
	["artery_column", Vector2i(61, 37)],
	["artery_column", Vector2i(89, 37)],
	["sinew_coil", Vector2i(70, 47)],
	["drum_rack", Vector2i(89, 46)],
	["heart_strings", Vector2i(71, 41)],
	["vein_lamp", Vector2i(79, 46)],
	# The lairs
	["sinew_coil", Vector2i(15, 25)],
	["drum_rack", Vector2i(32, 25)],
	["artery_column", Vector2i(14, 29)],
	["vein_lamp", Vector2i(20, 24)],
	["vein_lamp", Vector2i(28, 24)],
	["bone_cask", Vector2i(113, 17)],
	["bone_cask", Vector2i(131, 17)],
	["bone_cask", Vector2i(113, 25)],
	["artery_column", Vector2i(132, 25)],
	["heart_strings", Vector2i(117, 16)],
	["heart_strings", Vector2i(127, 16)],
	["pulse_totem", Vector2i(143, 87)],
	["pulse_totem", Vector2i(158, 87)],
	["artery_column", Vector2i(142, 97)],
	["artery_column", Vector2i(159, 97)],
	["heart_strings", Vector2i(146, 88)],
	["heart_strings", Vector2i(154, 88)],
	["sinew_coil", Vector2i(75, 8)],
	["bone_cask", Vector2i(70, 9)],
	["pulse_totem", Vector2i(64, 9)],
	["pulse_totem", Vector2i(85, 9)],
	["artery_column", Vector2i(61, 14)],
	["artery_column", Vector2i(90, 20)],
	["heart_strings", Vector2i(79, 10)],
	["heart_strings", Vector2i(67, 13)],
	["heart_strings", Vector2i(83, 14)],
	["drum_rack", Vector2i(62, 22)],
	["heart_strings", Vector2i(71, 23)],
	["heart_strings", Vector2i(79, 23)],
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
	"The Bloodways": [["clots", 12], ["blood_motes", 5]],
	"The Left Chamber": [["clots", 7], ["blood_motes", 4]],
	"The Drum": [["clots", 9], ["blood_motes", 2]],
	"The Right Chamber": [["blood_motes", 7], ["clots", 7]],
	"The Heartstrings": [["clots", 6], ["blood_motes", 2]],
	"The Pulse Door": [["clots", 4], ["blood_motes", 2]],
	"The Right Atrium": [["blood_motes", 6]],
}
