extends RefCounted
## Where everything is in the Rootvault, for tools/content/open_dungeon_builder.gd (all
## in map cells; format: hollow_layout.gd). The drowned city kept its storms in jars,
## under lock. Then the jungle's roots found the way in and drank them. Earthing is
## where the menders of Rodwatch live who went down to ask it, politely, to stop.
##
## The way through is a wheel: the last lair is in the middle and the halls go round
## it. In at the Cloven Stair in the west; the Lockkeeper is north, Ashlar north-east,
## Mother Static east. Two dead bosses open the vault door, from the south.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "vault"
const TITLE: String = "The Rootvault"
const FLAG: String = "reached_vault"
const EXIT: String = "FromVault"
const LEVELS: Vector2i = Vector2i(15, 16)
const SIZE: Vector2i = Vector2i(124, 110)
const SHOP: String = "res://data/shops/vault_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/greenmaw.tscn"
const DARKNESS: Color = Color(0.4, 0.46, 0.62)
const THEME: String = "vault"
const TOWN: String = "Earthing"
const LIQUID: String = "sap"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "rod_hut"
const BANNER: String = "vault_banner"

const REGIONS: Array[Array] = [
	["The Cloven Stair", Vector2i(16, 58), Vector2(10, 7), "ruin"],
	["Earthing", Vector2i(28, 90), Vector2(17, 9), "town"],
	["The Tumbler Halls", Vector2i(64, 88), Vector2(17, 10), "ruin"],
	["The Leaking Cells", Vector2i(102, 86), Vector2(14, 11), "flood"],
	["The Root Galleries", Vector2i(22, 24), Vector2(14, 10), "moss"],
	["The Rod Garden", Vector2i(86, 33), Vector2(13, 8), "ash"],
]
const LAIRS: Array[Array] = [
	["Strongroom", "The Strongroom", Rect2i(48, 7, 22, 14), "lockkeeper", 15, Vector2i(59, 12)],
	["BrokenRoof", "The Broken Roof", Rect2i(98, 6, 21, 14), "twice_struck", 15, Vector2i(109, 11)],
	[
		"EngineHall",
		"The Engine Hall",
		Rect2i(96, 51, 23, 14),
		"mother_static",
		15,
		Vector2i(107, 57)
	],
	["Heartwood", "The Heartwood", Rect2i(48, 43, 28, 18), "taproot", 16, Vector2i(62, 50)],
]
const LIEUTENANTS: Array[String] = ["lockkeeper", "mother_static", "twice_struck"]
const FINAL: String = "taproot"
const WAYS: Array[Array] = [
	[4, Vector2i(16, 58), Vector2i(15, 74), Vector2i(28, 90)],
	[4, Vector2i(28, 90), Vector2i(46, 92), Vector2i(64, 88)],
	[4, Vector2i(62, 88), Vector2i(62, 55)],
	[4, Vector2i(64, 88), Vector2i(82, 93), Vector2i(102, 86)],
	[4, Vector2i(102, 86), Vector2i(108, 74), Vector2i(107, 60)],
	[4, Vector2i(16, 58), Vector2i(13, 41), Vector2i(22, 24)],
	[4, Vector2i(22, 24), Vector2i(38, 17), Vector2i(52, 15)],
	[4, Vector2i(67, 15), Vector2i(78, 21), Vector2i(86, 33)],
	[4, Vector2i(86, 33), Vector2i(103, 27), Vector2i(108, 15)],
	[4, Vector2i(86, 33), Vector2i(90, 46), Vector2i(101, 57)],
	[3, Vector2i(16, 58), Vector2i(31, 63), Vector2i(41, 74), Vector2i(54, 84)],
	[3, Vector2i(22, 24), Vector2i(35, 37), Vector2i(38, 50), Vector2i(31, 63)],
]
const ROADS: Array[Array] = [
	[Vector2i(16, 58), Vector2i(15, 74), Vector2i(28, 90)],
	[Vector2i(28, 90), Vector2i(46, 92), Vector2i(62, 88), Vector2i(62, 71)],
]
const POOLS: Array[Array] = [
	[Vector2i(94, 82), Vector2(3.4, 2.0)],
	[Vector2i(109, 90), Vector2(3.4, 2.0)],
	[Vector2i(98, 93), Vector2(2.8, 1.6)],
	[Vector2i(110, 81), Vector2(2.4, 1.4)],
	[Vector2i(14, 27), Vector2(3.2, 1.9)],
	[Vector2i(28, 18), Vector2(2.6, 1.5)],
	[Vector2i(74, 91), Vector2(2.6, 1.5)],
	[Vector2i(54, 92), Vector2(2.4, 1.4)],
	[Vector2i(80, 29), Vector2(2.4, 1.4)],
	[Vector2i(40, 94), Vector2(2.2, 1.3)],
	[Vector2i(53, 48), Vector2(2.6, 1.5)],
	[Vector2i(71, 48), Vector2(2.6, 1.5)],
	[Vector2i(101, 55), Vector2(2.4, 1.4)],
	[Vector2i(114, 55), Vector2(2.4, 1.4)],
]

const SENTRY: String = "copper_sentry"
const COIL: String = "coilback"
const WICK: String = "stormwick"
const KNOT: String = "knotling"
const NEST: String = "spark_knot"
const TOAD: String = "sparktoad"
const ENEMIES: Dictionary[String, String] = {
	SENTRY: "res://src/entities/enemies/copper_sentry.tscn",
	COIL: "res://src/entities/enemies/coilback.tscn",
	WICK: "res://src/entities/enemies/stormwick.tscn",
	KNOT: "res://src/entities/enemies/knotling.tscn",
	NEST: "res://src/entities/enemies/nest/spark_knot.tscn",
	TOAD: "res://src/entities/enemies/sparktoad.tscn",
	"lockkeeper": "res://src/entities/enemies/boss/lockkeeper.tscn",
	"mother_static": "res://src/entities/enemies/boss/mother_static.tscn",
	"twice_struck": "res://src/entities/enemies/boss/twice_struck.tscn",
	"taproot": "res://src/entities/enemies/boss/taproot.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(11, 20), &"rich_red_gold_vein"],
	[Vector2i(32, 28), &"rich_amber_vein"],
	[Vector2i(94, 37), &"rich_red_gold_vein"],
	[Vector2i(113, 85), &"rich_red_gold_vein"],
	[Vector2i(72, 95), &"rich_amber_vein"],
]
const CAMPS: Array[Array] = [
	# The Tumbler Halls
	[Vector2i(53, 88), 15, [SENTRY, SENTRY], ""],
	[Vector2i(72, 86), 15, [SENTRY, WICK], ""],
	[Vector2i(63, 94), 15, [COIL, COIL, KNOT], ""],
	# The Leaking Cells
	[Vector2i(97, 87), 15, [TOAD, COIL], ""],
	[Vector2i(105, 81), 15, [WICK, SENTRY], ""],
	[Vector2i(104, 92), 15, [TOAD, TOAD, WICK], ""],
	# The Root Galleries: break the knots or they keep dropping
	[Vector2i(16, 21), 15, [NEST, KNOT, KNOT], ""],
	[Vector2i(27, 23), 15, [NEST, WICK], ""],
	[Vector2i(20, 30), 15, [NEST, KNOT, COIL], ""],
	# The Rod Garden
	[Vector2i(79, 34), 15, [WICK, SENTRY], ""],
	[Vector2i(91, 30), 15, [WICK, COIL, COIL], ""],
	[Vector2i(84, 38), 15, [NEST, NEST], ""],
	# Patrols
	[Vector2i(13, 41), 15, [KNOT, KNOT], [Vector2i(14, 46), Vector2i(14, 37)]],
	[Vector2i(37, 45), 15, [SENTRY, KNOT], [Vector2i(37, 41), Vector2i(37, 53)]],
	[Vector2i(41, 74), 15, [SENTRY, WICK], [Vector2i(37, 70), Vector2i(47, 79)]],
	[Vector2i(108, 74), 15, [COIL, KNOT], [Vector2i(107, 77), Vector2i(107, 70)]],
]
const WAYSTONES: Array[Array] = [
	["vault_stair", "Cloven Stair Waystone", Vector2i(12, 61), true],
	["vault_earthing", "Earthing Waystone", Vector2i(34, 93), false],
	["vault_tumblers", "Tumbler Waystone", Vector2i(66, 82), false],
]
const LANDMARKS: Array[Array] = [["earthing", "Earthing", Vector2i(28, 90)]]
const REST: Vector2i = Vector2i(24, 93)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(14, 58), "FromHub": Vector2i(14, 58)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(11, 55),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromVault",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(72, 57),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromVault",
		"Return",
		"Waystone: back outside",
		"Heartwood",
		"Roots hold the waystone shut, and the roots are still being told to."
	],
]
const SEAL_TITLE: String = "The vault door"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(61, 69)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(58, 81), Vector2i(58, 84), Vector2i(67, 85)]

const NPCS: Array[Array] = [
	[
		"Grounder",
		"Grounder Maeve",
		Vector2i(26, 87),
		"grounder",
		[
			"Everything down here wants to be somewhere lower. Lightning, water, us. We put in rods.",
			"Rubber soles, wooden spoons, and never shake hands. Welcome to Earthing.",
		]
	],
	["Trader", "Coppermonger Ansel", Vector2i(37, 88), "coppermonger", []],
	[
		"Apprentice",
		"Fuse",
		Vector2i(19, 88),
		"apprentice",
		[
			"The toad's not angry. She just goes off. Watch her throat: if it lights, move.",
			"Ashlar was our best. It hit him once and he said ow. It hit him twice and he said more.",
			"The big root looks at you before it does anything. I'd rather it didn't look at you.",
		]
	],
]
const STASH: Vector2i = Vector2i(39, 92)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(20, 61)

const PLACED: Array[Array] = [
	# Earthing
	["rod_hut", Vector2i(17, 86)],
	["rod_hut", Vector2i(22, 84)],
	["rod_hut", Vector2i(32, 84)],
	["rod_hut", Vector2i(41, 87)],
	["rod_hut", Vector2i(20, 96)],
	["market_stall", Vector2i(37, 85)],
	["copper_pylon", Vector2i(28, 86)],
	["storm_jar", Vector2i(29, 96)],
	["coil_lamp", Vector2i(23, 88)],
	["coil_lamp", Vector2i(32, 88)],
	["coil_lamp", Vector2i(14, 90)],
	["coil_lamp", Vector2i(33, 97)],
	# The Cloven Stair
	["root_arch", Vector2i(16, 54)],
	["vault_pillar", Vector2i(9, 59)],
	["coil_lamp", Vector2i(20, 55)],
	["coil_lamp", Vector2i(15, 63)],
	# The Tumbler Halls: broken gates in a row, like the inside of a lock
	["broken_gate", Vector2i(56, 81)],
	["broken_gate", Vector2i(70, 82)],
	["broken_gate", Vector2i(49, 91)],
	["broken_gate", Vector2i(77, 88)],
	["vault_pillar", Vector2i(59, 90)],
	["vault_pillar", Vector2i(68, 91)],
	["storm_idol", Vector2i(75, 84)],
	["coil_lamp", Vector2i(57, 87)],
	["coil_lamp", Vector2i(67, 95)],
	["coil_lamp", Vector2i(51, 84)],
	# The Leaking Cells
	["storm_jar", Vector2i(98, 80)],
	["storm_jar", Vector2i(102, 79)],
	["storm_jar", Vector2i(107, 86)],
	["vault_pillar", Vector2i(92, 88)],
	["vault_pillar", Vector2i(113, 88)],
	["coil_lamp", Vector2i(100, 90)],
	["coil_lamp", Vector2i(96, 79)],
	# The Root Galleries
	["root_arch", Vector2i(21, 18)],
	["root_arch", Vector2i(12, 24)],
	["root_arch", Vector2i(31, 24)],
	["root_knot", Vector2i(24, 28)],
	["root_knot", Vector2i(16, 32)],
	["coil_lamp", Vector2i(20, 25)],
	["coil_lamp", Vector2i(26, 31)],
	# The Rod Garden
	["copper_pylon", Vector2i(82, 29)],
	["copper_pylon", Vector2i(87, 28)],
	["copper_pylon", Vector2i(95, 32)],
	["copper_pylon", Vector2i(78, 38)],
	["copper_pylon", Vector2i(89, 39)],
	["storm_idol", Vector2i(75, 33)],
	# The lairs
	["vault_pillar", Vector2i(51, 11)],
	["vault_pillar", Vector2i(66, 11)],
	["broken_gate", Vector2i(55, 10)],
	["broken_gate", Vector2i(62, 10)],
	["coil_lamp", Vector2i(51, 19)],
	["coil_lamp", Vector2i(66, 19)],
	["copper_pylon", Vector2i(101, 10)],
	["copper_pylon", Vector2i(116, 10)],
	["copper_pylon", Vector2i(101, 17)],
	["copper_pylon", Vector2i(116, 17)],
	["storm_jar", Vector2i(99, 62)],
	["storm_jar", Vector2i(116, 62)],
	["copper_pylon", Vector2i(104, 60)],
	["copper_pylon", Vector2i(111, 60)],
	["coil_lamp", Vector2i(98, 58)],
	["coil_lamp", Vector2i(117, 58)],
	["root_arch", Vector2i(51, 52)],
	["root_arch", Vector2i(73, 52)],
	["root_knot", Vector2i(57, 46)],
	["root_knot", Vector2i(67, 46)],
	["root_knot", Vector2i(52, 58)],
	["coil_lamp", Vector2i(50, 56)],
	["coil_lamp", Vector2i(74, 55)],
	["coil_lamp", Vector2i(56, 59)],
	["coil_lamp", Vector2i(68, 59)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(59, 7), Vector2i(105, 6), Vector2i(112, 6), Vector2i(54, 43), Vector2i(70, 43)
]
const SCATTER: Dictionary[String, Array] = {
	"The Tumbler Halls": [["spark_moss", 6], ["rubble", 5], ["root_knot", 2]],
	"The Leaking Cells": [["spark_moss", 9], ["rubble", 3], ["storm_jar", 1]],
	"The Root Galleries": [["spark_moss", 14], ["root_knot", 3], ["glowcap_small", 5]],
	"The Rod Garden": [["spark_moss", 6], ["rubble", 4]],
	"The Cloven Stair": [["rubble", 3], ["spark_moss", 3]],
	"Earthing": [["spark_moss", 5]],
}
