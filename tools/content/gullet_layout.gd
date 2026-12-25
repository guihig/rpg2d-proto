extends RefCounted
## Where everything is in the Gullet, for tools/content/open_dungeon_builder.gd (all in
## map cells; format: hollow_layout.gd). The cave on Stormshoal that swallows ships is
## exactly what it looks like. The crews it did not finish live in Lastplank, under
## their own hulls, and keep the lanterns lit so it thinks they are still going down.
##
## The way through: the Teeth -> the Swallowed Fleet, then any way: the Long Moray in
## the north-west, the Maiden Prow in the north-east, the Ninth Mate in the
## south-east. Two dead bosses open the Narrowing down to the Stomach.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "gullet"
const TITLE: String = "The Gullet"
const FLAG: String = "reached_gullet"
const EXIT: String = "FromGullet"
const LEVELS: Vector2i = Vector2i(11, 12)
const SIZE: Vector2i = Vector2i(124, 110)
const SHOP: String = "res://data/shops/gullet_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/skerrows.tscn"
const DARKNESS: Color = Color(0.58, 0.42, 0.44)
const THEME: String = "gullet"
const TOWN: String = "Lastplank"
const LIQUID: String = "bile"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "hull_hut"
const BANNER: String = "gullet_banner"

const REGIONS: Array[Array] = [
	["The Teeth", Vector2i(62, 100), Vector2(12, 6), "sand"],
	["Lastplank", Vector2i(28, 84), Vector2(16, 9), "town"],
	["The Swallowed Fleet", Vector2i(62, 65), Vector2(20, 12), "sand"],
	["The Drowned Hold", Vector2i(99, 73), Vector2(14, 9), "flood"],
	["The Eel Runs", Vector2i(20, 50), Vector2(13, 10), "mud"],
	["The Polyp Beds", Vector2i(104, 43), Vector2(13, 10), "bone"],
	["The Narrowing", Vector2i(62, 37), Vector2(14, 6), "mud"],
]
const LAIRS: Array[Array] = [
	["EelPit", "The Eel Pit", Rect2i(8, 14, 23, 15), "long_moray", 11, Vector2i(19, 20)],
	["BrokenBow", "The Broken Bow", Rect2i(93, 9, 22, 14), "maiden_prow", 11, Vector2i(104, 14)],
	["MessDeck", "The Mess Deck", Rect2i(88, 92, 23, 14), "ninth_mate", 11, Vector2i(99, 100)],
	["Stomach", "The Stomach", Rect2i(49, 5, 27, 18), "old_hunger", 12, Vector2i(62, 13)],
]
const LIEUTENANTS: Array[String] = ["long_moray", "maiden_prow", "ninth_mate"]
const FINAL: String = "old_hunger"
const WAYS: Array[Array] = [
	[4, Vector2i(62, 100), Vector2i(60, 86), Vector2i(62, 74)],
	[4, Vector2i(62, 74), Vector2i(51, 66), Vector2i(54, 55), Vector2i(62, 48), Vector2i(62, 37)],
	[4, Vector2i(62, 74), Vector2i(74, 67), Vector2i(71, 55), Vector2i(62, 48)],
	[4, Vector2i(62, 37), Vector2i(62, 15)],
	[4, Vector2i(60, 86), Vector2i(44, 86), Vector2i(28, 84)],
	[4, Vector2i(28, 84), Vector2i(23, 67), Vector2i(20, 50)],
	[4, Vector2i(19, 48), Vector2i(19, 24)],
	[4, Vector2i(74, 67), Vector2i(86, 72), Vector2i(99, 73)],
	[4, Vector2i(99, 73), Vector2i(105, 58), Vector2i(104, 43)],
	[4, Vector2i(104, 41), Vector2i(104, 17)],
	[4, Vector2i(99, 75), Vector2i(99, 97)],
	[3, Vector2i(20, 50), Vector2i(36, 58), Vector2i(51, 66)],
	[3, Vector2i(104, 43), Vector2i(84, 40), Vector2i(62, 37)],
	[3, Vector2i(62, 100), Vector2i(78, 97), Vector2i(90, 99)],
]
const ROADS: Array[Array] = [
	[
		Vector2i(62, 100),
		Vector2i(60, 86),
		Vector2i(62, 74),
		Vector2i(51, 66),
		Vector2i(54, 55),
		Vector2i(62, 48),
		Vector2i(62, 26),
	],
	[Vector2i(60, 86), Vector2i(44, 86), Vector2i(28, 84)],
]
const POOLS: Array[Array] = [
	[Vector2i(62, 65), Vector2(5.4, 3.0)],
	[Vector2i(13, 54), Vector2(3.4, 2.0)],
	[Vector2i(27, 45), Vector2(3.0, 1.8)],
	[Vector2i(92, 68), Vector2(3.0, 1.8)],
	[Vector2i(107, 78), Vector2(3.2, 1.9)],
	[Vector2i(111, 47), Vector2(3.0, 1.8)],
	[Vector2i(96, 39), Vector2(2.6, 1.6)],
	[Vector2i(53, 39), Vector2(2.4, 1.4)],
	[Vector2i(71, 34), Vector2(2.4, 1.4)],
	[Vector2i(17, 88), Vector2(2.4, 1.4)],
	[Vector2i(53, 19), Vector2(2.4, 1.4)],
	[Vector2i(71, 19), Vector2(2.4, 1.4)],
]

const HAND: String = "bilge_hand"
const KEEPER: String = "powder_keeper"
const LEECH: String = "gorge_leech"
const WITCH: String = "brine_witch"
const CLUTCH: String = "polyp_clutch"
const ENEMIES: Dictionary[String, String] = {
	HAND: "res://src/entities/enemies/bilge_hand.tscn",
	KEEPER: "res://src/entities/enemies/powder_keeper.tscn",
	LEECH: "res://src/entities/enemies/gorge_leech.tscn",
	WITCH: "res://src/entities/enemies/brine_witch.tscn",
	CLUTCH: "res://src/entities/enemies/nest/polyp_clutch.tscn",
	"squall": "res://src/entities/enemies/squall.tscn",
	"long_moray": "res://src/entities/enemies/boss/long_moray.tscn",
	"maiden_prow": "res://src/entities/enemies/boss/maiden_prow.tscn",
	"ninth_mate": "res://src/entities/enemies/boss/ninth_mate.tscn",
	"old_hunger": "res://src/entities/enemies/boss/old_hunger.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(29, 52), &"rich_amber_vein"],
	[Vector2i(47, 60), &"rich_amber_vein"],
	[Vector2i(111, 70), &"rich_amber_vein"],
	[Vector2i(97, 48), &"rich_amber_vein"],
	[Vector2i(68, 41), &"rich_amber_vein"],
]
const CAMPS: Array[Array] = [
	# The Swallowed Fleet
	[Vector2i(52, 72), 11, [HAND, KEEPER], ""],
	[Vector2i(72, 61), 11, [HAND, HAND, KEEPER], ""],
	[Vector2i(48, 63), 11, [WITCH, HAND], ""],
	[Vector2i(61, 57), 11, [HAND, "squall"], ""],
	# The Eel Runs: break the polyps or the leeches keep coming
	[Vector2i(14, 48), 11, [CLUTCH, LEECH, LEECH], ""],
	[Vector2i(25, 50), 11, [LEECH, LEECH, WITCH], ""],
	[Vector2i(20, 56), 11, [CLUTCH, LEECH], ""],
	# The Drowned Hold
	[Vector2i(94, 74), 11, [KEEPER, KEEPER], ""],
	[Vector2i(105, 72), 11, [HAND, HAND, WITCH], ""],
	# The Polyp Beds
	[Vector2i(99, 43), 11, [CLUTCH, CLUTCH], ""],
	[Vector2i(109, 41), 11, [CLUTCH, LEECH, WITCH], ""],
	[Vector2i(103, 49), 11, [WITCH, "squall"], ""],
	# The Narrowing
	[Vector2i(55, 36), 12, [HAND, HAND, WITCH], ""],
	[Vector2i(68, 37), 12, [KEEPER, LEECH, LEECH], ""],
	# Patrols
	[Vector2i(78, 97), 11, [HAND, KEEPER], [Vector2i(76, 97), Vector2i(87, 98)]],
	[Vector2i(36, 58), 11, [LEECH, LEECH], [Vector2i(33, 56), Vector2i(43, 62)]],
	[Vector2i(84, 40), 11, [HAND, WITCH], [Vector2i(79, 39), Vector2i(90, 41)]],
	[Vector2i(23, 67), 11, [LEECH, HAND], [Vector2i(24, 71), Vector2i(21, 61)]],
]
const WAYSTONES: Array[Array] = [
	["gullet_teeth", "Teeth Waystone", Vector2i(57, 99), true],
	["gullet_lastplank", "Lastplank Waystone", Vector2i(34, 88), false],
	["gullet_narrowing", "Narrowing Waystone", Vector2i(66, 40), false],
]
const LANDMARKS: Array[Array] = [["lastplank", "Lastplank", Vector2i(28, 84)]]
const REST: Vector2i = Vector2i(24, 87)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(62, 102), "FromHub": Vector2i(62, 102)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(67, 99),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromGullet",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(71, 10),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromGullet",
		"Return",
		"Waystone: back outside",
		"Stomach",
		"The waystone is slippery, and the Hunger is holding the other end."
	],
]
const SEAL_TITLE: String = "The Narrowing"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(61, 27)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(58, 33), Vector2i(66, 33), Vector2i(59, 40)]

const NPCS: Array[Array] = [
	[
		"Bosun",
		"Bosun Harl",
		Vector2i(27, 81),
		"bosun",
		[
			"Eleven crews, one village. We vote on everything. Nobody voted for this.",
			"You feel that? Every four minutes. You get used to it. Then you worry when it's late.",
		]
	],
	["Trader", "Cook Ottilie", Vector2i(36, 83), "ship_cook", []],
	[
		"Lookout",
		"Pip the Lookout",
		Vector2i(19, 82),
		"lookout",
		[
			"The eel hits what it looks at. So be looked at from somewhere else.",
			"The lady on the bow sings, and your boots start walking. Stop the song.",
			"It has a lantern on its tongue. Don't follow the lantern. That's the whole trick.",
		]
	],
]
const STASH: Vector2i = Vector2i(38, 87)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(68, 102)

const PLACED: Array[Array] = [
	# Lastplank
	["hull_hut", Vector2i(18, 79)],
	["hull_hut", Vector2i(23, 78)],
	["hull_hut", Vector2i(33, 78)],
	["hull_hut", Vector2i(40, 82)],
	["hull_hut", Vector2i(21, 90)],
	["market_stall", Vector2i(36, 80)],
	["figure_post", Vector2i(30, 80)],
	["barrel_stack", Vector2i(28, 90)],
	["ship_lantern", Vector2i(24, 82)],
	["ship_lantern", Vector2i(32, 83)],
	["ship_lantern", Vector2i(15, 84)],
	["ship_lantern", Vector2i(31, 90)],
	["ship_lantern", Vector2i(41, 86)],
	# The Teeth
	["great_tooth", Vector2i(54, 100)],
	["great_tooth", Vector2i(70, 101)],
	["great_tooth", Vector2i(55, 104)],
	["great_tooth", Vector2i(68, 104)],
	["ship_lantern", Vector2i(58, 104)],
	["ship_lantern", Vector2i(65, 105)],
	# The Swallowed Fleet
	["wreck_ribs", Vector2i(56, 62)],
	["wreck_ribs", Vector2i(67, 73)],
	["wreck_ribs", Vector2i(77, 63)],
	["broken_mast", Vector2i(65, 60)],
	["broken_mast", Vector2i(48, 71)],
	["ship_cannon", Vector2i(56, 71)],
	["ship_cannon", Vector2i(76, 70)],
	["ship_lantern", Vector2i(57, 67)],
	["ship_lantern", Vector2i(69, 65)],
	["ship_lantern", Vector2i(48, 58)],
	["figure_post", Vector2i(67, 56)],
	# The Eel Runs
	["ship_lantern", Vector2i(24, 56)],
	["ship_lantern", Vector2i(16, 44)],
	["great_tooth", Vector2i(10, 47)],
	["great_tooth", Vector2i(30, 48)],
	# The Drowned Hold
	["barrel_stack", Vector2i(97, 67)],
	["barrel_stack", Vector2i(103, 67)],
	["ship_cannon", Vector2i(92, 78)],
	["ship_lantern", Vector2i(96, 71)],
	["ship_lantern", Vector2i(103, 77)],
	["wreck_ribs", Vector2i(88, 75)],
	# The Polyp Beds and the Narrowing
	["ship_lantern", Vector2i(101, 39)],
	["ship_lantern", Vector2i(108, 47)],
	["great_tooth", Vector2i(114, 42)],
	["great_tooth", Vector2i(94, 45)],
	["great_tooth", Vector2i(52, 37)],
	["great_tooth", Vector2i(74, 38)],
	["ship_lantern", Vector2i(57, 40)],
	["ship_lantern", Vector2i(70, 40)],
	# The lairs
	["ship_lantern", Vector2i(12, 18)],
	["ship_lantern", Vector2i(26, 18)],
	["great_tooth", Vector2i(11, 25)],
	["great_tooth", Vector2i(27, 25)],
	["broken_mast", Vector2i(97, 14)],
	["wreck_ribs", Vector2i(111, 14)],
	["ship_lantern", Vector2i(100, 12)],
	["ship_lantern", Vector2i(108, 12)],
	["ship_cannon", Vector2i(97, 20)],
	["ship_cannon", Vector2i(111, 20)],
	["barrel_stack", Vector2i(92, 97)],
	["barrel_stack", Vector2i(107, 97)],
	["ship_lantern", Vector2i(95, 95)],
	["ship_lantern", Vector2i(104, 95)],
	["ship_cannon", Vector2i(92, 102)],
	["wreck_ribs", Vector2i(107, 103)],
	["great_tooth", Vector2i(52, 11)],
	["great_tooth", Vector2i(73, 14)],
	["great_tooth", Vector2i(57, 9)],
	["great_tooth", Vector2i(67, 9)],
	["ship_lantern", Vector2i(54, 14)],
	["ship_lantern", Vector2i(70, 14)],
	["ship_lantern", Vector2i(57, 20)],
	["ship_lantern", Vector2i(67, 20)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(100, 9), Vector2i(108, 9), Vector2i(96, 92), Vector2i(103, 92)
]
const SCATTER: Dictionary[String, Array] = {
	"The Swallowed Fleet": [["powder_keg", 5], ["polyp_lamp", 6], ["wreck_ribs", 1], ["kelp", 6]],
	"The Eel Runs": [["polyp_lamp", 9], ["kelp", 8], ["great_tooth", 2]],
	"The Drowned Hold": [["powder_keg", 7], ["barrel_stack", 2], ["polyp_lamp", 4], ["kelp", 4]],
	"The Polyp Beds": [["polyp_lamp", 14], ["anemone", 8], ["great_tooth", 2]],
	"The Narrowing": [["polyp_lamp", 6], ["powder_keg", 2]],
	"The Teeth": [["powder_keg", 2], ["kelp", 3]],
	"Lastplank": [["powder_keg", 3], ["polyp_lamp", 3]],
}
