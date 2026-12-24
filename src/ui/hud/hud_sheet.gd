class_name HudSheet
extends RefCounted
## Where each piece of the HUD art sits in `assets/ui/hud.png`. The sheet is
## painted by tools/content/art_hud.gd, which reads the same regions, so keep
## this script free of autoloads.

const PATH: String = "res://assets/ui/hud.png"
const SIZE: Vector2i = Vector2i(256, 128)

## The boss plaque, across the top of the screen.
const PLAQUE: Rect2i = Rect2i(0, 0, 222, 26)
## The skill plank between the lanterns.
const PLANK: Rect2i = Rect2i(72, 56, 172, 28)
## A brass lantern; its glass is LANTERN_GLASS inside it.
const LANTERN: Rect2i = Rect2i(224, 0, 27, 53)
const LANTERN_GLASS: Rect2i = Rect2i(5, 11, 17, 30)
## A slot's brass frame around a 16 px icon.
const SLOT: Rect2i = Rect2i(152, 27, 20, 20)
const LEVEL_TAG: Rect2i = Rect2i(174, 27, 20, 11)
## A small wooden sign, stretched in the middle to the width it needs.
const SIGN: Rect2i = Rect2i(174, 40, 40, 13)
const SIGN_MARGIN: int = 4
const SUN: Rect2i = Rect2i(196, 27, 7, 7)
const MOON: Rect2i = Rect2i(204, 27, 7, 7)
## The minimap's brass ring around a hole of MAP_RADIUS.
const MAP_RING: Rect2i = Rect2i(0, 56, 69, 69)
const MAP_RADIUS: int = 28
