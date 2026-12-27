extends RefCounted
## The Undertide's part of the scenery sheet (see art_scenery.gd for the style): what stands
## on a sea floor once the sea has gone up. Corals and sponges, kelp that still thinks it
## floats, masts without ships, chimneys that smoke in the dark; houses in shells and
## under turned-over hulls. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const POLE: Vector2i = Vector2i(48, 80)
const TALL: Vector2i = Vector2i(80, 112)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const DEEP: Color = Color("0c1230")
const STEEL: Array[Color] = [Color("33364c"), Color("5c6078"), Color("9298ac")]
const GOLD: Array[Color] = [Color("8c5518"), Color("d9952b"), Color("ffd860")]
const CYAN: Array[Color] = [Color("1c6c84"), Color("3bc8c8"), Color("b8fff0")]

var _art: Object
var _props: Object
## art_scenery_amber.gd, for its ship and stall.
var _amber: Object


func _init(art: Object, props: Object, amber: Object) -> void:
	_art = art
	_props = props
	_amber = amber


func paint(sheet: Image) -> void:
	for i: int in 2:
		var letter: String = ["a", "b"][i]
		_put(sheet, "coraltree_" + letter, _coral_tree(i))
		_put(sheet, "tubesponge_" + letter, _tube_sponge(i))
		_put(sheet, "kelptree_" + letter, _kelp(i))
		_put(sheet, "mastwood_" + letter, _mast(i))
		_put(sheet, "ventspire_" + letter, _vent(i))
		_put(sheet, "braincoral_" + letter, _brain_coral(i))
		_put(sheet, "giantclam_" + letter, _giant_clam(i))
		_put(sheet, "jetsam_" + letter, _jetsam(i))
		_put(sheet, "searib_" + letter, _whale_bone(i))
		_put(sheet, "glowpod_" + letter, _glow_pods(i))
	_put(sheet, "tidestone_a", _boulders([[16, 22.5, 11, 7.5]], "reefrock"))
	_put(sheet, "tidestone_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "reefrock"))
	_put(sheet, "trenchstone_a", _boulders([[15, 22, 10, 8.5]], "trenchrock"))
	_put(sheet, "trenchstone_b", _boulders([[11, 23, 8, 6.5], [22, 25.5, 6, 4]], "trenchrock"))
	_put(sheet, "lostanchor_a", _lost_anchor())
	_put(sheet, "lostcannon_a", _lost_cannon())
	_put(sheet, "netrack_a", _net_rack())
	_plants(sheet)
	_put(sheet, "house_conch", _house_conch())
	_put(sheet, "house_hull", _house_hull())
	_put(sheet, "house_bell", _house_bell())
	_put(sheet, "stall_net", _amber.call(&"_stall", Color("3b9c98"), Color("f2e6d0")))
	_put(sheet, "buoylamp", _buoy_lamp())
	_put(sheet, "great_anchor", _great_anchor())
	_put(sheet, "ship_longway", _amber.call(&"ship", Color("e8dcc0"), Color("b8a888"), &"anchor"))
	_put(sheet, "coral_organ", _coral_organ())
	_put(sheet, "old_mother", _old_mother())
	_put(sheet, "unsinkable", _unsinkable())
	_put(sheet, "standing_bow", _standing_bow())
	_put(sheet, "plumb_weight", _plumb_weight())
	_put(sheet, "the_grate", _the_grate())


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


func _filled(image: Image, x: int, y: int) -> bool:
	return _art.call(&"filled", image, x, y)


func _outline(image: Image, value: Color) -> void:
	_art.call(&"outline", image, value)


func _branch(image: Image, a: Vector2, b: Vector2, wide: float, thin: float, ramp: String) -> void:
	_art.call(&"branch", image, a, b, wide, thin, ramp)


func _block(image: Image, rect: Rect2i, value: Color) -> void:
	_props.call(&"_block", image, rect, value)


func _over(image: Image, top: Image) -> void:
	image.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)


func _boulders(rocks: Array, ramp: String) -> Image:
	return _props.call(&"_boulders", rocks, ramp, false)


## An ellipse of `ramp`, lit from the top left.
func _mound(image: Image, at: Vector2, r: Vector2, ramp: String) -> void:
	for y: int in range(floori(at.y - r.y), ceili(at.y + r.y) + 1):
		for x: int in range(floori(at.x - r.x), ceili(at.x + r.x) + 1):
			var u: Vector2 = (Vector2(x, y) - at) / r
			if u.length() > 1.0:
				continue
			var light: float = -0.5 * u.x - 0.7 * u.y + 0.15
			var step: int = 5 if light > 0.62 else (4 if light > 0.22 else 3)
			if light < -0.2:
				step = 2
			if light < -0.55:
				step = 1
			_dot(image, x, y, _color(ramp, step))


## A disc of light with a bright heart.
func _lamp(image: Image, at: Vector2, r: float, tones: Array[Color]) -> void:
	for y: int in range(floori(at.y - r), ceili(at.y + r) + 1):
		for x: int in range(floori(at.x - r), ceili(at.x + r) + 1):
			var d: float = Vector2(x, y).distance_to(at) / r
			if d <= 1.0:
				_dot(image, x, y, tones[2] if d < 0.45 else (tones[1] if d < 0.8 else tones[0]))


## Iron links hanging from `from` down to `to`.
func _chain(image: Image, from: Vector2i, to: int) -> void:
	for y: int in range(from.y, to):
		var link: int = posmod(y, 8)
		if link < 5:
			for x: int in [-2, 2] if link in [1, 2, 3] else [-1, 0, 1]:
				_dot(image, from.x + x, y, STEEL[2] if x < 0 else STEEL[1])
		else:
			_dot(image, from.x, y, STEEL[1])
			_dot(image, from.x + 1, y, STEEL[0])


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## A fan of coral: every branch forks until it runs out of ideas.
func _coral_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var ramp: String = ["coral", "sponge"][variant]
	_fork(image, Vector2(24, 61), -PI / 2.0 + 0.05, 17.0, 3.6, 4 + variant, ramp)
	_outline(image, _color(ramp, 0))
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.6), "coralsand")
	return image


func _fork(
	image: Image, from: Vector2, angle: float, reach: float, wide: float, left: int, ramp: String
) -> void:
	var to: Vector2 = from + Vector2.from_angle(angle) * reach
	to.x = clampf(to.x, 4.0, 43.0)
	to.y = maxf(to.y, 5.0)
	_branch(image, from, to, wide, wide * 0.75, ramp)
	if left <= 0:
		_block(image, Rect2i(int(to.x) - 1, int(to.y) - 1, 2, 2), _color(ramp, 5))
		return
	var turn: float = 0.42 + 0.07 * (left % 2)
	_fork(image, to, angle - turn, reach * 0.76, wide * 0.76, left - 1, ramp)
	_fork(image, to, angle + turn * 1.1, reach * 0.72, wide * 0.72, left - 1, ramp)


## Tubes, each a little full of itself.
func _tube_sponge(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var all: Array = [
		[[15, 24, 5.0], [33, 18, 5.4], [24, 9, 6.0], [10, 40, 4.0], [38, 38, 4.2], [25, 34, 4.6]],
		[[19, 15, 6.0], [32, 24, 5.4], [11, 33, 4.6], [27, 40, 4.2], [39, 42, 3.8]],
	][variant]
	var ramp: String = ["sponge", "violetcoral"][variant]
	for entry: Array in all:
		var part: Image = _canvas(TREE)
		var foot: Vector2 = Vector2(lerpf(24.0, entry[0], 0.6), 60)
		for y: int in range(entry[1], 61):
			var t: float = (y - entry[1]) / (60.0 - entry[1])
			var middle: float = lerpf(entry[0], foot.x, t * t)
			var half: float = entry[2] * (1.0 - 0.25 * t) + 0.5 * sin(y * 0.7)
			for x: int in range(ceili(middle - half), floori(middle + half) + 1):
				var u: float = (x - middle) / half
				var step: int = 5 if absf(u + 0.45) < 0.16 else (4 if u < 0.05 else 3)
				if u > 0.5:
					step = 2
				if posmod(y * 3 + x, 13) == 0:
					step -= 1
				_dot(part, x, y, _color(ramp, step))
		_mound(part, Vector2(entry[0], entry[1]), Vector2(entry[2] + 0.6, 2.4), ramp)
		for x: int in range(-int(entry[2]) + 2, int(entry[2]) - 1):
			_dot(part, entry[0] + x, entry[1], _color(ramp, 0))
		_outline(part, _color(ramp, 0))
		_over(image, part)
	return image


## Ribbons of kelp that never heard the water left. They still stand up.
func _kelp(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var all: Array = [
		[[13, 18, 0.0], [20, 5, 1.7], [28, 9, 3.1], [36, 22, 4.4]],
		[[16, 10, 0.8], [24, 16, 2.6], [32, 4, 4.0]],
	][variant]
	for entry: Array in all:
		var part: Image = _canvas(TREE)
		for y: int in range(entry[1], 61):
			var t: float = (y - entry[1]) / (60.0 - entry[1])
			var middle: float = lerpf(entry[0], 24.0, t * t * 0.7) + 2.6 * sin(y * 0.16 + entry[2])
			var half: float = 0.8 + 2.6 * sin(PI * clampf(t * 0.9 + 0.08, 0.0, 1.0))
			for x: int in range(ceili(middle - half), floori(middle + half) + 1):
				var u: float = (x - middle) / maxf(half, 0.6)
				var step: int = 1 if absf(u) < 0.16 else (4 if u < 0.0 else 3)
				_dot(part, x, y, _color("kelp", step + (1 if y < entry[1] + 6 else 0)))
			if posmod(y + entry[0], 9) == 0 and t > 0.08 and t < 0.86:  # a leaf and its bubble
				var side: int = 1 if posmod(y + entry[0], 18) == 0 else -1
				for n: int in 7:
					var leaf: Vector2i = Vector2i(int(middle + side * (half + n)), y - n / 2)
					_dot(part, leaf.x, leaf.y, _color("kelp", 4 if n < 5 else 5))
					if n < 5:
						_dot(part, leaf.x, leaf.y + 1, _color("kelp", 2))
				_block(part, Rect2i(int(middle + side * half), y, 2, 2), _color("sponge", 4))
		_outline(part, _color("kelp", 0))
		_over(image, part)
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.6), "pearlsand")
	return image


## The top of a mast. The rest of the ship is somewhere further down.
func _mast(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [3.0, -5.0][variant]
	var top: Vector2 = Vector2(24 + lean, [4.0, 13.0][variant])
	_branch(image, Vector2(24, 61), top, 3.0, 1.8, "wreckwood")
	var arms: Array = [[[20, 17.0]], [[25, 14.0], [40, 10.0]]][variant]
	for arm: Array in arms:
		var middle: float = lerpf(top.x, 24.0, (arm[0] - top.y) / (61.0 - top.y))
		var tilt: float = 2.0 + variant * 2.0
		_branch(
			image,
			Vector2(middle - arm[1], arm[0] + tilt),
			Vector2(middle + arm[1], arm[0] - tilt),
			1.2,
			1.0,
			"wreckwood"
		)
	_outline(image, _color("wreckwood", 0))
	if variant == 0:  # a rag of sail
		for x: int in range(10, 27):
			var hang: int = 13 + int(5.0 * sin(x * 0.7)) - posmod(x * 5, 7)
			for y: int in hang:
				var at: Vector2i = Vector2i(x, 23 - (x - 10) / 6 + y)
				if not _filled(image, at.x, at.y):
					_dot(image, at.x, at.y, _color("sailrag", 4 if posmod(x, 6) < 4 else 2))
	for i: int in 22:  # ropes
		var at: Vector2 = top.lerp(Vector2(40 - variant * 32, 58), i / 21.0)
		if not _filled(image, int(at.x), int(at.y)):
			_dot(image, int(at.x), int(at.y), _color("wreckwood", 1 if i % 3 > 0 else 3))
	for y: int in range(46, 60, 4):
		_dot(image, 22 + y % 3, y, _color("kelp", 3))
		_dot(image, 23 + y % 3, y + 1, _color("kelp", 4))
	_mound(image, Vector2(24, 60.5), Vector2(10, 3), "wrecksilt")
	return image


## A chimney of the deep: black glass on the outside, somebody's kitchen on the inside.
func _vent(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var shapes: Array = [
		[[24, 16, 8.0], [36, 36, 5.0]], [[20, 24, 7.0], [33, 14, 6.4], [11, 42, 4.0]]
	]
	var all: Array = shapes[variant]
	for entry: Array in all:
		var part: Image = _canvas(TREE)
		for y: int in range(entry[1], 61):
			var t: float = (y - entry[1]) / (60.0 - entry[1])
			var middle: float = lerpf(entry[0], 24.0, t * 0.35)
			var half: float = lerpf(entry[2] * 0.62, entry[2] * 1.25, t) + 1.3 * sin(y * 0.55)
			for x: int in range(ceili(middle - half), floori(middle + half) + 1):
				var u: float = (x - middle) / half
				var step: int = 4 if u < -0.45 else (3 if u < 0.2 else 2)
				if posmod(x * 2 + y * 3, 11) < 2:
					step -= 1
				_dot(part, x, y, _color("trenchrock", step))
		_outline(part, _color("trenchrock", 0))
		var rim: float = entry[2] * 0.55
		for x: int in range(-int(rim), int(rim) + 1):
			_dot(part, entry[0] + x, entry[1], Color("ffb45a"))
			_dot(part, entry[0] + x, entry[1] + 1, Color("d8502c"))
		for i: int in 9:  # a crack with the fire behind it
			var x: int = entry[0] + int(2.0 * sin(i * 1.3))
			_dot(part, x, entry[1] + 5 + i * 2, Color("ff9a4a"))
			_dot(part, x + 1, entry[1] + 6 + i * 2, Color("b83c2c"))
		_over(image, part)
		for i: int in 11:  # smoke
			var up: Vector2i = Vector2i(entry[0] + int(2.6 * sin(i * 0.8)), entry[1] - 2 - i)
			for x: int in range(-1 - i / 5, 2 + i / 5):
				if posmod(x + i, 2) == 0 and up.y > 0 and not _filled(image, up.x + x, up.y):
					_dot(image, up.x + x, up.y, Color(_color("trenchrock", 3), 0.75 - i * 0.05))
	return image


# --- Props (32×32) ------------------------------------------------------------------------


func _brain_coral(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var ramp: String = ["violetcoral", "coral"][variant]
	var r: Vector2 = [Vector2(11, 9.5), Vector2(9, 8)][variant]
	_mound(image, Vector2(16, 21), r, ramp)
	for y: int in range(10, 31):  # the thinking part
		for x: int in range(4, 29):
			var maze: float = sin(x * 0.9 + 1.8 * sin(y * 0.55)) + sin(y * 0.8 + variant)
			if maze > 0.75 and _filled(image, x, y):
				_dot(image, x, y, _color(ramp, 1 if x > 17 else 2))
	_outline(image, _color(ramp, 0))
	return image


func _giant_clam(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	for half: int in 2:
		for y: int in range(8, 28):
			for x: int in range(3, 30):
				var middle: float = 22.0 if half == 0 else 14.0
				var u: Vector2 = Vector2((x - 16) / 13.0, (y - middle) / [6.0, 6.6][half])
				var frill: float = 0.12 * sin(x * 1.25)
				if u.length() + frill * signf(-u.y if half == 1 else 0.0) > 1.0:
					continue
				if half == 1 and y > 18:
					continue
				var step: int = 5 if u.x < -0.2 else (4 if u.x < 0.5 else 3)
				if posmod(x, 5) == 0:
					step -= 2
				_dot(image, x, y, _color("shellpink", step))
	for x: int in range(5, 28):  # the soft part, and what it is keeping
		var y: int = 19 + int(1.6 * sin(x * 1.25))
		_block(image, Rect2i(x, y - 1, 1, 3), _color("violetcoral", 3 if posmod(x, 4) > 0 else 5))
	_outline(image, _color("shellpink", 0))
	if variant == 0:
		_lamp(image, Vector2(16, 17), 3.4, [Color("b8a8c8"), Color("ece4f0"), Color.WHITE])
	return image


## Somebody's cargo.
func _jetsam(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	if variant == 0:
		for box: Array in [[5, 15, 13, 13], [17, 18, 11, 10], [9, 6, 10, 9]]:
			var at: Rect2i = Rect2i(box[0], box[1], box[2], box[3])
			_block(image, at, _color("wreckwood", 4))
			_block(image, Rect2i(at.position.x, at.end.y - 2, at.size.x, 2), _color("wreckwood", 2))
			_block(image, Rect2i(at.end.x - 2, at.position.y, 2, at.size.y), _color("wreckwood", 3))
			for i: int in mini(at.size.x, at.size.y) - 2:
				_dot(image, at.position.x + 1 + i, at.position.y + 1 + i, _color("wreckwood", 2))
			_block(
				image, Rect2i(at.position.x, at.position.y, at.size.x, 1), _color("wreckwood", 5)
			)
	else:
		for barrel: Array in [[10, 20], [21, 21], [15, 11]]:
			for y: int in range(-8, 8):
				var half: float = 5.6 - absf(y) * 0.2
				for x: int in range(-int(half), int(half) + 1):
					var step: int = 5 if x < -2 else (4 if x < 2 else 2)
					var tone: Color = _color("wreckwood", step)
					if y in [-5, 4]:
						tone = STEEL[2] if x < -1 else STEEL[1]
					_dot(image, barrel[0] + x, barrel[1] + y, tone)
	_outline(image, _color("wreckwood", 0))
	for i: int in 5:
		_dot(image, 7 + i * 4, 27 - posmod(i * 3, 4), _color("kelp", 4))
	return image


func _whale_bone(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	if variant == 0:
		for i: int in 3:
			var x: float = 6.0 + i * 8.0
			_branch(image, Vector2(x, 28), Vector2(x + 1, 13 - i), 1.7, 1.4, "bone")
			_branch(image, Vector2(x + 1, 13 - i), Vector2(x + 6, 5 - i + 2), 1.4, 0.8, "bone")
	else:
		_mound(image, Vector2(15, 20), Vector2(11, 7), "bone")
		_block(image, Rect2i(8, 18, 5, 4), _color("bone", 0))
		_block(image, Rect2i(17, 18, 5, 4), _color("bone", 0))
		_branch(image, Vector2(20, 26), Vector2(29, 28), 1.6, 1.0, "bone")
	_outline(image, _color("bone", 0))
	return image


func _glow_pods(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var shapes: Array = [[[9, 15, 3.6], [17, 7, 4.2], [25, 14, 3.4]], [[12, 9, 4.0], [22, 13, 3.6]]]
	var all: Array = shapes[variant]
	for pod: Array in all:
		_branch(image, Vector2(16, 29), Vector2(pod[0], pod[1]), 1.3, 0.9, "kelp")
	_outline(image, _color("kelp", 0))
	for pod: Array in all:
		var part: Image = _canvas(PROP)
		_lamp(part, Vector2(pod[0], pod[1]), pod[2], CYAN)
		_outline(part, _color("trenchrock", 0))
		_over(image, part)
	_mound(image, Vector2(16, 29), Vector2(8, 2), "ooze")
	return image


func _lost_anchor() -> Image:
	var image: Image = _canvas(PROP)
	_iron(image, Vector2(21, 5), Vector2(13, 25), 1.8)
	_iron(image, Vector2(14, 6), Vector2(27, 11), 1.4)
	_iron(image, Vector2(13, 25), Vector2(4, 18), 1.7)
	_iron(image, Vector2(13, 25), Vector2(24, 25), 1.7)
	_outline(image, DEEP)
	_block(image, Rect2i(21, 2, 4, 4), STEEL[1])
	_block(image, Rect2i(22, 3, 2, 2), Color(0, 0, 0, 0))
	for x: int in [8, 14, 19]:
		_dot(image, x, 23, _color("coral", 4))
	_mound(image, Vector2(14, 28.5), Vector2(11, 2.4), "wrecksilt")
	return image


func _iron(image: Image, from: Vector2, to: Vector2, wide: float) -> void:
	var length: int = int(from.distance_to(to)) + 1
	for i: int in length + 1:
		var at: Vector2 = from.lerp(to, float(i) / length)
		for y: int in range(-int(wide), int(wide) + 1):
			for x: int in range(-int(wide), int(wide) + 1):
				if Vector2(x, y).length() <= wide:
					var tone: Color = (
						STEEL[2] if x + y < -1 else (STEEL[1] if x + y < 2 else STEEL[0])
					)
					_dot(image, roundi(at.x) + x, roundi(at.y) + y, tone)


func _lost_cannon() -> Image:
	var image: Image = _canvas(PROP)
	for i: int in 23:
		var half: float = 5.2 - i * 0.1 + (1.2 if i in [0, 1, 11, 21, 22] else 0.0)
		var at: Vector2 = Vector2(5 + i, 19.0 - i * 0.28)
		for y: int in range(-int(half), int(half) + 1):
			_dot(
				image,
				int(at.x),
				int(at.y) + y,
				STEEL[2] if y < -2 else (STEEL[1] if y < 2 else STEEL[0])
			)
	_block(image, Rect2i(26, 9, 2, 6), DEEP)
	for wheel: int in [10, 20]:
		_mound(image, Vector2(wheel, 25), Vector2(4, 4), "wreckwood")
		_dot(image, wheel, 25, _color("wreckwood", 0))
	_outline(image, DEEP)
	for x: int in [8, 15, 21]:
		_dot(image, x, 15 - x / 6, _color("coral", 4))
		_dot(image, x + 1, 15 - x / 6, _color("coral", 5))
	return image


func _net_rack() -> Image:
	var image: Image = _canvas(PROP)
	for x: int in [4, 27]:
		_branch(image, Vector2(x, 29), Vector2(x, 6), 1.2, 0.9, "wreckwood")
	_branch(image, Vector2(2, 8), Vector2(30, 8), 1.0, 1.0, "wreckwood")
	for y: int in range(9, 24):
		for x: int in range(5, 27):
			if y > 23 - int(3.0 * sin((x - 5) * 0.15 * PI)) + 1:
				continue
			if posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0:
				_dot(image, x, y, _color("sailrag", 3))
	for x: int in range(6, 27, 5):
		_block(image, Rect2i(x, 9, 2, 2), Color("d8703a"))
	_outline(image, _color("wreckwood", 0))
	return image


# --- Ground plants (16×16) ------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "tidegrass_a", _blades([[4, 6, -1], [7, 8, 0], [10, 6, 1]], "kelp", 13))
	_put(sheet, "tidegrass_b", _blades([[6, 7, 0], [9, 5, 1], [12, 6, 1]], "kelp", 12))
	_put(sheet, "starfish_a", _starfish(Vector2(8, 8), "coral", 0.2))
	_put(sheet, "starfish_b", _starfish(Vector2(9, 9), "sponge", 0.8))
	_put(sheet, "seashell_a", _shells([Vector2i(5, 5), Vector2i(11, 9)]))
	_put(sheet, "seashell_b", _shells([Vector2i(8, 7)]))
	_put(sheet, "loosepearl_a", _pearls([Vector2(4, 6), Vector2(10, 10), Vector2(12, 4)]))
	_put(sheet, "loosepearl_b", _pearls([Vector2(8, 8)]))
	_put(sheet, "plank_a", _planks(Vector2i(2, 6), 1))
	_put(sheet, "plank_b", _planks(Vector2i(3, 9), -1))
	_put(sheet, "seaglow_a", _sea_glow([[4, 5], [10, 7], [6, 12], [13, 11]]))
	_put(sheet, "seaglow_b", _sea_glow([[7, 6], [12, 10]]))
	_put(sheet, "bubbles_a", _bubbles([[5, 9, 2.4], [10, 5, 1.6], [12, 11, 1.2]]))
	_put(sheet, "bubbles_b", _bubbles([[8, 8, 2.0], [4, 4, 1.2]]))


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


func _tile() -> Image:
	return _canvas(Vector2i(TILE, TILE))


func _starfish(at: Vector2, ramp: String, turn: float) -> Image:
	var image: Image = _tile()
	for i: int in 5:
		var way: Vector2 = Vector2.from_angle(turn + i * TAU / 5.0)
		for n: int in 6:
			var to: Vector2i = Vector2i((at + way * n).round())
			_dot(image, to.x, to.y, _color(ramp, 5 if n < 2 else 4))
			_dot(image, to.x + 1, to.y, _color(ramp, 3))
			_dot(image, to.x, to.y + 1, _color(ramp, 2))
	return image


func _shells(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for y: int in 4:
			for x: int in range(-y, y + 1):
				_dot(image, at.x + x, at.y + y, _color("shellpink", 5 if posmod(x, 2) == 0 else 2))
		_block(image, Rect2i(at.x - 3, at.y + 4, 7, 1), _color("shellpink", 1))
	return image


func _pearls(spots: Array[Vector2]) -> Image:
	var image: Image = _tile()
	for at: Vector2 in spots:
		_block(
			image, Rect2i(Vector2i(at) + Vector2i(-1, 2), Vector2i(4, 1)), _color("pearlsand", 1)
		)
		_block(image, Rect2i(Vector2i(at) + Vector2i(-1, -1), Vector2i(3, 3)), Color("d8d0e4"))
		_dot(image, int(at.x) - 1, int(at.y) - 1, Color.WHITE)
		_dot(image, int(at.x), int(at.y) - 1, Color.WHITE)
	return image


func _planks(at: Vector2i, side: int) -> Image:
	var image: Image = _tile()
	for i: int in 11:
		var y: int = at.y + side * i / 4
		_dot(image, at.x + i, y, _color("wreckwood", 5 if i % 4 > 0 else 3))
		_dot(image, at.x + i, y + 1, _color("wreckwood", 3))
		_dot(image, at.x + i, y + 2, _color("wreckwood", 0))
	return image


func _sea_glow(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_dot(image, spot[0], spot[1], CYAN[2])
		for arm: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_dot(image, spot[0] + arm.x, spot[1] + arm.y, CYAN[1])
	return image


func _bubbles(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		for i: int in 16:
			var at: Vector2 = Vector2(spot[0], spot[1]) + Vector2.from_angle(i * PI / 8.0) * spot[2]
			_dot(image, roundi(at.x), roundi(at.y), Color("a8e0f0"))
		_dot(image, int(spot[0]) - 1, int(spot[1]) - 1, Color.WHITE)
	return image


# --- Houses --------------------------------------------------------------------------------


func _window(image: Image, at: Vector2, r: float) -> void:
	_lamp(image, at, r + 1.6, [GOLD[0], GOLD[1], GOLD[1]])
	_lamp(image, at, r, [Color("d9952b"), GLOW, Color("fff0b8")])
	_block(image, Rect2i(int(at.x), int(at.y - r) + 1, 1, int(r * 2.0)), GOLD[0])


func _door(image: Image, at: Rect2i, tone: Color) -> void:
	for y: int in range(at.position.y - 2, at.end.y):
		for x: int in range(at.position.x - 2, at.end.x + 2):
			var u: float = (x + 0.5 - at.position.x - at.size.x / 2.0) / (at.size.x / 2.0)
			var top: float = at.position.y + 4.0 * u * u
			if y >= top - 2.0 and absf(u) < 1.0 + 4.0 / at.size.x:
				_dot(image, x, y, _color("wreckwood", 1))
			if y >= top and absf(u) < 1.0:
				_dot(image, x, y, tone if posmod(x, 4) > 0 else tone.darkened(0.25))
	_block(image, Rect2i(at.end.x - 4, at.position.y + at.size.y / 2, 2, 2), GOLD[2])


## A conch, long since vacated. The rent is reasonable, the echo is not.
func _house_conch() -> Image:
	var image: Image = _canvas(HOUSE)
	for whorl: Array in [[62, 28, 8, 9], [52, 34, 14, 15], [38, 48, 25, 25]]:
		var part: Image = _canvas(HOUSE)
		_mound(part, Vector2(whorl[0], whorl[1]), Vector2(whorl[2], whorl[3]), "shellpink")
		for y: int in HOUSE.y:
			for x: int in HOUSE.x:
				var from: Vector2 = (
					Vector2(x - whorl[0], y - whorl[1]) / Vector2(whorl[2], whorl[3])
				)
				if (
					_filled(part, x, y)
					and posmod(int(from.length() * 5.0 + from.angle() * 0.8), 2) == 1
				):
					var step: int = 3 if from.x < 0.2 else 2
					_dot(part, x, y, _color("shellpink", step))
		_outline(part, _color("shellpink", 0))
		_over(image, part)
	for i: int in 5:  # spikes along the shoulder
		var angle: float = -2.75 + i * 0.42
		var root: Vector2 = Vector2(38, 48) + Vector2.from_angle(angle) * 23.0
		var spike: Image = _canvas(HOUSE)
		_branch(spike, root, root + Vector2.from_angle(angle) * 8.0, 2.8, 0.8, "shellpink")
		_outline(spike, _color("shellpink", 0))
		_over(image, spike)
	for y: int in range(60, 78):  # a flat foot to stand on
		for x: int in range(14, 68):
			if absf(x - 40.0) < 27.0 - (78 - y) * 0.2 and not _filled(image, x, y):
				_dot(image, x, y, _color("shellpink", 3 if x < 44 else 2))
	_door(image, Rect2i(34, 56, 13, 22), Color("3b8f98"))
	_window(image, Vector2(22, 56), 4.0)
	_window(image, Vector2(58, 58), 3.6)
	_outline(image, _color("shellpink", 0))
	return image


## A boat, upside down, with curtains.
func _house_hull() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(48, 78):
		for x: int in range(13, 68):
			var step: int = 3 if posmod(x - 13, 7) > 0 else 1
			_dot(image, x, y, _color("wreckwood", step + (1 if x < 30 else 0)))
	var hull: Image = _canvas(HOUSE)
	for y: int in range(14, 54):
		var t: float = (y - 14) / 39.0
		var half: float = 12.0 + 26.5 * pow(t, 0.55)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			var bend: int = y + int(5.0 * u * u)
			var step: int = 5 if u < -0.35 else (4 if u < 0.35 else 3)
			if posmod(bend, 6) == 0:
				step -= 2
			if posmod(x * 7 + bend / 6 * 11, 29) == 0:
				step -= 1
			_dot(hull, x, y, _color("wreckwood", step))
	_block(hull, Rect2i(24, 11, 33, 4), _color("wreckwood", 2))  # the keel, on top for once
	_block(hull, Rect2i(24, 11, 33, 1), _color("wreckwood", 4))
	_outline(hull, _color("wreckwood", 0))
	for spot: Array in [[20, 40], [57, 34], [33, 20], [62, 46], [47, 26]]:
		_mound(hull, Vector2(spot[0], spot[1]), Vector2(2.6, 2), "shellpink")
	_over(image, hull)
	for x: int in range(5, 76, 5):  # weed along the rail
		for y: int in 3 + posmod(x * 7, 5):
			_dot(image, x, 53 + y, _color("kelp", 4 if y < 3 else 3))
	for y: int in range(2, 14):  # a stovepipe through the planks
		_block(image, Rect2i(54, y, 5, 1), STEEL[1 if y % 6 > 0 else 0])
	_block(image, Rect2i(52, 1, 9, 3), STEEL[0])
	_door(image, Rect2i(35, 58, 12, 20), Color("c8543c"))
	_window(image, Vector2(23, 65), 4.0)
	_window(image, Vector2(58, 65), 4.0)
	_outline(image, _color("wreckwood", 0))
	return image


## A diving bell that was let down and then forgotten, on purpose.
func _house_bell() -> Image:
	var image: Image = _canvas(HOUSE)
	_chain(image, Vector2i(40, 1), 16)
	for y: int in range(14, 78):
		var t: float = (y - 14) / 63.0
		var half: float = 10.0 + 20.0 * pow(t, 0.45)
		if y > 70:
			half += 3.0
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			var step: int = (
				5 if absf(u + 0.5) < 0.12 else (4 if u < 0.0 else (3 if u < 0.55 else 2))
			)
			if y in [30, 31, 52, 53, 70, 71]:
				step = maxi(1, step - 2)
			_dot(image, x, y, _color("bellbrass", step))
			if y in [31, 53] and posmod(x, 6) == 0:
				_dot(image, x, y, GOLD[2])
			if posmod(x * 5 + y * 3, 37) == 0:
				_dot(image, x, y, _color("kelp", 4))
	_outline(image, _color("bellbrass", 0))
	_door(image, Rect2i(34, 57, 13, 21), Color("33507c"))
	_window(image, Vector2(40, 42), 5.0)
	_window(image, Vector2(22, 62), 3.0)
	_window(image, Vector2(58, 62), 3.0)
	return image


## A lantern that floats, on a string, so that it doesn't float away.
func _buoy_lamp() -> Image:
	var image: Image = _canvas(POLE)
	for y: int in range(24, 72):
		var x: int = 24 + int(1.6 * sin(y * 0.2))
		_dot(image, x, y, _color("sailrag", 3 if y % 3 > 0 else 1))
	_mound(image, Vector2(24, 74), Vector2(7, 4), "reefrock")
	_outline(image, _color("reefrock", 0))
	var buoy: Image = _canvas(POLE)
	_lamp(buoy, Vector2(24, 15), 9.0, [Color("d9952b"), GLOW, Color("fff6d0")])
	for i: int in 18:  # its net
		var y: int = 6 + i
		var half: float = sqrt(maxf(0.0, 81.0 - (y - 15.0) * (y - 15.0)))
		for u: float in [-0.95, -0.4, 0.4, 0.95]:
			_dot(buoy, roundi(24 + half * u), y, _color("wreckwood", 2))
	for y: int in [10, 20]:
		for x: int in range(17, 32):
			_dot(buoy, x, y, _color("wreckwood", 2))
	_block(buoy, Rect2i(21, 4, 7, 2), STEEL[1])
	_block(buoy, Rect2i(22, 24, 5, 2), STEEL[0])
	_outline(buoy, _color("wreckwood", 0))
	_over(image, buoy)
	return image


## The first one to come down. The town grew around it, since it wasn't going anywhere.
func _great_anchor() -> Image:
	var image: Image = _canvas(TALL)
	_chain(image, Vector2i(40, 0), 16)
	for side: int in [-1, 1]:
		for i: int in 30:
			var angle: float = PI / 2.0 - side * i / 29.0 * 1.35
			var at: Vector2 = Vector2(40, 66) + Vector2.from_angle(angle) * Vector2(31, 34)
			_iron(image, at, at + Vector2(0, 1), 4.6 - i * 0.07)
		var tip: Vector2 = Vector2(40 + side * 31, 58)
		for y: int in 16:
			var half: float = y * 0.5
			for x: int in range(-int(half), int(half) + 1):
				_dot(image, int(tip.x) + x, int(tip.y) + y, STEEL[2] if x < 0 else STEEL[1])
	_iron(image, Vector2(40, 26), Vector2(40, 98), 4.6)
	_iron(image, Vector2(22, 34), Vector2(58, 34), 3.4)
	for i: int in 24:
		var at: Vector2 = Vector2(40, 20) + Vector2.from_angle(i * TAU / 24.0) * 6.0
		_iron(image, at, at, 1.8)
	_outline(image, DEEP)
	for spot: Array in [[34, 92, 5], [60, 88, 4], [18, 84, 4], [43, 60, 3], [24, 35, 3]]:
		_mound(image, Vector2(spot[0], spot[1]), Vector2(spot[2], spot[2] - 1), "coral")
	for x: int in range(28, 54, 4):  # the town's flags
		_block(
			image,
			Rect2i(x, 40, 3, 4),
			[Color("d8503c"), Color("ffd860"), Color("3bb8b0")][x / 4 % 3]
		)
	_mound(image, Vector2(40, 106), Vector2(34, 5), "coralsand")
	return image


## Pipes of coral as tall as a house. When the tide above turns, it plays.
func _coral_organ() -> Image:
	var image: Image = _canvas(BIG)
	for i: int in 15:
		var off: int = absi(i - 7)
		var x: float = 72.0 + (i - 7) * 8.6
		var top: int = 10 + off * off + posmod(i * 5, 4) * 3
		var ramp: String = ["coral", "sponge", "violetcoral"][i % 3]
		var part: Image = _canvas(BIG)
		for y: int in range(top, 106):
			var half: float = 5.0 + 0.5 * sin(y * 0.4 + i) + (1.4 if y < top + 4 else 0.0)
			for px: int in range(ceili(x - half), floori(x + half) + 1):
				var u: float = (px - x) / half
				var step: int = 5 if absf(u + 0.45) < 0.18 else (4 if u < 0.1 else 3)
				if u > 0.55:
					step = 2
				_dot(part, px, y, _color(ramp, step))
		for px: int in range(int(x) - 3, int(x) + 4):
			_dot(part, px, top + 1, _color(ramp, 0))
		_block(part, Rect2i(int(x) - 2, top + 16, 4, 3), _color(ramp, 0))
		_outline(part, _color(ramp, 0))
		_over(image, part)
	for i: int in 9:
		_mound(image, Vector2(12 + i * 15, 106), Vector2(10, 5), "reefrock")
	return image


## The oldest clam in the sea. She has seen it leave.
func _old_mother() -> Image:
	var image: Image = _canvas(BIG)
	for half: int in 2:
		var part: Image = _canvas(BIG)
		for y: int in range(6, 109):
			for x: int in range(6, 138):
				var u: Vector2 = Vector2((x - 72) / 62.0, (y - [84, 48][half]) / [24.0, 40.0][half])
				var frill: float = 0.07 * sin(x * 0.42) if half == 1 and u.y < 0.0 else 0.0
				if half == 0 and u.y < 0.0:
					frill = 0.1 * sin(x * 0.42 + 2.0)
				if u.length() + frill > 1.0 or (half == 1 and y > 66):
					continue
				var rib: float = sin((x - 72) / maxf(8.0, 20.0 + (70 - y) * 0.5) * 5.0)
				var step: int = 4 if rib > 0.1 else (3 if rib > -0.6 else 2)
				if u.x < -0.3 and step == 4:
					step = 5
				if u.x > 0.55:
					step -= 1
				if half == 1 and y > 40:  # the inside, dark and shining
					step = 0 if u.length() < 0.82 else step
				_dot(part, x, y, _color("shellpink" if step > 0 else "violetcoral", maxi(1, step)))
		_outline(part, _color("shellpink", 0))
		_over(image, part)
		if half == 0:
			continue
		for x: int in range(20, 125):  # her tongue, more or less
			var y: int = 68 + int(3.0 * sin(x * 0.42)) - int(6.0 * cos((x - 72) / 52.0 * 1.5))
			for n: int in 9:
				_dot(image, x, y + n, _color("violetcoral", 5 if n < 2 else (4 if n < 5 else 3)))
	_lamp(image, Vector2(72, 53), 11.5, [Color("b0a0c4"), Color("e8e0f0"), Color.WHITE])
	for i: int in 7:
		_dot(image, 66 + i, 47 - i / 3, Color.WHITE)
	_mound(image, Vector2(72, 107), Vector2(60, 4), "pearlsand")
	return image


## "The Unsinkable", says the plate on her stern. Technically the sea left first.
func _unsinkable() -> Image:
	var image: Image = _canvas(BIG)
	_branch(image, Vector2(48, 70), Vector2(38, 6), 2.8, 1.6, "wreckwood")
	_branch(image, Vector2(96, 72), Vector2(104, 22), 2.6, 1.8, "wreckwood")
	_branch(image, Vector2(22, 26), Vector2(58, 20), 1.4, 1.2, "wreckwood")
	for x: int in range(24, 56):
		var hang: int = 24 + int(7.0 * sin(x * 0.45)) - posmod(x * 5, 9)
		for y: int in hang:
			if posmod(x * 3 + y, 17) > 1:
				_dot(
					image, x, 27 - (x - 22) / 6 + y, _color("sailrag", 4 if posmod(x, 7) < 4 else 2)
				)
	for y: int in range(48, 109):  # the hull, sat down hard
		var t: float = (y - 48) / 60.0
		var left: float = lerpf(5.0, 20.0, t * t)
		var right: float = lerpf(139.0, 122.0, t)
		for x: int in range(int(left), int(right)):
			var deck: float = 62.0 + 8.0 * sin((x - 5) / 134.0 * PI) - (10.0 if x < 34 else 0.0)
			if y < deck:
				continue
			var row: int = int(y - deck)
			var step: int = 5 if row < 3 else (4 if x < 60 else 3)
			if posmod(row, 7) == 6:
				step -= 2
			_dot(image, x, y, _color("wreckwood", maxi(1, step)))
	for y: int in range(74, 109):  # the hole that proved the point
		for x: int in range(64, 100):
			var u: Vector2 = Vector2((x - 82) / 16.0, (y - 94) / 18.0)
			if u.length() + 0.14 * sin(x * 1.7) + 0.1 * sin(y * 1.3) < 1.0:
				_dot(image, x, y, DEEP)
	for x: int in [72, 81, 90]:  # her ribs
		_branch(image, Vector2(x, 80), Vector2(x + 2, 108), 1.0, 1.0, "wreckwood")
	for x: int in range(26, 60, 12):
		_block(image, Rect2i(x, 84, 6, 6), _color("wreckwood", 1))
		_block(image, Rect2i(x + 1, 85, 4, 4), DEEP)
	for x: int in [106, 118]:
		_block(image, Rect2i(x, 84, 6, 6), DEEP)
	_block(image, Rect2i(9, 62, 20, 7), GOLD[1])  # the plate
	_block(image, Rect2i(9, 68, 20, 1), GOLD[0])
	for x: int in range(11, 27, 3):
		_block(image, Rect2i(x, 64, 2, 2), GOLD[0])
	_outline(image, _color("wreckwood", 0))
	for x: int in range(12, 134, 5):
		for y: int in 3 + posmod(x * 7, 9):
			_dot(
				image, x, 66 + y + int(6.0 * sin(x / 134.0 * PI)), _color("kelp", 4 if y < 4 else 3)
			)
	for spot: Array in [[36, 102, 5], [112, 98, 4], [54, 78, 3], [128, 80, 3], [16, 96, 4]]:
		_mound(image, Vector2(spot[0], spot[1]), Vector2(spot[2], spot[2] - 1), "coral")
	return image


## The front half of a ship, standing on its nose. The back half is still looking.
func _standing_bow() -> Image:
	var image: Image = _canvas(TALL)
	for y: int in range(16, 109):
		var t: float = (y - 16) / 92.0
		var half: float = lerpf(27.0, 15.0, t * t)
		var middle: float = lerpf(36.0, 42.0, t)
		var broken: float = 6.0 * sin((middle - 20) * 0.6)
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			if y < 22 + 7.0 * sin(x * 0.9) + broken + posmod(x * 5, 7):
				continue
			var u: float = (x - middle) / half
			var step: int = 5 if u < -0.45 else (4 if u < 0.25 else 3)
			if posmod(x + int(6.0 * t), 7) == 0:
				step -= 2
			_dot(image, x, y, _color("wreckwood", maxi(1, step)))
	for y: int in range(36, 100, 20):
		_block(image, Rect2i(17, y, 46, 3), _color("wreckwood", 2))
	for spot: Vector2 in [Vector2(30, 48), Vector2(48, 48), Vector2(33, 70), Vector2(49, 70)]:
		_lamp(image, spot, 4.6, [GOLD[0], GOLD[1], DEEP])
		_lamp(image, spot, 3.0, [DEEP, DEEP, DEEP])
	_outline(image, _color("wreckwood", 0))
	_window(image, Vector2(33, 70), 3.0)
	_chain(image, Vector2i(62, 40), 92)
	for x: int in range(18, 62, 5):
		for y: int in 4 + posmod(x * 7, 9):
			_dot(image, x, 39 + y, _color("kelp", 4 if y < 4 else 3))
	_mound(image, Vector2(42, 106), Vector2(26, 5), "wrecksilt")
	return image


## Somebody up there wanted to know how deep it is. This is their answer.
func _plumb_weight() -> Image:
	var image: Image = _canvas(TALL)
	for y: int in range(0, 34):
		_block(image, Rect2i(39, y, 3, 1), _color("sailrag", 4 if posmod(y, 4) < 2 else 2))
	for y: int in range(34, 106):
		var t: float = (y - 34) / 71.0
		var half: float = 7.0 + 15.0 * sin(clampf(t * 1.5, 0.0, 1.0) * PI * 0.5)
		if t > 0.62:
			half = lerpf(22.0, 3.0, (t - 0.62) / 0.38)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			var step: int = 5 if absf(u + 0.5) < 0.12 else (4 if u < 0.0 else (3 if u < 0.5 else 2))
			if y in [48, 49, 76, 77]:
				step = 1
			_dot(image, x, y, _color("bellbrass", step))
	_block(image, Rect2i(34, 30, 13, 5), STEEL[1])
	for i: int in 6:  # marks, one per hundred fathoms, until they ran out of plumb
		_block(image, Rect2i(30, 53 + i * 4, 8 if i % 2 == 0 else 5, 1), DEEP)
	_outline(image, _color("bellbrass", 0))
	for i: int in 5:
		var at: Vector2 = Vector2(24 + i * 8, 58 + posmod(i * 7, 11))
		_dot(image, int(at.x), int(at.y), CYAN[1])
	_mound(image, Vector2(40, 105), Vector2(24, 5), "ooze")
	return image


## At the bottom of everything there is a drain. It is as wide as a church, and it is shut.
func _the_grate() -> Image:
	var image: Image = _canvas(BIG)
	for y: int in range(14, 109):
		for x: int in range(4, 140):
			var u: Vector2 = Vector2((x - 72) / 66.0, (y - 62) / 46.0)
			var d: float = u.length()
			if d > 1.0:
				continue
			if d > 0.8:
				var step: int = 4 if u.y < -0.3 or u.x < -0.6 else (3 if u.x < 0.5 else 2)
				if posmod(int(rad_to_deg(u.angle())) + 360, 24) < 3:
					step = 1
				_dot(image, x, y, _color("trenchrock", step))
				continue
			var tone: Color = DEEP.lerp(CYAN[0], clampf(0.55 - 0.7 * d, 0.0, 1.0))
			if posmod(x * 7 + y * 13 + x * y, 91) == 0:
				tone = CYAN[1]
			_dot(image, x, y, tone)
	for i: int in range(-3, 4):  # the bars
		for y: int in range(18, 106):
			for x: int in range(-2, 3):
				var u: Vector2 = Vector2((i * 15 + x) / 66.0, (y - 62) / 46.0)
				if u.length() < 0.83:
					_dot(
						image,
						72 + i * 15 + x,
						y,
						STEEL[2] if x < -1 else (STEEL[1] if x < 1 else STEEL[0])
					)
	for row: int in [44, 80]:
		for x: int in range(12, 133):
			for y: int in range(-2, 3):
				var u: Vector2 = Vector2((x - 72) / 66.0, (row + y - 62) / 46.0)
				if u.length() < 0.83:
					_dot(
						image, x, row + y, STEEL[2] if y < -1 else (STEEL[1] if y < 1 else STEEL[0])
					)
	_outline(image, _color("trenchrock", 0))
	_block(image, Rect2i(64, 54, 17, 17), GOLD[1])  # the lock
	_block(image, Rect2i(64, 69, 17, 2), GOLD[0])
	_block(image, Rect2i(64, 54, 17, 1), GOLD[2])
	_block(image, Rect2i(70, 59, 5, 5), DEEP)
	_block(image, Rect2i(71, 63, 3, 5), DEEP)
	_outline(image, DEEP)
	return image
