class_name EnemySheet
extends RefCounted
## Layout of the enemy sheets drawn by tools/content/art_enemies.gd (part of
## build_art): one row per enemy, columns as in HeroMotion with a casting loop
## where heroes roll (idle, blink, walk, attack, hurt, cast). Regular enemies have a front, back and
## side block like the heroes; bosses have one drawing, mirrored for left.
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
]
## Highest painted pixel row of each row's idle frame (a test checks it).
const TOPS: Array[int] = [10, 10, 7, 10, 10, 7, 5, 11, 13, 15, 9, 7, 6, 6, 6, 12]

## The heroes' companions (Companion), drawn the same way: rows, highest rows.
const COMPANION_PATH: String = "res://assets/sprites/companions.png"
const COMPANIONS: Array[StringName] = [&"hound", &"treant"]
const COMPANION_TOPS: Array[int] = [8, 1]

const BOSS_PATH: String = "res://assets/sprites/bosses.png"
const BOSS_CELL: int = 64
## Rows of bosses.png: [name, region of its drawing in the world atlas (two
## frames side by side), whether its lower edge is a robe, roots or a pool
## (it sways) instead of feet (they step)].
const BOSSES: Array[Array] = [
	[&"threadmother", Rect2i(0, 896, 96, 32), false],
	[&"lantern_eater", Rect2i(96, 896, 64, 32), false],
	[&"drowned_bellringer", Rect2i(160, 896, 64, 48), true],
	[&"pale_regent", Rect2i(0, 944, 96, 48), true],
	[&"gnawjaw", Rect2i(0, 1120, 96, 32), false],
	[&"rootknot", Rect2i(96, 1120, 64, 48), true],
	[&"overburden", Rect2i(160, 1120, 96, 48), false],
	[&"cinder_maw", Rect2i(0, 1168, 96, 48), true],
	[&"ashen_vow", Rect2i(96, 1168, 64, 48), false],
	[&"marrow_choir", Rect2i(160, 1168, 96, 48), true],
	[&"hollow_warden", Rect2i(0, 1312, 96, 48), false],
]


## The y of the top of an enemy's drawing, relative to the enemy: cells have
## empty space over the head. Other sprites (nests): the top of the sprite.
static func top_of(sprite: Sprite2D) -> float:
	var middle: float = sprite.position.y + sprite.offset.y
	var path: String = sprite.texture.resource_path if sprite.texture != null else ""
	if path == PATH:
		return middle + TOPS[sprite.frame / sprite.hframes] - CELL / 2.0
	if path == BOSS_PATH:
		return middle - BOSSES[sprite.frame / sprite.hframes][1].size.y / 2.0
	return middle - sprite.get_rect().size.y / 2.0
