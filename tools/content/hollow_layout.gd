extends RefCounted
## Where everything is in the Hollow, for tools/content/open_dungeon_builder.gd
## (all in map cells). A drowned town under the hills: Lanternrest, the last
## lit street, in the middle; the areas of three bosses around it, each with two
## ways in; and the Pale Regent's hall behind a gate in the north.
##
## The way through: Landing -> Lanternrest, then west (Silkmire, the Glimmer
## Garden) or east (the Old Quarter, the Drowned Bells) in any order; the Fungal
## Deep and the Flooded Road go around the town. Two dead bosses open the gate.

const ID: String = "hollow"
const TITLE: String = "The Hollow"
const FLAG: String = "reached_hollow"
const EXIT: String = "FromHollow"
const LEVELS: Vector2i = Vector2i(4, 6)
const SIZE: Vector2i = Vector2i(128, 104)
const SHOP: String = "res://data/shops/hollow_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/overworld.tscn"
const DARKNESS: Color = Color(0.4, 0.38, 0.55)

const WARM: Color = Color(1.0, 0.75, 0.45)
const TEAL: Color = Color(0.4, 1.0, 0.88)
const VIOLET: Color = Color(0.75, 0.55, 1.0)
const BLUE: Color = Color(0.45, 0.7, 1.0)

## Open ground: [name, center, radii, floor]. Floors: "town" cobbles, "moss",
## "mud", "ruin" worn cobbles.
const REGIONS: Array[Array] = [
	["The Landing", Vector2i(64, 92), Vector2(11, 6), "mud"],
	["Lanternrest", Vector2i(64, 62), Vector2(18, 11), "town"],
	["The Fungal Deep", Vector2i(31, 88), Vector2(16, 8), "moss"],
	["Silkmire", Vector2i(21, 63), Vector2(14, 10), "mud"],
	["The Glimmer Garden", Vector2i(38, 25), Vector2(13, 9), "moss"],
	["The Regent's Stair", Vector2i(64, 34), Vector2(14, 6), "ruin"],
	["The Drowned Bells", Vector2i(91, 30), Vector2(14, 10), "ruin"],
	["The Old Quarter", Vector2i(106, 60), Vector2(15, 11), "town"],
	["The Flooded Road", Vector2i(97, 88), Vector2(17, 8), "mud"],
]
## Boss arenas: [node name, area name, floor, boss, level, where the boss stands].
const LAIRS: Array[Array] = [
	["BroodHall", "The Brood Hall", Rect2i(8, 33, 20, 13), "threadmother", 5, Vector2i(18, 38)],
	[
		"DarkGlade",
		"The Lightless Glade",
		Rect2i(4, 6, 19, 14),
		"lantern_eater",
		5,
		Vector2i(11, 12)
	],
	[
		"Belfry",
		"The Sunken Belfry",
		Rect2i(103, 8, 20, 14),
		"drowned_bellringer",
		5,
		Vector2i(113, 13)
	],
	["RegentsHall", "The Regent's Hall", Rect2i(52, 5, 25, 17), "pale_regent", 6, Vector2i(64, 11)],
]
const LIEUTENANTS: Array[String] = ["threadmother", "lantern_eater", "drowned_bellringer"]
const FINAL: String = "pale_regent"
## Ways between areas: [width, corners...]. The last leg into a lair is straight.
const WAYS: Array[Array] = [
	[4, Vector2i(64, 92), Vector2i(62, 80), Vector2i(64, 62)],
	[4, Vector2i(64, 62), Vector2i(65, 48), Vector2i(64, 34)],
	[4, Vector2i(64, 34), Vector2i(64, 14)],
	[4, Vector2i(64, 92), Vector2i(48, 93), Vector2i(31, 88)],
	[4, Vector2i(31, 88), Vector2i(24, 78), Vector2i(21, 63)],
	[4, Vector2i(64, 62), Vector2i(44, 66), Vector2i(21, 63)],
	[4, Vector2i(18, 60), Vector2i(18, 40)],
	[3, Vector2i(28, 62), Vector2i(39, 50), Vector2i(39, 26)],
	[4, Vector2i(38, 25), Vector2i(29, 13), Vector2i(16, 13)],
	[4, Vector2i(38, 25), Vector2i(50, 32), Vector2i(64, 34)],
	[4, Vector2i(64, 34), Vector2i(77, 35), Vector2i(91, 30)],
	[4, Vector2i(97, 28), Vector2i(113, 29), Vector2i(113, 15)],
	[4, Vector2i(91, 30), Vector2i(98, 45), Vector2i(106, 60)],
	[4, Vector2i(64, 62), Vector2i(86, 58), Vector2i(106, 60)],
	[4, Vector2i(106, 60), Vector2i(108, 76), Vector2i(97, 88)],
	[4, Vector2i(97, 88), Vector2i(80, 93), Vector2i(64, 92)],
]
## The paved road, two cells wide.
const ROADS: Array[Array] = [
	[Vector2i(64, 92), Vector2i(62, 80), Vector2i(64, 62), Vector2i(65, 48), Vector2i(64, 24)],
	[Vector2i(46, 65), Vector2i(64, 62), Vector2i(86, 58), Vector2i(106, 60)],
]
## Water: [center, radii]. Never across a way.
const POOLS: Array[Array] = [
	[Vector2i(83, 26), Vector2(3.6, 2.4)],
	[Vector2i(98, 36), Vector2(3.4, 2.0)],
	[Vector2i(91, 23), Vector2(3.0, 1.6)],
	[Vector2i(90, 84), Vector2(3.6, 1.8)],
	[Vector2i(104, 92), Vector2(3.6, 1.8)],
	[Vector2i(107, 11), Vector2(2.0, 1.2)],
	[Vector2i(31, 21), Vector2(2.6, 1.6)],
]

const CUTTER: String = "lampless_cutter"
const CHANTER: String = "lampless_chanter"
const ENEMIES: Dictionary[String, String] = {
	"spider": "res://src/entities/enemies/cave_spider.tscn",
	"bat": "res://src/entities/enemies/cave_bat.tscn",
	"wisp": "res://src/entities/enemies/wisp.tscn",
	"shade": "res://src/entities/enemies/hollow_shade.tscn",
	CUTTER: "res://src/entities/enemies/lampless_cutter.tscn",
	CHANTER: "res://src/entities/enemies/lampless_chanter.tscn",
	"silk_clutch": "res://src/entities/enemies/nest/silk_clutch.tscn",
	"threadmother": "res://src/entities/enemies/boss/threadmother.tscn",
	"lantern_eater": "res://src/entities/enemies/boss/lantern_eater.tscn",
	"drowned_bellringer": "res://src/entities/enemies/boss/drowned_bellringer.tscn",
	"pale_regent": "res://src/entities/enemies/boss/pale_regent.tscn",
}
## [cell, level, members, kind]. "tents": a campfire with tents behind it.
## A route (a list of cells) makes a patrol.
const CAMPS: Array[Array] = [
	# The Fungal Deep
	[Vector2i(27, 88), 4, [CUTTER, CUTTER, CHANTER], "tents"],
	[Vector2i(40, 86), 4, ["bat", "bat", "bat"], ""],
	# Silkmire: break the clutches or the spiders keep coming
	[Vector2i(13, 61), 4, ["silk_clutch", "spider", "spider"], ""],
	[Vector2i(28, 67), 4, ["silk_clutch", "spider", "spider"], ""],
	[Vector2i(18, 69), 5, ["silk_clutch", "silk_clutch"], ""],
	# The Glimmer Garden
	[Vector2i(33, 27), 4, ["wisp", "wisp"], ""],
	[Vector2i(44, 23), 5, ["wisp", "bat", "bat"], ""],
	# The Regent's Stair
	[Vector2i(57, 34), 5, [CUTTER, CUTTER, CHANTER], "tents"],
	# The Drowned Bells
	[Vector2i(86, 32), 5, ["shade", "wisp"], ""],
	[Vector2i(96, 27), 5, ["shade", CHANTER], ""],
	# The Old Quarter
	[Vector2i(100, 64), 5, ["shade", CUTTER, CUTTER], ""],
	[Vector2i(112, 56), 5, [CUTTER, CHANTER, CHANTER], "tents"],
	# The Flooded Road
	[Vector2i(97, 87), 4, [CUTTER, CUTTER, CHANTER], "tents"],
	# Patrols
	[
		Vector2i(80, 92),
		4,
		[CUTTER, CUTTER],
		[Vector2i(80, 92), Vector2i(92, 90), Vector2i(105, 86)]
	],
	[
		Vector2i(99, 48),
		5,
		[CUTTER, CHANTER],
		[Vector2i(98, 46), Vector2i(105, 58), Vector2i(107, 70)]
	],
	[Vector2i(39, 50), 4, ["shade"], [Vector2i(39, 50), Vector2i(39, 32)]],
]
const WAYSTONES: Array[Array] = [
	["hollow_landing", "Landing Waystone", Vector2i(60, 90), true],
	["hollow_lanternrest", "Lanternrest Waystone", Vector2i(67, 66), false],
	["hollow_stair", "Regent's Stair Waystone", Vector2i(70, 35), false],
]
## Places for "Discovered" notes and EXPLORE quests: [id, title, cell].
const LANDMARKS: Array[Array] = [["lanternrest", "Lanternrest", Vector2i(64, 62)]]
const REST: Vector2i = Vector2i(60, 65)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(64, 94), "FromAbove": Vector2i(57, 93), "FromHub": Vector2i(64, 94)
}
## [node name, cell, art (tiles), target, spawn, prompt, title, unlock room, locked message]
const GATES: Array[Array] = [
	[
		"StairsUp",
		Vector2i(56, 91),
		Rect2i(9, 3, 1, 1),
		"res://src/world/dungeons/burrows.tscn",
		"Default",
		"Climb",
		"Up to the Burrows",
		"",
		""
	],
	[
		"WaystoneLanding",
		Vector2i(68, 90),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHollow",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"HeartDoor",
		Vector2i(72, 5),
		Rect2i(0, 15, 8, 1),
		"",
		"Default",
		"Open",
		"Sealed door",
		"",
		(
			"Sealed by old stone. The Warden's Heart is reached through"
			+ " the Obsidian Gate on Ashen Ridge, north of Mirefen."
		)
	],
	[
		"WaystoneSanctum",
		Vector2i(56, 9),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromHollow",
		"Return",
		"Waystone: back outside",
		"RegentsHall",
		"The waystone is dark while the Regent lives."
	],
]
## The bars before the Regent's hall: [top-left cell, size, a post per lieutenant].
const SEAL_CELL: Vector2i = Vector2i(63, 25)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(60, 30), Vector2i(62, 30), Vector2i(68, 30)]

## [node name, display name, cell, hero sheet row name, lines]
const NPCS: Array[Array] = [
	[
		"Lampkeeper",
		"Lampkeeper Wyn",
		Vector2i(62, 59),
		"lampkeeper",
		[
			"Four lamps for four streets, once. Ours is the last one lit.",
			"The Regent is sleeping badly. Let us keep it that way.",
		]
	],
	["Trader", "Peddler Moss", Vector2i(72, 61), "peddler", []],
	[
		"Digger",
		"Digger Hob",
		Vector2i(55, 62),
		"digger",
		[
			"West is webs. Break the white sacks, or the spiders never stop.",
			"East is bells. When a shadow falls on you, don't look up. Move.",
			"Any two of the three, and the gate up north gives in. All three is kinder on you.",
		]
	],
	[
		"Mourner",
		"Old Sefa",
		Vector2i(68, 57),
		"mourner",
		[
			"They put their own lamps out for him. Lampless, we call them. They used to be neighbours."
		]
	],
]
const STASH: Vector2i = Vector2i(74, 58)
const RUN_STONE: Vector2i = Vector2i(71, 93)

## Art of the bigger props, in atlas tiles, and how they stand:
## name -> [art, solid box px, frames, glow radius, glow color, glow height]
const PROPS: Dictionary[String, Array] = {
	"camp_tent": [Rect2i(6, 60, 2, 2), Vector2(26, 9)],
	"village_tent": [Rect2i(8, 60, 2, 2), Vector2(28, 9)],
	"market_stall": [Rect2i(10, 60, 2, 2), Vector2(28, 9)],
	"lamp_post": [Rect2i(12, 60, 1, 2), Vector2(6, 5), 1, 76, WARM, 24.0],
	"dead_lamp": [Rect2i(13, 60, 1, 2), Vector2(6, 5)],
	"cocoon": [Rect2i(14, 60, 1, 2), Vector2(10, 6)],
	"mourner_statue": [Rect2i(15, 60, 1, 2), Vector2(12, 7)],
	"glowcap_tall": [Rect2i(0, 62, 2, 2), Vector2(12, 7), 1, 56, TEAL, 22.0],
	"glowcap_small": [Rect2i(2, 62, 1, 1), Vector2.ZERO, 1, 30, TEAL, 8.0],
	"gravestone": [Rect2i(3, 62, 1, 1), Vector2(10, 5)],
	"candles": [Rect2i(4, 62, 1, 1), Vector2.ZERO, 1, 34, WARM, 8.0],
	"rubble": [Rect2i(5, 62, 1, 1), Vector2(12, 6)],
	"brazier": [Rect2i(12, 59, 1, 1), Vector2(10, 6), 2, 60, TEAL, 10.0],
	"throne": [Rect2i(14, 62, 2, 2), Vector2(24, 8)],
	"sunken_bell": [Rect2i(0, 64, 2, 2), Vector2(26, 8)],
	"village_well": [Rect2i(2, 64, 2, 2), Vector2(26, 9)],
	"village_house": [Rect2i(4, 64, 3, 3), Vector2(40, 14), 1, 44, WARM, 16.0],
	"ruined_house": [Rect2i(7, 64, 3, 3), Vector2(40, 14)],
	"floor_web": [Rect2i(10, 64, 2, 2), Vector2.ZERO],
	"regent_banner": [Rect2i(12, 64, 1, 2), Vector2.ZERO],
	"lamp_crystal": [Rect2i(13, 64, 1, 2), Vector2(9, 6), 1, 48, BLUE, 12.0],
}
const FLAT_PROPS: Array[String] = ["floor_web"]
## Hand-placed props: [name, cell of the foot (its middle)].
const PLACED: Array[Array] = [
	# Lanternrest
	["village_house", Vector2i(52, 58)],
	["village_house", Vector2i(58, 56)],
	["village_house", Vector2i(76, 57)],
	["village_tent", Vector2i(51, 68)],
	["village_tent", Vector2i(75, 68)],
	["market_stall", Vector2i(72, 63)],
	["village_well", Vector2i(57, 69)],
	["lamp_post", Vector2i(61, 61)],
	["lamp_post", Vector2i(69, 60)],
	["lamp_post", Vector2i(55, 66)],
	["lamp_post", Vector2i(71, 68)],
	["lamp_post", Vector2i(62, 53)],
	["lamp_post", Vector2i(80, 62)],
	["lamp_post", Vector2i(48, 62)],
	# The Landing
	["mourner_statue", Vector2i(71, 92)],
	["lamp_post", Vector2i(66, 87)],
	["dead_lamp", Vector2i(59, 88)],
	# The Old Quarter: a street like Lanternrest's, dead
	["ruined_house", Vector2i(97, 56)],
	["ruined_house", Vector2i(104, 54)],
	["ruined_house", Vector2i(116, 62)],
	["ruined_house", Vector2i(110, 68)],
	["ruined_house", Vector2i(98, 69)],
	["dead_lamp", Vector2i(101, 58)],
	["dead_lamp", Vector2i(109, 58)],
	["dead_lamp", Vector2i(113, 66)],
	["village_well", Vector2i(116, 56)],
	["brazier", Vector2i(106, 64)],
	# The Regent's Stair
	["brazier", Vector2i(55, 31)],
	["brazier", Vector2i(73, 31)],
	["mourner_statue", Vector2i(53, 34)],
	["mourner_statue", Vector2i(76, 33)],
	["dead_lamp", Vector2i(67, 40)],
	# The Drowned Bells
	["sunken_bell", Vector2i(88, 34)],
	["sunken_bell", Vector2i(98, 32)],
	["sunken_bell", Vector2i(84, 36)],
	["lamp_crystal", Vector2i(80, 31)],
	["lamp_crystal", Vector2i(96, 23)],
	["lamp_crystal", Vector2i(101, 27)],
	["lamp_crystal", Vector2i(90, 37)],
	# The Glimmer Garden
	["brazier", Vector2i(36, 21)],
	["brazier", Vector2i(45, 29)],
	# The lairs
	["cocoon", Vector2i(10, 36)],
	["cocoon", Vector2i(25, 36)],
	["cocoon", Vector2i(10, 43)],
	["cocoon", Vector2i(25, 44)],
	["floor_web", Vector2i(13, 41)],
	["floor_web", Vector2i(22, 37)],
	["glowcap_tall", Vector2i(6, 9)],
	["glowcap_tall", Vector2i(20, 9)],
	["glowcap_tall", Vector2i(6, 18)],
	["dead_lamp", Vector2i(12, 8)],
	["dead_lamp", Vector2i(17, 17)],
	["sunken_bell", Vector2i(118, 12)],
	["lamp_crystal", Vector2i(105, 18)],
	["lamp_crystal", Vector2i(121, 19)],
	["throne", Vector2i(64, 8)],
	["brazier", Vector2i(60, 8)],
	["brazier", Vector2i(68, 8)],
	["candles", Vector2i(55, 19)],
	["candles", Vector2i(73, 19)],
	["candles", Vector2i(54, 13)],
	["candles", Vector2i(74, 13)],
]
## Banners hang on the wall over these cells (the top row of a floor).
const BANNERS: Array[Vector2i] = [
	Vector2i(59, 5), Vector2i(62, 5), Vector2i(66, 5), Vector2i(69, 5)
]
## Props strewn over an area by a seeded roll: area -> [[name, how many], ...].
const SCATTER: Dictionary[String, Array] = {
	"The Fungal Deep": [["glowcap_tall", 9], ["glowcap_small", 12], ["rubble", 4]],
	"Silkmire": [["cocoon", 9], ["floor_web", 8], ["rubble", 3], ["glowcap_small", 4]],
	"The Glimmer Garden": [["glowcap_tall", 6], ["glowcap_small", 9], ["lamp_crystal", 3]],
	"The Drowned Bells": [["gravestone", 5], ["rubble", 5]],
	"The Old Quarter": [["gravestone", 6], ["rubble", 6], ["candles", 2]],
	"The Flooded Road":
	[["dead_lamp", 4], ["rubble", 6], ["glowcap_small", 5], ["lamp_crystal", 2]],
	"The Regent's Stair": [["rubble", 3], ["gravestone", 3]],
	"The Landing": [["rubble", 3], ["glowcap_small", 3]],
}
