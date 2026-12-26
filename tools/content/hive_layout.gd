extends RefCounted
## Where everything is in the Honeyed Door, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). A palace of the drowned city went
## under the jungle with its candles lit, and the bees moved in after the light. You
## come in by the servants' stair in the south-east and go UP, so its last boss is at
## the top of the map. Waxwick is the candle makers who came for the wax.
##
## The way through: the Guest Stair -> Waxwick -> the Long Table. The Waxwright is up
## the west side past the Candle Gallery, Sugarpaw in the cellars beyond the Brood
## Halls to the east; one dead boss opens the comb gate to the Queen.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "hive"
const TITLE: String = "The Honeyed Door"
const FLAG: String = "reached_hive"
const EXIT: String = "FromHive"
const LEVELS: Vector2i = Vector2i(9, 10)
const SIZE: Vector2i = Vector2i(112, 104)
const SHOP: String = "res://data/shops/hive_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/greenmaw.tscn"
const DARKNESS: Color = Color(0.62, 0.48, 0.38)
const THEME: String = "hive"
const TOWN: String = "Waxwick"
const LIQUID: String = "honey"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "skep_hut"
const BANNER: String = "hive_banner"

const REGIONS: Array[Array] = [
	["The Guest Stair", Vector2i(92, 93), Vector2(11, 6), "ruin"],
	["Waxwick", Vector2i(56, 80), Vector2(17, 9), "town"],
	["The Candle Gallery", Vector2i(20, 66), Vector2(13, 10), "ruin"],
	["The Long Table", Vector2i(58, 50), Vector2(20, 11), "sand"],
	["The Brood Halls", Vector2i(94, 60), Vector2(13, 10), "sand"],
	["The Press Room", Vector2i(25, 93), Vector2(14, 7), "ruin"],
]
const LAIRS: Array[Array] = [
	["DippingHall", "The Dipping Hall", Rect2i(6, 30, 22, 14), "waxwright", 9, Vector2i(17, 35)],
	["Cellars", "The Cellars", Rect2i(84, 22, 22, 14), "sugarpaw", 9, Vector2i(95, 27)],
	["ThroneComb", "The Throne Comb", Rect2i(42, 5, 27, 17), "humming_queen", 10, Vector2i(55, 13)],
]
const LIEUTENANTS: Array[String] = ["waxwright", "sugarpaw"]
const FINAL: String = "humming_queen"
const WAYS: Array[Array] = [
	[4, Vector2i(92, 93), Vector2i(76, 89), Vector2i(56, 80)],
	[4, Vector2i(56, 80), Vector2i(54, 68), Vector2i(43, 60), Vector2i(41, 50)],
	[4, Vector2i(56, 80), Vector2i(62, 68), Vector2i(73, 60), Vector2i(75, 50)],
	[4, Vector2i(41, 50), Vector2i(46, 42), Vector2i(55, 39)],
	[4, Vector2i(75, 50), Vector2i(66, 42), Vector2i(55, 39)],
	[4, Vector2i(55, 39), Vector2i(55, 15)],
	[4, Vector2i(56, 80), Vector2i(38, 74), Vector2i(20, 66)],
	[4, Vector2i(20, 66), Vector2i(16, 53), Vector2i(17, 38)],
	[4, Vector2i(92, 93), Vector2i(98, 77), Vector2i(94, 60)],
	[4, Vector2i(94, 60), Vector2i(95, 30)],
	[3, Vector2i(75, 50), Vector2i(84, 55), Vector2i(94, 60)],
	[3, Vector2i(20, 66), Vector2i(31, 58), Vector2i(41, 50)],
	[4, Vector2i(56, 80), Vector2i(42, 90), Vector2i(25, 93)],
	[3, Vector2i(25, 93), Vector2i(14, 81), Vector2i(20, 66)],
]
const ROADS: Array[Array] = [
	[Vector2i(92, 93), Vector2i(76, 89), Vector2i(56, 80)],
	[
		Vector2i(56, 80),
		Vector2i(54, 68),
		Vector2i(43, 60),
		Vector2i(41, 50),
		Vector2i(46, 42),
		Vector2i(55, 39),
		Vector2i(55, 30),
	],
]
const POOLS: Array[Array] = [
	# The table was set for two hundred, and the honey came up through the middle
	[Vector2i(58, 50), Vector2(9.5, 4.8)],
	[Vector2i(12, 69), Vector2(3.0, 1.8)],
	[Vector2i(27, 62), Vector2(2.6, 1.6)],
	[Vector2i(87, 63), Vector2(3.2, 1.9)],
	[Vector2i(102, 57), Vector2(3.0, 1.8)],
	[Vector2i(100, 66), Vector2(2.6, 1.5)],
	[Vector2i(18, 95), Vector2(3.0, 1.8)],
	[Vector2i(33, 91), Vector2(2.4, 1.4)],
	[Vector2i(99, 96), Vector2(2.2, 1.3)],
	[Vector2i(43, 84), Vector2(2.2, 1.3)],
	[Vector2i(47, 9), Vector2(2.2, 1.3)],
	[Vector2i(63, 9), Vector2(2.2, 1.3)],
]

const GUARD: String = "combguard"
const SOT: String = "nectar_sot"
const WIFE: String = "candlewife"
const GRUB: String = "grubling"
const NEST: String = "brood_comb"
const MOTH: String = "petalmoth"
const ENEMIES: Dictionary[String, String] = {
	GUARD: "res://src/entities/enemies/combguard.tscn",
	SOT: "res://src/entities/enemies/nectar_sot.tscn",
	WIFE: "res://src/entities/enemies/candlewife.tscn",
	GRUB: "res://src/entities/enemies/grubling.tscn",
	NEST: "res://src/entities/enemies/nest/brood_comb.tscn",
	MOTH: "res://src/entities/enemies/petalmoth.tscn",
	"waxwright": "res://src/entities/enemies/boss/waxwright.tscn",
	"sugarpaw": "res://src/entities/enemies/boss/sugarpaw.tscn",
	"humming_queen": "res://src/entities/enemies/boss/humming_queen.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(24, 59), &"rich_iron_vein"],
	[Vector2i(100, 52), &"rich_obsidian_vein"],
	[Vector2i(84, 58), &"rich_obsidian_vein"],
	[Vector2i(35, 95), &"rich_coal_vein"],
	[Vector2i(13, 91), &"rich_obsidian_vein"],
]
const CAMPS: Array[Array] = [
	# The Candle Gallery
	[Vector2i(14, 64), 9, [WIFE, GUARD], ""],
	[Vector2i(25, 67), 9, [WIFE, SOT], ""],
	[Vector2i(19, 72), 9, [GUARD, MOTH, MOTH], ""],
	# The Long Table
	[Vector2i(47, 44), 9, [GUARD, GUARD], ""],
	[Vector2i(69, 44), 9, [SOT, SOT], ""],
	[Vector2i(49, 57), 9, [WIFE, GUARD], ""],
	[Vector2i(69, 56), 9, [SOT, GUARD, MOTH], ""],
	# The Brood Halls: break the comb or the grubs keep coming
	[Vector2i(88, 57), 9, [NEST, GRUB, GRUB], ""],
	[Vector2i(101, 61), 9, [NEST, GRUB, SOT], ""],
	[Vector2i(93, 66), 9, [NEST, GUARD], ""],
	# The Press Room
	[Vector2i(20, 90), 9, [SOT, SOT, GRUB], ""],
	[Vector2i(29, 95), 9, [NEST, WIFE], ""],
	# Patrols
	[Vector2i(16, 53), 9, [GUARD, WIFE], [Vector2i(17, 57), Vector2i(17, 47)]],
	[Vector2i(95, 45), 9, [GUARD, GRUB], [Vector2i(95, 49), Vector2i(95, 40)]],
	[Vector2i(98, 77), 9, [GRUB, GRUB], [Vector2i(97, 73), Vector2i(97, 82)]],
	[Vector2i(38, 74), 9, [SOT, GUARD], [Vector2i(42, 75), Vector2i(32, 71)]],
]
const WAYSTONES: Array[Array] = [
	["hive_stair", "Guest Stair Waystone", Vector2i(87, 95), true],
	["hive_waxwick", "Waxwick Waystone", Vector2i(61, 83), false],
	["hive_table", "Long Table Waystone", Vector2i(50, 41), false],
]
const LANDMARKS: Array[Array] = [["waxwick", "Waxwick", Vector2i(56, 80)]]
const REST: Vector2i = Vector2i(50, 83)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(93, 94), "FromHub": Vector2i(93, 94)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(97, 91),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHive",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(65, 17),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHive",
		"Return",
		"Waystone: back outside",
		"ThroneComb",
		"The waystone is waxed shut. She did not say you could go."
	],
]
const SEAL_TITLE: String = "The comb gate"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(54, 29)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(51, 38), Vector2i(60, 38)]

const NPCS: Array[Array] = [
	[
		"Chandler",
		"Chandler Odile",
		Vector2i(54, 77),
		"chandler",
		[
			"Best wax in the world, this. It was a palace. It is now mostly wax.",
			"We light one candle for everyone who goes up. We've stopped using the short ones.",
		]
	],
	["Trader", "Comfit Barnaby", Vector2i(64, 78), "comfit_seller", []],
	[
		"WickChild",
		"Taper",
		Vector2i(47, 79),
		"wick_child",
		[
			"The bear isn't bad. He's just been drunk since before my gran.",
			"When the candle man pours, don't stand in it. It's hot, then it isn't, then you're a candle.",
			"She hums before she does the big one. If she's humming, hit her!",
		]
	],
]
const STASH: Vector2i = Vector2i(67, 82)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(85, 91)

const PLACED: Array[Array] = [
	# Waxwick
	["skep_hut", Vector2i(45, 76)],
	["skep_hut", Vector2i(50, 74)],
	["skep_hut", Vector2i(61, 74)],
	["skep_hut", Vector2i(68, 77)],
	["skep_hut", Vector2i(65, 86)],
	["market_stall", Vector2i(64, 75)],
	["honey_vat", Vector2i(58, 77)],
	["comb_lamp", Vector2i(51, 78)],
	["comb_lamp", Vector2i(60, 79)],
	["comb_lamp", Vector2i(43, 80)],
	["comb_lamp", Vector2i(69, 81)],
	["giant_candle", Vector2i(48, 87)],
	["wax_candles", Vector2i(55, 87)],
	["honey_pot", Vector2i(66, 78)],
	# The Guest Stair
	["wax_statue", Vector2i(88, 90)],
	["wax_statue", Vector2i(96, 89)],
	["comb_lamp", Vector2i(83, 94)],
	["comb_lamp", Vector2i(101, 92)],
	# The Candle Gallery
	["giant_candle", Vector2i(16, 59)],
	["giant_candle", Vector2i(21, 59)],
	["giant_candle", Vector2i(10, 65)],
	["giant_candle", Vector2i(23, 73)],
	["wax_statue", Vector2i(31, 66)],
	["wax_statue", Vector2i(14, 73)],
	# The Long Table: pillars round the honey, and the guests still in their places
	["comb_pillar", Vector2i(51, 45)],
	["comb_pillar", Vector2i(65, 45)],
	["comb_pillar", Vector2i(45, 53)],
	["comb_pillar", Vector2i(71, 53)],
	["wax_statue", Vector2i(55, 44)],
	["wax_statue", Vector2i(61, 44)],
	["wax_statue", Vector2i(55, 57)],
	["wax_statue", Vector2i(61, 57)],
	["comb_lamp", Vector2i(58, 43)],
	["comb_lamp", Vector2i(58, 58)],
	["comb_lamp", Vector2i(43, 46)],
	["comb_lamp", Vector2i(73, 46)],
	["honey_vat", Vector2i(66, 60)],
	# The Brood Halls
	["brood_wall", Vector2i(90, 54)],
	["brood_wall", Vector2i(99, 54)],
	["brood_wall", Vector2i(88, 67)],
	["comb_pillar", Vector2i(91, 69)],
	["comb_lamp", Vector2i(92, 61)],
	["comb_lamp", Vector2i(98, 68)],
	# The Press Room
	["honey_vat", Vector2i(23, 89)],
	["honey_vat", Vector2i(28, 90)],
	["honey_vat", Vector2i(24, 98)],
	["comb_lamp", Vector2i(16, 91)],
	["comb_lamp", Vector2i(32, 96)],
	# The lairs
	["giant_candle", Vector2i(9, 34)],
	["giant_candle", Vector2i(25, 34)],
	["giant_candle", Vector2i(9, 41)],
	["giant_candle", Vector2i(25, 41)],
	["honey_vat", Vector2i(13, 33)],
	["honey_vat", Vector2i(21, 33)],
	["honey_vat", Vector2i(88, 26)],
	["honey_vat", Vector2i(101, 26)],
	["comb_pillar", Vector2i(87, 33)],
	["comb_pillar", Vector2i(103, 33)],
	["comb_lamp", Vector2i(91, 24)],
	["comb_lamp", Vector2i(99, 24)],
	["honey_pot", Vector2i(86, 29)],
	["honey_pot", Vector2i(104, 29)],
	["comb_pillar", Vector2i(45, 13)],
	["comb_pillar", Vector2i(66, 13)],
	["wax_statue", Vector2i(48, 19)],
	["wax_statue", Vector2i(62, 20)],
	["giant_candle", Vector2i(51, 9)],
	["giant_candle", Vector2i(59, 9)],
	["comb_lamp", Vector2i(45, 18)],
	["comb_lamp", Vector2i(67, 20)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(17, 30), Vector2i(95, 22), Vector2i(50, 5), Vector2i(55, 5), Vector2i(60, 5)
]
const SCATTER: Dictionary[String, Array] = {
	"The Candle Gallery": [["wax_candles", 12], ["wax_drip", 6], ["honey_pot", 2]],
	"The Long Table": [["wax_candles", 7], ["honey_pot", 7], ["wax_drip", 4], ["rubble", 3]],
	"The Brood Halls": [["wax_drip", 8], ["honey_pot", 5], ["wax_candles", 3]],
	"The Press Room": [["honey_pot", 9], ["wax_drip", 4], ["wax_candles", 4]],
	"The Guest Stair": [["rubble", 3], ["wax_candles", 3]],
	"Waxwick": [["honey_pot", 4], ["wax_candles", 4]],
}
