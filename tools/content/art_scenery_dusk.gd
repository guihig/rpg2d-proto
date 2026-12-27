extends RefCounted
## The Duskmere's part of the scenery sheet (see art_scenery.gd for the style): a land where
## the sun went down once and did not come back. Willows hung with lights, white trees in
## silk, pieces of the sky that fell with the day still in them, and people who stood
## still for too long; tall houses with every window lit. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const POLE: Vector2i = Vector2i(48, 80)
const TALL: Vector2i = Vector2i(80, 112)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("14102c")
const STEEL: Array[Color] = [Color("33364c"), Color("5c6078"), Color("9298ac")]
const GOLD: Array[Color] = [Color("8c5518"), Color("d9952b"), Color("ffd860")]
const FLAME: Array[Color] = [Color("d9952b"), Color("ffcf6a"), Color("fff6d0")]
const EMBER: Array[Color] = [Color("a3303a"), Color("e8703a"), Color("ffd860")]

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
		_put(sheet, "lampwillow_" + letter, _lamp_willow(i))
		_put(sheet, "palebirch_" + letter, _pale_birch(i))
		_put(sheet, "silktree_" + letter, _silk_tree(i))
		_put(sheet, "skyshard_" + letter, _sky_shard(i))
		_put(sheet, "stillpoplar_" + letter, _still_poplar(i))
		_put(sheet, "deadlamp_" + letter, _dead_lamp(i))
		_put(sheet, "cocoon_" + letter, _cocoon(i))
		_put(sheet, "glowcap_" + letter, _glow_caps(i))
		_put(sheet, "skyglass_" + letter, _sky_glass(i))
		_put(sheet, "stillfolk_" + letter, _still_folk(i))
	_put(sheet, "blackstone_a", _boulders([[16, 22.5, 11, 7.5]], "blackrock"))
	_put(sheet, "blackstone_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "blackrock"))
	_put(sheet, "palestone_a", _boulders([[15, 22, 10, 8.5]], "palerock"))
	_put(sheet, "palestone_b", _boulders([[11, 23, 8, 6.5], [22, 25.5, 6, 4]], "palerock"))
	_put(sheet, "upboat_a", _up_boat())
	_put(sheet, "candlestand_a", _candles())
	_put(sheet, "quietbell_a", _quiet_bell())
	_plants(sheet)
	_put(sheet, "house_wick", _house_wick())
	_put(sheet, "house_gable", _house_gable())
	_put(sheet, "house_silk", _house_silk())
	_put(sheet, "stall_lamp", _amber.call(&"_stall", Color("6a4a9c"), Color("ffd890")))
	_put(sheet, "dusklamp", _street_lamp(true))
	_put(sheet, "dusklamp_out", _street_lamp(false))
	_put(sheet, "great_lantern", _great_lantern())
	_put(sheet, "the_wardrobe", _wardrobe())
	_put(sheet, "ship_evening", _amber.call(&"ship", Color("3a3068"), Color("2a2250"), &"moon"))
	_put(sheet, "fallen_sky", _fallen_sky())
	_put(sheet, "reading_room", _reading_room())
	_put(sheet, "six_oclock", _six_o_clock())
	_put(sheet, "last_lighthouse", _lighthouse())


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


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## Somebody hung a light in it once, for the way home. Everybody else did the same.
func _lamp_willow(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	_branch(image, Vector2(24, 61), Vector2(22 + variant * 4, 22), 3.8, 2.6, "duskbark")
	_mound(image, Vector2(24, 18), Vector2(19, 13), "duskleaf")
	_mound(image, Vector2(15, 15), Vector2(10, 8), "duskleaf")
	for i: int in 13:
		var x: int = 5 + i * 3
		var long: int = 18 + posmod(i * 11 + variant * 5, 17)
		for y: int in long:
			var at: Vector2i = Vector2i(x + int(1.2 * sin(y * 0.3 + i)), 20 + y)
			var step: int = 4 if posmod(y + i, 5) < 2 else 2
			_dot(image, at.x, at.y, _color("duskleaf", step))
			if posmod(y, 3) == 0:
				_dot(image, at.x + 1, at.y, _color("duskleaf", 3))
	_outline(image, _color("duskleaf", 0))
	for spot: Array in [[[9, 34], [30, 41], [40, 30]], [[13, 40], [36, 36], [22, 30]]][variant]:
		_light(image, Vector2(spot[0], spot[1]), 2.4)
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.6), "duskgrass")
	return image


## A small lantern, hanging.
func _light(image: Image, at: Vector2, r: float) -> void:
	_block(image, Rect2i(int(at.x), int(at.y - r) - 3, 1, 3), GOLD[0])
	_lamp(image, at, r + 1.0, [NIGHT, NIGHT, NIGHT])
	_lamp(image, at, r, FLAME)


func _pale_birch(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [3.0, -4.0][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 12), 3.0, 1.6, "silk")
	_branch(image, Vector2(24 + lean * 0.5, 38), Vector2(37, 22), 1.5, 0.8, "silk")
	_branch(image, Vector2(24 + lean * 0.6, 32), Vector2(11, 18), 1.4, 0.8, "silk")
	for y: int in range(14, 60, 5):
		var x: int = int(24 + lean * (60 - y) / 48.0)
		_block(image, Rect2i(x - 1 + posmod(y, 3), y, 2, 1), _color("duskbark", 1))
	_outline(image, _color("duskbark", 0))
	for crown: Array in [
		[[27, 11, 11, 8], [37, 20, 8, 6], [12, 17, 9, 7]],
		[[20, 10, 12, 8], [36, 19, 9, 7], [11, 20, 8, 6]]
	][variant]:
		var part: Image = _canvas(TREE)
		_mound(part, Vector2(crown[0], crown[1]), Vector2(crown[2], crown[3]), "mothleaf")
		for i: int in 14:
			var at: Vector2i = Vector2i(
				crown[0] - crown[2] + posmod(i * 7, crown[2] * 2),
				crown[1] - crown[3] + posmod(i * 5, crown[3] * 2)
			)
			if _filled(part, at.x, at.y):
				_dot(part, at.x, at.y, Color(0, 0, 0, 0) if i % 4 == 0 else _color("mothleaf", 5))
		_outline(part, _color("mothleaf", 0))
		_over(image, part)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "mossdim")
	return image


## Wrapped from the top down. Nobody asked the tree.
func _silk_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	_branch(image, Vector2(24, 61), Vector2(24, 20), 3.6, 2.4, "duskbark")
	for arm: Array in [[[8, 12], [40, 9], [24, 4]], [[6, 20], [38, 14], [18, 5]]][variant]:
		_branch(image, Vector2(24, 34), Vector2(arm[0], arm[1]), 2.2, 0.9, "duskbark")
	_outline(image, _color("duskbark", 0))
	var veil: Image = _canvas(TREE)
	for x: int in range(5, 44):
		var top: float = 14.0 + absf(x - 24.0) * 0.35 + 2.0 * sin(x * 0.8 + variant)
		var end: float = 44.0 - absf(x - 24.0) * 0.55 + 4.0 * sin(x * 0.55 + variant * 2.0)
		for y: int in range(int(top), int(end)):
			if y > end - 6.0 and posmod(x, 5) == 0:
				continue
			var fold: float = sin(x * 0.7 + y * 0.06)
			_dot(veil, x, y, _color("silk", 5 if fold > 0.5 else (4 if fold > -0.3 else 2)))
	_outline(veil, _color("silk", 0))
	_over(image, veil)
	for spot: Array in [[[15, 40], [33, 36]], [[12, 34], [30, 43]]][variant]:
		_mound(image, Vector2(spot[0], spot[1]), Vector2(3, 5), "silk")
		_lamp(image, Vector2(spot[0], spot[1] + 1), 1.5, EMBER)
	_mound(image, Vector2(24, 60.5), Vector2(10, 2.8), "silk")
	return image


## The color of the day it fell on: blue, with a cloud, and evening at the bottom.
func _day(t: float, x: int, y: int) -> Color:
	var tone: Color = Color("5cb4f0").lerp(Color("c4ecff"), clampf(t * 1.4, 0.0, 1.0))
	if t > 0.72:
		tone = Color("ffd890").lerp(Color("f08a6a"), (t - 0.72) / 0.28)
	var bank: float = sin(x * 0.17 + 2.0 * floorf(y / 11.0)) + 0.35 * sin(x * 0.6 + y / 11)
	if t < 0.68 and posmod(y, 11) > 6 - int(4.0 * (bank - 0.25)) and bank > 0.25:
		tone = Color("ffffff") if posmod(y, 11) < 9 else Color("dcefff")
	return tone


func _shard(image: Image, points: PackedVector2Array, seed: int) -> void:
	var part: Image = _canvas(image.get_size())
	var top: float = points[0].y
	var end: float = points[0].y
	for point: Vector2 in points:
		top = minf(top, point.y)
		end = maxf(end, point.y)
	for y: int in range(floori(top), ceili(end)):
		for x: int in image.get_width():
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				continue
			var tone: Color = _day((y - top) / (end - top), x + seed * 5, y + seed * 3)
			if posmod(x + y * 2 + seed * 7, 41) < 3:
				tone = tone.lerp(Color.WHITE, 0.55)
			_dot(part, x, y, tone)
	for y: int in part.get_height():  # the broken edge catches the light on the left
		for x: int in range(1, part.get_width() - 1):
			if _filled(part, x, y) and not _filled(part, x - 1, y):
				part.set_pixel(x, y, Color("f4fbff"))
			elif _filled(part, x, y) and not _filled(part, x + 1, y):
				part.set_pixel(x, y, Color("3a6cb0"))
	_outline(part, _color("glassdust", 0))
	_over(image, part)


func _sky_shard(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	if variant == 0:
		_shard(image, [Vector2(30, 60), Vector2(27, 30), Vector2(38, 20), Vector2(41, 60)], 1)
		_shard(image, [Vector2(12, 60), Vector2(14, 14), Vector2(24, 3), Vector2(33, 61)], 0)
	else:
		_shard(image, [Vector2(8, 60), Vector2(5, 32), Vector2(14, 26), Vector2(21, 60)], 2)
		_shard(image, [Vector2(17, 61), Vector2(20, 22), Vector2(35, 9), Vector2(38, 60)], 3)
	_mound(image, Vector2(24, 60.5), Vector2(17, 2.6), "glassdust")
	return image


## It has not moved since. Not a leaf.
func _still_poplar(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	_branch(image, Vector2(24, 61), Vector2(24, 40), 2.6, 2.2, "palerock")
	var tall: Array = [[24, 27, 9.5, 24.0], [24, 31, 11.0, 20.0]][variant]
	for y: int in range(int(tall[1] - tall[3]), int(tall[1] + tall[3])):
		var v: float = (y - tall[1]) / tall[3]
		var half: float = tall[2] * sqrt(maxf(0.0, 1.0 - v * v)) * (1.0 + 0.25 * v)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24.0) / maxf(half, 1.0)
			var step: int = 4 if u < -0.35 else (3 if u < 0.3 else 2)
			if posmod(x * 5 + y * 3, 11) < 3:
				step += 1 if posmod(x + y, 2) == 0 else -1
			_dot(image, x, y, _color("hushleaf", step))
	_outline(image, _color("hushleaf", 0))
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "hushash")
	return image


# --- Props (32×32) ------------------------------------------------------------------------


func _dead_lamp(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var top: Vector2 = [Vector2(19, 6), Vector2(8, 11)][variant]
	_branch(image, Vector2(15, 30), top, 1.4, 1.1, "blackrock")
	_branch(image, top, top + Vector2([-5, 5][variant], 2), 1.0, 0.8, "blackrock")
	var at: Vector2i = Vector2i(top) + Vector2i([-9, 3][variant], 3)
	_block(image, Rect2i(at, Vector2i(7, 7)), STEEL[0])
	_block(image, Rect2i(at + Vector2i(1, 1), Vector2i(5, 5)), Color("4a5a80"))
	_dot(image, at.x + 2, at.y + 2, Color("a8c0e0"))
	_dot(image, at.x + 3, at.y + 3, Color("7a92b8"))
	_block(image, Rect2i(at + Vector2i(-1, -1), Vector2i(9, 1)), STEEL[1])
	_outline(image, NIGHT)
	_mound(image, Vector2(15, 29.5), Vector2(6, 2), "blackrock")
	return image


func _cocoon(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	for egg: Array in [[[15, 19, 8, 10]], [[11, 21, 6, 8], [21, 23, 5.4, 6.4]]][variant]:
		var part: Image = _canvas(PROP)
		_mound(part, Vector2(egg[0], egg[1]), Vector2(egg[2], egg[3]), "silk")
		for y: int in range(egg[1] - int(egg[3]), egg[1] + int(egg[3]), 3):
			for x: int in range(egg[0] - 9, egg[0] + 10):
				if _filled(part, x, y + x / 5 % 3):
					_dot(part, x, y + x / 5 % 3, _color("silk", 2))
		_outline(part, _color("silk", 0))
		_over(image, part)
	if variant == 0:
		_lamp(image, Vector2(16, 20), 3.0, EMBER)
	return image


func _glow_caps(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var three: Array = [[9, 18, 5.4], [20, 12, 7.0], [25, 23, 4.0]]
	var caps: Array = three if variant == 0 else [[12, 14, 6.4], [22, 20, 5.0]]
	for cap: Array in caps:
		var part: Image = _canvas(PROP)
		_branch(part, Vector2(cap[0] * 0.7 + 5, 29), Vector2(cap[0], cap[1]), 1.6, 1.2, "silk")
		for y: int in range(-int(cap[2]), 2):
			var half: float = cap[2] * sqrt(maxf(0.0, 1.0 - pow(y / cap[2], 2.0)))
			for x: int in range(-int(half), int(half) + 1):
				var step: int = 5 if x < -half * 0.3 and y < -1 else (4 if x < half * 0.4 else 3)
				_dot(part, cap[0] + x, cap[1] + y, _color("glowcap", step))
		_block(part, Rect2i(cap[0] - int(cap[2]) + 1, cap[1] + 1, int(cap[2]) * 2 - 1, 1), GLOW)
		_dot(part, cap[0] - 2, cap[1] - 3, Color.WHITE)
		_outline(part, _color("glowcap", 0))
		_over(image, part)
	return image


func _sky_glass(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	if variant == 0:
		_shard(image, [Vector2(18, 29), Vector2(21, 14), Vector2(27, 11), Vector2(27, 29)], 1)
		_shard(image, [Vector2(5, 29), Vector2(9, 12), Vector2(16, 5), Vector2(19, 29)], 4)
	else:
		_shard(image, [Vector2(4, 29), Vector2(3, 21), Vector2(12, 17), Vector2(14, 29)], 2)
		_shard(image, [Vector2(13, 29), Vector2(17, 14), Vector2(27, 20), Vector2(25, 29)], 5)
	return image


## They were only going to stand here a moment.
func _still_folk(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(13, 30):
		var half: float = 3.6 + (y - 13) * 0.22
		for x: int in range(-int(half), int(half) + 1):
			_dot(image, 16 + x, y, _color("palerock", 4 if x < -1 else (3 if x < 2 else 2)))
	_mound(image, Vector2(16, 9), Vector2(4.6, 4.8), "palerock")
	if variant == 0:  # looking up, a hand over the eyes
		_branch(image, Vector2(19, 16), Vector2(23, 9), 1.3, 1.0, "palerock")
		_branch(image, Vector2(23, 9), Vector2(18, 7), 1.1, 1.0, "palerock")
	else:  # a hat, and a basket of nothing
		_block(image, Rect2i(9, 7, 15, 2), _color("palerock", 3))
		_block(image, Rect2i(12, 2, 9, 5), _color("palerock", 4))
		_block(image, Rect2i(21, 20, 7, 5), _color("palerock", 3))
		_branch(image, Vector2(19, 16), Vector2(24, 20), 1.1, 0.9, "palerock")
	_dot(image, 14, 9, _color("palerock", 1))
	_dot(image, 18, 9, _color("palerock", 1))
	_outline(image, _color("palerock", 0))
	for i: int in 6:
		_dot(image, 12 + posmod(i * 5, 9), 14 + i * 2, _color("mossdim", 4))
	return image


func _up_boat() -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(12, 28):
		var half: float = 13.5 * sqrt(clampf((y - 10) / 14.0, 0.0, 1.0))
		for x: int in range(-int(half), int(half) + 1):
			var step: int = 4 if x < -3 else (3 if x < 6 else 2)
			_dot(image, 16 + x, y, _color("duskbark", step - (2 if posmod(y, 5) == 0 else 0)))
	_block(image, Rect2i(9, 11, 14, 2), _color("duskbark", 5))
	_outline(image, _color("duskbark", 0))
	return image


func _candles() -> Image:
	var image: Image = _canvas(PROP)
	for stub: Array in [[7, 18], [13, 11], [19, 15], [25, 21]]:
		for y: int in range(stub[1], 29):
			for x: int in range(-2, 3):
				var step: int = 5 if x < 0 else (4 if x < 2 else 2)
				_dot(image, stub[0] + x, y, _color("silk", step))
		_dot(image, stub[0] - 3, stub[1] + 4, _color("silk", 5))
	_outline(image, _color("duskbark", 1))
	for stub: Array in [[7, 18], [13, 11], [19, 15], [25, 21]]:
		_lamp(image, Vector2(stub[0], stub[1] - 4), 2.2, FLAME)
		_dot(image, stub[0], stub[1] - 7, GOLD[1])
	_mound(image, Vector2(16, 29.5), Vector2(13, 2), "silk")
	return image


## A bell with a sock in it.
func _quiet_bell() -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(5, 30), Vector2(5, 4), 1.4, 1.1, "duskbark")
	_branch(image, Vector2(27, 30), Vector2(27, 4), 1.4, 1.1, "duskbark")
	_branch(image, Vector2(3, 5), Vector2(29, 5), 1.3, 1.3, "duskbark")
	for y: int in range(8, 22):
		var half: float = 3.0 + (y - 8) * 0.36 + (1.0 if y > 19 else 0.0)
		for x: int in range(-int(half), int(half) + 1):
			_dot(image, 16 + x, y, GOLD[2] if x < -1 else (GOLD[1] if x < 3 else GOLD[0]))
	_mound(image, Vector2(16, 23), Vector2(4, 2.6), "silk")
	_outline(image, _color("duskbark", 0))
	return image


# --- Ground plants (16×16) ------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "duskblade_a", _blades([[4, 6, -1], [7, 8, 0], [10, 6, 1]], "duskleaf", 13))
	_put(sheet, "duskblade_b", _blades([[6, 7, 0], [9, 5, 1], [12, 6, 1]], "duskleaf", 12))
	_put(sheet, "nightbell_a", _bells([Vector2i(5, 6), Vector2i(10, 4)]))
	_put(sheet, "nightbell_b", _bells([Vector2i(8, 5)]))
	_put(sheet, "waxdrop_a", _drops([[5, 6, 2.0], [11, 10, 2.8]], "silk"))
	_put(sheet, "waxdrop_b", _drops([[8, 8, 2.4]], "silk"))
	_put(sheet, "mothwing_a", _wing(Vector2i(4, 6)))
	_put(sheet, "mothwing_b", _wing(Vector2i(6, 9)))
	_put(sheet, "glassbit_a", _bits([[4, 5], [10, 8], [6, 12]]))
	_put(sheet, "glassbit_b", _bits([[8, 6], [12, 11]]))
	_put(sheet, "ashleaf_a", _drops([[4, 5, 1.2], [9, 9, 1.4], [13, 4, 1.0]], "hushleaf"))
	_put(sheet, "ashleaf_b", _drops([[6, 11, 1.4], [11, 6, 1.0]], "hushleaf"))
	_put(sheet, "starpool_a", _stars([[4, 4], [11, 8], [6, 12]]))
	_put(sheet, "starpool_b", _stars([[8, 7]]))


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


func _tile() -> Image:
	return _canvas(Vector2i(TILE, TILE))


func _bells(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for y: int in range(at.y, 14):
			_dot(image, at.x + (1 if y > at.y + 4 else 0), y, _color("duskleaf", 3))
		_block(image, Rect2i(at.x - 1, at.y, 3, 3), Color("a884e0"))
		_block(image, Rect2i(at.x - 2, at.y + 2, 5, 2), Color("d8b8ff"))
		_dot(image, at.x, at.y + 4, GLOW)
	return image


func _drops(spots: Array, ramp: String) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_mound(image, Vector2(spot[0], spot[1]), Vector2(spot[2] + 0.6, spot[2]), ramp)
	return image


func _wing(at: Vector2i) -> Image:
	var image: Image = _tile()
	for y: int in 5:
		for x: int in range(y, 8 - y / 2):
			_dot(image, at.x + x, at.y + y, _color("glowcap", 5 if x + y < 5 else 3))
	_dot(image, at.x + 3, at.y + 1, Color("a3303a"))
	return image


func _bits(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_block(image, Rect2i(spot[0], spot[1], 2, 3), Color("8cd0f8"))
		_dot(image, spot[0], spot[1], Color.WHITE)
		_dot(image, spot[0] + 1, spot[1] + 3, Color("f0a070"))
		_dot(image, spot[0] + 2, spot[1] + 1, Color("3a6cb0"))
	return image


func _stars(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_dot(image, spot[0], spot[1], Color.WHITE)
		for arm: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_dot(image, spot[0] + arm.x, spot[1] + arm.y, Color(Color("b8c8ff"), 0.7))
	return image


# --- Houses --------------------------------------------------------------------------------


func _window(image: Image, at: Rect2i) -> void:
	_block(image, at.grow(1), _color("duskbark", 1))
	_block(image, at, GLOW)
	_block(image, Rect2i(at.position, Vector2i(at.size.x, 2)), Color("fff0b8"))
	_block(image, Rect2i(at.position.x + at.size.x / 2, at.position.y, 1, at.size.y), GOLD[0])


func _door(image: Image, at: Rect2i, tone: Color) -> void:
	_block(image, at.grow_individual(2, 2, 2, 0), _color("duskbark", 1))
	for x: int in range(at.position.x, at.end.x):
		_block(
			image,
			Rect2i(x, at.position.y, 1, at.size.y),
			tone if posmod(x, 4) > 0 else tone.darkened(0.25)
		)
	_block(image, Rect2i(at.end.x - 3, at.position.y + at.size.y / 2, 2, 2), GOLD[2])


func _boards(image: Image, at: Rect2i, ramp: String) -> void:
	for y: int in range(at.position.y, at.end.y):
		for x: int in range(at.position.x, at.end.x):
			var step: int = 4 if x < at.position.x + at.size.x / 2 else 3
			if posmod(x - at.position.x, 6) == 0:
				step -= 1
			_dot(image, x, y, _color(ramp, step))


## A gable of slates from (`left`, `foot`) to (`right`, `foot`) with its point at `top`.
func _gable(image: Image, left: int, right: int, top: int, foot: int, ramp: String) -> void:
	var middle: float = (left + right) / 2.0
	var part: Image = _canvas(image.get_size())
	for y: int in range(top, foot + 1):
		var half: float = (right - left) / 2.0 * (y - top) / float(foot - top) + 1.5
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var step: int = 4 if x < middle - 2 else (3 if x < middle + half * 0.5 else 2)
			if posmod(y - top, 5) == 4 or posmod(x + (y - top) / 5 * 3, 6) == 0:
				step -= 1
			_dot(part, x, y, _color(ramp, step))
	_outline(part, _color(ramp, 0))
	_over(image, part)


## The chimney is a candle, and it is lit whenever somebody is home.
func _house_wick() -> Image:
	var image: Image = _canvas(HOUSE)
	_boards(image, Rect2i(14, 44, 53, 34), "plasterdusk")
	_block(image, Rect2i(14, 74, 53, 4), _color("blackrock", 3))
	_outline(image, _color("duskbark", 0))
	for y: int in range(14, 40):
		for x: int in range(53, 62):
			_dot(image, x, y, _color("silk", 5 if x < 56 else (4 if x < 59 else 2)))
	_block(image, Rect2i(51, 17, 3, 9), _color("silk", 5))
	_block(image, Rect2i(61, 16, 2, 6), _color("silk", 3))
	_outline(image, _color("duskbark", 0))
	_lamp(image, Vector2(57, 9), 4.4, FLAME)
	_block(image, Rect2i(56, 2, 2, 4), GOLD[1])
	_gable(image, 7, 73, 19, 48, "duskslate")
	_window(image, Rect2i(36, 35, 9, 8))
	_door(image, Rect2i(34, 57, 13, 21), Color("8c4a7c"))
	_window(image, Rect2i(19, 56, 10, 10))
	_window(image, Rect2i(52, 56, 10, 10))
	return image


## Tall and narrow, with one more window than it needs.
func _house_gable() -> Image:
	var image: Image = _canvas(HOUSE)
	_boards(image, Rect2i(17, 34, 47, 44), "duskbark")
	_block(image, Rect2i(17, 74, 47, 4), _color("blackrock", 3))
	for y: int in [53, 54]:
		_block(image, Rect2i(17, y, 47, 1), _color("duskbark", 5 if y == 53 else 1))
	_outline(image, _color("duskbark", 0))
	_gable(image, 11, 69, 4, 38, "duskslate")
	_lamp(image, Vector2(40, 24), 5.4, [GOLD[0], GLOW, Color("fff0b8")])
	_block(image, Rect2i(40, 19, 1, 11), GOLD[0])
	_block(image, Rect2i(35, 24, 11, 1), GOLD[0])
	for x: int in [22, 36, 50]:
		_window(image, Rect2i(x, 41, 8, 8))
	_door(image, Rect2i(35, 59, 12, 19), Color("3b6f98"))
	_window(image, Rect2i(21, 61, 8, 9))
	_window(image, Rect2i(52, 61, 8, 9))
	_block(image, Rect2i(8, 48, 9, 1), STEEL[1])
	_light(image, Vector2(9, 54), 3.0)
	return image


## Spun, not built. The neighbors were very obliging, once the light was off.
func _house_silk() -> Image:
	var image: Image = _canvas(HOUSE)
	for cell: Array in [[60, 40, 13, 17], [21, 46, 13, 15], [40, 46, 24, 33]]:
		var part: Image = _canvas(HOUSE)
		_mound(part, Vector2(cell[0], cell[1]), Vector2(cell[2], cell[3]), "silk")
		for y: int in HOUSE.y:
			for x: int in HOUSE.x:
				var wrap: int = posmod(y + int(5.0 * sin((x - cell[0]) * 0.09)), 7)
				if wrap == 0 and _filled(part, x, y):
					_dot(part, x, y, _color("silk", 2))
		_outline(part, _color("silk", 0))
		_over(image, part)
	for y: int in range(66, 78):
		for x: int in range(15, 66):
			if not _filled(image, x, y):
				_dot(image, x, y, _color("silk", 3 if x < 42 else 2))
	_door(image, Rect2i(34, 58, 12, 20), Color("6a4a9c"))
	_lamp(image, Vector2(40, 36), 6.0, [GOLD[0], GLOW, Color("fff0b8")])
	_lamp(image, Vector2(22, 56), 3.6, [GOLD[0], GLOW, Color("fff0b8")])
	_lamp(image, Vector2(59, 55), 3.6, [GOLD[0], GLOW, Color("fff0b8")])
	for y: int in range(1, 14):
		_dot(image, 40 + int(1.4 * sin(y * 0.5)), y, _color("silk", 4))
	_outline(image, _color("silk", 0))
	return image


func _street_lamp(lit: bool) -> Image:
	var image: Image = _canvas(POLE)
	_branch(image, Vector2(24, 76), Vector2(24, 22), 2.0, 1.3, "blackrock")
	_block(image, Rect2i(18, 72, 13, 5), _color("blackrock", 3))
	_block(image, Rect2i(16, 26, 17, 2), _color("blackrock", 4))
	for y: int in range(6, 23):
		var half: int = 5 + (y - 6) / 5 if y < 21 else 5
		_block(image, Rect2i(24 - half, y, half * 2 + 1, 1), STEEL[1])
	_outline(image, NIGHT)
	if lit:
		_lamp(image, Vector2(24, 14), 5.0, FLAME)
	else:
		_block(image, Rect2i(20, 8, 9, 13), _color("duskslate", 1))
		_block(image, Rect2i(21, 9, 2, 5), _color("duskslate", 3))
	_block(image, Rect2i(24, 8, 1, 13), GOLD[0])
	_block(image, Rect2i(19, 4, 11, 2), STEEL[0])
	_block(image, Rect2i(22, 1, 5, 3), STEEL[1])
	return image


## The town's light. It has never gone out, and there is a rota.
func _great_lantern() -> Image:
	var image: Image = _canvas(TALL)
	for step: int in 3:
		var wide: int = 62 - step * 12
		_block(image, Rect2i(40 - wide / 2, 100 - step * 7, wide, 8), _color("blackrock", 3))
		_block(image, Rect2i(40 - wide / 2, 100 - step * 7, wide, 2), _color("blackrock", 5))
	_block(image, Rect2i(22, 30, 37, 58), GOLD[0])
	for y: int in range(34, 84):  # the glass
		for x: int in range(26, 55):
			var d: float = Vector2(x - 40, (y - 62) * 0.7).length()
			_dot(image, x, y, Color("fff0b8") if d < 9 else (GLOW if d < 16 else GOLD[1]))
	for i: int in 26:  # the flame
		var half: float = 7.0 * sin(PI * pow(i / 26.0, 0.65))
		_block(
			image,
			Rect2i(int(40 - half + 1.5 * sin(i * 0.4)), 76 - i, int(half * 2) + 1, 1),
			Color.WHITE if i < 16 else Color("fff6d0")
		)
	for x: int in [22, 39, 57]:
		_block(image, Rect2i(x, 30, 3, 58), GOLD[1])
		_block(image, Rect2i(x, 30, 1, 58), GOLD[2])
	for y: int in [28, 86]:
		_block(image, Rect2i(18, y, 45, 5), GOLD[1])
		_block(image, Rect2i(18, y, 45, 1), GOLD[2])
	_outline(image, _color("duskbark", 0))
	_gable(image, 15, 65, 10, 28, "duskslate")
	_lamp(image, Vector2(40, 7), 4.0, GOLD)
	return image


## Somebody's wardrobe, in the middle of a wood, a good deal bigger than somebody.
func _wardrobe() -> Image:
	var image: Image = _canvas(TALL)
	_boards(image, Rect2i(9, 20, 62, 84), "duskbark")
	_block(image, Rect2i(5, 14, 70, 8), _color("duskbark", 4))
	_block(image, Rect2i(5, 14, 70, 2), _color("duskbark", 5))
	_block(image, Rect2i(6, 96, 68, 8), _color("duskbark", 2))
	for x: int in [10, 62]:
		_block(image, Rect2i(x, 104, 8, 5), _color("duskbark", 1))
	_mound(image, Vector2(40, 13), Vector2(17, 9), "duskbark")
	_mound(image, Vector2(40, 11), Vector2(6, 5), "glowcap")
	_outline(image, _color("duskbark", 0))
	_block(image, Rect2i(29, 26, 24, 68), NIGHT)  # it was left ajar
	for i: int in 5:
		var tone: Color = [
			Color("6a4a9c"), Color("8c3a4c"), Color("3b6f78"), Color("8c7a4c"), Color("4a4a7c")
		][i]
		_block(image, Rect2i(30 + i * 4, 32, 3, 44 + posmod(i * 7, 12)), tone.darkened(0.25))
		_block(image, Rect2i(30 + i * 4, 32, 1, 40), tone)
	for door: Rect2i in [Rect2i(12, 25, 18, 70), Rect2i(53, 25, 16, 70)]:
		_block(image, door, _color("duskbark", 4))
		_block(image, door.grow(-3), _color("duskbark", 3))
		_block(image, Rect2i(door.position, Vector2i(door.size.x, 1)), _color("duskbark", 5))
		_block(image, Rect2i(door.position.x, 58, door.size.x, 3), _color("duskbark", 2))
	_block(image, Rect2i(26, 56, 3, 6), GOLD[2])
	_block(image, Rect2i(54, 56, 3, 6), GOLD[1])
	for spot: Array in [[35, 50], [46, 42], [41, 70]]:  # somebody is in there
		_block(image, Rect2i(spot[0], spot[1], 2, 2), Color("ff9a5a"))
		_block(image, Rect2i(spot[0] + 4, spot[1], 2, 2), Color("ff9a5a"))
	for x: int in range(6, 74, 6):
		for y: int in 4 + posmod(x * 5, 9):
			_dot(image, x, 22 + y, _color("silk", 4))
	return image


## The biggest piece. It came down flat side up, and it is always four in the afternoon in it.
func _fallen_sky() -> Image:
	var image: Image = _canvas(BIG)
	_shard(image, [Vector2(6, 107), Vector2(2, 62), Vector2(24, 40), Vector2(48, 108)], 2)
	_shard(image, [Vector2(98, 108), Vector2(112, 46), Vector2(138, 60), Vector2(141, 107)], 3)
	_shard(
		image,
		[
			Vector2(26, 109),
			Vector2(38, 32),
			Vector2(66, 4),
			Vector2(92, 18),
			Vector2(113, 70),
			Vector2(108, 109)
		],
		0
	)
	_lamp(image, Vector2(82, 44), 8.0, [Color("ffe890"), Color("fff6c8"), Color.WHITE])
	for bird: Vector2i in [Vector2i(54, 40), Vector2i(62, 34), Vector2i(50, 52)]:
		for x: int in range(-3, 4):
			_dot(image, bird.x + x, bird.y - absi(absi(x) - 2) + 1, Color("33415e"))
	_mound(image, Vector2(72, 108), Vector2(64, 3.4), "glassdust")
	return image


## Columns, steps and a very heavy door. The sign says what you think it says.
func _reading_room() -> Image:
	var image: Image = _canvas(BIG)
	_boards(image, Rect2i(14, 42, 116, 58), "palerock")
	for step: int in 3:
		_block(image, Rect2i(8 - step * 3, 98 + step * 4, 128 + step * 6, 4), _color("palerock", 4))
		_block(image, Rect2i(8 - step * 3, 98 + step * 4, 128 + step * 6, 1), _color("palerock", 5))
	_outline(image, _color("palerock", 0))
	_gable(image, 6, 138, 8, 40, "palerock")
	_block(image, Rect2i(8, 38, 129, 6), _color("palerock", 4))
	_block(image, Rect2i(8, 43, 129, 1), _color("palerock", 1))
	for x: int in [18, 38, 96, 116]:
		for y: int in range(46, 97):
			for u: int in 10:
				var tone: int = 5 if u < 3 else (4 if u < 6 else 2)
				_dot(image, x + u, y, _color("palerock", tone - (1 if u % 3 == 2 else 0)))
		_block(image, Rect2i(x - 1, 45, 12, 3), _color("palerock", 5))
		_block(image, Rect2i(x - 1, 95, 12, 3), _color("palerock", 3))
	for x: int in [30, 108]:
		_window(image, Rect2i(x, 58, 6, 18))
	_door(image, Rect2i(60, 58, 25, 40), Color("5c3a6c"))
	_block(image, Rect2i(72, 58, 1, 40), NIGHT)
	_mound(image, Vector2(72, 27), Vector2(9, 7), "silk")  # a finger, on lips
	_block(image, Rect2i(66, 28, 13, 2), Color("a3303a"))
	_block(image, Rect2i(71, 23, 3, 12), _color("palerock", 4))
	_block(image, Rect2i(71, 23, 1, 12), _color("palerock", 1))
	return image


## It stopped at six. In the morning, everyone agrees. They are still waiting for it.
func _six_o_clock() -> Image:
	var image: Image = _canvas(TALL)
	_boards(image, Rect2i(24, 36, 33, 70), "palerock")
	_block(image, Rect2i(18, 98, 45, 10), _color("palerock", 3))
	_block(image, Rect2i(18, 98, 45, 2), _color("palerock", 5))
	_outline(image, _color("palerock", 0))
	_gable(image, 18, 62, 6, 34, "duskslate")
	_lamp(image, Vector2(40, 50), 14.0, [GOLD[0], Color("e8e0d0"), Color("fff8e8")])
	for i: int in 12:
		var at: Vector2 = Vector2(40, 50) + Vector2.from_angle(i * TAU / 12.0) * 9.6
		_dot(image, roundi(at.x), roundi(at.y), NIGHT)
	_block(image, Rect2i(39, 41, 2, 9), NIGHT)
	_block(image, Rect2i(39, 50, 2, 7), NIGHT)
	_block(image, Rect2i(33, 74, 15, 22), NIGHT)
	_block(image, Rect2i(39, 74, 2, 12), GOLD[1])
	_lamp(image, Vector2(40, 88), 4.0, GOLD)
	for i: int in 9:
		_dot(image, 25 + posmod(i * 7, 30), 68 + i * 3, _color("mossdim", 4))
	return image


## The last light anybody saw. It went out over the water, one evening, all by itself.
func _lighthouse() -> Image:
	var image: Image = _canvas(BIG)
	_mound(image, Vector2(72, 104), Vector2(66, 10), "blackrock")
	_boards(image, Rect2i(94, 76, 34, 28), "plasterdusk")
	_outline(image, _color("blackrock", 0))
	_gable(image, 90, 132, 60, 78, "duskslate")
	for y: int in range(30, 103):
		var half: float = lerpf(12.0, 22.0, (y - 30) / 72.0)
		for x: int in range(ceili(66 - half), floori(66 + half) + 1):
			var u: float = (x - 66.0) / half
			var step: int = 5 if u < -0.35 else (4 if u < 0.25 else 2)
			var ramp: String = "silk" if posmod((y - 30) / 12, 2) == 0 else "mothleaf"
			_dot(image, x, y, _color(ramp, step))
	_block(image, Rect2i(48, 26, 37, 5), STEEL[1])
	_block(image, Rect2i(48, 26, 37, 1), STEEL[2])
	for x: int in range(48, 86, 6):
		_block(image, Rect2i(x, 20, 1, 6), STEEL[1])
	_block(image, Rect2i(48, 20, 37, 1), STEEL[2])
	_block(image, Rect2i(56, 11, 21, 15), NIGHT)  # nobody's home
	_block(image, Rect2i(58, 12, 3, 12), Color("3a4a78"))
	_block(image, Rect2i(68, 12, 1, 14), STEEL[1])
	_outline(image, _color("blackrock", 0))
	_gable(image, 52, 81, 1, 11, "duskslate")
	_door(image, Rect2i(58, 80, 16, 23), Color("3a3460"))
	_block(image, Rect2i(63, 88, 6, 6), GOLD[1])
	_block(image, Rect2i(65, 90, 2, 3), NIGHT)
	for y: int in [46, 64]:
		_block(image, Rect2i(63, y, 6, 8), NIGHT)
		_block(image, Rect2i(64, y + 1, 1, 6), Color("3a4a78"))
	_window(image, Rect2i(106, 84, 9, 9))
	return image
