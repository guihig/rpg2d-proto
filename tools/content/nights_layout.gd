extends RefCounted
## Where everything is in the Hundred Nights, for tools/content/open_dungeon_builder.gd (all in
## map cells; format: hollow_layout.gd). The sun has not set over Zenith for a hundred years, and
## a night that is not let out has to go somewhere: behind the Zenith Gate they are folded, tied
## with string and stacked. The stargazers who came in to see the dark live in the Eyepiece.
##
## The way through is a ring, like an orbit, and the Evening Hall is at the far side of it: in at
## the south behind the gate, up into the Eyepiece, then west (the Folded Nights and the Small
## Hours, with the Moon's Berth between them) or east (the Star Store and the Water Garden, with
## the Long Platform between). The Heron wades north of the Evening Hall. Any two of the Moon,
## the Heron and the Comet open the Evening Door, and the way turns back south into the middle
## of the ring, where the Hundredth Night is.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "nights"
const TITLE: String = "The Hundred Nights"
const FLAG: String = "reached_nights"
const EXIT: String = "FromNights"
const LEVELS: Vector2i = Vector2i(46, 47)
const SIZE: Vector2i = Vector2i(150, 130)
const SHOP: String = "res://data/shops/nights_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/skyfold.tscn"
const DARKNESS: Color = Color(0.42, 0.44, 0.64)
const THEME: String = "nights"
const TOWN: String = "The Eyepiece"
const LIQUID: String = "night"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "stargazer_tent"
const BANNER: String = "nights_banner"

const REGIONS: Array[Array] = [
	["Behind the Gate", Vector2i(75, 118), Vector2(11, 6), "ruin"],
	["The Eyepiece", Vector2i(75, 96), Vector2(18, 8), "town"],
	["The Folded Nights", Vector2i(40, 90), Vector2(13, 9), "ruin"],
	["The Star Store", Vector2i(110, 90), Vector2(13, 9), "ruin"],
	["The Small Hours", Vector2i(38, 42), Vector2(13, 9), "ruin"],
	["The Water Garden", Vector2i(112, 42), Vector2(13, 9), "ruin"],
	["The Evening Hall", Vector2i(75, 34), Vector2(17, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["MoonBerth", "The Moon's Berth", Rect2i(4, 57, 26, 17), "unrisen_moon", 46, Vector2i(16, 65)],
	[
		"LongPlatform",
		"The Long Platform",
		Rect2i(120, 57, 26, 17),
		"late_comet",
		46,
		Vector2i(133, 65)
	],
	["HeronReeds", "The Star Reeds", Rect2i(60, 5, 30, 16), "star_heron", 46, Vector2i(75, 11)],
	["Heart", "The Last Evening", Rect2i(58, 54, 34, 23), "hundredth_night", 47, Vector2i(75, 66)],
]
const LIEUTENANTS: Array[String] = ["unrisen_moon", "star_heron", "late_comet"]
const FINAL: String = "hundredth_night"
const WAYS: Array[Array] = [
	[4, Vector2i(75, 118), Vector2i(75, 96)],
	[4, Vector2i(60, 96), Vector2i(40, 90)],
	[4, Vector2i(90, 96), Vector2i(110, 90)],
	[4, Vector2i(40, 84), Vector2i(40, 46)],
	[4, Vector2i(110, 84), Vector2i(110, 46)],
	[4, Vector2i(40, 66), Vector2i(28, 66)],
	[4, Vector2i(110, 66), Vector2i(122, 66)],
	[4, Vector2i(46, 40), Vector2i(62, 34)],
	[4, Vector2i(104, 40), Vector2i(88, 34)],
	[4, Vector2i(75, 32), Vector2i(75, 18)],
	[4, Vector2i(75, 36), Vector2i(75, 58)],
]
const ROADS: Array[Array] = [
	[Vector2i(75, 120), Vector2i(75, 96), Vector2i(58, 95), Vector2i(40, 90), Vector2i(40, 44)],
	[Vector2i(75, 96), Vector2i(92, 95), Vector2i(110, 90), Vector2i(110, 44)],
	[Vector2i(40, 66), Vector2i(31, 66)],
	[Vector2i(110, 66), Vector2i(119, 66)],
	[Vector2i(40, 43), Vector2i(62, 34), Vector2i(88, 34), Vector2i(110, 43)],
	[Vector2i(75, 34), Vector2i(75, 22)],
	[Vector2i(75, 34), Vector2i(75, 53)],
]
const POOLS: Array[Array] = [
	# Night that has got out and lies about (none in the lairs: a hero backing away from a boss
	# should not back into one)
	[Vector2i(31, 95), Vector2(2.8, 1.6)],
	[Vector2i(47, 84), Vector2(2.6, 1.4)],
	[Vector2i(119, 95), Vector2(2.8, 1.6)],
	[Vector2i(103, 84), Vector2(2.4, 1.4)],
	[Vector2i(29, 46), Vector2(2.8, 1.6)],
	# The Water Garden, where the heron fished before there was a door in the way
	[Vector2i(120, 47), Vector2(3.4, 1.9)],
	[Vector2i(118, 37), Vector2(3.0, 1.7)],
	[Vector2i(104, 36), Vector2(2.6, 1.4)],
]

const PORTER: String = "night_porter"
const PITCHER: String = "star_pitcher"
const CLERK: String = "moon_clerk"
const CAP: String = "nightcap"
const NEST: String = "bundled_night"
const ENEMIES: Dictionary[String, String] = {
	PORTER: "res://src/entities/enemies/night_porter.tscn",
	PITCHER: "res://src/entities/enemies/star_pitcher.tscn",
	CLERK: "res://src/entities/enemies/moon_clerk.tscn",
	CAP: "res://src/entities/enemies/nightcap.tscn",
	NEST: "res://src/entities/enemies/nest/bundled_night.tscn",
	"unrisen_moon": "res://src/entities/enemies/boss/unrisen_moon.tscn",
	"star_heron": "res://src/entities/enemies/boss/star_heron.tscn",
	"late_comet": "res://src/entities/enemies/boss/late_comet.tscn",
	"hundredth_night": "res://src/entities/enemies/boss/hundredth_night.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(30, 88), &"rich_zephyrite_vein"],
	[Vector2i(120, 88), &"rich_zephyrite_vein"],
	[Vector2i(28, 40), &"rich_zephyrite_vein"],
	[Vector2i(121, 42), &"rich_zephyrite_vein"],
	[Vector2i(86, 31), &"rich_zephyrite_vein"],
]
const CAMPS: Array[Array] = [
	# The Folded Nights: the porters go on stacking, though nobody has told them to for years
	[Vector2i(34, 86), 46, [NEST, CAP, CAP], ""],
	[Vector2i(46, 89), 46, [PORTER, PITCHER], ""],
	[Vector2i(40, 96), 46, [CLERK, PORTER], ""],
	# The Star Store
	[Vector2i(104, 89), 46, [PITCHER, PITCHER], ""],
	[Vector2i(116, 86), 46, [PORTER, CLERK], ""],
	[Vector2i(110, 96), 46, [NEST, CAP, CAP], ""],
	# The Small Hours, which are counted by clerks
	[Vector2i(33, 42), 46, [CLERK, PITCHER], ""],
	[Vector2i(44, 47), 46, [NEST, CAP, PORTER], ""],
	# The Water Garden
	[Vector2i(106, 45), 46, [PORTER, PITCHER], ""],
	[Vector2i(114, 40), 46, [NEST, CAP, CLERK], ""],
	# The Evening Hall
	[Vector2i(65, 33), 46, [CLERK, PORTER], ""],
	[Vector2i(85, 36), 46, [PITCHER, CAP], ""],
	# Patrols
	[Vector2i(40, 74), 46, [PORTER, CAP], [Vector2i(40, 79), Vector2i(40, 70)]],
	[Vector2i(40, 57), 46, [PITCHER, CAP], [Vector2i(40, 61), Vector2i(40, 53)]],
	[Vector2i(110, 74), 46, [PITCHER, CAP], [Vector2i(110, 79), Vector2i(110, 70)]],
	[Vector2i(110, 57), 46, [PORTER, CAP], [Vector2i(110, 61), Vector2i(110, 53)]],
	[Vector2i(54, 37), 46, [CLERK, CAP], [Vector2i(50, 39), Vector2i(58, 35)]],
	[Vector2i(96, 37), 46, [CAP, CAP], [Vector2i(100, 39), Vector2i(92, 35)]],
]
const WAYSTONES: Array[Array] = [
	["nights_gate", "Behind the Gate Waystone", Vector2i(82, 115), true],
	["nights_eyepiece", "Eyepiece Waystone", Vector2i(86, 99), false],
	["nights_hours", "Small Hours Waystone", Vector2i(45, 39), false],
	["nights_evening", "Evening Hall Waystone", Vector2i(69, 36), false],
]
const LANDMARKS: Array[Array] = [["the_eyepiece", "The Eyepiece", Vector2i(75, 96)]]
const REST: Vector2i = Vector2i(82, 98)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(75, 121), "FromHub": Vector2i(75, 121)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(68, 115),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromNights",
		"Return",
		"Waystone: back into the sun",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(87, 58),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromNights",
		"Return",
		"Waystone: back into the sun",
		"Heart",
		"The waystone is dark. It doesn't seem to mind."
	],
]
const SEAL_TITLE: String = "The Evening Door"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(74, 46)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(70, 39), Vector2i(80, 39), Vector2i(80, 30)]

const NPCS: Array[Array] = [
	[
		"Stargazer",
		"Stargazer Ione Farrow",
		Vector2i(70, 92),
		"ione_farrow",
		[
			"The Eyepiece. Mind the tripod. You can see eleven thousand stars from here; I've counted.",
			"The sun won't set out there, so the nights pile up in here. A hundred years of them.",
		]
	],
	["Trader", "Osric Nod", Vector2i(82, 92), "osric_nod", []],
	[
		"Child",
		"Pin",
		Vector2i(66, 97),
		"pin_farrow",
		[
			"When you cut the string on a night, all the nightcaps get out. I'm not allowed scissors.",
			"The Moon goes full before it throws the tide at you. That's when to run.",
			"The Comet only runs in straight lines. It's too late to go round anything!",
		]
	],
]
const STASH: Vector2i = Vector2i(64, 99)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(81, 121)

const PLACED: Array[Array] = [
	# The Eyepiece: tents round the big telescope
	["big_telescope", Vector2i(79, 91)],
	["stargazer_tent", Vector2i(62, 94)],
	["stargazer_tent", Vector2i(88, 94)],
	["stargazer_tent", Vector2i(70, 100)],
	["canteen_table", Vector2i(79, 101)],
	["star_globe", Vector2i(66, 92)],
	["moon_lamp", Vector2i(73, 91)],
	["moon_lamp", Vector2i(85, 92)],
	["moon_lamp", Vector2i(72, 102)],
	# Behind the Gate
	["star_globe", Vector2i(83, 120)],
	["night_stack", Vector2i(67, 120)],
	["moon_lamp", Vector2i(70, 115)],
	["moon_lamp", Vector2i(79, 116)],
	# The Folded Nights
	["night_stack", Vector2i(36, 92)],
	["night_stack", Vector2i(43, 84)],
	["night_stack", Vector2i(50, 93)],
	["night_stack", Vector2i(35, 97)],
	["night_stack", Vector2i(30, 91)],
	["moon_lamp", Vector2i(37, 83)],
	["moon_lamp", Vector2i(46, 95)],
	# The Star Store
	["star_crate", Vector2i(107, 84)],
	["star_crate", Vector2i(119, 91)],
	["star_crate", Vector2i(114, 92)],
	["star_crate", Vector2i(101, 93)],
	["star_crate", Vector2i(115, 97)],
	["moon_lamp", Vector2i(113, 83)],
	["moon_lamp", Vector2i(104, 96)],
	# The Small Hours: clocks that stopped the same evening
	["stopped_clock", Vector2i(33, 37)],
	["stopped_clock", Vector2i(39, 37)],
	["stopped_clock", Vector2i(28, 44)],
	["stopped_clock", Vector2i(36, 50)],
	["stopped_clock", Vector2i(49, 45)],
	["moon_lamp", Vector2i(36, 36)],
	["moon_lamp", Vector2i(37, 46)],
	# The Water Garden
	["star_reeds", Vector2i(115, 49)],
	["star_reeds", Vector2i(109, 49)],
	["star_reeds", Vector2i(122, 38)],
	["star_reeds", Vector2i(113, 36)],
	["star_reeds", Vector2i(108, 36)],
	["star_reeds", Vector2i(101, 39)],
	["star_reeds", Vector2i(123, 44)],
	["moon_lamp", Vector2i(106, 50)],
	["moon_lamp", Vector2i(117, 42)],
	# The Evening Hall
	["star_globe", Vector2i(63, 38)],
	["star_globe", Vector2i(83, 32)],
	["moon_lamp", Vector2i(71, 30)],
	["moon_lamp", Vector2i(60, 35)],
	# The Moon's Berth
	["night_stack", Vector2i(8, 61)],
	["night_stack", Vector2i(24, 61)],
	["moon_lamp", Vector2i(8, 71)],
	["moon_lamp", Vector2i(24, 71)],
	# The Long Platform: its luggage, and the clock that says how late it is
	["stopped_clock", Vector2i(132, 60)],
	["late_luggage", Vector2i(125, 61)],
	["late_luggage", Vector2i(141, 61)],
	["late_luggage", Vector2i(142, 70)],
	["moon_lamp", Vector2i(126, 71)],
	["moon_lamp", Vector2i(137, 72)],
	# The Star Reeds
	["star_reeds", Vector2i(63, 9)],
	["star_reeds", Vector2i(65, 8)],
	["star_reeds", Vector2i(86, 8)],
	["star_reeds", Vector2i(88, 10)],
	["star_reeds", Vector2i(64, 18)],
	["star_reeds", Vector2i(86, 18)],
	["moon_lamp", Vector2i(70, 7)],
	["moon_lamp", Vector2i(81, 7)],
	# The Last Evening
	["star_globe", Vector2i(62, 59)],
	["night_stack", Vector2i(62, 74)],
	["night_stack", Vector2i(88, 74)],
	["star_crate", Vector2i(81, 75)],
	["moon_lamp", Vector2i(61, 66)],
	["moon_lamp", Vector2i(88, 66)],
	["moon_lamp", Vector2i(70, 75)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(10, 57),
	Vector2i(20, 57),
	Vector2i(128, 57),
	Vector2i(137, 57),
	Vector2i(66, 54),
	Vector2i(84, 54),
]
const SCATTER: Dictionary[String, Array] = {
	"Behind the Gate": [["night_scraps", 5]],
	"The Eyepiece": [["spilled_stars", 3]],
	"The Folded Nights": [["night_scraps", 12]],
	"The Star Store": [["spilled_stars", 12]],
	"The Small Hours": [["night_scraps", 7], ["spilled_stars", 2]],
	"The Water Garden": [["spilled_stars", 4]],
	"The Evening Hall": [["night_scraps", 5], ["spilled_stars", 5]],
}
