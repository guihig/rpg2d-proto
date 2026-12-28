extends RefCounted
## Where everything is in the Marrow Well, for tools/content/open_dungeon_builder.gd (all in
## map cells; format: hollow_layout.gd). In Marrowmoor the giant's thighbone split when it
## fell, and the well goes down through the split into the marrow, where its dreams pool.
## The moor folk come down here to sleep when the dreams get too loud up top; they live in the
## Lull, and keep watch over each other.
##
## The way through goes down: in at the Well Mouth, north, down into the Lull. The Spongework
## and the Dreaming Pools go down the west side to the Red Hollow, where the Marrow Mother
## makes blood for nobody; the Red Galleries and the Marrow Run go down the east to the
## Nightmare's Bed. Either one lets the Soft Door open, below the Narrows, and at the Bottom
## of the Well is the Long Fall.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "well"
const TITLE: String = "The Marrow Well"
const FLAG: String = "reached_well"
const EXIT: String = "FromWell"
const LEVELS: Vector2i = Vector2i(35, 36)
const SIZE: Vector2i = Vector2i(140, 120)
const SHOP: String = "res://data/shops/well_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/giantsfall.tscn"
const DARKNESS: Color = Color(0.48, 0.36, 0.46)
const THEME: String = "well"
const TOWN: String = "The Lull"
const LIQUID: String = "wine"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "dreamer_tent"
const BANNER: String = "well_banner"

const REGIONS: Array[Array] = [
	["The Well Mouth", Vector2i(70, 10), Vector2(11, 6), "ruin"],
	["The Lull", Vector2i(70, 30), Vector2(18, 9), "town"],
	["The Spongework", Vector2i(24, 40), Vector2(14, 10), "ruin"],
	["The Red Galleries", Vector2i(116, 40), Vector2(14, 10), "ruin"],
	["The Dreaming Pools", Vector2i(24, 80), Vector2(13, 10), "ruin"],
	["The Marrow Run", Vector2i(116, 80), Vector2(13, 10), "ruin"],
	["The Narrows", Vector2i(70, 74), Vector2(16, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["RedHollow", "The Red Hollow", Rect2i(4, 98, 26, 16), "marrow_mother", 35, Vector2i(17, 107)],
	[
		"NightmareBed",
		"The Nightmare's Bed",
		Rect2i(110, 98, 26, 16),
		"old_nightmare",
		35,
		Vector2i(123, 107)
	],
	[
		"Heart",
		"The Bottom of the Well",
		Rect2i(53, 92, 34, 22),
		"the_long_fall",
		36,
		Vector2i(70, 103)
	],
]
const LIEUTENANTS: Array[String] = ["marrow_mother", "old_nightmare"]
const FINAL: String = "the_long_fall"
const WAYS: Array[Array] = [
	[4, Vector2i(70, 10), Vector2i(70, 30)],
	[4, Vector2i(55, 31), Vector2i(24, 40)],
	[4, Vector2i(85, 31), Vector2i(116, 40)],
	[4, Vector2i(24, 48), Vector2i(24, 80)],
	[4, Vector2i(116, 48), Vector2i(116, 80)],
	[4, Vector2i(24, 88), Vector2i(16, 100)],
	[4, Vector2i(116, 88), Vector2i(124, 100)],
	[4, Vector2i(36, 78), Vector2i(56, 74)],
	[4, Vector2i(104, 78), Vector2i(84, 74)],
	[4, Vector2i(70, 78), Vector2i(70, 96)],
	[3, Vector2i(70, 38), Vector2i(70, 70)],
]
const ROADS: Array[Array] = [
	[Vector2i(70, 6), Vector2i(70, 30), Vector2i(55, 31), Vector2i(24, 40), Vector2i(24, 80)],
	[Vector2i(70, 30), Vector2i(85, 31), Vector2i(116, 40), Vector2i(116, 80)],
	[Vector2i(24, 80), Vector2i(16, 98)],
	[Vector2i(116, 80), Vector2i(124, 98)],
	[Vector2i(70, 38), Vector2i(70, 90)],
]
const POOLS: Array[Array] = [
	# Where the marrow wells up through the bone (none in the lairs: a hero backing away from a
	# boss should not back into one)
	[Vector2i(14, 45), Vector2(2.8, 1.6)],
	[Vector2i(33, 46), Vector2(2.6, 1.5)],
	[Vector2i(126, 45), Vector2(2.8, 1.6)],
	[Vector2i(107, 46), Vector2(2.6, 1.5)],
	[Vector2i(15, 76), Vector2(3.4, 1.9)],
	[Vector2i(31, 85), Vector2(3.0, 1.7)],
	[Vector2i(14, 86), Vector2(2.4, 1.4)],
	[Vector2i(125, 76), Vector2(3.0, 1.7)],
	[Vector2i(109, 85), Vector2(2.6, 1.5)],
]

const SLEEPER: String = "deep_sleeper"
const THROWER: String = "splinter_thrower"
const SPEAKER: String = "dreamspeaker"
const MITE: String = "marrowmite"
const NEST: String = "marrow_bud"
const ENEMIES: Dictionary[String, String] = {
	SLEEPER: "res://src/entities/enemies/deep_sleeper.tscn",
	THROWER: "res://src/entities/enemies/splinter_thrower.tscn",
	SPEAKER: "res://src/entities/enemies/dreamspeaker.tscn",
	MITE: "res://src/entities/enemies/marrowmite.tscn",
	NEST: "res://src/entities/enemies/nest/marrow_bud.tscn",
	"marrow_mother": "res://src/entities/enemies/boss/marrow_mother.tscn",
	"old_nightmare": "res://src/entities/enemies/boss/old_nightmare.tscn",
	"the_long_fall": "res://src/entities/enemies/boss/the_long_fall.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(12, 38), &"rich_skyiron_vein"],
	[Vector2i(128, 38), &"rich_skyiron_vein"],
	[Vector2i(35, 80), &"rich_skyiron_vein"],
	[Vector2i(127, 81), &"rich_skyiron_vein"],
	[Vector2i(83, 72), &"rich_skyiron_vein"],
]
const CAMPS: Array[Array] = [
	# The Spongework
	[Vector2i(17, 38), 35, [NEST, MITE, MITE], ""],
	[Vector2i(31, 39), 35, [SLEEPER, THROWER], ""],
	[Vector2i(20, 47), 35, [SPEAKER, SLEEPER], ""],
	# The Red Galleries
	[Vector2i(109, 39), 35, [SPEAKER, SLEEPER], ""],
	[Vector2i(123, 38), 35, [THROWER, THROWER], ""],
	[Vector2i(120, 47), 35, [NEST, MITE, MITE], ""],
	# The Dreaming Pools: the sleepers who never came back up
	[Vector2i(18, 80), 35, [SLEEPER, SPEAKER], ""],
	[Vector2i(29, 77), 35, [NEST, MITE, THROWER], ""],
	# The Marrow Run
	[Vector2i(111, 77), 35, [THROWER, SLEEPER], ""],
	[Vector2i(122, 81), 35, [NEST, MITE, SPEAKER], ""],
	# The Narrows
	[Vector2i(62, 73), 35, [SPEAKER, THROWER], ""],
	[Vector2i(78, 75), 35, [SLEEPER, MITE], ""],
	# Patrols
	[Vector2i(24, 62), 35, [SLEEPER, MITE], [Vector2i(24, 56), Vector2i(24, 70)]],
	[Vector2i(116, 62), 35, [THROWER, MITE], [Vector2i(116, 56), Vector2i(116, 70)]],
	[Vector2i(41, 35), 35, [MITE, MITE], [Vector2i(37, 37), Vector2i(48, 33)]],
	[Vector2i(99, 35), 35, [SPEAKER, MITE], [Vector2i(103, 37), Vector2i(92, 33)]],
	[Vector2i(46, 76), 35, [SLEEPER, THROWER], [Vector2i(42, 77), Vector2i(52, 75)]],
	[Vector2i(94, 76), 35, [MITE, MITE], [Vector2i(98, 77), Vector2i(88, 75)]],
]
const WAYSTONES: Array[Array] = [
	["well_mouth", "Well Mouth Waystone", Vector2i(77, 13), true],
	["well_lull", "Lull Waystone", Vector2i(80, 33), false],
	["well_narrows", "Narrows Waystone", Vector2i(60, 77), false],
]
const LANDMARKS: Array[Array] = [["the_lull", "The Lull", Vector2i(70, 30)]]
const REST: Vector2i = Vector2i(76, 32)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(70, 7), "FromHub": Vector2i(70, 7)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(62, 10),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromWell",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(81, 97),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromWell",
		"Return",
		"Waystone: back outside",
		"Heart",
		"The waystone is warm, and very slightly damp. It has been dreaming of a sky."
	],
]
const SEAL_TITLE: String = "The Soft Door"
const SEALS_NEEDED: int = 1
const SEAL_CELL: Vector2i = Vector2i(69, 86)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(64, 79), Vector2i(76, 79)]

const NPCS: Array[Array] = [
	[
		"Sleepwarden",
		"Sleepwarden Agna Hollis",
		Vector2i(65, 27),
		"agna_hollis",
		[
			"The Lull. Speak softly; half of us are asleep and the other half are trying.",
			"Up top the dreams get too loud. Down here they're louder, but at least they're ours.",
		]
	],
	["Trader", "Mother Murl", Vector2i(77, 27), "mother_murl", []],
	[
		"Child",
		"Pim",
		Vector2i(61, 31),
		"pim_hollis",
		[
			"I dreamt I was the giant. I was ever so big, and then I wasn't anywhere at all.",
			"The Marrow Mother goes all swollen before the marrow comes up. Don't stand near her then.",
			"The Old Nightmare whispers first. If you can hear it, it can see you. Keep moving!",
		]
	],
]
const STASH: Vector2i = Vector2i(63, 33)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(76, 7)

const PLACED: Array[Array] = [
	# The Lull: tents and cots for the sleepers, a dreamcatcher over the way down
	["dreamer_tent", Vector2i(61, 26)],
	["dreamer_tent", Vector2i(80, 26)],
	["dreamer_tent", Vector2i(59, 36)],
	["sleeper_cot", Vector2i(64, 37)],
	["sleeper_cot", Vector2i(76, 37)],
	["dreamcatcher", Vector2i(75, 26)],
	["sleep_lamp", Vector2i(66, 24)],
	["sleep_lamp", Vector2i(78, 24)],
	["sleep_lamp", Vector2i(81, 30)],
	# The Well Mouth
	["vertebra_stack", Vector2i(79, 10)],
	["sleep_lamp", Vector2i(66, 13)],
	["sleep_lamp", Vector2i(74, 13)],
	# The Spongework
	["spongebone_column", Vector2i(16, 35)],
	["spongebone_column", Vector2i(27, 33)],
	["marrow_bud_big", Vector2i(35, 43)],
	["sleep_lamp", Vector2i(21, 36)],
	["sleep_lamp", Vector2i(28, 47)],
	# The Red Galleries
	["spongebone_column", Vector2i(114, 37)],
	["spongebone_column", Vector2i(112, 33)],
	["marrow_bud_big", Vector2i(106, 42)],
	["sleep_lamp", Vector2i(118, 36)],
	["sleep_lamp", Vector2i(111, 47)],
	# The Dreaming Pools
	["dreamcatcher", Vector2i(13, 81)],
	["sleeper_cot", Vector2i(30, 73)],
	["spongebone_column", Vector2i(20, 85)],
	["sleep_lamp", Vector2i(20, 75)],
	["sleep_lamp", Vector2i(28, 81)],
	# The Marrow Run
	["marrow_bud_big", Vector2i(121, 74)],
	["spongebone_column", Vector2i(108, 75)],
	["vertebra_stack", Vector2i(121, 87)],
	["sleep_lamp", Vector2i(119, 76)],
	["sleep_lamp", Vector2i(112, 82)],
	# The Narrows
	["vertebra_stack", Vector2i(85, 77)],
	["sleep_lamp", Vector2i(67, 76)],
	["sleep_lamp", Vector2i(73, 76)],
	# The lairs
	["marrow_bud_big", Vector2i(8, 102)],
	["marrow_bud_big", Vector2i(26, 102)],
	["sleep_lamp", Vector2i(8, 111)],
	["sleep_lamp", Vector2i(26, 111)],
	["dreamcatcher", Vector2i(114, 102)],
	["dreamcatcher", Vector2i(132, 102)],
	["sleep_lamp", Vector2i(114, 111)],
	["sleep_lamp", Vector2i(132, 111)],
	["spongebone_column", Vector2i(57, 98)],
	["spongebone_column", Vector2i(83, 98)],
	["sky_shard", Vector2i(70, 110)],
	["sleep_lamp", Vector2i(59, 108)],
	["sleep_lamp", Vector2i(81, 108)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(12, 98),
	Vector2i(22, 98),
	Vector2i(118, 98),
	Vector2i(128, 98),
	Vector2i(64, 92),
	Vector2i(76, 92),
]
const SCATTER: Dictionary[String, Array] = {
	"The Spongework": [["bone_chips", 10], ["marrow_drops", 4]],
	"The Red Galleries": [["marrow_drops", 8], ["bone_chips", 5]],
	"The Dreaming Pools": [["marrow_drops", 6], ["bone_chips", 4]],
	"The Marrow Run": [["marrow_drops", 9], ["bone_chips", 4]],
	"The Narrows": [["bone_chips", 8]],
	"The Well Mouth": [["bone_chips", 4]],
	"The Lull": [["bone_chips", 3]],
}
