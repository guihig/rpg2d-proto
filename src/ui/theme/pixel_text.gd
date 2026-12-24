class_name PixelText
extends RefCounted
## Text in the game's own pixel fonts (tools/build_fonts.gd), drawn on whole pixels
## with an optional 1 px outline. Each font is only crisp at its own size, so callers pick a font,
## not a size.

enum Align { LEFT, CENTER, RIGHT }

const SMALL: Font = preload("res://assets/fonts/lantern.fnt")
const SMALL_SIZE: int = 8
const TITLE: Font = preload("res://assets/fonts/lantern_sign.fnt")
const TITLE_SIZE: int = 16
const INK: Color = Color("140c1c")
const CREAM: Color = Color("f7ebcf")
const AROUND: Array[Vector2] = [
	Vector2(-1, -1),
	Vector2(0, -1),
	Vector2(1, -1),
	Vector2(-1, 0),
	Vector2(1, 0),
	Vector2(-1, 1),
	Vector2(0, 1),
	Vector2(1, 1),
]


## Small text with its baseline at `at`; `align` says which end `at.x` is.
static func draw(
	canvas: CanvasItem,
	at: Vector2,
	text: String,
	color: Color = CREAM,
	align: Align = Align.LEFT,
	outlined: bool = true
) -> void:
	if align != Align.LEFT:
		at.x -= width(text) / 2.0 if align == Align.CENTER else width(text)
	_draw_in(canvas, SMALL, SMALL_SIZE, at.round(), text, color, outlined)


## Big lettering for names on signs and pages, centered on `at.x`.
static func draw_title(
	canvas: CanvasItem, at: Vector2, text: String, color: Color = CREAM, outlined: bool = true
) -> void:
	at.x -= title_width(text) / 2.0
	_draw_in(canvas, TITLE, TITLE_SIZE, at.round(), text, color, outlined)


static func width(text: String) -> float:
	return SMALL.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL_SIZE).x


static func title_width(text: String) -> float:
	return TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x


static func _draw_in(
	canvas: CanvasItem,
	font: Font,
	size: int,
	at: Vector2,
	text: String,
	color: Color,
	outlined: bool
) -> void:
	if outlined:
		var ink: Color = Color(INK, color.a)
		for offset: Vector2 in AROUND:
			canvas.draw_string(font, at + offset, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)
	canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
