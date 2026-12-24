extends RefCounted
## Midwater's part of the scenery sheet (see art_scenery.gd for the style): plastered
## timber houses under steep shingle roofs, the inn, the lighthouse, a fountain, street
## lamps and two more ships. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const HOUSE: Vector2i = Vector2i(80, 80)
const SHADE: Color = Color(0.07, 0.06, 0.14)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("2c2440")

var _art: Object
var _props: Object
## art_scenery_amber.gd, for its ship.
var _amber: Object


func _init(art: Object, props: Object, amber: Object) -> void:
	_art = art
	_props = props
	_amber = amber


func paint(sheet: Image) -> void:
	_put(sheet, "house_slate", _house("slate", 22, false))
	_put(sheet, "house_teal", _house("teal", 54, true))
	_put(sheet, "house_brick", _house("brick", 38, false))
	_put(sheet, "inn", _inn())
	_put(sheet, "lighthouse", _lighthouse())
	_put(sheet, "fountain", _fountain())
	_put(sheet, "street_lamp", _lamp())
	_put(sheet, "ship_moon", _amber.call(&"ship", Color("3c5c96"), Color("2b4274"), &"moon"))
	_put(sheet, "ship_wave", _amber.call(&"ship", Color("4f9a86"), Color("387566"), &"wave"))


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


# --- Houses ----------------------------------------------------------------------------


## A plastered wall in a timber frame on a course of stone.
func _wall(image: Image, rect: Rect2i, posts: Array[int]) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var u: float = (x - rect.position.x) / float(rect.size.x)
			var step: int = 5 if u < 0.6 else 4
			if y - rect.position.y < 4:
				step -= 2  # under the eaves
			_dot(image, x, y, _color("plaster", step))
	for x: int in posts:
		_block(image, Rect2i(x, rect.position.y, 3, rect.size.y), _color("bark", 3))
		_block(image, Rect2i(x, rect.position.y, 1, rect.size.y), _color("bark", 4))
	_block(image, Rect2i(rect.position, Vector2i(rect.size.x, 2)), _color("bark", 1))
	for y: int in range(rect.end.y - 7, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var row: int = (rect.end.y - 1 - y) / 4
			var joint: bool = posmod(x + row * 4, 8) == 0 or posmod(rect.end.y - 1 - y, 4) == 3
			_dot(image, x, y, _color("rock", 2 if joint else 4 - row))


## A shingle roof seen from the front: `top` is its ridge, `foot` its eaves; it is
## `slope` px wider at the eaves. Every shingle is a small rounded tongue.
func _roof(image: Image, top: Rect2i, foot: int, slope: int, ramp: String) -> void:
	var tall: int = foot - top.position.y
	for y: int in range(top.position.y, foot):
		var t: float = (y - top.position.y) / float(tall)
		var grow: int = roundi(slope * t)
		var row: int = (y - top.position.y) / 5
		var down: int = (y - top.position.y) % 5
		for x: int in range(top.position.x - grow, top.end.x + grow):
			var u: float = (x - top.position.x + grow) / float(top.size.x + 2 * grow)
			var step: int = 4 if u < 0.45 else 3
			var across: int = posmod(x + (row % 2) * 4, 8)
			if down == 4 or (down == 3 and across in [0, 7]):
				step -= 2
			elif across == 0:
				step -= 1
			elif down == 0 and across in [2, 3]:
				step += 1
			if posmod(row * 7 + (x + (row % 2) * 4) / 8 * 5, 11) == 0:
				step -= 1
			_dot(image, x, y, _color(ramp, clampi(step, 1, 5)))
	_block(
		image, Rect2i(top.position.x - 1, top.position.y - 2, top.size.x + 2, 3), _color(ramp, 5)
	)
	_block(image, Rect2i(top.position.x - 1, top.position.y, top.size.x + 2, 1), _color(ramp, 2))
	_block(
		image, Rect2i(top.position.x - slope, foot, top.size.x + 2 * slope, 2), _color("bark", 2)
	)


## A plank door in a stone frame, two steps up.
func _door(image: Image, x: int, foot: int, tone: Color) -> void:
	_block(image, Rect2i(x - 7, foot - 18, 15, 19), _color("rock", 3))
	_block(image, Rect2i(x - 7, foot - 18, 15, 2), _color("rock", 5))
	_block(image, Rect2i(x - 5, foot - 16, 11, 17), tone)
	_block(image, Rect2i(x - 5, foot - 16, 11, 1), tone.darkened(0.45))
	for dx: int in [-2, 1, 4]:
		_block(image, Rect2i(x + dx, foot - 15, 1, 15), tone.darkened(0.25))
	_dot(image, x + 3, foot - 7, Color("ffd45e"))
	_block(image, Rect2i(x - 8, foot - 1, 17, 2), _color("rock", 4))


## A window with panes and shutters; `lit` by a lamp inside.
func _window(image: Image, x: int, y: int, shutter: Color, lit: bool) -> void:
	_block(image, Rect2i(x - 1, y - 1, 10, 11), _color("bark", 2))
	_block(image, Rect2i(x, y, 8, 9), GLOW if lit else Color("5f86b0"))
	_block(image, Rect2i(x, y, 8, 2), Color("f0a040") if lit else Color("38527e"))
	_block(image, Rect2i(x + 4, y, 1, 9), _color("bark", 2))
	_block(image, Rect2i(x, y + 4, 8, 1), _color("bark", 2))
	for at: int in [x - 5, x + 9]:
		_block(image, Rect2i(at, y - 1, 4, 11), shutter)
		for line: int in range(y + 1, y + 10, 3):
			_block(image, Rect2i(at, line, 4, 1), shutter.darkened(0.25))
	_block(image, Rect2i(x - 2, y + 10, 12, 2), _color("bark", 4))


func _chimney(image: Image, x: int, top: int, foot: int) -> void:
	for y: int in range(top, foot):
		for dx: int in 9:
			var joint: bool = (y - top) % 4 == 3 or posmod(dx + ((y - top) / 4) * 3, 6) == 0
			_dot(image, x + dx, y, _color("rock", 2 if joint else (4 if dx < 5 else 3)))
	_block(image, Rect2i(x - 1, top, 11, 3), _color("rock", 5))
	_block(image, Rect2i(x + 1, top, 7, 1), NIGHT)


func _house(ramp: String, door: int, flowers: bool) -> Image:
	var image: Image = _canvas(HOUSE)
	var shutter: Color = _color(ramp, 3)
	_chimney(image, 54, 4, 24)
	_wall(image, Rect2i(7, 42, 66, 37), [7, 45 if flowers else (39 if door != 38 else 26), 70])
	_roof(image, Rect2i(16, 12, 48, 2), 44, 13, ramp)
	# A dormer looks out of the roof.
	_wall(image, Rect2i(31, 25, 18, 13), [])
	_block(image, Rect2i(31, 31, 18, 7), _color("plaster", 5))
	_window_small(image, 37, 28)
	_roof(image, Rect2i(35, 18, 10, 2), 27, 5, ramp)
	_door(image, door, 78, _color("bark", 3))
	for x: int in [13, 32] if flowers else [15, 31, 51]:
		if absi(x + 4 - door) > 16:
			_window(image, x if door != 38 else (x - 1 if x < 30 else x + 3), 54, shutter, x > 40)
			if flowers:
				for i: int in 5:
					var at: Vector2i = Vector2i(x - 1 + i * 2, 63 - i % 2)
					_dot(image, at.x, at.y, Color("f07a8c") if i % 2 == 0 else Color("ffe08a"))
	_outline(image, _color("bark", 0))
	return image


func _window_small(image: Image, x: int, y: int) -> void:
	_block(image, Rect2i(x - 1, y - 1, 8, 9), _color("bark", 2))
	_block(image, Rect2i(x, y, 6, 7), GLOW)
	_block(image, Rect2i(x + 3, y, 1, 7), _color("bark", 2))
	_block(image, Rect2i(x, y + 3, 6, 1), _color("bark", 2))


## The Whale's Rest: two storeys, a sign and a lamp by the door.
func _inn() -> Image:
	var image: Image = _canvas(Vector2i(112, 112))
	_chimney(image, 20, 3, 26)
	_chimney(image, 82, 6, 26)
	_wall(image, Rect2i(9, 76, 94, 35), [9, 34, 75, 100])
	_wall(image, Rect2i(6, 47, 100, 30), [6, 28, 54, 80, 103])
	_block(image, Rect2i(6, 70, 100, 8), _color("bark", 3))
	_block(image, Rect2i(6, 70, 100, 1), _color("bark", 5))
	_block(image, Rect2i(9, 78, 94, 3), Color(SHADE, 0.3))
	_roof(image, Rect2i(18, 14, 76, 2), 48, 15, "brick")
	for x: int in [13, 37, 63, 89]:
		_window(image, x, 54, _color("teal", 3), x in [37, 89])
	for x: int in [19, 84]:
		_window(image, x, 87, _color("teal", 3), true)
	_door(image, 56, 110, _color("teal", 2))
	_block(image, Rect2i(43, 80, 27, 9), _color("bark", 1))
	_block(image, Rect2i(44, 81, 25, 7), _color("bark", 4))
	# A whale on the board.
	_block(image, Rect2i(49, 83, 12, 4), Color("2f5f94"))
	_block(image, Rect2i(48, 84, 14, 2), Color("2f5f94"))
	_block(image, Rect2i(62, 82, 3, 2), Color("2f5f94"))
	_dot(image, 50, 84, Color("f7ebcf"))
	_block(image, Rect2i(51, 86, 8, 1), Color("a9d6ec"))
	for x: int in [39, 71]:
		_block(image, Rect2i(x, 92, 4, 6), GLOW)
		_block(image, Rect2i(x, 91, 4, 1), _color("bark", 1))
		_block(image, Rect2i(x, 98, 4, 1), _color("bark", 1))
	_outline(image, _color("bark", 0))
	return image


# --- The lighthouse (80×160) --------------------------------------------------------------


func _lighthouse() -> Image:
	var image: Image = _canvas(Vector2i(80, 160))
	# The tower, white with red bands, wider at its foot.
	for y: int in range(44, 152):
		var t: float = (y - 44) / 107.0
		var half: float = lerpf(13.0, 21.0, t * t * 0.4 + t * 0.6)
		var red: bool = int(t * 5.0) % 2 == 1
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			var step: int = 5 if u < -0.35 else (4 if u < 0.25 else (3 if u < 0.7 else 2))
			var bend: int = int(2.0 * sqrt(maxf(0.0, 1.0 - u * u)))
			if posmod(y - bend, 9) == 0 and posmod(x * 3 + y, 7) > 2:
				step -= 1
			_dot(image, x, y, _color("brick" if red else "plaster", clampi(step, 1, 5)))
	# Rock and steps at the foot.
	for y: int in range(148, 159):
		for x: int in range(14 - (y - 148) / 3, 67 + (y - 148) / 3):
			var joint: bool = (y - 148) % 5 == 4 or posmod(x + ((y - 148) / 5) * 6, 12) == 0
			_dot(image, x, y, _color("rock", 2 if joint else (5 if y < 150 else 3)))
	_door(image, 40, 158, _color("teal", 2))
	for at: Vector2i in [Vector2i(37, 62), Vector2i(43, 88), Vector2i(35, 112)]:
		_window_small(image, at.x, at.y)
	# The gallery.
	_block(image, Rect2i(21, 40, 39, 5), _color("rock", 4))
	_block(image, Rect2i(21, 40, 39, 1), _color("rock", 5))
	_block(image, Rect2i(23, 45, 35, 2), _color("rock", 2))
	# The lamp room: the light burns behind glass.
	_block(image, Rect2i(28, 21, 25, 19), Color("ffe9a8"))
	_block(image, Rect2i(34, 24, 13, 14), Color("fff8dc"))
	_block(image, Rect2i(38, 27, 5, 10), Color("ffb84a"))
	for x: int in [27, 35, 45, 53]:
		_block(image, Rect2i(x, 20, 1, 20), _color("rock", 1))
	for x: int in range(21, 61, 4):
		_block(image, Rect2i(x, 34, 1, 6), _color("rock", 1))
	_block(image, Rect2i(21, 33, 39, 1), _color("rock", 2))
	# The cap.
	for y: int in range(7, 21):
		var half: float = 17.0 * sqrt((y - 6) / 14.0)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			_dot(
				image,
				x,
				y,
				_color("teal", 5 if u < -0.5 else (4 if u < 0.0 else (3 if u < 0.6 else 2)))
			)
	_block(image, Rect2i(39, 2, 3, 6), Color("d9952b"))
	_block(image, Rect2i(38, 3, 5, 3), Color("ffd860"))
	_outline(image, _color("bark", 0))
	return image


# --- The square ----------------------------------------------------------------------------


## A round basin with a bronze fish that spits water.
func _fountain() -> Image:
	var image: Image = _canvas(Vector2i(48, 48))
	for y: int in range(18, 47):
		for x: int in 48:
			var wall: Vector2 = Vector2((x - 23.5) / 21.5, (y - 34.0) / 11.0)
			var rim: Vector2 = Vector2((x - 23.5) / 21.5, (y - 30.0) / 11.0)
			var pool: Vector2 = Vector2((x - 23.5) / 18.0, (y - 30.0) / 8.0)
			if pool.length() < 1.0:
				var wave: bool = posmod(int(pool.length() * 12.0), 4) == 0
				_dot(image, x, y, Color("8fd3ea") if wave else Color("3f86c4"))
			elif rim.length() < 1.0:
				_dot(image, x, y, _color("rock", 5 if x < 28 else 4))
			elif wall.length() < 1.0:
				_dot(image, x, y, _color("rock", 2 if posmod(x, 9) == 0 else (3 if x < 30 else 2)))
	_block(image, Rect2i(20, 20, 8, 12), _color("rock", 4))
	_block(image, Rect2i(25, 20, 3, 12), _color("rock", 3))
	_block(image, Rect2i(17, 18, 14, 3), _color("rock", 5))
	# The fish stands on its tail.
	for y: int in range(4, 19):
		var half: float = 2.0 + 3.0 * sin(PI * (y - 3) / 15.0)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			_dot(image, x, y, Color("5fb8a4") if x < 24 else Color("3a8a84"))
	_block(image, Rect2i(18, 2, 5, 2), Color("5fb8a4"))
	_block(image, Rect2i(26, 2, 5, 2), Color("3a8a84"))
	_dot(image, 22, 14, Color("ffe9a0"))
	for i: int in 8:
		var drop: int = 17 + i * i / 5
		_dot(image, 18 - i, drop, Color("d6f2fa"))
		_dot(image, 30 + i, drop, Color("d6f2fa"))
	_outline(image, _color("rock", 0))
	return image


func _lamp() -> Image:
	var image: Image = _canvas(Vector2i(16, 48))
	_block(image, Rect2i(7, 16, 2, 29), _color("rock", 2))
	_block(image, Rect2i(7, 16, 1, 29), _color("rock", 4))
	_block(image, Rect2i(5, 43, 6, 3), _color("rock", 3))
	_block(image, Rect2i(4, 6, 8, 9), GLOW)
	_block(image, Rect2i(6, 8, 4, 6), Color("fff3c8"))
	_block(image, Rect2i(3, 4, 10, 2), _color("rock", 2))
	_block(image, Rect2i(6, 2, 4, 2), _color("rock", 3))
	_block(image, Rect2i(4, 15, 8, 2), _color("rock", 2))
	_outline(image, _color("rock", 0))
	return image
