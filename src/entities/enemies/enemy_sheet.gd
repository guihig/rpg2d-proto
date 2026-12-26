class_name EnemySheet
extends RefCounted
## Layout of the enemy sheets drawn by tools/content/art_enemies.gd (part of
## build_art): one row per enemy, columns as in HeroMotion with a casting loop
## where heroes roll (idle, blink, walk, attack, hurt, cast). They have a front, back and
## side block like the heroes. Bosses: BossSheet.
## No autoloads here (the art builder uses it).

const PATH: String = "res://assets/sprites/enemies.png"
const CELL: int = 32
## Row of a cell the feet stand on (the outline under the soles).
const FOOT: int = 28
## Frames of one view.
const FRAMES: int = HeroMotion.FRAMES
const CAST_FIRST: int = HeroMotion.ROLL_FIRST
const CAST_COUNT: int = HeroMotion.ROLL_COUNT
const VIEWS: int = 3
## Rows of enemies.png. Scenes store the number, so add new ones at the end.
const ROWS: Array[StringName] = [
	&"cutter",
	&"chanter",
	&"ashbound",
	&"piper",
	&"imp",
	&"barkling",
	&"sentinel",
	&"boar",
	&"gnawer",
	&"lurker",
	&"spider",
	&"bat",
	&"shade",
	&"marsh",
	&"wisp",
	&"dewling",
	&"crab",
	&"wrecker",
	&"palmcat",
	&"frondling",
	&"skitter",
	&"sandwraith",
	&"reaver",
	&"acolyte",
	&"colossus",
	&"gulper",
	&"spoutling",
	&"keeper",
	&"guard",
	&"scarab",
	&"archer",
	&"priest",
	&"duskfang",
	&"ashscale",
	&"wrackling",
	&"gull",
	&"burrhorn",
	&"netter",
	&"kelpwife",
	&"cliffjack",
	&"tollshade",
	&"galehound",
	&"squall",
	&"cairn",
	&"diver",
	&"louse",
	&"glimmer",
	&"chorister",
	&"bilge",
	&"powder",
	&"leech",
	&"brinewitch",
	&"mudsnout",
	&"dartling",
	&"snapfern",
	&"petalmoth",
	&"honeyguard",
	&"rosemantis",
	&"maskling",
	&"drumhand",
	&"idolcat",
	&"stormquill",
	&"sparktoad",
	&"rootwarden",
	&"combguard",
	&"nectarsot",
	&"candlewife",
	&"grubling",
	&"sentry",
	&"coilback",
	&"stormwick",
	&"knotling",
	&"kilnhand",
	&"crackpot",
	&"shardslinger",
	&"glazewright",
]
## Highest painted pixel row of each row's idle frame (a test checks it).
const TOPS: Array[int] = [
	10,
	10,
	7,
	10,
	10,
	7,
	5,
	11,
	13,
	15,
	9,
	7,
	6,
	6,
	6,
	12,
	13,
	10,
	12,
	6,
	6,
	6,
	10,
	8,
	5,
	14,
	7,
	9,
	9,
	16,
	10,
	8,
	8,
	13,
	13,
	6,
	11,
	9,
	8,
	10,
	6,
	8,
	9,
	4,
	8,
	16,
	6,
	7,
	9,
	8,
	11,
	6,
	12,
	10,
	13,
	5,
	5,
	7,
	7,
	6,
	8,
	4,
	14,
	4,
	6,
	9,
	6,
	17,
	6,
	10,
	6,
	13,
	7,
	9,
	9,
	6,
]

## The heroes' companions (Companion), drawn the same way: rows, highest rows.
const COMPANION_PATH: String = "res://assets/sprites/companions.png"
const COMPANIONS: Array[StringName] = [&"hound", &"treant"]
const COMPANION_TOPS: Array[int] = [8, 1]


## The y of the top of an enemy's drawing, relative to the enemy: cells have
## empty space over the head. Other sprites (nests): the top of the sprite.
static func top_of(sprite: Sprite2D) -> float:
	var middle: float = sprite.position.y + sprite.offset.y
	var path: String = sprite.texture.resource_path if sprite.texture != null else ""
	if path == PATH:
		return middle + TOPS[sprite.frame / sprite.hframes] - CELL / 2.0
	if path == BossSheet.PATH:
		var row: int = sprite.frame / sprite.hframes / BossSheet.VIEWS
		return middle + BossSheet.TOPS[row] - BossSheet.CELL / 2.0
	return middle - sprite.get_rect().size.y / 2.0
