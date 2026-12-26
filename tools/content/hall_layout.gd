extends RefCounted
## Where everything is in the Crownless Hall, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). The palace under the Broken Crown: a
## hundred and forty years without a king, and the staff never stopped laying the table.
## Belowstairs is where they live, and where nobody of any importance ever looks.
##
## Unlike the caves it was built: straight rooms, square corners and red carpet. In
## from the south; the taster is west, behind the Long Gallery, the family portrait east
## of the Ballroom, the Herald north-east. Two of them open the great doors, north of
## the Banquet Hall.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "hall"
const TITLE: String = "The Crownless Hall"
const FLAG: String = "reached_hall"
const EXIT: String = "FromHall"
const LEVELS: Vector2i = Vector2i(24, 25)
const SIZE: Vector2i = Vector2i(156, 114)
const SHOP: String = "res://data/shops/hall_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/russet_marches.tscn"
const DARKNESS: Color = Color(0.56, 0.47, 0.6)
const THEME: String = "hall"
const TOWN: String = "Belowstairs"
const LIQUID: String = "wine"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "linen_hut"
const BANNER: String = "hall_banner"

const REGIONS: Array[Array] = [
	["The Receiving Line", Vector2i(64, 102), Vector2(13, 6), "rug", "room"],
	["Belowstairs", Vector2i(64, 80), Vector2(18, 9), "plain", "room"],
	["The Long Gallery", Vector2i(20, 69), Vector2(12, 14), "rug", "room"],
	["The Ballroom", Vector2i(104, 78), Vector2(17, 12), "plain", "room"],
	["The Banquet Hall", Vector2i(64, 50), Vector2(20, 9), "rug", "room"],
	["The Cloakrooms", Vector2i(104, 43), Vector2(13, 8), "plain", "room"],
]
const LAIRS: Array[Array] = [
	[
		"TastingRoom",
		"The Tasting Room",
		Rect2i(9, 25, 23, 15),
		"master_sippet",
		24,
		Vector2i(20, 30)
	],
	[
		"HeraldsStair",
		"The Herald's Stair",
		Rect2i(98, 7, 23, 15),
		"herald_of_nobody",
		24,
		Vector2i(109, 12)
	],
	[
		"PortraitRoom",
		"The Portrait Room",
		Rect2i(127, 46, 23, 15),
		"family_portrait",
		24,
		Vector2i(138, 51)
	],
	["ThroneRoom", "The Throne Room", Rect2i(49, 6, 31, 19), "nobody_first", 25, Vector2i(64, 13)],
]
const LIEUTENANTS: Array[String] = ["master_sippet", "herald_of_nobody", "family_portrait"]
const FINAL: String = "nobody_first"
const WAYS: Array[Array] = [
	[4, Vector2i(64, 102), Vector2i(64, 80)],
	[4, Vector2i(64, 80), Vector2i(64, 50)],
	[4, Vector2i(64, 50), Vector2i(64, 14)],
	[4, Vector2i(64, 80), Vector2i(20, 80)],
	[4, Vector2i(20, 80), Vector2i(20, 33)],
	[4, Vector2i(26, 33), Vector2i(38, 33), Vector2i(38, 50), Vector2i(64, 50)],
	[4, Vector2i(64, 80), Vector2i(104, 80)],
	[4, Vector2i(104, 80), Vector2i(104, 43)],
	[4, Vector2i(109, 43), Vector2i(109, 15)],
	[4, Vector2i(64, 50), Vector2i(104, 50)],
	[4, Vector2i(104, 78), Vector2i(138, 78), Vector2i(138, 54)],
	[3, Vector2i(104, 45), Vector2i(122, 45), Vector2i(122, 54), Vector2i(131, 54)],
	[3, Vector2i(20, 64), Vector2i(38, 64), Vector2i(38, 50)],
]
const ROADS: Array[Array] = [
	[Vector2i(64, 104), Vector2i(64, 27)],
	[Vector2i(64, 80), Vector2i(20, 80), Vector2i(20, 42)],
	[Vector2i(64, 80), Vector2i(104, 80), Vector2i(104, 50), Vector2i(64, 50)],
	[Vector2i(109, 40), Vector2i(109, 24)],
]
const POOLS: Array[Array] = [
	# The fountains ran with it, on the night. Nobody turned them off
	[Vector2i(50, 50), Vector2(3.0, 1.8)],
	[Vector2i(78, 47), Vector2(2.4, 1.3)],
	[Vector2i(96, 74), Vector2(3.6, 2.2)],
	[Vector2i(112, 74), Vector2(3.6, 2.2)],
	[Vector2i(96, 86), Vector2(2.8, 1.6)],
	[Vector2i(112, 86), Vector2(2.8, 1.6)],
	[Vector2i(13, 34), Vector2(2.2, 1.4)],
	[Vector2i(27, 28), Vector2(2.2, 1.3)],
]

const ARMOR: String = "standing_armor"
const FOOTMAN: String = "footman"
const COURTIER: String = "courtier"
const STOOL: String = "footstool"
const NEST: String = "stacked_chairs"
const MAGISTER: String = "magister"
const ENEMIES: Dictionary[String, String] = {
	ARMOR: "res://src/entities/enemies/standing_armor.tscn",
	FOOTMAN: "res://src/entities/enemies/footman.tscn",
	COURTIER: "res://src/entities/enemies/courtier.tscn",
	STOOL: "res://src/entities/enemies/footstool.tscn",
	NEST: "res://src/entities/enemies/nest/stacked_chairs.tscn",
	MAGISTER: "res://src/entities/enemies/magister.tscn",
	"master_sippet": "res://src/entities/enemies/boss/master_sippet.tscn",
	"herald_of_nobody": "res://src/entities/enemies/boss/herald_of_nobody.tscn",
	"family_portrait": "res://src/entities/enemies/boss/family_portrait.tscn",
	"nobody_first": "res://src/entities/enemies/boss/nobody_first.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(9, 82), &"rich_kingsilver_vein"],
	[Vector2i(31, 56), &"rich_wolfram_vein"],
	[Vector2i(120, 67), &"rich_kingsilver_vein"],
	[Vector2i(92, 36), &"rich_kingsilver_vein"],
	[Vector2i(83, 58), &"rich_wolfram_vein"],
]
const CAMPS: Array[Array] = [
	# The Long Gallery: the armors stand still until you look at the pictures
	[Vector2i(13, 60), 24, [ARMOR, ARMOR], ""],
	[Vector2i(27, 60), 24, [NEST, STOOL, STOOL], ""],
	[Vector2i(13, 72), 24, [ARMOR, COURTIER], ""],
	[Vector2i(27, 74), 24, [NEST, FOOTMAN], ""],
	# The Ballroom
	[Vector2i(104, 71), 24, [COURTIER, COURTIER], ""],
	[Vector2i(92, 80), 24, [NEST, STOOL, STOOL], ""],
	[Vector2i(116, 81), 24, [FOOTMAN, COURTIER], ""],
	[Vector2i(105, 86), 24, [ARMOR, FOOTMAN], ""],
	# The Banquet Hall
	[Vector2i(54, 45), 24, [FOOTMAN, FOOTMAN], ""],
	[Vector2i(74, 53), 24, [ARMOR, FOOTMAN, STOOL], ""],
	[Vector2i(54, 55), 24, [COURTIER, ARMOR], ""],
	# The Cloakrooms
	[Vector2i(97, 41), 24, [NEST, COURTIER], ""],
	[Vector2i(113, 39), 24, [ARMOR, MAGISTER], ""],
	# Patrols
	[Vector2i(20, 47), 24, [ARMOR, FOOTMAN], [Vector2i(20, 51), Vector2i(20, 43)]],
	[Vector2i(138, 70), 24, [COURTIER, STOOL], [Vector2i(138, 74), Vector2i(138, 65)]],
	[Vector2i(104, 60), 24, [FOOTMAN, STOOL], [Vector2i(104, 63), Vector2i(104, 54)]],
	[Vector2i(38, 42), 24, [ARMOR, STOOL], [Vector2i(38, 46), Vector2i(38, 37)]],
]
const WAYSTONES: Array[Array] = [
	["hall_door", "Receiving Line Waystone", Vector2i(70, 99), true],
	["hall_belowstairs", "Belowstairs Waystone", Vector2i(58, 84), false],
	["hall_banquet", "Banquet Waystone", Vector2i(73, 44), false],
]
const LANDMARKS: Array[Array] = [["belowstairs", "Belowstairs", Vector2i(64, 80)]]
const REST: Vector2i = Vector2i(71, 84)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(64, 105), "FromHub": Vector2i(64, 105)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(58, 99),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHall",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(75, 12),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHall",
		"Return",
		"Waystone: back outside",
		"ThroneRoom",
		"The waystone needs somebody's leave. Nobody has refused it."
	],
]
const SEAL_TITLE: String = "The great doors"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(63, 32)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(60, 43), Vector2i(69, 43), Vector2i(60, 57)]

const NPCS: Array[Array] = [
	[
		"Housekeeper",
		"Housekeeper Winifred",
		Vector2i(67, 77),
		"housekeeper",
		[
			"Wipe your feet, dear. The carpet's older than the war.",
			"Seven kings I've dusted round. This one leaves no dent in the cushion.",
		]
	],
	["Trader", "Pantryman Crumb", Vector2i(56, 77), "pantryman", []],
	[
		"PageBoy",
		"Pip",
		Vector2i(74, 78),
		"page_boy",
		[
			"I'm to tell everybody dinner is served. It's always served. Don't sit down.",
			"If a chair looks at you, it's a footstool. If the armor looks at you, run.",
			"The Herald has to breathe in before the long one. That's when I'd throw something.",
		]
	],
]
const STASH: Vector2i = Vector2i(49, 78)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(74, 104)

const PLACED: Array[Array] = [
	# Belowstairs
	["linen_hut", Vector2i(50, 73)],
	["linen_hut", Vector2i(60, 73)],
	["linen_hut", Vector2i(69, 73)],
	["linen_hut", Vector2i(77, 73)],
	["linen_hut", Vector2i(49, 87)],
	["linen_hut", Vector2i(78, 87)],
	["market_stall", Vector2i(56, 74)],
	["banquet_table", Vector2i(74, 87)],
	["hall_lamp", Vector2i(53, 75)],
	["hall_lamp", Vector2i(72, 75)],
	["hall_lamp", Vector2i(54, 86)],
	["hall_lamp", Vector2i(67, 87)],
	["hall_lamp", Vector2i(80, 77)],
	# The Receiving Line
	["suit_stand", Vector2i(54, 99)],
	["suit_stand", Vector2i(74, 99)],
	["gilt_pillar", Vector2i(54, 106)],
	["hall_lamp", Vector2i(60, 98)],
	["hall_lamp", Vector2i(68, 98)],
	["hall_lamp", Vector2i(59, 107)],
	["hall_lamp", Vector2i(69, 107)],
	# The Long Gallery: pictures down both walls, armors between them
	["portrait_easel", Vector2i(11, 57)],
	["portrait_easel", Vector2i(16, 57)],
	["portrait_easel", Vector2i(24, 57)],
	["suit_stand", Vector2i(10, 66)],
	["suit_stand", Vector2i(30, 69)],
	["portrait_easel", Vector2i(10, 77)],
	["portrait_easel", Vector2i(29, 79)],
	["suit_stand", Vector2i(16, 77)],
	["great_candelabra", Vector2i(16, 65)],
	["great_candelabra", Vector2i(24, 70)],
	["hall_lamp", Vector2i(24, 83)],
	["hall_lamp", Vector2i(14, 83)],
	# The Ballroom
	["gilt_pillar", Vector2i(90, 71)],
	["gilt_pillar", Vector2i(118, 71)],
	["gilt_pillar", Vector2i(90, 89)],
	["gilt_pillar", Vector2i(118, 89)],
	["great_candelabra", Vector2i(100, 70)],
	["great_candelabra", Vector2i(109, 70)],
	["great_candelabra", Vector2i(100, 89)],
	["great_candelabra", Vector2i(110, 90)],
	["empty_chair", Vector2i(94, 68)],
	["empty_chair", Vector2i(114, 68)],
	["banquet_table", Vector2i(105, 90)],
	# The Banquet Hall: laid for two hundred, every evening
	["banquet_table", Vector2i(58, 48)],
	["banquet_table", Vector2i(70, 48)],
	["banquet_table", Vector2i(58, 53)],
	["banquet_table", Vector2i(69, 54)],
	["empty_chair", Vector2i(80, 54)],
	["empty_chair", Vector2i(47, 46)],
	["gilt_pillar", Vector2i(46, 57)],
	["gilt_pillar", Vector2i(82, 45)],
	["great_candelabra", Vector2i(57, 44)],
	["great_candelabra", Vector2i(79, 58)],
	["great_candelabra", Vector2i(50, 58)],
	["hall_lamp", Vector2i(66, 58)],
	# The Cloakrooms
	["suit_stand", Vector2i(93, 41)],
	["suit_stand", Vector2i(116, 42)],
	["portrait_easel", Vector2i(104, 37)],
	["empty_chair", Vector2i(100, 38)],
	["hall_lamp", Vector2i(101, 44)],
	["hall_lamp", Vector2i(107, 40)],
	["hall_lamp", Vector2i(114, 50)],
	# The lairs
	["banquet_table", Vector2i(13, 29)],
	["gilt_pillar", Vector2i(11, 38)],
	["gilt_pillar", Vector2i(29, 38)],
	["hall_lamp", Vector2i(16, 28)],
	["hall_lamp", Vector2i(24, 28)],
	["hall_lamp", Vector2i(16, 38)],
	["gilt_pillar", Vector2i(101, 11)],
	["gilt_pillar", Vector2i(117, 11)],
	["suit_stand", Vector2i(101, 19)],
	["suit_stand", Vector2i(117, 19)],
	["great_candelabra", Vector2i(105, 11)],
	["great_candelabra", Vector2i(113, 11)],
	["portrait_easel", Vector2i(130, 49)],
	["portrait_easel", Vector2i(146, 49)],
	["great_candelabra", Vector2i(133, 50)],
	["great_candelabra", Vector2i(143, 50)],
	["empty_chair", Vector2i(130, 59)],
	["empty_chair", Vector2i(146, 59)],
	["gilt_pillar", Vector2i(52, 11)],
	["gilt_pillar", Vector2i(52, 19)],
	["gilt_pillar", Vector2i(76, 19)],
	["empty_chair", Vector2i(64, 9)],
	["great_candelabra", Vector2i(60, 10)],
	["great_candelabra", Vector2i(68, 10)],
	["great_candelabra", Vector2i(56, 23)],
	["great_candelabra", Vector2i(72, 23)],
	["suit_stand", Vector2i(56, 10)],
	["suit_stand", Vector2i(72, 10)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(18, 25),
	Vector2i(22, 25),
	Vector2i(107, 7),
	Vector2i(111, 7),
	Vector2i(136, 46),
	Vector2i(140, 46),
	Vector2i(55, 6),
	Vector2i(61, 6),
	Vector2i(67, 6),
	Vector2i(73, 6),
]
const SCATTER: Dictionary[String, Array] = {
	"The Long Gallery": [["gold_scraps", 6], ["spilled_cups", 4]],
	"The Ballroom": [["spilled_cups", 9], ["gold_scraps", 6]],
	"The Banquet Hall": [["spilled_cups", 8], ["gold_scraps", 3]],
	"The Cloakrooms": [["gold_scraps", 5], ["spilled_cups", 3], ["empty_chair", 1]],
	"The Receiving Line": [["gold_scraps", 3]],
	"Belowstairs": [["spilled_cups", 3], ["candles", 4]],
}
