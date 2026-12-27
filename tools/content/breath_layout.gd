extends RefCounted
## Where everything is in the Breathing Hole, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). The lake at Tenhole rises and falls a
## hand's breadth, forty times an hour. Under the ice there is a cave with air in it, and
## everything the lake ever took: boats, boots, and the people of Airpocket, who fell in
## one winter or another and found it warmer than upstairs.
##
## The way through goes down: in by the ladder, north-west. The Skipper still commands the
## Sunk Fleet, north-east; the fish everybody lost hangs about in the Story Pool,
## south-west. Either one opens the way to whoever is breathing, at the bottom.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "breath"
const TITLE: String = "The Breathing Hole"
const FLAG: String = "reached_breath"
const EXIT: String = "FromBreath"
const LEVELS: Vector2i = Vector2i(20, 21)
const SIZE: Vector2i = Vector2i(126, 114)
const SHOP: String = "res://data/shops/breath_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/rimelands.tscn"
const DARKNESS: Color = Color(0.36, 0.46, 0.56)
const THEME: String = "breath"
const TOWN: String = "Airpocket"
const LIQUID: String = "lake"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "keel_hut"
const BANNER: String = "breath_banner"

const REGIONS: Array[Array] = [
	["The Ladder", Vector2i(24, 15), Vector2(11, 6), "ruin"],
	["Airpocket", Vector2i(60, 33), Vector2(18, 10), "town"],
	["The Sunk Fleet", Vector2i(102, 38), Vector2(14, 10), "ruin"],
	["The Hanging Nets", Vector2i(20, 57), Vector2(13, 10), "ruin"],
	["The Undertow", Vector2i(60, 69), Vector2(19, 9), "ruin"],
	["The Long Cold", Vector2i(102, 76), Vector2(14, 10), "ruin"],
]
const LAIRS: Array[Array] = [
	["Berth", "The Berth", Rect2i(91, 5, 23, 15), "skipper_below", 20, Vector2i(102, 10)],
	["StoryPool", "The Story Pool", Rect2i(9, 84, 23, 15), "got_away", 20, Vector2i(20, 90)],
	["Lung", "The Lung", Rect2i(45, 89, 31, 19), "slow_breather", 21, Vector2i(60, 97)],
]
const LIEUTENANTS: Array[String] = ["skipper_below", "got_away"]
const FINAL: String = "slow_breather"
const WAYS: Array[Array] = [
	[4, Vector2i(24, 15), Vector2i(42, 22), Vector2i(60, 33)],
	[4, Vector2i(60, 33), Vector2i(82, 37), Vector2i(102, 38)],
	[4, Vector2i(102, 38), Vector2i(102, 13)],
	[4, Vector2i(60, 33), Vector2i(38, 44), Vector2i(20, 57)],
	[4, Vector2i(20, 57), Vector2i(20, 92)],
	[4, Vector2i(60, 33), Vector2i(60, 52), Vector2i(60, 69)],
	[4, Vector2i(60, 69), Vector2i(60, 98)],
	[4, Vector2i(102, 38), Vector2i(104, 58), Vector2i(102, 76)],
	[4, Vector2i(102, 76), Vector2i(82, 73), Vector2i(60, 69)],
	[4, Vector2i(26, 91), Vector2i(36, 88), Vector2i(42, 76), Vector2i(60, 69)],
	[3, Vector2i(24, 15), Vector2i(12, 30), Vector2i(14, 44), Vector2i(20, 57)],
]
const ROADS: Array[Array] = [
	[
		Vector2i(24, 15),
		Vector2i(42, 22),
		Vector2i(60, 33),
		Vector2i(60, 52),
		Vector2i(60, 69),
		Vector2i(60, 87)
	],
	[Vector2i(60, 33), Vector2i(82, 37), Vector2i(102, 38), Vector2i(102, 21)],
	[Vector2i(60, 33), Vector2i(38, 44), Vector2i(20, 57), Vector2i(20, 83)],
]
const POOLS: Array[Array] = [
	# Somebody else's holes, seen from below
	[Vector2i(94, 43), Vector2(3.4, 2.0)],
	[Vector2i(110, 41), Vector2(3.0, 1.8)],
	[Vector2i(98, 31), Vector2(2.4, 1.4)],
	[Vector2i(48, 71), Vector2(3.6, 2.1)],
	[Vector2i(71, 65), Vector2(3.4, 2.0)],
	[Vector2i(74, 74), Vector2(2.6, 1.5)],
	[Vector2i(12, 53), Vector2(2.8, 1.7)],
	[Vector2i(27, 62), Vector2(3.0, 1.8)],
	[Vector2i(94, 72), Vector2(2.8, 1.6)],
	[Vector2i(111, 80), Vector2(3.2, 1.8)],
	[Vector2i(48, 38), Vector2(2.4, 1.3)],
	[Vector2i(13, 95), Vector2(2.6, 1.4)],
	[Vector2i(27, 96), Vector2(2.4, 1.3)],
	[Vector2i(50, 103), Vector2(3.0, 1.6)],
	[Vector2i(70, 103), Vector2(3.0, 1.6)],
]

const DIVER: String = "ice_diver"
const ANGLER: String = "line_angler"
const KEEPER: String = "breathkeeper"
const FRY: String = "icefry"
const NEST: String = "frozen_roe"
const HARPOON: String = "harpooner"
const ENEMIES: Dictionary[String, String] = {
	DIVER: "res://src/entities/enemies/ice_diver.tscn",
	ANGLER: "res://src/entities/enemies/line_angler.tscn",
	KEEPER: "res://src/entities/enemies/breathkeeper.tscn",
	FRY: "res://src/entities/enemies/icefry.tscn",
	NEST: "res://src/entities/enemies/nest/frozen_roe.tscn",
	HARPOON: "res://src/entities/enemies/harpooner.tscn",
	"skipper_below": "res://src/entities/enemies/boss/skipper_below.tscn",
	"got_away": "res://src/entities/enemies/boss/got_away.tscn",
	"slow_breather": "res://src/entities/enemies/boss/slow_breather.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(8, 60), &"rich_wolfram_vein"],
	[Vector2i(32, 54), &"rich_wolfram_vein"],
	[Vector2i(115, 42), &"rich_kingsilver_vein"],
	[Vector2i(93, 69), &"rich_wolfram_vein"],
	[Vector2i(92, 80), &"rich_kingsilver_vein"],
]
## The pike has relatives: see fishing_spots.gd.
const FISHING: Array[Array] = [
	[&"fish_pike", "water", 2, Rect2i(40, 60, 40, 20)],
	[&"fish_pike", "water", 1, Rect2i(88, 28, 28, 20)],
	[&"fish_burbot", "water", 1, Rect2i(88, 66, 28, 20)],
]
const CAMPS: Array[Array] = [
	# The Sunk Fleet: they were told to wait for orders
	[Vector2i(94, 36), 20, [DIVER, DIVER], ""],
	[Vector2i(110, 35), 20, [DIVER, KEEPER], ""],
	[Vector2i(103, 45), 20, [HARPOON, DIVER, FRY], ""],
	# The Hanging Nets: every line ever dropped in the lake ends here
	[Vector2i(12, 60), 20, [ANGLER, ANGLER], ""],
	[Vector2i(28, 55), 20, [NEST, FRY, FRY], ""],
	[Vector2i(19, 51), 20, [ANGLER, KEEPER], ""],
	# The Undertow
	[Vector2i(50, 65), 20, [NEST, KEEPER], ""],
	[Vector2i(69, 70), 20, [DIVER, ANGLER], ""],
	[Vector2i(55, 74), 20, [FRY, FRY, ANGLER], ""],
	# The Long Cold
	[Vector2i(95, 78), 20, [KEEPER, DIVER], ""],
	[Vector2i(110, 73), 20, [NEST, FRY, FRY], ""],
	[Vector2i(102, 83), 20, [ANGLER, DIVER], ""],
	# Patrols
	[Vector2i(20, 73), 20, [ANGLER, FRY], [Vector2i(20, 70), Vector2i(20, 79)]],
	[Vector2i(102, 25), 20, [DIVER, KEEPER], [Vector2i(102, 28), Vector2i(102, 22)]],
	[Vector2i(82, 74), 20, [FRY, FRY], [Vector2i(79, 73), Vector2i(87, 74)]],
	[Vector2i(12, 34), 20, [FRY, ANGLER], [Vector2i(12, 30), Vector2i(13, 40)]],
]
const WAYSTONES: Array[Array] = [
	["breath_ladder", "Ladder Waystone", Vector2i(29, 12), true],
	["breath_airpocket", "Airpocket Waystone", Vector2i(53, 37), false],
	["breath_undertow", "Undertow Waystone", Vector2i(66, 63), false],
]
const LANDMARKS: Array[Array] = [["airpocket", "Airpocket", Vector2i(60, 33)]]
const REST: Vector2i = Vector2i(66, 36)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(24, 17), "FromHub": Vector2i(24, 17)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(19, 12),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBreath",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(71, 95),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBreath",
		"Return",
		"Waystone: back outside",
		"Lung",
		"The waystone rises and sinks, very slowly. It won't hold still for you yet."
	],
]
const SEAL_TITLE: String = "The ice plug"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(59, 83)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(57, 76), Vector2i(64, 76)]

const NPCS: Array[Array] = [
	[
		"Diver",
		"Diver Gerda Undertow",
		Vector2i(63, 30),
		"diver_gerda",
		[
			"Airpocket. Nobody drowned here, whatever they carved upstairs. We just didn't go back up.",
			"In, and the water drops. Out, and it's in your boots. You stop noticing after a year.",
		]
	],
	["Trader", "Cork", Vector2i(52, 30), "cork", []],
	[
		"Child",
		"Lill",
		Vector2i(70, 33),
		"lill",
		[
			"I was born down here! I've seen the sky, though. It's round and it's got a face in it.",
			"The Skipper throws his anchor before he says so. Watch his arm, not his mouth.",
			"It isn't angry. It's just waking up. You'd shout too, with all that in your back.",
		]
	],
]
const STASH: Vector2i = Vector2i(48, 32)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(29, 18)

const PLACED: Array[Array] = [
	# Airpocket: turn a boat over and it's a house
	["keel_hut", Vector2i(48, 27)],
	["keel_hut", Vector2i(56, 26)],
	["keel_hut", Vector2i(66, 26)],
	["keel_hut", Vector2i(73, 29)],
	["keel_hut", Vector2i(49, 40)],
	["keel_hut", Vector2i(71, 39)],
	["market_stall", Vector2i(52, 27)],
	["ship_bell", Vector2i(61, 38)],
	["net_rack", Vector2i(56, 40)],
	["air_lamp", Vector2i(59, 30)],
	["air_lamp", Vector2i(69, 29)],
	["air_lamp", Vector2i(45, 33)],
	["air_lamp", Vector2i(54, 41)],
	["air_lamp", Vector2i(75, 34)],
	# The Ladder
	["anchor_stone", Vector2i(18, 14)],
	["ice_column", Vector2i(33, 15)],
	["air_lamp", Vector2i(21, 18)],
	["air_lamp", Vector2i(27, 12)],
	["catch_crate", Vector2i(18, 19)],
	# The Sunk Fleet: they went down in good order
	["hung_boat", Vector2i(95, 35)],
	["hung_boat", Vector2i(106, 33)],
	["hung_boat", Vector2i(107, 46)],
	["anchor_stone", Vector2i(98, 39)],
	["anchor_stone", Vector2i(114, 37)],
	["ship_bell", Vector2i(105, 41)],
	["catch_crate", Vector2i(92, 40)],
	["catch_crate", Vector2i(98, 47)],
	["air_lamp", Vector2i(101, 34)],
	["air_lamp", Vector2i(104, 34)],
	["air_lamp", Vector2i(90, 35)],
	# The Hanging Nets
	["net_rack", Vector2i(14, 49)],
	["net_rack", Vector2i(25, 51)],
	["net_rack", Vector2i(12, 63)],
	["net_rack", Vector2i(23, 64)],
	["hung_boat", Vector2i(31, 60)],
	["ice_column", Vector2i(10, 57)],
	["catch_crate", Vector2i(16, 65)],
	["air_lamp", Vector2i(17, 55)],
	["air_lamp", Vector2i(24, 58)],
	["air_lamp", Vector2i(30, 51)],
	# The Undertow
	["ice_column", Vector2i(47, 66)],
	["ice_column", Vector2i(76, 69)],
	["ice_column", Vector2i(64, 76)],
	["anchor_stone", Vector2i(55, 64)],
	["hung_boat", Vector2i(70, 75)],
	["catch_crate", Vector2i(51, 76)],
	["air_lamp", Vector2i(57, 67)],
	["air_lamp", Vector2i(65, 72)],
	["air_lamp", Vector2i(45, 74)],
	# The Long Cold
	["ice_column", Vector2i(92, 75)],
	["ice_column", Vector2i(106, 71)],
	["ice_column", Vector2i(113, 77)],
	["ice_column", Vector2i(98, 85)],
	["anchor_stone", Vector2i(98, 69)],
	["ship_bell", Vector2i(105, 82)],
	["air_lamp", Vector2i(99, 74)],
	["air_lamp", Vector2i(105, 77)],
	["air_lamp", Vector2i(95, 83)],
	# The lairs
	["hung_boat", Vector2i(94, 10)],
	["hung_boat", Vector2i(110, 10)],
	["anchor_stone", Vector2i(94, 17)],
	["ship_bell", Vector2i(110, 17)],
	["air_lamp", Vector2i(98, 8)],
	["air_lamp", Vector2i(106, 8)],
	["net_rack", Vector2i(13, 88)],
	["net_rack", Vector2i(27, 88)],
	["catch_crate", Vector2i(28, 92)],
	["ice_column", Vector2i(12, 92)],
	["air_lamp", Vector2i(16, 87)],
	["air_lamp", Vector2i(24, 87)],
	["ice_column", Vector2i(48, 94)],
	["ice_column", Vector2i(72, 94)],
	["hung_boat", Vector2i(48, 100)],
	["anchor_stone", Vector2i(73, 100)],
	["catch_crate", Vector2i(56, 105)],
	["net_rack", Vector2i(64, 105)],
	["air_lamp", Vector2i(53, 92)],
	["air_lamp", Vector2i(67, 92)],
	["air_lamp", Vector2i(46, 104)],
	["air_lamp", Vector2i(74, 104)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(97, 5),
	Vector2i(107, 5),
	Vector2i(14, 84),
	Vector2i(26, 84),
	Vector2i(52, 89),
	Vector2i(56, 89),
	Vector2i(64, 89),
	Vector2i(68, 89),
]
const SCATTER: Dictionary[String, Array] = {
	"The Sunk Fleet": [["lost_boots", 6], ["bubbles", 8]],
	"The Hanging Nets": [["lost_boots", 8], ["bubbles", 5]],
	"The Undertow": [["bubbles", 10], ["lost_boots", 5]],
	"The Long Cold": [["bubbles", 7], ["lost_boots", 3]],
	"The Ladder": [["bubbles", 3], ["lost_boots", 2]],
	"Airpocket": [["bubbles", 4], ["candles", 4]],
}
