extends RefCounted
## The Duskmere's part of the scenery sheet (see art_scenery.gd for the style): a land
## where the sun went down one evening and did not come back. Trees the lamplighters keep
## lit, pale woods full of moths, fields of the broken glass the sun left when it fell,
## and a grey moor where sound does not carry. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const POLE: Vector2i = Vector2i(48, 80)
const TALL: Vector2i = Vector2i(80, 112)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const FLAME: Array[Color] = [Color("c8502a"), Color("ff9a3a"), Color("fff0b8")]
const PALE: Array[Color] = [Color("8a8ab0"), Color("c8c8e4"), Color("f4f4ff")]
const IRON: Array[Color] = [Color("1c1a28"), Color("3a3850"), Color("6a6882")]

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
		_put(sheet, "wicktree_" + letter, _wick_tree(i))
		_put(sheet, "lampstalk_" + letter, _lamp_stalk(i))
		_put(sheet, "mothtree_" + letter, _moth_tree(i))
		_put(sheet, "shardspire_" + letter, _shard_spire(i))
		_put(sheet, "hushwillow_" + letter, _hush_willow(i))
		_put(sheet, "cocoon_" + letter, _cocoon(i))
		_put(sheet, "sunshard_" + letter, _sun_shard(i))
		_put(sheet, "deadlamp_" + letter, _dead_lamp(i))
	_put(sheet, "duskstone_a", _boulders([[16, 22.5, 11, 7.5]], "duskrock"))
	_put(sheet, "duskstone_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "duskrock"))
	_put(sheet, "glassstone_a", _boulders([[15, 22, 10, 8.5]], "glassrock"))
	_put(sheet, "glassstone_b", _boulders([[11, 23, 8, 6.5], [22, 25.5, 6, 4]], "glassrock"))
	_put(sheet, "stillbell_a", _still_bell())
	_put(sheet, "candlecairn_a", _candle_cairn())
	_plants(sheet)
	_put(sheet, "house_lamp", _house_lamp())
	_put(sheet, "house_wickstone", _house_wickstone())
	_put(sheet, "house_cocoon", _house_cocoon())
	_put(sheet, "stall_lamp", _amber.call(&"_stall", Color("5a4a8a"), Color("f0d8a0")))
	_put(sheet, "lamppost", _lamppost())
	_put(sheet, "great_lantern", _great_lantern())
	_put(sheet, "dead_lighthouse", _dead_lighthouse())
	_put(sheet, "ship_dusk", _amber.call(&"ship", Color("3a3560"), Color("262244"), &"lantern"))
	_put(sheet, "pale_mother", _pale_mother())
	_put(sheet, "sun_crater", _sun_crater())
	_put(sheet, "unrung_bell", _unrung_bell())
	_put(sheet, "last_lantern", _last_lantern())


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


## A candle stub of `height` with its flame, standing on `foot`.
func _candle(image: Image, foot: Vector2i, height: int, wide: int) -> void:
	for y: int in height:
		for x: int in wide:
			var step: int = 4 if x == 0 else (3 if x < wide - 1 else 2)
			_dot(image, foot.x + x, foot.y - y, _color("wax", step))
	_dot(image, foot.x + wide - 1, foot.y - height + 1, _color("wax", 5))
	var top: int = foot.y - height
	var middle: int = foot.x + wide / 2
	_dot(image, middle, top, FLAME[0])
	_dot(image, middle, top - 1, FLAME[1])
	_dot(image, middle, top - 2, FLAME[2])
	if wide > 2:
		_dot(image, middle - 1, top - 1, FLAME[0])
		_dot(image, middle + 1, top - 1, FLAME[1])
		_dot(image, middle, top - 3, FLAME[1])


## A pane of the fallen sun: a shard, lit amber from within.
func _shard(image: Image, foot: Vector2, top: Vector2, wide: float, ramp: String) -> void:
	var length: float = foot.distance_to(top)
	var side: Vector2 = (top - foot).normalized().orthogonal()
	for i: int in int(length * 2.0):
		var t: float = i / (length * 2.0)
		var half: float = wide * (1.0 - t) + 0.4
		var at: Vector2 = foot.lerp(top, t)
		for s: int in range(-ceili(half), ceili(half) + 1):
			var u: float = s / maxf(half, 0.5)
			var spot: Vector2 = at + side * s
			var step: int = 4 if u < -0.3 else (3 if u < 0.35 else 2)
			if absf(u + 0.55) < 0.18 and t < 0.85:
				step = 5
			_dot(image, roundi(spot.x), roundi(spot.y), _color(ramp, step))


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## A dead black tree the lamplighters keep lit: a candle on every twig.
func _wick_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var tips: Array[Vector2] = []
	_twig(image, Vector2(24, 61), -PI / 2.0 + 0.08 * (1 - variant * 2), 16.0, 3.4, 3, tips)
	_outline(image, _color("duskwood", 0))
	var flames: Image = _canvas(TREE)
	for i: int in tips.size():
		if (i + variant) % 2 == 0:
			_candle(flames, Vector2i(tips[i]) + Vector2i(0, 0), 3, 2)
	_over(image, flames)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "blacksand")
	return image


func _twig(
	image: Image, from: Vector2, angle: float, reach: float, wide: float, left: int, tips: Array
) -> void:
	var to: Vector2 = from + Vector2.from_angle(angle) * reach
	to.x = clampf(to.x, 5.0, 42.0)
	to.y = maxf(to.y, 9.0)
	_branch(image, from, to, wide, wide * 0.7, "duskwood")
	if left <= 0:
		tips.append(to)
		return
	var turn: float = 0.5 + 0.08 * (left % 2)
	_twig(image, to, angle - turn, reach * 0.74, wide * 0.7, left - 1, tips)
	_twig(image, to, angle + turn * 1.05, reach * 0.7, wide * 0.68, left - 1, tips)


## Lamp reeds: tall stalks that bend under a seed head that glows.
func _lamp_stalk(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var stalks: Array = [
		[[16, 10, -1.0], [27, 4, 0.6], [35, 16, 1.2]],
		[[19, 6, -0.6], [31, 12, 0.9]],
	][variant]
	for stalk: Array in stalks:
		var part: Image = _canvas(TREE)
		var head: Vector2 = Vector2(stalk[0], stalk[1])
		for y: int in range(int(head.y) + 4, 61):
			var t: float = (y - head.y) / (61.0 - head.y)
			var x: float = lerpf(head.x + stalk[2] * 4.0, 24.0, t * t)
			_dot(part, roundi(x), y, _color("duskwood", 3))
			_dot(part, roundi(x) + 1, y, _color("duskwood", 1))
			if posmod(y + int(head.x), 11) == 0 and t > 0.2:
				var way: int = 1 if posmod(y, 22) == 0 else -1
				for n: int in 5:
					_dot(part, roundi(x) + way * (n + 1), y - n / 2, _color("mothleaf", 2))
		_outline(part, _color("duskwood", 0))
		_over(image, part)
		_lamp(image, head + Vector2(stalk[2] * 3.0, 2), 4.2, [FLAME[0], FLAME[1], FLAME[2]])
		_dot(image, int(head.x + stalk[2] * 3.0), int(head.y) - 3, _color("duskwood", 1))
	_mound(image, Vector2(24, 60.5), Vector2(7, 2.2), "blacksand")
	return image


## A pale tree with silver leaves, where the moths sleep by day (when there was one).
func _moth_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [-1.5, 1.8][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 30), 3.4, 2.6, "palebark")
	_branch(image, Vector2(24 + lean * 0.6, 40), Vector2(13 - lean, 25), 1.8, 1.2, "palebark")
	_branch(image, Vector2(24 + lean * 0.7, 36), Vector2(36 + lean, 22), 1.8, 1.2, "palebark")
	for y: int in range(34, 60):  # the dark rings of birch-like bark
		if posmod(y * 5 + variant, 7) == 0:
			_block(image, Rect2i(int(23 + lean * (60 - y) / 30.0), y, 2, 1), _color("palebark", 1))
	_outline(image, _color("palebark", 0))
	var crown: Image = _canvas(TREE)
	var clumps: Array = [
		[[24, 16, 13, 10], [12, 24, 8, 7], [36, 22, 9, 7], [24, 28, 11, 6]],
		[[22, 14, 12, 10], [35, 20, 10, 8], [13, 22, 8, 7], [27, 27, 12, 6]],
	][variant]
	for clump: Array in clumps:
		_mound(crown, Vector2(clump[0], clump[1]), Vector2(clump[2], clump[3]), "mothleaf")
	for y: int in TREE.y:  # leaves hang in strands
		for x: int in TREE.x:
			if _filled(crown, x, y) and posmod(x * 7 + y * 3 + variant, 11) == 0:
				_dot(crown, x, y, _color("mothleaf", 1))
	_outline(crown, _color("mothleaf", 0))
	_over(image, crown)
	for spot: Vector2i in [Vector2i(17, 13), Vector2i(31, 19), Vector2i(22, 26)]:
		_moth(image, spot + Vector2i(variant * 3, 0))
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "mothmoss")
	return image


## A resting moth: two pale wings and a dark body.
func _moth(image: Image, at: Vector2i) -> void:
	for wing: Vector2i in [Vector2i(-2, 0), Vector2i(-1, -1), Vector2i(-1, 0), Vector2i(-2, 1)]:
		_dot(image, at.x + wing.x, at.y + wing.y, PALE[2])
		_dot(image, at.x - wing.x, at.y + wing.y, PALE[1])
	_dot(image, at.x, at.y, IRON[1])
	_dot(image, at.x, at.y + 1, IRON[1])


## A spire of sky-glass where the sun broke on the ground.
func _shard_spire(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var shards: Array = [
		[[24, 61, 22, 6, 5.0], [16, 61, 9, 22, 3.4], [33, 61, 38, 26, 3.2], [20, 61, 14, 38, 2.6]],
		[[23, 61, 27, 8, 4.6], [31, 61, 39, 20, 3.4], [15, 61, 8, 30, 3.0]],
	][variant]
	for i: int in shards.size():
		var part: Image = _canvas(TREE)
		var entry: Array = shards[i]
		var ramp: String = "sunglass" if i == 0 else "glassrock"
		_shard(part, Vector2(entry[0], entry[1]), Vector2(entry[2], entry[3]), entry[4], ramp)
		_outline(part, _color(ramp, 0))
		_over(image, part)
	_lamp(image, Vector2(24, 40 + variant * 3), 2.6, [Color("ffb040"), GLOW, Color("fff8d8")])
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "glassdust")
	return image


## A grey willow that hangs its head. Nothing here makes a sound, not even the leaves.
func _hush_willow(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.2, -1.4][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 24), 3.6, 2.4, "duskwood")
	_branch(image, Vector2(24 + lean, 28), Vector2(12, 18), 1.6, 1.0, "duskwood")
	_branch(image, Vector2(24 + lean, 26), Vector2(37, 17), 1.6, 1.0, "duskwood")
	_outline(image, _color("duskwood", 0))
	var crown: Image = _canvas(TREE)
	_mound(crown, Vector2(24 + lean, 17), Vector2(16, 9), "hushgrass")
	for i: int in 13:  # long fronds hanging down
		var x: float = 10.0 + i * 2.3 + (variant * 1.0)
		var length: int = 14 + posmod(i * 7 + variant * 3, 13)
		for y: int in length:
			var sway: float = sin(y * 0.25 + i) * 0.8
			var step: int = 4 if posmod(i, 3) == 0 else (3 if y < length - 3 else 2)
			_dot(crown, roundi(x + sway), 20 + y, _color("hushgrass", step))
	_outline(crown, _color("hushgrass", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "hushgrass")
	return image


# --- Props (32×32) ----------------------------------------------------------------------


## A cocoon as big as a calf, spun to a stone. Something in it is waiting for morning.
func _cocoon(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 26.5), Vector2(8, 3), "duskrock")
	var lean: float = [0.0, 0.35][variant]
	for y: int in range(4, 26):
		var t: float = (y - 4) / 21.0
		var half: float = 6.5 * sin(PI * clampf(t * 0.92 + 0.06, 0.0, 1.0))
		var middle: float = 16.0 + lean * (y - 15)
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var u: float = (x - middle) / maxf(half, 0.5)
			var step: int = 5 if u < -0.5 else (4 if u < 0.2 else 3)
			if posmod(y * 2 + int(u * 6.0), 5) == 0:  # the threads go round
				step -= 1
			_dot(image, x, y, _color("wax", step))
	for y: int in [1, 2, 3]:
		_dot(image, 16, y, _color("wax", 3))
	_outline(image, _color("wax", 0))
	return image


## A shard of the sun, as tall as a man, standing where it landed.
func _sun_shard(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var top: Vector2 = [Vector2(13, 2), Vector2(22, 4)][variant]
	_shard(image, Vector2(16, 28), top, 5.5, "sunglass")
	if variant == 1:
		_shard(image, Vector2(9, 29), Vector2(5, 16), 2.4, "sunglass")
	_outline(image, _color("sunglass", 0))
	_mound(image, Vector2(16, 28.5), Vector2(8, 2.2), "glassdust")
	_lamp(image, Vector2(15, 19), 2.0, [Color("ffb040"), GLOW, Color("fff8d8")])
	return image


## A street lamp that fell over and was not picked up: the lamplighters never came this far.
func _dead_lamp(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	if variant == 0:
		_branch(image, Vector2(4, 26), Vector2(26, 22), 1.6, 1.4, "lampbrass")
		_block(image, Rect2i(23, 17, 7, 8), IRON[1])
		_block(image, Rect2i(24, 18, 5, 6), Color("2c2a3e"))
		_block(image, Rect2i(25, 19, 1, 3), PALE[0])
	else:
		_branch(image, Vector2(16, 29), Vector2(16, 7), 1.6, 1.4, "lampbrass")
		_branch(image, Vector2(16, 8), Vector2(22, 6), 1.0, 0.8, "lampbrass")
		_block(image, Rect2i(19, 7, 6, 7), IRON[1])
		_block(image, Rect2i(20, 8, 4, 5), Color("2c2a3e"))
		_dot(image, 21, 9, PALE[0])
	_outline(image, _color("lampbrass", 0))
	_mound(image, Vector2(16, 28.5), Vector2(9, 2), "hushgrass")
	return image


## A bell lying on its side in the grass. Strike it: nothing.
func _still_bell() -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(9, 28):
		var t: float = (y - 9) / 18.0
		var half: float = 4.5 + 6.5 * t * t
		for x: int in range(ceili(16 - half), floori(16 + half) + 1):
			var u: float = (x - 16) / half
			var step: int = 4 if u < -0.4 else (3 if u < 0.3 else 2)
			_dot(image, x, y, _color("hushgrass", step + 1 if y < 12 else step))
	_block(image, Rect2i(5, 26, 23, 2), _color("hushgrass", 1))
	_block(image, Rect2i(14, 6, 4, 3), _color("hushgrass", 2))
	for x: int in range(9, 22, 3):  # a crack, and the moss in it
		_dot(image, x, 17 + posmod(x, 2), _color("hushgrass", 0))
	_outline(image, _color("hushgrass", 0))
	return image


## Stones piled for the dead, and candles left on them, still burning.
func _candle_cairn() -> Image:
	var image: Image = _boulders([[16, 24, 9, 5.5], [13, 18, 6, 4], [19, 13, 4, 3]], "duskrock")
	var flames: Image = _canvas(PROP)
	_candle(flames, Vector2i(9, 21), 4, 2)
	_candle(flames, Vector2i(21, 22), 3, 2)
	_candle(flames, Vector2i(18, 10), 3, 2)
	_over(image, flames)
	return image


# --- Ground (16×16) ----------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "wickgrass_a", _wick_grass([[4, 7, -1], [8, 9, 0], [12, 6, 1]]))
	_put(sheet, "wickgrass_b", _wick_grass([[6, 8, 0], [10, 6, 1]]))
	_put(sheet, "palefern_a", _blades([[3, 5, -1], [6, 7, -1], [9, 8, 0], [12, 6, 1]], "mothleaf"))
	_put(sheet, "palefern_b", _blades([[5, 6, -1], [8, 8, 0], [11, 5, 1]], "mothleaf"))
	_put(sheet, "restingmoth_a", _moths([Vector2i(5, 6), Vector2i(11, 10)]))
	_put(sheet, "restingmoth_b", _moths([Vector2i(8, 8)]))
	_put(sheet, "glassbits_a", _glints([[4, 5], [10, 8], [6, 12], [13, 11]]))
	_put(sheet, "glassbits_b", _glints([[7, 6], [12, 10]]))
	_put(sheet, "hushtuft_a", _blades([[4, 5, -1], [7, 6, 0], [10, 5, 1]], "hushgrass"))
	_put(sheet, "hushtuft_b", _blades([[6, 6, 0], [9, 4, 1], [12, 5, 1]], "hushgrass"))
	_put(sheet, "candlestub_a", _stubs([Vector2i(4, 11), Vector2i(10, 13)]))
	_put(sheet, "candlestub_b", _stubs([Vector2i(8, 12)]))
	_put(sheet, "wickfloat_a", _floats([Vector2i(5, 7), Vector2i(11, 11)]))
	_put(sheet, "wickfloat_b", _floats([Vector2i(8, 9)]))


func _blades(blades: Array, ramp: String) -> Image:
	return _props.call(&"_blades", blades, ramp, 13)


func _tile() -> Image:
	return _canvas(Vector2i(TILE, TILE))


## Dark reeds with an ember on every tip.
func _wick_grass(blades: Array) -> Image:
	var image: Image = _props.call(&"_blades", blades, "duskwood", 13)
	for blade: Array in blades:
		var tip: Vector2i = Vector2i(blade[0] + blade[2], 13 - blade[1])
		_dot(image, tip.x, tip.y, FLAME[1])
		_dot(image, tip.x, tip.y - 1, FLAME[2])
	return image


func _moths(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		_moth(image, at)
	return image


func _glints(spots: Array) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_dot(image, spot[0], spot[1], Color("fff8d8"))
		_dot(image, spot[0] + 1, spot[1], _color("sunglass", 3))
		_dot(image, spot[0], spot[1] + 1, _color("glassrock", 3))
		_dot(image, spot[0] - 1, spot[1] + 1, _color("glassrock", 2))
	return image


func _stubs(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		_block(image, Rect2i(at.x - 1, at.y + 1, 4, 1), _color("wax", 1))
		_candle(image, at, 3, 2)
	return image


## Candles set afloat on little boats of bark, for somebody who is late.
func _floats(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		_block(image, Rect2i(at.x - 2, at.y + 1, 6, 1), _color("duskwood", 4))
		_block(image, Rect2i(at.x - 1, at.y + 2, 4, 1), _color("duskwood", 2))
		_candle(image, at, 2, 2)
	return image


# --- Houses ------------------------------------------------------------------------------


func _window(image: Image, at: Vector2, r: float) -> void:
	_lamp(
		image, at, r + 1.6, [_color("lampbrass", 1), _color("lampbrass", 2), _color("lampbrass", 2)]
	)
	_lamp(image, at, r, [Color("d9952b"), GLOW, Color("fff0b8")])
	_block(image, Rect2i(int(at.x), int(at.y - r) + 1, 1, int(r * 2.0)), _color("lampbrass", 1))


func _door(image: Image, at: Rect2i, tone: Color) -> void:
	for y: int in range(at.position.y - 2, at.end.y):
		for x: int in range(at.position.x - 2, at.end.x + 2):
			var u: float = (x + 0.5 - at.position.x - at.size.x / 2.0) / (at.size.x / 2.0)
			var top: float = at.position.y + 4.0 * u * u
			if y >= top - 2.0 and absf(u) < 1.0 + 4.0 / at.size.x:
				_dot(image, x, y, _color("duskwood", 1))
			if y >= top and absf(u) < 1.0:
				_dot(image, x, y, tone if posmod(x, 4) > 0 else tone.darkened(0.25))
	_block(image, Rect2i(at.end.x - 4, at.position.y + at.size.y / 2, 2, 2), GLOW)


## A hanging lantern on a bracket: iron cage, warm glass.
func _hanging_lantern(image: Image, at: Vector2i, size: int) -> void:
	_block(image, Rect2i(at.x - 1, at.y - 3, 2, 3), IRON[1])
	_block(image, Rect2i(at.x - size, at.y, size * 2, size * 2 + 2), IRON[0])
	_block(image, Rect2i(at.x - size + 1, at.y + 1, size * 2 - 2, size * 2), GLOW)
	_block(image, Rect2i(at.x - size + 1, at.y + 1, 1, size * 2), Color("fff0b8"))
	_block(image, Rect2i(at.x - size - 1, at.y + size * 2 + 1, size * 2 + 2, 1), IRON[1])


## Roof of dark shingles over `rect`, with eaves.
func _roof(image: Image, rect: Rect2i, ramp: String) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		var t: float = float(y - rect.position.y) / rect.size.y
		var half: float = lerpf(4.0, rect.size.x / 2.0 + 3.0, t)
		var middle: float = rect.position.x + rect.size.x / 2.0
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var step: int = 2 if posmod(y, 4) == 0 else (3 if x < middle else 1)
			if posmod(x + (y / 4) * 3, 6) == 0:
				step = 1
			_dot(image, x, y, _color(ramp, step))


## A narrow timber house in Lampwick: every house keeps one lantern lit, by law.
func _house_lamp() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(34, 78):
		for x: int in range(14, 66):
			var step: int = 3 if posmod(x - 14, 9) > 0 else 1
			if y < 36 or posmod(y, 11) == 0:
				step = 2
			_dot(image, x, y, _color("duskwood", step))
	_roof(image, Rect2i(10, 8, 60, 28), "slate")
	_block(image, Rect2i(50, 4, 7, 16), _color("duskrock", 2))  # a chimney
	_block(image, Rect2i(50, 4, 7, 2), _color("duskrock", 4))
	_door(image, Rect2i(33, 56, 13, 22), Color("4a3a6a"))
	_window(image, Vector2(22, 50), 4.0)
	_window(image, Vector2(58, 50), 4.0)
	_window(image, Vector2(40, 26), 3.2)
	_branch(image, Vector2(62, 40), Vector2(72, 40), 1.0, 1.0, "lampbrass")
	_hanging_lantern(image, Vector2i(71, 43), 3)
	_outline(image, _color("duskwood", 0))
	return image


## A low house of grey stone, with a candle the size of a chimney on the roof.
func _house_wickstone() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(40, 78):
		for x: int in range(10, 70):
			var row: int = (y - 40) / 6
			var brick: int = posmod(x + row * 5, 12)
			var step: int = (
				1 if brick == 0 or posmod(y - 40, 6) == 0 else (3 if row % 2 == 0 else 2)
			)
			_dot(image, x, y, _color("duskrock", step))
	_roof(image, Rect2i(6, 18, 68, 24), "duskwood")
	var candle: Image = _canvas(HOUSE)
	_candle(candle, Vector2i(52, 26), 16, 7)
	for y: int in range(10, 26):  # drips down its side
		if posmod(y, 5) == 0:
			_dot(candle, 52, y, _color("wax", 5))
	_over(image, candle)
	_door(image, Rect2i(34, 58, 12, 20), Color("6a4a3a"))
	_window(image, Vector2(20, 56), 3.6)
	_window(image, Vector2(60, 56), 3.6)
	_outline(image, _color("duskrock", 0))
	return image


## In the Mothwood they live as the moths do: in a cocoon, spun round a frame of pale wood.
func _house_cocoon() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(10, 78):
		var t: float = (y - 10) / 67.0
		var half: float = 30.0 * sin(PI * clampf(t * 0.8 + 0.2, 0.0, 1.0)) + 2.0
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40) / half
			var step: int = 5 if u < -0.55 else (4 if u < 0.15 else 3)
			if posmod(y * 3 + int(u * 9.0), 7) == 0:
				step -= 1
			_dot(image, x, y, _color("wax", step))
	for x: int in [16, 64]:  # the frame shows through at the sides
		_branch(image, Vector2(x, 77), Vector2(40 + (x - 40) * 0.3, 8), 1.4, 1.0, "palebark")
	_door(image, Rect2i(34, 58, 12, 20), Color("6a5a8a"))
	_window(image, Vector2(40, 36), 3.6)
	_window(image, Vector2(22, 54), 3.0)
	_window(image, Vector2(58, 54), 3.0)
	for spot: Vector2i in [Vector2i(30, 22), Vector2i(52, 30), Vector2i(26, 44)]:
		_moth(image, spot)
	_outline(image, _color("wax", 0))
	return image


## A lamppost of the lamplighters: black iron, a brass cap, lit.
func _lamppost() -> Image:
	var image: Image = _canvas(POLE)
	_branch(image, Vector2(24, 78), Vector2(24, 22), 1.8, 1.4, "lampbrass")
	_block(image, Rect2i(20, 74, 9, 4), _color("lampbrass", 1))
	_block(image, Rect2i(22, 30, 5, 2), _color("lampbrass", 3))
	_lamp(image, Vector2(24, 16), 9.0, [Color(1.0, 0.75, 0.4, 0.0), Color(1, 0.8, 0.5, 0.0), GLOW])
	_hanging_lantern(image, Vector2i(24, 10), 5)
	_block(image, Rect2i(18, 7, 13, 2), _color("lampbrass", 3))
	_block(image, Rect2i(21, 5, 7, 2), _color("lampbrass", 4))
	_outline(image, IRON[0])
	return image


## The Kept Flame: Lampwick's great lantern, lit from the last evening and never let go out.
func _great_lantern() -> Image:
	var image: Image = _canvas(TALL)
	for y: int in range(84, 110):  # the stone foot
		for x: int in range(16, 64):
			var t: float = (y - 84) / 26.0
			if absf(x - 40.0) < 18.0 + t * 6.0:
				var step: int = 2 if posmod(x + (y / 6) * 4, 9) == 0 else (4 if x < 36 else 3)
				_dot(image, x, y, _color("duskrock", step))
	_branch(image, Vector2(40, 86), Vector2(40, 52), 3.0, 2.6, "lampbrass")
	var cage: Rect2i = Rect2i(22, 14, 36, 40)
	_lamp(image, Vector2(40, 34), 17.0, [Color("ff9a3a"), GLOW, Color("fff8e0")])
	for x: int in range(cage.position.x, cage.end.x + 1, 6):
		_block(image, Rect2i(x, cage.position.y, 2, cage.size.y), IRON[0])
	_block(image, Rect2i(cage.position.x - 2, cage.position.y - 2, cage.size.x + 6, 3), IRON[1])
	_block(image, Rect2i(cage.position.x - 2, cage.end.y, cage.size.x + 6, 3), IRON[1])
	for y: int in range(2, 12):  # the cap
		var half: int = 4 + (y - 2) * 2
		_block(image, Rect2i(40 - half, y, half * 2 + 2, 1), _color("lampbrass", 2 + int(y < 6)))
	_block(image, Rect2i(38, 0, 4, 3), _color("lampbrass", 4))
	_outline(image, IRON[0])
	return image


## A lighthouse with no light in it. The keeper still climbs the stairs every evening.
func _dead_lighthouse() -> Image:
	var image: Image = _canvas(TALL)
	for y: int in range(26, 110):
		var t: float = (y - 26) / 84.0
		var half: float = 9.0 + t * 9.0
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40) / half
			var band: bool = posmod(y - 26, 24) < 10
			var step: int = 4 if u < -0.4 else (3 if u < 0.35 else 2)
			_dot(image, x, y, _color("palebark" if band else "duskrock", step))
	_block(image, Rect2i(27, 18, 26, 9), IRON[1])  # the dark lamp room
	for x: int in range(28, 52, 5):
		_block(image, Rect2i(x, 19, 3, 7), Color("2a2840"))
	_block(image, Rect2i(25, 26, 30, 2), IRON[2])
	for y: int in range(6, 18):
		var half: int = (y - 6) + 2
		_block(image, Rect2i(40 - half, y, half * 2, 1), _color("duskwood", 2))
	_door(image, Rect2i(35, 92, 10, 18), Color("3a3050"))
	_outline(image, _color("duskrock", 0))
	return image


## The Pale Mother: the oldest tree in the Mothwood, white as a moth, and as full of them.
func _pale_mother() -> Image:
	var image: Image = _canvas(BIG)
	for root: Array in [
		[72, 110, 52, 92], [72, 110, 96, 94], [72, 110, 30, 104], [72, 110, 114, 104]
	]:
		_branch(
			image,
			Vector2(root[0], root[1] - 8),
			Vector2(root[2], root[3] + 6),
			3.0,
			1.6,
			"palebark"
		)
	_branch(image, Vector2(72, 108), Vector2(70, 52), 9.0, 6.0, "palebark")
	for arm: Array in [[70, 60, 34, 36], [72, 56, 112, 34], [70, 54, 58, 24], [72, 54, 90, 22]]:
		_branch(image, Vector2(arm[0], arm[1]), Vector2(arm[2], arm[3]), 3.4, 1.8, "palebark")
	for y: int in range(56, 108):
		if posmod(y * 3, 8) == 0:
			_block(image, Rect2i(66 + posmod(y, 5), y, 4, 1), _color("palebark", 1))
	_outline(image, _color("palebark", 0))
	var crown: Image = _canvas(BIG)
	for clump: Array in [
		[72, 22, 32, 16], [36, 34, 20, 12], [108, 32, 22, 13], [56, 40, 20, 10], [92, 42, 20, 10]
	]:
		_mound(crown, Vector2(clump[0], clump[1]), Vector2(clump[2], clump[3]), "mothleaf")
	_outline(crown, _color("mothleaf", 0))
	_over(image, crown)
	var spots: Array[Vector2i] = []
	for i: int in 26:
		spots.append(Vector2i(20 + posmod(i * 37, 104), 10 + posmod(i * 23, 40)))
	for spot: Vector2i in spots:
		_moth(image, spot)
	_mound(image, Vector2(72, 109), Vector2(40, 3), "mothmoss")
	return image


## Where the Sun Fell: a crater full of its glass, still warm.
func _sun_crater() -> Image:
	var image: Image = _canvas(BIG)
	_mound(image, Vector2(72, 92), Vector2(66, 18), "glassdust")
	for y: int in range(80, 106):  # the hollow
		for x: int in range(20, 124):
			var u: Vector2 = Vector2((x - 72) / 46.0, (y - 92) / 11.0)
			if u.length() < 1.0:
				var heat: float = 1.0 - u.length()
				_dot(image, x, y, _color("sunglass", 1 + int(heat * 4.0)))
	var shards: Array = [
		[56, 96, 44, 22, 8.0],
		[82, 96, 96, 14, 9.0],
		[70, 96, 70, 6, 7.0],
		[38, 98, 24, 52, 5.0],
		[106, 98, 122, 48, 5.0],
		[94, 98, 110, 64, 4.0]
	]
	for i: int in shards.size():
		var part: Image = _canvas(BIG)
		var s: Array = shards[i]
		var ramp: String = "sunglass" if i < 3 else "glassrock"
		_shard(part, Vector2(s[0], s[1]), Vector2(s[2], s[3]), s[4], ramp)
		_outline(part, _color(ramp, 0))
		_over(image, part)
	_lamp(image, Vector2(72, 60), 9.0, [Color("ffb040"), GLOW, Color("fffbe8")])
	return image


## The Unrung Bell: a tower in the Quiet with a bell that has never made a sound.
func _unrung_bell() -> Image:
	var image: Image = _canvas(TALL)
	for x: int in [18, 58]:
		for y: int in range(20, 110):
			for w: int in 5:
				_dot(image, x + w, y, _color("duskrock", 4 - mini(w, 3) + int(posmod(y, 12) == 0)))
	_roof(image, Rect2i(10, 2, 60, 20), "duskwood")
	_block(image, Rect2i(16, 20, 48, 4), _color("duskwood", 2))
	for y: int in range(28, 60):
		var t: float = (y - 28) / 32.0
		var half: float = 8.0 + 9.0 * t * t
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40) / half
			_dot(image, x, y, _color("hushgrass", 4 if u < -0.4 else (3 if u < 0.3 else 2)))
	_block(image, Rect2i(36, 24, 8, 4), IRON[1])
	_block(image, Rect2i(39, 60, 3, 6), IRON[1])  # the tongue, tied up with rope
	_block(image, Rect2i(36, 62, 9, 2), _color("wax", 2))
	_door(image, Rect2i(34, 90, 12, 20), Color("2e2a40"))
	_outline(image, _color("duskrock", 0))
	return image


## The Last Lantern: the tower where the last light of the world was taken to be kept.
func _last_lantern() -> Image:
	var image: Image = _canvas(BIG)
	for y: int in range(40, 110):
		var t: float = (y - 40) / 70.0
		var half: float = 22.0 + 16.0 * t
		for x: int in range(ceili(72 - half), floori(72 + half) + 1):
			var u: float = (x - 72) / half
			var step: int = 3 if u < -0.35 else (2 if u < 0.4 else 1)
			if posmod(x + (y / 7) * 5, 13) == 0 or posmod(y, 7) == 0:
				step = maxi(step - 1, 0)
			_dot(image, x, y, _color("duskrock", step))
	var cage: Rect2i = Rect2i(46, 8, 52, 34)
	_block(image, cage, Color("141222"))
	for x: int in range(cage.position.x, cage.end.x + 1, 8):
		_block(image, Rect2i(x, cage.position.y, 2, cage.size.y), IRON[1])
	_lamp(image, Vector2(72, 25), 5.0, [Color("5a3a1a"), Color("a86a2a"), Color("e8a860")])
	_block(image, Rect2i(42, 4, 60, 4), IRON[2])
	_block(image, Rect2i(42, 42, 60, 4), IRON[2])
	for y: int in range(0, 4):
		_block(image, Rect2i(60 - y * 3, 3 - y, 24 + y * 6, 1), IRON[1])
	_door(image, Rect2i(62, 88, 20, 22), Color("1a1828"))
	_outline(image, IRON[0])
	return image
