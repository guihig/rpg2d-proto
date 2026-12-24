extends RefCounted
## Where everything is in the Warden's Heart, the raid, for
## tools/content/open_dungeon_builder.gd (all in map cells; format:
## hollow_layout.gd). Under Ashen Ridge: the Last Fire, the war camp of an
## expedition that lost, in the middle; the slag flows of the Cinder Maw to the
## west, the ossuary of the Marrow Choir to the south-east, the banner hall of the
## Ashen Vow to the north-east; and the Hollow Warden behind its gate in the north.
##
## The way through: the Threshold -> the Last Fire, then around in any order.
## Two dead bosses open the gate. The raid's run lasts one in-game day.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "heart"
const TITLE: String = "The Warden's Heart"
const FLAG: String = "reached_heart"
const EXIT: String = "FromHeart"
const LEVELS: Vector2i = Vector2i(8, 9)
const SIZE: Vector2i = Vector2i(112, 100)
const SHOP: String = "res://data/shops/heart_quartermaster.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/overworld.tscn"
## Much deeper dark than the other caves, so the lava and the fires pool in it.
const DARKNESS: Color = Color(0.3, 0.24, 0.36)
const TOWN: String = "The Last Fire"
const LIQUID: String = "lava"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "war_tent"
const BANNER: String = "heart_banner"

const REGIONS: Array[Array] = [
	["The Threshold", Vector2i(54, 90), Vector2(10, 5), "ash"],
	["The Last Fire", Vector2i(54, 66), Vector2(14, 8), "town"],
	["The Slag Flows", Vector2i(20, 70), Vector2(14, 11), "ash"],
	["The Cooling Dark", Vector2i(21, 42), Vector2(14, 8), "ash"],
	["The Broken Muster", Vector2i(89, 38), Vector2(14, 8), "ruin"],
	["The Ossuary", Vector2i(90, 62), Vector2(14, 8), "bone"],
	["The Aorta", Vector2i(54, 40), Vector2(12, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["MawsCradle", "The Maw's Cradle", Rect2i(8, 9, 24, 16), "cinder_maw", 8, Vector2i(20, 15)],
	["OathCourt", "The Oath Court", Rect2i(78, 7, 23, 15), "ashen_vow", 8, Vector2i(89, 12)],
	["ChoirLoft", "The Choir Loft", Rect2i(79, 79, 23, 15), "marrow_choir", 8, Vector2i(90, 88)],
	["HeartChamber", "The Heart", Rect2i(40, 6, 29, 19), "hollow_warden", 9, Vector2i(54, 13)],
]
const LIEUTENANTS: Array[String] = ["cinder_maw", "ashen_vow", "marrow_choir"]
const FINAL: String = "hollow_warden"
const WAYS: Array[Array] = [
	[4, Vector2i(54, 90), Vector2i(53, 78), Vector2i(54, 66)],
	[4, Vector2i(54, 66), Vector2i(55, 53), Vector2i(54, 40)],
	[4, Vector2i(54, 40), Vector2i(54, 16)],
	[4, Vector2i(54, 90), Vector2i(36, 88), Vector2i(22, 76)],
	[4, Vector2i(54, 66), Vector2i(38, 70), Vector2i(20, 70)],
	[4, Vector2i(20, 70), Vector2i(17, 55), Vector2i(21, 42)],
	[4, Vector2i(20, 40), Vector2i(20, 18)],
	[4, Vector2i(21, 42), Vector2i(38, 43), Vector2i(54, 40)],
	[4, Vector2i(54, 40), Vector2i(71, 41), Vector2i(89, 38)],
	[4, Vector2i(89, 38), Vector2i(89, 16)],
	[4, Vector2i(89, 38), Vector2i(93, 50), Vector2i(90, 62)],
	[4, Vector2i(54, 66), Vector2i(72, 66), Vector2i(90, 62)],
	[4, Vector2i(90, 62), Vector2i(90, 86)],
]
const ROADS: Array[Array] = [
	[Vector2i(54, 90), Vector2i(53, 78), Vector2i(54, 66), Vector2i(55, 53), Vector2i(54, 28)],
	[Vector2i(54, 40), Vector2i(71, 41), Vector2i(89, 38), Vector2i(89, 24)],
]
const POOLS: Array[Array] = [
	[Vector2i(13, 65), Vector2(3.6, 2.4)],
	[Vector2i(27, 64), Vector2(3.4, 2.0)],
	[Vector2i(13, 77), Vector2(3.4, 1.8)],
	[Vector2i(29, 75), Vector2(2.6, 1.8)],
	[Vector2i(12, 39), Vector2(3.0, 1.8)],
	[Vector2i(29, 38), Vector2(3.0, 1.6)],
	[Vector2i(11, 21), Vector2(2.2, 1.6)],
	[Vector2i(29, 12), Vector2(2.0, 1.4)],
	[Vector2i(48, 92), Vector2(1.8, 1.1)],
	[Vector2i(98, 34), Vector2(2.6, 1.4)],
	[Vector2i(46, 37), Vector2(2.2, 1.2)],
]

const ENEMIES: Dictionary[String, String] = {
	"imp": "res://src/entities/enemies/cinder_imp.tscn",
	"sentinel": "res://src/entities/enemies/stone_sentinel.tscn",
	"ashbound": "res://src/entities/enemies/ashbound.tscn",
	"piper": "res://src/entities/enemies/marrow_piper.tscn",
	"ember_clutch": "res://src/entities/enemies/nest/ember_clutch.tscn",
	"cinder_maw": "res://src/entities/enemies/boss/cinder_maw.tscn",
	"ashen_vow": "res://src/entities/enemies/boss/ashen_vow.tscn",
	"marrow_choir": "res://src/entities/enemies/boss/marrow_choir.tscn",
	"hollow_warden": "res://src/entities/enemies/boss/hollow_warden.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(97, 55), &"rich_obsidian_vein"],
	[Vector2i(25, 36), &"rich_obsidian_vein"],
	[Vector2i(81, 32), &"rich_obsidian_vein"],
	[Vector2i(26, 61), &"rich_obsidian_vein"],
	[Vector2i(50, 35), &"rich_obsidian_vein"],
]
const CAMPS: Array[Array] = [
	# The Slag Flows: break the clutches or the imps keep coming
	[Vector2i(20, 64), 8, ["ember_clutch", "imp"], ""],
	[Vector2i(20, 77), 8, ["ember_clutch", "imp", "imp"], ""],
	[Vector2i(30, 69), 8, ["imp", "imp", "imp"], ""],
	# The Cooling Dark
	[Vector2i(14, 45), 8, ["sentinel", "imp"], ""],
	[Vector2i(28, 44), 8, ["ember_clutch", "imp"], ""],
	# The Broken Muster
	[Vector2i(82, 39), 8, ["ashbound", "ashbound", "piper"], "tents"],
	[Vector2i(96, 41), 9, ["sentinel", "ashbound"], ""],
	# The Ossuary
	[Vector2i(84, 61), 8, ["piper", "piper"], ""],
	[Vector2i(97, 63), 8, ["piper", "ashbound", "ashbound"], ""],
	# The Aorta
	[Vector2i(47, 42), 9, ["ashbound", "piper"], ""],
	# Patrols
	[Vector2i(38, 88), 8, ["imp", "imp"], [Vector2i(40, 88), Vector2i(28, 82)]],
	[Vector2i(71, 66), 8, ["ashbound", "ashbound"], [Vector2i(70, 66), Vector2i(80, 64)]],
	[Vector2i(71, 41), 8, ["ashbound", "piper"], [Vector2i(66, 41), Vector2i(77, 40)]],
]
const WAYSTONES: Array[Array] = [
	["heart_threshold", "Threshold Waystone", Vector2i(50, 88), true],
	["heart_last_fire", "Last Fire Waystone", Vector2i(57, 70), false],
	["heart_aorta", "Aorta Waystone", Vector2i(60, 41), false],
]
const LANDMARKS: Array[Array] = [["last_fire", "The Last Fire", Vector2i(54, 66)]]
const REST: Vector2i = Vector2i(50, 68)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(54, 92), "FromRidge": Vector2i(54, 92)
}
const GATES: Array[Array] = [
	[
		"StairsUp",
		Vector2i(58, 88),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHeart",
		"Return",
		"Waystone: back up to the ridge",
		"",
		""
	],
	[
		"WaystoneHeart",
		Vector2i(54, 8),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHeart",
		"Return",
		"Waystone: back outside",
		"HeartChamber",
		"The waystone is dark while the Warden lives."
	],
]
const SEAL_TITLE: String = "The Warden's gate"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(53, 29)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(50, 36), Vector2i(52, 36), Vector2i(58, 36)]

const NPCS: Array[Array] = [
	[
		"Captain",
		"Captain Isaura",
		Vector2i(52, 63),
		"captain",
		[
			"We hold here. Holding is what's left.",
			"It beats at dawn. You'll feel it in your teeth, and then they all get up again.",
		]
	],
	["Trader", "Quartermaster Odo", Vector2i(61, 65), "quartermaster", []],
	[
		"Chaplain",
		"Sister Wren-Amice",
		Vector2i(46, 65),
		"chaplain",
		[
			"The Maw goes under. Watch the ground it leaves: that stays hot.",
			"The knight always shows you the blow first. That was part of the oath.",
			"The Choir sings in rings. Every ring has a gap, dear. Be in it.",
		]
	],
]
const STASH: Vector2i = Vector2i(63, 68)
const DAILY: bool = true
const RUN_STONE: Vector2i = Vector2i(61, 91)

const PLACED: Array[Array] = [
	# The Last Fire
	["war_tent", Vector2i(44, 62)],
	["war_tent", Vector2i(48, 61)],
	["war_tent", Vector2i(64, 64)],
	["war_tent", Vector2i(45, 71)],
	["weapon_rack", Vector2i(57, 61)],
	["mine_crates", Vector2i(62, 71)],
	["vow_standard", Vector2i(51, 60)],
	["ember_brazier", Vector2i(58, 66)],
	["ember_brazier", Vector2i(49, 65)],
	["ember_brazier", Vector2i(51, 73)],
	["ember_brazier", Vector2i(56, 59)],
	["ember_brazier", Vector2i(42, 66)],
	["ember_brazier", Vector2i(66, 68)],
	# The Threshold
	["mourner_statue", Vector2i(61, 90)],
	["obsidian_spike", Vector2i(47, 89)],
	["ember_brazier", Vector2i(51, 86)],
	["ember_brazier", Vector2i(56, 86)],
	# The Aorta
	["heart_crystal", Vector2i(46, 40)],
	["heart_crystal", Vector2i(63, 38)],
	["ember_brazier", Vector2i(50, 45)],
	["ember_brazier", Vector2i(58, 44)],
	# The Broken Muster
	["weapon_rack", Vector2i(93, 35)],
	["vow_standard", Vector2i(85, 34)],
	["vow_standard", Vector2i(92, 42)],
	["vow_standard", Vector2i(79, 36)],
	# The Ossuary
	["great_ribs", Vector2i(85, 66)],
	["great_ribs", Vector2i(97, 59)],
	["bone_heap", Vector2i(84, 58)],
	# The lairs
	["obsidian_spike", Vector2i(10, 12)],
	["obsidian_spike", Vector2i(14, 11)],
	["obsidian_spike", Vector2i(30, 22)],
	["obsidian_spike", Vector2i(26, 11)],
	["vow_standard", Vector2i(80, 10)],
	["vow_standard", Vector2i(98, 10)],
	["weapon_rack", Vector2i(82, 20)],
	["ember_brazier", Vector2i(85, 9)],
	["ember_brazier", Vector2i(93, 9)],
	["bone_heap", Vector2i(82, 92)],
	["bone_heap", Vector2i(98, 92)],
	["great_ribs", Vector2i(83, 82)],
	["candles", Vector2i(86, 91)],
	["candles", Vector2i(94, 91)],
	["candles", Vector2i(98, 84)],
	["heart_crystal", Vector2i(43, 10)],
	["heart_crystal", Vector2i(65, 10)],
	["heart_crystal", Vector2i(43, 22)],
	["heart_crystal", Vector2i(65, 22)],
	["obsidian_spike", Vector2i(47, 9)],
	["obsidian_spike", Vector2i(61, 9)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(87, 7),
	Vector2i(91, 7),
	Vector2i(49, 6),
	Vector2i(52, 6),
	Vector2i(56, 6),
	Vector2i(59, 6)
]
const SCATTER: Dictionary[String, Array] = {
	"The Slag Flows": [["obsidian_spike", 9], ["rubble", 5], ["bone_heap", 2]],
	"The Cooling Dark": [["obsidian_spike", 7], ["heart_crystal", 2], ["rubble", 4]],
	"The Broken Muster":
	[["vow_standard", 3], ["weapon_rack", 1], ["gravestone", 4], ["rubble", 5], ["bone_heap", 1]],
	"The Ossuary": [["bone_heap", 5], ["great_ribs", 1], ["candles", 5], ["gravestone", 4]],
	"The Aorta": [["rubble", 4], ["obsidian_spike", 2]],
	"The Threshold": [["rubble", 3], ["obsidian_spike", 2]],
}
