extends RefCounted
## The Rimelands' layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): the
## frozen north, levels 14–25, where Winter came to visit forty years ago and was given
## the good chair. One landmass, rising from the hot harbor in the east to the summit in
## the north. Same constants as world_layout.gd, which explains them. Thawmouth is at
## (0, 0)–(33, 21) on the eastern shore.
##
## Regions: Pinefall (14–17), snowed-in pine woods along the south; Glasswater (17–20), a
## lake you walk on, with holes you don't; the White Stair (20–23), the pilgrims' road up
## the western mountains; Stormcrown (22–25), black rock under the northern lights. From
## the lake one road climbs west by the Stair, another goes straight north to Lastfire.

const SEED: int = 73
const MAP_PATH: String = "res://src/world/overworld/rimelands_map.tscn"
const TOWN: GDScript = preload("res://tools/content/thawmouth_painter.gd")
const SHOP: String = "res://data/shops/rime_merchant.tres"
const FORGE: String = "res://data/crafting/rime_forge.tres"
const CAULDRON: String = "res://data/crafting/rime_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/rime_workbench.tres"
const GROUND: String = "Snow"
const GROUND_ROW: int = 304
const PLATEAU: int = 308
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const LAKEICE_ROW: int = 305
const STAIRSNOW_ROW: int = 306
const STORMFROST_ROW: int = 307
const LAKEICE_PLATEAU_ROW: int = 310
const STAIRSNOW_PLATEAU_ROW: int = 311
const STORMFROST_PLATEAU_ROW: int = 312
const WATER_ROW: int = 24

const SNOWPINE: StringName = &"snowpine"
const BAREPINE: StringName = &"barepine"
const ICETREE: StringName = &"icetree"
const STAIRPINE: StringName = &"stairpine"
const STORMSPIRE: StringName = &"stormspire"
const SNOWDRIFT: StringName = &"snowdrift"
const ICESHARD: StringName = &"iceshard"
const RIMEROCK: StringName = &"rimerock"
const STORMGLASS: StringName = &"stormglass"
const PRAYERCAIRN: StringName = &"prayercairn"
const FROZENPILGRIM: StringName = &"frozenpilgrim"
const LOGPILE: StringName = &"logpile"
const SLED: StringName = &"sled"
const SNOWMAN: StringName = &"snowman"
const FISHRACK: StringName = &"fishrack"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const PINE_STYLE: Dictionary = {
	"trees": [[SNOWPINE, 6.0], [BAREPINE, 1.2]],
	"tree_base": 0.06,
	"tree_grove": 0.55,
	"tree_edge": 0.4,
	"clutter": [[SNOWDRIFT, 0.016], [RIMEROCK, 0.006], [LOG, 0.003], [STUMP, 0.004]],
	"decor": [[&"tussock", 0.05], [&"pinetwig", 0.05], [&"tracks", 0.02]],
	"water_decor": [[&"floe", 0.04]],
}
const GLASS_STYLE: Dictionary = {
	"trees": [[ICETREE, 3.0], [BAREPINE, 0.8]],
	"tree_base": 0.012,
	"tree_grove": 0.14,
	"tree_edge": 0.22,
	"clutter": [[ICESHARD, 0.016], [SNOWDRIFT, 0.012]],
	"decor": [[&"crack", 0.08], [&"frostflower", 0.06], [&"tracks", 0.01]],
	"water_decor": [[&"floe", 0.12]],
	"grass_row": LAKEICE_ROW,
	"plateau_row": LAKEICE_PLATEAU_ROW,
	"water_row": WATER_ROW,
	"pools": 0.2,
	"pool_grain": 0.8,
}
const STAIR_STYLE: Dictionary = {
	"trees": [[STAIRPINE, 4.0], [BAREPINE, 0.6]],
	"tree_base": 0.03,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[RIMEROCK, 0.016], [PRAYERCAIRN, 0.007], [SNOWDRIFT, 0.01]],
	"decor": [[&"ribbon", 0.025], [&"tussock", 0.03], [&"tracks", 0.03]],
	"grass_row": STAIRSNOW_ROW,
	"plateau_row": STAIRSNOW_PLATEAU_ROW,
}
const STORM_STYLE: Dictionary = {
	"trees": [[STORMSPIRE, 5.0], [ICETREE, 0.6]],
	"tree_base": 0.035,
	"tree_grove": 0.36,
	"tree_edge": 0.34,
	"clutter": [[STORMGLASS, 0.012], [ICESHARD, 0.006], [FROZENPILGRIM, 0.003]],
	"decor": [[&"glimmer", 0.05], [&"frostflower", 0.03]],
	"grass_row": STORMFROST_ROW,
	"plateau_row": STORMFROST_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"thawmouth",
		"name": "Thawmouth",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"pinefall",
		"name": "Pinefall",
		"hearts":
		[Vector3(8, 14, 36), Vector3(-14, 20, 42), Vector3(-60, 36, 44), Vector3(-108, 42, 38)],
		"label": Vector2i(-60, 48),
		"levels": Vector2i(14, 17),
		"tint": Color(0.94, 0.97, 1.04),
		"fog": 0.0,
		"snow": 0.35,
		"style": PINE_STYLE,
	},
	{
		"id": &"glasswater",
		"name": "Glasswater",
		"hearts": [Vector3(-70, -26, 46), Vector3(-110, -22, 40), Vector3(-34, -34, 30)],
		"label": Vector2i(-80, -34),
		"levels": Vector2i(17, 20),
		"tint": Color(0.9, 0.98, 1.06),
		"fog": 0.12,
		"snow": 0.2,
		"style": GLASS_STYLE,
	},
	{
		"id": &"white_stair",
		"name": "The White Stair",
		"hearts": [Vector3(-168, -10, 38), Vector3(-166, -54, 42), Vector3(-140, -84, 32)],
		"label": Vector2i(-186, -54),
		"levels": Vector2i(20, 23),
		"tint": Color(0.98, 0.96, 1.0),
		"fog": 0.3,
		"snow": 0.65,
		"style": STAIR_STYLE,
	},
	{
		"id": &"stormcrown",
		"name": "Stormcrown",
		"hearts": [Vector3(-60, -100, 46), Vector3(-16, -92, 40), Vector3(-100, -112, 30)],
		"label": Vector2i(-52, -112),
		"levels": Vector2i(22, 25),
		"tint": Color(0.78, 0.82, 1.02),
		"fog": 0.2,
		"snow": 1.0,
		"style": STORM_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-220, -152, 290, 236)
const COAST: PackedVector2Array = [
	Vector2(39, -4),
	Vector2(39, 23),
	Vector2(48, 32),
	Vector2(40, 46),
	Vector2(22, 56),
	Vector2(2, 52),
	Vector2(-18, 60),
	Vector2(-42, 66),
	Vector2(-66, 60),
	Vector2(-88, 68),
	Vector2(-112, 64),
	Vector2(-132, 54),
	Vector2(-150, 46),
	Vector2(-168, 34),
	Vector2(-186, 30),
	Vector2(-200, 14),
	Vector2(-206, -8),
	Vector2(-198, -28),
	Vector2(-208, -48),
	Vector2(-204, -70),
	Vector2(-190, -86),
	Vector2(-176, -102),
	Vector2(-154, -110),
	Vector2(-136, -122),
	Vector2(-112, -136),
	Vector2(-88, -140),
	Vector2(-62, -134),
	Vector2(-38, -142),
	Vector2(-14, -132),
	Vector2(8, -124),
	Vector2(28, -108),
	Vector2(38, -88),
	Vector2(30, -66),
	Vector2(14, -54),
	Vector2(24, -40),
	Vector2(16, -26),
	Vector2(28, -14),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Floes: pieces of the lake that wanted to travel.
	[Vector2(60, -30), Vector2(5, 3)],
	[Vector2(54, -70), Vector2(6, 4)],
	[Vector2(-213, 24), Vector2(4, 3)],
	[Vector2(-60, 76), Vector2(6, 3)],
]
const RANGES: Array[Dictionary] = [
	# Pinefall: wooded hills.
	{"points": [Vector2(-4, 38), Vector2(8, 42)], "width": 7.0},
	{"points": [Vector2(-36, 48), Vector2(-46, 52)], "width": 7.0},
	{"points": [Vector2(-100, 52), Vector2(-112, 50)], "width": 8.0},
	{"points": [Vector2(-132, 30), Vector2(-144, 26)], "width": 8.0},
	{"points": [Vector2(-34, 0), Vector2(-42, -6)], "width": 7.0},
	{"points": [Vector2(-78, 4), Vector2(-88, 0)], "width": 7.0},
	{"points": [Vector2(12, -34), Vector2(6, -42)], "width": 7.0},
	# Glasswater: the lake's old shore.
	{"points": [Vector2(-84, -54), Vector2(-96, -58)], "width": 8.0},
	{"points": [Vector2(-44, -50), Vector2(-36, -56)], "width": 8.0},
	{"points": [Vector2(-120, -36), Vector2(-128, -44)], "width": 8.0},
	{"points": [Vector2(-126, 2), Vector2(-132, -6)], "width": 7.0},
	# The White Stair: the mountains the road goes around.
	{"points": [Vector2(-192, -20), Vector2(-196, -32)], "width": 8.0},
	{"points": [Vector2(-150, -36), Vector2(-148, -48)], "width": 9.0},
	{"points": [Vector2(-184, -64), Vector2(-180, -74)], "width": 8.0},
	{"points": [Vector2(-124, -72), Vector2(-116, -80)], "width": 8.0},
	{"points": [Vector2(-168, 2), Vector2(-158, 4)], "width": 7.0},
	{"points": [Vector2(-196, -46), Vector2(-196, -56)], "width": 7.0},
	{"points": [Vector2(-154, -98), Vector2(-146, -102)], "width": 7.0},
	# Stormcrown: the summit's teeth.
	{"points": [Vector2(-104, -124), Vector2(-114, -118)], "width": 8.0},
	{"points": [Vector2(-78, -108), Vector2(-68, -110)], "width": 7.0},
	{"points": [Vector2(-30, -76), Vector2(-18, -78)], "width": 8.0},
	{"points": [Vector2(-42, -128), Vector2(-52, -130)], "width": 8.0},
	{"points": [Vector2(4, -106), Vector2(12, -110)], "width": 8.0},
	{"points": [Vector2(-88, -74), Vector2(-98, -72)], "width": 8.0},
	{"points": [Vector2(8, -72), Vector2(16, -74)], "width": 7.0},
]
const PATHS: Array[Dictionary] = [
	# From the plot for sale to the road.
	{"points": [Vector2(-9.5, 4), Vector2(-10, 12)], "width": 1.4},
	# The Wool Road: Thawmouth -> Stovewood -> the creek -> up to the lake.
	{
		"points":
		[
			Vector2(0, 11),
			Vector2(-14, 12),
			Vector2(-32, 16),
			Vector2(-48, 22),
			Vector2(-66, 36),
			Vector2(-98, 36),
			Vector2(-112, 34),
			Vector2(-116, 14),
			Vector2(-112, -2),
			Vector2(-102, -20)
		],
		"width": 2.0
	},
	# North out of town along the shore, then over the ice.
	{
		"points":
		[
			Vector2(17, -1),
			Vector2(14, -12),
			Vector2(0, -18),
			Vector2(-16, -20),
			Vector2(-28, -26),
			Vector2(-48, -28),
			Vector2(-66, -18)
		],
		"width": 1.7
	},
	# Stovewood -> Tenhole.
	{
		"points": [Vector2(-48, 22), Vector2(-54, 8), Vector2(-58, -6), Vector2(-66, -18)],
		"width": 1.8
	},
	# Over the lake, west to the Stair.
	{
		"points":
		[
			Vector2(-66, -18),
			Vector2(-84, -24),
			Vector2(-102, -20),
			Vector2(-122, -16),
			Vector2(-140, -14),
			Vector2(-152, -12)
		],
		"width": 1.9
	},
	# Straight north: Tenhole -> Lastfire.
	{
		"points":
		[
			Vector2(-66, -18),
			Vector2(-64, -40),
			Vector2(-62, -58),
			Vector2(-60, -72),
			Vector2(-60, -80),
			Vector2(-74, -92)
		],
		"width": 1.8
	},
	# The White Stair, as far as Halfway.
	{
		"points": [Vector2(-152, -12), Vector2(-164, -20), Vector2(-176, -32), Vector2(-172, -46)],
		"width": 2.0
	},
	# From Halfway to the top, where there is no more up.
	{
		"points":
		[
			Vector2(-172, -46),
			Vector2(-160, -58),
			Vector2(-166, -72),
			Vector2(-150, -84),
			Vector2(-134, -88),
			Vector2(-112, -96),
			Vector2(-92, -92),
			Vector2(-74, -92)
		],
		"width": 1.9
	},
	# The last mile, to the door.
	{
		"points":
		[
			Vector2(-74, -92),
			Vector2(-60, -96),
			Vector2(-44, -104),
			Vector2(-30, -110),
			Vector2(-20, -113)
		],
		"width": 1.9
	},
	# The pilgrims who took the long way.
	{
		"points":
		[
			Vector2(-164, -20),
			Vector2(-182, -10),
			Vector2(-186, 6),
			Vector2(-170, 18),
			Vector2(-152, 12),
			Vector2(-140, -4),
			Vector2(-140, -14)
		],
		"width": 1.5
	},
	# East along the summit.
	{
		"points": [Vector2(-44, -104), Vector2(-24, -92), Vector2(-4, -88), Vector2(14, -86)],
		"width": 1.6
	},
	# Round the back of the summit.
	{
		"points":
		[
			Vector2(-92, -92),
			Vector2(-88, -110),
			Vector2(-70, -122),
			Vector2(-50, -118),
			Vector2(-44, -104)
		],
		"width": 1.5
	},
]
## The quay and the bridge over the Kettle.
const PIERS: Array[Rect2i] = [Rect2i(23, 9, 33, 3), Rect2i(-92, 35, 21, 3)]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(48, 9), "title": "The Second Kettle"}
]
const HOUSES: Array[Array] = [
	[Vector2i(48, 7), &"ship_kettle"],
	# Thawmouth, around its hot spring.
	[Vector2i(17, 12), &"bathhouse"],
	[Vector2i(6, 6), &"house_log"],
	[Vector2i(12, 4), &"house_sod"],
	[Vector2i(23, 4), &"house_log"],
	[Vector2i(30, 6), &"house_sod"],
	[Vector2i(4, 19), &"house_sod"],
	[Vector2i(11, 20), &"house_log"],
	[Vector2i(23, 20), &"house_log"],
	[Vector2i(30, 18), &"house_sod"],
	[Vector2i(10, 8), &"stall_fur"],
	[Vector2i(19, 4), &"lamppole"],
	# Stovewood, where the firewood comes from.
	[Vector2i(-56, 17), &"house_log"],
	[Vector2i(-42, 16), &"house_sod"],
	[Vector2i(-62, 26), &"house_sod"],
	[Vector2i(-40, 28), &"house_log"],
	[Vector2i(-54, 31), &"stall_fur"],
	# Tenhole: huts on the ice.
	[Vector2i(-74, -26), &"icehut"],
	[Vector2i(-52, -20), &"icehut"],
	[Vector2i(-76, -11), &"ice_light"],
	[Vector2i(-70, -23), &"lamppole"],
	[Vector2i(-56, -11), &"icehut"],
	# The ship the lake kept.
	[Vector2i(-94, -34), &"frozen_ship"],
	# The first arch of the Stair.
	[Vector2i(-153, -17), &"stair_gate"],
	[Vector2i(-144, -18), &"prayerpole"],
	# Halfway.
	[Vector2i(-180, -48), &"house_log"],
	[Vector2i(-163, -42), &"house_sod"],
	[Vector2i(-168, -36), &"prayerpole"],
	# The Shrine of Sitting Down.
	[Vector2i(-160, -76), &"prayerpole"],
	# Lastfire.
	[Vector2i(-81, -96), &"house_log"],
	[Vector2i(-68, -98), &"house_sod"],
	[Vector2i(-82, -85), &"house_sod"],
	[Vector2i(-66, -88), &"lamppole"],
	# The porch over the ladder, by the Breathing Hole.
	[Vector2i(-44, -31), &"diving_hut"],
	# The door somebody left open.
	[Vector2i(-20, -116), &"winter_door"],
]
const PONDS: Array[Array] = [
	# A hot spring in the woods, the Breathing Hole, and a tarn on the summit.
	[Vector2(-22, 40), Vector2(5, 3)],
	[Vector2(-44, -40), Vector2(6, 4)],
	[Vector2(-112, -32), Vector2(5, 3)],
	[Vector2(-8, -101), Vector2(6, 4)],
]
const CREEKS: Array[Dictionary] = [
	# The Kettle, which is warm all the way to the sea.
	{
		"points":
		[Vector2(-86, 18), Vector2(-80, 28), Vector2(-84, 40), Vector2(-78, 52), Vector2(-76, 72)],
		"width": 4.5
	},
]
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(-16, -6)
const OUTCROPS: Array[Array] = [
	[Vector2(24, 38), Vector2(4, 3)],
	[Vector2(-20, 2), Vector2(3.5, 3)],
	[Vector2(-70, 18), Vector2(4, 3)],
	[Vector2(-30, 30), Vector2(3.5, 3)],
	[Vector2(-96, 18), Vector2(4, 3)],
	[Vector2(-124, 46), Vector2(4, 3)],
	[Vector2(-58, 50), Vector2(4, 3)],
	[Vector2(-92, -10), Vector2(3.5, 3)],
	[Vector2(-50, -14), Vector2(3, 2.5)],
	[Vector2(-128, -28), Vector2(3, 2.5)],
	[Vector2(-178, -2), Vector2(3.5, 3)],
	[Vector2(-188, -40), Vector2(3.5, 3)],
	[Vector2(-156, -66), Vector2(3.5, 3)],
	[Vector2(-140, -70), Vector2(4, 3)],
	[Vector2(-176, -90), Vector2(4, 3)],
	[Vector2(-122, -104), Vector2(4, 3)],
	[Vector2(-46, -88), Vector2(4, 3)],
	[Vector2(22, -94), Vector2(4, 3)],
	[Vector2(-34, -120), Vector2(3.5, 3)],
	[Vector2(-76, -76), Vector2(4, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(-3, 8),
	Vector2i(20, -3),
	Vector2i(-45, 20),
	Vector2i(-63, -15),
	Vector2i(-149, -9),
	Vector2i(-77, -89)
]
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "BreathEntrance",
		"cell": Vector2i(-44, -31),
		"scene": "res://src/world/dungeons/breath.tscn",
		"spawn": "FromHub",
		"outside": "FromBreath",
		"title": "Breathing Hole",
		"house": &"diving_hut",
	},
	{
		"name": "WinterEntrance",
		"cell": Vector2i(-20, -116),
		"scene": "res://src/world/dungeons/winter.tscn",
		"spawn": "FromHub",
		"outside": "FromWinter",
		"title": "Long Winter",
		"house": &"winter_door",
	},
]

const WAYSTONES: Array[Dictionary] = [
	{"id": &"thawmouth", "cell": Vector2i(22, 14), "title": "Thawmouth Waystone", "known": true},
	{"id": &"stovewood", "cell": Vector2i(-51, 19), "title": "Stovewood Waystone"},
	{"id": &"kettle_bridge", "cell": Vector2i(-96, 33), "title": "Kettle Bridge Waystone"},
	{"id": &"tenhole", "cell": Vector2i(-63, -21), "title": "Tenhole Waystone"},
	{"id": &"breathing_hole", "cell": Vector2i(-50, -31), "title": "Breathing Hole Waystone"},
	{"id": &"stair_foot", "cell": Vector2i(-147, -14), "title": "Stairfoot Waystone"},
	{"id": &"halfway", "cell": Vector2i(-175, -43), "title": "Halfway Waystone"},
	{"id": &"stair_shrine", "cell": Vector2i(-163, -73), "title": "Shrine Waystone"},
	{"id": &"lastfire", "cell": Vector2i(-72, -95), "title": "Lastfire Waystone"},
	{"id": &"winter_door", "cell": Vector2i(-25, -108), "title": "Winter Door Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"thawmouth_quay", "cell": Vector2i(31, 10), "title": "Thawmouth"},
	{"id": &"stovewood", "cell": Vector2i(-48, 22), "title": "Stovewood"},
	{"id": &"tenhole", "cell": Vector2i(-66, -18), "title": "Tenhole"},
	{"id": &"the_breathing_hole", "cell": Vector2i(-44, -28), "title": "Breathing Hole"},
	{"id": &"frozen_ship", "cell": Vector2i(-94, -31), "title": "The One Night"},
	{"id": &"stair_foot", "cell": Vector2i(-152, -13), "title": "The White Stair"},
	{"id": &"halfway", "cell": Vector2i(-172, -46), "title": "Halfway"},
	{"id": &"stair_shrine", "cell": Vector2i(-166, -72), "title": "The Shrine of Sitting Down"},
	{"id": &"lastfire", "cell": Vector2i(-74, -92), "title": "Lastfire"},
	{"id": &"winter_door", "cell": Vector2i(-20, -113), "title": "Winter's Door"},
]
const PROPS: Array[Array] = [
	# Thawmouth.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(27, 15), SNOWMAN],
	[Vector2i(2, 15), SNOWPINE],
	[Vector2i(33, 21), SNOWPINE],
	[Vector2i(8, 10), SLED],
	[Vector2i(26, 13), FISHRACK],
	# Stovewood.
	[Vector2i(-50, 27), CAMPFIRE],
	[Vector2i(-48, 28), LOG],
	[Vector2i(-63, 16), LOGPILE],
	[Vector2i(-60, 19), LOGPILE],
	[Vector2i(-37, 13), SLED],
	[Vector2i(-36, 24), SNOWMAN],
	# Tenhole.
	[Vector2i(-62, -23), CAMPFIRE],
	[Vector2i(-61, -25), FISHRACK],
	[Vector2i(-70, -14), FISHRACK],
	[Vector2i(-71, -28), SLED],
	[Vector2i(-52, -11), FISHRACK],
	# The Breathing Hole: somebody sat down beside it.
	[Vector2i(-37, -32), ICESHARD],
	[Vector2i(-52, -37), ICESHARD],
	[Vector2i(-39, -30), SLED],
	# Around the ship.
	[Vector2i(-100, -31), ICESHARD],
	[Vector2i(-88, -31), ICESHARD],
	# The foot of the Stair.
	[Vector2i(-160, -13), PRAYERCAIRN],
	[Vector2i(-146, -10), PRAYERCAIRN],
	[Vector2i(-156, -8), FROZENPILGRIM],
	# Halfway.
	[Vector2i(-177, -44), CAMPFIRE],
	[Vector2i(-179, -43), LOG],
	[Vector2i(-167, -40), PRAYERCAIRN],
	# The Shrine of Sitting Down: they all did.
	[Vector2i(-170, -75), FROZENPILGRIM],
	[Vector2i(-172, -70), FROZENPILGRIM],
	[Vector2i(-162, -69), FROZENPILGRIM],
	[Vector2i(-157, -73), PRAYERCAIRN],
	# Lastfire.
	[Vector2i(-78, -89), CAMPFIRE],
	[Vector2i(-80, -90), LOG],
	[Vector2i(-76, -99), LOGPILE],
	[Vector2i(-64, -100), SLED],
	# Winter's Door.
	[Vector2i(-27, -114), STORMGLASS],
	[Vector2i(-13, -114), STORMGLASS],
	[Vector2i(-15, -110), FROZENPILGRIM],
	[Vector2i(-28, -117), ICESHARD],
	[Vector2i(-12, -117), ICESHARD],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const FROST: Color = Color(0.5, 0.85, 1.0)
const AURORA: Color = Color(0.45, 1.0, 0.75)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(-50, 27), 80, FIRE],
	[Vector2i(-62, -23), 80, FIRE],
	[Vector2i(-177, -44), 80, FIRE],
	[Vector2i(-78, -89), 80, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 3), 56, WINDOW],
	[Vector2i(23, 3), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(-56, 16), 56, WINDOW],
	[Vector2i(-42, 15), 56, WINDOW],
	[Vector2i(-62, 25), 56, WINDOW],
	[Vector2i(-40, 27), 56, WINDOW],
	[Vector2i(-74, -27), 56, WINDOW],
	[Vector2i(-52, -21), 56, WINDOW],
	[Vector2i(-56, -12), 56, WINDOW],
	[Vector2i(-180, -49), 56, WINDOW],
	[Vector2i(-163, -43), 56, WINDOW],
	[Vector2i(-81, -97), 56, WINDOW],
	[Vector2i(-68, -99), 56, WINDOW],
	[Vector2i(-82, -86), 56, WINDOW],
	[Vector2i(20, 1), 72, WINDOW],
	[Vector2i(-69, -26), 72, WINDOW],
	[Vector2i(-65, -91), 72, WINDOW],
	[Vector2i(-76, -16), 110, WINDOW],
	[Vector2i(17, 10), 72, FROST],
	[Vector2i(-153, -19), 72, FROST],
	[Vector2i(-20, -118), 130, AURORA],
	[Vector2i(-44, -32), 64, WINDOW],
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15), Vector2i(-50, 27), Vector2i(-62, -23), Vector2i(-177, -44), Vector2i(-78, -89)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_cod", "sea", 2, Rect2i(24, -30, 40, 60)],
	[&"fish_char", "fresh", 4, Rect2i(-100, 10, 40, 60)],
	[&"fish_char", "fresh", 2, Rect2i(-32, 30, 20, 20)],
	[&"fish_pike", "fresh", 6, Rect2i(-136, -60, 120, 56)],
	[&"fish_burbot", "fresh", 2, Rect2i(-24, -114, 34, 26)],
	[&"fish_cod", "sea", 3, Rect2i(-216, -130, 60, 90)],
]
const GATHER: Array[Array] = [
	# Pinefall: frostberries by the road; red gold and wolfram in the hills.
	[Vector2i(-8, 15), &"frostberry"],
	[Vector2i(-24, 10), &"frostberry"],
	[Vector2i(6, 30), &"frostberry"],
	[Vector2i(-38, 36), &"frostberry"],
	[Vector2i(-58, 38), &"frostberry"],
	[Vector2i(-76, 22), &"frostberry"],
	[Vector2i(-104, 40), &"frostberry"],
	[Vector2i(-122, 20), &"frostberry"],
	[Vector2i(-20, -14), &"frostberry"],
	[Vector2i(2, 47), &"red_gold_vein"],
	[Vector2i(-41, 57), &"red_gold_vein"],
	[Vector2i(-106, 57), &"wolfram_vein"],
	[Vector2i(-138, 35), &"wolfram_vein"],
	[Vector2i(-38, 4), &"wolfram_vein"],
	[Vector2i(-83, 9), &"wolfram_vein"],
	[Vector2i(9, -32), &"amber_vein"],
	# Glasswater: glasswort at the edge of the holes.
	[Vector2i(-50, -22), &"glasswort"],
	[Vector2i(-34, -26), &"glasswort"],
	[Vector2i(-78, -16), &"glasswort"],
	[Vector2i(-92, -28), &"glasswort"],
	[Vector2i(-104, -14), &"glasswort"],
	[Vector2i(-118, -24), &"glasswort"],
	[Vector2i(-70, -48), &"glasswort"],
	[Vector2i(-56, -40), &"glasswort"],
	[Vector2i(-90, -50), &"wolfram_vein"],
	[Vector2i(-40, -47), &"wolfram_vein"],
	[Vector2i(-124, -34), &"wolfram_vein"],
	[Vector2i(-129, 4), &"wolfram_vein"],
	[Vector2i(-132, -37), &"kingsilver_vein"],
	# The White Stair: hushmoss, where nobody has talked for a while.
	[Vector2i(-160, -26), &"hushmoss"],
	[Vector2i(-180, -24), &"hushmoss"],
	[Vector2i(-186, -4), &"hushmoss"],
	[Vector2i(-176, 14), &"hushmoss"],
	[Vector2i(-158, 18), &"hushmoss"],
	[Vector2i(-166, -62), &"hushmoss"],
	[Vector2i(-154, -78), &"hushmoss"],
	[Vector2i(-142, -92), &"hushmoss"],
	[Vector2i(-188, -13), &"kingsilver_vein"],
	[Vector2i(-143, -38), &"kingsilver_vein"],
	[Vector2i(-176, -62), &"kingsilver_vein"],
	[Vector2i(-149, -93), &"kingsilver_vein"],
	[Vector2i(-163, 10), &"wolfram_vein"],
	[Vector2i(-118, -66), &"wolfram_vein"],
	[Vector2i(-190, -46), &"wolfram_vein"],
	# Stormcrown: skybloom, which opens when the lights do.
	[Vector2i(-90, -98), &"skybloom"],
	[Vector2i(-96, -104), &"skybloom"],
	[Vector2i(-66, -116), &"skybloom"],
	[Vector2i(-56, -104), &"skybloom"],
	[Vector2i(-36, -98), &"skybloom"],
	[Vector2i(-14, -90), &"skybloom"],
	[Vector2i(4, -94), &"skybloom"],
	[Vector2i(-46, -112), &"skybloom"],
	[Vector2i(-108, -112), &"kingsilver_vein"],
	[Vector2i(-73, -102), &"kingsilver_vein"],
	[Vector2i(-24, -69), &"kingsilver_vein"],
	[Vector2i(-46, -121), &"kingsilver_vein"],
	[Vector2i(8, -101), &"kingsilver_vein"],
	[Vector2i(-92, -66), &"kingsilver_vein"],
	[Vector2i(12, -67), &"kingsilver_vein"],
]

const CAMPS: Array[Dictionary] = [
	# Pinefall (14–17).
	{"cell": Vector2i(-22, 20), "members": [&"woolram", &"woolram", &"woolram"], "level": 14},
	{"cell": Vector2i(-6, 28), "members": [&"woolram", &"woolram"], "level": 14},
	{"cell": Vector2i(20, 32), "members": [&"woolram", &"woolram", &"woolram"], "level": 14},
	{"cell": Vector2i(-30, 40), "members": [&"snowkin", &"woolram"], "level": 14},
	{"cell": Vector2i(4, -26), "members": [&"woolram"], "level": 14},
	{"cell": Vector2i(-27, -10), "members": [&"woolram", &"snowkin", &"woolram"], "level": 14},
	{"cell": Vector2i(-34, 60), "members": [&"snowkin", &"snowkin"], "level": 15},
	{"cell": Vector2i(-66, 22), "members": [&"woolram", &"snowkin", &"snowkin"], "level": 15},
	{"cell": Vector2i(-78, 44), "members": [&"snowkin", &"snowkin", &"snowkin"], "level": 15},
	{"cell": Vector2i(-52, 42), "members": [&"snowkin", &"woolram", &"snowkin"], "level": 15},
	{"cell": Vector2i(-26, 7), "members": [&"snowkin", &"woolram", &"snowkin"], "level": 15},
	{"cell": Vector2i(-96, 46), "members": [&"hoarsinger", &"snowkin", &"snowkin"], "level": 16},
	{"cell": Vector2i(-120, 40), "members": [&"hoarsinger", &"woolram"], "level": 16},
	{"cell": Vector2i(-104, 26), "members": [&"hoarsinger", &"snowkin", &"woolram"], "level": 16},
	{"cell": Vector2i(-146, 36), "members": [&"hoarsinger", &"snowkin", &"snowkin"], "level": 16},
	{
		"cell": Vector2i(-128, 16),
		"members": [&"hoarsinger", &"woolram", &"hoarsinger"],
		"level": 17
	},
	{"cell": Vector2i(-104, 8), "members": [&"hoarsinger", &"woolram", &"snowkin"], "level": 17},
	{"cell": Vector2i(-42, 37), "members": [&"woolram", &"snowkin", &"snowkin"], "level": 15},
	{"cell": Vector2i(-18, 30), "members": [&"woolram", &"woolram"], "level": 14},
	{"cell": Vector2i(-66, 46), "members": [&"snowkin", &"snowkin", &"snowkin"], "level": 15},
	{"cell": Vector2i(-92, 26), "members": [&"hoarsinger", &"woolram"], "level": 16},
	# Glasswater (17–20).
	{"cell": Vector2i(-24, -36), "members": [&"floetusk"], "level": 17},
	{"cell": Vector2i(-40, -20), "members": [&"floetusk"], "level": 17},
	{"cell": Vector2i(-80, -8), "members": [&"floetusk", &"harpooner"], "level": 17},
	{"cell": Vector2i(-56, -48), "members": [&"floetusk", &"harpooner"], "level": 18},
	{"cell": Vector2i(-76, -38), "members": [&"harpooner", &"harpooner"], "level": 18},
	{"cell": Vector2i(-98, -46), "members": [&"floetusk", &"floetusk"], "level": 18},
	{"cell": Vector2i(-104, -30), "members": [&"floetusk", &"harpooner"], "level": 18},
	{"cell": Vector2i(-114, -6), "members": [&"floetusk", &"harpooner", &"harpooner"], "level": 18},
	{"cell": Vector2i(-72, -62), "members": [&"lampwidow", &"floetusk"], "level": 19},
	{"cell": Vector2i(-20, -48), "members": [&"lampwidow", &"harpooner"], "level": 19},
	{"cell": Vector2i(-112, -48), "members": [&"lampwidow", &"floetusk"], "level": 19},
	{
		"cell": Vector2i(-134, -24),
		"members": [&"lampwidow", &"harpooner", &"floetusk"],
		"level": 20
	},
	{"cell": Vector2i(-4, -52), "members": [&"lampwidow", &"harpooner", &"harpooner"], "level": 20},
	{"cell": Vector2i(-80, -33), "members": [&"floetusk", &"harpooner"], "level": 18},
	{"cell": Vector2i(-54, -4), "members": [&"floetusk", &"floetusk"], "level": 17},
	{"cell": Vector2i(-118, -28), "members": [&"floetusk", &"harpooner"], "level": 18},
	{"cell": Vector2i(-55, -38), "members": [&"lampwidow", &"floetusk"], "level": 19},
	# The White Stair (20–23).
	{"cell": Vector2i(-160, -2), "members": [&"hushowl"], "level": 20},
	{"cell": Vector2i(-176, -16), "members": [&"hushowl", &"hushowl"], "level": 20},
	{"cell": Vector2i(-196, 4), "members": [&"stair_pilgrim"], "level": 21},
	{"cell": Vector2i(-180, 20), "members": [&"stair_pilgrim", &"hushowl"], "level": 21},
	{"cell": Vector2i(-150, -28), "members": [&"stair_pilgrim", &"stair_pilgrim"], "level": 21},
	{"cell": Vector2i(-186, -36), "members": [&"hushowl", &"hushowl"], "level": 21},
	{"cell": Vector2i(-154, -52), "members": [&"stair_pilgrim", &"hushowl"], "level": 21},
	{"cell": Vector2i(-190, -58), "members": [&"bellmonk", &"hushowl"], "level": 22},
	{"cell": Vector2i(-176, -66), "members": [&"bellmonk", &"stair_pilgrim"], "level": 22},
	{
		"cell": Vector2i(-196, -72),
		"members": [&"bellmonk", &"stair_pilgrim", &"hushowl"],
		"level": 22
	},
	{"cell": Vector2i(-148, -72), "members": [&"stair_pilgrim", &"stair_pilgrim"], "level": 22},
	{"cell": Vector2i(-164, -92), "members": [&"bellmonk", &"stair_pilgrim"], "level": 22},
	{
		"cell": Vector2i(-140, -104),
		"members": [&"bellmonk", &"stair_pilgrim", &"hushowl"],
		"level": 23
	},
	{"cell": Vector2i(-128, -60), "members": [&"hushowl", &"hushowl"], "level": 21},
	{"cell": Vector2i(-178, -58), "members": [&"stair_pilgrim", &"hushowl"], "level": 21},
	{"cell": Vector2i(-160, -37), "members": [&"stair_pilgrim", &"stair_pilgrim"], "level": 21},
	{"cell": Vector2i(-144, -60), "members": [&"bellmonk", &"stair_pilgrim"], "level": 22},
	{"cell": Vector2i(-170, -84), "members": [&"bellmonk", &"hushowl"], "level": 22},
	{"cell": Vector2i(-178, 10), "members": [&"stair_pilgrim"], "level": 21},
	# Stormcrown (22–25).
	{"cell": Vector2i(-52, -76), "members": [&"snowmaw"], "level": 22},
	{"cell": Vector2i(-80, -117), "members": [&"snowmaw"], "level": 22},
	{"cell": Vector2i(-110, -86), "members": [&"snowmaw", &"snowmaw"], "level": 22},
	{"cell": Vector2i(-100, -98), "members": [&"snowmaw"], "level": 22},
	{"cell": Vector2i(-54, -90), "members": [&"snowmaw", &"snowmaw"], "level": 23},
	{"cell": Vector2i(-36, -86), "members": [&"winterguard"], "level": 23},
	{"cell": Vector2i(-88, -128), "members": [&"skyweaver", &"snowmaw"], "level": 23},
	{"cell": Vector2i(-60, -112), "members": [&"winterguard", &"skyweaver"], "level": 23},
	{"cell": Vector2i(-14, -82), "members": [&"skyweaver", &"snowmaw"], "level": 23},
	{"cell": Vector2i(4, -80), "members": [&"snowmaw", &"snowmaw"], "level": 23},
	{"cell": Vector2i(-126, -112), "members": [&"winterguard", &"snowmaw"], "level": 24},
	{"cell": Vector2i(-66, -128), "members": [&"skyweaver", &"skyweaver"], "level": 24},
	{"cell": Vector2i(24, -82), "members": [&"winterguard", &"skyweaver"], "level": 24},
	{
		"cell": Vector2i(-6, -118),
		"members": [&"winterguard", &"skyweaver", &"snowmaw"],
		"level": 24
	},
	{"cell": Vector2i(20, -104), "members": [&"winterguard", &"skyweaver"], "level": 25},
	{"cell": Vector2i(-42, -94), "members": [&"snowmaw", &"snowmaw"], "level": 23},
	{"cell": Vector2i(-32, -98), "members": [&"skyweaver", &"snowmaw"], "level": 23},
	{"cell": Vector2i(-4, -96), "members": [&"snowmaw", &"snowmaw"], "level": 23},
	{"cell": Vector2i(-70, -114), "members": [&"winterguard", &"snowmaw"], "level": 23},
	# Out at night only.
	{
		"cell": Vector2i(-40, 12),
		"members": [&"hoarsinger", &"hoarsinger"],
		"level": 16,
		"night": true
	},
	{
		"cell": Vector2i(-92, -18),
		"members": [&"lampwidow", &"lampwidow", &"harpooner"],
		"level": 19,
		"night": true
	},
	{
		"cell": Vector2i(-146, 4),
		"members": [&"bellmonk", &"hushowl", &"hushowl"],
		"level": 22,
		"night": true
	},
	{
		"cell": Vector2i(-32, -102),
		"members": [&"winterguard", &"skyweaver", &"skyweaver"],
		"level": 24,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(-102, 35),
		"route": [Vector2i(-94, 36), Vector2i(-102, 35), Vector2i(-111, 34)],
		"members": [&"woolram", &"snowkin"],
		"level": 16
	},
	{
		"cell": Vector2i(-112, -22),
		"route": [Vector2i(-102, -20), Vector2i(-112, -22), Vector2i(-128, -16)],
		"members": [&"floetusk", &"harpooner"],
		"level": 19
	},
	{
		"cell": Vector2i(-62, -58),
		"route": [Vector2i(-64, -44), Vector2i(-62, -58), Vector2i(-60, -70)],
		"members": [&"harpooner", &"lampwidow"],
		"level": 20
	},
	{
		"cell": Vector2i(-170, -26),
		"route": [Vector2i(-164, -20), Vector2i(-170, -26), Vector2i(-176, -32)],
		"members": [&"hushowl", &"stair_pilgrim"],
		"level": 21
	},
	{
		"cell": Vector2i(-112, -96),
		"route": [Vector2i(-102, -94), Vector2i(-112, -96), Vector2i(-126, -91)],
		"members": [&"winterguard", &"snowmaw"],
		"level": 24
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"woolram": "res://src/entities/enemies/woolram.tscn",
	&"snowkin": "res://src/entities/enemies/snowkin.tscn",
	&"hoarsinger": "res://src/entities/enemies/hoarsinger.tscn",
	&"floetusk": "res://src/entities/enemies/floetusk.tscn",
	&"harpooner": "res://src/entities/enemies/harpooner.tscn",
	&"lampwidow": "res://src/entities/enemies/lampwidow.tscn",
	&"hushowl": "res://src/entities/enemies/hushowl.tscn",
	&"stair_pilgrim": "res://src/entities/enemies/stair_pilgrim.tscn",
	&"bellmonk": "res://src/entities/enemies/bellmonk.tscn",
	&"snowmaw": "res://src/entities/enemies/snowmaw.tscn",
	&"winterguard": "res://src/entities/enemies/winterguard.tscn",
	&"skyweaver": "res://src/entities/enemies/skyweaver.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(20, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(46, 10),
	"FromBreath": Vector2(-44, -29),
	"FromWinter": Vector2(-20, -114),
}
## The first of the Rimelands' folk in art_puppets.gd BAKED.
const NPC_ROW: int = 95
const PLAYER_START: Vector2 = Vector2(328, 184)
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Bodil Kettleworth",
		"row": NPC_ROW + 0,
		"prompt": "Trade",
	},
	{
		"name": "Harbormaster",
		"pos": Vector2(456, 190),
		"display": "Harbormaster Eskil",
		"row": NPC_ROW + 1,
		"flip": true,
		"lines":
		[
			"Thawmouth. The water's hot, the rest isn't. Come in, and shut the... well. Come in.",
			"Winter came for a visit, forty years ago. We gave it the good chair. Nobody dares ask."
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Runa Coldhammer",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"I heat it, I hit it, I hold it out of the window. Best temper in the world.",
			"Kingsilver rings when it's cold. Up on the Stair it never stops ringing."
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
		"pos": Vector2(360, 88),
		"display": "Grandfather Uff",
		"row": NPC_ROW + 3,
		"lines":
		[
			"A woolram gives you its fleece if you ask. After you've knocked it over, mostly.",
			"My grandmother had a coat of snowmaw. It bit people. Lovely coat."
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(376, 88),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(120, 248),
		"display": "Sister Fennika",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Doctor's orders: in the pool until your fingers wrinkle, then something hot.",
			"Frostberries taste of nothing until you swallow. Then they taste of July."
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(136, 248),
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
	# Stovewood, in Pinefall.
	{
		"name": "Foreman",
		"pos": Vector2(-760, 384),
		"display": "Foreman Halla",
		"row": NPC_ROW + 5,
		"lines":
		[
			"We cut it, we stack it, we burn it. Then we go and cut some more. It's a living.",
			"If the snow throws something at you, throw something back. It respects that."
		],
	},
	# Tenhole, on Glasswater.
	{
		"name": "Fisher",
		"pos": Vector2(-1088, -320),
		"display": "Fisher Aslaug",
		"row": NPC_ROW + 6,
		"lines":
		[
			"Ten holes, ten huts, ten families. One lamp for each boat that isn't back.",
			"Walk where it's white. Where it's dark, that isn't ice, that's an opinion."
		],
	},
	# Halfway, on the White Stair.
	{
		"name": "Pilgrim",
		"pos": Vector2(-2776, -768),
		"display": "Brother Pell",
		"row": NPC_ROW + 7,
		"lines":
		[
			"Four thousand steps. I'm on two thousand and six. I sat down for a moment. In spring.",
			"Don't clap up here. Don't sneeze. If you must sing, sing down."
		],
	},
	# Lastfire, in Stormcrown.
	{
		"name": "StoveKeeper",
		"pos": Vector2(-1208, -1504),
		"display": "Stove-Keeper Yrsa",
		"row": NPC_ROW + 8,
		"lines":
		[
			"This stove has burned for forty years. It's a lot of wood. It's a lot of forty years.",
			"The lights? That's what's on the other side. You're not supposed to see it from here."
		],
	},
]
