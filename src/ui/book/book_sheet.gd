class_name BookSheet
extends RefCounted
## Where each piece of the menus' book sits in `assets/ui/book.png`. Painted
## by tools/content/art_book.gd, which reads the same regions, so keep this
## script free of autoloads.

const PATH: String = "res://assets/ui/book.png"
const SIZE: Vector2i = Vector2i(424, 272)

## The open book: leather and wood cover, two pages.
const BOOK: Rect2i = Rect2i(0, 0, 424, 236)
const TAB_ON: Rect2i = Rect2i(0, 240, 60, 20)
const TAB_OFF: Rect2i = Rect2i(62, 240, 60, 20)
const SLOT: Rect2i = Rect2i(124, 240, 20, 20)
## Stretched pieces (cut into nine parts by PATCH_MARGIN).
const CARD: Rect2i = Rect2i(146, 240, 24, 24)
const BUTTON: Rect2i = Rect2i(172, 240, 24, 14)
const BUTTON_PLAIN: Rect2i = Rect2i(198, 240, 24, 14)
const PLANK: Rect2i = Rect2i(224, 240, 120, 24)
const PATCH_MARGIN: int = 4
