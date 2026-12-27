extends RefCounted
## Where everything is in Noonfall, for tools/content/open_dungeon_builder.gd (all in map
## cells; format: hollow_layout.gd). When the sun broke, one splinter of it came down in the
## Shatterfields and burned a crater into black glass. It is still burning at the bottom.
## Shardrest is the diggers' village just under the rim: they chip the cold glass off the
## edge and sell it for light.
##
## The way through is a crater: in at the Rim Stair, north, down into Shardrest. The Gaffer
## keeps the Glasshouse, north-west; Lady Facet the Prism Hall, north-east; the Last Spark
## the Kennel, south-east. Two of them crack the rim, and the slope goes down to High Noon.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "noonfall"
const TITLE: String = "Noonfall"
const FLAG: String = "reached_noonfall"
const EXIT: String = "FromNoonfall"
const LEVELS: Vector2i = Vector2i(29, 30)
const SIZE: Vector2i = Vector2i(144, 124)
const SHOP: String = "res://data/shops/noonfall_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/duskmere.tscn"
const DARKNESS: Color = Color(0.46, 0.38, 0.34)
const THEME: String = "noonfall"
const TOWN: String = "Shardrest"
const LIQUID: String = "lava"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "digger_hut"
const BANNER: String = "noonfall_banner"

const REGIONS: Array[Array] = [
	["The Rim Stair", Vector2i(72, 13), Vector2(11, 6), "ruin"],
	["Shardrest", Vector2i(72, 38), Vector2(18, 9), "town"],
	["The Glass Galleries", Vector2i(28, 50), Vector2(14, 11), "ruin"],
	["The Cooling Floor", Vector2i(116, 50), Vector2(14, 11), "ruin"],
	["The Sunward Slope", Vector2i(72, 68), Vector2(16, 7), "ruin"],
	["The Slag Field", Vector2i(30, 90), Vector2(14, 10), "ruin"],
	["The Long Glare", Vector2i(116, 80), Vector2(12, 8), "ruin"],
]
const LAIRS: Array[Array] = [
	["Glasshouse", "The Glasshouse", Rect2i(9, 8, 25, 16), "the_gaffer", 29, Vector2i(21, 14)],
	["PrismHall", "The Prism Hall", Rect2i(110, 8, 25, 16), "lady_facet", 29, Vector2i(122, 14)],
	["Kennel", "The Kennel", Rect2i(106, 100, 25, 16), "the_last_spark", 29, Vector2i(118, 107)],
	[
		"Crater",
		"The Bottom of the Crater",
		Rect2i(55, 96, 34, 21),
		"high_noon",
		30,
		Vector2i(72, 106)
	],
]
const LIEUTENANTS: Array[String] = ["the_gaffer", "lady_facet", "the_last_spark"]
const FINAL: String = "high_noon"
const WAYS: Array[Array] = [
	[4, Vector2i(72, 13), Vector2i(72, 38)],
	[4, Vector2i(72, 38), Vector2i(50, 46), Vector2i(28, 50)],
	[4, Vector2i(72, 38), Vector2i(94, 46), Vector2i(116, 50)],
	[4, Vector2i(72, 38), Vector2i(72, 68)],
	[4, Vector2i(28, 50), Vector2i(22, 34), Vector2i(21, 16)],
	[4, Vector2i(116, 50), Vector2i(121, 32), Vector2i(122, 16)],
	[4, Vector2i(116, 50), Vector2i(116, 80)],
	[4, Vector2i(116, 80), Vector2i(118, 107)],
	[4, Vector2i(72, 68), Vector2i(96, 76), Vector2i(116, 80)],
	[4, Vector2i(72, 68), Vector2i(50, 80), Vector2i(30, 90)],
	[4, Vector2i(30, 90), Vector2i(24, 70), Vector2i(28, 50)],
	[4, Vector2i(72, 68), Vector2i(72, 106)],
	[3, Vector2i(72, 13), Vector2i(46, 16), Vector2i(30, 42)],
	[3, Vector2i(116, 50), Vector2i(134, 64), Vector2i(124, 76)],
]
const ROADS: Array[Array] = [
	[Vector2i(72, 15), Vector2i(72, 38), Vector2i(72, 68), Vector2i(72, 90)],
	[Vector2i(72, 38), Vector2i(50, 46), Vector2i(28, 50), Vector2i(22, 34), Vector2i(21, 24)],
	[Vector2i(72, 38), Vector2i(94, 46), Vector2i(116, 50), Vector2i(121, 32), Vector2i(122, 24)],
	[Vector2i(116, 50), Vector2i(116, 80), Vector2i(118, 99)],
]
const POOLS: Array[Array] = [
	# Glass that has not set yet
	[Vector2i(16, 56), Vector2(3.2, 1.9)],
	[Vector2i(38, 58), Vector2(2.8, 1.6)],
	[Vector2i(128, 56), Vector2(3.0, 1.7)],
	[Vector2i(106, 42), Vector2(2.6, 1.5)],
	[Vector2i(20, 96), Vector2(3.2, 1.8)],
	[Vector2i(40, 96), Vector2(2.6, 1.5)],
	[Vector2i(126, 86), Vector2(2.6, 1.4)],
	[Vector2i(62, 113), Vector2(3.0, 1.6)],
	[Vector2i(82, 113), Vector2(3.0, 1.6)],
]

const MINER: String = "shard_miner"
const SLINGER: String = "glint_slinger"
const WATCHER: String = "sunwatcher"
const CINDER: String = "cinderling"
const NEST: String = "glow_seam"
const SHARD: String = "shardling"
const ENEMIES: Dictionary[String, String] = {
	MINER: "res://src/entities/enemies/shard_miner.tscn",
	SLINGER: "res://src/entities/enemies/glint_slinger.tscn",
	WATCHER: "res://src/entities/enemies/sunwatcher.tscn",
	CINDER: "res://src/entities/enemies/cinderling.tscn",
	NEST: "res://src/entities/enemies/nest/glow_seam.tscn",
	SHARD: "res://src/entities/enemies/shardling.tscn",
	"the_gaffer": "res://src/entities/enemies/boss/the_gaffer.tscn",
	"lady_facet": "res://src/entities/enemies/boss/lady_facet.tscn",
	"the_last_spark": "res://src/entities/enemies/boss/the_last_spark.tscn",
	"high_noon": "res://src/entities/enemies/boss/high_noon.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(17, 44), &"rich_nadir_vein"],
	[Vector2i(127, 44), &"rich_nadir_vein"],
	[Vector2i(20, 86), &"rich_tideiron_vein"],
	[Vector2i(124, 78), &"rich_nadir_vein"],
	[Vector2i(84, 66), &"rich_tideiron_vein"],
]
const CAMPS: Array[Array] = [
	# The Glass Galleries
	[Vector2i(20, 50), 29, [NEST, CINDER, CINDER], ""],
	[Vector2i(34, 46), 29, [MINER, SLINGER], ""],
	[Vector2i(29, 58), 29, [SLINGER, WATCHER], ""],
	# The Cooling Floor: it is not cool
	[Vector2i(108, 52), 29, [WATCHER, MINER], ""],
	[Vector2i(124, 46), 29, [SLINGER, SLINGER], ""],
	[Vector2i(118, 58), 29, [NEST, CINDER, CINDER], ""],
	# The Sunward Slope
	[Vector2i(63, 66), 29, [MINER, WATCHER], ""],
	[Vector2i(81, 63), 29, [SHARD, SLINGER], ""],
	# The Slag Field
	[Vector2i(23, 89), 29, [SHARD, MINER], ""],
	[Vector2i(37, 86), 29, [NEST, CINDER, SLINGER], ""],
	[Vector2i(30, 97), 29, [WATCHER, MINER], ""],
	# The Long Glare
	[Vector2i(110, 78), 29, [NEST, CINDER, CINDER], ""],
	[Vector2i(123, 82), 29, [SHARD, WATCHER], ""],
	# Patrols
	[Vector2i(21, 31), 29, [MINER, CINDER], [Vector2i(21, 34), Vector2i(21, 28)]],
	[Vector2i(121, 32), 29, [WATCHER, CINDER, CINDER], [Vector2i(121, 36), Vector2i(122, 28)]],
	[Vector2i(46, 16), 29, [SLINGER, CINDER], [Vector2i(42, 17), Vector2i(52, 16)]],
	[Vector2i(117, 92), 29, [CINDER, CINDER], [Vector2i(117, 89), Vector2i(117, 95)]],
	[Vector2i(50, 80), 29, [SHARD, CINDER], [Vector2i(46, 82), Vector2i(56, 77)]],
]
const WAYSTONES: Array[Array] = [
	["noonfall_rim", "Rim Stair Waystone", Vector2i(79, 12), true],
	["noonfall_shardrest", "Shardrest Waystone", Vector2i(86, 46), false],
	["noonfall_slope", "Sunward Slope Waystone", Vector2i(66, 63), false],
	["noonfall_glare", "Long Glare Waystone", Vector2i(121, 75), false],
]
const LANDMARKS: Array[Array] = [["shardrest", "Shardrest", Vector2i(72, 38)]]
const REST: Vector2i = Vector2i(79, 46)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(72, 15), "FromHub": Vector2i(72, 15)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(66, 12),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromNoonfall",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(83, 110),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromNoonfall",
		"Return",
		"Waystone: back outside",
		"Crater",
		"The waystone is too hot to touch. Something down here is still burning."
	],
]
const SEAL_TITLE: String = "The cracked rim"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(71, 91)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(67, 78), Vector2i(77, 78), Vector2i(67, 74)]

const NPCS: Array[Array] = [
	[
		"Forewoman",
		"Forewoman Ada Glaze",
		Vector2i(76, 37),
		"ada_glaze",
		[
			"Shardrest. We dig the glass that's gone cold. Walk where we walk; it's cold there.",
			"Every bit of light in the Duskmere that isn't a lamp came out of this hole. Mind your feet.",
		]
	],
	["Trader", "Fritt", Vector2i(81, 37), "fritt", []],
	[
		"Child",
		"Bead",
		Vector2i(62, 38),
		"bead",
		[
			"I found a piece with noon still in it! Look. No, don't look. It hurts.",
			"The Gaffer puffs his cheeks before the bubbles come. Get far away and wait for the pop.",
			"Lady Facet sends back whatever you shoot at her. Mum says hit her up close.",
		]
	],
]
const STASH: Vector2i = Vector2i(66, 46)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(78, 17)

const PLACED: Array[Array] = [
	# Shardrest
	["digger_hut", Vector2i(61, 34)],
	["digger_hut", Vector2i(84, 34)],
	["digger_hut", Vector2i(88, 39)],
	["digger_hut", Vector2i(57, 39)],
	["shard_cart", Vector2i(79, 33)],
	["sun_idol", Vector2i(66, 34)],
	["shard_lamp", Vector2i(68, 35)],
	["shard_lamp", Vector2i(77, 41)],
	["shard_lamp", Vector2i(63, 44)],
	["shard_lamp", Vector2i(81, 45)],
	# The Rim Stair
	["glass_arch", Vector2i(64, 16)],
	["glass_spire", Vector2i(80, 16)],
	["shard_lamp", Vector2i(69, 18)],
	# The Glass Galleries
	["glass_spire", Vector2i(15, 49)],
	["glass_spire", Vector2i(39, 53)],
	["slag_heap", Vector2i(23, 59)],
	["shard_lamp", Vector2i(31, 53)],
	# The Cooling Floor
	["glass_spire", Vector2i(128, 51)],
	["sun_shard", Vector2i(110, 46)],
	["slag_heap", Vector2i(125, 59)],
	["shard_lamp", Vector2i(113, 54)],
	# The Sunward Slope
	["shard_lamp", Vector2i(68, 72)],
	["shard_lamp", Vector2i(76, 72)],
	["sun_shard", Vector2i(60, 70)],
	# The Slag Field
	["slag_heap", Vector2i(17, 91)],
	["slag_heap", Vector2i(41, 91)],
	["glass_spire", Vector2i(25, 82)],
	["shard_cart", Vector2i(34, 93)],
	# The Long Glare
	["sun_shard", Vector2i(125, 80)],
	["glass_spire", Vector2i(107, 84)],
	# The lairs
	["slag_heap", Vector2i(13, 11)],
	["slag_heap", Vector2i(29, 11)],
	["shard_lamp", Vector2i(12, 20)],
	["shard_lamp", Vector2i(30, 20)],
	["glass_spire", Vector2i(114, 11)],
	["glass_spire", Vector2i(130, 11)],
	["shard_lamp", Vector2i(113, 20)],
	["shard_lamp", Vector2i(131, 20)],
	["slag_heap", Vector2i(110, 104)],
	["slag_heap", Vector2i(126, 104)],
	["shard_lamp", Vector2i(109, 111)],
	["shard_lamp", Vector2i(127, 111)],
	["glass_spire", Vector2i(59, 100)],
	["glass_spire", Vector2i(85, 100)],
	["sun_shard", Vector2i(63, 110)],
	["shard_lamp", Vector2i(65, 104)],
	["shard_lamp", Vector2i(79, 104)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(21, 8), Vector2i(122, 8), Vector2i(118, 100), Vector2i(66, 96), Vector2i(78, 96)
]
const SCATTER: Dictionary[String, Array] = {
	"The Glass Galleries": [["glass_grit", 10], ["ember_flecks", 4], ["rubble", 3]],
	"The Cooling Floor": [["glass_grit", 8], ["ember_flecks", 6]],
	"The Sunward Slope": [["glass_grit", 6], ["ember_flecks", 6]],
	"The Slag Field": [["glass_grit", 6], ["rubble", 6], ["ember_flecks", 3]],
	"The Long Glare": [["glass_grit", 8], ["ember_flecks", 4]],
	"The Rim Stair": [["glass_grit", 4], ["rubble", 2]],
	"Shardrest": [["glass_grit", 5]],
}
