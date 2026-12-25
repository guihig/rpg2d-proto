extends RefCounted
## Paints assets/sprites/home.png: the hero's log house outside as it grows, the floors
## and walls inside, what each room comes with, and the furniture. The layout is in
## src/home/home_sheet.gd. Roofs, doors and windows are the harbor town's
## (art_scenery_harbor.gd), so the house fits every land.

const Scenery = preload("res://tools/content/art_scenery.gd")
const Props = preload("res://tools/content/art_scenery_props.gd")
const Harbor = preload("res://tools/content/art_scenery_harbor.gd")
const Sheet = preload("res://src/home/home_sheet.gd")

const TILE: int = 16
const GLOW: Color = Color("ffcf6a")
const EMBER: Color = Color("ff8a3c")
const INK: Color = Color("1a1420")
const BRASS: Color = Color("d9a441")
const LINEN: Color = Color("f1e6cf")
const BOOKS: Array[Color] = [
	Color("a8433f"), Color("3f7a86"), Color("d0a048"), Color("5a7d3c"), Color("6a4a86")
]

var _art: Object
var _harbor: Object
var _sheet: Image


func build_sheet() -> Image:
	_art = Scenery.new()
	_harbor = Harbor.new(_art, Props.new(_art), null)
	_sheet = _canvas(Sheet.SIZE)
	_put(&"cabin", _cabin())
	_put(&"house", _house())
	_put(&"manor", _manor())
	_paint_tiles()
	_paint_plot()
	_paint_fixtures()
	_paint_furniture()
	return _sheet


# --- Shorthands ----------------------------------------------------------------------


func _canvas(size: Vector2i) -> Image:
	return Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)


## An empty picture the size of the piece called `name`.
func _blank(name: StringName) -> Image:
	return _canvas(Sheet.PIECES[name].size)


func _put(name: StringName, image: Image) -> void:
	var rect: Rect2i = Sheet.PIECES[name]
	assert(image.get_size() == rect.size)
	_sheet.blit_rect(image, Rect2i(Vector2i.ZERO, rect.size), rect.position)


## `_put` with a dark line around it.
func _put_lined(name: StringName, image: Image, ramp: String = "bark") -> void:
	_art.call(&"outline", image, _color(ramp, 0))
	_put(name, image)


func _color(ramp: String, step: int) -> Color:
	return _art.call(&"color", ramp, step)


func _box(image: Image, x: int, y: int, w: int, h: int, value: Color) -> void:
	for py: int in range(y, y + h):
		for px: int in range(x, x + w):
			_art.call(&"dot", image, px, py, value)


## A box of `ramp` lit from the top left.
func _solid(image: Image, x: int, y: int, w: int, h: int, ramp: String, step: int = 3) -> void:
	_box(image, x, y, w, h, _color(ramp, step))
	_box(image, x, y, w, 1, _color(ramp, mini(step + 2, 5)))
	_box(image, x, y + 1, 1, h - 1, _color(ramp, mini(step + 1, 5)))
	_box(image, x + w - 1, y + 1, 1, h - 1, _color(ramp, maxi(step - 1, 1)))
	_box(image, x, y + h - 1, w, 1, _color(ramp, maxi(step - 1, 1)))


# --- The house outside ------------------------------------------------------------------


## Logs lying on each other, their round ends at the corners, on a course of stone.
func _logs(image: Image, rect: Rect2i, stone: bool = true) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		var down: int = posmod(rect.end.y - 8 - y, 6)
		for x: int in range(rect.position.x, rect.end.x):
			var step: int = [1, 3, 3, 4, 5, 4][down]
			if x > rect.position.x + rect.size.x * 0.62:
				step = maxi(1, step - 1)
			if posmod(x * 5 + (y / 6) * 11, 23) < 2 and step > 2:
				step -= 1
			if y - rect.position.y < 5:
				step = maxi(1, step - 2)
			_box(image, x, y, 1, 1, _color("bark", step))
	for side: int in [rect.position.x - 2, rect.end.x - 3]:
		for y: int in range(rect.position.y + 4, rect.end.y - 8, 6):
			_box(image, side, y, 5, 5, _color("bark", 4))
			_box(image, side + 1, y + 1, 3, 3, _color("bark", 5))
			_box(image, side + 2, y + 2, 1, 1, _color("bark", 2))
			_box(image, side, y + 5, 5, 1, _color("bark", 1))
	if not stone:
		return
	for y: int in range(rect.end.y - 7, rect.end.y):
		for x: int in range(rect.position.x - 1, rect.end.x + 1):
			var row: int = (rect.end.y - 1 - y) / 4
			var joint: bool = posmod(x + row * 4, 8) == 0 or posmod(rect.end.y - 1 - y, 4) == 3
			_box(image, x, y, 1, 1, _color("rock", 2 if joint else 4 - row))


func _roof(image: Image, top: Rect2i, foot: int, slope: int, ramp: String) -> void:
	_harbor.call(&"_roof", image, top, foot, slope, ramp)


func _window(image: Image, x: int, y: int, lit: bool = true) -> void:
	_harbor.call(&"_window", image, x, y, _color("teal", 3), lit)


func _door(image: Image, x: int, foot: int) -> void:
	_harbor.call(&"_door", image, x, foot, _color("teal", 2))
	_box(image, x + 11, foot - 17, 4, 5, GLOW)
	_box(image, x + 11, foot - 18, 4, 1, _color("rock", 1))
	_box(image, x + 11, foot - 12, 4, 1, _color("rock", 1))


func _cabin() -> Image:
	var image: Image = _blank(&"cabin")
	_harbor.call(&"_chimney", image, 56, 8, 34)
	_logs(image, Rect2i(9, 46, 62, 33))
	_roof(image, Rect2i(18, 20, 44, 2), 48, 13, "slate")
	_door(image, 40, 78)
	for x: int in [16, 56]:
		_window(image, x, 57, x < 40)
	_art.call(&"outline", image, _color("bark", 0))
	return image


## One more room each side: a wing, a dormer and a porch over the door.
func _house() -> Image:
	var image: Image = _blank(&"house")
	_harbor.call(&"_chimney", image, 70, 8, 40)
	_harbor.call(&"_chimney", image, 14, 18, 44)
	_logs(image, Rect2i(7, 60, 82, 35))
	_roof(image, Rect2i(17, 24, 62, 2), 62, 13, "slate")
	_logs(image, Rect2i(38, 38, 20, 18), false)
	_box(image, 38, 50, 20, 8, _color("bark", 3))
	_harbor.call(&"_window_small", image, 45, 45)
	_roof(image, Rect2i(43, 30, 10, 2), 41, 6, "slate")
	_door(image, 48, 94)
	_porch(image, 48, 70, 94)
	for x: int in [16, 71]:
		_window(image, x, 73, x < 48)
	_art.call(&"outline", image, _color("bark", 0))
	return image


## Two storeys, two gables.
func _manor() -> Image:
	var image: Image = _blank(&"manor")
	_harbor.call(&"_chimney", image, 74, 3, 34)
	_harbor.call(&"_chimney", image, 12, 9, 34)
	_logs(image, Rect2i(7, 74, 82, 37))
	_logs(image, Rect2i(5, 46, 86, 30), false)
	_box(image, 5, 74, 86, 3, _color("bark", 2))
	_box(image, 5, 74, 86, 1, _color("bark", 5))
	_roof(image, Rect2i(16, 14, 64, 2), 50, 13, "slate")
	for x: int in [19, 57]:
		_logs(image, Rect2i(x, 30, 20, 16), false)
		_box(image, x, 42, 20, 6, _color("bark", 3))
		_harbor.call(&"_window_small", image, x + 7, 37)
		_roof(image, Rect2i(x + 6, 21, 8, 2), 33, 7, "slate")
	for x: int in [17, 44, 71]:
		_window(image, x, 57, x != 44)
	_door(image, 48, 110)
	_porch(image, 48, 84, 110)
	for x: int in [16, 71]:
		_window(image, x, 89, x > 48)
	_art.call(&"outline", image, _color("bark", 0))
	return image


## A small roof on two posts over the door at `x`.
func _porch(image: Image, x: int, top: int, foot: int) -> void:
	for post: int in [x - 19, x + 17]:
		_box(image, post, top, 3, foot - top, _color("bark", 4))
		_box(image, post + 2, top, 1, foot - top, _color("bark", 2))
	_roof(image, Rect2i(x - 15, top - 6, 30, 2), top + 4, 6, "slate")


# --- Floors and walls ----------------------------------------------------------------------


func _paint_tiles() -> void:
	for i: int in 3:
		_tile([&"planks_a", &"planks_b", &"planks_c"][i], _planks(i))
	for i: int in 2:
		_tile([&"slabs_a", &"slabs_b"][i], _slabs(i))
	for x: int in TILE:
		_plaster_column(x)
	_stone_wall()
	var dark: Image = _canvas(Vector2i(TILE, TILE))
	dark.fill(INK)
	_tile(&"void", dark)
	var mat: Image = _planks(0)
	_box(mat, 1, 3, 14, 10, _color("brick", 2))
	_box(mat, 2, 4, 12, 8, _color("brick", 4))
	for x: int in range(3, 13, 2):
		_box(mat, x, 5, 1, 6, _color("brick", 3))
	_tile(&"mat", mat)


func _tile(name: StringName, image: Image) -> void:
	_sheet.blit_rect(image, Rect2i(0, 0, TILE, TILE), Sheet.tile(name) * TILE)


func _planks(variant: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for y: int in TILE:
		var board: int = y / 4
		for x: int in TILE:
			var step: int = 4 if (board + variant) % 3 != 1 else 3
			if y % 4 == 3:
				step = 2
			elif x == posmod(board * 7 + variant * 5, 16):
				step = 2
			elif posmod(x * 3 + board * 13 + variant * 7, 19) == 0 and y % 4 == 1:
				step -= 1
			_box(image, x, y, 1, 1, _color("bark", step).lerp(_color("bark", 3), 0.3))
	return image


func _slabs(variant: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for y: int in TILE:
		for x: int in TILE:
			var shift: int = 4 if (y / 8) % 2 == 1 else 0
			var joint: bool = y % 8 == 7 or posmod(x + shift, 8) == 7
			var stone: int = (x + shift) / 8 + (y / 8) * 2 + variant * 3
			var step: int = 3 if stone % 3 == 0 else 4
			if joint:
				step = 2
			elif y % 8 == 0 and step < 4:
				step += 1
			_box(image, x, y, 1, 1, _color("rock", step))
	return image


## Plaster over a wooden wainscot: column `x` of both wall tiles.
func _plaster_column(x: int) -> void:
	var top: Vector2i = Sheet.tile(&"plaster_top") * TILE
	var foot: Vector2i = Sheet.tile(&"plaster_foot") * TILE
	for y: int in TILE:
		var step: int = 4 if posmod(x * 5 + y * 3, 17) != 0 else 3
		if y < 3:
			step = 2
		_sheet.set_pixel(top.x + x, top.y + y, _color("plaster", step))
		var value: Color = _color("bark", 2 if x % 8 == 7 else (4 if x % 8 == 0 else 3))
		if y == 0:
			value = _color("bark", 5)
		elif y == 1 or y == 14:
			value = _color("bark", 2)
		elif y == 15:
			value = _color("bark", 1)
		_sheet.set_pixel(foot.x + x, foot.y + y, value)


func _stone_wall() -> void:
	for name: StringName in [&"stone_top", &"stone_foot"]:
		var at: Vector2i = Sheet.tile(name) * TILE
		for y: int in TILE:
			for x: int in TILE:
				var row: int = y / 5
				var joint: bool = y % 5 == 4 or posmod(x + row * 5, 8) == 0
				var step: int = 2 if joint else (4 if y % 5 == 0 else 3)
				if name == &"stone_top" and y < 3:
					step = 1
				if name == &"stone_foot" and y == 15:
					step = 1
				_sheet.set_pixel(at.x + x, at.y + y, _color("cliff", step))


# --- On the plot ---------------------------------------------------------------------------


func _paint_plot() -> void:
	for name: StringName in [&"sign_sale", &"sign_own"]:
		var image: Image = _blank(name)
		_solid(image, 7, 10, 3, 13, "bark", 3)
		_solid(image, 1, 2, 14, 10, "bark", 4)
		if name == &"sign_sale":
			# A coin.
			_box(image, 6, 4, 4, 6, BRASS)
			_box(image, 5, 5, 6, 4, BRASS)
			_box(image, 6, 5, 1, 3, Color("ffe9a0"))
		else:
			# A roof and a wall.
			for i: int in 4:
				_box(image, 7 - i, 4 + i, 2 + i * 2, 1, _color("brick", 3))
			_box(image, 5, 8, 6, 3, LINEN)
			_box(image, 7, 9, 2, 2, _color("bark", 1))
		_put_lined(name, image)
	var stake: Image = _blank(&"stake")
	_solid(stake, 7, 9, 3, 13, "bark", 4)
	_box(stake, 9, 9, 5, 2, _color("brick", 4))
	_box(stake, 9, 11, 4, 2, _color("brick", 3))
	_put_lined(&"stake", stake)


# --- What the rooms come with ------------------------------------------------------------------


func _paint_fixtures() -> void:
	var bed: Image = _blank(&"bed")
	_solid(bed, 2, 2, 28, 12, "bark", 4)
	_box(bed, 4, 8, 24, 28, LINEN.darkened(0.12))
	_box(bed, 6, 9, 9, 6, Color.WHITE)
	_box(bed, 17, 9, 9, 6, Color.WHITE)
	_box(bed, 6, 14, 20, 1, LINEN.darkened(0.3))
	_box(bed, 3, 17, 26, 19, _color("teal", 3))
	_box(bed, 3, 17, 26, 3, _color("teal", 5))
	for y: int in range(22, 35, 5):
		_box(bed, 3, y, 26, 1, _color("teal", 2))
	for x: int in range(8, 28, 6):
		_box(bed, x, 20, 1, 16, _color("teal", 2))
	_solid(bed, 2, 35, 28, 4, "bark", 3)
	_put_lined(&"bed", bed)
	var desk: Image = _blank(&"desk")
	for x: int in [3, 26]:
		_solid(desk, x, 20, 3, 11, "bark", 2)
	_solid(desk, 1, 10, 30, 11, "bark", 4)
	_box(desk, 1, 21, 30, 3, _color("bark", 2))
	# Plans, a ruler, an ink pot.
	_box(desk, 5, 11, 15, 8, Color("bcd6e6"))
	_box(desk, 7, 13, 8, 4, Color("3c5c96"))
	_box(desk, 8, 14, 6, 2, Color("bcd6e6"))
	_box(desk, 10, 12, 1, 6, Color("3c5c96"))
	_box(desk, 22, 12, 1, 7, BRASS)
	_box(desk, 25, 11, 3, 4, INK)
	_box(desk, 27, 6, 1, 6, LINEN)
	_put_lined(&"desk", desk)
	_put_lined(&"hearth", _hearth(), "rock")
	_put_lined(&"shelves", _shelves())
	var frame: Image = _blank(&"frame")
	_solid(frame, 1, 1, 30, 30, "bark", 4)
	_box(frame, 3, 3, 26, 26, _color("bark", 1))
	_box(frame, 4, 4, 24, 24, _color("brick", 1))
	for corner: Vector2i in [Vector2i(2, 2), Vector2i(28, 2), Vector2i(2, 28), Vector2i(28, 28)]:
		_box(frame, corner.x, corner.y, 2, 2, BRASS)
	_put_lined(&"frame", frame)
	for name: StringName in [&"window", &"window_night"]:
		var night: bool = name == &"window_night"
		var image: Image = _blank(name)
		_solid(image, 1, 2, 14, 19, "bark", 4)
		_box(image, 3, 4, 10, 14, Color("27305c") if night else Color("8ec5e8"))
		_box(image, 3, 4, 10, 5, Color("1d2347") if night else Color("bfe3f2"))
		if night:
			_box(image, 5, 6, 1, 1, Color.WHITE)
			_box(image, 10, 8, 1, 1, Color.WHITE)
		_box(image, 8, 4, 1, 14, _color("bark", 3))
		_box(image, 3, 11, 10, 1, _color("bark", 3))
		_box(image, 0, 19, 16, 2, _color("bark", 5))
		_put_lined(name, image)


## A stone hearth with a pot over the fire (the flames are drawn in the game).
func _hearth() -> Image:
	var image: Image = _blank(&"hearth")
	for y: int in range(1, 47):
		var inset: int = 0 if y > 16 else 7
		for x: int in range(2 + inset, 46 - inset):
			var row: int = y / 5
			var joint: bool = y % 5 == 4 or posmod(x + row * 5, 9) == 0
			var step: int = 2 if joint else (4 if x < 28 else 3)
			_box(image, x, y, 1, 1, _color("rock", step))
	_box(image, 1, 16, 46, 4, _color("bark", 4))
	_box(image, 1, 16, 46, 1, _color("bark", 5))
	_box(image, 1, 19, 46, 1, _color("bark", 2))
	_box(image, 11, 24, 26, 21, INK)
	_box(image, 13, 22, 22, 2, INK)
	_box(image, 13, 41, 22, 4, _color("bark", 2))
	_box(image, 14, 40, 20, 2, _color("bark", 3))
	for x: int in [16, 22, 29]:
		_box(image, x, 41, 3, 2, EMBER)
	_box(image, 23, 23, 1, 5, _color("rock", 1))
	_box(image, 18, 28, 12, 7, _color("rock", 1))
	_box(image, 17, 27, 14, 2, _color("rock", 3))
	_box(image, 19, 30, 2, 3, _color("rock", 2))
	# On the mantel: a jug and two bowls.
	_box(image, 6, 11, 4, 5, _color("brick", 4))
	_box(image, 37, 13, 6, 3, _color("teal", 4))
	return image


func _shelves() -> Image:
	var image: Image = _blank(&"shelves")
	_solid(image, 1, 1, 30, 38, "bark", 3)
	for row: int in 3:
		var y: int = 3 + row * 12
		_box(image, 3, y, 26, 10, _color("bark", 1))
		_box(image, 3, y + 10, 26, 1, _color("bark", 5))
	_solid(image, 4, 6, 9, 7, "bark", 4)
	_box(image, 15, 7, 5, 6, _color("brick", 3))
	_box(image, 16, 6, 3, 1, LINEN)
	_box(image, 22, 8, 6, 5, _color("palm", 4))
	for i: int in 3:
		_box(image, 5 + i * 5, 18, 4, 7, [LINEN, _color("palm", 4), _color("teal", 4)][i])
	_solid(image, 20, 17, 8, 8, "bark", 4)
	_box(image, 4, 28, 11, 9, _color("palm", 3))
	_box(image, 7, 28, 5, 1, _color("bark", 1))
	_solid(image, 18, 29, 10, 8, "rock", 3)
	return image


# --- Furniture --------------------------------------------------------------------------------


func _paint_furniture() -> void:
	var table: Image = _blank(&"table")
	for x: int in [4, 25]:
		_solid(table, x, 18, 3, 9, "bark", 2)
	_solid(table, 1, 6, 30, 13, "bark", 4)
	_box(table, 1, 19, 30, 2, _color("bark", 2))
	_box(table, 12, 9, 8, 5, _color("rock", 5))
	_box(table, 13, 8, 3, 3, Color("d0483f"))
	_box(table, 16, 9, 3, 2, Color("8db84a"))
	_put_lined(&"table", table)
	var chair: Image = _blank(&"chair")
	_solid(chair, 3, 1, 10, 12, "bark", 4)
	_box(chair, 5, 4, 6, 6, _color("bark", 2))
	_box(chair, 7, 4, 2, 6, _color("bark", 4))
	_solid(chair, 2, 12, 12, 5, "bark", 5)
	for x: int in [3, 11]:
		_box(chair, x, 17, 2, 6, _color("bark", 2))
	_put_lined(&"chair", chair)
	var arm: Image = _blank(&"armchair")
	_solid(arm, 4, 1, 16, 14, "brick", 3)
	_solid(arm, 1, 9, 5, 12, "brick", 3)
	_solid(arm, 18, 9, 5, 12, "brick", 3)
	_solid(arm, 6, 13, 12, 6, "brick", 4)
	_box(arm, 6, 19, 12, 2, _color("brick", 1))
	for at: Vector2i in [Vector2i(8, 5), Vector2i(12, 5), Vector2i(15, 5), Vector2i(10, 9)]:
		_box(arm, at.x, at.y, 1, 1, BRASS)
	_box(arm, 2, 21, 3, 2, _color("bark", 2))
	_box(arm, 19, 21, 3, 2, _color("bark", 2))
	_put_lined(&"armchair", arm)
	_put(&"rug_red", _rug(&"rug_red", "brick", BRASS))
	_put(&"rug_blue", _rug(&"rug_blue", "teal", LINEN))
	_put_lined(&"bookshelf", _bookshelf())
	var fern: Image = _blank(&"potted_fern")
	_solid(fern, 4, 21, 9, 10, "brick", 3)
	_box(fern, 3, 20, 11, 3, _color("brick", 5))
	for i: int in 7:
		var lean: float = (i - 3) * 0.32
		for step: int in 15:
			var bend: float = lean * step + lean * step * step * 0.03
			var at: Vector2i = Vector2i(roundi(8.0 + bend), 20 - step + absi(i - 3) * step / 8)
			_box(fern, at.x, at.y, 2, 1, _color("leaf", 5 if (step + i) % 3 == 0 else 3))
	_put_lined(&"potted_fern", fern, "leaf")
	var barrel: Image = _blank(&"cider_barrel")
	_solid(barrel, 2, 3, 12, 20, "bark", 4)
	_box(barrel, 1, 7, 14, 12, _color("bark", 4))
	for x: int in [5, 9, 13]:
		_box(barrel, x, 4, 1, 18, _color("bark", 2))
	for y: int in [6, 18]:
		_box(barrel, 1, y, 14, 2, _color("rock", 3))
	_box(barrel, 7, 13, 3, 2, BRASS)
	_box(barrel, 3, 1, 10, 4, _color("bark", 5))
	_put_lined(&"cider_barrel", barrel)
	var lamp: Image = _blank(&"floor_lamp")
	_solid(lamp, 4, 35, 8, 4, "rock", 2)
	_box(lamp, 7, 15, 2, 21, BRASS.darkened(0.25))
	_box(lamp, 7, 15, 1, 21, BRASS)
	for y: int in range(3, 15):
		var half: int = 3 + (y - 3) / 3
		_box(lamp, 8 - half, y, half * 2, 1, GLOW if y < 12 else Color("ffe9a8"))
	_box(lamp, 5, 2, 6, 2, _color("brick", 4))
	_put_lined(&"floor_lamp", lamp)
	_put_lined(&"weapon_rack", _rack())
	_put_lined(&"fish_tank", _tank())
	_put_lined(&"tall_clock", _clock())


func _rug(name: StringName, ramp: String, trim: Color) -> Image:
	var image: Image = _blank(name)
	var size: Vector2i = image.get_size()
	_box(image, 1, 3, size.x - 2, size.y - 6, _color(ramp, 3))
	_box(image, 3, 5, size.x - 6, size.y - 10, trim)
	_box(image, 4, 6, size.x - 8, size.y - 12, _color(ramp, 2))
	var middle: Vector2i = size / 2
	for y: int in range(7, size.y - 7):
		for x: int in range(5, size.x - 5):
			var far: int = absi(x - middle.x) / 2 + absi(y - middle.y)
			if far == 8 or far == 3:
				_box(image, x, y, 1, 1, trim)
			elif far < 3:
				_box(image, x, y, 1, 1, _color(ramp, 5))
			elif far < 8:
				_box(image, x, y, 1, 1, _color(ramp, 4))
	# Fringes.
	for x: int in range(2, size.x - 2, 2):
		_box(image, x, 2, 1, 1, LINEN)
		_box(image, x, size.y - 3, 1, 1, LINEN)
	return image


func _bookshelf() -> Image:
	var image: Image = _blank(&"bookshelf")
	_solid(image, 1, 1, 30, 38, "bark", 4)
	for row: int in 3:
		var y: int = 4 + row * 11
		_box(image, 3, y, 26, 9, _color("bark", 1))
		var x: int = 4
		var i: int = row * 2
		while x < 27:
			var wide: int = 2 + (i * 5 + row) % 3
			var tall: int = 6 + (i * 3) % 3
			if (i + row) % 7 != 6:
				var tone: Color = BOOKS[(i * 2 + row) % BOOKS.size()]
				var fits: int = mini(wide, 28 - x)
				_box(image, x, y + 9 - tall, fits, tall, tone)
				_box(image, x, y + 9 - tall, 1, tall, tone.lightened(0.25))
			x += wide + 1
			i += 1
	_box(image, 1, 36, 30, 3, _color("bark", 2))
	return image


func _rack() -> Image:
	var image: Image = _blank(&"weapon_rack")
	for x: int in [2, 27]:
		_solid(image, x, 6, 3, 25, "bark", 3)
	_solid(image, 1, 25, 30, 4, "bark", 4)
	# A sword, an axe, a spear.
	_box(image, 8, 3, 2, 16, _color("rock", 5))
	_box(image, 9, 3, 1, 16, _color("rock", 4))
	_box(image, 6, 18, 6, 2, BRASS)
	_box(image, 8, 20, 2, 6, _color("bark", 2))
	_box(image, 15, 5, 2, 21, _color("bark", 5))
	_box(image, 17, 5, 4, 7, _color("rock", 4))
	_box(image, 20, 4, 2, 9, _color("rock", 5))
	_box(image, 24, 7, 1, 19, _color("palm", 4))
	_box(image, 23, 2, 3, 5, _color("rock", 5))
	_solid(image, 1, 13, 30, 3, "bark", 4)
	return image


func _tank() -> Image:
	var image: Image = _blank(&"fish_tank")
	_solid(image, 2, 21, 28, 10, "bark", 3)
	_box(image, 1, 5, 30, 17, _color("rock", 2))
	_box(image, 2, 6, 28, 15, Color("3f86c4"))
	_box(image, 2, 6, 28, 3, Color("8fd3ea"))
	_box(image, 2, 18, 28, 3, _color("palm", 4))
	for x: int in [6, 24]:
		_box(image, x, 11, 1, 8, _color("leaf", 4))
		_box(image, x + 1, 13, 1, 6, _color("leaf", 3))
	for at: Vector2i in [Vector2i(10, 11), Vector2i(18, 14)]:
		_box(image, at.x, at.y, 5, 3, EMBER)
		_box(image, at.x + 5, at.y - 1, 2, 5, Color("ffc06a"))
		_box(image, at.x + 1, at.y, 1, 1, INK)
	return image


func _clock() -> Image:
	var image: Image = _blank(&"tall_clock")
	_solid(image, 2, 2, 12, 14, "bark", 4)
	_solid(image, 4, 15, 8, 18, "bark", 3)
	_solid(image, 2, 32, 12, 7, "bark", 4)
	_box(image, 4, 4, 8, 9, LINEN)
	_box(image, 8, 5, 1, 4, INK)
	_box(image, 8, 8, 3, 1, INK)
	_box(image, 6, 17, 4, 13, INK)
	_box(image, 8, 17, 1, 8, BRASS)
	_box(image, 7, 24, 3, 3, BRASS)
	return image
