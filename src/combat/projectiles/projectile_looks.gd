class_name ProjectileLooks
extends RefCounted
## Every kind of bullet: how it looks, and whether it is a thing (an arrow, a knife,
## a stone) or a spell. The two should never be mistaken for each other:
##   - physical: a small object pointing where it flies, over its own shadow. Fast
##     and straight; armor stops it; it sticks where it lands.
##   - magic: a glowing, flickering bolt with a tail. It lights the ground, bursts
##     when it ends, and armor only half stops it (DamageCalc).
## Enemy bullets have a red rim, the hero's never do.
## The sheet is painted by tools/content/art_projectiles.gd from
## assets/_source/projectiles.txt, in this order; keep this script free of autoloads.

const PATH: String = "res://assets/sprites/projectiles.png"
const CELL: int = 20
## Drawings per turn: pixel art looks torn when the engine turns it.
const ANGLES: int = 32
const FRAMES: int = 2
const FALLBACK: StringName = &"gloom"
## Look -> [magic, dark color, bright color] (sparks, glow and splinters).
const LOOKS: Dictionary[StringName, Array] = {
	&"arrow": [false, Color("74432a"), Color("d49a5a")],
	&"barbed_arrow": [false, Color("626ea0"), Color("bdb9cf")],
	&"ember_arrow": [false, Color("a3303a"), Color("ffd860")],
	&"knife": [false, Color("626ea0"), Color("bdb9cf")],
	&"stone": [false, Color("5e4034"), Color("a37b58")],
	&"seed": [false, Color("7f5a43"), Color("c9a57a")],
	&"thorn": [false, Color("3a7339"), Color("b8e07a")],
	&"bone": [false, Color("c9ab7a"), Color("f2eee6")],
	&"arcane": [true, Color("2f62b0"), Color("5fb0ec")],
	&"ember": [true, Color("a3303a"), Color("ff9f4a")],
	&"spirit": [true, Color("1f5e66"), Color("9ff5e6")],
	&"moon": [true, Color("7740a8"), Color("e4c4ff")],
	&"star": [true, Color("d9952b"), Color("ffe08a")],
	&"leaf": [true, Color("3a7339"), Color("b8e07a")],
	&"frost": [true, Color("2f62b0"), Color("b8ecff")],
	&"gloom": [true, Color("773fa8"), Color("c07ae8")],
	&"venom": [true, Color("3a7339"), Color("9be564")],
	&"harpoon": [false, Color("2f62b0"), Color("d8d4e4")],
	&"sand": [true, Color("a5763c"), Color("ffe2a0")],
	&"glass": [false, Color("2f62b0"), Color("9ff5e6")],
	&"water": [true, Color("2f62b0"), Color("5fb0ec")],
	&"net": [false, Color("7f5a43"), Color("c9a57a")],
	&"petal": [true, Color("c07ae8"), Color("fcd8c2")],
	&"dart": [false, Color("743028"), Color("ffd860")],
	&"spark": [true, Color("2f62b0"), Color("f2f8ff")],
	&"honey": [false, Color("a2620f"), Color("ffd860")],
	&"apple": [false, Color("7a2430"), Color("ff9f4a")],
	&"feather": [false, Color("2a2440"), Color("8f86b8")],
	&"crow": [true, Color("2a2440"), Color("c07ae8")],
	&"regalia": [true, Color("a5763c"), Color("fff0b0")],
	&"plate": [false, Color("8a87a0"), Color("f2eee6")],
	&"wine": [true, Color("a3303a"), Color("fcd8c2")],
	&"snowball": [false, Color("8a87a0"), Color("ffffff")],
	&"icicle": [true, Color("2f62b0"), Color("9ff5e6")],
	&"lamplight": [true, Color("d9952b"), Color("fff0b0")],
	&"bellwave": [true, Color("8c5518"), Color("ffd860")],
	&"aurora": [true, Color("3bb8b0"), Color("c07ae8")],
	&"bubble": [true, Color("2f62b0"), Color("d8f4ff")],
	&"hook": [false, Color("45455c"), Color("d4dae2")],
	&"teacup": [false, Color("2f62b0"), Color("f2eee6")],
	&"hotcoal": [false, Color("241a30"), Color("ff9f4a")],
	&"musicnote": [true, Color("8c5518"), Color("ffe08a")],
	&"lifebuoy": [false, Color("a3303a"), Color("ffffff")],
	&"steam": [true, Color("8a87a0"), Color("ffffff")],
	&"limeflake": [false, Color("a37b58"), Color("fff6e0")],
	&"oddment": [false, Color("7740a8"), Color("fcd8c2")],
	&"puffspine": [false, Color("9a7a2c"), Color("fff0a0")],
	&"loose_pearl": [false, Color("8686b0"), Color("ffffff")],
	&"cannonball": [false, Color("22243a"), Color("9298ac")],
	&"songbubble": [true, Color("e0586a"), Color("ffdcd0")],
	&"nacrelight": [true, Color("8456b8"), Color("f2f0fa")],
	&"inkdrop": [true, Color("2a1848"), Color("a87cd4")],
	&"jellyspark": [true, Color("1c6c84"), Color("b8fff0")],
	&"sounding": [true, Color("2a3a90"), Color("7ad0ff")],
	&"gullquill": [false, Color("5a5a78"), Color("f0ead8")],
	&"snuffsmoke": [true, Color("34303f"), Color("c8bcae")],
	&"mothdust": [true, Color("a8743c"), Color("ffe6a8")],
	&"silkthread": [true, Color("8878a4"), Color("fbf4ff")],
	&"skysplinter": [false, Color("3c7cc0"), Color("e6fbff")],
	&"hotglass": [true, Color("d8622c"), Color("fff0b8")],
	&"stillarrow": [false, Color("5c5a62"), Color("dcd8d0")],
	&"hushnote": [true, Color("4a4a72"), Color("d4d8f4")],
}


static func has(look: StringName) -> bool:
	return LOOKS.has(look)


static func is_magic(look: StringName) -> bool:
	return LOOKS.get(look, LOOKS[FALLBACK])[0]


static func dark(look: StringName) -> Color:
	return LOOKS.get(look, LOOKS[FALLBACK])[1]


static func bright(look: StringName) -> Color:
	return LOOKS.get(look, LOOKS[FALLBACK])[2]


static func sheet_size() -> Vector2i:
	return Vector2i(ANGLES * CELL, LOOKS.size() * FRAMES * 2 * CELL)


## Where the drawing of `look` flying at `angle` (radians) is in the sheet.
static func region(look: StringName, angle: float, frame: int, enemy: bool) -> Rect2i:
	var row: int = maxi(0, LOOKS.keys().find(look if has(look) else FALLBACK))
	var turn: int = posmod(roundi(angle / TAU * ANGLES), ANGLES)
	var line: int = (row * 2 + (1 if enemy else 0)) * FRAMES + frame % FRAMES
	return Rect2i(turn * CELL, line * CELL, CELL, CELL)
