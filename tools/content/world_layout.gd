extends RefCounted
## The open world's layout for tools/build_world.gd (docs/OPEN_WORLD.md).
## Everything is in map cells (16 px). Haven is at (0, 0)–(29, 19) on one big
## landmass (COAST) whose regions fade into each other. Edit this, then
## rebuild; never hand-edit the outputs.
##
## Regions: Hearthmeadow (levels 1–3) around Haven; Whisperwood (3–5)
## north of it through the north pass, with Thornwatch, the Moonpool and the
## Hollow's mouth; Mirefen (5–7), a foggy marsh east of the meadow through the
## east causeway, with Mirestead and the Sunken Shrine; Ashen Ridge (7–9)
## north of the marsh up the Cinder Steps, with Emberwatch and the Obsidian
## Gate down into the Warden's Heart (a raid).

const SEED: int = 11
const MAP_PATH: String = "res://src/world/overworld/world_map.tscn"
## The town's painter and the services' data.
const TOWN: GDScript = preload("res://tools/content/haven_painter.gd")
const SHOP: String = "res://data/shops/haven_merchant.tres"
const FORGE: String = "res://data/crafting/haven_forge.tres"
const CAULDRON: String = "res://data/crafting/haven_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/haven_workbench.tres"
## The ground everywhere: its layer's name and atlas row (regions lay their own
## "grass_row" over it), the hills' top row and the bare earth tiles under it all.
const GROUND: String = "Grass"
const GROUND_ROW: int = 14
const PLATEAU: int = 25
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
## Signposts (cells): at the north fork and before the closed north pass.
const SIGNS: Array[Vector2i] = [Vector2i(17, -9), Vector2i(12, -20), Vector2i(17, 27)]

## Scenery used by the zone styles: sprite groups in scenery_sheet.gd (the
## builder picks one of a group's variants).
const OAK: StringName = &"oak"
const ROUND_OAK: StringName = &"fruit"
const GOLDEN_OAK: StringName = &"golden"
const PINE: StringName = &"pine"
const DARK_OAK: StringName = &"dark_oak"
const DEAD_TREE: StringName = &"dead"
const BUSH: StringName = &"bush"
const STONE: StringName = &"stone"
const STUMP: StringName = &"stump"
const LOG: StringName = &"log"
const FLOWERS: StringName = &"flowers"
const TALL_GRASS: StringName = &"tall_grass"
const MUSHROOMS: StringName = &"mushrooms"
const FERNS: StringName = &"ferns"
const WILLOW: StringName = &"willow"
const REEDS: StringName = &"reeds"
const CATTAILS: StringName = &"cattails"
const LILIES: StringName = &"lilies"
## Props from the world atlas (cells; see docs/ART_PIPELINE.md).
const CAMPFIRE: Vector2i = Vector2i(7, 29)
const PILLAR: Vector2i = Vector2i(4, 5)
## Mirefen's own terrains (atlas rows): marsh moss and bog water.
const MOSS_ROW: int = 36
const BOG_ROW: int = 37
## Ashen Ridge: ash ground, lava, an ash-topped plateau and its props.
const ASH_ROW: int = 38
const LAVA_ROW: int = 39
const ASH_PLATEAU_ROW: int = 40
const EMBERS: StringName = &"embers"
const ASH_TUFT: StringName = &"ash_tuft"
const OBSIDIAN: StringName = &"obsidian"
const SLAG: StringName = &"slag"
const CHARRED_STUMP: StringName = &"charred_stump"
const BURNT_TREE: StringName = &"burnt"

## A zone's look: tree mix [group, weight]; tree chance away from cliffs
## (base), in groves and near cliffs; clutter (solid props) and decor
## [group, chance per grass cell]; scenery_planner.gd keeps them apart.
## Optional: grass_row / water_row (other terrains), pools (noise threshold for
## scattered water; lower = wetter), water_decor (on pools), plateau_row (the
## cliffs' top; build_world.gd CLIFF_LOOKS picks the matching face).
const MEADOW_STYLE: Dictionary = {
	"trees": [[OAK, 5.0], [ROUND_OAK, 1.5], [PINE, 2.0], [GOLDEN_OAK, 0.5]],
	"tree_base": 0.012,
	"tree_grove": 0.4,
	"tree_edge": 0.32,
	"clutter": [[BUSH, 0.012], [STONE, 0.005], [STUMP, 0.003]],
	"decor": [[FLOWERS, 0.05], [TALL_GRASS, 0.09]],
}
const WOOD_STYLE: Dictionary = {
	"trees": [[DARK_OAK, 4.0], [PINE, 4.0], [DEAD_TREE, 1.0]],
	"tree_base": 0.09,
	"tree_grove": 0.6,
	"tree_edge": 0.5,
	"clutter": [[BUSH, 0.01], [LOG, 0.007], [STUMP, 0.006], [STONE, 0.004]],
	"decor": [[FERNS, 0.08], [MUSHROOMS, 0.03], [TALL_GRASS, 0.03]],
}
const MIRE_STYLE: Dictionary = {
	"trees": [[WILLOW, 3.0], [DEAD_TREE, 2.0], [PINE, 0.5]],
	"tree_base": 0.02,
	"tree_grove": 0.2,
	"tree_edge": 0.25,
	"clutter": [[STUMP, 0.006], [LOG, 0.005], [STONE, 0.004]],
	"decor": [[REEDS, 0.08], [CATTAILS, 0.05], [MUSHROOMS, 0.01]],
	"water_decor": [[LILIES, 0.12]],
	"grass_row": MOSS_ROW,
	"water_row": BOG_ROW,
	"pools": 0.21,
}
const ASH_STYLE: Dictionary = {
	"trees": [[BURNT_TREE, 3.0], [DEAD_TREE, 2.0]],
	"tree_base": 0.015,
	"tree_grove": 0.14,
	"tree_edge": 0.22,
	"clutter": [[OBSIDIAN, 0.008], [CHARRED_STUMP, 0.006], [SLAG, 0.008]],
	"decor": [[EMBERS, 0.03], [ASH_TUFT, 0.06]],
	"grass_row": ASH_ROW,
	"water_row": LAVA_ROW,
	"plateau_row": ASH_PLATEAU_ROW,
	"pools": 0.3,
}

## Every zone: id, name, level range (0 = safe), outdoor light (tint, default
## white). Haven is a walled rect; the outdoor regions have a style, a label
## cell for the world map and "hearts": circles (x, y, radius) that overlap and
## fade into each other (RegionField), so no region has an edge.
const ZONES: Array[Dictionary] = [
	{"id": &"haven", "name": "Haven", "rect": Rect2i(0, 0, 30, 20), "levels": Vector2i.ZERO},
	{
		"id": &"hearthmeadow",
		"name": "Hearthmeadow",
		"hearts":
		[Vector3(14, 14, 30), Vector3(-24, 22, 25), Vector3(24, 50, 24), Vector3(42, -24, 17)],
		"label": Vector2i(2, 34),
		"levels": Vector2i(1, 3),
		"style": MEADOW_STYLE,
	},
	{
		"id": &"whisperwood",
		"name": "Whisperwood",
		"hearts":
		[Vector3(0, -64, 32), Vector3(-44, -58, 29), Vector3(38, -88, 24), Vector3(-60, -12, 17)],
		"label": Vector2i(-8, -92),
		"levels": Vector2i(3, 5),
		"tint": Color(0.58, 0.66, 0.8),
		"style": WOOD_STYLE,
	},
	{
		"id": &"mirefen",
		"name": "Mirefen",
		"hearts":
		[Vector3(98, 24, 29), Vector3(142, 14, 32), Vector3(74, 58, 14), Vector3(88, -22, 17)],
		"label": Vector2i(122, 20),
		"levels": Vector2i(5, 7),
		"tint": Color(0.74, 0.8, 0.72),
		"fog": 0.3,
		"style": MIRE_STYLE,
	},
	{
		"id": &"ashen_ridge",
		"name": "Ashen Ridge",
		"hearts":
		[Vector3(120, -64, 31), Vector3(160, -78, 30), Vector3(94, -94, 18), Vector3(176, -34, 17)],
		"label": Vector2i(132, -74),
		"levels": Vector2i(7, 9),
		"tint": Color(0.92, 0.78, 0.72),
		"style": ASH_STYLE,
	},
]

## The whole map in cells. Everything outside COAST is sea; the coast stays at
## least 10 cells inside so there is always open water at the edge.
## Round the pools off and drop puddles (LandBuilder._tidy_pools).
const TIDY_POOLS: bool = false
const WORLD: Rect2i = Rect2i(-81, -132, 288, 216)
## The shoreline (clockwise from the north-west), roughened by noise.
const COAST: PackedVector2Array = [
	Vector2(-56, -106),
	Vector2(-30, -119),
	Vector2(0, -110),
	Vector2(24, -120),
	Vector2(50, -114),
	Vector2(64, -98),
	Vector2(80, -113),
	Vector2(108, -121),
	Vector2(138, -112),
	Vector2(160, -118),
	Vector2(184, -102),
	Vector2(193, -78),
	Vector2(176, -58),
	Vector2(186, -34),
	Vector2(195, -8),
	Vector2(186, 18),
	Vector2(170, 30),
	Vector2(162, 52),
	Vector2(140, 63),
	Vector2(126, 52),
	Vector2(118, 41),
	Vector2(109, 53),
	Vector2(96, 68),
	Vector2(72, 72),
	Vector2(50, 63),
	Vector2(30, 72),
	Vector2(2, 71),
	Vector2(-20, 61),
	Vector2(-44, 66),
	Vector2(-64, 48),
	Vector2(-56, 28),
	Vector2(-70, 8),
	Vector2(-67, -18),
	Vector2(-55, -36),
	Vector2(-70, -58),
	Vector2(-71, -86),
]
## Small islands off the coast: center + radii.
const ISLANDS: Array[Array] = [
	[Vector2(-64, 66), Vector2(5, 3.5)],
	[Vector2(122, 70), Vector2(6, 4)],
	[Vector2(64, -120), Vector2(4, 3)],
	[Vector2(192, 42), Vector2(5, 6)],
]
## Mountain ranges: polylines with a width. Landforms inside the regions, not
## walls between them: every gap is a way through.
const RANGES: Array[Dictionary] = [
	{"points": [Vector2(60, -90), Vector2(68, -82), Vector2(70, -74)], "width": 8.0},
	{"points": [Vector2(66, -52), Vector2(72, -42), Vector2(84, -32)], "width": 9.0},
	{"points": [Vector2(-52, -34), Vector2(-42, -28), Vector2(-36, -30)], "width": 7.0},
	{"points": [Vector2(38, -28), Vector2(48, -20), Vector2(56, -22)], "width": 6.0},
	{"points": [Vector2(134, -28), Vector2(146, -34), Vector2(154, -30)], "width": 6.0},
	{"points": [Vector2(156, -100), Vector2(168, -92), Vector2(174, -80)], "width": 9.0},
	{"points": [Vector2(-56, -94), Vector2(-44, -102), Vector2(-32, -106)], "width": 7.0},
]

## Paths (earth, no grass): polylines with a width, rounded into curves unless
## "straight" (rivers and ranges curve too). The first cells next to
## Haven's gates are cobbled.
const PATHS: Array[Dictionary] = [
	# North gate -> fork -> the old quarry (west) / the north pass to Whisperwood.
	{"points": [Vector2(14.5, -1), Vector2(14.5, -8), Vector2(4, -13), Vector2(-24, -13)]},
	{"points": [Vector2(14.5, -8), Vector2(14.5, -34), Vector2(14, -42)], "width": 2.2},
	# South gate -> the Burrows cave (south-east).
	{
		"points":
		[
			Vector2(14.5, 20),
			Vector2(14.5, 29),
			Vector2(30, 32),
			Vector2(40, 40),
			Vector2(49, 40),
			Vector2(49, 38),
		],
		"straight": true,
	},
	# Farm track.
	{
		"points": [Vector2(14.5, 24), Vector2(38.5, 24), Vector2(38.5, 13)],
		"width": 1.6,
		"straight": true
	},
	# Whisperwood: Thornwatch -> the Hollow's mouth (west) / the Moonpool (east).
	{
		"points": [Vector2(14, -42), Vector2(0, -54), Vector2(-16, -60), Vector2(-16, -68)],
		"width": 2.0,
	},
	{"points": [Vector2(14, -42), Vector2(28, -50), Vector2(32, -55)], "width": 1.6},
	# The east causeway: the farm track on to Mirestead, then the Sunken Shrine
	# (north-east) and the old ferry landing (south-east).
	{
		"points": [Vector2(38.5, 24), Vector2(52, 26), Vector2(66, 23), Vector2(80, 21)],
		"width": 2.2,
	},
	{
		"points": [Vector2(80, 21), Vector2(96, 12), Vector2(112, 6), Vector2(126, -2)],
		"width": 1.8,
	},
	{
		"points": [Vector2(80, 21), Vector2(96, 30), Vector2(114, 35), Vector2(116, 42)],
		"width": 1.8,
	},
	# The Cinder Steps: from the shrine north up to Emberwatch, then on to the
	# Obsidian Gate (north) and the smoldering fields (east).
	{
		"points":
		[
			Vector2(122, 1),
			Vector2(117, -6),
			Vector2(113, -18),
			Vector2(112, -30),
			Vector2(110, -40)
		],
		"width": 2.0,
	},
	{
		"points": [Vector2(110, -40), Vector2(112, -54), Vector2(118, -70), Vector2(120, -80)],
		"width": 2.0,
	},
	{"points": [Vector2(110, -40), Vector2(128, -46), Vector2(146, -56)], "width": 1.6},
	# The ring road joins the regions' far ends. West: the quarry -> Gull Point ->
	# the south strand -> the river's lower ford -> Mirefen.
	{
		"points":
		[
			Vector2(-24, -13),
			Vector2(-42, -4),
			Vector2(-54, 10),
			Vector2(-44, 32),
			Vector2(-24, 46),
			Vector2(4, 54),
			Vector2(24, 54),
		],
		"width": 1.8,
	},
	{"points": [Vector2(14.5, 29), Vector2(16, 42), Vector2(24, 54)], "width": 1.8},
	{
		"points":
		[
			Vector2(24, 54),
			Vector2(44, 52),
			Vector2(64, 50),
			Vector2(82, 46),
			Vector2(96, 30),
		],
		"width": 1.8,
	},
	# North-west: the quarry -> up into the old wood -> the Hollow's road.
	{
		"points":
		[
			Vector2(-24, -13),
			Vector2(-32, -24),
			Vector2(-38, -42),
			Vector2(-34, -56),
			Vector2(-16, -60),
		],
		"width": 1.6,
	},
	# The High Pass: the Moonpool -> over the watershed -> Emberwatch.
	{
		"points":
		[
			Vector2(32, -55),
			Vector2(38, -53),
			Vector2(50, -59),
			Vector2(68, -63),
			Vector2(84, -57),
			Vector2(98, -45),
			Vector2(110, -40),
		],
		"width": 1.8,
	},
	# East coast: the shrine -> Cinder Shore -> the smoldering fields.
	{
		"points":
		[
			Vector2(126, -2),
			Vector2(148, -6),
			Vector2(168, -18),
			Vector2(170, -40),
			Vector2(146, -56),
		],
		"width": 1.6,
	},
	# To the plot of land for sale.
	{
		"points": [Vector2(37, 2), Vector2(31.6, 2), Vector2(31.6, 14), Vector2(38, 17)],
		"width": 1.6,
		"straight": true
	},
]
## Piers (cells of boards, over land and sea).
const PIERS: Array[Rect2i] = [Rect2i(115, 41, 3, 12)]
## Big things placed by hand: [middle cell of the bottom row, scenery sprite].
const HOUSES: Array[Array] = [[Vector2i(122, 53), &"ship"]]
## Ships (Ferry): gate name, cell, title. Where they sail is in Lands; you arrive at
## the spawn "Harbor".
const FERRIES: Array[Dictionary] = [
	{
		"name": "OldFerry",
		"cell": Vector2i(117, 51),
		"title": "The Old Ferry",
	},
]

## Ponds: center + radii. Creeks: polylines with a width.
const PONDS: Array[Array] = [
	[Vector2(-17, 18), Vector2(8, 5.5)],
	[Vector2(39, -60), Vector2(6, 4)],
]
const CREEKS: Array[Dictionary] = [
	{
		"points": [Vector2(-17, 22), Vector2(-13, 32), Vector2(-16, 40), Vector2(-14, 64)],
		"width": 1.7
	},
	# The Emberrun: from the central hills south to the sea. Roads ford it.
	{
		"points":
		[
			Vector2(70, -36),
			Vector2(66, -18),
			Vector2(61, -6),
			Vector2(66, 10),
			Vector2(61, 24),
			Vector2(67, 38),
			Vector2(60, 52),
			Vector2(62, 72),
		],
		"width": 3.0
	},
]
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(33, -7)
## Fenced fields: rect, crop per half (west, east), gap cells in the fence.
const FIELDS: Array[Dictionary] = [
	{"rect": Rect2i(33, 3, 12, 10), "gap": [Vector2i(38, 12), Vector2i(39, 12)]},
]
## Rock outcrops: center + radii. Caves sit in the south face of some.
const OUTCROPS: Array[Array] = [
	[Vector2(49, 33), Vector2(6, 4.2)],
	[Vector2(-24, -18), Vector2(6, 4.2)],
	[Vector2(28, -16), Vector2(4, 3)],
	[Vector2(-28, 36), Vector2(4, 3)],
	[Vector2(56, 6), Vector2(3, 4)],
	# Whisperwood: the Hollow's hill and a few rocks.
	[Vector2(-16, -73), Vector2(7, 4.2)],
	[Vector2(42, -40), Vector2(3, 3)],
	[Vector2(-27, -88), Vector2(4, 3)],
	[Vector2(52, -80), Vector2(3, 3)],
]

## Instance entrances (TravelGates): the cell (the doorway, in the bottom row
## of a cliff; the builder raises a hill around it if there is none), the cave
## picture (scenery_sheet.gd CAVES), scene, spawn inside, the spawn
## marker outside (where you come back), title, optional flag lock.
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "BurrowsEntrance",
		"cell": Vector2i(49, 37),
		"scene": "res://src/world/dungeons/burrows.tscn",
		"spawn": "FromHub",
		"outside": "FromBurrows",
		"title": "The Burrows",
		"cave": &"cave_timber",
	},
	{
		"name": "HollowEntrance",
		"cell": Vector2i(-16, -69),
		"scene": "res://src/world/dungeons/hollow.tscn",
		"spawn": "FromHub",
		"outside": "FromHollow",
		"title": "The Hollow",
		"cave": &"cave_roots",
	},
	{
		"name": "HeartEntrance",
		"cell": Vector2i(120, -82),
		"scene": "res://src/world/dungeons/heart.tscn",
		"spawn": "FromRidge",
		"outside": "FromHeart",
		"title": "The Warden's Heart (raid, level 8+)",
		"cave": &"cave_obsidian",
	},
]

## Waystones: id, cell, name. Haven's is known from the start.
const WAYSTONES: Array[Dictionary] = [
	{"id": &"haven", "cell": Vector2i(23, 12), "title": "Haven Waystone", "known": true},
	{"id": &"burrows", "cell": Vector2i(43, 42), "title": "Burrows Waystone"},
	{"id": &"old_quarry", "cell": Vector2i(-14, -11), "title": "Old Quarry Waystone"},
	{"id": &"thornwatch", "cell": Vector2i(19, -41), "title": "Thornwatch Waystone"},
	{"id": &"hollow_mouth", "cell": Vector2i(-10, -64), "title": "Hollow Waystone"},
	{"id": &"mirestead", "cell": Vector2i(84, 17), "title": "Mirestead Waystone"},
	{"id": &"sunken_shrine", "cell": Vector2i(122, 0), "title": "Shrine Waystone"},
	{"id": &"emberwatch", "cell": Vector2i(114, -41), "title": "Emberwatch Waystone"},
	{"id": &"obsidian_gate", "cell": Vector2i(126, -78), "title": "Obsidian Gate Waystone"},
	{"id": &"old_ferry", "cell": Vector2i(121, 35), "title": "Old Ferry Waystone"},
]

## Named places (Landmark nodes) that EXPLORE quest objectives point at.
const LANDMARKS: Array[Dictionary] = [
	{"id": &"thornwatch", "cell": Vector2i(14, -44), "title": "Thornwatch"},
	{"id": &"moonpool", "cell": Vector2i(33, -57), "title": "The Moonpool", "radius": 72.0},
	{"id": &"hollow_mouth", "cell": Vector2i(-16, -67), "title": "The Hollow's Mouth"},
	{"id": &"mirestead", "cell": Vector2i(79, 19), "title": "Mirestead"},
	{"id": &"sunken_shrine", "cell": Vector2i(128, -5), "title": "The Sunken Shrine"},
	{"id": &"ferry_landing", "cell": Vector2i(117, 37), "title": "The Old Ferry"},
	{"id": &"cinder_steps", "cell": Vector2i(112, -28), "title": "The Cinder Steps"},
	{"id": &"emberwatch", "cell": Vector2i(108, -40), "title": "Emberwatch"},
	{"id": &"obsidian_gate", "cell": Vector2i(120, -80), "title": "The Obsidian Gate"},
	{"id": &"gull_point", "cell": Vector2i(-55, 10), "title": "Gull Point"},
	{"id": &"south_strand", "cell": Vector2i(24, 56), "title": "The South Strand"},
	{"id": &"high_pass", "cell": Vector2i(68, -63), "title": "The High Pass"},
	{"id": &"cinder_shore", "cell": Vector2i(171, -38), "title": "Cinder Shore"},
]
## Fixed props [cell, atlas tile or scenery group] and lights [cell, radius, color].
const PROPS: Array[Array] = [
	[Vector2i(12, -45), CAMPFIRE],
	[Vector2i(10, -45), LOG],
	# Mirestead's fire.
	[Vector2i(77, 18), CAMPFIRE],
	[Vector2i(75, 18), LOG],
	# The Sunken Shrine: a ring of old pillars.
	[Vector2i(124, -8), PILLAR],
	[Vector2i(128, -10), PILLAR],
	[Vector2i(132, -8), PILLAR],
	[Vector2i(124, -3), PILLAR],
	[Vector2i(132, -3), PILLAR],
	# Emberwatch's fire.
	[Vector2i(106, -41), CAMPFIRE],
	[Vector2i(104, -41), LOG],
	# Haven's fire by the south benches (a rest spot).
	[Vector2i(8, 17), CAMPFIRE],
]
const LIGHTS: Array[Array] = [
	[Vector2i(12, -45), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(77, 18), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(128, -6), 64, Color(0.5, 1.0, 0.8)],
	[Vector2i(106, -41), 80, Color(1.0, 0.7, 0.4)],
	[Vector2i(120, -83), 72, Color(1.0, 0.45, 0.3)],
	# Haven's wall torches (haven_painter.gd TORCH_COLUMNS), lit at night.
	[Vector2i(3, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(7, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(12, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(18, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(23, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(27, 1), 56, Color(1.0, 0.72, 0.4)],
	[Vector2i(8, 17), 72, Color(1.0, 0.7, 0.4)],
]
## Campfires to rest at (RestSpot): Haven, Thornwatch, Mirestead, Emberwatch.
const RESTS: Array[Vector2i] = [
	Vector2i(8, 17), Vector2i(12, -45), Vector2i(77, 18), Vector2i(106, -41)
]

## Gathering nodes (GatherNode): [cell, kind] where kind is a
## data/gathering/<kind>.tres. One herb per zone; veins by the rocks, one
## metal per stretch of the land (mining_content.gd).
const GATHER: Array[Array] = [
	# Hearthmeadow: sunleaf; iron veins at the old quarry and the north rocks.
	[Vector2i(-3, 24), &"sunleaf"],
	[Vector2i(5, -6), &"sunleaf"],
	[Vector2i(-12, -7), &"sunleaf"],
	[Vector2i(22, 27), &"sunleaf"],
	[Vector2i(40, 30), &"sunleaf"],
	[Vector2i(-21, 6), &"sunleaf"],
	[Vector2i(50, -12), &"sunleaf"],
	[Vector2i(40, 45), &"sunleaf"],
	[Vector2i(-28, -12), &"iron_vein"],
	[Vector2i(-18, -12), &"iron_vein"],
	[Vector2i(28, -12), &"iron_vein"],
	# Whisperwood: glowcaps in the dark.
	[Vector2i(-2, -40), &"glowcap"],
	[Vector2i(20, -56), &"glowcap"],
	[Vector2i(-22, -44), &"glowcap"],
	[Vector2i(8, -74), &"glowcap"],
	[Vector2i(36, -72), &"glowcap"],
	[Vector2i(-28, -70), &"glowcap"],
	[Vector2i(46, -72), &"glowcap"],
	[Vector2i(-6, -90), &"glowcap"],
	# Moonpetals (open only at night): the meadow and around the Moonpool.
	[Vector2i(-20, 30), &"moonpetal"],
	[Vector2i(12, 30), &"moonpetal"],
	[Vector2i(44, 4), &"moonpetal"],
	[Vector2i(-8, -20), &"moonpetal"],
	[Vector2i(28, -61), &"moonpetal"],
	[Vector2i(42, -55), &"moonpetal"],
	[Vector2i(28, -52), &"moonpetal"],
	[Vector2i(38, -52), &"moonpetal"],
	# Mirefen: bogbloom.
	[Vector2i(72, 12), &"bogbloom"],
	[Vector2i(88, 32), &"bogbloom"],
	[Vector2i(100, 10), &"bogbloom"],
	[Vector2i(108, 28), &"bogbloom"],
	[Vector2i(126, 30), &"bogbloom"],
	[Vector2i(134, 10), &"bogbloom"],
	[Vector2i(150, 6), &"bogbloom"],
	[Vector2i(150, 36), &"bogbloom"],
	# Ashen Ridge: emberroot; iron veins in the rocks.
	[Vector2i(98, -36), &"emberroot"],
	[Vector2i(116, -48), &"emberroot"],
	[Vector2i(134, -40), &"emberroot"],
	[Vector2i(92, -76), &"emberroot"],
	[Vector2i(112, -88), &"emberroot"],
	[Vector2i(150, -60), &"emberroot"],
	[Vector2i(140, -84), &"emberroot"],
	[Vector2i(100, -60), &"iron_vein"],
	[Vector2i(136, -66), &"iron_vein"],
	# The outer lands.
	[Vector2i(-40, 18), &"sunleaf"],
	[Vector2i(-46, 40), &"sunleaf"],
	[Vector2i(14, 64), &"sunleaf"],
	[Vector2i(-50, -60), &"glowcap"],
	[Vector2i(-34, -96), &"glowcap"],
	[Vector2i(28, -108), &"glowcap"],
	[Vector2i(86, 56), &"bogbloom"],
	[Vector2i(146, 54), &"bogbloom"],
	[Vector2i(180, 0), &"bogbloom"],
	[Vector2i(178, -90), &"emberroot"],
	[Vector2i(120, -106), &"emberroot"],
	# Hearthmeadow: more iron, by the quarry, the Burrows and the hills around.
	[Vector2i(-23, -11), &"iron_vein"],
	[Vector2i(49, 43), &"iron_vein"],
	[Vector2i(38, -25), &"iron_vein"],
	[Vector2i(55, -21), &"iron_vein"],
	[Vector2i(47, -38), &"iron_vein"],
	[Vector2i(60, 4), &"iron_vein"],
	[Vector2i(-32, 31), &"iron_vein"],
	# Coal: Whisperwood's rocks and the dry edges of Mirefen.
	[Vector2i(66, -71), &"coal_vein"],
	[Vector2i(-43, -23), &"coal_vein"],
	[Vector2i(-51, -92), &"coal_vein"],
	[Vector2i(68, -91), &"coal_vein"],
	[Vector2i(-8, -70), &"coal_vein"],
	[Vector2i(-48, -39), &"coal_vein"],
	[Vector2i(-22, -85), &"coal_vein"],
	[Vector2i(-44, -106), &"coal_vein"],
	[Vector2i(154, -27), &"coal_vein"],
	[Vector2i(83, -27), &"coal_vein"],
	[Vector2i(130, -24), &"coal_vein"],
	[Vector2i(57, 37), &"coal_vein"],
	[Vector2i(85, -39), &"coal_vein"],
	[Vector2i(75, -33), &"coal_vein"],
	[Vector2i(141, -27), &"coal_vein"],
	# Ashen Ridge: obsidian where the lava cooled, and iron.
	[Vector2i(159, -94), &"obsidian_vein"],
	[Vector2i(174, -74), &"obsidian_vein"],
	[Vector2i(74, -52), &"obsidian_vein"],
	[Vector2i(170, -101), &"obsidian_vein"],
	[Vector2i(146, -39), &"obsidian_vein"],
	[Vector2i(166, -83), &"obsidian_vein"],
	[Vector2i(75, -80), &"obsidian_vein"],
	[Vector2i(127, -84), &"obsidian_vein"],
	[Vector2i(158, -106), &"iron_vein"],
	[Vector2i(74, -72), &"iron_vein"],
	[Vector2i(155, -35), &"iron_vein"],
]

## Water with fish (FishingWater): [kind, water, ripples, cells to look in] where kind
## is a data/gathering/<kind>.tres and water is sea, fresh, bog or lava. The builder
## finds the banks (fishing_spots.gd).
const FISHING: Array[Array] = [
	[&"fish_dace", "fresh", 2, Rect2i(-28, 10, 24, 16)],
	[&"fish_dace", "fresh", 2, Rect2i(-24, 26, 18, 42)],
	[&"fish_dace", "fresh", 2, Rect2i(54, -36, 20, 36)],
	[&"fish_dace", "fresh", 2, Rect2i(54, 0, 20, 34)],
	[&"fish_herring", "sea", 3, Rect2i(-74, -10, 34, 64)],
	[&"fish_herring", "sea", 3, Rect2i(-10, 50, 64, 32)],
	[&"fish_herring", "sea", 2, Rect2i(100, 34, 40, 34)],
	[&"fish_herring", "sea", 2, Rect2i(-76, -110, 34, 80)],
	# The Moonpool: eels at night, dace by day.
	[&"fish_moon_eel", "fresh", 2, Rect2i(30, -68, 18, 16)],
	[&"fish_dace", "fresh", 1, Rect2i(30, -68, 18, 16)],
	[&"fish_mudwhisker", "bog", 2, Rect2i(66, -20, 34, 32)],
	[&"fish_mudwhisker", "bog", 2, Rect2i(66, 12, 34, 34)],
	[&"fish_mudwhisker", "bog", 2, Rect2i(100, -20, 34, 60)],
	[&"fish_mudwhisker", "bog", 2, Rect2i(134, -24, 44, 66)],
	[&"fish_cinderfin", "lava", 2, Rect2i(74, -100, 34, 66)],
	[&"fish_cinderfin", "lava", 2, Rect2i(108, -72, 34, 40)],
	[&"fish_cinderfin", "lava", 2, Rect2i(142, -100, 40, 64)],
]

## Enemy camps: cell, members (enemy ids), level.
const CAMPS: Array[Dictionary] = [
	{"cell": Vector2i(-7, 12), "members": [&"dewling", &"dewling", &"dewling"], "level": 1},
	{"cell": Vector2i(-14, 4), "members": [&"dewling", &"dewling"], "level": 1},
	{"cell": Vector2i(-26, 24), "members": [&"dewling", &"dewling"], "level": 1},
	{"cell": Vector2i(8, 38), "members": [&"thornback_boar", &"dewling", &"dewling"], "level": 2},
	{"cell": Vector2i(24, 40), "members": [&"thornback_boar", &"thornback_boar"], "level": 2},
	{"cell": Vector2i(48, 18), "members": [&"thornback_boar", &"thornback_boar"], "level": 2},
	{
		"cell": Vector2i(30, 40),
		"members": [&"cave_spider", &"cave_spider", &"cave_spider"],
		"level": 3
	},
	{
		"cell": Vector2i(-22, -5),
		"members": [&"thornback_boar", &"thornback_boar", &"dewling"],
		"level": 3
	},
	{"cell": Vector2i(2, -18), "members": [&"thornback_boar", &"thornback_boar"], "level": 3},
	# Whisperwood (3–5).
	{
		"cell": Vector2i(4, -34),
		"members": [&"cave_spider", &"cave_spider", &"cave_spider"],
		"level": 3
	},
	{"cell": Vector2i(26, -34), "members": [&"duskfang", &"duskfang"], "level": 3},
	{
		"cell": Vector2i(-10, -46),
		"members": [&"barkling", &"cave_spider", &"cave_spider"],
		"level": 4
	},
	{"cell": Vector2i(-26, -56), "members": [&"duskfang", &"duskfang", &"duskfang"], "level": 4},
	{"cell": Vector2i(4, -64), "members": [&"barkling", &"barkling", &"barkling"], "level": 4},
	{"cell": Vector2i(26, -46), "members": [&"wisp", &"wisp"], "level": 4},
	{"cell": Vector2i(46, -68), "members": [&"wisp", &"wisp", &"barkling"], "level": 5},
	{"cell": Vector2i(-6, -84), "members": [&"hollow_shade", &"wisp"], "level": 5},
	{"cell": Vector2i(20, -80), "members": [&"barkling", &"barkling"], "level": 5},
	{"cell": Vector2i(48, -88), "members": [&"duskfang", &"duskfang", &"duskfang"], "level": 5},
	# Mirefen (5–7).
	{"cell": Vector2i(70, 30), "members": [&"bog_lurker", &"bog_lurker"], "level": 5},
	{"cell": Vector2i(76, 4), "members": [&"wisp", &"wisp", &"bog_lurker"], "level": 5},
	{
		"cell": Vector2i(92, 22),
		"members": [&"bog_lurker", &"bog_lurker", &"bog_lurker"],
		"level": 5
	},
	{"cell": Vector2i(98, 2), "members": [&"marsh_shade", &"bog_lurker"], "level": 6},
	{
		"cell": Vector2i(104, 38),
		"members": [&"bog_lurker", &"bog_lurker", &"marsh_shade"],
		"level": 6
	},
	{"cell": Vector2i(112, 16), "members": [&"marsh_shade", &"marsh_shade"], "level": 6},
	{"cell": Vector2i(140, 24), "members": [&"bog_lurker", &"bog_lurker", &"wisp"], "level": 6},
	{
		"cell": Vector2i(118, -14),
		"members": [&"marsh_shade", &"marsh_shade", &"bog_lurker"],
		"level": 7
	},
	{"cell": Vector2i(138, -2), "members": [&"marsh_shade", &"hollow_shade"], "level": 7},
	{
		"cell": Vector2i(146, -16),
		"members": [&"bog_lurker", &"bog_lurker", &"marsh_shade"],
		"level": 7
	},
	# Ashen Ridge (7–9).
	{"cell": Vector2i(104, -32), "members": [&"cinder_imp", &"cinder_imp"], "level": 7},
	{"cell": Vector2i(122, -36), "members": [&"ashscale", &"ashscale", &"cinder_imp"], "level": 7},
	{"cell": Vector2i(96, -50), "members": [&"stone_sentinel"], "level": 7},
	{"cell": Vector2i(126, -56), "members": [&"cinder_imp", &"stone_sentinel"], "level": 8},
	{"cell": Vector2i(142, -48), "members": [&"cinder_imp", &"cinder_imp", &"wisp"], "level": 8},
	{"cell": Vector2i(84, -66), "members": [&"ashscale", &"ashscale"], "level": 8},
	{"cell": Vector2i(106, -70), "members": [&"ashscale", &"ashscale", &"cinder_imp"], "level": 8},
	{"cell": Vector2i(146, -72), "members": [&"stone_sentinel", &"stone_sentinel"], "level": 9},
	{
		"cell": Vector2i(132, -88),
		"members": [&"ashscale", &"cinder_imp", &"stone_sentinel"],
		"level": 9
	},
	{
		"cell": Vector2i(80, -88),
		"members": [&"hollow_shade", &"cinder_imp", &"cinder_imp"],
		"level": 9
	},
	# Night-only camps ("night": out from dusk to dawn): wisps and shades.
	# Listed last so the day camps keep their node names (Camp1..).
	{"cell": Vector2i(-10, 28), "members": [&"wisp", &"wisp"], "level": 2, "night": true},
	{"cell": Vector2i(55, -8), "members": [&"wisp", &"wisp"], "level": 3, "night": true},
	{"cell": Vector2i(12, -50), "members": [&"hollow_shade", &"wisp"], "level": 4, "night": true},
	{
		"cell": Vector2i(36, -84),
		"members": [&"hollow_shade", &"hollow_shade"],
		"level": 5,
		"night": true
	},
	{
		"cell": Vector2i(86, -10),
		"members": [&"marsh_shade", &"marsh_shade", &"wisp"],
		"level": 6,
		"night": true
	},
	{"cell": Vector2i(124, 30), "members": [&"marsh_shade", &"wisp"], "level": 7, "night": true},
	{"cell": Vector2i(116, -50), "members": [&"hollow_shade", &"wisp"], "level": 8, "night": true},
	{
		"cell": Vector2i(94, -82),
		"members": [&"hollow_shade", &"hollow_shade"],
		"level": 9,
		"night": true
	},
	# Patrols ("route": waypoint cells, walked back and forth along the roads;
	# "cell" is the first waypoint). Listed last, like the night camps.
	{
		"cell": Vector2i(4, -13),
		"route": [Vector2i(4, -13), Vector2i(-20, -13)],
		"members": [&"dewling", &"dewling", &"dewling"],
		"level": 1
	},
	{
		"cell": Vector2i(30, 32),
		"route": [Vector2i(30, 32), Vector2i(40, 40), Vector2i(47, 40)],
		"members": [&"thornback_boar", &"thornback_boar"],
		"level": 2
	},
	{
		"cell": Vector2i(1, -53),
		"route": [Vector2i(1, -53), Vector2i(-15, -60), Vector2i(-16, -63)],
		"members": [&"duskfang", &"duskfang"],
		"level": 4
	},
	{
		"cell": Vector2i(96, 12),
		"route": [Vector2i(96, 12), Vector2i(112, 6), Vector2i(123, 0)],
		"members": [&"marsh_shade", &"marsh_shade"],
		"level": 6
	},
	{
		"cell": Vector2i(112, -54),
		"route": [Vector2i(112, -54), Vector2i(118, -70)],
		"members": [&"cinder_imp", &"cinder_imp", &"cinder_imp"],
		"level": 8
	},
	{
		"cell": Vector2i(128, -46),
		"route": [Vector2i(128, -46), Vector2i(146, -56)],
		"members": [&"cinder_imp", &"stone_sentinel"],
		"level": 8
	},
	# The outer lands. New camps go last, so older ones keep their names.
	{"cell": Vector2i(-34, 2), "members": [&"dewling", &"dewling"], "level": 1},
	{"cell": Vector2i(-50, 24), "members": [&"dewling", &"dewling", &"dewling"], "level": 1},
	{"cell": Vector2i(-34, 44), "members": [&"thornback_boar", &"dewling"], "level": 2},
	{"cell": Vector2i(36, 56), "members": [&"thornback_boar", &"thornback_boar"], "level": 3},
	{"cell": Vector2i(4, 62), "members": [&"dewling", &"dewling", &"dewling"], "level": 2},
	{"cell": Vector2i(-44, -46), "members": [&"barkling", &"cave_spider"], "level": 4},
	{"cell": Vector2i(-54, -70), "members": [&"barkling", &"barkling"], "level": 4},
	{
		"cell": Vector2i(-44, -88),
		"members": [&"cave_spider", &"cave_spider", &"cave_spider"],
		"level": 5
	},
	{"cell": Vector2i(14, -102), "members": [&"hollow_shade", &"wisp"], "level": 5},
	{"cell": Vector2i(42, -102), "members": [&"barkling", &"barkling", &"wisp"], "level": 5},
	{"cell": Vector2i(58, -62), "members": [&"barkling", &"cinder_imp"], "level": 6},
	{"cell": Vector2i(82, -50), "members": [&"cinder_imp", &"cinder_imp"], "level": 7},
	{"cell": Vector2i(76, 56), "members": [&"bog_lurker", &"bog_lurker"], "level": 5},
	{
		"cell": Vector2i(150, 46),
		"members": [&"bog_lurker", &"marsh_shade", &"marsh_shade"],
		"level": 7
	},
	{"cell": Vector2i(170, 8), "members": [&"marsh_shade", &"marsh_shade"], "level": 7},
	{"cell": Vector2i(160, -20), "members": [&"marsh_shade", &"cinder_imp"], "level": 7},
	{
		"cell": Vector2i(168, -62),
		"members": [&"cinder_imp", &"cinder_imp", &"stone_sentinel"],
		"level": 9
	},
	{"cell": Vector2i(150, -108), "members": [&"stone_sentinel", &"stone_sentinel"], "level": 9},
	{
		"cell": Vector2i(102, -108),
		"members": [&"cinder_imp", &"cinder_imp", &"hollow_shade"],
		"level": 9
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"dewling": "res://src/entities/enemies/dewling.tscn",
	&"thornback_boar": "res://src/entities/enemies/thornback_boar.tscn",
	&"cave_spider": "res://src/entities/enemies/cave_spider.tscn",
	&"barkling": "res://src/entities/enemies/barkling.tscn",
	&"wisp": "res://src/entities/enemies/wisp.tscn",
	&"hollow_shade": "res://src/entities/enemies/hollow_shade.tscn",
	&"bog_lurker": "res://src/entities/enemies/bog_lurker.tscn",
	&"marsh_shade": "res://src/entities/enemies/marsh_shade.tscn",
	&"cinder_imp": "res://src/entities/enemies/cinder_imp.tscn",
	&"stone_sentinel": "res://src/entities/enemies/stone_sentinel.tscn",
	&"duskfang": "res://src/entities/enemies/duskfang.tscn",
	&"ashscale": "res://src/entities/enemies/ashscale.tscn",
}

## Spawn markers (cells; placed at the cell's center).
const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(15, 14),
	"Revive": Vector2(14, 11),
	"FromBurrows": Vector2(49, 38),
	"FromHollow": Vector2(-16, -67),
	"FromHeart": Vector2(120, -80),
	"Harbor": Vector2(116, 49),
}

## Townsfolk and services (pixel positions; Haven's as before the open world).
const PLAYER_START: Vector2 = Vector2(248, 232)
const NPCS: Array[Dictionary] = [
	{"name": "Merchant", "pos": Vector2(88, 94), "display": "Brannoc", "row": 6, "prompt": "Trade"},
	{
		"name": "Elder",
		"pos": Vector2(216, 168),
		"display": "Elder Maribel",
		"row": 8,
		"lines":
		[
			(
				"The caves are quieter thanks to you.\\nBut the Warden still breathes,"
				+ " under Ashen Ridge."
			),
			"Rest, trade, and go back out when you're ready.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(408, 104),
		"display": "Tovin the Smith",
		"row": 7,
		"flip": true,
		"lines":
		[
			"Forge is roaring again, thanks to that ore.",
			"Use my anvil any time. Ore and spider silk make good steel and grips.",
			"The rare stuff needs Shade Essence from the Hollow, and a practiced hand.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(392, 96),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	# Wren's herb garden, west side of Haven.
	{
		"name": "Herbalist",
		"pos": Vector2(40, 136),
		"display": "Wren the Herbalist",
		"row": 12,
		"lines":
		[
			"Sunleaf in the meadow, glowcaps in the wood, bogbloom in the marsh.",
			"Bring me herbs and use my cauldron. Potions are cheaper than funerals.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(64, 152),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(376, 152),
		"display": "Ansel the Tanner",
		"row": 44,
		"flip": true,
		"lines":
		[
			"Metal stops the blow. Leather was never there when it landed.",
			"Any beast you put down, skin it. My workbench does the rest.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(360, 152),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Angler",
		"pos": Vector2(56, 216),
		"display": "Old Tarn",
		"row": 55,
		"lines":
		[
			"Rings on the water mean fish under it. The rest is patience.",
			"There's fish in every water. Even the kind you shouldn't put a hand in.",
		],
	},
	{
		"name": "StashChest",
		"pos": Vector2(456, 120),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	# Thornwatch, the scouts' camp in Whisperwood.
	{
		"name": "Scout",
		"pos": Vector2(232, -720),
		"display": "Scout Fenna",
		"row": 9,
		"flip": true,
		"lines":
		[
			"Keep your voice down. The trees listen, and some of them walk.",
			"The Hollow's mouth is west of here, past the barkling thickets.",
		],
	},
	# Mirestead, the last dry ground before the marsh.
	{
		"name": "Bogwarden",
		"pos": Vector2(1272, 312),
		"display": "Bogwarden Hale",
		"row": 10,
		"lines":
		[
			"Mind where you step. Half this marsh is mud, and the mud has teeth.",
			"If the ground looks at you, run. Or hit it. Hitting works.",
		],
	},
	# Emberwatch, the watch post on Ashen Ridge.
	{
		"name": "Ashkeeper",
		"pos": Vector2(1752, -632),
		"display": "Ashkeeper Corin",
		"row": 11,
		"lines":
		[
			"Ash in your hair, embers in your boots. Welcome to the ridge.",
			"The Obsidian Gate is north. What sleeps under it doesn't sleep well.",
		],
	},
]
