extends RefCounted
## The Amberlands' layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"):
## the second land, a desert across the sea, levels 9–15. Same constants as
## world_layout.gd, which explains them. Port Amber is at (0, 0)–(35, 23) on the
## west coast.
##
## Regions: Saltwind Coast (9–11) around the port, with wreckers in its bays;
## Palmshade (10–12), the green south, watered by the Sweetwater; Gildsand (11–13),
## the great dunes in the middle; Redstep Mesa (13–15), red cliffs in the east.
## The mouths of its dungeons are landmarks until those are built.

const SEED: int = 23
const MAP_PATH: String = "res://src/world/overworld/amberlands_map.tscn"
const TOWN: GDScript = preload("res://tools/content/port_painter.gd")
const SHOP: String = "res://data/shops/amber_merchant.tres"
const FORGE: String = "res://data/crafting/amber_forge.tres"
const CAULDRON: String = "res://data/crafting/amber_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/amber_workbench.tres"
const GROUND: String = "Sand"
const GROUND_ROW: int = 86
const PLATEAU: int = 89
const EARTH: Array[Vector2i] = [Vector2i(3, 94), Vector2i(4, 94)]
const RED_ROW: int = 87
const OASIS_ROW: int = 88
const RED_PLATEAU_ROW: int = 90

const PALM: StringName = &"palm"
const ACACIA: StringName = &"acacia"
const CACTUS: StringName = &"cactus"
const BLEACHED: StringName = &"bleached"
const SPIRE: StringName = &"spire"
const AGAVE: StringName = &"agave"
const BARREL_CACTUS: StringName = &"barrel_cactus"
const SANDSTONE: StringName = &"sandstone"
const REDSTONE: StringName = &"redstone"
const BONES: StringName = &"bones"
const URN: StringName = &"urn"
const DRIFTWOOD: StringName = &"driftwood"
const BUSH: StringName = &"bush"
const LOG: StringName = &"log"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const COAST_STYLE: Dictionary = {
	"trees": [[PALM, 5.0], [BLEACHED, 1.0], [ACACIA, 1.0]],
	"tree_base": 0.008,
	"tree_grove": 0.16,
	"tree_edge": 0.16,
	"clutter": [[DRIFTWOOD, 0.006], [SANDSTONE, 0.007], [AGAVE, 0.006]],
	"decor": [[&"dune_grass", 0.1], [&"shells", 0.04], [&"pebbles", 0.02]],
}
const PALM_STYLE: Dictionary = {
	"trees": [[PALM, 6.0], [ACACIA, 1.5]],
	"tree_base": 0.05,
	"tree_grove": 0.5,
	"tree_edge": 0.4,
	"clutter": [[BUSH, 0.014], [AGAVE, 0.008], [SANDSTONE, 0.004]],
	"decor": [[&"tall_grass", 0.1], [&"ferns", 0.05], [&"flowers", 0.04]],
	"water_decor": [[&"lilies", 0.1]],
	"grass_row": OASIS_ROW,
	"water_row": 24,
	"pools": 0.38,
	"pool_grain": 0.8,
}
const DUNE_STYLE: Dictionary = {
	"trees": [[CACTUS, 5.0], [ACACIA, 1.0], [BLEACHED, 1.5]],
	"tree_base": 0.012,
	"tree_grove": 0.07,
	"tree_edge": 0.12,
	"clutter": [[BARREL_CACTUS, 0.007], [BONES, 0.003], [SANDSTONE, 0.006], [AGAVE, 0.004]],
	"decor": [[&"ripples", 0.08], [&"pebbles", 0.03], [&"dust_bloom", 0.03]],
}
const MESA_STYLE: Dictionary = {
	"trees": [[SPIRE, 4.0], [CACTUS, 1.5], [BLEACHED, 1.5]],
	"tree_base": 0.012,
	"tree_grove": 0.08,
	"tree_edge": 0.16,
	"clutter": [[REDSTONE, 0.013], [URN, 0.002], [BONES, 0.003]],
	"decor": [[&"red_tuft", 0.09], [&"pebbles", 0.04]],
	"grass_row": RED_ROW,
	"plateau_row": RED_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"port_amber",
		"name": "Port Amber",
		"rect": Rect2i(0, 0, 36, 24),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"saltwind_coast",
		"name": "Saltwind Coast",
		"hearts": [Vector3(14, 10, 32), Vector3(24, -46, 24), Vector3(2, 50, 16)],
		"label": Vector2i(30, -36),
		"levels": Vector2i(9, 11),
		"style": COAST_STYLE,
	},
	{
		"id": &"palmshade",
		"name": "Palmshade",
		"hearts": [Vector3(80, 56, 28), Vector3(124, 70, 24), Vector3(44, 70, 15)],
		"label": Vector2i(86, 74),
		"levels": Vector2i(10, 12),
		"tint": Color(0.88, 0.95, 0.86),
		"style": PALM_STYLE,
	},
	{
		"id": &"gildsand",
		"name": "Gildsand",
		"hearts": [Vector3(98, -20, 34), Vector3(150, 14, 28), Vector3(74, -62, 20)],
		"label": Vector2i(104, -4),
		"levels": Vector2i(11, 13),
		"tint": Color(1.0, 0.95, 0.85),
		"style": DUNE_STYLE,
	},
	{
		"id": &"redstep_mesa",
		"name": "Redstep Mesa",
		"hearts": [Vector3(188, -50, 34), Vector3(144, -76, 20), Vector3(208, 18, 24)],
		"label": Vector2i(184, -58),
		"levels": Vector2i(13, 15),
		"tint": Color(1.0, 0.88, 0.8),
		"style": MESA_STYLE,
	},
]

## Round the pools off and drop puddles (LandBuilder._tidy_pools).
const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-40, -110, 288, 216)
const COAST: PackedVector2Array = [
	Vector2(-17, -40),
	Vector2(-2, -62),
	Vector2(16, -78),
	Vector2(40, -84),
	Vector2(62, -97),
	Vector2(92, -90),
	Vector2(118, -99),
	Vector2(150, -95),
	Vector2(182, -99),
	Vector2(214, -92),
	Vector2(233, -70),
	Vector2(227, -44),
	Vector2(235, -18),
	Vector2(226, 8),
	Vector2(232, 34),
	Vector2(218, 58),
	Vector2(196, 70),
	Vector2(176, 88),
	Vector2(148, 84),
	Vector2(122, 93),
	Vector2(96, 86),
	Vector2(70, 92),
	Vector2(44, 80),
	Vector2(22, 84),
	Vector2(4, 70),
	Vector2(-14, 52),
	Vector2(-7, 34),
	Vector2(-5, 20),
	Vector2(-5, -2),
	Vector2(-20, -18),
]
const ISLANDS: Array[Array] = [
	[Vector2(-28, 30), Vector2(5, 4)],
	[Vector2(-26, -60), Vector2(4, 6)],
	[Vector2(200, 92), Vector2(6, 4)],
	[Vector2(8, -96), Vector2(5, 3)],
]
const RANGES: Array[Dictionary] = [
	# The coast's bluffs.
	{"points": [Vector2(40, 30), Vector2(50, 35), Vector2(59, 31)], "width": 7.0},
	{"points": [Vector2(-2, -34), Vector2(4, -40), Vector2(6, -48)], "width": 6.0},
	{"points": [Vector2(44, -16), Vector2(54, -22), Vector2(64, -20)], "width": 7.0},
	# Gildsand: the Hourglass ridge and the dune spines.
	{"points": [Vector2(88, -68), Vector2(100, -73), Vector2(114, -70)], "width": 10.0},
	{"points": [Vector2(118, 22), Vector2(128, 28), Vector2(138, 24)], "width": 7.0},
	{"points": [Vector2(70, -40), Vector2(80, -44)], "width": 7.0},
	# Palmshade.
	{"points": [Vector2(98, 36), Vector2(108, 38), Vector2(114, 44)], "width": 6.0},
	# Redstep: broad tables, one behind the other.
	{"points": [Vector2(158, -56), Vector2(170, -62), Vector2(178, -70)], "width": 12.0},
	{"points": [Vector2(202, -34), Vector2(212, -28), Vector2(218, -18)], "width": 12.0},
	{"points": [Vector2(180, -86), Vector2(194, -84), Vector2(202, -88)], "width": 9.0},
	{"points": [Vector2(180, -8), Vector2(188, -2), Vector2(190, 6)], "width": 9.0},
	{"points": [Vector2(204, 38), Vector2(214, 34)], "width": 9.0},
	{"points": [Vector2(122, -84), Vector2(132, -86)], "width": 7.0},
	{"points": [Vector2(216, -52), Vector2(222, -60)], "width": 7.0},
]
const PATHS: Array[Dictionary] = [
	# The Amber Road: the port -> the dunes -> Halfmoon Dig.
	{
		"points":
		[Vector2(36, 11), Vector2(58, 13), Vector2(82, 8), Vector2(102, -8), Vector2(110, -14)],
		"width": 2.4,
	},
	# North along the coast to the Broken Masts, then over the dunes to the dig.
	{
		"points":
		[
			Vector2(17, -1),
			Vector2(18, -24),
			Vector2(26, -48),
			Vector2(46, -62),
			Vector2(68, -56),
			Vector2(96, -36),
			Vector2(110, -14),
		],
		"width": 1.8,
	},
	# South to Greenwell.
	{
		"points":
		[
			Vector2(17, 24),
			Vector2(20, 44),
			Vector2(40, 56),
			Vector2(62, 52),
			Vector2(78, 50),
		],
		"width": 1.8,
	},
	{"points": [Vector2(78, 50), Vector2(74, 30), Vector2(82, 8)], "width": 1.8},
	# The Sweetwater road: Greenwell -> the Cistern Steps -> the glass flats.
	{
		"points":
		[Vector2(78, 50), Vector2(98, 58), Vector2(120, 62), Vector2(144, 42), Vector2(156, 20)],
		"width": 1.8,
	},
	{"points": [Vector2(110, -14), Vector2(132, 0), Vector2(156, 20)], "width": 1.8},
	# To the Hourglass Tombs.
	{"points": [Vector2(96, -36), Vector2(100, -50), Vector2(101, -58)], "width": 1.6},
	# The Red Steps: up to Highstep and on to the Kiln.
	{
		"points": [Vector2(110, -14), Vector2(136, -28), Vector2(158, -40), Vector2(178, -42)],
		"width": 2.0,
	},
	{
		"points": [Vector2(178, -42), Vector2(196, -56), Vector2(208, -72), Vector2(210, -77)],
		"width": 2.0
	},
	{
		"points":
		[
			Vector2(178, -42),
			Vector2(192, -22),
			Vector2(206, 10),
			Vector2(186, 26),
			Vector2(156, 20),
		],
		"width": 1.8,
	},
	{"points": [Vector2(158, -40), Vector2(146, -58), Vector2(146, -78)], "width": 1.6},
	# To the plot of land for sale.
	{"points": [Vector2(5, -4), Vector2(17, -3)], "width": 1.8, "straight": true},
]
const PIERS: Array[Rect2i] = [Rect2i(-22, 10, 22, 3)]
const FERRIES: Array[Dictionary] = [
	{
		"name": "Ferry",
		"cell": Vector2i(-15, 10),
		"title": "The Sun Sail",
	},
]
const HOUSES: Array[Array] = [
	[Vector2i(-15, 8), &"ship"],
	# Port Amber.
	[Vector2i(5, 6), &"house_dome"],
	[Vector2i(12, 6), &"house_amber"],
	[Vector2i(23, 6), &"house_tall"],
	[Vector2i(31, 6), &"house_amber"],
	[Vector2i(6, 21), &"house_amber"],
	[Vector2i(12, 22), &"house_tall"],
	[Vector2i(24, 21), &"house_dome"],
	[Vector2i(31, 20), &"house_tall"],
	[Vector2i(13, 9), &"stall_red"],
	[Vector2i(21, 9), &"stall_blue"],
	# Greenwell.
	[Vector2i(72, 47), &"tent_red"],
	[Vector2i(84, 46), &"stall_blue"],
	[Vector2i(68, 58), &"tent_red"],
	# The Cistern Steps.
	[Vector2i(114, 58), &"obelisk"],
	[Vector2i(131, 62), &"obelisk"],
	# Halfmoon Dig.
	[Vector2i(98, -21), &"tent_red"],
	[Vector2i(120, -27), &"arch_ruin"],
	[Vector2i(112, -24), &"obelisk"],
	# The Hourglass Tombs.
	[Vector2i(94, -58), &"obelisk"],
	[Vector2i(109, -58), &"obelisk"],
	# Highstep.
	[Vector2i(172, -47), &"house_tall"],
	[Vector2i(166, -46), &"house_amber"],
	[Vector2i(170, -36), &"tent_red"],
	# The Kiln.
	[Vector2i(203, -73), &"obelisk"],
	[Vector2i(217, -73), &"obelisk"],
	# Reaver camps.
	[Vector2i(145, -38), &"tent_red"],
	[Vector2i(200, 16), &"tent_red"],
	[Vector2i(156, -82), &"tent_red"],
	[Vector2i(202, -12), &"tent_red"],
]
const PONDS: Array[Array] = [
	[Vector2(84, 64), Vector2(8, 5)],
	[Vector2(56, 68), Vector2(5, 3.5)],
	[Vector2(150, 4), Vector2(5, 3.5)],
	[Vector2(122, -40), Vector2(4, 3)],
]
const CREEKS: Array[Dictionary] = [
	# The Sweetwater: from the mesa through the glass flats to the southern sea.
	{
		"points":
		[
			Vector2(166, -20),
			Vector2(172, -6),
			Vector2(170, 12),
			Vector2(164, 32),
			Vector2(150, 52),
			Vector2(134, 72),
			Vector2(110, 76),
			Vector2(104, 96),
		],
		"width": 3.0
	},
]
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(1, -13)
const FIELDS: Array[Dictionary] = []
const OUTCROPS: Array[Array] = [
	[Vector2(66, 28), Vector2(3.5, 3)],
	[Vector2(136, -14), Vector2(4, 3)],
	[Vector2(186, 46), Vector2(5, 4)],
	[Vector2(150, 68), Vector2(4, 3)],
	[Vector2(38, -40), Vector2(4, 3)],
	[Vector2(194, -40), Vector2(4, 3.5)],
	[Vector2(168, 44), Vector2(4, 3)],
	[Vector2(166, -30), Vector2(5, 3.5)],
	[Vector2(188, -28), Vector2(4, 4)],
	[Vector2(208, -52), Vector2(4, 3.5)],
	[Vector2(184, -58), Vector2(4, 3)],
	[Vector2(222, 10), Vector2(4, 4)],
	[Vector2(136, -58), Vector2(5, 3.5)],
]
const SIGNS: Array[Vector2i] = [Vector2i(39, 9), Vector2i(20, -4), Vector2i(20, 27)]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "CisternEntrance",
		"cell": Vector2i(122, 57),
		"scene": "res://src/world/dungeons/cistern.tscn",
		"spawn": "FromHub",
		"outside": "FromCistern",
		"title": "The Sunken Cistern",
		"cave": &"cave_cistern",
	},
	{
		"name": "TombsEntrance",
		"cell": Vector2i(101, -61),
		"scene": "res://src/world/dungeons/tombs.tscn",
		"spawn": "FromHub",
		"outside": "FromTombs",
		"title": "The Hourglass Tombs",
		"cave": &"cave_tombs",
	},
	{
		"name": "KilnEntrance",
		"cell": Vector2i(210, -78),
		"scene": "res://src/world/dungeons/kiln.tscn",
		"spawn": "FromHub",
		"outside": "FromKiln",
		"title": "The Kiln",
		"cave": &"cave_kiln",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"port_amber", "cell": Vector2i(20, 14), "title": "Port Amber Waystone", "known": true},
	{"id": &"broken_masts", "cell": Vector2i(31, -50), "title": "Broken Masts Waystone"},
	{"id": &"greenwell", "cell": Vector2i(82, 53), "title": "Greenwell Waystone"},
	{"id": &"cistern_steps", "cell": Vector2i(116, 65), "title": "Cistern Waystone"},
	{"id": &"halfmoon_dig", "cell": Vector2i(106, -10), "title": "Halfmoon Waystone"},
	{"id": &"hourglass_tombs", "cell": Vector2i(106, -55), "title": "Hourglass Waystone"},
	{"id": &"glass_flats", "cell": Vector2i(152, 24), "title": "Glass Flats Waystone"},
	{"id": &"highstep", "cell": Vector2i(181, -38), "title": "Highstep Waystone"},
	{"id": &"the_kiln", "cell": Vector2i(206, -68), "title": "Kiln Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"port_quay", "cell": Vector2i(2, 11), "title": "Port Amber"},
	{"id": &"broken_masts", "cell": Vector2i(26, -48), "title": "The Broken Masts"},
	{"id": &"greenwell", "cell": Vector2i(78, 51), "title": "Greenwell"},
	{"id": &"cistern_steps", "cell": Vector2i(122, 61), "title": "The Cistern Steps"},
	{"id": &"halfmoon_dig", "cell": Vector2i(110, -14), "title": "Halfmoon Dig"},
	{"id": &"hourglass_tombs", "cell": Vector2i(101, -58), "title": "The Hourglass Tombs"},
	{"id": &"glass_flats", "cell": Vector2i(156, 20), "title": "The Glass Flats"},
	{"id": &"highstep", "cell": Vector2i(178, -42), "title": "Highstep"},
	{"id": &"the_kiln", "cell": Vector2i(210, -74), "title": "The Kiln"},
	{"id": &"red_shore", "cell": Vector2i(206, 11), "title": "The Red Shore"},
]
const PROPS: Array[Array] = [
	# Port Amber: palms along the streets, a fire by the square.
	[Vector2i(9, 15), PALM],
	[Vector2i(33, 15), PALM],
	[Vector2i(27, 15), AGAVE],
	[Vector2i(20, 21), PALM],
	[Vector2i(2, 17), PALM],
	[Vector2i(34, 9), AGAVE],
	[Vector2i(14, 17), CAMPFIRE],
	[Vector2i(12, 17), LOG],
	# The Broken Masts: what the wreckers left.
	[Vector2i(22, -52), BONES],
	[Vector2i(29, -45), DRIFTWOOD],
	[Vector2i(21, -46), DRIFTWOOD],
	# Greenwell.
	[Vector2i(76, 54), CAMPFIRE],
	[Vector2i(74, 54), LOG],
	# Halfmoon Dig.
	[Vector2i(101, -17), CAMPFIRE],
	[Vector2i(114, -22), URN],
	[Vector2i(95, -17), URN],
	# Highstep.
	[Vector2i(176, -38), CAMPFIRE],
	[Vector2i(174, -38), LOG],
	# The Kiln.
	[Vector2i(205, -75), URN],
	[Vector2i(215, -75), URN],
]
const LIGHTS: Array[Array] = [
	[Vector2i(14, 17), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(13, 8), 60, Color(1.0, 0.72, 0.4)],
	[Vector2i(21, 8), 60, Color(1.0, 0.72, 0.4)],
	[Vector2i(5, 7), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(31, 7), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(24, 22), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(6, 22), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(-2, 9), 64, Color(1.0, 0.72, 0.4)],
	[Vector2i(-20, 9), 64, Color(1.0, 0.72, 0.4)],
	[Vector2i(76, 54), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(101, -17), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(176, -38), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(122, 58), 64, Color(0.5, 0.95, 0.9)],
	[Vector2i(101, -60), 64, Color(1.0, 0.85, 0.5)],
	[Vector2i(210, -76), 80, Color(1.0, 0.5, 0.3)],
]
const RESTS: Array[Vector2i] = [
	Vector2i(14, 17), Vector2i(76, 54), Vector2i(101, -17), Vector2i(176, -38)
]

const GATHER: Array[Array] = [
	[Vector2i(40, 4), &"brinebell"],
	[Vector2i(24, -14), &"brinebell"],
	[Vector2i(10, -28), &"brinebell"],
	[Vector2i(34, -58), &"brinebell"],
	[Vector2i(14, -60), &"brinebell"],
	[Vector2i(28, 34), &"brinebell"],
	[Vector2i(6, 46), &"brinebell"],
	[Vector2i(64, 46), &"palmheart"],
	[Vector2i(90, 48), &"palmheart"],
	[Vector2i(72, 72), &"palmheart"],
	[Vector2i(94, 70), &"palmheart"],
	[Vector2i(108, 56), &"palmheart"],
	[Vector2i(136, 62), &"palmheart"],
	[Vector2i(48, 74), &"palmheart"],
	[Vector2i(88, -8), &"sunspine"],
	[Vector2i(100, -30), &"sunspine"],
	[Vector2i(122, -8), &"sunspine"],
	[Vector2i(80, -66), &"sunspine"],
	[Vector2i(140, 12), &"sunspine"],
	[Vector2i(158, 8), &"sunspine"],
	[Vector2i(118, -34), &"sunspine"],
	[Vector2i(166, -48), &"rustroot"],
	[Vector2i(188, -56), &"rustroot"],
	[Vector2i(206, -62), &"rustroot"],
	[Vector2i(198, -26), &"rustroot"],
	[Vector2i(214, 6), &"rustroot"],
	[Vector2i(196, 26), &"rustroot"],
	[Vector2i(142, -70), &"rustroot"],
	[Vector2i(48, 27), &"amber_vein"],
	[Vector2i(56, -13), &"amber_vein"],
	[Vector2i(72, -35), &"amber_vein"],
	[Vector2i(128, 34), &"amber_vein"],
	[Vector2i(104, -40), &"amber_vein"],
	[Vector2i(164, -52), &"amber_vein"],
	[Vector2i(186, 12), &"amber_vein"],
	[Vector2i(208, -20), &"amber_vein"],
	[Vector2i(40, -36), &"amber_vein"],
	[Vector2i(1, -46), &"amber_vein"],
	[Vector2i(153, 72), &"amber_vein"],
	[Vector2i(71, 27), &"amber_vein"],
	[Vector2i(166, 48), &"amber_vein"],
	[Vector2i(115, -65), &"amber_vein"],
	# Red gold: only in the rock of Redstep Mesa.
	[Vector2i(188, 51), &"red_gold_vein"],
	[Vector2i(186, -79), &"red_gold_vein"],
	[Vector2i(223, -55), &"red_gold_vein"],
	[Vector2i(124, -81), &"red_gold_vein"],
	[Vector2i(204, -84), &"red_gold_vein"],
	[Vector2i(213, 39), &"red_gold_vein"],
	[Vector2i(195, -4), &"red_gold_vein"],
	[Vector2i(170, -25), &"red_gold_vein"],
	[Vector2i(137, -54), &"red_gold_vein"],
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_snapper", "sea", 2, Rect2i(-24, 0, 30, 26)],
	[&"fish_snapper", "sea", 3, Rect2i(-24, -80, 50, 70)],
	[&"fish_snapper", "sea", 3, Rect2i(-20, 28, 44, 60)],
	[&"fish_perch", "fresh", 2, Rect2i(46, 40, 50, 50)],
	[&"fish_perch", "fresh", 3, Rect2i(98, 40, 62, 56)],
	[&"fish_perch", "fresh", 2, Rect2i(140, -10, 40, 48)],
]

const CAMPS: Array[Dictionary] = [
	# Saltwind Coast (9–11).
	{"cell": Vector2i(44, 20), "members": [&"tide_crab", &"tide_crab"], "level": 9},
	{"cell": Vector2i(28, -12), "members": [&"tide_crab", &"tide_crab"], "level": 9},
	{"cell": Vector2i(4, 34), "members": [&"tide_crab", &"tide_crab", &"tide_crab"], "level": 9},
	{"cell": Vector2i(8, -22), "members": [&"wrecker", &"tide_crab"], "level": 9},
	{"cell": Vector2i(34, -30), "members": [&"wrecker", &"wrecker"], "level": 10},
	{"cell": Vector2i(18, -58), "members": [&"wrecker", &"wrecker", &"tide_crab"], "level": 10},
	{"cell": Vector2i(44, -72), "members": [&"wrecker", &"wrecker", &"wrecker"], "level": 11},
	{"cell": Vector2i(4, 58), "members": [&"tide_crab", &"tide_crab", &"wrecker"], "level": 10},
	{"cell": Vector2i(28, 50), "members": [&"palmcat", &"tide_crab"], "level": 10},
	{"cell": Vector2i(62, 0), "members": [&"dune_skitter", &"tide_crab"], "level": 10},
	# Palmshade (10–12).
	{"cell": Vector2i(52, 58), "members": [&"palmcat", &"palmcat"], "level": 10},
	{"cell": Vector2i(64, 38), "members": [&"frondling", &"palmcat"], "level": 10},
	{"cell": Vector2i(90, 38), "members": [&"palmcat", &"palmcat"], "level": 11},
	{"cell": Vector2i(64, 78), "members": [&"frondling", &"palmcat", &"palmcat"], "level": 11},
	{"cell": Vector2i(94, 78), "members": [&"frondling", &"frondling"], "level": 11},
	{"cell": Vector2i(108, 66), "members": [&"palmcat", &"palmcat", &"frondling"], "level": 11},
	{"cell": Vector2i(140, 76), "members": [&"palmcat", &"palmcat"], "level": 12},
	{"cell": Vector2i(120, 82), "members": [&"frondling", &"palmcat"], "level": 12},
	{"cell": Vector2i(138, 56), "members": [&"frondling", &"palmcat", &"palmcat"], "level": 12},
	# Gildsand (11–13).
	{"cell": Vector2i(74, -6), "members": [&"dune_skitter", &"dune_skitter"], "level": 11},
	{"cell": Vector2i(94, 14), "members": [&"dune_skitter", &"dune_skitter"], "level": 11},
	{"cell": Vector2i(86, -26), "members": [&"dune_skitter", &"sand_wraith"], "level": 11},
	{"cell": Vector2i(62, -72), "members": [&"dune_skitter", &"wrecker"], "level": 11},
	{"cell": Vector2i(80, -54), "members": [&"sand_wraith", &"dune_skitter"], "level": 12},
	{
		"cell": Vector2i(114, 6),
		"members": [&"dune_skitter", &"dune_skitter", &"sand_wraith"],
		"level": 12
	},
	{"cell": Vector2i(92, -48), "members": [&"sand_wraith", &"sand_wraith"], "level": 12},
	{"cell": Vector2i(116, -56), "members": [&"sand_wraith", &"clay_colossus"], "level": 13},
	{"cell": Vector2i(128, -34), "members": [&"dune_skitter", &"dune_skitter"], "level": 12},
	{
		"cell": Vector2i(140, 34),
		"members": [&"dune_skitter", &"dune_skitter", &"dune_skitter"],
		"level": 13
	},
	{"cell": Vector2i(146, -10), "members": [&"sand_wraith", &"dune_skitter"], "level": 13},
	{"cell": Vector2i(178, 34), "members": [&"dune_skitter", &"mesa_reaver"], "level": 13},
	# Redstep Mesa (13–15).
	{"cell": Vector2i(148, -30), "members": [&"mesa_reaver", &"mesa_reaver"], "level": 13},
	{"cell": Vector2i(152, -50), "members": [&"mesa_reaver", &"sun_acolyte"], "level": 13},
	{"cell": Vector2i(180, -28), "members": [&"mesa_reaver", &"mesa_reaver"], "level": 13},
	{
		"cell": Vector2i(200, 20),
		"members": [&"mesa_reaver", &"mesa_reaver", &"sun_acolyte"],
		"level": 14
	},
	{"cell": Vector2i(152, -78), "members": [&"mesa_reaver", &"sun_acolyte"], "level": 14},
	{"cell": Vector2i(134, -74), "members": [&"clay_colossus"], "level": 14},
	{"cell": Vector2i(200, -46), "members": [&"clay_colossus", &"sun_acolyte"], "level": 14},
	{"cell": Vector2i(204, -8), "members": [&"mesa_reaver", &"mesa_reaver"], "level": 14},
	{"cell": Vector2i(216, 22), "members": [&"clay_colossus"], "level": 14},
	{"cell": Vector2i(166, -78), "members": [&"clay_colossus", &"mesa_reaver"], "level": 15},
	{"cell": Vector2i(194, -72), "members": [&"sun_acolyte", &"sun_acolyte"], "level": 15},
	{"cell": Vector2i(212, -86), "members": [&"clay_colossus", &"clay_colossus"], "level": 15},
	{"cell": Vector2i(190, 58), "members": [&"mesa_reaver", &"sun_acolyte"], "level": 14},
	# Out at night only.
	{"cell": Vector2i(36, -4), "members": [&"sand_wraith"], "level": 10, "night": true},
	{"cell": Vector2i(98, 48), "members": [&"palmcat", &"palmcat"], "level": 12, "night": true},
	{
		"cell": Vector2i(124, -14),
		"members": [&"sand_wraith", &"sand_wraith"],
		"level": 13,
		"night": true
	},
	{
		"cell": Vector2i(190, -34),
		"members": [&"sand_wraith", &"sun_acolyte"],
		"level": 15,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(21, -36),
		"route": [Vector2i(21, -36), Vector2i(18, -20)],
		"members": [&"wrecker", &"wrecker"],
		"level": 9
	},
	{
		"cell": Vector2i(62, 13),
		"route": [Vector2i(62, 13), Vector2i(82, 8), Vector2i(98, -4)],
		"members": [&"dune_skitter", &"dune_skitter"],
		"level": 11
	},
	{
		"cell": Vector2i(134, -27),
		"route": [Vector2i(134, -27), Vector2i(157, -40)],
		"members": [&"mesa_reaver", &"mesa_reaver", &"sun_acolyte"],
		"level": 13
	},
	{
		"cell": Vector2i(184, -47),
		"route": [Vector2i(188, -50), Vector2i(196, -56), Vector2i(204, -65)],
		"members": [&"sun_acolyte", &"mesa_reaver"],
		"level": 14
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"tide_crab": "res://src/entities/enemies/tide_crab.tscn",
	&"wrecker": "res://src/entities/enemies/wrecker.tscn",
	&"palmcat": "res://src/entities/enemies/palmcat.tscn",
	&"frondling": "res://src/entities/enemies/frondling.tscn",
	&"dune_skitter": "res://src/entities/enemies/dune_skitter.tscn",
	&"sand_wraith": "res://src/entities/enemies/sand_wraith.tscn",
	&"mesa_reaver": "res://src/entities/enemies/mesa_reaver.tscn",
	&"sun_acolyte": "res://src/entities/enemies/sun_acolyte.tscn",
	&"clay_colossus": "res://src/entities/enemies/clay_colossus.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"FromCistern": Vector2(122, 59),
	"FromTombs": Vector2(101, -59),
	"FromKiln": Vector2(210, -76),
	"Default": Vector2(17, 13),
	"Revive": Vector2(19, 15),
	"Harbor": Vector2(-13, 11),
}
const PLAYER_START: Vector2 = Vector2(280, 216)
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(248, 152),
		"display": "Sabeth",
		"row": 23,
		"prompt": "Trade"
	},
	{
		"name": "Harbormaster",
		"pos": Vector2(56, 152),
		"display": "Harbormaster Ilse",
		"row": 24,
		"lines":
		[
			"Watch your purse, your boots and the crabs. In that order.",
			"The road east goes to the dunes. South is Greenwell, if you like shade.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(472, 152),
		"display": "Orrin Brasshand",
		"row": 25,
		"flip": true,
		"lines":
		[
			"Amber isn't a stone, it's old sunlight. It holds an edge better than you'd think.",
			"Bring me raw amber and I'll show you what the desert wears.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(456, 152),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(104, 232),
		"display": "Mother Quill",
		"row": 26,
		"lines":
		[
			"Brinebell by the sea, palmheart in the shade, sunspine on the dunes.",
			"And rustroot up on the mesa, if the Reavers let you bend down.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(120, 248),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(504, 224),
		"display": "Zarifa Softhand",
		"row": 45,
		"flip": true,
		"lines":
		[
			"Palmcat for the quick, skitter shell for the ones who want to be old.",
			"A clean cut is half the work. The other half is keeping the sand out.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(488, 224),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "StashChest",
		"pos": Vector2(376, 232),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	# Greenwell, the shepherds' camp in Palmshade.
	{
		"name": "Wellkeeper",
		"pos": Vector2(1208, 792),
		"display": "Wellkeeper Tamsin",
		"row": 27,
		"lines":
		[
			"Drink. Then talk. Nobody makes sense with a dry mouth.",
			"The old steps east of here go down to more water than you'd believe.",
		],
	},
	# Halfmoon Dig, in the dunes.
	{
		"name": "Digmaster",
		"pos": Vector2(1656, -264),
		"display": "Digmaster Oduya",
		"row": 28,
		"flip": true,
		"lines":
		[
			"We dig all day and the wind fills it in all night. It's steady work.",
			"North are the Hourglass Tombs. Someone keeps turning them over.",
		],
	},
	# Highstep, the watch on the mesa.
	{
		"name": "Watcher",
		"pos": Vector2(2808, -632),
		"display": "Watcher Brannic",
		"row": 29,
		"lines":
		[
			"From up here you see the Reavers before they see you. Mostly.",
			"The smoke in the north-east is the Kiln. It hasn't gone out in a hundred years.",
		],
	},
]
