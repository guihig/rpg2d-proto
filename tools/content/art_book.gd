extends "res://tools/content/art_hud.gd"
## Paints the menus' book (assets/ui/book.png, regions in BookSheet) with the
## HUD's wood and brass plus paper. Run by tools/build_art.gd.

const Book = preload("res://src/ui/book/book_sheet.gd")
const COVER: int = 7


func build_sheet() -> Image:
	_rng.seed = SEED
	_image = Image.create_empty(Book.SIZE.x, Book.SIZE.y, false, Image.FORMAT_RGBA8)
	_book(Book.BOOK)
	_tab(Book.TAB_ON, "A", 0)
	_tab(Book.TAB_OFF, "l", 3)
	_paper_slot(Book.SLOT)
	_cut(Book.CARD, 2, "k")
	_cut(Book.CARD.grow(-1), 1, "a")
	_cut(Book.CARD.grow(-2), 1, "A")
	_button(Book.BUTTON, "Y", "z")
	_button(Book.BUTTON_PLAIN, "i", "a")
	_wood(Book.PLANK)
	return _image


func _book(rect: Rect2i) -> void:
	_cut(rect, 4, "k")
	_cut(rect.grow(-1), 3, "m")
	_fill(Rect2i(rect.position + Vector2i(4, 1), Vector2i(rect.size.x - 8, 1)), _color("j"))
	_cut(rect.grow(-3), 2, "n")
	# Page edges peek out under the top sheets.
	var pages: Rect2i = rect.grow(-COVER + 1)
	_fill(pages, _color("a"))
	for y: int in [1, 3]:
		_fill(
			Rect2i(pages.position + Vector2i(0, pages.size.y - y), Vector2i(pages.size.x, 1)),
			_color("i")
		)
	var top: Rect2i = Rect2i(pages.position + Vector2i(2, 0), pages.size - Vector2i(4, 4))
	_fill(top, _color("A"))
	# The pages dip into the spine.
	var spine: int = rect.position.x + rect.size.x / 2
	var shade: Color = _color("8")
	for x: int in range(-10, 11):
		var depth: float = 0.5 * pow(1.0 - absf(x) / 11.0, 1.6)
		_fill(
			Rect2i(Vector2i(spine + x, top.position.y), Vector2i(1, top.size.y)),
			_color("A").lerp(shade, depth)
		)
	_fill(Rect2i(Vector2i(spine, top.position.y - 1), Vector2i(1, top.size.y + 6)), _color("7"))
	# Brass corners.
	for corner: Vector2i in [
		Vector2i(2, 2),
		Vector2i(rect.size.x - 5, 2),
		Vector2i(2, rect.size.y - 5),
		Vector2i(rect.size.x - 5, rect.size.y - 5)
	]:
		_stud(rect.position + corner)


## A bookmark tab, open at the bottom where it meets the book. `drop` px of
## it stay hidden behind the cover.
func _tab(rect: Rect2i, key: String, drop: int) -> void:
	var shown: Rect2i = rect.grow_side(SIDE_TOP, -drop)
	for y: int in shown.size.y:
		var inset: int = maxi(0, 2 - y)
		var width: Vector2i = Vector2i(shown.size.x - 2 * inset, 1)
		_fill(Rect2i(shown.position + Vector2i(inset, y), width), _color("k"))
		if y > 0:
			_fill(
				Rect2i(shown.position + Vector2i(inset + 1, y), width - Vector2i(2, 0)),
				_color("w").lerp(_color(key), 0.5) if y == 1 else _color(key)
			)


func _paper_slot(rect: Rect2i) -> void:
	_fill(rect, _color("8"))
	_fill(rect.grow(-1), _color("i"))
	_fill(
		Rect2i(rect.position + Vector2i.ONE, Vector2i(rect.size.x - 2, 1)),
		_color("i").lerp(_color("8"), 0.45)
	)


func _button(rect: Rect2i, key: String, light: String) -> void:
	_cut(rect, 2, "7")
	_cut(rect.grow(-1), 1, key)
	_fill(Rect2i(rect.position + Vector2i(2, 1), Vector2i(rect.size.x - 4, 1)), _color(light))
