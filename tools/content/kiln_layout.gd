extends RefCounted
## Where everything is in the Kiln, the Amberlands' raid, for
## tools/content/open_dungeon_builder.gd (all in map cells; format:
## hollow_layout.gd). Under the highest step of Redstep Mesa: Shardrest, where those
## who ran from the ovens hide, west of the door; Old Bellows past the slip pits in
## the north-west, Sister Vitrine under the glaze halls in the south-east, the Twelfth
## Attempt above the ash galleries in the north-east; and the Caught Noon behind its
## door in the north.
##
## The way through: the Stoke Door -> Shardrest, then around in any order. Two dead
## bosses open the firing chamber. The raid's run lasts one in-game day.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "kiln"
const TITLE: String = "The Kiln"
const FLAG: String = "reached_kiln"
const EXIT: String = "FromKiln"
const LEVELS: Vector2i = Vector2i(15, 16)
const SIZE: Vector2i = Vector2i(122, 108)
const SHOP: String = "res://data/shops/kiln_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/amberlands.tscn"
const DARKNESS: Color = Color(0.44, 0.34, 0.38)
const THEME: String = "kiln"
const TOWN: String = "Shardrest"
const LIQUID: String = "lava"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "brick_hut"
const BANNER: String = "kiln_banner"

const REGIONS: Array[Array] = [
	["The Stoke Door", Vector2i(60, 97), Vector2(11, 6), "ash"],
	["Shardrest", Vector2i(28, 88), Vector2(16, 9), "town"],
	["The Slip Pits", Vector2i(20, 57), Vector2(14, 10), "ash"],
	["The Drying Racks", Vector2i(60, 67), Vector2(15, 9), "ruin"],
	["The Glaze Halls", Vector2i(100, 67), Vector2(14, 9), "ruin"],
	["The Ash Galleries", Vector2i(97, 38), Vector2(14, 8), "ash"],
	["The Throat", Vector2i(60, 41), Vector2(13, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["DraftRoom", "The Draft Room", Rect2i(8, 16, 24, 15), "old_bellows", 15, Vector2i(20, 21)],
	[
		"CoolingRoom",
		"The Cooling Room",
		Rect2i(89, 88, 24, 15),
		"sister_vitrine",
		15,
		Vector2i(101, 96)
	],
	["WetRoom", "The Wet Room", Rect2i(86, 7, 24, 15), "twelfth_attempt", 15, Vector2i(98, 12)],
	[
		"FiringChamber",
		"The Firing Chamber",
		Rect2i(45, 6, 31, 20),
		"caught_noon",
		16,
		Vector2i(60, 13)
	],
]
const LIEUTENANTS: Array[String] = ["old_bellows", "sister_vitrine", "twelfth_attempt"]
const FINAL: String = "caught_noon"
const WAYS: Array[Array] = [
	[4, Vector2i(60, 97), Vector2i(44, 95), Vector2i(28, 88)],
	[4, Vector2i(60, 97), Vector2i(61, 82), Vector2i(60, 67)],
	[4, Vector2i(28, 88), Vector2i(18, 73), Vector2i(20, 57)],
	[4, Vector2i(20, 57), Vector2i(17, 42), Vector2i(20, 26)],
	[4, Vector2i(20, 57), Vector2i(40, 62), Vector2i(60, 67)],
	[4, Vector2i(60, 67), Vector2i(80, 70), Vector2i(100, 67)],
	[4, Vector2i(100, 67), Vector2i(104, 80), Vector2i(101, 94)],
	[4, Vector2i(100, 67), Vector2i(103, 52), Vector2i(97, 38)],
	[4, Vector2i(97, 38), Vector2i(98, 16)],
	[4, Vector2i(60, 67), Vector2i(59, 54), Vector2i(60, 41)],
	[4, Vector2i(60, 41), Vector2i(60, 17)],
	[4, Vector2i(60, 41), Vector2i(79, 43), Vector2i(97, 38)],
	[3, Vector2i(20, 26), Vector2i(36, 34), Vector2i(48, 42), Vector2i(60, 41)],
	[3, Vector2i(60, 97), Vector2i(76, 92), Vector2i(88, 79), Vector2i(100, 67)],
]
const ROADS: Array[Array] = [
	[Vector2i(60, 97), Vector2i(44, 95), Vector2i(28, 88)],
	[Vector2i(60, 97), Vector2i(61, 82), Vector2i(60, 67), Vector2i(59, 54), Vector2i(60, 30)],
]
const POOLS: Array[Array] = [
	[Vector2i(12, 53), Vector2(3.2, 2.0)],
	[Vector2i(28, 52), Vector2(3.4, 2.0)],
	[Vector2i(12, 63), Vector2(3.0, 1.7)],
	[Vector2i(27, 64), Vector2(2.8, 1.7)],
	[Vector2i(11, 20), Vector2(2.2, 1.4)],
	[Vector2i(29, 27), Vector2(2.0, 1.4)],
	[Vector2i(90, 35), Vector2(2.6, 1.5)],
	[Vector2i(107, 41), Vector2(2.6, 1.5)],
	[Vector2i(50, 38), Vector2(2.4, 1.4)],
	[Vector2i(70, 45), Vector2(2.4, 1.3)],
	[Vector2i(108, 62), Vector2(2.6, 1.5)],
	[Vector2i(52, 11), Vector2(2.4, 1.5)],
	[Vector2i(69, 11), Vector2(2.4, 1.5)],
	[Vector2i(67, 100), Vector2(2.0, 1.2)],
]

const HAND: String = "kilnhand"
const POT: String = "crackpot"
const SLINGER: String = "slinger"
const WRIGHT: String = "glazewright"
const TRAY: String = "greenware"
const ENEMIES: Dictionary[String, String] = {
	HAND: "res://src/entities/enemies/kilnhand.tscn",
	POT: "res://src/entities/enemies/crackpot.tscn",
	SLINGER: "res://src/entities/enemies/shard_slinger.tscn",
	WRIGHT: "res://src/entities/enemies/glazewright.tscn",
	TRAY: "res://src/entities/enemies/nest/greenware.tscn",
	"acolyte": "res://src/entities/enemies/sun_acolyte.tscn",
	"colossus": "res://src/entities/enemies/clay_colossus.tscn",
	"old_bellows": "res://src/entities/enemies/boss/old_bellows.tscn",
	"sister_vitrine": "res://src/entities/enemies/boss/sister_vitrine.tscn",
	"twelfth_attempt": "res://src/entities/enemies/boss/twelfth_attempt.tscn",
	"caught_noon": "res://src/entities/enemies/boss/caught_noon.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(20, 48), &"rich_red_gold_vein"],
	[Vector2i(54, 61), &"rich_red_gold_vein"],
	[Vector2i(94, 59), &"rich_red_gold_vein"],
	[Vector2i(103, 31), &"rich_red_gold_vein"],
	[Vector2i(68, 36), &"rich_red_gold_vein"],
]
const CAMPS: Array[Array] = [
	# The Slip Pits: break the trays or the pots keep climbing out
	[Vector2i(20, 53), 15, [TRAY, POT], ""],
	[Vector2i(20, 62), 15, [TRAY, POT, HAND], ""],
	[Vector2i(29, 58), 15, [SLINGER, HAND], ""],
	# The Drying Racks
	[Vector2i(51, 66), 15, [TRAY, POT, POT], ""],
	[Vector2i(68, 64), 15, [WRIGHT, HAND], ""],
	[Vector2i(66, 72), 15, [TRAY, SLINGER], ""],
	# The Glaze Halls
	[Vector2i(93, 64), 15, [WRIGHT, WRIGHT], ""],
	[Vector2i(107, 68), 15, [WRIGHT, HAND, HAND], "tents"],
	[Vector2i(95, 72), 15, [SLINGER, SLINGER], ""],
	# The Ash Galleries
	[Vector2i(90, 40), 15, ["acolyte", HAND], ""],
	[Vector2i(104, 36), 15, ["colossus", WRIGHT], ""],
	# The Throat
	[Vector2i(53, 43), 15, ["acolyte", POT, POT], ""],
	[Vector2i(68, 40), 15, ["colossus"], ""],
	# Patrols
	[Vector2i(18, 73), 15, [HAND, SLINGER], [Vector2i(18, 70), Vector2i(21, 78)]],
	[Vector2i(80, 70), 15, [HAND, HAND], [Vector2i(76, 70), Vector2i(86, 69)]],
	[Vector2i(79, 43), 15, ["acolyte", HAND], [Vector2i(75, 43), Vector2i(84, 42)]],
]
const WAYSTONES: Array[Array] = [
	["kiln_door", "Stoke Door Waystone", Vector2i(56, 94), true],
	["kiln_shardrest", "Shardrest Waystone", Vector2i(33, 91), false],
	["kiln_throat", "Throat Waystone", Vector2i(66, 44), false],
]
const LANDMARKS: Array[Array] = [["shardrest", "Shardrest", Vector2i(28, 88)]]
const REST: Vector2i = Vector2i(24, 90)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(60, 99), "FromHub": Vector2i(60, 99)
}
const GATES: Array[Array] = [
	[
		"StairsUp",
		Vector2i(64, 95),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromKiln",
		"Return",
		"Waystone: back out to the mesa",
		"",
		""
	],
	[
		"WaystoneNoon",
		Vector2i(60, 8),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromKiln",
		"Return",
		"Waystone: back outside",
		"FiringChamber",
		"The waystone is too hot to touch while the Noon burns."
	],
]
const SEAL_TITLE: String = "The firing door"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(59, 31)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(56, 38), Vector2i(58, 38), Vector2i(64, 38)]

const NPCS: Array[Array] = [
	[
		"Mender",
		"Mender Sabine",
		Vector2i(27, 84),
		"mender",
		[
			"Everybody here broke once. That's not an insult. It's the entry fee.",
			"I fix cups. It's restful. A cup has never once got up and looked for me.",
		]
	],
	["Trader", "Corin Seconds", Vector2i(35, 86), "mask_seller", []],
	[
		"Runaway",
		"Tamsin",
		Vector2i(20, 87),
		"runaway",
		[
			"When the bellows fills up, get out from in front. That's all I learned in a year.",
			"Vitrine can't bear to be interrupted. So do that.",
			"The Twelfth hits where you were standing. Don't be a person who stands.",
		]
	],
]
const STASH: Vector2i = Vector2i(37, 90)
const DAILY: bool = true
const RUN_STONE: Vector2i = Vector2i(65, 98)

const PLACED: Array[Array] = [
	# Shardrest
	["brick_hut", Vector2i(18, 84)],
	["brick_hut", Vector2i(22, 81)],
	["brick_hut", Vector2i(33, 82)],
	["brick_hut", Vector2i(39, 86)],
	["shard_pillar", Vector2i(28, 82)],
	["potters_wheel", Vector2i(24, 85)],
	["mask_crate", Vector2i(38, 88)],
	["fuel_stack", Vector2i(18, 92)],
	["amphora", Vector2i(31, 83)],
	["amphora", Vector2i(16, 89)],
	["clay_pot", Vector2i(30, 85)],
	["kiln_lamp", Vector2i(23, 93)],
	["kiln_lamp", Vector2i(32, 94)],
	["kiln_lamp", Vector2i(40, 92)],
	["kiln_lamp", Vector2i(21, 85)],
	["ember_dish", Vector2i(28, 91)],
	# The Stoke Door
	["clay_idol", Vector2i(53, 98)],
	["clay_idol", Vector2i(68, 95)],
	["kiln_lamp", Vector2i(56, 102)],
	["kiln_lamp", Vector2i(64, 102)],
	["fuel_stack", Vector2i(52, 95)],
	# The Slip Pits
	["clay_heap", Vector2i(8, 58)],
	["clay_heap", Vector2i(32, 57)],
	["glaze_vat", Vector2i(14, 58)],
	["bellows_frame", Vector2i(23, 51)],
	["kiln_lamp", Vector2i(16, 49)],
	["kiln_lamp", Vector2i(23, 65)],
	# The Drying Racks
	["drying_rack", Vector2i(47, 63)],
	["drying_rack", Vector2i(57, 62)],
	["drying_rack", Vector2i(72, 66)],
	["drying_rack", Vector2i(56, 74)],
	["drying_rack", Vector2i(48, 71)],
	["kiln_lamp", Vector2i(64, 60)],
	["kiln_lamp", Vector2i(63, 75)],
	["broken_soldier", Vector2i(71, 71)],
	# The Glaze Halls
	["glaze_vat", Vector2i(89, 67)],
	["glaze_vat", Vector2i(98, 60)],
	["glaze_vat", Vector2i(104, 73)],
	["shard_pillar", Vector2i(110, 66)],
	["shard_pillar", Vector2i(90, 72)],
	["kiln_lamp", Vector2i(103, 60)],
	["kiln_lamp", Vector2i(97, 75)],
	# The Ash Galleries
	["kiln_chimney", Vector2i(94, 35)],
	["kiln_chimney", Vector2i(107, 35)],
	["kiln_chimney", Vector2i(89, 43)],
	["broken_soldier", Vector2i(101, 43)],
	# The Throat
	["clay_idol", Vector2i(55, 41)],
	["clay_idol", Vector2i(65, 37)],
	["kiln_lamp", Vector2i(57, 45)],
	["kiln_lamp", Vector2i(64, 46)],
	# The lairs
	["bellows_frame", Vector2i(12, 28)],
	["bellows_frame", Vector2i(28, 20)],
	["fuel_stack", Vector2i(11, 24)],
	["fuel_stack", Vector2i(24, 28)],
	["kiln_lamp", Vector2i(15, 18)],
	["kiln_lamp", Vector2i(25, 18)],
	["shard_pillar", Vector2i(92, 93)],
	["shard_pillar", Vector2i(110, 93)],
	["glaze_vat", Vector2i(92, 100)],
	["glaze_vat", Vector2i(109, 100)],
	["kiln_lamp", Vector2i(97, 90)],
	["kiln_lamp", Vector2i(107, 90)],
	["clay_idol", Vector2i(89, 12)],
	["clay_idol", Vector2i(107, 12)],
	["clay_heap", Vector2i(89, 19)],
	["clay_heap", Vector2i(106, 19)],
	["potters_wheel", Vector2i(92, 10)],
	["kiln_lamp", Vector2i(94, 9)],
	["kiln_lamp", Vector2i(102, 9)],
	["kiln_chimney", Vector2i(48, 16)],
	["kiln_chimney", Vector2i(73, 16)],
	["clay_idol", Vector2i(50, 23)],
	["clay_idol", Vector2i(71, 23)],
	["kiln_lamp", Vector2i(56, 9)],
	["kiln_lamp", Vector2i(64, 9)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(18, 16),
	Vector2i(22, 16),
	Vector2i(99, 88),
	Vector2i(104, 88),
	Vector2i(96, 7),
	Vector2i(100, 7),
	Vector2i(54, 6),
	Vector2i(58, 6),
	Vector2i(62, 6),
	Vector2i(66, 6)
]
const SCATTER: Dictionary[String, Array] = {
	"The Stoke Door": [["shard_pile", 3], ["clay_pot", 2], ["rubble", 2]],
	"The Slip Pits": [["clay_heap", 2], ["clay_pot", 5], ["shard_pile", 5], ["ember_dish", 2]],
	"The Drying Racks":
	[["broken_soldier", 2], ["clay_pot", 4], ["shard_pile", 6], ["amphora", 3], ["brick_wall", 2]],
	"The Glaze Halls": [["shard_pile", 7], ["amphora", 4], ["mask_crate", 2], ["clay_pot", 2]],
	"The Ash Galleries":
	[["brick_wall", 3], ["shard_pile", 5], ["ember_dish", 3], ["fuel_stack", 1], ["rubble", 3]],
	"The Throat": [["broken_soldier", 2], ["shard_pile", 4], ["ember_dish", 2]],
}
