extends RefCounted
## Where everything is in the Long Winter, the Rimelands' raid, for
## tools/content/open_dungeon_builder.gd (all in map cells; format: hollow_layout.gd).
## Forty years ago Winter knocked at the last house in the north and was asked in. It got
## the good chair and it has not got up since, and the house has been growing around it.
## The family lives in the kitchen, where there is one stove, and is too polite to say so.
##
## The way through: the Doormat, in the south, then around in any order. Heel, the hound,
## lies in the Boot Room behind the pantry, north-west; the host is still serving in the
## Dining Room, north-east; the clock stopped past the Winter Garden, south-east. Two of
## them open the parlor door. The raid's run lasts one in-game day.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "winter"
const TITLE: String = "The Long Winter"
const FLAG: String = "reached_winter"
const EXIT: String = "FromWinter"
const LEVELS: Vector2i = Vector2i(25, 26)
const SIZE: Vector2i = Vector2i(168, 120)
const SHOP: String = "res://data/shops/winter_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/rimelands.tscn"
const DARKNESS: Color = Color(0.5, 0.52, 0.66)
const THEME: String = "winter"
const TOWN: String = "The Warm Kitchen"
const LIQUID: String = "lake"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "blanket_hut"
const BANNER: String = "winter_banner"

const REGIONS: Array[Array] = [
	["The Doormat", Vector2i(75, 107), Vector2(12, 6), "rug", "room"],
	["The Warm Kitchen", Vector2i(37, 92), Vector2(17, 9), "plain", "room"],
	["The Snowed-In Parlor", Vector2i(75, 72), Vector2(18, 9), "rug", "room"],
	["The Cold Pantry", Vector2i(24, 57), Vector2(13, 10), "plain", "room"],
	["The Winter Garden", Vector2i(118, 92), Vector2(15, 10), "plain", "room"],
	["The Guest Wing", Vector2i(122, 50), Vector2(14, 10), "rug", "room"],
	["The Landing", Vector2i(75, 41), Vector2(16, 6), "rug", "room"],
]
const LAIRS: Array[Array] = [
	["BootRoom", "The Boot Room", Rect2i(12, 20, 24, 15), "white_hound", 25, Vector2i(24, 25)],
	["DiningRoom", "The Dining Room", Rect2i(110, 12, 25, 16), "kind_host", 25, Vector2i(122, 18)],
	[
		"StoppedHall",
		"The Stopped Hall",
		Rect2i(139, 84, 23, 16),
		"quarter_to_spring",
		25,
		Vector2i(150, 90)
	],
	[
		"GoodRoom",
		"The Room With the Chair",
		Rect2i(58, 5, 35, 20),
		"winter_guest",
		26,
		Vector2i(75, 13)
	],
]
const LIEUTENANTS: Array[String] = ["white_hound", "kind_host", "quarter_to_spring"]
const FINAL: String = "winter_guest"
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
	# Tubs of the family's washing, and what used to be the lily pond
	[Vector2i(112, 88), Vector2(3.6, 2.0)],
	[Vector2i(125, 88), Vector2(3.2, 1.8)],
	[Vector2i(112, 97), Vector2(3.0, 1.6)],
	[Vector2i(126, 97), Vector2(3.0, 1.6)],
	[Vector2i(17, 53), Vector2(2.4, 1.4)],
]

const PORTER: String = "porter"
const DRAUGHT: String = "draught"
const PAINTER: String = "frostpainter"
const MITTEN: String = "mitten"
const NEST: String = "lost_property"
const GUARD: String = "winterguard"
const ENEMIES: Dictionary[String, String] = {
	PORTER: "res://src/entities/enemies/porter.tscn",
	DRAUGHT: "res://src/entities/enemies/draught.tscn",
	PAINTER: "res://src/entities/enemies/frostpainter.tscn",
	MITTEN: "res://src/entities/enemies/mitten.tscn",
	NEST: "res://src/entities/enemies/nest/lost_property.tscn",
	GUARD: "res://src/entities/enemies/winterguard.tscn",
	"white_hound": "res://src/entities/enemies/boss/white_hound.tscn",
	"kind_host": "res://src/entities/enemies/boss/kind_host.tscn",
	"quarter_to_spring": "res://src/entities/enemies/boss/quarter_to_spring.tscn",
	"winter_guest": "res://src/entities/enemies/boss/winter_guest.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(11, 62), &"rich_kingsilver_vein"],
	[Vector2i(37, 50), &"rich_wolfram_vein"],
	[Vector2i(133, 97), &"rich_kingsilver_vein"],
	[Vector2i(136, 45), &"rich_kingsilver_vein"],
	[Vector2i(58, 78), &"rich_wolfram_vein"],
]
const CAMPS: Array[Array] = [
	# The Snowed-In Parlor
	[Vector2i(64, 75), 25, [PORTER, PAINTER], ""],
	[Vector2i(86, 68), 25, [DRAUGHT, DRAUGHT], ""],
	[Vector2i(66, 64), 25, [NEST, MITTEN, MITTEN], ""],
	[Vector2i(86, 80), 25, [PAINTER, MITTEN, PORTER], ""],
	# The Cold Pantry
	[Vector2i(17, 60), 25, [NEST, MITTEN, MITTEN], ""],
	[Vector2i(32, 50), 25, [PORTER, DRAUGHT], ""],
	[Vector2i(16, 49), 25, [PAINTER, PAINTER], ""],
	# The Winter Garden: everything in it is in flower, on the glass
	[Vector2i(108, 92), 25, [PAINTER, DRAUGHT], ""],
	[Vector2i(128, 92), 25, [NEST, PORTER], ""],
	[Vector2i(119, 99), 25, [PAINTER, MITTEN, MITTEN], ""],
	# The Guest Wing: nobody else has stayed here for some time
	[Vector2i(113, 47), 25, [GUARD, PORTER], ""],
	[Vector2i(131, 47), 25, [DRAUGHT, PAINTER], ""],
	[Vector2i(115, 56), 25, [NEST, MITTEN, MITTEN], ""],
	[Vector2i(130, 57), 25, [PORTER, DRAUGHT], ""],
	# The Landing
	[Vector2i(66, 42), 25, [GUARD, PAINTER], ""],
	[Vector2i(85, 41), 25, [PORTER, DRAUGHT], ""],
	# Patrols
	[Vector2i(24, 41), 25, [PORTER, MITTEN], [Vector2i(24, 44), Vector2i(24, 38)]],
	[Vector2i(100, 33), 25, [DRAUGHT, MITTEN], [Vector2i(100, 38), Vector2i(100, 28)]],
	[Vector2i(100, 70), 25, [PORTER, PAINTER], [Vector2i(96, 70), Vector2i(108, 70)]],
	[Vector2i(46, 65), 25, [DRAUGHT, MITTEN], [Vector2i(42, 65), Vector2i(52, 65)]],
	[Vector2i(122, 35), 25, [GUARD, PAINTER], [Vector2i(122, 38), Vector2i(122, 32)]],
]
const WAYSTONES: Array[Array] = [
	["winter_doormat", "Doormat Waystone", Vector2i(82, 104), true],
	["winter_kitchen", "Kitchen Waystone", Vector2i(31, 96), false],
	["winter_parlor", "Parlor Waystone", Vector2i(69, 79), false],
	["winter_landing", "Landing Waystone", Vector2i(82, 45), false],
]
const LANDMARKS: Array[Array] = [["warm_kitchen", "The Warm Kitchen", Vector2i(37, 92)]]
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
		"FromWinter",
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
		"FromWinter",
		"Return",
		"Waystone: back outside",
		"GoodRoom",
		"The waystone is snowed under. Somebody would have to ask him to leave first."
	],
]
const SEAL_TITLE: String = "The parlor door"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 30)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(70, 45), Vector2i(79, 37), Vector2i(70, 37)]

const NPCS: Array[Array] = [
	[
		"Daughter",
		"Agnes, the daughter of the house",
		Vector2i(40, 88),
		"daughter_agnes",
		[
			"Come in, sit by the stove, keep your voice down. He's through there. He hears drafts.",
			"I was six when he came. Mother gave him the good chair. I'm forty-six and I'd like it back.",
		]
	],
	["Trader", "Uncle Stig", Vector2i(28, 88), "uncle_stig", []],
	[
		"Grandmother",
		"Gran Solveig",
		Vector2i(47, 91),
		"gran_solveig",
		[
			"He was very charming about it. One night, he said. I made up the bed.",
			"The clock stopped at a quarter to. Get behind it when it winds up for the hour, dear.",
			"Stop him when he breathes in. When he breathes in, everybody else stops breathing out.",
		]
	],
]
const STASH: Vector2i = Vector2i(22, 92)
const DAILY: bool = true
const RUN_STONE: Vector2i = Vector2i(82, 110)

const PLACED: Array[Array] = [
	# The Warm Kitchen: one stove, eleven people, forty years
	["blanket_hut", Vector2i(22, 85)],
	["blanket_hut", Vector2i(33, 85)],
	["blanket_hut", Vector2i(43, 85)],
	["blanket_hut", Vector2i(50, 87)],
	["blanket_hut", Vector2i(22, 99)],
	["blanket_hut", Vector2i(50, 99)],
	["market_stall", Vector2i(28, 85)],
	["tea_table", Vector2i(37, 97)],
	["stove_lamp", Vector2i(25, 87)],
	["stove_lamp", Vector2i(37, 86)],
	["stove_lamp", Vector2i(47, 86)],
	["stove_lamp", Vector2i(27, 99)],
	["stove_lamp", Vector2i(42, 99)],
	["stove_lamp", Vector2i(53, 94)],
	# The Doormat
	["winter_trunks", Vector2i(66, 109)],
	["winter_trunks", Vector2i(84, 107)],
	["frost_pillar", Vector2i(66, 105)],
	["stove_lamp", Vector2i(71, 103)],
	["stove_lamp", Vector2i(79, 103)],
	["stove_lamp", Vector2i(70, 112)],
	["stove_lamp", Vector2i(80, 112)],
	# The Snowed-In Parlor
	["snowed_chair", Vector2i(60, 68)],
	["snowed_chair", Vector2i(90, 73)],
	["snowed_chair", Vector2i(71, 69)],
	["tea_table", Vector2i(80, 71)],
	["tea_table", Vector2i(62, 79)],
	["frost_window", Vector2i(70, 65)],
	["frost_window", Vector2i(81, 65)],
	["frost_pillar", Vector2i(59, 74)],
	["frost_pillar", Vector2i(91, 80)],
	["cold_chandelier", Vector2i(69, 74)],
	["cold_chandelier", Vector2i(85, 72)],
	["stove_lamp", Vector2i(79, 79)],
	# The Cold Pantry
	["winter_trunks", Vector2i(13, 50)],
	["winter_trunks", Vector2i(21, 49)],
	["winter_trunks", Vector2i(35, 55)],
	["winter_trunks", Vector2i(13, 65)],
	["tea_table", Vector2i(27, 62)],
	["frost_pillar", Vector2i(36, 63)],
	["frost_pillar", Vector2i(12, 57)],
	["cold_chandelier", Vector2i(27, 52)],
	["stove_lamp", Vector2i(20, 57)],
	["stove_lamp", Vector2i(33, 66)],
	# The Winter Garden
	["frost_window", Vector2i(106, 84)],
	["frost_window", Vector2i(112, 84)],
	["frost_window", Vector2i(123, 84)],
	["frost_window", Vector2i(129, 84)],
	["frost_pillar", Vector2i(105, 97)],
	["frost_pillar", Vector2i(132, 87)],
	["snowed_chair", Vector2i(122, 91)],
	["cold_chandelier", Vector2i(115, 86)],
	["cold_chandelier", Vector2i(121, 96)],
	["stove_lamp", Vector2i(106, 89)],
	# The Guest Wing
	["winter_trunks", Vector2i(110, 43)],
	["winter_trunks", Vector2i(117, 44)],
	["winter_trunks", Vector2i(134, 51)],
	["winter_trunks", Vector2i(109, 52)],
	["frost_window", Vector2i(128, 42)],
	["snowed_chair", Vector2i(125, 59)],
	["frost_pillar", Vector2i(110, 59)],
	["frost_pillar", Vector2i(135, 58)],
	["cold_chandelier", Vector2i(119, 49)],
	["cold_chandelier", Vector2i(126, 51)],
	["stove_lamp", Vector2i(135, 43)],
	# The Landing
	["frost_pillar", Vector2i(61, 37)],
	["frost_pillar", Vector2i(89, 37)],
	["snowed_chair", Vector2i(70, 47)],
	["winter_trunks", Vector2i(89, 46)],
	["cold_chandelier", Vector2i(71, 41)],
	["stove_lamp", Vector2i(79, 46)],
	# The lairs
	["snowed_chair", Vector2i(15, 25)],
	["winter_trunks", Vector2i(32, 25)],
	["frost_pillar", Vector2i(14, 29)],
	["stove_lamp", Vector2i(20, 24)],
	["stove_lamp", Vector2i(28, 24)],
	["tea_table", Vector2i(113, 17)],
	["tea_table", Vector2i(131, 17)],
	["tea_table", Vector2i(113, 25)],
	["frost_pillar", Vector2i(132, 25)],
	["cold_chandelier", Vector2i(117, 16)],
	["cold_chandelier", Vector2i(127, 16)],
	["frost_window", Vector2i(143, 87)],
	["frost_window", Vector2i(158, 87)],
	["frost_pillar", Vector2i(142, 97)],
	["frost_pillar", Vector2i(159, 97)],
	["cold_chandelier", Vector2i(146, 88)],
	["cold_chandelier", Vector2i(154, 88)],
	["snowed_chair", Vector2i(75, 8)],
	["tea_table", Vector2i(70, 9)],
	["frost_window", Vector2i(64, 9)],
	["frost_window", Vector2i(85, 9)],
	["frost_pillar", Vector2i(61, 14)],
	["frost_pillar", Vector2i(90, 20)],
	["cold_chandelier", Vector2i(79, 10)],
	["cold_chandelier", Vector2i(67, 13)],
	["cold_chandelier", Vector2i(83, 14)],
	["winter_trunks", Vector2i(62, 22)],
	["cold_chandelier", Vector2i(71, 23)],
	["cold_chandelier", Vector2i(79, 23)],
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
	"The Snowed-In Parlor": [["snowdust", 12], ["single_glove", 5]],
	"The Cold Pantry": [["snowdust", 7], ["single_glove", 4]],
	"The Winter Garden": [["snowdust", 9], ["single_glove", 2]],
	"The Guest Wing": [["single_glove", 7], ["snowdust", 7]],
	"The Landing": [["snowdust", 6], ["single_glove", 2]],
	"The Doormat": [["snowdust", 4], ["single_glove", 2]],
	"The Warm Kitchen": [["candles", 6]],
}
