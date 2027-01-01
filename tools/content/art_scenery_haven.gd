extends RefCounted
## Haven's part of the scenery sheet (see art_scenery.gd for the style): the oldest town,
## a meadow town behind a wall. Whitewashed cottages in a timber frame and old fieldstone
## ones, both under deep straw thatch with flowers at the windows; a market stall with a
## green awning and the well in the square. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const HOUSE: Vector2i = Vector2i(80, 80)
const STALL: Vector2i = Vector2i(48, 48)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("2c2440")
const PETALS: Array[Color] = [Color("f07a8c"), Color("ffe08a"), Color("f4f0ff"), Color("b48ae8")]
const SHUTTER: Color = Color("4f8a3a")
const WATER: Color = Color("3f86c4")

var _art: Object
var _props: Object
## art_scenery_amber.gd, for its stall.
var _amber: Object
## art_scenery_harbor.gd, for its doors, windows and chimneys.
var _harbor: Object
## art_scenery_maw.gd, for its thatch.
var _maw: Object


func _init(art: Object, props: Object, amber: Object, harbor: Object, maw: Object) -> void:
	_art = art
	_props = props
	_amber = amber
	_harbor = harbor
	_maw = maw


func paint(sheet: Image) -> void:
	_put(sheet, "house_haven", _cottage())
	_put(sheet, "house_haven_stone", _stone_cottage())
	_put(sheet, "stall_haven", _amber.call(&"_stall", Color("efe2b8"), SHUTTER))
	_put(sheet, "well_haven", _well())


# --- Shorthands ----------------------------------------------------------------------


func _put(sheet: Image, name: String, image: Image) -> void:
	var at: Vector2i = Sheet.slot(StringName(name)) * TILE
	sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), at)


func _canvas(size: Vector2i) -> Image:
	return Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)


func _color(ramp: String, step: int) -> Color:
	return _art.call(&"color", ramp, step)


func _dot(image: Image, x: int, y: int, value: Color) -> void:
	_art.call(&"dot", image, x, y, value)


func _outline(image: Image, value: Color) -> void:
	_art.call(&"outline", image, value)


func _block(image: Image, rect: Rect2i, value: Color) -> void:
	_props.call(&"_block", image, rect, value)


# --- Houses --------------------------------------------------------------------------


## A whitewashed cottage in a timber frame, a deep thatch and a box of flowers under
## each window.
func _cottage() -> Image:
	var image: Image = _canvas(HOUSE)
	_harbor.call(&"_chimney", image, 54, 6, 30)
	_harbor.call(&"_wall", image, Rect2i(9, 44, 62, 35), [9, 27, 51, 68] as Array[int])
	_maw.call(&"_thatch", image, 10, 47, 13.0, 37.0)
	_harbor.call(&"_door", image, 40, 78, _color("bark", 3))
	for x: int in [15, 57]:
		_harbor.call(&"_window", image, x, 55, SHUTTER, x > 40)
		_flower_box(image, x - 2, 66)
	_outline(image, _color("bark", 0))
	return image


## A fieldstone cottage, older than the wall: round stones in lime, a low door to one
## side, one window and a bench of firewood.
func _stone_cottage() -> Image:
	var image: Image = _canvas(HOUSE)
	_harbor.call(&"_chimney", image, 17, 8, 30)
	for y: int in range(44, 79):
		for x: int in range(9, 72):
			_dot(image, x, y, _fieldstone(x, y))
	_block(image, Rect2i(9, 44, 63, 3), _color("rock", 1))
	_maw.call(&"_thatch", image, 12, 47, 14.0, 37.0)
	_harbor.call(&"_door", image, 54, 78, Color("7c3f2c"))
	_harbor.call(&"_window", image, 22, 56, SHUTTER, true)
	_flower_box(image, 20, 67)
	# Split logs stacked under the eaves.
	for row: int in 2:
		for i: int in 4 - row:
			var at: Vector2i = Vector2i(14 + i * 6 + row * 3, 73 - row * 5)
			_block(image, Rect2i(at, Vector2i(6, 5)), _color("bark", 2))
			_block(image, Rect2i(at + Vector2i(1, 1), Vector2i(4, 3)), _color("bark", 4))
			_block(image, Rect2i(at + Vector2i(1, 1), Vector2i(2, 1)), _color("bark", 5))
			_dot(image, at.x + 3, at.y + 2, _color("bark", 3))
	_outline(image, _color("bark", 0))
	return image


## The tone of a fieldstone wall at (x, y): stones of rough rows, lime between.
func _fieldstone(x: int, y: int) -> Color:
	var row: int = (y - 44) / 6
	var shift: int = (row % 2) * 5 + posmod(row * 7, 3)
	var across: int = posmod(x + shift, 10)
	var down: int = (y - 44) % 6
	if down == 5 or across == 0:
		return _color("chalk", 2)
	var step: int = 4 if across < 5 and down < 3 else 3
	if x > 58:
		step -= 1
	if y < 48:
		step -= 1
	if posmod(row * 13 + (x + shift) / 10 * 7, 9) == 0:
		return _color("mossrock", step)
	return _color("rock", step)


## A planter of earth and mixed petals under a window.
func _flower_box(image: Image, x: int, y: int) -> void:
	_block(image, Rect2i(x, y, 14, 4), _color("bark", 3))
	_block(image, Rect2i(x, y, 14, 1), _color("bark", 4))
	for i: int in 7:
		var at: Vector2i = Vector2i(x + 1 + i * 2, y - 1 - i % 2)
		_dot(image, at.x, at.y + 1, _color("leaf", 3))
		_dot(image, at.x, at.y, PETALS[i % PETALS.size()])


# --- The square ----------------------------------------------------------------------


## The town well: a ring of stone, two posts, a little thatch, the crank and a bucket.
func _well() -> Image:
	var image: Image = _canvas(STALL)
	for y: int in range(26, 47):
		for x: int in 48:
			var outer: Vector2 = Vector2((x - 23.5) / 17.0, (y - 37.0) / 9.0)
			var rim: Vector2 = Vector2((x - 23.5) / 17.0, (y - 32.0) / 6.5)
			var hole: Vector2 = Vector2((x - 23.5) / 12.5, (y - 32.0) / 4.0)
			if hole.length() < 1.0:
				var deep: bool = y < 31
				_dot(image, x, y, NIGHT if deep else WATER.darkened(0.35))
			elif rim.length() < 1.0:
				_dot(image, x, y, _color("rock", 5 if x < 26 else 4))
			elif outer.length() < 1.0 and y > 32:
				var joint: bool = posmod(x + (y / 4) * 5, 9) == 0 or y % 4 == 0
				_dot(image, x, y, _color("rock", 2 if joint else (4 if x < 22 else 3)))
	for x: int in [7, 38]:
		_block(image, Rect2i(x, 10, 3, 24), _color("bark", 3))
		_block(image, Rect2i(x, 10, 1, 24), _color("bark", 4))
	# The crank across the posts, its rope and the bucket.
	_block(image, Rect2i(8, 18, 33, 2), _color("bark", 2))
	_block(image, Rect2i(41, 17, 2, 6), _color("bark", 4))
	_block(image, Rect2i(23, 20, 1, 7), _color("birchbark", 3))
	_block(image, Rect2i(20, 26, 7, 5), _color("bark", 3))
	_block(image, Rect2i(20, 26, 7, 1), _color("rock", 4))
	_block(image, Rect2i(21, 27, 5, 1), WATER)
	# The little roof, thatched like the houses.
	for y: int in range(1, 13):
		var half: float = lerpf(4.0, 22.0, y / 12.0)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var band: bool = posmod(y + absi(x - 24) / 3, 4) == 3
			var step: int = (4 if x < 24 else 3) - (1 if band else 0)
			_dot(image, x, y, _color("thatch", step))
	_block(image, Rect2i(2, 12, 45, 1), _color("thatch", 1))
	_outline(image, _color("bark", 0))
	return image
