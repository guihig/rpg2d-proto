extends RefCounted
## Where everything is in the Muster Barrow, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). Two armies fought over Bannerfield
## until there was nobody left to dig, so the sextons of the village dug one barrow for
## both. Red lies west, blue lies east, and Evenstead, where the sextons still live, is
## in the middle and favors neither.
##
## The way through: in from the south. Sergeant Tally's parade cellar is north-west,
## behind the Red Rows; the bearers rest north-east, past the Unsorted Rooms and the
## Blue Rows. Either one opens the big door, in the north of the Field Below.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "barrow"
const TITLE: String = "The Muster Barrow"
const FLAG: String = "reached_barrow"
const EXIT: String = "FromBarrow"
const LEVELS: Vector2i = Vector2i(18, 19)
const SIZE: Vector2i = Vector2i(126, 110)
const SHOP: String = "res://data/shops/barrow_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/russet_marches.tscn"
const DARKNESS: Color = Color(0.46, 0.46, 0.5)
const THEME: String = "barrow"
const TOWN: String = "Evenstead"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "sexton_hut"
const BANNER: String = "barrow_banner"

const REGIONS: Array[Array] = [
	["The Mourners' Stair", Vector2i(62, 98), Vector2(11, 6), "ruin"],
	["Evenstead", Vector2i(62, 76), Vector2(18, 10), "town"],
	["The Red Rows", Vector2i(20, 74), Vector2(13, 9), "ruin", "room"],
	["The Unsorted Rooms", Vector2i(104, 77), Vector2(14, 10), "mud"],
	["The Blue Rows", Vector2i(104, 44), Vector2(13, 8), "ruin", "room"],
	["The Field Below", Vector2i(60, 45), Vector2(20, 9), "mud"],
]
const LAIRS: Array[Array] = [
	[
		"ParadeCellar",
		"The Parade Cellar",
		Rect2i(9, 26, 23, 15),
		"sergeant_tally",
		18,
		Vector2i(20, 31)
	],
	[
		"BearersRest",
		"The Bearers' Rest",
		Rect2i(93, 10, 23, 15),
		"both_sides",
		18,
		Vector2i(104, 15)
	],
	["GoodRoom", "The Good Room", Rect2i(46, 5, 29, 18), "unburied_war", 19, Vector2i(60, 11)],
]
const LIEUTENANTS: Array[String] = ["sergeant_tally", "both_sides"]
const FINAL: String = "unburied_war"
const WAYS: Array[Array] = [
	[4, Vector2i(62, 98), Vector2i(62, 76)],
	[4, Vector2i(62, 76), Vector2i(40, 80), Vector2i(20, 74)],
	[4, Vector2i(20, 74), Vector2i(20, 34)],
	[4, Vector2i(27, 34), Vector2i(36, 34), Vector2i(46, 41), Vector2i(60, 45)],
	[4, Vector2i(62, 76), Vector2i(60, 60), Vector2i(60, 45)],
	[4, Vector2i(60, 45), Vector2i(60, 13)],
	[4, Vector2i(62, 76), Vector2i(84, 80), Vector2i(104, 77)],
	[4, Vector2i(104, 77), Vector2i(104, 44)],
	[4, Vector2i(104, 44), Vector2i(104, 18)],
	[4, Vector2i(60, 45), Vector2i(82, 41), Vector2i(104, 44)],
	[3, Vector2i(62, 98), Vector2i(84, 95), Vector2i(103, 82)],
	[3, Vector2i(62, 98), Vector2i(38, 97), Vector2i(20, 90), Vector2i(20, 74)],
]
const ROADS: Array[Array] = [
	[Vector2i(62, 98), Vector2i(62, 76), Vector2i(60, 60), Vector2i(60, 45), Vector2i(60, 30)],
	[Vector2i(62, 76), Vector2i(40, 80), Vector2i(20, 74), Vector2i(20, 43)],
	[Vector2i(104, 60), Vector2i(104, 27)],
]
const POOLS: Array[Array] = [
	# It rained on the day, and the rain found its way down
	[Vector2i(48, 48), Vector2(3.4, 2.0)],
	[Vector2i(72, 47), Vector2(3.6, 2.1)],
	[Vector2i(50, 40), Vector2(2.6, 1.4)],
	[Vector2i(94, 74), Vector2(2.8, 1.7)],
	[Vector2i(112, 82), Vector2(3.0, 1.8)],
	[Vector2i(112, 71), Vector2(2.4, 1.4)],
	[Vector2i(55, 101), Vector2(2.2, 1.2)],
	[Vector2i(72, 83), Vector2(2.4, 1.3)],
	[Vector2i(51, 17), Vector2(2.4, 1.4)],
	[Vector2i(69, 17), Vector2(2.4, 1.4)],
]

const PIKE: String = "barrow_pikeman"
const ARCHER: String = "mound_archer"
const MOURNER: String = "mourner"
const RATTLE: String = "rattlebone"
const NEST: String = "unsorted_heap"
const LEVY: String = "levyman"
const ENEMIES: Dictionary[String, String] = {
	PIKE: "res://src/entities/enemies/barrow_pikeman.tscn",
	ARCHER: "res://src/entities/enemies/mound_archer.tscn",
	MOURNER: "res://src/entities/enemies/mourner.tscn",
	RATTLE: "res://src/entities/enemies/rattlebone.tscn",
	NEST: "res://src/entities/enemies/nest/unsorted_heap.tscn",
	LEVY: "res://src/entities/enemies/levyman.tscn",
	"sergeant_tally": "res://src/entities/enemies/boss/sergeant_tally.tscn",
	"both_sides": "res://src/entities/enemies/boss/both_sides.tscn",
	"unburied_war": "res://src/entities/enemies/boss/unburied_war.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(8, 81), &"rich_wolfram_vein"],
	[Vector2i(32, 67), &"rich_coal_vein"],
	[Vector2i(116, 77), &"rich_wolfram_vein"],
	[Vector2i(116, 38), &"rich_wolfram_vein"],
	[Vector2i(43, 46), &"rich_wolfram_vein"],
]
const CAMPS: Array[Array] = [
	# The Red Rows
	[Vector2i(12, 70), 18, [PIKE, PIKE], ""],
	[Vector2i(28, 71), 18, [PIKE, MOURNER], ""],
	[Vector2i(13, 79), 18, [ARCHER, LEVY], ""],
	# The Unsorted Rooms: break the heaps or they keep climbing out
	[Vector2i(97, 80), 18, [NEST, RATTLE, RATTLE], ""],
	[Vector2i(111, 77), 18, [NEST, RATTLE, MOURNER], ""],
	[Vector2i(98, 70), 18, [NEST, ARCHER], ""],
	# The Blue Rows
	[Vector2i(96, 41), 18, [ARCHER, ARCHER], ""],
	[Vector2i(112, 41), 18, [ARCHER, PIKE], ""],
	[Vector2i(111, 49), 18, [MOURNER, PIKE, RATTLE], ""],
	# The Field Below: still at it
	[Vector2i(51, 44), 18, [PIKE, ARCHER], ""],
	[Vector2i(69, 42), 18, [LEVY, MOURNER, ARCHER], ""],
	[Vector2i(64, 50), 18, [NEST, RATTLE], ""],
	# Patrols
	[Vector2i(20, 54), 18, [PIKE, LEVY], [Vector2i(20, 60), Vector2i(20, 46)]],
	[Vector2i(104, 60), 18, [ARCHER, PIKE], [Vector2i(104, 64), Vector2i(104, 55)]],
	[Vector2i(83, 41), 18, [RATTLE, RATTLE], [Vector2i(80, 41), Vector2i(88, 42)]],
	[Vector2i(86, 94), 18, [RATTLE, MOURNER], [Vector2i(82, 95), Vector2i(90, 91)]],
]
const WAYSTONES: Array[Array] = [
	["barrow_stair", "Mourners' Stair Waystone", Vector2i(67, 95), true],
	["barrow_evenstead", "Evenstead Waystone", Vector2i(55, 79), false],
	["barrow_field", "Field Below Waystone", Vector2i(69, 38), false],
]
const LANDMARKS: Array[Array] = [["evenstead", "Evenstead", Vector2i(62, 76)]]
const REST: Vector2i = Vector2i(68, 78)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(62, 100), "FromHub": Vector2i(62, 100)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(58, 95),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBarrow",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(70, 11),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromBarrow",
		"Return",
		"Waystone: back outside",
		"GoodRoom",
		"The waystone won't answer. Nobody is dismissed until the drum stops."
	],
]
const SEAL_TITLE: String = "The big door"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(59, 29)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(56, 39), Vector2i(66, 40)]

const NPCS: Array[Array] = [
	[
		"Sexton",
		"Head Sexton Ambrose",
		Vector2i(65, 73),
		"head_sexton",
		[
			"Evenstead. We bury both sides, and we don't ask. We did ask, once. It took all day.",
			"One barrow, right down the middle. They were neighbors before, and they are now.",
		]
	],
	["Trader", "Button-Seller Hettie", Vector2i(54, 73), "button_seller", []],
	[
		"BoneSorter",
		"Little Wick",
		Vector2i(72, 75),
		"bone_sorter",
		[
			"I do the hands. There's a left pile and a right pile and a pile I don't look at.",
			"If one falls over and you think that's that, look for a heap. There's always a heap.",
			"The big one hits its drum before the spears come up. So count. One, two, move!",
		]
	],
]
const STASH: Vector2i = Vector2i(50, 76)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(69, 100)

const PLACED: Array[Array] = [
	# Evenstead
	["sexton_hut", Vector2i(50, 71)],
	["sexton_hut", Vector2i(57, 70)],
	["sexton_hut", Vector2i(68, 70)],
	["sexton_hut", Vector2i(74, 72)],
	["sexton_hut", Vector2i(51, 82)],
	["market_stall", Vector2i(53, 70)],
	["ribbon_stone", Vector2i(65, 80)],
	["bier", Vector2i(57, 84)],
	["grave_lamp", Vector2i(59, 74)],
	["grave_lamp", Vector2i(65, 70)],
	["grave_lamp", Vector2i(75, 77)],
	["grave_lamp", Vector2i(47, 78)],
	["grave_lamp", Vector2i(53, 83)],
	# The Mourners' Stair
	["ribbon_stone", Vector2i(55, 97)],
	["barrow_pillar", Vector2i(71, 97)],
	["grave_lamp", Vector2i(59, 101)],
	["grave_lamp", Vector2i(65, 102)],
	# The Red Rows: biers in a line, as they were laid
	["bier", Vector2i(12, 67)],
	["bier", Vector2i(16, 67)],
	["bier", Vector2i(24, 67)],
	["bier", Vector2i(28, 67)],
	["barrow_pillar", Vector2i(9, 75)],
	["barrow_pillar", Vector2i(31, 76)],
	["shield_wall", Vector2i(27, 81)],
	["crossed_spears", Vector2i(23, 82)],
	["grave_lamp", Vector2i(16, 74)],
	["grave_lamp", Vector2i(24, 79)],
	["grave_lamp", Vector2i(9, 68)],
	# The Unsorted Rooms
	["bier", Vector2i(104, 86)],
	["bier", Vector2i(97, 85)],
	["shield_wall", Vector2i(107, 71)],
	["crossed_spears", Vector2i(92, 78)],
	["grave_lamp", Vector2i(101, 74)],
	["grave_lamp", Vector2i(107, 83)],
	["grave_lamp", Vector2i(108, 74)],
	# The Blue Rows
	["bier", Vector2i(93, 38)],
	["bier", Vector2i(97, 38)],
	["bier", Vector2i(108, 38)],
	["bier", Vector2i(112, 38)],
	["barrow_pillar", Vector2i(93, 50)],
	["barrow_pillar", Vector2i(115, 47)],
	["shield_wall", Vector2i(98, 51)],
	["crossed_spears", Vector2i(108, 51)],
	["grave_lamp", Vector2i(101, 40)],
	["grave_lamp", Vector2i(107, 47)],
	["grave_lamp", Vector2i(95, 46)],
	# The Field Below: the battle, as they remember it
	["shield_wall", Vector2i(46, 44)],
	["shield_wall", Vector2i(74, 43)],
	["crossed_spears", Vector2i(55, 42)],
	["crossed_spears", Vector2i(56, 52)],
	["war_drum", Vector2i(70, 52)],
	["ribbon_stone", Vector2i(63, 45)],
	["grave_lamp", Vector2i(57, 48)],
	["grave_lamp", Vector2i(67, 46)],
	["grave_lamp", Vector2i(51, 51)],
	# The lairs
	["war_drum", Vector2i(13, 30)],
	["war_drum", Vector2i(27, 30)],
	["crossed_spears", Vector2i(12, 38)],
	["crossed_spears", Vector2i(28, 39)],
	["grave_lamp", Vector2i(16, 29)],
	["grave_lamp", Vector2i(24, 29)],
	["ribbon_stone", Vector2i(97, 15)],
	["ribbon_stone", Vector2i(111, 15)],
	["bier", Vector2i(96, 22)],
	["bier", Vector2i(112, 22)],
	["grave_lamp", Vector2i(100, 13)],
	["grave_lamp", Vector2i(108, 13)],
	["barrow_pillar", Vector2i(49, 10)],
	["barrow_pillar", Vector2i(66, 10)],
	["war_drum", Vector2i(54, 9)],
	["shield_wall", Vector2i(49, 14)],
	["shield_wall", Vector2i(71, 14)],
	["crossed_spears", Vector2i(55, 20)],
	["crossed_spears", Vector2i(65, 20)],
	["grave_lamp", Vector2i(48, 20)],
	["grave_lamp", Vector2i(72, 20)],
	["grave_lamp", Vector2i(57, 8)],
	["grave_lamp", Vector2i(63, 8)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(18, 26),
	Vector2i(22, 26),
	Vector2i(102, 10),
	Vector2i(106, 10),
	Vector2i(55, 5),
	Vector2i(60, 5),
	Vector2i(65, 5),
]
const SCATTER: Dictionary[String, Array] = {
	"The Red Rows": [["grave_mound", 6], ["helmet_pile", 4], ["candles", 6]],
	"The Unsorted Rooms": [["helmet_pile", 8], ["grave_mound", 5], ["rubble", 4]],
	"The Blue Rows": [["grave_mound", 5], ["helmet_pile", 3], ["candles", 6]],
	"The Field Below": [["helmet_pile", 9], ["grave_mound", 8], ["rubble", 4]],
	"The Mourners' Stair": [["candles", 6], ["rubble", 2]],
	"Evenstead": [["candles", 5], ["grave_mound", 3]],
}
