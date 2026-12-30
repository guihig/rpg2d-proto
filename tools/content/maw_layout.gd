extends RefCounted
## The Greenmaw's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): a
## jungle that eats its ruins, levels 4–16. One landmass shaped like an open mouth
## around a long bay. Same constants as world_layout.gd, which explains them.
## Vinewharf is at (0, 0)–(33, 21) at the tip of the lower jaw.
##
## Regions, along the lower jaw, round the back and out along the upper one: Fernreach
## (4–7), tree ferns and a stepped temple; Blossomdeep (7–10), flowers as tall as trees;
## over the Long Swallow, a river: Drumhollow (10–13), hollow trees that answer; and
## Thunderroot (13–16), pale trees with lightning in them. The mouths of its two
## dungeons are landmarks until those are built.

const SEED: int = 53
const MAP_PATH: String = "res://src/world/overworld/greenmaw_map.tscn"
const TOWN: GDScript = preload("res://tools/content/vinewharf_painter.gd")
const SHOP: String = "res://data/shops/maw_merchant.tres"
const FORGE: String = "res://data/crafting/maw_forge.tres"
const CAULDRON: String = "res://data/crafting/maw_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/maw_workbench.tres"
const GROUND: String = "Jungle"
const GROUND_ROW: int = 200
const PLATEAU: int = 204
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const BLOOM_ROW: int = 201
const MOULD_ROW: int = 202
const THUNDER_ROW: int = 203
const THUNDER_PLATEAU_ROW: int = 206
const BLOOM_PLATEAU_ROW: int = 207
const MOULD_PLATEAU_ROW: int = 208
const BOG_ROW: int = 37
const WATER_ROW: int = 24

const KAPOK: StringName = &"kapok"
const TREEFERN: StringName = &"treefern"
const BLOOMTREE: StringName = &"bloomtree"
const DRUMTREE: StringName = &"drumtree"
const SPARKTREE: StringName = &"sparktree"
const MOSSPILLAR: StringName = &"mosspillar"
const FERNBUSH: StringName = &"fernbush"
const BIGBLOOM: StringName = &"bigbloom"
const MOSSROCK: StringName = &"mossrock"
const IDOL: StringName = &"idol"
const PUFFCAP: StringName = &"puffcap"
const ROOT: StringName = &"root"
const SPARKSTONE: StringName = &"sparkstone"
const LOG: StringName = &"log"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const FERN_STYLE: Dictionary = {
	"trees": [[KAPOK, 3.0], [TREEFERN, 4.0]],
	"tree_base": 0.09,
	"tree_grove": 0.62,
	"tree_edge": 0.5,
	"clutter": [[FERNBUSH, 0.045], [MOSSROCK, 0.006], [LOG, 0.003]],
	"decor": [[&"fronds", 0.14], [&"tall_grass", 0.03], [&"orchid", 0.03]],
	"water_decor": [[&"padbloom", 0.05], [&"lilies", 0.05]],
}
const BLOOM_STYLE: Dictionary = {
	"trees": [[BLOOMTREE, 5.0], [TREEFERN, 1.0], [KAPOK, 0.6]],
	"tree_base": 0.05,
	"tree_grove": 0.44,
	"tree_edge": 0.3,
	"clutter": [[BIGBLOOM, 0.028], [FERNBUSH, 0.01]],
	"decor": [[&"petals", 0.12], [&"orchid", 0.09], [&"fronds", 0.03]],
	"water_decor": [[&"padbloom", 0.12]],
	"grass_row": BLOOM_ROW,
	"plateau_row": BLOOM_PLATEAU_ROW,
	"water_row": WATER_ROW,
	"pools": 0.33,
	"pool_grain": 0.9,
}
const DRUM_STYLE: Dictionary = {
	"trees": [[DRUMTREE, 5.0], [KAPOK, 1.0], [MOSSPILLAR, 0.8]],
	"tree_base": 0.075,
	"tree_grove": 0.55,
	"tree_edge": 0.4,
	"clutter": [[ROOT, 0.014], [PUFFCAP, 0.008], [MOSSROCK, 0.006], [IDOL, 0.0015]],
	"decor": [[&"leafmould", 0.1], [&"fronds", 0.05], [&"spores", 0.04]],
	"water_decor": [[&"lilies", 0.06]],
	"grass_row": MOULD_ROW,
	"plateau_row": MOULD_PLATEAU_ROW,
	"water_row": BOG_ROW,
	"pools": 0.27,
	"pool_grain": 0.9,
}
const THUNDER_STYLE: Dictionary = {
	"trees": [[SPARKTREE, 5.0], [MOSSPILLAR, 1.4]],
	"tree_base": 0.02,
	"tree_grove": 0.26,
	"tree_edge": 0.26,
	"clutter": [[SPARKSTONE, 0.014], [PUFFCAP, 0.006], [ROOT, 0.004]],
	"decor": [[&"bluegrass", 0.1], [&"sparks", 0.03], [&"spores", 0.03]],
	"grass_row": THUNDER_ROW,
	"plateau_row": THUNDER_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"vinewharf",
		"name": "Vinewharf",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"fernreach",
		"name": "Fernreach",
		"hearts": [Vector3(28, 18, 42), Vector3(76, 14, 40), Vector3(96, 44, 26)],
		"label": Vector2i(60, 30),
		"levels": Vector2i(4, 7),
		"tint": Color(0.92, 0.98, 0.9),
		"style": FERN_STYLE,
	},
	{
		"id": &"blossomdeep",
		"name": "Blossomdeep",
		"hearts": [Vector3(176, 18, 44), Vector3(200, -20, 34), Vector3(150, -18, 28)],
		"label": Vector2i(178, 32),
		"levels": Vector2i(7, 10),
		"tint": Color(1.0, 0.95, 0.96),
		"style": BLOOM_STYLE,
	},
	{
		"id": &"drumhollow",
		"name": "Drumhollow",
		"hearts": [Vector3(180, -100, 44), Vector3(206, -86, 32), Vector3(148, -104, 28)],
		"label": Vector2i(184, -122),
		"levels": Vector2i(10, 13),
		"tint": Color(0.84, 0.86, 0.84),
		"fog": 0.3,
		"style": DRUM_STYLE,
	},
	{
		"id": &"thunderroot",
		"name": "Thunderroot",
		"hearts": [Vector3(34, -96, 44), Vector3(4, -92, 34), Vector3(82, -98, 36)],
		"label": Vector2i(50, -118),
		"levels": Vector2i(13, 16),
		"tint": Color(0.76, 0.82, 0.98),
		"fog": 0.35,
		"style": THUNDER_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-40, -148, 288, 224)
const COAST: PackedVector2Array = [
	Vector2(-5, -4),
	Vector2(-13, -14),
	Vector2(-2, -25),
	Vector2(20, -21),
	Vector2(42, -28),
	Vector2(66, -23),
	Vector2(88, -29),
	Vector2(106, -36),
	Vector2(119, -48),
	Vector2(110, -60),
	Vector2(90, -58),
	Vector2(70, -65),
	Vector2(48, -58),
	Vector2(26, -63),
	Vector2(4, -56),
	Vector2(-14, -64),
	Vector2(-25, -82),
	Vector2(-20, -104),
	Vector2(-7, -122),
	Vector2(18, -131),
	Vector2(42, -126),
	Vector2(66, -137),
	Vector2(92, -129),
	Vector2(118, -138),
	Vector2(146, -131),
	Vector2(172, -139),
	Vector2(200, -129),
	Vector2(222, -111),
	Vector2(231, -88),
	Vector2(222, -64),
	Vector2(233, -40),
	Vector2(228, -14),
	Vector2(237, 12),
	Vector2(226, 38),
	Vector2(206, 56),
	Vector2(180, 52),
	Vector2(156, 64),
	Vector2(130, 58),
	Vector2(106, 66),
	Vector2(82, 58),
	Vector2(56, 66),
	Vector2(30, 58),
	Vector2(8, 62),
	Vector2(-10, 46),
	Vector2(-5, 24),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Crumbs in the bay.
	[Vector2(-10, -42), Vector2(6, 4)],
	[Vector2(34, -42), Vector2(7, 4)],
	[Vector2(74, -44), Vector2(5, 3)],
	[Vector2(-30, 30), Vector2(5, 4)],
	[Vector2(-32, -118), Vector2(4, 3)],
]
const RANGES: Array[Dictionary] = [
	# Fernreach: steps the jungle has covered.
	{"points": [Vector2(24, -12), Vector2(36, -16), Vector2(46, -14)], "width": 7.0},
	{"points": [Vector2(20, 40), Vector2(30, 44), Vector2(40, 42)], "width": 8.0},
	{"points": [Vector2(56, 48), Vector2(66, 52)], "width": 7.0},
	{"points": [Vector2(76, -14), Vector2(88, -16)], "width": 7.0},
	{"points": [Vector2(106, 18), Vector2(114, 24), Vector2(114, 34)], "width": 7.0},
	# Blossomdeep.
	{"points": [Vector2(132, -14), Vector2(140, -20)], "width": 7.0},
	{"points": [Vector2(146, 42), Vector2(158, 46), Vector2(168, 42)], "width": 8.0},
	{"points": [Vector2(210, -36), Vector2(220, -30)], "width": 8.0},
	{"points": [Vector2(190, 38), Vector2(200, 42)], "width": 7.0},
	# Drumhollow.
	{"points": [Vector2(134, -118), Vector2(146, -122), Vector2(158, -118)], "width": 8.0},
	{"points": [Vector2(180, -128), Vector2(192, -122)], "width": 8.0},
	{"points": [Vector2(210, -76), Vector2(220, -82)], "width": 8.0},
	{"points": [Vector2(136, -72), Vector2(146, -70)], "width": 7.0},
	{"points": [Vector2(180, -76), Vector2(190, -74)], "width": 6.0},
	# Thunderroot: broken terraces.
	{"points": [Vector2(-14, -88), Vector2(-10, -98), Vector2(-4, -106)], "width": 8.0},
	{"points": [Vector2(14, -120), Vector2(26, -122), Vector2(38, -118)], "width": 9.0},
	{"points": [Vector2(58, -124), Vector2(70, -126), Vector2(80, -120)], "width": 9.0},
	{"points": [Vector2(18, -72), Vector2(30, -72)], "width": 7.0},
	{"points": [Vector2(60, -74), Vector2(72, -76)], "width": 7.0},
	{"points": [Vector2(98, -76), Vector2(106, -72)], "width": 7.0},
	{"points": [Vector2(98, -122), Vector2(108, -120)], "width": 8.0},
]
const PATHS: Array[Dictionary] = [
	# From the plot for sale to the road.
	{"points": [Vector2(40.5, 7), Vector2(41, 12)], "width": 1.4},
	# The Root Road: the town -> Fiddlehead -> Petalfold.
	{
		"points":
		[
			Vector2(34, 11),
			Vector2(48, 13),
			Vector2(62, 7),
			Vector2(80, 5),
			Vector2(98, 8),
			Vector2(116, 4),
			Vector2(134, 8),
			Vector2(148, 18),
			Vector2(160, 20),
		],
		"width": 2.2,
	},
	# North along the bay and round.
	{
		"points":
		[Vector2(17, -1), Vector2(16, -12), Vector2(34, -7), Vector2(54, -14), Vector2(62, 7)],
		"width": 1.8,
	},
	# South to the Green Stair.
	{
		"points":
		[
			Vector2(17, 22),
			Vector2(14, 34),
			Vector2(34, 32),
			Vector2(56, 36),
			Vector2(76, 44),
			Vector2(86, 43),
		],
		"width": 1.8,
	},
	{"points": [Vector2(86, 43), Vector2(97, 42), Vector2(99, 26), Vector2(98, 8)], "width": 1.6},
	# Blossomdeep: Petalfold -> the Great Corolla -> the Honeyed Door.
	{
		"points": [Vector2(160, 20), Vector2(176, 10), Vector2(188, -4), Vector2(200, -6)],
		"width": 1.9,
	},
	{
		"points": [Vector2(200, -6), Vector2(214, 4), Vector2(218, 18), Vector2(210, 26)],
		"width": 1.7,
	},
	{"points": [Vector2(210, 26), Vector2(190, 28), Vector2(160, 20)], "width": 1.6},
	# Over the Long Swallow to Softstep.
	{
		"points":
		[
			Vector2(160, 20),
			Vector2(158, 2),
			Vector2(164, -16),
			Vector2(168, -34),
			Vector2(168, -54),
			Vector2(168, -72),
			Vector2(162, -86),
		],
		"width": 1.9,
	},
	# Drumhollow: Softstep -> the Talking Ground.
	{
		"points": [Vector2(162, -86), Vector2(178, -92), Vector2(190, -102), Vector2(202, -104)],
		"width": 1.8,
	},
	{
		"points": [Vector2(202, -104), Vector2(212, -94), Vector2(200, -80), Vector2(178, -84)],
		"width": 1.5,
	},
	# West to Rodwatch.
	{
		"points":
		[
			Vector2(162, -86),
			Vector2(146, -92),
			Vector2(128, -100),
			Vector2(110, -98),
			Vector2(90, -94),
		],
		"width": 1.8,
	},
	# Thunderroot: Rodwatch -> the Struck Giant -> the Rootvault.
	{
		"points": [Vector2(90, -94), Vector2(70, -98), Vector2(50, -104), Vector2(32, -99)],
		"width": 1.8,
	},
	{"points": [Vector2(32, -99), Vector2(14, -96), Vector2(0, -84)], "width": 1.7},
	{
		"points":
		[
			Vector2(90, -94),
			Vector2(84, -82),
			Vector2(66, -86),
			Vector2(46, -78),
			Vector2(26, -84),
			Vector2(0, -84),
		],
		"width": 1.5,
	},
]
## The quay, the bridge over the Long Swallow and a jetty into the bay.
const PIERS: Array[Rect2i] = [
	Rect2i(-22, 9, 33, 3),
	Rect2i(167, -66, 3, 20),
	Rect2i(52, -34, 3, 18),
]
const FERRIES: Array[Dictionary] = [
	{
		"name": "Ferry",
		"cell": Vector2i(-15, 9),
		"title": "The Second Helping",
	},
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 7), &"ship_leaf"],
	# Vinewharf.
	[Vector2i(5, 6), &"house_stilt"],
	[Vector2i(12, 4), &"house_leaf"],
	[Vector2i(23, 4), &"house_stilt"],
	[Vector2i(30, 6), &"house_leaf"],
	[Vector2i(4, 19), &"house_leaf"],
	[Vector2i(11, 20), &"house_stilt"],
	[Vector2i(23, 20), &"house_leaf"],
	[Vector2i(30, 18), &"house_stilt"],
	[Vector2i(12, 8), &"stall_fruit"],
	[Vector2i(19, 9), &"great_drum"],
	# Fiddlehead, under the ferns.
	[Vector2i(56, 1), &"house_stilt"],
	[Vector2i(67, 1), &"house_leaf"],
	[Vector2i(73, 9), &"stall_fruit"],
	# The Green Stair.
	[Vector2i(86, 40), &"stair_ruin"],
	# Petalfold, in the flowers.
	[Vector2i(153, 14), &"house_leaf"],
	[Vector2i(167, 11), &"house_leaf"],
	[Vector2i(150, 26), &"house_stilt"],
	[Vector2i(166, 26), &"stall_fruit"],
	# The Great Corolla.
	[Vector2i(202, -10), &"great_corolla"],
	# Softstep, where nobody raises their voice.
	[Vector2i(153, -95), &"house_stilt"],
	[Vector2i(169, -92), &"house_leaf"],
	# The Talking Ground: three drums and those who carved them.
	[Vector2i(198, -109), &"great_drum"],
	[Vector2i(206, -109), &"great_drum"],
	[Vector2i(194, -106), &"mask_totem"],
	[Vector2i(210, -106), &"mask_totem"],
	[Vector2i(173, -72), &"mask_totem"],
	[Vector2i(163, -72), &"mask_totem"],
	# Rodwatch.
	[Vector2i(84, -100), &"house_stilt"],
	[Vector2i(96, -101), &"house_stilt"],
	# The Struck Giant.
	[Vector2i(32, -103), &"struck_giant"],
]
const PONDS: Array[Array] = [
	[Vector2(46, 24), Vector2(6, 4)],
	[Vector2(84, 24), Vector2(6, 4)],
	[Vector2(68, -6), Vector2(5, 4)],
	[Vector2(184, 20), Vector2(5, 3)],
	[Vector2(182, -30), Vector2(6, 4)],
	[Vector2(192, -90), Vector2(5, 3)],
]
const CREEKS: Array[Dictionary] = [
	# The Long Swallow, from the sea in the east down the throat into the bay.
	{
		"points":
		[
			Vector2(230, -58),
			Vector2(208, -54),
			Vector2(188, -60),
			Vector2(168, -56),
			Vector2(146, -52),
			Vector2(128, -56),
			Vector2(112, -50),
		],
		"width": 5.0
	},
]
const FIELDS: Array[Dictionary] = [
	{"rect": Rect2i(54, 12, 9, 5), "gap": [Vector2i(58, 12), Vector2i(59, 12)]},
]
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(37, -2)
const OUTCROPS: Array[Array] = [
	[Vector2(4, 40), Vector2(4, 3)],
	[Vector2(55, 2), Vector2(3.5, 3)],
	[Vector2(98, 54), Vector2(4, 3)],
	[Vector2(126, 32), Vector2(4, 3.5)],
	[Vector2(142, 2), Vector2(3.5, 3)],
	[Vector2(178, -14), Vector2(4, 3)],
	[Vector2(222, -8), Vector2(4, 3)],
	[Vector2(196, 14), Vector2(3.5, 3)],
	[Vector2(150, -80), Vector2(3.5, 3)],
	[Vector2(176, -108), Vector2(4, 3)],
	[Vector2(212, -118), Vector2(4, 3)],
	[Vector2(124, -84), Vector2(4, 3)],
	[Vector2(10, -106), Vector2(3.5, 3)],
	[Vector2(56, -92), Vector2(4, 3)],
	[Vector2(76, -108), Vector2(4, 3)],
	[Vector2(-8, -72), Vector2(4, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(37, 8), Vector2i(20, -3), Vector2i(20, 25), Vector2i(164, 22), Vector2i(165, -82)
]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "HiveEntrance",
		"cell": Vector2i(210, 24),
		"scene": "res://src/world/dungeons/hive.tscn",
		"spawn": "FromHub",
		"outside": "FromHive",
		"title": "Honeyed Door",
		"cave": &"cave_hive",
	},
	{
		"name": "VaultEntrance",
		"cell": Vector2i(0, -86),
		"scene": "res://src/world/dungeons/vault.tscn",
		"spawn": "FromHub",
		"outside": "FromVault",
		"title": "Rootvault",
		"cave": &"cave_vault",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"vinewharf", "cell": Vector2i(21, 14), "title": "Vinewharf Waystone", "known": true},
	{"id": &"fiddlehead", "cell": Vector2i(64, 10), "title": "Fiddlehead Waystone"},
	{"id": &"green_stair", "cell": Vector2i(77, 41), "title": "Green Stair Waystone"},
	{"id": &"petalfold", "cell": Vector2i(163, 17), "title": "Petalfold Waystone"},
	{"id": &"great_corolla", "cell": Vector2i(196, -9), "title": "Corolla Waystone"},
	{"id": &"softstep", "cell": Vector2i(166, -84), "title": "Softstep Waystone"},
	{"id": &"talking_ground", "cell": Vector2i(204, -101), "title": "Talking Ground Waystone"},
	{"id": &"rodwatch", "cell": Vector2i(93, -91), "title": "Rodwatch Waystone"},
	{"id": &"struck_giant", "cell": Vector2i(38, -98), "title": "Struck Giant Waystone"},
	{"id": &"the_rootvault", "cell": Vector2i(5, -81), "title": "Rootvault Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"vinewharf_quay", "cell": Vector2i(2, 10), "title": "Vinewharf"},
	{"id": &"fiddlehead", "cell": Vector2i(61, 7), "title": "Fiddlehead"},
	{"id": &"green_stair", "cell": Vector2i(86, 43), "title": "The Green Stair"},
	{"id": &"petalfold", "cell": Vector2i(160, 20), "title": "Petalfold"},
	{"id": &"great_corolla", "cell": Vector2i(202, -7), "title": "The Great Corolla"},
	{"id": &"honeyed_door", "cell": Vector2i(210, 26), "title": "Honeyed Door"},
	{"id": &"softstep", "cell": Vector2i(162, -86), "title": "Softstep"},
	{"id": &"talking_ground", "cell": Vector2i(202, -104), "title": "The Talking Ground"},
	{"id": &"rodwatch", "cell": Vector2i(90, -94), "title": "Rodwatch"},
	{"id": &"struck_giant", "cell": Vector2i(32, -99), "title": "The Struck Giant"},
	{"id": &"the_rootvault", "cell": Vector2i(0, -84), "title": "Rootvault"},
]
const PROPS: Array[Array] = [
	# Vinewharf: ferns by the market place, an idol nobody dares to move.
	[Vector2i(2, 15), TREEFERN],
	[Vector2i(27, 15), KAPOK],
	[Vector2i(32, 21), TREEFERN],
	[Vector2i(27, 6), FERNBUSH],
	[Vector2i(8, 16), IDOL],
	[Vector2i(13, 14), CAMPFIRE],
	[Vector2i(11, 15), LOG],
	# Fiddlehead.
	[Vector2i(66, 5), CAMPFIRE],
	[Vector2i(68, 4), LOG],
	# The Green Stair's columns and faces.
	[Vector2i(78, 48), MOSSPILLAR],
	[Vector2i(94, 47), MOSSPILLAR],
	[Vector2i(82, 47), IDOL],
	[Vector2i(90, 47), IDOL],
	# Petalfold.
	[Vector2i(158, 25), CAMPFIRE],
	[Vector2i(156, 25), LOG],
	[Vector2i(171, 15), BIGBLOOM],
	[Vector2i(146, 22), BIGBLOOM],
	# The Great Corolla, and the small ones that copy it.
	[Vector2i(194, -4), BIGBLOOM],
	[Vector2i(207, -3), BIGBLOOM],
	[Vector2i(210, -8), BLOOMTREE],
	[Vector2i(193, -11), BLOOMTREE],
	# The Honeyed Door: flowers on both sides of a warm hole in the hill.
	[Vector2i(202, 26), BLOOMTREE],
	[Vector2i(221, 27), BLOOMTREE],
	[Vector2i(204, 30), BIGBLOOM],
	[Vector2i(216, 28), BIGBLOOM],
	[Vector2i(211, 33), BIGBLOOM],
	# Softstep.
	[Vector2i(159, -82), CAMPFIRE],
	[Vector2i(157, -82), LOG],
	# The Talking Ground.
	[Vector2i(196, -100), IDOL],
	[Vector2i(209, -100), IDOL],
	# Rodwatch: iron rods in the ground, and stones that hum.
	[Vector2i(87, -90), CAMPFIRE],
	[Vector2i(85, -90), LOG],
	[Vector2i(100, -95), SPARKSTONE],
	[Vector2i(79, -100), SPARKSTONE],
	# The Struck Giant.
	[Vector2i(24, -96), SPARKSTONE],
	[Vector2i(41, -101), SPARKSTONE],
	[Vector2i(27, -92), PUFFCAP],
	# The Rootvault: roots over a hole that breathes sparks.
	[Vector2i(-8, -83), MOSSPILLAR],
	[Vector2i(8, -83), MOSSPILLAR],
	[Vector2i(-7, -78), ROOT],
	[Vector2i(3, -78), SPARKSTONE],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const SPARK: Color = Color(0.5, 0.82, 1.0)
const LIGHTS: Array[Array] = [
	[Vector2i(13, 14), 80, FIRE],
	[Vector2i(5, 6), 56, WINDOW],
	[Vector2i(12, 5), 56, WINDOW],
	[Vector2i(23, 4), 56, WINDOW],
	[Vector2i(30, 7), 56, WINDOW],
	[Vector2i(11, 20), 56, WINDOW],
	[Vector2i(23, 21), 56, WINDOW],
	[Vector2i(-2, 8), 64, WINDOW],
	[Vector2i(-20, 8), 64, WINDOW],
	[Vector2i(66, 5), 80, FIRE],
	[Vector2i(86, 34), 64, WINDOW],
	[Vector2i(158, 25), 80, FIRE],
	[Vector2i(153, 15), 56, WINDOW],
	[Vector2i(202, -11), 90, Color(1.0, 0.72, 0.8)],
	[Vector2i(210, 27), 80, Color(1.0, 0.8, 0.4)],
	[Vector2i(159, -82), 80, FIRE],
	[Vector2i(202, -108), 72, FIRE],
	[Vector2i(87, -90), 80, FIRE],
	[Vector2i(32, -105), 130, SPARK],
	[Vector2i(0, -84), 84, SPARK],
]
const RESTS: Array[Vector2i] = [
	Vector2i(13, 14), Vector2i(66, 5), Vector2i(158, 25), Vector2i(159, -82), Vector2i(87, -90)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_herring", "sea", 3, Rect2i(-24, -26, 60, 60)],
	[&"fish_snapleaf", "fresh", 2, Rect2i(38, 16, 18, 16)],
	[&"fish_snapleaf", "fresh", 2, Rect2i(76, 16, 18, 16)],
	[&"fish_snapleaf", "fresh", 1, Rect2i(60, -16, 18, 18)],
	[&"fish_snapleaf", "fresh", 2, Rect2i(130, -40, 100, 90)],
	[&"fish_glasscat", "fresh", 3, Rect2i(120, -64, 104, 20)],
	[&"fish_glasscat", "bog", 3, Rect2i(124, -134, 104, 70)],
	[&"fish_cod", "sea", 3, Rect2i(-30, -134, 80, 80)],
]
const GATHER: Array[Array] = [
	# Fernreach: fiddleheads, and iron where the old steps broke.
	[Vector2i(43, 16), &"fiddlehead"],
	[Vector2i(26, -7), &"fiddlehead"],
	[Vector2i(6, 32), &"fiddlehead"],
	[Vector2i(24, 34), &"fiddlehead"],
	[Vector2i(50, 32), &"fiddlehead"],
	[Vector2i(70, 16), &"fiddlehead"],
	[Vector2i(90, 12), &"fiddlehead"],
	[Vector2i(92, 34), &"fiddlehead"],
	[Vector2i(74, 50), &"fiddlehead"],
	[Vector2i(36, -11), &"iron_vein"],
	[Vector2i(30, 49), &"iron_vein"],
	[Vector2i(62, 45), &"iron_vein"],
	[Vector2i(82, -10), &"coal_vein"],
	[Vector2i(110, 30), &"coal_vein"],
	[Vector2i(4, 44), &"iron_vein"],
	[Vector2i(44, 8), &"coal_vein"],
	# Blossomdeep: cups of nectar; black glass under the roots.
	[Vector2i(146, 12), &"nectarcup"],
	[Vector2i(174, 16), &"nectarcup"],
	[Vector2i(190, -10), &"nectarcup"],
	[Vector2i(208, 10), &"nectarcup"],
	[Vector2i(186, 32), &"nectarcup"],
	[Vector2i(160, -8), &"nectarcup"],
	[Vector2i(218, -16), &"nectarcup"],
	[Vector2i(162, 38), &"nectarcup"],
	[Vector2i(126, 38), &"coal_vein"],
	[Vector2i(158, 51), &"obsidian_vein"],
	[Vector2i(138, -9), &"obsidian_vein"],
	[Vector2i(214, -27), &"obsidian_vein"],
	[Vector2i(178, -9), &"coal_vein"],
	[Vector2i(196, 47), &"obsidian_vein"],
	# Drumhollow: hushcaps on the leaf mould; amber runs in the old trees' roots.
	[Vector2i(152, -84), &"hushcap"],
	[Vector2i(174, -88), &"hushcap"],
	[Vector2i(188, -98), &"hushcap"],
	[Vector2i(206, -96), &"hushcap"],
	[Vector2i(160, -100), &"hushcap"],
	[Vector2i(140, -98), &"hushcap"],
	[Vector2i(194, -114), &"hushcap"],
	[Vector2i(146, -114), &"amber_vein"],
	[Vector2i(186, -121), &"amber_vein"],
	[Vector2i(215, -73), &"amber_vein"],
	[Vector2i(150, -75), &"obsidian_vein"],
	[Vector2i(176, -103), &"amber_vein"],
	[Vector2i(212, -113), &"amber_vein"],
	# Thunderroot: glowing roots, and red gold the lightning melted out.
	[Vector2i(76, -92), &"stormroot"],
	[Vector2i(60, -98), &"stormroot"],
	[Vector2i(44, -92), &"stormroot"],
	[Vector2i(20, -90), &"stormroot"],
	[Vector2i(6, -96), &"stormroot"],
	[Vector2i(44, -110), &"stormroot"],
	[Vector2i(104, -104), &"stormroot"],
	[Vector2i(26, -113), &"red_gold_vein"],
	[Vector2i(70, -117), &"red_gold_vein"],
	[Vector2i(-4, -101), &"red_gold_vein"],
	[Vector2i(66, -70), &"red_gold_vein"],
	[Vector2i(24, -67), &"red_gold_vein"],
	[Vector2i(102, -70), &"amber_vein"],
	[Vector2i(103, -115), &"red_gold_vein"],
]

const CAMPS: Array[Dictionary] = [
	# Fernreach (4–7).
	{"cell": Vector2i(44, 18), "members": [&"mudsnout"], "level": 4},
	{"cell": Vector2i(28, -18), "members": [&"mudsnout", &"mudsnout"], "level": 4},
	{"cell": Vector2i(6, 28), "members": [&"dartling"], "level": 4},
	{"cell": Vector2i(8, 52), "members": [&"mudsnout", &"mudsnout"], "level": 5},
	{"cell": Vector2i(30, 26), "members": [&"dartling", &"dartling"], "level": 5},
	{"cell": Vector2i(44, -20), "members": [&"dartling", &"mudsnout"], "level": 5},
	{"cell": Vector2i(48, 46), "members": [&"mudsnout", &"dartling"], "level": 5},
	{"cell": Vector2i(74, -4), "members": [&"dartling", &"dartling"], "level": 5},
	{"cell": Vector2i(72, 28), "members": [&"snapfern", &"mudsnout"], "level": 6},
	{"cell": Vector2i(30, 52), "members": [&"snapfern", &"snapfern"], "level": 6},
	{"cell": Vector2i(96, -10), "members": [&"snapfern", &"dartling"], "level": 6},
	{"cell": Vector2i(66, 38), "members": [&"snapfern", &"snapfern"], "level": 6},
	{"cell": Vector2i(102, 40), "members": [&"snapfern", &"dartling", &"dartling"], "level": 7},
	{"cell": Vector2i(88, 52), "members": [&"snapfern", &"mudsnout", &"mudsnout"], "level": 7},
	{"cell": Vector2i(116, 14), "members": [&"snapfern", &"snapfern"], "level": 7},
	# Blossomdeep (7–10).
	{"cell": Vector2i(130, 18), "members": [&"honeyguard"], "level": 7},
	{
		"cell": Vector2i(142, -8),
		"members": [&"honeyguard", &"honeyguard", &"honeyguard"],
		"level": 7
	},
	{"cell": Vector2i(136, 46), "members": [&"petalmoth", &"honeyguard"], "level": 8},
	{"cell": Vector2i(178, 2), "members": [&"petalmoth", &"petalmoth", &"petalmoth"], "level": 8},
	{"cell": Vector2i(156, -26), "members": [&"petalmoth", &"honeyguard"], "level": 8},
	{
		"cell": Vector2i(176, 38),
		"members": [&"honeyguard", &"honeyguard", &"honeyguard"],
		"level": 8
	},
	{"cell": Vector2i(184, -18), "members": [&"rosemantis"], "level": 9},
	{"cell": Vector2i(206, 34), "members": [&"rosemantis", &"honeyguard"], "level": 9},
	{"cell": Vector2i(224, 10), "members": [&"petalmoth", &"rosemantis", &"petalmoth"], "level": 9},
	{"cell": Vector2i(200, -30), "members": [&"rosemantis", &"rosemantis"], "level": 9},
	{
		"cell": Vector2i(222, -22),
		"members": [&"petalmoth", &"honeyguard", &"honeyguard"],
		"level": 10
	},
	{
		"cell": Vector2i(192, 48),
		"members": [&"rosemantis", &"petalmoth", &"rosemantis"],
		"level": 10
	},
	{"cell": Vector2i(222, 26), "members": [&"rosemantis", &"rosemantis"], "level": 10},
	# Drumhollow (10–13).
	{"cell": Vector2i(178, -66), "members": [&"maskling", &"maskling"], "level": 10},
	{"cell": Vector2i(156, -72), "members": [&"maskling", &"maskling"], "level": 10},
	{"cell": Vector2i(142, -84), "members": [&"maskling", &"drumhand"], "level": 11},
	{"cell": Vector2i(172, -98), "members": [&"drumhand", &"maskling"], "level": 11},
	{"cell": Vector2i(204, -72), "members": [&"idolcat"], "level": 11},
	{"cell": Vector2i(152, -108), "members": [&"drumhand", &"maskling", &"maskling"], "level": 12},
	{"cell": Vector2i(220, -92), "members": [&"idolcat", &"maskling"], "level": 12},
	{"cell": Vector2i(172, -118), "members": [&"idolcat", &"drumhand"], "level": 12},
	{"cell": Vector2i(202, -118), "members": [&"idolcat", &"idolcat"], "level": 13},
	{"cell": Vector2i(130, -112), "members": [&"drumhand", &"idolcat", &"maskling"], "level": 13},
	# Thunderroot (13–16).
	{
		"cell": Vector2i(116, -112),
		"members": [&"stormquill", &"stormquill", &"stormquill"],
		"level": 13
	},
	{"cell": Vector2i(100, -84), "members": [&"stormquill"], "level": 13},
	{
		"cell": Vector2i(110, -88),
		"members": [&"stormquill", &"idolcat", &"stormquill"],
		"level": 13
	},
	{
		"cell": Vector2i(76, -84),
		"members": [&"stormquill", &"stormquill", &"stormquill"],
		"level": 14
	},
	{"cell": Vector2i(88, -108), "members": [&"sparktoad"], "level": 14},
	{
		"cell": Vector2i(60, -108),
		"members": [&"sparktoad", &"stormquill", &"sparktoad"],
		"level": 14
	},
	{
		"cell": Vector2i(48, -68),
		"members": [&"stormquill", &"stormquill", &"stormquill"],
		"level": 14
	},
	{"cell": Vector2i(38, -84), "members": [&"sparktoad", &"sparktoad", &"sparktoad"], "level": 15},
	{"cell": Vector2i(48, -118), "members": [&"rootwarden"], "level": 15},
	{
		"cell": Vector2i(20, -104),
		"members": [&"stormquill", &"sparktoad", &"stormquill"],
		"level": 15
	},
	{
		"cell": Vector2i(6, -114),
		"members": [&"rootwarden", &"stormquill", &"rootwarden"],
		"level": 15
	},
	{"cell": Vector2i(4, -66), "members": [&"sparktoad", &"stormquill", &"sparktoad"], "level": 15},
	{
		"cell": Vector2i(-14, -76),
		"members": [&"rootwarden", &"sparktoad", &"rootwarden"],
		"level": 16
	},
	# Out at night only.
	{"cell": Vector2i(54, 22), "members": [&"dartling", &"dartling"], "level": 6, "night": true},
	{"cell": Vector2i(168, 0), "members": [&"petalmoth", &"petalmoth"], "level": 9, "night": true},
	{"cell": Vector2i(186, -84), "members": [&"drumhand", &"drumhand"], "level": 12, "night": true},
	{
		"cell": Vector2i(66, -92),
		"members": [&"sparktoad", &"stormquill"],
		"level": 15,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(90, 6),
		"route": [Vector2i(84, 6), Vector2i(98, 8), Vector2i(110, 5)],
		"members": [&"dartling", &"mudsnout"],
		"level": 6
	},
	{
		"cell": Vector2i(168, -30),
		"route": [Vector2i(163, -14), Vector2i(168, -30), Vector2i(168, -42)],
		"members": [&"honeyguard", &"rosemantis"],
		"level": 9
	},
	{
		"cell": Vector2i(182, -95),
		"route": [Vector2i(176, -91), Vector2i(188, -100)],
		"members": [&"maskling", &"maskling"],
		"level": 11
	},
	{
		"cell": Vector2i(128, -100),
		"route": [Vector2i(140, -95), Vector2i(128, -100), Vector2i(114, -98)],
		"members": [&"maskling", &"drumhand"],
		"level": 12
	},
	{
		"cell": Vector2i(56, -102),
		"route": [Vector2i(70, -98), Vector2i(48, -104)],
		"members": [&"stormquill", &"sparktoad"],
		"level": 15
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"mudsnout": "res://src/entities/enemies/mudsnout.tscn",
	&"dartling": "res://src/entities/enemies/dartling.tscn",
	&"snapfern": "res://src/entities/enemies/snapfern.tscn",
	&"petalmoth": "res://src/entities/enemies/petalmoth.tscn",
	&"honeyguard": "res://src/entities/enemies/honeyguard.tscn",
	&"rosemantis": "res://src/entities/enemies/rosemantis.tscn",
	&"maskling": "res://src/entities/enemies/maskling.tscn",
	&"drumhand": "res://src/entities/enemies/drumhand.tscn",
	&"idolcat": "res://src/entities/enemies/idolcat.tscn",
	&"stormquill": "res://src/entities/enemies/stormquill.tscn",
	&"sparktoad": "res://src/entities/enemies/sparktoad.tscn",
	&"rootwarden": "res://src/entities/enemies/rootwarden.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(14, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(-13, 10),
	"FromHive": Vector2(210, 27),
	"FromVault": Vector2(0, -83),
}
const PLAYER_START: Vector2 = Vector2(232, 184)
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(200, 136),
		"display": "Tansy Oarleaf",
		"row": 62,
		"prompt": "Trade"
	},
	{
		"name": "Harbormother",
		"pos": Vector2(328, 184),
		"display": "Harbormother Oyelle",
		"row": 63,
		"flip": true,
		"lines":
		[
			"Vinewharf. We cut the vines back every morning, and they are home by supper.",
			"Take the Root Road east to Fiddlehead. If the road moves, let it finish.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Korrin Dewhammer",
		"row": 64,
		"flip": true,
		"lines":
		[
			"Everything rusts here but the red gold. So we wait, and we dream of red gold.",
			"There's iron where the old steps broke. Better things on the upper jaw.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(408, 152),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(344, 104),
		"display": "Papo Softhide",
		"row": 65,
		"lines":
		[
			"Mudsnouts are all skin and no manners. I only want the one.",
			"And if you meet a cat made of stone: no, I can't tan that. Everyone asks.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(360, 104),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(120, 216),
		"display": "Mirelle Sapwell",
		"row": 66,
		"lines":
		[
			"Fiddleheads by the road, nectar in the flowers, hushcaps where it's quiet.",
			"Stormroot will ring your teeth. Pick it with a wooden spoon.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(136, 216),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "StashChest",
		"pos": Vector2(312, 232),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	# Fiddlehead, in Fernreach.
	{
		"name": "Fernkeeper",
		"pos": Vector2(1000, 88),
		"display": "Fernkeeper Idris",
		"row": 67,
		"lines":
		[
			"A fern doesn't grow. It unrolls. It was all in there from the start.",
			"South-east of here stands a stair as tall as the trees. It leads nowhere. Mostly.",
		],
	},
	# Petalfold, in Blossomdeep.
	{
		"name": "Beekeeper",
		"pos": Vector2(2616, 296),
		"display": "Beekeeper Amaro",
		"row": 68,
		"flip": true,
		"lines":
		[
			"Bees this big don't need a keeper. I only keep them company.",
			"The Great Corolla opens at dawn. You can hear it, if you're standing close.",
		],
	},
	# Softstep, in Drumhollow.
	{
		"name": "Listener",
		"pos": Vector2(2568, -1352),
		"display": "Listener Suri",
		"row": 69,
		"lines":
		[
			"Softly. The trees here repeat what they hear, and then they add to it.",
			"The masked ones drum in the north-east. Last night they drummed my name.",
		],
	},
	# Rodwatch, in Thunderroot.
	{
		"name": "Rodkeeper",
		"pos": Vector2(1464, -1512),
		"display": "Rodkeeper Edda",
		"row": 70,
		"flip": true,
		"lines":
		[
			"Rule one: don't be the tallest thing. Rule two: stand next to me. I'm short.",
			"The Giant west of here was struck a thousand times. It's still up. So am I.",
		],
	},
]
