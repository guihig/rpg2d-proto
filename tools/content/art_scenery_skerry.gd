extends RefCounted
## The Skerrows' part of the scenery sheet (see art_scenery.gd for the style): trees bent
## by the wind, gorse and heather, standing stones, houses under upturned boats and sods,
## a bell in its frame, a beacon, a wreck. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("2c2440")
const ROPE: Color = Color("d9bf8e")

var _art: Object
var _props: Object
## art_scenery_amber.gd for its ship and stall, art_scenery_harbor.gd for walls.
var _amber: Object
var _harbor: Object


func _init(art: Object, props: Object, amber: Object, harbor: Object) -> void:
	_art = art
	_props = props
	_amber = amber
	_harbor = harbor


func paint(sheet: Image) -> void:
	_put(sheet, "windpine_a", _windpine(0))
	_put(sheet, "windpine_b", _windpine(1))
	_put(sheet, "thorn_a", _thorn(0, false))
	_put(sheet, "thorn_b", _thorn(1, false))
	_put(sheet, "rowan_a", _thorn(0, true))
	_put(sheet, "menhir_a", _menhir(0))
	_put(sheet, "menhir_b", _menhir(1))
	_put(sheet, "gorse_a", _shrub([[Vector2(16, 22.5), Vector2(11, 7.5)]], "gorse"))
	_put(
		sheet,
		"gorse_b",
		_shrub([[Vector2(21, 23.5), Vector2(8, 6)], [Vector2(11, 22.5), Vector2(8, 7)]], "gorse")
	)
	_put(sheet, "heather_bush_a", _shrub([[Vector2(16, 24), Vector2(11, 5.5)]], "heather"))
	_put(
		sheet,
		"heather_bush_b",
		_shrub(
			[[Vector2(10, 24.5), Vector2(7, 4.5)], [Vector2(20, 23.5), Vector2(9, 5.5)]], "heather"
		)
	)
	_put(sheet, "sealstone_a", _boulders([[16, 22.5, 11, 7.5]]))
	_put(sheet, "sealstone_b", _boulders([[11, 23, 7.5, 6.5], [22, 25.5, 6, 4]]))
	_put(sheet, "whalebone_a", _whalebone())
	_put(sheet, "lobster_pot_a", _pots([Vector2i(8, 17)]))
	_put(sheet, "lobster_pot_b", _pots([Vector2i(14, 12), Vector2i(3, 18), Vector2i(17, 19)]))
	_put(sheet, "kelp_a", _kelp())
	_plants(sheet)
	_put(sheet, "house_boat", _house_boat())
	_put(sheet, "house_turf", _house_turf())
	_put(sheet, "net_rack", _net_rack())
	_put(sheet, "stall_fish", _stall())
	_put(sheet, "bell_frame", _bell_frame())
	_put(sheet, "beacon", _beacon())
	_put(sheet, "ship_gull", _amber.call(&"ship", Color("e8dcc4"), Color("bfae9a"), &"gull"))
	_put(sheet, "wreck", _wreck())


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


func _boulders(rocks: Array) -> Image:
	return _props.call(&"_boulders", rocks, "skerry", true)


## A thin line of one color.
func _line(image: Image, a: Vector2, b: Vector2, value: Color) -> void:
	var length: int = maxi(1, ceili(maxf(absf(a.x - b.x), absf(a.y - b.y))))
	for i: int in length + 1:
		var at: Vector2i = Vector2i(a.lerp(b, i / float(length)).round())
		_dot(image, at.x, at.y, value)


# --- Trees -------------------------------------------------------------------------------


## Bent for good by the west wind: all its boughs stream to the right.
func _windpine(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	var top: Vector2 = [Vector2(28, 17), Vector2(26, 22)][variant]
	var knee: Vector2 = Vector2(19, 42)
	_branch(trunk, knee, top, 2.6, 1.2, "bark")
	_branch(trunk, Vector2(23, 60), knee, 3.2, 2.6, "bark")
	for foot: float in [16.5, 30.0]:
		_branch(trunk, Vector2(foot, 60.5), Vector2(23, 54), 1.0, 2.0, "bark")
	var crown: Image = _canvas(TREE)
	var tiers: Array = [
		[[21, 41, 23, 5.0], [22, 33, 21, 5.0], [24, 25, 17, 4.5], [26, 17, 12, 4.0]],
		[[20, 43, 24, 5.0], [22, 35, 19, 5.0], [24, 27, 15, 4.5], [25, 20, 10, 3.5]],
	][variant]
	for tier: Array in tiers:
		_bough(crown, Vector2(tier[0], tier[1]), tier[2], tier[3])
	_outline(trunk, _color("bark", 0))
	_outline(crown, _color("wpine", 0))
	trunk.blend_rect(crown, Rect2i(Vector2i.ZERO, TREE), Vector2i.ZERO)
	return trunk


## One flat cushion of needles from `at`, `reach` px downwind and a third of it upwind.
func _bough(image: Image, at: Vector2, reach: float, tall: float) -> void:
	for x: int in range(floori(at.x - reach * 0.45), ceili(at.x + reach)):
		var u: float = (x + 0.5 - at.x) / reach
		var t: float = (u + 0.45) / 1.45
		var thick: float = tall * sqrt(maxf(0.0, sin(PI * pow(t, 0.75))))
		var middle: float = at.y - 3.5 * t * t + 1.2 * sin(x * 0.9)
		var notch: float = 1.8 * absf(sin(x * 0.62 + at.y))
		for y: int in range(roundi(middle - thick), roundi(middle + thick * 0.75 + notch * t)):
			var down: float = (y - middle + thick) / maxf(1.0, thick * 1.75)
			var tone: float = 0.86 - 0.62 * down - 0.12 * t
			if posmod(x * 5 + y * 3, 11) == 0:
				tone -= 0.2
			_dot(image, x, y, _color("wpine", _art.call(&"step_for", clampf(tone, 0.0, 0.99))))


## A crooked little thorn tree; as a rowan it is hung with red berries.
func _thorn(variant: int, berries: bool) -> Image:
	var trunk: Image = _canvas(TREE)
	var lean: float = [5.0, 8.0][variant]
	var fork: Vector2 = Vector2(21, 44)
	_branch(trunk, fork, Vector2(23 + lean, 28), 2.0, 1.0, "grey")
	_branch(trunk, fork, Vector2(13, 32), 1.6, 0.8, "grey")
	_branch(trunk, Vector2(23, 60), fork, 3.0, 2.2, "grey")
	for foot: float in [17.0, 29.5]:
		_branch(trunk, Vector2(foot, 60.5), Vector2(23, 55), 0.9, 1.8, "grey")
	var crown: Image = _canvas(TREE)
	var ramp: String = "leaf" if berries else "thorn"
	var lobes: Array = [
		[
			[Vector2(27, 21), Vector2(12, 9)],
			[Vector2(15, 29), Vector2(9, 7)],
			[Vector2(33, 31), Vector2(11, 7)],
		],
		[
			[Vector2(30, 24), Vector2(12, 8)],
			[Vector2(16, 30), Vector2(10, 7)],
			[Vector2(36, 32), Vector2(9, 6)],
		],
	][variant]
	for entry: Array in lobes:
		_art.call(&"lobe", crown, entry[0], entry[1], ramp, 3.4)
	if berries:
		for at: Vector2i in [
			Vector2i(20, 17),
			Vector2i(31, 21),
			Vector2i(25, 26),
			Vector2i(12, 27),
			Vector2i(35, 31),
			Vector2i(18, 32),
			Vector2i(28, 34),
		]:
			_block(crown, Rect2i(at, Vector2i(3, 2)), Color("c8374a"))
			_dot(crown, at.x + 1, at.y + 2, Color("8c2440"))
			_dot(crown, at.x, at.y, Color("ffb09a"))
	return _art.call(&"_assemble", trunk, crown, "grey", ramp)


## A standing stone with a ring cut into it.
func _menhir(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: float = [14.0, 24.0][variant]
	var lean: float = [2.0, -3.0][variant]
	for y: int in range(int(top), 61):
		var t: float = (y - top) / (60.0 - top)
		var half: float = lerpf(6.5, 10.0, t) * sqrt(minf(1.0, t * 9.0 + 0.1))
		var middle: float = 24.0 + lean * (1.0 - t) + 0.8 * sin(y * 0.5)
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var u: float = (x - middle) / half
			var step: int = 4 if u < -0.35 else (3 if u < 0.4 else 2)
			if t < 0.1 and u < 0.4:
				step = 5
			if posmod(x * 7 + y * 13, 23) == 0:
				step -= 1
			_dot(image, x, y, _color("skerry", step))
	var ring: Vector2 = Vector2(24.0 + lean * 0.6, top + 15.0)
	for angle: int in 28:
		var at: Vector2 = ring + Vector2.from_angle(angle * TAU / 28.0) * 4.2
		_dot(image, int(at.x), int(at.y), _color("skerry", 1))
	_dot(image, int(ring.x), int(ring.y), _color("skerry", 1))
	for i: int in 9:  # lichen
		var at: Vector2i = Vector2i(17 + posmod(i * 8, 13), int(top) + 24 + posmod(i * 5, 17))
		if _filled(image, at.x, at.y) and _filled(image, at.x + 1, at.y):
			_dot(image, at.x, at.y, _color("gorse", 4))
			_dot(image, at.x + 1, at.y, _color("gorse", 3))
	_outline(image, _color("skerry", 0))
	# Turf around its foot.
	for x: int in range(12, 37, 3):
		for i: int in 3 + posmod(x, 3):
			_dot(image, x + i / 2, 61 - i, _color("sod", 2 + i / 2))
	return image


# --- Props (32×32) ------------------------------------------------------------------------


func _shrub(lobes: Array, ramp: String) -> Image:
	var image: Image = _canvas(PROP)
	# Green below, flowers on top.
	for entry: Array in lobes:
		var at: Vector2 = entry[0]
		var radii: Vector2 = entry[1]
		_art.call(&"lobe", image, at + Vector2(0, 1), radii, "thorn", 3.0)
		_art.call(&"lobe", image, at - Vector2(0.5, 1.5), radii - Vector2(1.5, 2), ramp, 2.2)
	_outline(image, _color("thorn", 0))
	return image


## Two jaw bones of a whale, set up as an arch and half sunk.
func _whalebone() -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(5, 29), Vector2(8, 14), 2.0, 1.7, "chalk")
	_branch(image, Vector2(8, 14), Vector2(15, 5), 1.7, 0.9, "chalk")
	_branch(image, Vector2(27, 29), Vector2(24, 14), 2.0, 1.7, "chalk")
	_branch(image, Vector2(24, 14), Vector2(17, 5), 1.7, 0.9, "chalk")
	_outline(image, _color("chalk", 0))
	return image


## Wicker lobster pots; `spots` are their top-left corners.
func _pots(spots: Array) -> Image:
	var image: Image = _canvas(PROP)
	for at: Vector2i in spots:
		var pot: Image = _canvas(PROP)
		for y: int in 11:
			var cut: int = 3 if y == 0 else (1 if y < 3 else 0)
			for x: int in range(cut, 14 - cut):
				var gap: bool = x % 3 == 1 and y % 3 != 0 and y > 1
				var step: int = 1 if gap else (4 if y < 4 or x < 3 else 3)
				_dot(pot, at.x + x, at.y + y, _color("bark", step))
		_block(pot, Rect2i(at + Vector2i(5, 5), Vector2i(4, 4)), NIGHT)
		_outline(pot, _color("bark", 0))
		image.blend_rect(pot, Rect2i(Vector2i.ZERO, PROP), Vector2i.ZERO)
	return image


## Kelp the storm threw up.
func _kelp() -> Image:
	var image: Image = _canvas(PROP)
	for ribbon: Array in [
		[Vector2(4, 27), 0.0], [Vector2(6, 23), 1.7], [Vector2(5, 29), 3.1], [Vector2(9, 25), 4.4]
	]:
		var from: Vector2 = ribbon[0]
		for i: int in 21:
			var y: int = int(from.y + 2.2 * sin(i * 0.5 + ribbon[1]))
			for w: int in 3:
				_dot(image, int(from.x) + i, y + w, _color("bog", [4, 3, 2][w]))
	_outline(image, _color("bog", 0))
	return image


# --- Ground plants (16×16) ------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "thrift_a", _thrift([Vector2i(4, 6), Vector2i(10, 8)]))
	_put(sheet, "thrift_b", _thrift([Vector2i(3, 9), Vector2i(8, 5), Vector2i(12, 10)]))
	_put(sheet, "thrift_c", _thrift([Vector2i(7, 7)]))
	_put(sheet, "heather_a", _heather([[4, 6], [7, 8], [10, 6]]))
	_put(sheet, "heather_b", _heather([[6, 5], [9, 7]]))
	_put(sheet, "heather_c", _heather([[3, 5], [6, 7], [9, 6], [12, 5]]))
	_put(sheet, "shingle_a", _pebbles([Vector2i(3, 5), Vector2i(8, 9), Vector2i(11, 4)]))
	_put(sheet, "shingle_b", _pebbles([Vector2i(5, 8), Vector2i(10, 11)]))
	_put(sheet, "seagrass_a", _blades([[5, 7, 3], [7, 8, 4], [9, 6, 4]], "sod", 13))
	_put(sheet, "seagrass_b", _blades([[4, 5, 3], [7, 7, 4]], "sod", 12))
	_put(sheet, "seagrass_c", _blades([[3, 6, 3], [6, 8, 4], [8, 7, 4], [10, 5, 3]], "sod", 13))


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


## Sea thrift: pink buttons on a green cushion.
func _thrift(spots: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		_block(image, Rect2i(at.x - 2, at.y + 4, 5, 2), _color("sod", 1))
		_block(image, Rect2i(at.x - 1, at.y + 3, 3, 1), _color("sod", 2))
		_dot(image, at.x, at.y + 2, _color("sod", 2))
		_block(image, Rect2i(at.x - 1, at.y - 1, 3, 3), Color("e58ab4"))
		_dot(image, at.x - 1, at.y - 1, Color("ffd0e2"))
		_dot(image, at.x + 1, at.y + 1, Color("b45a8c"))
	return image


func _heather(stalks: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for stalk: Array in stalks:
		for i: int in stalk[1]:
			var at: Vector2i = Vector2i(stalk[0] + i / 4, 13 - i)
			if i < stalk[1] / 2:
				_dot(image, at.x, at.y, _color("thorn", 1))
			else:
				_dot(image, at.x, at.y, _color("heather", 4 if i % 2 == 0 else 3))
				_dot(image, at.x + 1, at.y, _color("heather", 2))
	return image


func _pebbles(spots: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for i: int in spots.size():
		var at: Vector2i = spots[i]
		var wide: int = 3 + i % 2
		_block(image, Rect2i(at, Vector2i(wide, 2)), _color("chalk", 3 + i % 2))
		_block(image, Rect2i(at + Vector2i(0, 2), Vector2i(wide, 1)), _color("chalk", 1))
		_dot(image, at.x, at.y, _color("chalk", 5))
	return image


# --- Houses (80×80) -------------------------------------------------------------------------


## A cottage whose roof is a boat that has caught enough fish, keel to the sky.
func _house_boat() -> Image:
	var image: Image = _canvas(HOUSE)
	_harbor.call(&"_chimney", image, 55, 8, 26)
	_harbor.call(&"_wall", image, Rect2i(9, 46, 62, 33), [9, 48, 68] as Array[int])
	for y: int in range(14, 49):
		var t: float = (y - 14) / 34.0
		var half: float = 37.0 * pow(t, 0.42)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			# Strakes run along the hull and close up toward its ends.
			var plank: float = t * 6.0 + 1.3 * u * u
			var step: int = 4 if u < 0.15 else 3
			if fposmod(plank, 1.0) < 0.2:
				step -= 2
			elif posmod(x + int(plank) * 19, 31) == 0:
				step -= 1
			var ramp: String = "teal" if plank < 3.0 else "chalk"
			if ramp == "chalk" and plank >= 5.2:
				ramp = "brick"
			_dot(image, x, y, _color(ramp, clampi(step, 1, 5)))
	# The keel along the top, and the gunwale over the eaves.
	_block(image, Rect2i(24, 12, 32, 3), _color("bark", 3))
	_block(image, Rect2i(24, 12, 32, 1), _color("bark", 5))
	_block(image, Rect2i(3, 48, 74, 3), _color("bark", 4))
	_block(image, Rect2i(3, 50, 74, 1), _color("bark", 1))
	_harbor.call(&"_door", image, 33, 78, _color("teal", 3))
	_harbor.call(&"_window", image, 55, 58, _color("teal", 3), true)
	_window_round(image, Vector2(17.5, 63.5))
	_outline(image, _color("bark", 0))
	return image


func _window_round(image: Image, at: Vector2) -> void:
	for y: int in range(-6, 7):
		for x: int in range(-6, 7):
			var d: float = Vector2(x, y).length()
			if d < 6.2:
				var key: Color = _color("bark", 2) if d > 4.4 or x == 0 or y == 0 else GLOW
				_dot(image, int(at.x) + x, int(at.y) + y, key)


## A long, low house of field stones under a roof of growing sods.
func _house_turf() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(50, 79):
		for x: int in range(6, 74):
			var row: int = (y - 50) / 5
			var across: int = posmod(x + row * 5 + (row % 2) * 3, 11)
			var step: int = 4 if across < 6 else 3
			if (y - 50) % 5 == 4 or across == 10:
				step = 1
			elif y > 73:
				step -= 1
			_dot(image, x, y, _color("skerry", step))
	for y: int in range(20, 54):
		var t: float = (y - 20) / 33.0
		var half: float = lerpf(26.0, 38.0, pow(t, 0.7))
		var sag: float = 2.5 * sin(PI * 0.5)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var hem: float = 51.0 + 2.0 * sin(x * 0.9) + 1.2 * sin(x * 2.3)
			var rise: float = 20.0 + sag * (1.0 - absf(x - 40.0) / 38.0)
			if y > hem or y < rise:
				continue
			var tone: float = 0.82 - 0.42 * t - 0.16 * (x - 40.0) / half
			tone += 0.1 * sin(x * 0.8 + y * 1.7) * sin(y * 0.6)
			if y > hem - 3.0:
				tone -= 0.28
			_dot(image, x, y, _color("sod", _art.call(&"step_for", clampf(tone, 0.0, 0.99))))
	for i: int in 13:  # what grows up there
		var at: Vector2i = Vector2i(12 + posmod(i * 23, 57), 25 + posmod(i * 11, 20))
		if _filled(image, at.x, at.y):
			_dot(image, at.x, at.y, Color("f4f0e4") if i % 3 > 0 else Color("e58ab4"))
			_dot(image, at.x, at.y + 1, _color("sod", 1))
	# Ropes with stones hold the sods down in a gale.
	for x: int in [22, 40, 58]:
		_line(image, Vector2(x, 22), Vector2(x, 52), ROPE)
		_block(image, Rect2i(x - 1, 52, 4, 4), _color("skerry", 5))
	_harbor.call(&"_chimney", image, 18, 10, 26)
	_harbor.call(&"_door", image, 49, 78, _color("brick", 3))
	_harbor.call(&"_window", image, 24, 61, _color("brick", 3), true)
	_outline(image, _color("skerry", 0))
	return image


## Nets and split fish drying on poles.
func _net_rack() -> Image:
	var image: Image = _canvas(Vector2i(48, 48))
	for x: int in [4, 42]:
		_branch(image, Vector2(x, 46), Vector2(x, 12), 1.5, 1.2, "bark")
	_branch(image, Vector2(1, 14), Vector2(46, 14), 1.2, 1.2, "bark")
	for x: int in range(6, 27):
		var foot: int = 36 + int(3.0 * sin(x * 0.45))
		for y: int in range(16, foot):
			if posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0:
				_dot(image, x, y, ROPE if y < foot - 2 else ROPE.darkened(0.3))
	for x: int in range(29, 41, 5):
		_block(image, Rect2i(x, 17, 3, 9), _color("chalk", 4))
		_block(image, Rect2i(x + 2, 18, 1, 8), _color("chalk", 2))
		_block(image, Rect2i(x, 26, 3, 1), _color("chalk", 1))
		_dot(image, x, 28, _color("chalk", 3))
		_dot(image, x + 2, 28, _color("chalk", 3))
	_outline(image, _color("bark", 0))
	return image


## The market stall with the morning's catch on it.
func _stall() -> Image:
	var image: Image = _amber.call(&"_stall", Color("4f9a86"), Color("e8dcc4"))
	for i: int in 5:
		var at: Vector2i = Vector2i(7 + i * 7, 28)
		_block(image, Rect2i(at, Vector2i(6, 4)), _color("skerry", 5 if i % 2 == 0 else 4))
		_block(image, Rect2i(at + Vector2i(0, 3), Vector2i(6, 1)), _color("skerry", 2))
		_dot(image, at.x + 1, at.y + 1, NIGHT)
	return image


## A bell taller than its ringer, hung between two posts.
func _bell_frame() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	for post: Array in [[8, 5], [40, 43]]:
		_branch(image, Vector2(post[1], 77), Vector2(post[0], 20), 2.4, 2.0, "bark")
	_branch(image, Vector2(3, 20), Vector2(45, 20), 2.4, 2.4, "bark")
	# A little roof of shingles over it.
	for y: int in range(6, 18):
		var half: float = 6.0 + (y - 6) * 1.45
		for x: int in range(ceili(24 - half), floori(24 + half)):
			var step: int = 4 if x < 24 else 3
			_dot(image, x, y, _color("slate", step - (1 if (y - 6) % 4 == 3 else 0)))
	for y: int in range(24, 56):
		var t: float = (y - 24) / 31.0
		var half: float = 5.0 + 5.0 * sqrt(t) + 4.0 * pow(t, 5.0)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24.0) / half
			var step: int = (
				5 if u > -0.65 and u < -0.35 else (4 if u < 0.1 else (3 if u < 0.6 else 2))
			)
			if y in [32, 47, 48]:
				step -= 1
			_dot(
				image,
				x,
				y,
				[
					Color("5a3a20"),
					Color("7c4f22"),
					Color("a56c2a"),
					Color("c98f38"),
					Color("e6b850"),
					Color("fbe598"),
				][step]
			)
	_block(image, Rect2i(22, 56, 4, 5), Color("5a3a20"))
	_line(image, Vector2(24, 61), Vector2(26, 70), ROPE)
	_outline(image, _color("bark", 0))
	return image


## An iron basket of fire on a cairn.
func _beacon() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	for y: int in range(44, 78):
		var half: float = lerpf(8.0, 14.0, (y - 44) / 33.0)
		for x: int in range(ceili(24 - half), floori(24 + half)):
			var row: int = (y - 44) / 5
			var joint: bool = (y - 44) % 5 == 4 or posmod(x + row * 6, 9) == 0
			var step: int = 1 if joint else (4 if x < 22 else (3 if x < 30 else 2))
			_dot(image, x, y, _color("skerry", step))
	for y: int in range(14, 38):
		var t: float = (y - 14) / 23.0
		var half: float = 8.0 * pow(sin(PI * clampf(t * 0.72 + 0.03, 0.0, 1.0)), 1.1)
		half += 1.3 * sin(y * 1.3)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = absf(x - 24.0) / maxf(half, 1.0)
			var key: Color = Color("e0522f") if u > 0.7 else Color("ff9a3c")
			if u < 0.45 and t > 0.35:
				key = Color("ffe08a")
			_dot(image, x, y, key)
	_block(image, Rect2i(14, 35, 20, 2), _color("char", 4))
	_block(image, Rect2i(15, 41, 18, 3), _color("char", 3))
	for x: int in range(15, 34, 6):
		_block(image, Rect2i(x, 36, 2, 7), _color("char", 4))
	_outline(image, _color("char", 0))
	return image


## What a storm left of a ship: ribs, a keel and a broken mast.
func _wreck() -> Image:
	var image: Image = _canvas(Vector2i(144, 112))
	_branch(image, Vector2(12, 98), Vector2(132, 92), 3.4, 2.6, "grey")
	for i: int in 9:
		var x: float = 20.0 + i * 12.0
		var tall: float = [22.0, 34.0, 42.0, 30.0, 46.0, 40.0, 24.0, 36.0, 20.0][i]
		_branch(image, Vector2(x, 96), Vector2(x - 5, 96 - tall * 0.55), 2.2, 1.8, "grey")
		_branch(
			image, Vector2(x - 5, 96 - tall * 0.55), Vector2(x + 1, 96 - tall), 1.8, 1.0, "grey"
		)
	# Planks still on the stern side.
	for row: int in 4:
		var y: int = 78 + row * 5
		var end: int = [52, 66, 60, 78][row]
		_block(image, Rect2i(16 + row, y, end - 16, 4), _color("bark", 3 if row % 2 == 0 else 2))
		_block(image, Rect2i(16 + row, y, end - 16, 1), _color("bark", 4))
	_branch(image, Vector2(74, 94), Vector2(92, 28), 2.6, 1.8, "grey")
	_branch(image, Vector2(78, 46), Vector2(106, 52), 1.4, 1.0, "grey")
	for y: int in range(48, 72):  # a rag of sail
		for x: int in range(84, 104 - (y - 48) / 2 - posmod(y * 3, 5)):
			_dot(image, x, y, Color("bfae9a") if x < 94 else Color("9a8c86"))
	_outline(image, _color("grey", 0))
	# Weed and sand along its foot.
	for x: int in range(14, 130):
		if posmod(x * 7, 13) < 7:
			_dot(image, x, 100, _color("bog", 2))
		if posmod(x * 5, 11) < 4:
			_dot(image, x, 99, _color("bog", 3))
	return image
