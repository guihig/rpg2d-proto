extends RefCounted
## Where everything is in Behind the Eye, for tools/content/open_dungeon_builder.gd (all in map
## cells; format: hollow_layout.gd). The Eye on the Skullcap is a socket of still water; swim
## down through it and you come up behind it, inside the skull. The Browhold folk who went in to
## listen to the giant think live in the Listening Room. It never finishes a thought: the last
## one it had, as it fell, is too bright and drowns the rest out.
##
## The way through: in at the Back of the Eye, south, up into the Listening Room. The Forgotten
## lies in the Blank, south-west, past the Optic Way; the Iris keeps the Lens Room, north-west,
## past the Folds; the Old Grudge sulks in its pit, north-east, past the Echo Chamber and the Old
## Paths. Two of them let the Last Fold open off the Sutures, and below it, in the middle of the
## mind, is the Last Thought.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "eye"
const TITLE: String = "Behind the Eye"
const FLAG: String = "reached_eye"
const EXIT: String = "FromEye"
const LEVELS: Vector2i = Vector2i(38, 39)
const SIZE: Vector2i = Vector2i(150, 130)
const SHOP: String = "res://data/shops/eye_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/giantsfall.tscn"
const DARKNESS: Color = Color(0.44, 0.42, 0.52)
const THEME: String = "eye"
const TOWN: String = "The Listening Room"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "listener_tent"
const BANNER: String = "eye_banner"

const REGIONS: Array[Array] = [
	["The Back of the Eye", Vector2i(75, 118), Vector2(11, 6), "ruin"],
	["The Listening Room", Vector2i(75, 96), Vector2(18, 8), "town"],
	["The Optic Way", Vector2i(26, 90), Vector2(13, 10), "ruin"],
	["The Echo Chamber", Vector2i(124, 90), Vector2(13, 10), "ruin"],
	["The Folds", Vector2i(28, 44), Vector2(12, 10), "ruin"],
	["The Old Paths", Vector2i(122, 44), Vector2(12, 10), "ruin"],
	["The Sutures", Vector2i(75, 22), Vector2(20, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["LensRoom", "The Lens Room", Rect2i(6, 6, 26, 16), "the_iris", 38, Vector2i(18, 13)],
	["GrudgePit", "The Grudge Pit", Rect2i(118, 6, 26, 16), "old_grudge", 38, Vector2i(130, 13)],
	["TheBlank", "The Blank", Rect2i(4, 108, 26, 16), "the_forgotten", 38, Vector2i(16, 114)],
	[
		"Heart",
		"The Middle of the Mind",
		Rect2i(58, 46, 34, 22),
		"the_last_thought",
		39,
		Vector2i(75, 56)
	],
]
const LIEUTENANTS: Array[String] = ["the_iris", "old_grudge", "the_forgotten"]
const FINAL: String = "the_last_thought"
const WAYS: Array[Array] = [
	[4, Vector2i(75, 118), Vector2i(75, 96)],
	[4, Vector2i(60, 96), Vector2i(26, 90)],
	[4, Vector2i(90, 96), Vector2i(124, 90)],
	[4, Vector2i(26, 82), Vector2i(28, 44)],
	[4, Vector2i(124, 82), Vector2i(122, 44)],
	[4, Vector2i(28, 36), Vector2i(19, 16)],
	[4, Vector2i(122, 36), Vector2i(130, 16)],
	[4, Vector2i(38, 38), Vector2i(57, 24)],
	[4, Vector2i(112, 38), Vector2i(93, 24)],
	[4, Vector2i(20, 98), Vector2i(16, 112)],
	[4, Vector2i(75, 26), Vector2i(75, 52)],
	[3, Vector2i(40, 96), Vector2i(64, 112)],
	[3, Vector2i(110, 96), Vector2i(86, 114)],
]
const ROADS: Array[Array] = [
	[Vector2i(75, 120), Vector2i(75, 96), Vector2i(57, 95), Vector2i(26, 90), Vector2i(16, 105)],
	[Vector2i(75, 96), Vector2i(124, 90), Vector2i(122, 44), Vector2i(130, 22)],
	[Vector2i(26, 90), Vector2i(28, 44), Vector2i(19, 22)],
	[Vector2i(28, 44), Vector2i(57, 24), Vector2i(93, 24), Vector2i(122, 44)],
	[Vector2i(75, 24), Vector2i(75, 45)],
]
const POOLS: Array[Array] = [
	# Where the Eye's water has seeped in (none in the lairs: a hero backing away from a boss
	# should not back into one)
	[Vector2i(16, 94), Vector2(3.0, 1.7)],
	[Vector2i(35, 96), Vector2(2.6, 1.5)],
	[Vector2i(133, 96), Vector2(3.0, 1.7)],
	[Vector2i(114, 84), Vector2(2.4, 1.4)],
	[Vector2i(20, 50), Vector2(2.8, 1.6)],
	[Vector2i(130, 50), Vector2(2.8, 1.6)],
	[Vector2i(62, 18), Vector2(2.6, 1.4)],
]

const GUARD: String = "suture_guard"
const SLINGER: String = "tear_slinger"
const MONK: String = "memory_monk"
const NOTION: String = "stray_notion"
const NEST: String = "half_thought"
const ENEMIES: Dictionary[String, String] = {
	GUARD: "res://src/entities/enemies/suture_guard.tscn",
	SLINGER: "res://src/entities/enemies/tear_slinger.tscn",
	MONK: "res://src/entities/enemies/memory_monk.tscn",
	NOTION: "res://src/entities/enemies/stray_notion.tscn",
	NEST: "res://src/entities/enemies/nest/half_thought.tscn",
	"the_iris": "res://src/entities/enemies/boss/the_iris.tscn",
	"old_grudge": "res://src/entities/enemies/boss/old_grudge.tscn",
	"the_forgotten": "res://src/entities/enemies/boss/the_forgotten.tscn",
	"the_last_thought": "res://src/entities/enemies/boss/the_last_thought.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(16, 90), &"rich_skyiron_vein"],
	[Vector2i(135, 88), &"rich_skyiron_vein"],
	[Vector2i(18, 40), &"rich_skyiron_vein"],
	[Vector2i(113, 40), &"rich_skyiron_vein"],
	[Vector2i(86, 18), &"rich_skyiron_vein"],
]
const CAMPS: Array[Array] = [
	# The Optic Way
	[Vector2i(20, 86), 38, [NEST, NOTION, NOTION], ""],
	[Vector2i(32, 88), 38, [GUARD, SLINGER], ""],
	[Vector2i(27, 97), 38, [MONK, MONK], ""],
	# The Echo Chamber
	[Vector2i(118, 87), 38, [MONK, GUARD], ""],
	[Vector2i(130, 86), 38, [SLINGER, SLINGER], ""],
	[Vector2i(124, 97), 38, [NEST, NOTION, NOTION], ""],
	# The Folds
	[Vector2i(23, 41), 38, [GUARD, MONK], ""],
	[Vector2i(34, 48), 38, [MONK, SLINGER], ""],
	# The Old Paths: where the giant's thoughts always went
	[Vector2i(116, 42), 38, [NEST, NOTION, MONK], ""],
	[Vector2i(128, 46), 38, [GUARD, SLINGER], ""],
	# The Sutures
	[Vector2i(62, 23), 38, [MONK, SLINGER], ""],
	[Vector2i(88, 21), 38, [GUARD, MONK], ""],
	# Patrols
	[Vector2i(27, 64), 38, [GUARD, NOTION], [Vector2i(27, 70), Vector2i(28, 58)]],
	[Vector2i(123, 64), 38, [SLINGER, NOTION], [Vector2i(123, 70), Vector2i(123, 58)]],
	[Vector2i(47, 31), 38, [MONK, NOTION, NOTION], [Vector2i(43, 34), Vector2i(52, 28)]],
	[Vector2i(103, 31), 38, [MONK, NOTION], [Vector2i(107, 34), Vector2i(98, 28)]],
	[Vector2i(44, 94), 38, [GUARD, SLINGER], [Vector2i(40, 93), Vector2i(50, 95)]],
	[Vector2i(104, 94), 38, [NOTION, NOTION], [Vector2i(100, 95), Vector2i(110, 93)]],
]
const WAYSTONES: Array[Array] = [
	["eye_back", "Back of the Eye Waystone", Vector2i(82, 114), true],
	["eye_listening", "Listening Room Waystone", Vector2i(86, 100), false],
	["eye_folds", "Folds Waystone", Vector2i(34, 40), false],
	["eye_sutures", "Sutures Waystone", Vector2i(82, 19), false],
]
const LANDMARKS: Array[Array] = [["listening_room", "The Listening Room", Vector2i(75, 96)]]
const REST: Vector2i = Vector2i(83, 98)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(75, 121), "FromHub": Vector2i(75, 121)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(68, 115),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromEye",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(86, 51),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromEye",
		"Return",
		"Waystone: back outside",
		"Heart",
		"The waystone is very quiet. It seems to be trying to remember something."
	],
]
const SEAL_TITLE: String = "The Last Fold"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 38)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(69, 27), Vector2i(81, 27), Vector2i(75, 18)]

const NPCS: Array[Array] = [
	[
		"Listener",
		"Listener Tamsin Gale",
		Vector2i(70, 92),
		"tamsin_gale",
		[
			"The Listening Room. Hush, now. Put your ear to the bone and you can hear it think.",
			"We came in from Browhold to listen. Twenty years. It has never finished a thought.",
		]
	],
	["Trader", "Corvin Ash", Vector2i(82, 92), "corvin_ash", []],
	[
		"Child",
		"Nib",
		Vector2i(67, 96),
		"nib_gale",
		[
			"I can hear it thinking about the sea. It misses the sea. I've never seen the sea.",
			"The Iris shuts before it flashes. When it goes dark, look away quick!",
			"The Old Grudge mutters before it shouts. Make it stop muttering and it forgets why.",
		]
	],
]
const STASH: Vector2i = Vector2i(65, 99)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(81, 121)

const PLACED: Array[Array] = [
	# The Listening Room: the listeners' tents, ear trumpets to the bone
	["listener_tent", Vector2i(60, 95)],
	["listener_tent", Vector2i(89, 95)],
	["listener_tent", Vector2i(70, 100)],
	["skull_shards", Vector2i(76, 92)],
	["thought_lamp", Vector2i(66, 92)],
	["thought_lamp", Vector2i(85, 92)],
	["thought_lamp", Vector2i(75, 101)],
	["thought_lamp", Vector2i(80, 101)],
	# The Back of the Eye
	["lens_shard", Vector2i(68, 121)],
	["lens_shard", Vector2i(84, 120)],
	["thought_lamp", Vector2i(71, 116)],
	["thought_lamp", Vector2i(79, 116)],
	# The Optic Way
	["lens_shard", Vector2i(17, 88)],
	["lens_shard", Vector2i(35, 85)],
	["skull_shards", Vector2i(30, 94)],
	["thought_lamp", Vector2i(24, 85)],
	["thought_lamp", Vector2i(20, 97)],
	# The Echo Chamber
	["suture_pillar", Vector2i(115, 92)],
	["suture_pillar", Vector2i(117, 97)],
	["memory_jars", Vector2i(127, 83)],
	["thought_lamp", Vector2i(121, 94)],
	["thought_lamp", Vector2i(130, 92)],
	# The Folds
	["nerve_tree", Vector2i(19, 44)],
	["nerve_tree", Vector2i(36, 40)],
	["suture_pillar", Vector2i(29, 52)],
	["thought_lamp", Vector2i(26, 37)],
	["thought_lamp", Vector2i(31, 47)],
	# The Old Paths
	["nerve_tree", Vector2i(114, 48)],
	["nerve_tree", Vector2i(128, 42)],
	["memory_jars", Vector2i(123, 38)],
	["thought_lamp", Vector2i(119, 51)],
	["thought_lamp", Vector2i(126, 41)],
	# The Sutures
	["suture_pillar", Vector2i(58, 21)],
	["suture_pillar", Vector2i(92, 24)],
	["nerve_tree", Vector2i(68, 21)],
	["thought_lamp", Vector2i(72, 24)],
	["thought_lamp", Vector2i(78, 24)],
	# The lairs
	["skull_shards", Vector2i(10, 10)],
	["skull_shards", Vector2i(28, 10)],
	["thought_lamp", Vector2i(10, 19)],
	["thought_lamp", Vector2i(28, 19)],
	["memory_jars", Vector2i(122, 10)],
	["memory_jars", Vector2i(140, 10)],
	["thought_lamp", Vector2i(122, 19)],
	["thought_lamp", Vector2i(140, 19)],
	["lens_shard", Vector2i(8, 112)],
	["lens_shard", Vector2i(26, 112)],
	["thought_lamp", Vector2i(8, 120)],
	["thought_lamp", Vector2i(26, 120)],
	["nerve_tree", Vector2i(61, 50)],
	["nerve_tree", Vector2i(88, 50)],
	["bright_knot", Vector2i(75, 49)],
	["thought_lamp", Vector2i(64, 58)],
	["thought_lamp", Vector2i(86, 58)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(15, 6), Vector2i(130, 6), Vector2i(16, 108), Vector2i(68, 46), Vector2i(82, 46)
]
const SCATTER: Dictionary[String, Array] = {
	"The Optic Way": [["bone_dust", 10], ["glints", 5]],
	"The Echo Chamber": [["bone_dust", 6], ["glints", 3]],
	"The Folds": [["bone_dust", 8], ["glints", 4]],
	"The Old Paths": [["glints", 8], ["bone_dust", 4]],
	"The Sutures": [["bone_dust", 10]],
	"The Back of the Eye": [["bone_dust", 4], ["glints", 2]],
	"The Listening Room": [["bone_dust", 5]],
}
