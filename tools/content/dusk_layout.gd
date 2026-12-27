extends RefCounted
## The Duskmere's layout for tools/build_world.gd (docs/OPEN_WORLD.md, "Lands"): a land
## without a sun, levels 22-33. The sun set here forty years ago and nobody came to light it
## again (ZoneData.dark: the clock goes on, the day does not come). One land, a ring around
## a great black lake, the Mere, whose stars are not in the sky. Same constants as
## world_layout.gd, which explains them, and LAMPS. Wickwater is at (0, 0)-(33, 21) on the
## eastern shore.
##
## Regions, around the ring: the Lanternless Shore (22-25), cold lamps along the road; the
## Mothwood (25-28) in the north, under silk; the Shatterfields (28-31) in the west, where
## the sky fell with the daylight still in it; the Quiet (30-33) in the south, where nobody
## has moved for a while. It touches the shore again: the road there is short and unwise.
## A causeway goes north from Hush to the last lighthouse, in the middle of the Mere.

const SEED: int = 97
const MAP_PATH: String = "res://src/world/overworld/duskmere_map.tscn"
const Folk = preload("res://tools/content/dusk_folk.gd")
const TOWN: GDScript = preload("res://tools/content/wickwater_painter.gd")
const SHOP: String = "res://data/shops/dusk_merchant.tres"
const FORGE: String = "res://data/crafting/dusk_forge.tres"
const CAULDRON: String = "res://data/crafting/dusk_cauldron.tres"
const WORKBENCH: String = "res://data/crafting/dusk_workbench.tres"
const GROUND: String = "Duskgrass"
const GROUND_ROW: int = 392
const PLATEAU: int = 396
const EARTH: Array[Vector2i] = [Vector2i(0, 4), Vector2i(1, 4)]
const MOSSDIM_ROW: int = 393
const GLASSDUST_ROW: int = 394
const HUSHASH_ROW: int = 395
const MOSSDIM_PLATEAU_ROW: int = 398
const GLASSDUST_PLATEAU_ROW: int = 399
const HUSHASH_PLATEAU_ROW: int = 400

const LAMPWILLOW: StringName = &"lampwillow"
const PALEBIRCH: StringName = &"palebirch"
const SILKTREE: StringName = &"silktree"
const SKYSHARD: StringName = &"skyshard"
const STILLPOPLAR: StringName = &"stillpoplar"
const DEADLAMP: StringName = &"deadlamp"
const COCOON: StringName = &"cocoon"
const GLOWCAP: StringName = &"glowcap"
const SKYGLASS: StringName = &"skyglass"
const STILLFOLK: StringName = &"stillfolk"
const BLACKSTONE: StringName = &"blackstone"
const PALESTONE: StringName = &"palestone"
const UPBOAT: StringName = &"upboat"
const CANDLESTAND: StringName = &"candlestand"
const QUIETBELL: StringName = &"quietbell"
const LOG: StringName = &"log"
const STUMP: StringName = &"stump"
const DRIFTWOOD: StringName = &"driftwood"
const CAMPFIRE: Vector2i = Vector2i(7, 29)

const SHORE_STYLE: Dictionary = {
	"trees": [[LAMPWILLOW, 5.0], [PALEBIRCH, 0.5]],
	"tree_base": 0.04,
	"tree_grove": 0.38,
	"tree_edge": 0.32,
	"clutter": [[BLACKSTONE, 0.012], [DEADLAMP, 0.003], [UPBOAT, 0.002], [STUMP, 0.003]],
	"decor": [[&"duskblade", 0.09], [&"nightbell", 0.03], [&"waxdrop", 0.006]],
	"water_decor": [[&"starpool", 0.06]],
}
const MOTH_STYLE: Dictionary = {
	"trees": [[PALEBIRCH, 5.0], [SILKTREE, 2.6]],
	"tree_base": 0.055,
	"tree_grove": 0.46,
	"tree_edge": 0.4,
	"clutter": [[GLOWCAP, 0.014], [COCOON, 0.009], [BLACKSTONE, 0.004], [LOG, 0.004]],
	"decor": [[&"nightbell", 0.06], [&"mothwing", 0.012], [&"duskblade", 0.05]],
	"water_decor": [[&"starpool", 0.06]],
	"grass_row": MOSSDIM_ROW,
	"plateau_row": MOSSDIM_PLATEAU_ROW,
}
const GLASS_STYLE: Dictionary = {
	"trees": [[SKYSHARD, 5.0], [PALEBIRCH, 0.3]],
	"tree_base": 0.02,
	"tree_grove": 0.26,
	"tree_edge": 0.2,
	"clutter": [[SKYGLASS, 0.014], [PALESTONE, 0.007], [DEADLAMP, 0.002]],
	"decor": [[&"glassbit", 0.06], [&"duskblade", 0.01]],
	"water_decor": [[&"starpool", 0.06]],
	"grass_row": GLASSDUST_ROW,
	"plateau_row": GLASSDUST_PLATEAU_ROW,
}
const QUIET_STYLE: Dictionary = {
	"trees": [[STILLPOPLAR, 5.0]],
	"tree_base": 0.032,
	"tree_grove": 0.34,
	"tree_edge": 0.3,
	"clutter": [[PALESTONE, 0.01], [STILLFOLK, 0.006], [QUIETBELL, 0.002], [DEADLAMP, 0.002]],
	"decor": [[&"ashleaf", 0.06], [&"waxdrop", 0.006]],
	"water_decor": [[&"starpool", 0.06]],
	"grass_row": HUSHASH_ROW,
	"plateau_row": HUSHASH_PLATEAU_ROW,
}

const ZONES: Array[Dictionary] = [
	{
		"id": &"wickwater",
		"name": "Wickwater",
		"rect": Rect2i(0, 0, 34, 22),
		"levels": Vector2i.ZERO
	},
	{
		"id": &"lanternless_shore",
		"name": "The Lanternless Shore",
		"hearts":
		[Vector3(10, 10, 40), Vector3(16, 48, 30), Vector3(-22, -14, 28), Vector3(4, -42, 28)],
		"label": Vector2i(4, -20),
		"levels": Vector2i(22, 25),
		"tint": Color(1.25, 1.2, 1.12),
		"fog": 0.12,
		"dark": 0.9,
		"style": SHORE_STYLE,
	},
	{
		"id": &"mothwood",
		"name": "The Mothwood",
		"hearts": [Vector3(-42, -80, 40), Vector3(-90, -86, 40), Vector3(-126, -86, 30)],
		"label": Vector2i(-84, -104),
		"levels": Vector2i(25, 28),
		"tint": Color(1.3, 1.2, 1.1),
		"fog": 0.2,
		"dark": 0.9,
		"style": MOTH_STYLE,
	},
	{
		"id": &"shatterfields",
		"name": "The Shatterfields",
		"hearts": [Vector3(-172, -56, 36), Vector3(-176, -10, 38), Vector3(-154, 14, 24)],
		"label": Vector2i(-172, 6),
		"levels": Vector2i(28, 31),
		"tint": Color(1.35, 1.35, 1.3),
		"fog": 0.05,
		"dark": 0.8,
		"style": GLASS_STYLE,
	},
	{
		"id": &"the_quiet",
		"name": "The Quiet",
		"hearts":
		[Vector3(-150, 62, 36), Vector3(-106, 56, 40), Vector3(-60, 58, 34), Vector3(-85, 8, 22)],
		"label": Vector2i(-120, 80),
		"levels": Vector2i(30, 33),
		"tint": Color(1.15, 1.12, 1.05),
		"fog": 0.35,
		"dark": 0.95,
		"style": QUIET_STYLE,
	},
]

const TIDY_POOLS: bool = true
const WORLD: Rect2i = Rect2i(-218, -130, 296, 236)
const COAST: PackedVector2Array = [
	Vector2(38, -4),
	Vector2(40, 8),
	Vector2(38, 24),
	Vector2(42, 38),
	Vector2(34, 50),
	Vector2(38, 64),
	Vector2(24, 74),
	Vector2(4, 70),
	Vector2(-14, 80),
	Vector2(-36, 78),
	Vector2(-58, 90),
	Vector2(-82, 86),
	Vector2(-106, 94),
	Vector2(-128, 86),
	Vector2(-150, 90),
	Vector2(-168, 76),
	Vector2(-186, 70),
	Vector2(-184, 50),
	Vector2(-198, 34),
	Vector2(-194, 12),
	Vector2(-206, -8),
	Vector2(-198, -30),
	Vector2(-204, -52),
	Vector2(-190, -70),
	Vector2(-186, -90),
	Vector2(-166, -98),
	Vector2(-148, -112),
	Vector2(-124, -108),
	Vector2(-102, -118),
	Vector2(-80, -110),
	Vector2(-58, -116),
	Vector2(-36, -104),
	Vector2(-16, -106),
	Vector2(0, -92),
	Vector2(-4, -76),
	Vector2(12, -64),
	Vector2(8, -46),
	Vector2(22, -36),
	Vector2(20, -20),
	Vector2(34, -14),
]
const MORE_COASTS: Array[PackedVector2Array] = []
const ISLANDS: Array[Array] = [
	# Lights were seen on all of these, once.
	[Vector2(58, -30), Vector2(6, 4)],
	[Vector2(62, 44), Vector2(5, 3)],
	[Vector2(24, -96), Vector2(6, 4)],
	[Vector2(-212, 78), Vector2(4, 3)],
	[Vector2(30, 92), Vector2(6, 3)],
]
const RANGES: Array[Dictionary] = [
	# Lanternless Shore: low black hills, and the ones that keep the Quiet out.
	{"points": [Vector2(-15, -36), Vector2(-11, -40)], "width": 6.0},
	{"points": [Vector2(-3, 31), Vector2(4, 33)], "width": 7.0},
	{"points": [Vector2(-24, 22), Vector2(-18, 32)], "width": 8.0},
	{"points": [Vector2(-24, 68), Vector2(-15, 67)], "width": 7.0},
	{"points": [Vector2(18, 56), Vector2(26, 54)], "width": 7.0},
	{"points": [Vector2(12, -30), Vector2(13, -24)], "width": 6.0},
	{"points": [Vector2(-30, 40), Vector2(-23, 45)], "width": 8.0},
	{"points": [Vector2(24, 34), Vector2(31, 32)], "width": 6.0},
	# Mothwood: mossy banks.
	{"points": [Vector2(-12, -88), Vector2(-10, -84)], "width": 6.0},
	{"points": [Vector2(-82, -98), Vector2(-74, -96)], "width": 7.0},
	{"points": [Vector2(-58, -100), Vector2(-50, -102)], "width": 7.0},
	{"points": [Vector2(-124, -96), Vector2(-118, -98)], "width": 7.0},
	{"points": [Vector2(-104, -56), Vector2(-94, -58)], "width": 7.0},
	{"points": [Vector2(-136, -84), Vector2(-128, -86)], "width": 7.0},
	{"points": [Vector2(-22, -66), Vector2(-18, -62)], "width": 5.0},
	{"points": [Vector2(-80, -62), Vector2(-74, -60)], "width": 6.0},
	# The Shatterfields: where the sky hit the ground, and the ground gave way.
	{"points": [Vector2(-190, -44), Vector2(-184, -40)], "width": 7.0},
	{"points": [Vector2(-150, -76), Vector2(-142, -78)], "width": 7.0},
	{"points": [Vector2(-178, -78), Vector2(-170, -80)], "width": 7.0},
	{"points": [Vector2(-152, -30), Vector2(-146, -24)], "width": 7.0},
	{"points": [Vector2(-190, -6), Vector2(-184, -2)], "width": 7.0},
	{"points": [Vector2(-176, 14), Vector2(-168, 16)], "width": 7.0},
	{"points": [Vector2(-146, -43), Vector2(-140, -46)], "width": 6.0},
	{"points": [Vector2(-186, 30), Vector2(-180, 32)], "width": 6.0},
	# The Quiet: hills that have not moved either.
	{"points": [Vector2(-168, 44), Vector2(-160, 42)], "width": 7.0},
	{"points": [Vector2(-140, 72), Vector2(-132, 74)], "width": 7.0},
	{"points": [Vector2(-126, 34), Vector2(-118, 32)], "width": 7.0},
	{"points": [Vector2(-84, 72), Vector2(-76, 74)], "width": 7.0},
	{"points": [Vector2(-70, 40), Vector2(-62, 42)], "width": 7.0},
	{"points": [Vector2(-42, 64), Vector2(-36, 68)], "width": 7.0},
	{"points": [Vector2(-160, 64), Vector2(-154, 66)], "width": 7.0},
	{"points": [Vector2(-104, 76), Vector2(-96, 77)], "width": 7.0},
	{"points": [Vector2(-50, 44), Vector2(-44, 48)], "width": 6.0},
]
const PATHS: Array[Dictionary] = [
	# The Lamp Road: Wickwater -> Lampend.
	{
		"points":
		[Vector2(0, 11), Vector2(-12, 10), Vector2(-21, 3), Vector2(-23, -8), Vector2(-24, -18)],
		"width": 2.0
	},
	# From the plot for sale to the road.
	{"points": [Vector2(-9.5, 4), Vector2(-10, 11)], "width": 1.4},
	# Lampend -> the Mothwood -> Mothering.
	{
		"points":
		[
			Vector2(-24, -18),
			Vector2(-26, -34),
			Vector2(-32, -50),
			Vector2(-36, -58),
			Vector2(-50, -58),
			Vector2(-58, -70),
			Vector2(-66, -80)
		],
		"width": 2.0
	},
	# North out of town, along the shore, and round through the trees.
	{
		"points":
		[
			Vector2(17, -1),
			Vector2(15, -14),
			Vector2(4, -28),
			Vector2(-3, -46),
			Vector2(-8, -66),
			Vector2(-20, -78),
			Vector2(-32, -83),
			Vector2(-46, -83),
			Vector2(-66, -80)
		],
		"width": 1.6
	},
	# Mothering -> Paneside.
	{
		"points":
		[
			Vector2(-66, -80),
			Vector2(-88, -78),
			Vector2(-108, -70),
			Vector2(-128, -70),
			Vector2(-146, -58),
			Vector2(-164, -46)
		],
		"width": 1.9
	},
	# To the Wardrobe.
	{"points": [Vector2(-88, -78), Vector2(-98, -88), Vector2(-104, -95)], "width": 1.5},
	# Paneside -> the Quiet -> Hush.
	{
		"points":
		[
			Vector2(-164, -46),
			Vector2(-166, -26),
			Vector2(-158, -6),
			Vector2(-152, 14),
			Vector2(-144, 34),
			Vector2(-126, 48),
			Vector2(-106, 56)
		],
		"width": 1.9
	},
	# To the Fallen Sky.
	{"points": [Vector2(-166, -26), Vector2(-175, -22), Vector2(-182, -21)], "width": 1.5},
	# Hush -> the causeway -> the last lighthouse.
	{
		"points":
		[
			Vector2(-106, 56),
			Vector2(-99, 55),
			Vector2(-97, 45),
			Vector2(-88, 34),
			Vector2(-85, 24),
			Vector2(-85, 10),
			Vector2(-85, -6)
		],
		"width": 1.8
	},
	# The other way round, which nobody takes.
	{
		"points":
		[
			Vector2(17, 22),
			Vector2(16, 36),
			Vector2(6, 50),
			Vector2(-14, 56),
			Vector2(-34, 54),
			Vector2(-58, 62),
			Vector2(-82, 60),
			Vector2(-106, 56)
		],
		"width": 1.8
	},
]
## The quay and two bridges over the Unwatched.
const PIERS: Array[Rect2i] = [
	Rect2i(23, 9, 33, 3), Rect2i(-50, -59, 13, 3), Rect2i(-46, -84, 13, 3)
]
const FERRIES: Array[Dictionary] = [
	{"name": "Ferry", "cell": Vector2i(48, 9), "title": "The Good Evening"}
]
const HOUSES: Array[Array] = [
	[Vector2i(48, 7), &"ship_evening"],
	# Wickwater, around the lantern that has never gone out.
	[Vector2i(17, 12), &"great_lantern"],
	[Vector2i(6, 6), &"house_wick"],
	[Vector2i(12, 4), &"house_gable"],
	[Vector2i(23, 4), &"house_wick"],
	[Vector2i(30, 6), &"house_gable"],
	[Vector2i(4, 19), &"house_gable"],
	[Vector2i(11, 20), &"house_wick"],
	[Vector2i(23, 20), &"house_gable"],
	[Vector2i(30, 18), &"house_wick"],
	[Vector2i(10, 8), &"stall_lamp"],
	[Vector2i(19, 4), &"dusklamp"],
	[Vector2i(14, 17), &"dusklamp"],
	[Vector2i(27, 16), &"dusklamp"],
	[Vector2i(2, 9), &"dusklamp"],
	# Lampend, which used to be a stop on the way.
	[Vector2i(-33, -19), &"house_gable"],
	[Vector2i(-15, -21), &"house_wick"],
	[Vector2i(-14, -12), &"house_wick"],
	[Vector2i(-32, -11), &"stall_lamp"],
	[Vector2i(-29, -21), &"dusklamp"],
	# Mothering, behind a good many curtains.
	[Vector2i(-75, -83), &"house_silk"],
	[Vector2i(-57, -86), &"house_silk"],
	[Vector2i(-51, -75), &"house_silk"],
	[Vector2i(-76, -72), &"house_gable"],
	[Vector2i(-69, -83), &"dusklamp"],
	# The Wardrobe.
	[Vector2i(-104, -98), &"the_wardrobe"],
	# Paneside, where they are trying to put it back together.
	[Vector2i(-174, -49), &"house_gable"],
	[Vector2i(-156, -59), &"house_wick"],
	[Vector2i(-155, -41), &"house_gable"],
	[Vector2i(-174, -40), &"stall_lamp"],
	[Vector2i(-168, -49), &"dusklamp"],
	# The biggest piece.
	[Vector2i(-183, -24), &"fallen_sky"],
	# Hush, and its Reading Room.
	[Vector2i(-106, 51), &"reading_room"],
	[Vector2i(-115, 46), &"house_wick"],
	[Vector2i(-94, 53), &"house_gable"],
	[Vector2i(-96, 65), &"house_wick"],
	[Vector2i(-117, 65), &"house_gable"],
	[Vector2i(-112, 51), &"dusklamp"],
	# The tower that everybody is waiting for.
	[Vector2i(-58, 59), &"six_oclock"],
	# The last lighthouse, on its causeway in the Mere.
	[Vector2i(-85, -8), &"last_lighthouse"],
	# Lamps along the roads, all of them out (LAMPS).
	[Vector2i(-12, 13), &"dusklamp_out"],
	[Vector2i(-22, -29), &"dusklamp_out"],
	[Vector2i(-29, -51), &"dusklamp_out"],
	[Vector2i(-49, -62), &"dusklamp_out"],
	[Vector2i(12, -10), &"dusklamp_out"],
	[Vector2i(6, -31), &"dusklamp_out"],
	[Vector2i(-8, -54), &"dusklamp_out"],
	[Vector2i(-19, -72), &"dusklamp_out"],
	[Vector2i(-44, -86), &"dusklamp_out"],
	[Vector2i(-85, -82), &"dusklamp_out"],
	[Vector2i(-108, -74), &"dusklamp_out"],
	[Vector2i(-133, -70), &"dusklamp_out"],
	[Vector2i(-150, -51), &"dusklamp_out"],
	[Vector2i(-168, -33), &"dusklamp_out"],
	[Vector2i(-163, -10), &"dusklamp_out"],
	[Vector2i(-150, 10), &"dusklamp_out"],
	[Vector2i(-138, 35), &"dusklamp_out"],
	[Vector2i(-99, 42), &"dusklamp_out"],
	[Vector2i(-88, 24), &"dusklamp_out"],
	[Vector2i(13, 32), &"dusklamp_out"],
	[Vector2i(4, 47), &"dusklamp_out"],
	[Vector2i(-18, 59), &"dusklamp_out"],
	[Vector2i(-67, 65), &"dusklamp_out"],
]
const PONDS: Array[Array] = [
	# Water too heavy to go up with the rest.
	[Vector2(-85, -34), Vector2(38, 13)],
	[Vector2(-113, -14), Vector2(15, 17)],
	[Vector2(-57, -14), Vector2(15, 17)],
	[Vector2(12, 42), Vector2(6, 4)],
	[Vector2(-104, -86), Vector2(6, 4)],
	[Vector2(-168, -66), Vector2(6, 4)],
	[Vector2(-140, 56), Vector2(6, 4)],
	[Vector2(-24, -95), Vector2(5, 3)],
]
const CREEKS: Array[Dictionary] = [
	# The Unwatched: a stream that only runs when nobody is looking, so always, now.
	{
		"points":
		[
			Vector2(-34, -108),
			Vector2(-36, -94),
			Vector2(-40, -80),
			Vector2(-44, -58),
			Vector2(-52, -40)
		],
		"width": 4.5
	},
]
const FIELDS: Array[Dictionary] = []
## The plot of land for sale (HomePlot): its top left cell. Nothing else grows there.
const PLOT: Vector2i = Vector2i(-16, -6)
const OUTCROPS: Array[Array] = [
	[Vector2(-15, 40), Vector2(3.5, 3)],
	[Vector2(2, -49), Vector2(4, 3)],
	[Vector2(-34, 14), Vector2(3.5, 3)],
	[Vector2(8, 64), Vector2(3.5, 3)],
	[Vector2(-35, -31), Vector2(4, 3)],
	[Vector2(-6, -10), Vector2(3.5, 3)],
	[Vector2(-141, -94), Vector2(3.5, 3)],
	[Vector2(-113, -52), Vector2(3.5, 3)],
	[Vector2(-59, -52), Vector2(3.5, 3)],
	[Vector2(-122, -81), Vector2(4, 3)],
	[Vector2(-86, -57), Vector2(3.5, 3)],
	[Vector2(-22, -53), Vector2(3.5, 3)],
	[Vector2(-138, -30), Vector2(4, 3)],
	[Vector2(-129, 1), Vector2(3.5, 3)],
	[Vector2(-165, 5), Vector2(3.5, 3)],
	[Vector2(-157, -95), Vector2(3.5, 3)],
	[Vector2(-176, 26), Vector2(4, 3)],
	[Vector2(-193, -36), Vector2(4, 3)],
	[Vector2(-123, 22), Vector2(3.5, 3)],
	[Vector2(-60, 10), Vector2(3.5, 3)],
	[Vector2(-117, 76), Vector2(3.5, 3)],
	[Vector2(-177, 55), Vector2(4, 3)],
	[Vector2(-107, 7), Vector2(4, 3)],
	[Vector2(-91, 47), Vector2(3.5, 3)],
]
const SIGNS: Array[Vector2i] = [
	Vector2i(-3, 8),
	Vector2i(20, -3),
	Vector2i(-21, -24),
	Vector2i(-62, -79),
	Vector2i(-167, -43),
	Vector2i(-103, 58),
	Vector2i(14, 25)
]
const ENTRANCES: Array[Dictionary] = []

const WAYSTONES: Array[Dictionary] = [
	{"id": &"wickwater", "cell": Vector2i(22, 14), "title": "Wickwater Waystone", "known": true},
	{"id": &"lampend", "cell": Vector2i(-20, -21), "title": "Lampend Waystone"},
	{"id": &"mothering", "cell": Vector2i(-64, -76), "title": "Mothering Waystone"},
	{"id": &"the_wardrobe", "cell": Vector2i(-97, -93), "title": "Wardrobe Waystone"},
	{"id": &"paneside", "cell": Vector2i(-161, -49), "title": "Paneside Waystone"},
	{"id": &"fallen_sky", "cell": Vector2i(-174, -19), "title": "Fallen Sky Waystone"},
	{"id": &"hush", "cell": Vector2i(-111, 58), "title": "Hush Waystone"},
	{"id": &"six_oclock", "cell": Vector2i(-52, 58), "title": "Six O'Clock Waystone"},
	{"id": &"last_lighthouse", "cell": Vector2i(-79, -2), "title": "Lighthouse Waystone"},
]
const LANDMARKS: Array[Dictionary] = [
	{"id": &"wickwater_quay", "cell": Vector2i(31, 10), "title": "Wickwater"},
	{"id": &"lampend", "cell": Vector2i(-24, -18), "title": "Lampend"},
	{"id": &"mothering", "cell": Vector2i(-66, -80), "title": "Mothering"},
	{"id": &"the_wardrobe", "cell": Vector2i(-104, -95), "title": "The Wardrobe"},
	{"id": &"paneside", "cell": Vector2i(-164, -46), "title": "Paneside"},
	{"id": &"fallen_sky", "cell": Vector2i(-182, -21), "title": "The Fallen Sky"},
	{"id": &"hush", "cell": Vector2i(-106, 56), "title": "Hush"},
	{"id": &"six_oclock", "cell": Vector2i(-58, 62), "title": "Six O'Clock"},
	{"id": &"last_lighthouse", "cell": Vector2i(-85, -5), "title": "The Last Lighthouse"},
]
const PROPS: Array[Array] = [
	# Wickwater.
	[Vector2i(12, 15), CAMPFIRE],
	[Vector2i(10, 16), LOG],
	[Vector2i(33, 21), LAMPWILLOW],
	[Vector2i(2, 15), LAMPWILLOW],
	[Vector2i(21, 8), CANDLESTAND],
	# Lampend.
	[Vector2i(-19, -15), CAMPFIRE],
	[Vector2i(-17, -15), LOG],
	[Vector2i(-31, -14), UPBOAT],
	[Vector2i(-28, -12), DEADLAMP],
	# Mothering.
	[Vector2i(-63, -84), CAMPFIRE],
	[Vector2i(-60, -83), LOG],
	[Vector2i(-72, -78), COCOON],
	[Vector2i(-54, -83), COCOON],
	[Vector2i(-79, -81), GLOWCAP],
	# Around the Wardrobe.
	[Vector2i(-110, -95), COCOON],
	[Vector2i(-99, -99), COCOON],
	[Vector2i(-109, -92), GLOWCAP],
	# Paneside.
	[Vector2i(-160, -42), CAMPFIRE],
	[Vector2i(-158, -44), LOG],
	[Vector2i(-171, -45), SKYGLASS],
	[Vector2i(-169, -41), SKYGLASS],
	# Around the Fallen Sky.
	[Vector2i(-188, -20), SKYGLASS],
	[Vector2i(-177, -26), SKYGLASS],
	# Hush.
	[Vector2i(-110, 62), CAMPFIRE],
	[Vector2i(-112, 63), LOG],
	[Vector2i(-112, 55), QUIETBELL],
	[Vector2i(-102, 60), STILLFOLK],
	# Around the tower: they had all agreed.
	[Vector2i(-54, 63), STILLFOLK],
	[Vector2i(-62, 58), STILLFOLK],
	[Vector2i(-61, 64), STILLFOLK],
	# The causeway.
	[Vector2i(-79, -7), CANDLESTAND],
	[Vector2i(-91, -5), UPBOAT],
]
const FIRE: Color = Color(1.0, 0.7, 0.4)
const WINDOW: Color = Color(1.0, 0.75, 0.42)
const DAY: Color = Color(0.7, 0.88, 1.0)
const LIGHTS: Array[Array] = [
	[Vector2i(12, 15), 80, FIRE],
	[Vector2i(-19, -15), 80, FIRE],
	[Vector2i(-63, -84), 80, FIRE],
	[Vector2i(-160, -42), 80, FIRE],
	[Vector2i(-110, 62), 80, FIRE],
	[Vector2i(17, 9), 170, FIRE],
	[Vector2i(6, 5), 56, WINDOW],
	[Vector2i(12, 3), 56, WINDOW],
	[Vector2i(23, 3), 56, WINDOW],
	[Vector2i(30, 5), 56, WINDOW],
	[Vector2i(4, 18), 56, WINDOW],
	[Vector2i(11, 19), 56, WINDOW],
	[Vector2i(23, 19), 56, WINDOW],
	[Vector2i(30, 17), 56, WINDOW],
	[Vector2i(19, 0), 88, WINDOW],
	[Vector2i(14, 13), 88, WINDOW],
	[Vector2i(27, 12), 88, WINDOW],
	[Vector2i(2, 5), 88, WINDOW],
	[Vector2i(-33, -20), 56, WINDOW],
	[Vector2i(-15, -22), 56, WINDOW],
	[Vector2i(-14, -13), 56, WINDOW],
	[Vector2i(-29, -25), 88, WINDOW],
	[Vector2i(-75, -84), 56, WINDOW],
	[Vector2i(-57, -87), 56, WINDOW],
	[Vector2i(-51, -76), 56, WINDOW],
	[Vector2i(-76, -73), 56, WINDOW],
	[Vector2i(-69, -87), 88, WINDOW],
	[Vector2i(-174, -50), 56, WINDOW],
	[Vector2i(-156, -60), 56, WINDOW],
	[Vector2i(-155, -42), 56, WINDOW],
	[Vector2i(-168, -53), 88, WINDOW],
	[Vector2i(-183, -27), 170, DAY],
	[Vector2i(-109, 49), 56, WINDOW],
	[Vector2i(-103, 49), 56, WINDOW],
	[Vector2i(-115, 45), 56, WINDOW],
	[Vector2i(-94, 52), 56, WINDOW],
	[Vector2i(-96, 64), 56, WINDOW],
	[Vector2i(-117, 64), 56, WINDOW],
	[Vector2i(-112, 47), 88, WINDOW],
	[Vector2i(-83, -8), 64, WINDOW],
	[Vector2i(21, 7), 60, FIRE],
	[Vector2i(-171, -46), 60, DAY],
	[Vector2i(-169, -42), 60, DAY],
	[Vector2i(-188, -21), 60, DAY],
	[Vector2i(-177, -27), 60, DAY],
	[Vector2i(-79, -8), 60, FIRE],
]
## Lamps that went out (LampPost), each on a `dusklamp_out` of HOUSES.
const LAMPS: Array[Vector2i] = [
	Vector2i(-12, 13),
	Vector2i(-22, -29),
	Vector2i(-29, -51),
	Vector2i(-49, -62),
	Vector2i(12, -10),
	Vector2i(6, -31),
	Vector2i(-8, -54),
	Vector2i(-19, -72),
	Vector2i(-44, -86),
	Vector2i(-85, -82),
	Vector2i(-108, -74),
	Vector2i(-133, -70),
	Vector2i(-150, -51),
	Vector2i(-168, -33),
	Vector2i(-163, -10),
	Vector2i(-150, 10),
	Vector2i(-138, 35),
	Vector2i(-99, 42),
	Vector2i(-88, 24),
	Vector2i(13, 32),
	Vector2i(4, 47),
	Vector2i(-18, 59),
	Vector2i(-67, 65)
]
const RESTS: Array[Vector2i] = [
	Vector2i(12, 15),
	Vector2i(-19, -15),
	Vector2i(-63, -84),
	Vector2i(-160, -42),
	Vector2i(-110, 62)
]

## See world_layout.gd.
const FISHING: Array[Array] = [
	[&"fish_lampfish", "sea", 4, Rect2i(20, -40, 40, 120)],
	[&"fish_lampfish", "fresh", 2, Rect2i(-72, -32, 34, 36)],
	[&"fish_lampfish", "fresh", 2, Rect2i(4, 36, 16, 12)],
	[&"fish_starcarp", "fresh", 4, Rect2i(-122, -50, 76, 20)],
	[&"fish_starcarp", "fresh", 1, Rect2i(-112, -92, 16, 12)],
	[&"fish_starcarp", "fresh", 1, Rect2i(-32, -98, 12, 8)],
	[&"fish_panefish", "fresh", 3, Rect2i(-132, -32, 24, 36)],
	[&"fish_panefish", "fresh", 2, Rect2i(-176, -72, 16, 12)],
	[&"fish_panefish", "sea", 2, Rect2i(-212, -60, 30, 90)],
	[&"fish_quiet", "fresh", 3, Rect2i(-104, -24, 40, 30)],
	[&"fish_quiet", "fresh", 2, Rect2i(-148, 50, 16, 12)],
]
const GATHER: Array[Array] = [
	# Lanternless Shore: wicklilies by the road, tideiron and gloamiron in the black hills.
	[Vector2i(-19, -42), &"wicklily"],
	[Vector2i(-19, 52), &"wicklily"],
	[Vector2i(-8, 19), &"wicklily"],
	[Vector2i(-1, -22), &"wicklily"],
	[Vector2i(-2, -60), &"wicklily"],
	[Vector2i(-31, -5), &"wicklily"],
	[Vector2i(-4, 49), &"wicklily"],
	[Vector2i(-23, 6), &"wicklily"],
	[Vector2i(-32, -26), &"wicklily"],
	[Vector2i(-13, -32), &"tideiron_vein"],
	[Vector2i(0, 39), &"gloamiron_vein"],
	[Vector2i(-21, 34), &"tideiron_vein"],
	[Vector2i(-20, 75), &"gloamiron_vein"],
	[Vector2i(22, 62), &"gloamiron_vein"],
	[Vector2i(12, -21), &"tideiron_vein"],
	[Vector2i(-26, 49), &"gloamiron_vein"],
	[Vector2i(28, 39), &"tideiron_vein"],
	# Mothwood: mothmallow, and gloamiron under the moss.
	[Vector2i(-25, -46), &"mothmallow"],
	[Vector2i(-117, -79), &"mothmallow"],
	[Vector2i(-129, -65), &"mothmallow"],
	[Vector2i(-30, -76), &"mothmallow"],
	[Vector2i(-41, -49), &"mothmallow"],
	[Vector2i(-27, -60), &"mothmallow"],
	[Vector2i(-145, -63), &"mothmallow"],
	[Vector2i(-100, -68), &"mothmallow"],
	[Vector2i(-46, -92), &"mothmallow"],
	[Vector2i(-11, -80), &"gloamiron_vein"],
	[Vector2i(-78, -90), &"gloamiron_vein"],
	[Vector2i(-54, -94), &"gloamiron_vein"],
	[Vector2i(-121, -90), &"gloamiron_vein"],
	[Vector2i(-99, -50), &"gloamiron_vein"],
	[Vector2i(-132, -78), &"tideiron_vein"],
	[Vector2i(-20, -58), &"gloamiron_vein"],
	[Vector2i(-77, -55), &"gloamiron_vein"],
	# The Shatterfields: noonmint where the light landed, daysilver where the sky did.
	[Vector2i(-167, -53), &"noonmint"],
	[Vector2i(-138, 23), &"noonmint"],
	[Vector2i(-152, -1), &"noonmint"],
	[Vector2i(-156, 13), &"noonmint"],
	[Vector2i(-168, -6), &"noonmint"],
	[Vector2i(-180, -15), &"noonmint"],
	[Vector2i(-161, -29), &"noonmint"],
	[Vector2i(-144, -54), &"noonmint"],
	[Vector2i(-151, -15), &"noonmint"],
	[Vector2i(-187, -35), &"daysilver_vein"],
	[Vector2i(-146, -70), &"daysilver_vein"],
	[Vector2i(-174, -72), &"gloamiron_vein"],
	[Vector2i(-149, -20), &"daysilver_vein"],
	[Vector2i(-187, 3), &"daysilver_vein"],
	[Vector2i(-172, 22), &"daysilver_vein"],
	[Vector2i(-143, -38), &"gloamiron_vein"],
	[Vector2i(-183, 37), &"daysilver_vein"],
	# The Quiet: stillwort; daysilver, and nadir on its way down.
	[Vector2i(-151, 31), &"stillwort"],
	[Vector2i(-79, 21), &"stillwort"],
	[Vector2i(-31, 50), &"stillwort"],
	[Vector2i(-86, 42), &"stillwort"],
	[Vector2i(-125, 43), &"stillwort"],
	[Vector2i(-124, 58), &"stillwort"],
	[Vector2i(-139, 43), &"stillwort"],
	[Vector2i(-137, 29), &"stillwort"],
	[Vector2i(-89, 6), &"stillwort"],
	[Vector2i(-164, 50), &"daysilver_vein"],
	[Vector2i(-136, 80), &"nadir_vein"],
	[Vector2i(-122, 40), &"daysilver_vein"],
	[Vector2i(-80, 80), &"nadir_vein"],
	[Vector2i(-66, 48), &"daysilver_vein"],
	[Vector2i(-39, 73), &"nadir_vein"],
	[Vector2i(-157, 72), &"daysilver_vein"],
	[Vector2i(-100, 83), &"daysilver_vein"],
	[Vector2i(-47, 52), &"nadir_vein"],
]

const CAMPS: Array[Dictionary] = [
	# The Lanternless Shore (22-25).
	{"cell": Vector2i(-11, 23), "members": [&"wickthief", &"wickthief"], "level": 22},
	{"cell": Vector2i(23, -12), "members": [&"wickthief", &"wickthief"], "level": 22},
	{"cell": Vector2i(6, -13), "members": [&"wickthief"], "level": 22},
	{"cell": Vector2i(-7, 39), "members": [&"wickthief"], "level": 22},
	{"cell": Vector2i(24, 41), "members": [&"wickthief", &"blindgull"], "level": 23},
	{"cell": Vector2i(-20, 12), "members": [&"wickthief", &"blindgull"], "level": 23},
	{"cell": Vector2i(-7, -27), "members": [&"blindgull", &"blindgull"], "level": 23},
	{"cell": Vector2i(-31, 3), "members": [&"blindgull", &"blindgull"], "level": 23},
	{"cell": Vector2i(10, 57), "members": [&"wickthief", &"wickthief", &"blindgull"], "level": 23},
	{"cell": Vector2i(10, -37), "members": [&"snuffer", &"wickthief"], "level": 24},
	{"cell": Vector2i(-39, -8), "members": [&"snuffer", &"wickthief"], "level": 24},
	{"cell": Vector2i(30, 62), "members": [&"snuffer", &"blindgull"], "level": 24},
	{"cell": Vector2i(-5, 65), "members": [&"snuffer", &"blindgull"], "level": 24},
	{
		"cell": Vector2i(-41, -24),
		"members": [&"blindgull", &"wickthief", &"blindgull"],
		"level": 24
	},
	{"cell": Vector2i(-49, 13), "members": [&"blindgull", &"wickthief", &"blindgull"], "level": 24},
	{"cell": Vector2i(-10, -48), "members": [&"snuffer", &"wickthief", &"blindgull"], "level": 25},
	{"cell": Vector2i(-34, -38), "members": [&"snuffer", &"wickthief", &"blindgull"], "level": 25},
	{"cell": Vector2i(1, -56), "members": [&"snuffer", &"blindgull", &"blindgull"], "level": 25},
	# The Mothwood (25-28).
	{"cell": Vector2i(-30, -64), "members": [&"motheaten"], "level": 25},
	{"cell": Vector2i(-16, -55), "members": [&"motheaten"], "level": 25},
	{"cell": Vector2i(-48, -68), "members": [&"motheaten"], "level": 25},
	{"cell": Vector2i(-40, -41), "members": [&"motheaten", &"motheaten"], "level": 25},
	{"cell": Vector2i(-54, -52), "members": [&"motheaten", &"motheaten"], "level": 25},
	{"cell": Vector2i(-26, -88), "members": [&"motheaten", &"lampmoth"], "level": 26},
	{"cell": Vector2i(-53, -92), "members": [&"motheaten", &"lampmoth"], "level": 26},
	{"cell": Vector2i(-81, -50), "members": [&"lampmoth", &"lampmoth"], "level": 26},
	{"cell": Vector2i(-88, -63), "members": [&"lampmoth", &"lampmoth"], "level": 26},
	{"cell": Vector2i(-69, -106), "members": [&"lampmoth", &"motheaten", &"lampmoth"], "level": 26},
	{"cell": Vector2i(-86, -91), "members": [&"lampmoth", &"motheaten", &"lampmoth"], "level": 26},
	{"cell": Vector2i(-107, -49), "members": [&"veilspinner", &"motheaten"], "level": 27},
	{"cell": Vector2i(-94, -108), "members": [&"veilspinner", &"motheaten"], "level": 27},
	{"cell": Vector2i(-117, -59), "members": [&"veilspinner", &"lampmoth"], "level": 27},
	{"cell": Vector2i(-108, -104), "members": [&"veilspinner", &"lampmoth"], "level": 27},
	{"cell": Vector2i(-117, -87), "members": [&"motheaten", &"lampmoth", &"lampmoth"], "level": 27},
	{"cell": Vector2i(-132, -50), "members": [&"motheaten", &"lampmoth", &"lampmoth"], "level": 27},
	{
		"cell": Vector2i(-134, -76),
		"members": [&"veilspinner", &"motheaten", &"lampmoth"],
		"level": 28
	},
	{
		"cell": Vector2i(-134, -96),
		"members": [&"veilspinner", &"motheaten", &"lampmoth"],
		"level": 28
	},
	{
		"cell": Vector2i(-146, -69),
		"members": [&"veilspinner", &"motheaten", &"motheaten"],
		"level": 28
	},
	{
		"cell": Vector2i(-148, -92),
		"members": [&"veilspinner", &"motheaten", &"motheaten"],
		"level": 28
	},
	# The Shatterfields (28-31).
	{"cell": Vector2i(-153, -66), "members": [&"reflection"], "level": 28},
	{"cell": Vector2i(-139, -53), "members": [&"reflection"], "level": 28},
	{"cell": Vector2i(-159, -81), "members": [&"reflection"], "level": 28},
	{"cell": Vector2i(-136, -38), "members": [&"reflection", &"shardling"], "level": 28},
	{"cell": Vector2i(-171, -89), "members": [&"reflection", &"shardling"], "level": 28},
	{"cell": Vector2i(-138, -24), "members": [&"reflection", &"reflection"], "level": 28},
	{"cell": Vector2i(-158, -25), "members": [&"reflection", &"reflection"], "level": 28},
	{"cell": Vector2i(-188, -58), "members": [&"shardling", &"reflection"], "level": 29},
	{"cell": Vector2i(-176, -33), "members": [&"shardling", &"reflection"], "level": 29},
	{"cell": Vector2i(-134, -11), "members": [&"shardling", &"shardling"], "level": 29},
	{"cell": Vector2i(-152, -9), "members": [&"shardling", &"shardling"], "level": 29},
	{
		"cell": Vector2i(-172, -1),
		"members": [&"reflection", &"reflection", &"shardling"],
		"level": 29
	},
	{
		"cell": Vector2i(-144, 11),
		"members": [&"reflection", &"reflection", &"shardling"],
		"level": 29
	},
	{"cell": Vector2i(-197, -14), "members": [&"glazier", &"reflection"], "level": 30},
	{"cell": Vector2i(-163, 10), "members": [&"glazier", &"reflection"], "level": 30},
	{"cell": Vector2i(-129, 13), "members": [&"glazier", &"shardling"], "level": 30},
	{"cell": Vector2i(-192, 3), "members": [&"glazier", &"shardling"], "level": 30},
	{"cell": Vector2i(-156, 24), "members": [&"glazier", &"reflection", &"shardling"], "level": 30},
	{"cell": Vector2i(-182, 20), "members": [&"glazier", &"reflection", &"shardling"], "level": 30},
	{"cell": Vector2i(-169, 31), "members": [&"glazier", &"reflection", &"shardling"], "level": 31},
	{"cell": Vector2i(-186, 38), "members": [&"glazier", &"reflection", &"shardling"], "level": 31},
	# The Quiet (30-33).
	{"cell": Vector2i(-147, 42), "members": [&"hushhound"], "level": 30},
	{"cell": Vector2i(-157, 55), "members": [&"hushhound"], "level": 30},
	{"cell": Vector2i(-170, 68), "members": [&"hushhound", &"hushhound"], "level": 30},
	{"cell": Vector2i(-146, 65), "members": [&"hushhound", &"hushhound"], "level": 30},
	{"cell": Vector2i(-130, 63), "members": [&"standstill", &"hushhound"], "level": 31},
	{"cell": Vector2i(-129, 26), "members": [&"standstill", &"hushhound"], "level": 31},
	{"cell": Vector2i(-104, 84), "members": [&"standstill", &"standstill"], "level": 31},
	{"cell": Vector2i(-108, 30), "members": [&"standstill", &"standstill"], "level": 31},
	{"cell": Vector2i(-85, 80), "members": [&"shusher"], "level": 31},
	{"cell": Vector2i(-87, 50), "members": [&"shusher"], "level": 31},
	{"cell": Vector2i(-113, 8), "members": [&"shusher", &"standstill"], "level": 32},
	{"cell": Vector2i(-56, 78), "members": [&"shusher", &"standstill"], "level": 32},
	{"cell": Vector2i(-68, 51), "members": [&"shusher", &"hushhound"], "level": 32},
	{"cell": Vector2i(-78, 39), "members": [&"shusher", &"hushhound"], "level": 32},
	{"cell": Vector2i(-92, 14), "members": [&"longshadow", &"standstill"], "level": 32},
	{"cell": Vector2i(-47, 33), "members": [&"longshadow", &"standstill"], "level": 32},
	{"cell": Vector2i(-68, 20), "members": [&"shusher", &"longshadow"], "level": 33},
	{"cell": Vector2i(-95, -2), "members": [&"shusher", &"longshadow"], "level": 33},
	{
		"cell": Vector2i(-34, 19),
		"members": [&"longshadow", &"hushhound", &"standstill"],
		"level": 33
	},
	{
		"cell": Vector2i(-71, 3),
		"members": [&"longshadow", &"hushhound", &"standstill"],
		"level": 33
	},
	{"cell": Vector2i(-84, -16), "members": [&"shusher", &"longshadow", &"hushhound"], "level": 33},
	# Out at night only.
	{"cell": Vector2i(-37, 7), "members": [&"snuffer", &"snuffer"], "level": 24, "night": true},
	{
		"cell": Vector2i(-86, -68),
		"members": [&"veilspinner", &"veilspinner", &"lampmoth"],
		"level": 27,
		"night": true
	},
	{
		"cell": Vector2i(-134, 17),
		"members": [&"glazier", &"glazier", &"reflection"],
		"level": 30,
		"night": true
	},
	{
		"cell": Vector2i(-49, 69),
		"members": [&"longshadow", &"shusher", &"shusher"],
		"level": 33,
		"night": true
	},
	# Patrols on the roads.
	{
		"cell": Vector2i(-28, -38),
		"route": [Vector2i(-25, -28), Vector2i(-28, -38), Vector2i(-33, -48)],
		"members": [&"wickthief", &"blindgull"],
		"level": 24
	},
	{
		"cell": Vector2i(-88, -78),
		"route": [Vector2i(-78, -79), Vector2i(-88, -78), Vector2i(-98, -74)],
		"members": [&"motheaten", &"veilspinner"],
		"level": 26
	},
	{
		"cell": Vector2i(-142, -61),
		"route": [Vector2i(-134, -66), Vector2i(-142, -61), Vector2i(-150, -54)],
		"members": [&"reflection", &"shardling"],
		"level": 29
	},
	{
		"cell": Vector2i(-147, 28),
		"route": [Vector2i(-150, 20), Vector2i(-147, 28), Vector2i(-141, 37)],
		"members": [&"reflection", &"glazier"],
		"level": 30
	},
	{
		"cell": Vector2i(-85, 16),
		"route": [Vector2i(-85, 24), Vector2i(-85, 16), Vector2i(-85, 8)],
		"members": [&"longshadow", &"shusher"],
		"level": 33
	},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"wickthief": "res://src/entities/enemies/wickthief.tscn",
	&"blindgull": "res://src/entities/enemies/blindgull.tscn",
	&"snuffer": "res://src/entities/enemies/snuffer.tscn",
	&"motheaten": "res://src/entities/enemies/motheaten.tscn",
	&"lampmoth": "res://src/entities/enemies/lampmoth.tscn",
	&"veilspinner": "res://src/entities/enemies/veilspinner.tscn",
	&"reflection": "res://src/entities/enemies/reflection.tscn",
	&"shardling": "res://src/entities/enemies/shardling.tscn",
	&"glazier": "res://src/entities/enemies/glazier.tscn",
	&"hushhound": "res://src/entities/enemies/hushhound.tscn",
	&"standstill": "res://src/entities/enemies/standstill.tscn",
	&"shusher": "res://src/entities/enemies/shusher.tscn",
	&"longshadow": "res://src/entities/enemies/longshadow.tscn",
}

const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(20, 11),
	"Revive": Vector2(21, 15),
	"Harbor": Vector2(46, 10),
}
const NPCS: Array[Dictionary] = Folk.NPCS
const PLAYER_START: Vector2 = Vector2(328, 184)
