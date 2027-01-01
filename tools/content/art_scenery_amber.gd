extends RefCounted
## The Amberlands' part of the scenery sheet (see art_scenery.gd for the style):
## palms, flat-topped acacias, cacti, rock spires, desert plants, the clay houses,
## stalls and tents of its folk, old ruins and the ship that brings you there.
## Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const SHADE: Color = Color(0.07, 0.06, 0.14)

var _art: Object
var _props: Object
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## `art`: art_scenery.gd (colors, lobes, branches); `props`: art_scenery_props.gd.
func _init(art: Object, props: Object) -> void:
	_art = art
	_props = props


func paint(sheet: Image) -> void:
	_rng.seed = 8100
	for i: int in 3:
		_put(sheet, "palm_" + "abc"[i], _palm(i))
	for i: int in 2:
		_put(sheet, "acacia_" + "ab"[i], _acacia(i))
		_put(sheet, "cactus_" + "ab"[i], _cactus(i))
		_put(sheet, "spire_" + "ab"[i], _spire(i))
		_put(sheet, "agave_" + "ab"[i], _agave(i))
		_put(sheet, "urn_" + "ab"[i], _urn(i == 1))
	_put(sheet, "bleached_a", _art.call(&"_bare_tree", 1, "sandstone", false))
	_put(sheet, "barrel_cactus_a", _barrel_cactus())
	_put(sheet, "sandstone_a", _boulders([[16, 23, 10, 7]], "sandstone"))
	_put(sheet, "sandstone_b", _boulders([[20, 23, 7.5, 6.5], [10, 26, 5, 3.5]], "sandstone"))
	_put(sheet, "redstone_a", _boulders([[16, 22, 9.5, 8]], "redrock"))
	_put(sheet, "redstone_b", _boulders([[12, 23, 7.5, 7], [22, 26, 5.5, 3.5]], "redrock"))
	_put(sheet, "bones_a", _bones())
	_put(sheet, "driftwood_a", _driftwood())
	_plants(sheet)
	_put(sheet, "house_amber", _house(false))
	_put(sheet, "house_dome", _house(true))
	_put(sheet, "house_tall", _tower())
	_put(sheet, "stall_red", _stall(Color("c8464a"), Color("8c2a40")))
	_put(sheet, "stall_blue", _stall(Color("3f7fb0"), Color("2a4f86")))
	_put(sheet, "tent_red", _tent())
	_put(sheet, "arch_ruin", _arch())
	_put(sheet, "obelisk", _obelisk())
	_put(sheet, "ship", ship(Color("f4e4c4"), Color("dcc09a"), &"sun"))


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


func _branch(image: Image, a: Vector2, b: Vector2, wide: float, thin: float, ramp: String) -> void:
	_art.call(&"branch", image, a, b, wide, thin, ramp)


func _block(image: Image, rect: Rect2i, value: Color) -> void:
	_props.call(&"_block", image, rect, value)


func _boulders(rocks: Array, ramp: String) -> Image:
	return _props.call(&"_boulders", rocks, ramp, false)


func _blend(image: Image, over: Image) -> void:
	image.blend_rect(over, Rect2i(Vector2i.ZERO, over.get_size()), Vector2i.ZERO)


# --- Trees (48×64, the foot at y 61) ------------------------------------------------------


## A leaning, ringed trunk under a star of drooping fronds.
func _palm(variant: int) -> Image:
	var lean: float = [6.0, -7.0, 3.0][variant]
	var top: Vector2 = Vector2(24 + lean, [22.0, 25.0, 29.0][variant])
	var trunk: Image = _canvas(TREE)
	var from: Vector2 = Vector2(24 - lean * 0.2, 60)
	for i: int in 24:
		var t: float = i / 23.0
		var at: Vector2 = Vector2(lerpf(from.x, top.x, t * t), lerpf(from.y, top.y, t))
		var half: float = lerpf(3.2, 1.9, t)
		for x: int in range(floori(at.x - half), ceili(at.x + half)):
			for y: int in 2:
				var u: float = (x + 0.5 - at.x) / half
				var step: int = 4 if u < -0.35 else (3 if u < 0.35 else 2)
				_dot(trunk, x, int(at.y) + y, _color("bark", step - (1 if i % 3 == 0 else 0)))
	_outline(trunk, _color("bark", 0))
	var back: Image = _canvas(TREE)
	var front: Image = _canvas(TREE)
	for reach: Array in [
		[-160.0, 17.0], [-20.0, 17.0], [-125.0, 14.0], [-55.0, 14.0], [-90.0, 12.0]
	]:
		_frond(back, top, reach[0] + variant * 7.0, reach[1], -1)
	for reach: Array in [[172.0, 19.0], [8.0, 19.0], [140.0, 15.0], [42.0, 15.0]]:
		_frond(front, top, reach[0] - variant * 5.0, reach[1], 0)
	_outline(back, _color("palm", 0))
	_outline(front, _color("palm", 0))
	_blend(trunk, back)
	_blend(trunk, front)
	for at: Vector2i in [Vector2i(-2, 1), Vector2i(1, 2)]:
		var nut: Vector2i = Vector2i(top) + at
		_block(trunk, Rect2i(nut, Vector2i(3, 3)), _color("bark", 1))
		_dot(trunk, nut.x, nut.y, _color("bark", 4))
	return trunk


## One frond from `top` at `degrees`, bending down; leaflets hang off its rib.
func _frond(image: Image, top: Vector2, degrees: float, reach: float, dim: int) -> void:
	var dir: Vector2 = Vector2.from_angle(deg_to_rad(degrees))
	var steps: int = int(reach * 2.0)
	for i: int in steps + 1:
		var t: float = i / float(steps)
		var at: Vector2 = top + dir * reach * t + Vector2(0, 11.0 * t * t)
		var width: float = 4.2 * sin(PI * clampf(0.12 + t * 0.88, 0.0, 1.0)) + 0.8
		for w: int in range(-1, ceili(width) + 1):
			if w > 0 and int(at.x) % 3 == 0 and w > width * 0.5:
				continue  # the gaps between leaflets
			var step: int = 5 if w < 0 else (4 if w < 1 else (3 if w < width * 0.6 else 2))
			_dot(image, floori(at.x), floori(at.y) + w, _color("palm", step + dim))


## A wide, flat crown on a forked trunk.
func _acacia(variant: int) -> Image:
	var rng: RandomNumberGenerator = _art.get(&"_rng")
	rng.seed = 8200 + variant
	var side: float = 1.0 if variant == 0 else -1.0
	var trunk: Image = _canvas(TREE)
	_branch(trunk, Vector2(24, 60), Vector2(24 + side, 44), 3.2, 2.4, "bark")
	_branch(trunk, Vector2(24 + side, 46), Vector2(24 - side * 10, 28), 2.0, 1.1, "bark")
	_branch(trunk, Vector2(24 + side, 46), Vector2(24 + side * 9, 26), 2.2, 1.2, "bark")
	_branch(trunk, Vector2(20, 60.5), Vector2(23, 55), 1.0, 2.0, "bark")
	_branch(trunk, Vector2(28.5, 60.5), Vector2(25, 55), 1.0, 2.0, "bark")
	var crown: Image = _canvas(TREE)
	_art.call(&"lobe", crown, Vector2(24 - side * 9, 27), Vector2(12, 5.5), "gold", 3.4)
	_art.call(&"lobe", crown, Vector2(24 + side * 7, 22), Vector2(15, 6.5), "gold", 3.6)
	return _art.call(&"_assemble", trunk, crown, "bark", "gold")


## A tall cactus with raised arms and pale ribs.
func _cactus(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: float = [18.0, 28.0][variant]
	var arms: Array = [
		[[Vector2(14, 44), Vector2(14, 30)], [Vector2(34, 39), Vector2(34, 24)]],
		[[Vector2(33, 47), Vector2(33, 36)]],
	][variant]
	for arm: Array in arms:
		_rib(image, Vector2(24, arm[0].y), arm[0], 2.6)
		_rib(image, arm[0], arm[1], 2.8)
	_rib(image, Vector2(24, 60), Vector2(24, top), 4.6)
	_outline(image, _color("cactus", 0))
	for bloom: Vector2 in [Vector2(24, top - 4), (arms[0][1] as Vector2) - Vector2(0, 3)]:
		_block(image, Rect2i(Vector2i(bloom) - Vector2i(1, 0), Vector2i(3, 2)), Color("f07a8c"))
		_dot(image, int(bloom.x), int(bloom.y) - 1, Color("ffd0c0"))
	return image


## A round-ended cactus limb: vertical ribs, short pale spines.
func _rib(image: Image, a: Vector2, b: Vector2, half: float) -> void:
	for y: int in range(floori(minf(a.y, b.y) - half), ceili(maxf(a.y, b.y) + half)):
		for x: int in range(floori(minf(a.x, b.x) - half), ceili(maxf(a.x, b.x) + half)):
			var p: Vector2 = Vector2(x + 0.5, y + 0.5)
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(p, a, b)
			if p.distance_to(near) > half:
				continue
			var u: float = (p.x - near.x) / half
			var step: int = 4 if u < -0.4 else (3 if u < 0.2 else (2 if u < 0.7 else 1))
			if posmod(x - int(a.x), 3) == 1 and step > 1:
				step -= 1
				if posmod(y, 5) == posmod(x, 5):
					step = 5
			_dot(image, x, y, _color("cactus", step))


## A layered pillar of red rock, wider at its cap.
func _spire(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: int = [14, 26][variant]
	var lean: float = [2.0, -3.0][variant]
	for y: int in range(top, 62):
		var t: float = (y - top) / float(61 - top)
		var half: float = lerpf(6.5, 9.0, t) + 1.3 * sin(y * 0.55 + variant)
		half -= 2.6 * exp(-pow((t - 0.32) * 6.0, 2.0))
		half *= sqrt(clampf((y - top + 1.0) / 4.0, 0.0, 1.0))
		var center: float = 24.0 + lean * (1.0 - t)
		for x: int in range(ceili(center - half), floori(center + half)):
			var u: float = (x + 0.5 - center) / half
			var step: int = 4 if u < -0.4 else (3 if u < 0.25 else (2 if u < 0.75 else 1))
			var band: int = posmod(y + int(1.5 * sin(x * 0.5)), 9)
			if y < top + 3:
				step = 5 if u < 0.5 else 4
			elif band == 0:
				step = maxi(1, step - 2)
			elif band == 1:
				step = mini(5, step + 1)
			_dot(image, x, y, _color("redrock", step))
	_outline(image, _color("redrock", 0))
	return image


# --- Low props (32×32, the foot at y 29) --------------------------------------------------


func _agave(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var spread: Array = [-150, -30, -122, -58, -90]
	if variant == 0:
		spread = [-158, -22, -140, -40, -118, -62, -90]
	for degrees: int in spread:
		var dir: Vector2 = Vector2.from_angle(deg_to_rad(degrees))
		var leaf: Image = _canvas(PROP)
		var tip: Vector2 = Vector2(16, 27) + dir * Vector2(12, 15)
		_branch(leaf, Vector2(16, 27), tip, 2.4, 0.3, "cactus")
		_dot(leaf, int(tip.x), int(tip.y), Color("e8c48a"))
		_outline(leaf, _color("cactus", 0))
		_blend(image, leaf)
	return image


func _barrel_cactus() -> Image:
	var image: Image = _canvas(PROP)
	_rib(image, Vector2(16, 23), Vector2(16, 21), 7.0)
	_rib(image, Vector2(25, 27), Vector2(25, 26), 3.2)
	_outline(image, _color("cactus", 0))
	for x: int in [13, 16, 19]:
		_block(image, Rect2i(x, 13, 2, 2), Color("ffc24d"))
	return image


func _urn(broken: bool) -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(13, 30):
		var t: float = (y - 13) / 16.0
		var half: float = 3.4 + 4.6 * sin(PI * clampf(t * 0.92 + 0.08, 0.0, 1.0))
		if y < 15:
			half = 4.4
		for x: int in range(ceili(16 - half), floori(16 + half) + 1):
			if broken and y < 21 and x + y > 33:
				continue
			var u: float = (x - 16.0) / half
			var step: int = 5 if u < -0.55 else (4 if u < -0.1 else (3 if u < 0.5 else 2))
			if y in [18, 24]:
				step = 1 if posmod(x, 3) > 0 else step
			_dot(image, x, y, _color("redrock", step))
	if broken:
		for shard: Vector2i in [Vector2i(25, 27), Vector2i(27, 28), Vector2i(6, 28)]:
			_block(image, Rect2i(shard, Vector2i(3, 2)), _color("redrock", 3))
	_outline(image, _color("redrock", 0))
	return image


## The ribs of something large, half buried.
func _bones() -> Image:
	var image: Image = _canvas(PROP)
	for rib: Array in [[6, 16], [12, 13], [18, 14], [24, 18]]:
		_branch(image, Vector2(rib[0], 29), Vector2(rib[0] - 1, rib[1] + 4), 1.3, 1.1, "plaster")
		_branch(
			image, Vector2(rib[0] - 1, rib[1] + 4), Vector2(rib[0] + 4, rib[1]), 1.1, 0.5, "plaster"
		)
	_outline(image, _color("plaster", 0))
	return image


func _driftwood() -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(3, 27), Vector2(27, 23), 2.4, 1.6, "grey")
	_branch(image, Vector2(16, 25), Vector2(22, 15), 1.4, 0.5, "grey")
	_branch(image, Vector2(9, 26), Vector2(6, 19), 1.2, 0.5, "grey")
	_outline(image, _color("grey", 0))
	return image


# --- Ground plants (16×16) -----------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "dune_grass_a", _blades([[5, 6, -3], [7, 8, 0], [10, 6, 3]], "gold", 13))
	_put(sheet, "dune_grass_b", _blades([[6, 5, -2], [9, 6, 2]], "gold", 12))
	_put(sheet, "dune_grass_c", _blades([[3, 5, -2], [6, 7, 1], [11, 5, 2]], "gold", 13))
	_put(sheet, "red_tuft_a", _blades([[5, 5, -2], [7, 6, 1], [10, 4, 2]], "redrock", 12))
	_put(sheet, "red_tuft_b", _blades([[7, 5, -1], [9, 4, 2]], "redrock", 11))
	_put(sheet, "shells_a", _shells([Vector2i(4, 6), Vector2i(10, 10)], Color("f4c6be")))
	_put(sheet, "shells_b", _shells([Vector2i(8, 8)], Color("f6ead0")))
	var pink: Array[Color] = [Color("f08a7a"), Color("b04a60"), Color("ffe9a0")]
	var gold: Array[Color] = [Color("ffd45e"), Color("d08a30"), Color("a8502a")]
	_put(sheet, "dust_bloom_a", _props.call(&"_flowers", [Vector2i(5, 5), Vector2i(11, 9)], pink))
	_put(sheet, "dust_bloom_b", _props.call(&"_flowers", [Vector2i(7, 7)], gold))
	_put(sheet, "pebbles_a", _pebbles([Vector2i(4, 5), Vector2i(10, 8), Vector2i(6, 11)]))
	_put(sheet, "pebbles_b", _pebbles([Vector2i(9, 6), Vector2i(5, 10)]))
	_put(sheet, "ripples_a", _ripples([Vector3i(1, 5, 12), Vector3i(4, 10, 11)]))
	_put(sheet, "ripples_b", _ripples([Vector3i(2, 8, 13)]))


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


func _shells(spots: Array, tone: Color) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		for y: int in 3:
			for x: int in range(-y, y + 1):
				_dot(image, at.x + x, at.y + y, tone if (x + y) % 2 == 0 else tone.darkened(0.25))
		_dot(image, at.x - 1, at.y + 3, tone.darkened(0.45))
		_dot(image, at.x, at.y + 3, tone.darkened(0.45))
	return image


func _pebbles(spots: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		_block(image, Rect2i(at, Vector2i(3, 2)), _color("sandstone", 2))
		_block(image, Rect2i(at, Vector2i(2, 1)), _color("sandstone", 4))
		_block(image, Rect2i(at + Vector2i(0, 2), Vector2i(3, 1)), Color(SHADE, 0.3))
	return image


## Wind marks in the sand: long, soft double lines.
func _ripples(lines: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for line: Vector3i in lines:
		for i: int in line.z:
			var y: int = line.y - roundi(1.4 * sin(PI * i / float(line.z)))
			_dot(image, line.x + i, y, _color("sand", 4))
			_dot(image, line.x + i, y + 1, _color("sand", 1))
	return image


# --- Houses (80×80; the bottom row is the front wall's foot) -------------------------------


## A plastered wall `rect`: lit left, shaded right and foot, a few bare bricks.
func _wall(image: Image, rect: Rect2i, ramp: String = "plaster") -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var u: float = (x - rect.position.x) / float(rect.size.x)
			var step: int = 4 if u < 0.62 else 3
			if y - rect.position.y < 3:
				step -= 1  # the roof's shade
			if rect.end.y - y <= 3:
				step = 2
			_dot(image, x, y, _color(ramp, step))
	for i: int in rect.get_area() / 340:
		var at: Vector2i = (
			rect.position
			+ Vector2i(_rng.randi_range(3, rect.size.x - 9), _rng.randi_range(6, rect.size.y - 8))
		)
		_block(image, Rect2i(at, Vector2i(5, 2)), _color("sandstone", 3))
		_block(image, Rect2i(at + Vector2i(2, 2), Vector2i(4, 2)), _color("sandstone", 2))


## A flat roof seen from above: a parapet around a sunken floor.
func _roof(image: Image, rect: Rect2i, ramp: String = "plaster") -> void:
	_block(image, rect, _color(ramp, 5))
	var inner: Rect2i = rect.grow_individual(-3, -3, -3, -3)
	_block(image, inner, _color(ramp, 3))
	_block(image, Rect2i(inner.position, Vector2i(inner.size.x, 2)), _color(ramp, 1))
	_block(image, Rect2i(inner.position, Vector2i(2, inner.size.y)), _color(ramp, 2))
	for x: int in range(rect.position.x, rect.end.x):
		_dot(image, x, rect.end.y - 1, _color(ramp, 3))


func _door(image: Image, x: int, foot: int, tone: Color) -> void:
	for y: int in 17:
		for dx: int in range(-6, 7):
			var arch: bool = y > 11 and absi(dx) > 6 - (y - 11)
			if arch and y > 13:
				continue
			var edge: bool = absi(dx) >= 5 or y >= 15
			_dot(image, x + dx, foot - y, _color("sandstone", 2) if edge else tone)
	for dx: int in [-2, 2]:
		for y: int in 13:
			_dot(image, x + dx, foot - y, tone.darkened(0.3))
	_dot(image, x + 4, foot - 6, Color("ffd45e"))


func _window(image: Image, x: int, y: int) -> void:
	_block(image, Rect2i(x - 1, y - 1, 8, 9), _color("sandstone", 2))
	_block(image, Rect2i(x, y, 6, 7), Color("2c2440"))
	_block(image, Rect2i(x, y, 1, 7), Color("4a3f66"))
	_block(image, Rect2i(x - 2, y + 7, 10, 2), _color("plaster", 5))


## Roof beams sticking out of a clay wall.
func _beams(image: Image, from: int, to: int, y: int) -> void:
	for x: int in range(from, to, 9):
		_block(image, Rect2i(x, y, 3, 3), _color("bark", 3))
		_block(image, Rect2i(x, y + 3, 3, 2), Color(SHADE, 0.35))
		_dot(image, x, y, _color("bark", 5))


## A cloth awning over a door: stripes with a scalloped hem.
func _awning(image: Image, rect: Rect2i, tone: Color, dark: Color) -> void:
	for x: int in range(rect.position.x, rect.end.x):
		var stripe: bool = (x - rect.position.x) / 5 % 2 == 0
		var hem: int = 2 if (x - rect.position.x) % 5 in [1, 2, 3] else 0
		for y: int in range(rect.position.y, rect.end.y + hem):
			var key: Color = tone if stripe else Color("f4e4c4")
			if y >= rect.end.y - 1:
				key = dark if stripe else Color("cbb08c")
			elif y == rect.position.y:
				key = key.lightened(0.18)
			_dot(image, x, y, key)


func _house(dome: bool) -> Image:
	var image: Image = _canvas(Vector2i(80, 80))
	if dome:
		_wall(image, Rect2i(5, 40, 70, 39))
		_roof(image, Rect2i(4, 26, 72, 16))
		var center: Vector2 = Vector2(27, 29)
		for y: int in range(5, 33):
			for x: int in range(8, 47):
				var d: Vector2 = (Vector2(x + 0.5, y + 0.5) - center) / Vector2(17, 22)
				if d.length() > 1.0 or y > 31:
					continue
				var tone: float = 0.55 - 0.4 * d.x - 0.35 * d.y
				var step: int = 1 + clampi(int(tone * 5.0), 0, 4)
				_dot(
					image,
					x,
					y,
					[
						Color("1f5f6e"),
						Color("2f8a8c"),
						Color("4fb0a2"),
						Color("84d0b4"),
						Color("c4ecca")
					][step - 1]
				)
		_block(image, Rect2i(9, 31, 36, 3), _color("plaster", 5))
		_block(image, Rect2i(26, 1, 2, 7), Color("d9952b"))
		_block(image, Rect2i(25, 2, 4, 3), Color("ffd860"))
		_door(image, 54, 78, Color("2f6f8c"))
		_window(image, 14, 53)
		_window(image, 30, 53)
		_beams(image, 9, 72, 44)
	else:
		_wall(image, Rect2i(5, 36, 70, 43))
		_roof(image, Rect2i(4, 18, 72, 20))
		_wall(image, Rect2i(44, 14, 27, 16))
		_roof(image, Rect2i(43, 4, 29, 12))
		_door(image, 24, 78, Color("8a4a34"))
		_awning(image, Rect2i(12, 51, 25, 9), Color("d8873a"), Color("9c5426"))
		_window(image, 46, 54)
		_window(image, 60, 54)
		_beams(image, 9, 72, 40)
	_outline(image, _color("plaster", 0))
	return image


## A narrow watch house, three storeys of clay.
func _tower() -> Image:
	var image: Image = _canvas(Vector2i(80, 80))
	_wall(image, Rect2i(18, 20, 44, 59))
	_roof(image, Rect2i(16, 4, 48, 18))
	# Battlements.
	for x: int in range(16, 64, 8):
		_block(image, Rect2i(x, 17, 5, 5), _color("plaster", 5))
		_block(image, Rect2i(x, 21, 5, 2), _color("plaster", 3))
	_beams(image, 22, 60, 26)
	_window(image, 37, 34)
	_window(image, 25, 52)
	_door(image, 48, 78, Color("5a3a6a"))
	_block(image, Rect2i(24, 33, 9, 14), Color("c8464a"))
	_block(image, Rect2i(26, 36, 5, 5), Color("ffd860"))
	_block(image, Rect2i(24, 46, 3, 3), Color("c8464a"))
	_block(image, Rect2i(30, 46, 3, 3), Color("c8464a"))
	_outline(image, _color("plaster", 0))
	return image


# --- Stalls, tents, ruins ------------------------------------------------------------------


func _stall(tone: Color, dark: Color) -> Image:
	var image: Image = _canvas(Vector2i(48, 48))
	for x: int in [4, 41]:
		_block(image, Rect2i(x, 18, 3, 28), _color("bark", 3))
		_block(image, Rect2i(x + 2, 18, 1, 28), _color("bark", 1))
	_block(image, Rect2i(3, 33, 42, 3), _color("bark", 5))
	_block(image, Rect2i(4, 36, 40, 10), _color("bark", 3))
	for x: int in range(4, 44, 8):
		_block(image, Rect2i(x, 36, 1, 10), _color("bark", 1))
	# Baskets of fruit, spice and bread.
	var goods: Array = [Color("e8a03a"), Color("c8374a"), Color("8fb84a"), Color("d8b87a")]
	for i: int in 4:
		var x: int = 7 + i * 9
		_block(image, Rect2i(x, 29, 8, 4), _color("bark", 2))
		for dx: int in 7:
			_dot(image, x + dx, 28 - (dx % 2), goods[i])
			_dot(image, x + dx, 28, (goods[i] as Color).darkened(0.2))
	_awning(image, Rect2i(1, 7, 46, 13), tone, dark)
	_outline(image, _color("bark", 0))
	return image


## A hide tent on crossed poles.
func _tent() -> Image:
	var image: Image = _canvas(Vector2i(48, 48))
	for pole: Array in [[Vector2(27, 9), Vector2(20, 1)], [Vector2(21, 9), Vector2(28, 1)]]:
		_branch(image, pole[0], pole[1], 1.0, 0.8, "bark")
	for y: int in range(7, 46):
		var t: float = (y - 7) / 38.0
		var half: float = lerpf(2.0, 21.0, pow(t, 0.8))
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24.0) / half
			var step: int = 4 if u < -0.45 else (3 if u < 0.35 else 2)
			if y in [22, 23, 38]:
				step = 5 if posmod(x, 4) < 2 else 1
			_dot(image, x, y, _color("redrock", step))
			# The open flap.
			if t > 0.42 and absf(x - 24.0) < (t - 0.42) * 13.0:
				_dot(image, x, y, Color("2a1a2c"))
	_outline(image, _color("redrock", 0))
	return image


## What is left of a gateway: two carved piers and a broken lintel.
func _arch() -> Image:
	var image: Image = _canvas(Vector2i(80, 80))
	for pier: Array in [[8, 18], [54, 26]]:
		var rect: Rect2i = Rect2i(pier[0], pier[1], 18, 78 - pier[1])
		_stones(image, rect)
		_block(image, Rect2i(pier[0] - 3, 70, 24, 9), _color("sandstone", 3))
		_block(image, Rect2i(pier[0] - 3, 70, 24, 2), _color("sandstone", 5))
	_stones(image, Rect2i(5, 10, 44, 12))
	_block(image, Rect2i(5, 9, 44, 2), _color("sandstone", 5))
	# The sun over the door.
	for y: int in range(-4, 5):
		for x: int in range(-4, 5):
			if Vector2(x, y).length() < 4.4:
				_dot(image, 26 + x, 16 + y, Color("d9952b") if x + y > 1 else Color("ffd860"))
	_stones(image, Rect2i(35, 72, 12, 7))
	_outline(image, _color("sandstone", 0))
	return image


## Cut stone in courses.
func _stones(image: Image, rect: Rect2i) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		var course: int = (y - rect.position.y) / 6
		for x: int in range(rect.position.x, rect.end.x):
			var u: float = (x - rect.position.x) / float(rect.size.x)
			var step: int = 4 if u < 0.35 else (3 if u < 0.75 else 2)
			if (y - rect.position.y) % 6 == 5:
				step -= 1
			if posmod(x + course * 5, 10) == 0:
				step -= 1
			_dot(image, x, y, _color("sandstone", maxi(1, step)))


func _obelisk() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	for y: int in range(4, 72):
		var half: float = lerpf(5.0, 8.0, (y - 14) / 58.0) if y >= 14 else (y - 4) * 0.5
		for x: int in range(ceili(24 - half), floori(24 + half)):
			var step: int = 4 if x < 23 else 2
			_dot(
				image,
				x,
				y,
				(
					Color("ffd860")
					if y < 14 and x < 23
					else (Color("d9952b") if y < 14 else _color("sandstone", step))
				)
			)
	# Marks nobody reads any more.
	for i: int in 5:
		var y: int = 22 + i * 9
		_block(image, Rect2i(19, y, 3, 1), _color("sandstone", 1))
		_block(image, Rect2i(18 + i % 2, y + 2, 1 + i % 3, 2), _color("sandstone", 2))
		_dot(image, 21, y + 3, Color("4fb0a2"))
	_block(image, Rect2i(12, 70, 24, 9), _color("sandstone", 3))
	_block(image, Rect2i(12, 70, 24, 2), _color("sandstone", 5))
	_outline(image, _color("sandstone", 0))
	return image


# --- The ship (144×112), seen from its side -------------------------------------------------


## `cloth` and `shade`: the sail's colors; `sign`: what is painted on it (sun, moon, wave, gull).
func ship(cloth: Color, shade: Color, sign: StringName) -> Image:
	var image: Image = _canvas(Vector2i(144, 112))
	_branch(image, Vector2(70, 84), Vector2(70, 5), 2.2, 1.6, "bark")
	_branch(image, Vector2(118, 78), Vector2(142, 60), 1.8, 1.0, "bark")
	# The sail: full of wind, sewn from three cloths, with a sun on it.
	for y: int in range(12, 66):
		var t: float = (y - 12) / 53.0
		var belly: float = 9.0 * sin(PI * t)
		var left: float = lerpf(44.0, 36.0, t) + belly * 0.35
		var right: float = lerpf(96.0, 104.0, t) + belly
		for x: int in range(int(left), int(right)):
			var u: float = (x - left) / (right - left)
			var key: Color = cloth if u < 0.6 else shade
			if absf(u - 0.33) < 0.012 or absf(u - 0.66) < 0.012:
				key = shade.darkened(0.15)
			if y < 15 or y > 62:
				key = key.darkened(0.12)
			_dot(image, x, y, _sail_sign(sign, Vector2(x - (72.0 + belly * 0.6), y - 38.0), key))
	_branch(image, Vector2(40, 12), Vector2(100, 12), 1.5, 1.5, "bark")
	_block(image, Rect2i(71, 2, 16, 6), Color("c8464a"))
	_block(image, Rect2i(82, 4, 5, 2), Color(0, 0, 0, 0))
	# The hull: a stern castle on the left, planks, a gold line and the water.
	for y: int in range(62, 104):
		var t: float = (y - 62) / 41.0
		var left: float = 14.0 + 13.0 * t * t
		var right: float = 129.0 - 26.0 * pow(t, 1.6)
		for x: int in range(int(left), int(right)):
			var rail: float = 74.0
			if x < 42:
				rail = 62.0
			elif x > 108:
				rail = 74.0 - (x - 108) * 0.45
			if y < rail:
				continue
			var depth: int = int(y - rail)
			var step: int = 4 if depth < 10 else (3 if depth < 20 else 2)
			if depth < 2:
				step = 5
			elif depth % 5 == 4:
				step -= 1
			if posmod(x * 3 + (depth / 5) * 17, 46) == 0:
				step -= 1
			var key: Color = _color("bark", maxi(1, step))
			if depth in [10, 11]:
				key = Color("d9952b") if depth == 11 else Color("ffd860")
			_dot(image, x, y, key)
	for x: int in [22, 32]:
		_block(image, Rect2i(x, 66, 5, 5), Color("ffcf6a"))
		_block(image, Rect2i(x + 2, 66, 1, 5), _color("bark", 1))
	for x: int in range(50, 106, 14):
		_block(image, Rect2i(x, 90, 4, 3), _color("bark", 0))
	_outline(image, _color("bark", 0))
	# Ropes from the masthead.
	for rope: Array in [[Vector2(70, 8), Vector2(18, 62)], [Vector2(70, 8), Vector2(139, 61)]]:
		for i: int in 60:
			var at: Vector2 = (rope[0] as Vector2).lerp(rope[1], i / 59.0)
			if image.get_pixelv(Vector2i(at)).a < 0.1:
				image.set_pixelv(Vector2i(at), _color("bark", 1))
	# Foam along the waterline.
	for x: int in range(22, 112):
		if posmod(x * 5, 17) < 11:
			_dot(image, x, 104 + (1 if posmod(x, 9) < 4 else 0), Color("96d6ec"))
		_dot(image, x, 106, Color(Color("1e3e70"), 0.55))
	return image


## The color of a sail `at` this far from the middle of its sign, `cloth` outside it.
func _sail_sign(sign: StringName, at: Vector2, cloth: Color) -> Color:
	var d: float = at.length()
	match sign:
		&"sun":
			if d < 11.0:
				return Color("d8703a") if d < 8.0 else Color("ffc24d")
			if d < 16.0 and int(rad_to_deg(at.angle()) + 360) % 45 < 14:
				return Color("ffc24d")
		&"moon":
			var star: bool = at.distance_to(Vector2(6, -2)) < 1.8
			if star or (d < 12.0 and at.distance_to(Vector2(5, -3)) > 10.0):
				return Color("ffe08a") if star else Color("f4ecc8")
		&"gull":
			var wing: float = absf(at.x)
			var arc: float = -7.0 * sin(clampf(wing / 13.0, 0.0, 1.0) * PI * 0.8)
			if wing < 14.0 and absf(at.y - arc) < 2.6 - wing * 0.12:
				return Color("33415e")
		&"leaf":
			var along: float = (at.x + at.y) * 0.7
			var across: float = absf(at.x - at.y) * 0.7
			if absf(along) < 13.0 and across < 6.5 * cos(along / 13.0 * PI * 0.5):
				cloth = Color("2c6448") if across < 0.9 else Color("d6ee92")
		&"kettle":
			if at.distance_to(Vector2(0, 3)) < 9.0 or absf(at.x) < 2.0 and absf(at.y + 7.5) < 3.0:
				cloth = Color("f0f4f8") if at.x < 3.0 else Color("c4d2e0")
			if absf(at.x - 10.5) < 2.5 and absf(at.y - 1.0) < 2.0:
				cloth = Color("f0f4f8")
			if at.y < -11.0 and at.y > -18.0 and absf(at.x - 2.0 * sin(at.y * 0.8)) < 1.2:
				cloth = Color("f0f4f8")
		&"anchor":
			var shank: bool = absf(at.x) < 1.6 and absf(at.y) < 12.0
			var stock: bool = absf(at.y + 7.0) < 1.4 and absf(at.x) < 6.0
			var arms: bool = at.y > 2.0 and d > 9.0 and d < 12.5
			if shank or stock or arms or absf(at.distance_to(Vector2(0, -14)) - 2.6) < 1.1:
				cloth = Color("2c4a78")
		&"apple":
			if at.distance_to(Vector2(0, 2)) < 9.5 or at.distance_to(Vector2(0, -2)) < 8.0:
				cloth = Color("c83a40") if at.x < 4.0 else Color("8c1e34")
			if absf(at.x - 2.0) < 4.0 and absf(at.y + 13.0) < 2.5:
				cloth = Color("5f9a5c")
		&"lantern":
			if absf(at.x) < 6.0 and at.y > -8.0 and at.y < 8.0:
				cloth = (
					Color("ffcf6a") if absf(at.x) < 4.0 and absf(at.y) < 6.0 else Color("1c1a28")
				)
			if absf(at.x) < 4.0 and absf(at.y + 10.0) < 2.0:
				cloth = Color("1c1a28")
		&"wave":
			if d < 13.0 and posmod(int(at.y + 2.5 * sin(at.x * 0.55)), 8) < 3:
				return Color("f4ecd8")
		&"bone":
			var shaft: bool = absf(at.x + at.y) < 2.2 and absf(at.x - at.y) < 18.0
			var shaft2: bool = absf(at.x - at.y) < 2.2 and absf(at.x + at.y) < 18.0
			var knobs: bool = absf(absf(at.x) - 9.0) < 2.6 and absf(absf(at.y) - 9.0) < 2.6
			if shaft or shaft2 or knobs:
				cloth = Color("5a4a3a")
		&"gear":
			var tooth: bool = d < 14.0 and int(rad_to_deg(at.angle()) + 360) % 40 < 18
			if (d < 10.5 or tooth) and d > 4.0:
				cloth = Color("d8a040") if at.x + at.y < 2.0 else Color("8a5a1c")
		&"kite":
			if absf(at.x) / 9.0 + absf(at.y) / (13.0 if at.y > 0.0 else 9.0) <= 1.0:
				cloth = Color("d8523c") if at.x < 0.0 else Color("a8342c")
			if at.y > 13.0 and at.y < 20.0 and absf(at.x - 2.0 * sin(at.y * 0.7)) < 1.0:
				cloth = Color("d8523c")
	return cloth
