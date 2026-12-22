extends RefCounted
## The open world's layout for tools/build_world.gd (docs/OPEN_WORLD.md).
## Everything is in map cells (16 px). Haven is at (0, 0)–(29, 19); the zones
## are placed around it. Edit this, then rebuild; never hand-edit the outputs.
##
## Phase 1: Haven + Hearthmeadow (levels 1–3). The north pass (to Whisperwood)
## is still closed by rock; the Hollow's entrance sits in the meadow's
## north-west until Whisperwood exists.

## Every zone: id, name, rect (cells), level range (0 = safe). Listed first
## wins where they overlap.
const ZONES: Array[Dictionary] = [
	{"id": &"haven", "name": "Haven", "rect": Rect2i(0, 0, 30, 20), "levels": Vector2i.ZERO},
	{
		"id": &"hearthmeadow",
		"name": "Hearthmeadow",
		"rect": Rect2i(-33, -24, 96, 72),
		"levels": Vector2i(1, 3),
		"seed": 11,
	},
]
## Rock around the playable land, in cells (noisy cliffs inside its edge).
const BORDER: int = 4

## Paths (earth, no grass): polylines with a width. The first cells next to
## Haven's gates are cobbled.
const PATHS: Array[Dictionary] = [
	# North gate -> fork -> the Hollow cave (west) / the closed north pass.
	{"points": [Vector2(14.5, -1), Vector2(14.5, -8), Vector2(4, -13), Vector2(-24, -13)]},
	{"points": [Vector2(14.5, -8), Vector2(14.5, -22)], "width": 1.6},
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
	},
	# Farm track.
	{"points": [Vector2(14.5, 24), Vector2(38.5, 24), Vector2(38.5, 13)], "width": 1.6},
]
const COBBLE_ROAD: int = 3

## Ponds: center + radii. Creeks: polylines with a width.
const PONDS: Array[Array] = [[Vector2(-17, 18), Vector2(8, 5.5)]]
const CREEKS: Array[Dictionary] = [
	{
		"points": [Vector2(-17, 22), Vector2(-13, 32), Vector2(-16, 40), Vector2(-14, 50)],
		"width": 1.7
	},
]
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
]

## Instance entrances (TravelGates): cell, scene, spawn inside, the spawn
## marker outside (where you come back), prompt/title, lock.
const ENTRANCES: Array[Dictionary] = [
	{
		"name": "BurrowsEntrance",
		"cell": Vector2i(49, 37),
		"scene": "res://src/world/dungeons/burrows.tscn",
		"spawn": "FromHub",
		"outside": "FromBurrows",
		"title": "The Burrows",
	},
	{
		"name": "HollowEntrance",
		"cell": Vector2i(-24, -14),
		"scene": "res://src/world/dungeons/hollow.tscn",
		"spawn": "FromHub",
		"outside": "FromHollow",
		"title": "The Hollow",
		"flag": "reached_hollow",
		"locked": "Sealed. Find the way down through the Burrows first.",
	},
]

## Waystones: id, cell, name. Haven's is known from the start.
const WAYSTONES: Array[Dictionary] = [
	{"id": &"haven", "cell": Vector2i(23, 12), "title": "Haven Waystone", "known": true},
	{"id": &"burrows", "cell": Vector2i(43, 42), "title": "Burrows Waystone"},
	{"id": &"old_quarry", "cell": Vector2i(-14, -11), "title": "Old Quarry Waystone"},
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
		"cell": Vector2i(30, 44),
		"members": [&"cave_spider", &"cave_spider", &"cave_spider"],
		"level": 3
	},
	{
		"cell": Vector2i(-22, -5),
		"members": [&"thornback_boar", &"thornback_boar", &"dewling"],
		"level": 3
	},
	{"cell": Vector2i(2, -18), "members": [&"thornback_boar", &"thornback_boar"], "level": 3},
]
const ENEMY_SCENES: Dictionary[StringName, String] = {
	&"dewling": "res://src/entities/enemies/dewling.tscn",
	&"thornback_boar": "res://src/entities/enemies/thornback_boar.tscn",
	&"cave_spider": "res://src/entities/enemies/cave_spider.tscn",
}

## Spawn markers (cells; placed at the cell's center).
const SPAWNS: Dictionary[String, Vector2] = {
	"Default": Vector2(15, 14),
	"Revive": Vector2(14, 11),
	"FromBurrows": Vector2(49, 38),
	"FromHollow": Vector2(-24, -13),
}

## Haven's townsfolk and services (pixel positions, as before the open world).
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
				"The caves are quieter thanks to you.\\nBut something at the Heart of the"
				+ " Hollow still breathes."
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
	{
		"name": "StashChest",
		"pos": Vector2(456, 120),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
]
