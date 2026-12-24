class_name PixelText
extends RefCounted
## Text in the game's pixel fonts, drawn on whole pixels with an optional 1 px
## outline. Each font is only crisp at its own size, so callers pick a font,
## not a size.

enum Align { LEFT, CENTER, RIGHT }

const SMALL: Font = preload("res://assets/fonts/tiny5.ttf")
const SMALL_SIZE: int = 8
## Crisp at 18 2/3 px, which no whole font size gives: it is drawn at 56 and
## scaled by a third.
const TITLE: Font = preload("res://assets/fonts/jersey_10.ttf")
const TITLE_SIZE: int = 56
const TITLE_SCALE: float = 1.0 / 3.0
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
	_draw_in(canvas, SMALL, SMALL_SIZE, 1.0, at.round(), text, color, outlined)


## Big lettering for names on signs and pages, centered on `at.x`.
static func draw_title(
	canvas: CanvasItem, at: Vector2, text: String, color: Color = CREAM, outlined: bool = true
) -> void:
	at.x -= title_width(text) / 2.0
	_draw_in(canvas, TITLE, TITLE_SIZE, TITLE_SCALE, at.round(), text, color, outlined)


static func width(text: String) -> float:
	return SMALL.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL_SIZE).x


static func title_width(text: String) -> float:
	return TITLE.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x * TITLE_SCALE


## Draws at `at` (whole pixels), leaving the canvas transform reset.
static func _draw_in(
	canvas: CanvasItem,
	font: Font,
	size: int,
	scale: float,
	at: Vector2,
	text: String,
	color: Color,
	outlined: bool
) -> void:
	if scale != 1.0:
		canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale, scale))
	if outlined:
		var ink: Color = Color(INK, color.a)
		for offset: Vector2 in AROUND:
			canvas.draw_string(
				font, (at + offset) / scale, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink
			)
	canvas.draw_string(font, at / scale, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	if scale != 1.0:
		canvas.draw_set_transform(Vector2.ZERO)
