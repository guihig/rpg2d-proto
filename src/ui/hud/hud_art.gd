class_name HudArt
extends RefCounted
## Draws pieces of the HUD sheet (HudSheet) and the small signs made of them.

const SHEET: Texture2D = preload("res://assets/ui/hud.png")
const SIGN_HEIGHT: int = 13
## How faint a HUD piece gets while the hero stands behind it.
const COVERED_ALPHA: float = 0.35
const FADE_SPEED: float = 6.0


static func piece(
	canvas: CanvasItem, region: Rect2i, at: Vector2, tint: Color = Color.WHITE
) -> void:
	canvas.draw_texture_rect_region(SHEET, Rect2(at, region.size), region, tint)


## A wooden sign `width` px wide with its top-left corner at `at`.
static func sign_board(canvas: CanvasItem, at: Vector2, width: float) -> void:
	var from: Rect2i = HudSheet.SIGN
	var margin: int = HudSheet.SIGN_MARGIN
	var height: int = from.size.y
	var end: Vector2i = Vector2i(margin, height)
	var middle: Vector2i = Vector2i(from.size.x - 2 * margin, height)
	piece(canvas, Rect2i(from.position, end), at)
	canvas.draw_texture_rect_region(
		SHEET,
		Rect2(at + Vector2(margin, 0), Vector2(width - 2 * margin, height)),
		Rect2i(from.position + Vector2i(margin, 0), middle)
	)
	piece(
		canvas,
		Rect2i(from.position + Vector2i(from.size.x - margin, 0), end),
		at + Vector2(width - margin, 0)
	)


## A sign just wide enough for `text`. `align` says which end of the sign
## `at.x` is. Returns its width.
static func text_sign(
	canvas: CanvasItem,
	at: Vector2,
	text: String,
	color: Color = PixelText.CREAM,
	align: PixelText.Align = PixelText.Align.LEFT
) -> float:
	var width: float = PixelText.width(text) + 10.0
	if align != PixelText.Align.LEFT:
		at.x -= roundf(width / 2.0) if align == PixelText.Align.CENTER else width
	sign_board(canvas, at, width)
	PixelText.draw(canvas, at + Vector2(5, 9), text, color)
	return width


## The time of day on a sign (sun by day, moon at night), centered on `at.x`.
static func clock_sign(canvas: CanvasItem, at: Vector2, clock: WorldClock) -> void:
	const WIDTH: float = 38.0
	var corner: Vector2 = at - Vector2(WIDTH / 2.0, 0)
	sign_board(canvas, corner, WIDTH)
	piece(canvas, HudSheet.MOON if clock.is_night() else HudSheet.SUN, corner + Vector2(4, 3))
	PixelText.draw(
		canvas,
		corner + Vector2(WIDTH - 4, 9),
		clock.hour_text(),
		PixelText.CREAM,
		PixelText.Align.RIGHT
	)


## Fades `control` while the hero stands behind `area` of the screen, so the
## HUD never hides them at the edge of a map.
static func fade_over_hero(control: Control, area: Rect2, player: Node2D, delta: float) -> void:
	var covered: bool = false
	if player != null:
		var at: Vector2 = player.get_global_transform_with_canvas().origin
		covered = area.grow(6).has_point(at)
	control.modulate.a = move_toward(
		control.modulate.a, COVERED_ALPHA if covered else 1.0, delta * FADE_SPEED
	)
