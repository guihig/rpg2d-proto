class_name BossSheet
extends RefCounted
## Layout of assets/sprites/bosses.png, painted by tools/content/art_bosses.gd:
## three rows per boss (front, back, side; mirrored for left), one column per
## frame. No autoloads here (the art builder uses it).

const PATH: String = "res://assets/sprites/bosses.png"
const CELL: int = 96
const VIEWS: int = 3
const COLUMNS: int = 37
## First frame and number of frames of each animation.
const ANIMS: Dictionary[StringName, Vector2i] = {
	&"idle": Vector2i(0, 6),
	&"walk": Vector2i(6, 8),
	&"windup": Vector2i(14, 3),
	&"slam": Vector2i(17, 4),
	&"rear": Vector2i(21, 2),
	&"charge": Vector2i(23, 4),
	&"cast": Vector2i(27, 4),
	&"release": Vector2i(31, 3),
	&"roar": Vector2i(34, 2),
	&"hurt": Vector2i(36, 1),
}
## Bosses in the order of their rows. Scenes store the row: add at the end.
const BOSSES: Array[StringName] = [
	&"threadmother",
	&"lantern_eater",
	&"drowned_bellringer",
	&"pale_regent",
	&"gnawjaw",
	&"rootknot",
	&"overburden",
	&"cinder_maw",
	&"ashen_vow",
	&"marrow_choir",
	&"hollow_warden",
	&"brassback",
	&"lotus_matron",
	&"cupbearer",
	&"sunroller",
	&"glasswright",
	&"wrapped_captain",
	&"king_of_hours",
	&"clapperclaw",
	&"drowned_organist",
	&"thirteenth_bell",
	&"long_moray",
	&"maiden_prow",
	&"ninth_mate",
	&"old_hunger",
]
## How far under the boss's origin it stands (where its shadow lies).
const GROUND: Array[int] = [
	14,
	14,
	22,
	22,
	14,
	22,
	22,
	20,
	22,
	22,
	22,
	14,
	14,
	29,
	14,
	28,
	26,
	30,
	16,
	28,
	28,
	18,
	24,
	26,
	26
]
## Highest painted pixel row of each boss standing still (a test checks it).
const TOPS: Array[int] = [
	28, 17, 19, 17, 25, 25, 13, 16, 16, 15, 16, 25, 21, 15, 21, 8, 15, 9, 16, 8, 15, 15, 8, 16, 13
]
