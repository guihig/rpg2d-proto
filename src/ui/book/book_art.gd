class_name BookArt
extends RefCounted
## Draws pieces of the book sheet (BookSheet): item slots, page titles, rules.

const SHEET: Texture2D = preload("res://assets/ui/book.png")
## The book's top-left corner on the screen.
const BOOK_AT: Vector2 = Vector2(28, 21)
const SLOT_SIZE: Vector2 = Vector2(20, 20)
const GOLD_RING: Color = Color("ffd860")


static func piece(canvas: CanvasItem, region: Rect2i, at: Vector2) -> void:
	canvas.draw_texture_rect_region(SHEET, Rect2(at, region.size), region)


static func patch(region: Rect2i, padding: int = 3) -> StyleBoxTexture:
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = SHEET
	style.region_rect = region
	style.set_texture_margin_all(BookSheet.PATCH_MARGIN)
	style.set_content_margin_all(padding)
	return style


## An item slot: tinted and framed by rarity, with the stack's count. `hint` is
## a faint letter for an empty slot.
static func slot(
	canvas: CanvasItem, at: Vector2, stack: ItemStack, focused: bool, hint: String = ""
) -> void:
	piece(canvas, BookSheet.SLOT, at)
	if stack != null:
		if stack.item.rarity != ItemData.Rarity.COMMON:
			var ink: Color = Paper.rarity(stack.item)
			canvas.draw_rect(Rect2(at + Vector2.ONE, SLOT_SIZE - Vector2(2, 2)), Color(ink, 0.25))
			frame(canvas, Rect2(at, SLOT_SIZE), ink)
		if stack.item.icon != null:
			canvas.draw_texture(stack.item.icon, at + Vector2(2, 2))
		if stack.count > 1:
			PixelText.draw(
				canvas,
				at + Vector2(20, 19),
				str(stack.count),
				PixelText.CREAM,
				PixelText.Align.RIGHT
			)
	elif hint != "":
		PixelText.draw(
			canvas,
			at + Vector2(10.5, 13),
			hint,
			Paper.FAINT.darkened(0.15),
			PixelText.Align.CENTER,
			false
		)
	if focused:
		frame(canvas, Rect2(at, SLOT_SIZE).grow(2), PixelText.INK)
		frame(canvas, Rect2(at, SLOT_SIZE).grow(1), GOLD_RING)


## A crisp 1 px frame just inside `rect`.
static func frame(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	var inner: Vector2 = rect.size - Vector2(1, 2)
	canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x, 1)), color)
	canvas.draw_rect(
		Rect2(rect.position + Vector2(0, rect.size.y - 1), Vector2(rect.size.x, 1)), color
	)
	canvas.draw_rect(Rect2(rect.position + Vector2(0, 1), Vector2(1, inner.y)), color)
	canvas.draw_rect(Rect2(rect.position + Vector2(inner.x, 1), Vector2(1, inner.y)), color)


## A page's heading, with its left end at `at`.
static func title(canvas: CanvasItem, at: Vector2, text: String) -> void:
	PixelText.draw_title(
		canvas, at + Vector2(PixelText.title_width(text) / 2.0, 0), text, Paper.INK, false
	)


## Plain ink text.
static func ink(
	canvas: CanvasItem,
	at: Vector2,
	text: String,
	color: Color = Paper.INK,
	align: PixelText.Align = PixelText.Align.LEFT
) -> void:
	PixelText.draw(canvas, at, text, color, align, false)


## A thin rule across a page.
static func rule(canvas: CanvasItem, at: Vector2, width: float) -> void:
	canvas.draw_rect(Rect2(at, Vector2(width, 1)), Paper.FAINT)


static func bar(canvas: CanvasItem, rect: Rect2, ratio: float, fill: Color) -> void:
	canvas.draw_rect(rect.grow(1), Paper.INK)
	canvas.draw_rect(rect, Color("5e4034"))
	var width: float = roundf(rect.size.x * clampf(ratio, 0.0, 1.0))
	canvas.draw_rect(Rect2(rect.position, Vector2(width, rect.size.y)), fill)
