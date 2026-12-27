extends RefCounted
## Where everything is in the Unsinkable, for tools/content/open_dungeon_builder.gd (all in
## map cells; format: hollow_layout.gd). She could not sink, they said, so nobody aboard
## has admitted that she did: the fires are lit, the band plays, and third class is still
## waiting below to be called.
##
## The way through runs the length of the ship, from the hold at the stern, in the west.
## Old Clinker keeps the Boiler Room, north-west; Madame Encore the Ballroom, off the
## Promenade, north-east. Either one opens the bridge, at the bow, in the east.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "liner"
const TITLE: String = "The Unsinkable"
const FLAG: String = "reached_liner"
const EXIT: String = "FromLiner"
const LEVELS: Vector2i = Vector2i(25, 26)
const SIZE: Vector2i = Vector2i(186, 92)
const SHOP: String = "res://data/shops/liner_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/undertide.tscn"
const DARKNESS: Color = Color(0.44, 0.44, 0.54)
const THEME: String = "liner"
const TOWN: String = "Steerage"
const LIQUID: String = "lake"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "bunk_hut"
const BANNER: String = "liner_banner"

const REGIONS: Array[Array] = [
	["The Hold Door", Vector2i(16, 74), Vector2(11, 7), "plain", "room"],
	["Steerage", Vector2i(52, 72), Vector2(17, 9), "plain", "room"],
	["The Grand Stair", Vector2i(88, 46), Vector2(17, 11), "rug", "room"],
	["The Baggage Hold", Vector2i(27, 42), Vector2(14, 10), "plain", "room"],
	["The Promenade", Vector2i(92, 16), Vector2(25, 7), "plain", "room"],
	["The Dining Saloon", Vector2i(126, 68), Vector2(17, 10), "rug", "room"],
	["The Officers' Deck", Vector2i(166, 73), Vector2(13, 7), "plain", "room"],
]
const LAIRS: Array[Array] = [
	["BoilerRoom", "The Boiler Room", Rect2i(14, 8, 25, 16), "old_clinker", 25, Vector2i(26, 14)],
	["Ballroom", "The Ballroom", Rect2i(134, 8, 26, 16), "madame_encore", 25, Vector2i(147, 14)],
	["Bridge", "The Bridge", Rect2i(150, 28, 33, 20), "captain_who_stayed", 26, Vector2i(166, 36)],
]
const LIEUTENANTS: Array[String] = ["old_clinker", "madame_encore"]
const FINAL: String = "captain_who_stayed"
const WAYS: Array[Array] = [
	[4, Vector2i(16, 74), Vector2i(52, 72)],
	[4, Vector2i(52, 72), Vector2i(126, 70)],
	[4, Vector2i(88, 46), Vector2i(88, 71)],
	[4, Vector2i(27, 42), Vector2i(88, 42)],
	[4, Vector2i(26, 16), Vector2i(26, 42)],
	[3, Vector2i(16, 74), Vector2i(16, 44)],
	[4, Vector2i(88, 46), Vector2i(88, 16)],
	[4, Vector2i(92, 16), Vector2i(147, 16)],
	[4, Vector2i(126, 68), Vector2i(166, 72)],
	[4, Vector2i(166, 73), Vector2i(166, 38)],
	[3, Vector2i(112, 18), Vector2i(112, 64)],
	[3, Vector2i(52, 42), Vector2i(52, 70)],
]
const ROADS: Array[Array] = [
	[Vector2i(16, 74), Vector2i(52, 72), Vector2i(126, 71), Vector2i(166, 73), Vector2i(166, 50)],
	[Vector2i(88, 71), Vector2i(88, 18), Vector2i(133, 16)],
	[Vector2i(88, 43), Vector2i(27, 43), Vector2i(26, 25)],
]
const POOLS: Array[Array] = [
	# The sea, where it got in and was told it hadn't. Never on a carpet.
	[Vector2i(20, 37), Vector2(3.0, 1.7)],
	[Vector2i(35, 48), Vector2(2.8, 1.6)],
	[Vector2i(76, 12), Vector2(2.6, 1.4)],
	[Vector2i(157, 76), Vector2(2.4, 1.4)],
	[Vector2i(108, 12), Vector2(2.6, 1.4)],
	[Vector2i(174, 77), Vector2(2.4, 1.3)],
]

const STOKER: String = "drowned_stoker"
const STEWARD: String = "night_steward"
const BAND: String = "bandsman"
const RAT: String = "ships_rat"
const NEST: String = "rat_trunk"
const WOOD: String = "figurehead"
const ENEMIES: Dictionary[String, String] = {
	STOKER: "res://src/entities/enemies/drowned_stoker.tscn",
	STEWARD: "res://src/entities/enemies/night_steward.tscn",
	BAND: "res://src/entities/enemies/bandsman.tscn",
	RAT: "res://src/entities/enemies/ships_rat.tscn",
	NEST: "res://src/entities/enemies/nest/rat_trunk.tscn",
	WOOD: "res://src/entities/enemies/figurehead.tscn",
	"old_clinker": "res://src/entities/enemies/boss/old_clinker.tscn",
	"madame_encore": "res://src/entities/enemies/boss/madame_encore.tscn",
	"captain_who_stayed": "res://src/entities/enemies/boss/captain_who_stayed.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(14, 36), &"rich_tideiron_vein"],
	[Vector2i(40, 45), &"rich_tideiron_vein"],
	[Vector2i(72, 38), &"rich_nadir_vein"],
	[Vector2i(142, 62), &"rich_nadir_vein"],
	[Vector2i(116, 11), &"rich_tideiron_vein"],
]
## Some of the sea got in: see fishing_spots.gd.
const FISHING: Array[Array] = [
	[&"fish_grouper", "water", 2, Rect2i(12, 30, 32, 24)],
	[&"fish_grouper", "water", 1, Rect2i(68, 6, 48, 20)],
]
const CAMPS: Array[Array] = [
	# The Baggage Hold: nobody has claimed any of it
	[Vector2i(21, 43), 25, [STOKER, STOKER], ""],
	[Vector2i(35, 37), 25, [NEST, RAT, RAT], ""],
	[Vector2i(36, 45), 25, [STOKER, RAT], ""],
	# The Grand Stair
	[Vector2i(78, 42), 25, [NEST, RAT, STEWARD], ""],
	[Vector2i(98, 48), 25, [BAND, STEWARD], ""],
	[Vector2i(94, 38), 25, [STOKER, STEWARD], ""],
	# The Promenade: the band is playing, so everything must be all right
	[Vector2i(76, 17), 25, [BAND, BAND], ""],
	[Vector2i(104, 13), 25, [STEWARD, STEWARD], ""],
	[Vector2i(108, 20), 25, [NEST, RAT, RAT], ""],
	# The Dining Saloon
	[Vector2i(116, 71), 25, [STEWARD, BAND], ""],
	[Vector2i(134, 64), 25, [NEST, RAT, RAT], ""],
	[Vector2i(128, 75), 25, [STEWARD, STOKER], ""],
	# The Officers' Deck: wood, mostly
	[Vector2i(158, 71), 25, [WOOD, BAND], ""],
	[Vector2i(173, 75), 25, [WOOD, STEWARD], ""],
	# Patrols
	[Vector2i(26, 30), 25, [STOKER, RAT], [Vector2i(26, 28), Vector2i(26, 34)]],
	[Vector2i(62, 42), 25, [STOKER, STEWARD], [Vector2i(56, 42), Vector2i(68, 42)]],
	[Vector2i(88, 29), 25, [RAT, RAT], [Vector2i(88, 32), Vector2i(88, 25)]],
	[Vector2i(124, 16), 25, [BAND, STEWARD], [Vector2i(120, 16), Vector2i(130, 16)]],
	[Vector2i(148, 71), 25, [STEWARD, WOOD], [Vector2i(145, 71), Vector2i(152, 72)]],
	[Vector2i(112, 42), 25, [RAT, RAT, STEWARD], [Vector2i(112, 36), Vector2i(112, 50)]],
]
const WAYSTONES: Array[Array] = [
	["liner_hold", "Hold Door Waystone", Vector2i(21, 70), true],
	["liner_steerage", "Steerage Waystone", Vector2i(45, 77), false],
	["liner_stair", "Grand Stair Waystone", Vector2i(95, 53), false],
	["liner_deck", "Officers' Deck Waystone", Vector2i(174, 70), false],
]
const LANDMARKS: Array[Array] = [["steerage", "Steerage", Vector2i(52, 72)]]
const REST: Vector2i = Vector2i(59, 76)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(14, 76), "FromHub": Vector2i(14, 76)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(11, 71),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromLiner",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(178, 33),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromLiner",
		"Return",
		"Waystone: back outside",
		"Bridge",
		"The waystone lists a little to one side. It is waiting for orders."
	],
]
const SEAL_TITLE: String = "The bridge door"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(165, 54)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(161, 68), Vector2i(170, 68)]

const NPCS: Array[Array] = [
	[
		"Third",
		"Bridey Moss, third class",
		Vector2i(55, 68),
		"bridey_moss",
		[
			"Keep to the left of the corridor, love. No, your other left. We're on a bit of a slant.",
			"My mother said, never get on a ship they've had to give a nickname to. And here I am.",
		]
	],
	["Trader", "Dermot", Vector2i(43, 68), "dermot_bar", []],
	[
		"Gran",
		"Gran Moss",
		Vector2i(63, 70),
		"gran_moss",
		[
			"They're no trouble, the rats, if they're warm. I've done forty of the little jackets.",
			"When Madame draws herself up, dear, the long note's coming. Interrupt her. It's a kindness.",
			"The stoker opens his front door when he's cross. Don't be standing on the mat.",
		]
	],
]
const STASH: Vector2i = Vector2i(39, 73)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(19, 78)

const PLACED: Array[Array] = [
	# Steerage: forty bunks, one kettle
	["bunk_hut", Vector2i(38, 66)],
	["bunk_hut", Vector2i(48, 66)],
	["bunk_hut", Vector2i(57, 65)],
	["bunk_hut", Vector2i(66, 67)],
	["bunk_hut", Vector2i(38, 79)],
	["bunk_hut", Vector2i(66, 79)],
	["market_stall", Vector2i(43, 65)],
	["steamer_trunks", Vector2i(52, 79)],
	["globe_lamp", Vector2i(45, 71)],
	["globe_lamp", Vector2i(61, 67)],
	["globe_lamp", Vector2i(49, 77)],
	["globe_lamp", Vector2i(64, 75)],
	# The Hold Door
	["steamer_trunks", Vector2i(8, 71)],
	["steamer_trunks", Vector2i(24, 78)],
	["coal_heap", Vector2i(8, 78)],
	["globe_lamp", Vector2i(13, 70)],
	["globe_lamp", Vector2i(22, 73)],
	# The Baggage Hold: labels in six languages, none of them wet
	["steamer_trunks", Vector2i(16, 40)],
	["steamer_trunks", Vector2i(22, 34)],
	["steamer_trunks", Vector2i(30, 34)],
	["steamer_trunks", Vector2i(38, 41)],
	["steamer_trunks", Vector2i(18, 49)],
	["steamer_trunks", Vector2i(30, 50)],
	["coal_heap", Vector2i(15, 45)],
	["coal_heap", Vector2i(39, 49)],
	["deck_chair", Vector2i(26, 49)],
	["globe_lamp", Vector2i(24, 37)],
	["globe_lamp", Vector2i(31, 42)],
	["globe_lamp", Vector2i(23, 47)],
	# The Grand Stair
	["ballroom_pillar", Vector2i(74, 38)],
	["ballroom_pillar", Vector2i(102, 38)],
	["ballroom_pillar", Vector2i(74, 56)],
	["ballroom_pillar", Vector2i(102, 56)],
	["gilt_mirror", Vector2i(81, 37)],
	["gilt_mirror", Vector2i(98, 37)],
	["potted_palm", Vector2i(84, 38)],
	["potted_palm", Vector2i(92, 37)],
	["potted_palm", Vector2i(82, 55)],
	["steamer_trunks", Vector2i(99, 54)],
	["globe_lamp", Vector2i(84, 47)],
	["globe_lamp", Vector2i(92, 45)],
	["globe_lamp", Vector2i(79, 47)],
	["globe_lamp", Vector2i(97, 42)],
	# The Promenade
	["deck_chair", Vector2i(70, 12)],
	["deck_chair", Vector2i(81, 11)],
	["deck_chair", Vector2i(85, 11)],
	["deck_chair", Vector2i(93, 11)],
	["deck_chair", Vector2i(97, 11)],
	["deck_chair", Vector2i(112, 12)],
	["deck_chair", Vector2i(82, 21)],
	["deck_chair", Vector2i(97, 21)],
	["potted_palm", Vector2i(89, 12)],
	["potted_palm", Vector2i(101, 12)],
	["potted_palm", Vector2i(70, 20)],
	["grand_piano", Vector2i(74, 21)],
	["globe_lamp", Vector2i(79, 14)],
	["globe_lamp", Vector2i(94, 19)],
	["globe_lamp", Vector2i(109, 16)],
	["globe_lamp", Vector2i(86, 20)],
	# The Dining Saloon: laid for four hundred
	["dining_table", Vector2i(113, 67)],
	["dining_table", Vector2i(122, 64)],
	["dining_table", Vector2i(129, 63)],
	["dining_table", Vector2i(139, 68)],
	["dining_table", Vector2i(122, 75)],
	["dining_table", Vector2i(134, 71)],
	["gilt_mirror", Vector2i(121, 62)],
	["gilt_mirror", Vector2i(134, 61)],
	["ballroom_pillar", Vector2i(111, 75)],
	["ballroom_pillar", Vector2i(140, 61)],
	["potted_palm", Vector2i(126, 62)],
	["potted_palm", Vector2i(112, 61)],
	["globe_lamp", Vector2i(119, 67)],
	["globe_lamp", Vector2i(131, 67)],
	["globe_lamp", Vector2i(125, 72)],
	["globe_lamp", Vector2i(137, 78)],
	# The Officers' Deck
	["potted_palm", Vector2i(155, 69)],
	["potted_palm", Vector2i(176, 75)],
	["deck_chair", Vector2i(161, 77)],
	["steamer_trunks", Vector2i(170, 78)],
	["globe_lamp", Vector2i(163, 70)],
	["globe_lamp", Vector2i(169, 71)],
	["globe_lamp", Vector2i(156, 74)],
	# The lairs
	["coal_heap", Vector2i(16, 11)],
	["coal_heap", Vector2i(35, 11)],
	["coal_heap", Vector2i(35, 20)],
	["coal_heap", Vector2i(16, 17)],
	["steamer_trunks", Vector2i(31, 21)],
	["globe_lamp", Vector2i(21, 11)],
	["globe_lamp", Vector2i(31, 11)],
	["grand_piano", Vector2i(138, 12)],
	["gilt_mirror", Vector2i(142, 11)],
	["gilt_mirror", Vector2i(152, 11)],
	["potted_palm", Vector2i(136, 21)],
	["potted_palm", Vector2i(157, 21)],
	["dining_table", Vector2i(157, 13)],
	["globe_lamp", Vector2i(145, 11)],
	["globe_lamp", Vector2i(149, 11)],
	["globe_lamp", Vector2i(140, 21)],
	["globe_lamp", Vector2i(153, 21)],
	["ballroom_pillar", Vector2i(153, 32)],
	["ballroom_pillar", Vector2i(179, 32)],
	["gilt_mirror", Vector2i(158, 31)],
	["gilt_mirror", Vector2i(174, 31)],
	["potted_palm", Vector2i(162, 31)],
	["potted_palm", Vector2i(170, 31)],
	["steamer_trunks", Vector2i(153, 38)],
	["globe_lamp", Vector2i(160, 34)],
	["globe_lamp", Vector2i(172, 34)],
	["globe_lamp", Vector2i(160, 45)],
	["globe_lamp", Vector2i(172, 45)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(23, 8),
	Vector2i(29, 8),
	Vector2i(143, 8),
	Vector2i(151, 8),
	Vector2i(159, 28),
	Vector2i(163, 28),
	Vector2i(168, 28),
	Vector2i(172, 28),
]
const SCATTER: Dictionary[String, Array] = {
	"The Grand Stair": [["menu_card", 7], ["dance_shoe", 3]],
	"The Baggage Hold": [["dance_shoe", 5], ["menu_card", 3]],
	"The Promenade": [["menu_card", 7], ["dance_shoe", 5]],
	"The Dining Saloon": [["menu_card", 10], ["dance_shoe", 2]],
	"The Officers' Deck": [["menu_card", 5]],
	"The Hold Door": [["menu_card", 3]],
	"Steerage": [["candles", 5], ["dance_shoe", 2]],
}
