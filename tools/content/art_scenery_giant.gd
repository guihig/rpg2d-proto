extends RefCounted
## Giantsfall's part of the scenery sheet (see art_scenery.gd for the style): a land grown
## over a fallen giant. Ribs that stand out of the turf like tusks and white birches that
## root in bone in Ribgate; dream willows of the pink moor; frost pines and teeth on the
## Skullcap; red trees veined like a hand held up to a lamp in Heartpit. Slots are in
## scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const POLE: Vector2i = Vector2i(48, 80)
const TALL: Vector2i = Vector2i(80, 112)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const DREAM: Array[Color] = [Color("5a4a9a"), Color("9a8ae0"), Color("e4dcff")]
const PULSE: Array[Color] = [Color("8a1a2a"), Color("e04a4a"), Color("ffb0a0")]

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
		_put(sheet, "ribtree_" + letter, _rib_tree(i))
		_put(sheet, "bonebirch_" + letter, _bone_birch(i))
		_put(sheet, "dreamwillow_" + letter, _dream_willow(i))
		_put(sheet, "frostpine_" + letter, _frost_pine(i))
		_put(sheet, "toothstone_" + letter, _tooth_stone(i))
		_put(sheet, "veintree_" + letter, _vein_tree(i))
		_put(sheet, "bonepile_" + letter, _bone_pile(i))
		_put(sheet, "vertebra_" + letter, _vertebra(i))
		_put(sheet, "heartstone_" + letter, _heart_stone(i))
	_put(sheet, "ribstone_a", _boulders([[16, 22.5, 11, 7.5]], "ribrock"))
	_put(sheet, "ribstone_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "ribrock"))
	_put(sheet, "veinstone_a", _boulders([[15, 22, 10, 8.5]], "veinrock"))
	_put(sheet, "veinstone_b", _boulders([[11, 23, 8, 6.5], [22, 25.5, 6, 4]], "veinrock"))
	_put(sheet, "peatstack_a", _peat_stack())
	_plants(sheet)
	_put(sheet, "house_rib", _house_rib())
	_put(sheet, "house_peat", _house_turf())
	_put(sheet, "house_hide", _house_hide())
	_put(sheet, "stall_giant", _amber.call(&"_stall", Color("d8ccb0"), Color("8a7a60")))
	_put(sheet, "bonelamp", _bone_lamp())
	_put(sheet, "the_knuckle", _the_knuckle())
	_put(sheet, "marrow_well", _marrow_well())
	_put(sheet, "ship_giant", _amber.call(&"ship", Color("e8dcc4"), Color("a89a80"), &"bone"))
	_put(sheet, "great_rib", _great_rib())
	_put(sheet, "the_eye", _the_eye())
	_put(sheet, "the_heart", _the_heart())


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


func _over(image: Image, top: Image) -> void:
	image.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)


func _boulders(rocks: Array, ramp: String) -> Image:
	return _props.call(&"_boulders", rocks, ramp, false)


func _tile() -> Image:
	return _canvas(Vector2i(TILE, TILE))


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


## A bone along a curve from `a` to `b`, bowed by `bow`, round-shaded, with knobbed ends.
func _bone(image: Image, a: Vector2, b: Vector2, bow: Vector2, wide: float, ramp: String) -> void:
	var steps: int = int(a.distance_to(b) * 1.5) + 2
	for i: int in steps + 1:
		var t: float = float(i) / steps
		var at: Vector2 = a.lerp(b, t) + bow * sin(t * PI)
		var half: float = wide * (0.8 + 0.3 * absf(t - 0.5))
		for y: int in range(floori(at.y - half), ceili(at.y + half) + 1):
			for x: int in range(floori(at.x - half), ceili(at.x + half) + 1):
				var u: Vector2 = (Vector2(x, y) - at) / half
				if u.length() > 1.0:
					continue
				var light: float = -0.6 * u.x - 0.6 * u.y
				_dot(image, x, y, _color(ramp, 5 if light > 0.5 else (4 if light > -0.1 else 3)))
	for end: Vector2 in [a, b]:
		_mound(image, end, Vector2(wide * 1.3, wide * 1.1), ramp)


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## A rib of the giant, standing out of the turf and curving over like a tusk.
func _rib_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var side: float = [1.0, -1.0][variant]
	_bone(
		image,
		Vector2(24 - side * 4, 60),
		Vector2(24 + side * 14, 10),
		Vector2(-side * 12, -6),
		3.4,
		"bone"
	)
	for i: int in 4:  # turf and moss still clinging where it came up
		_dot(image, 20 + i * 2, 54 - posmod(i, 2), _color("fellgrass", 3))
	_outline(image, _color("bone", 0))
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "fellgrass")
	return image


## A white birch rooted in bone, so it grew white right through; the leaves are gold.
func _bone_birch(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.0, -1.4][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 20), 3.0, 1.8, "bone")
	_branch(image, Vector2(24 + lean, 32), Vector2(14, 20), 1.4, 0.8, "bone")
	_branch(image, Vector2(24 + lean, 28), Vector2(35, 18), 1.4, 0.8, "bone")
	for y: int in range(24, 60, 5):  # the dark rings of a birch
		_dot(image, 23 + int(lean * (61 - y) / 41.0), y, _color("ribrock", 1))
	_outline(image, _color("bone", 0))
	var crown: Image = _canvas(TREE)
	_mound(crown, Vector2(24 + lean, 16), Vector2(15, 11), "fellgrass")
	for spot: Vector2i in [Vector2i(16, 10), Vector2i(30, 14), Vector2i(22, 22), Vector2i(27, 7)]:
		_dot(crown, spot.x + variant * 2, spot.y, _color("fellgrass", 5))
		_dot(crown, spot.x + variant * 2 + 1, spot.y, _color("fellgrass", 4))
	_outline(crown, _color("fellgrass", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "fellgrass")
	return image


## A willow of the moor, its leaves the blue of a dream; it hums at night.
func _dream_willow(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.4, -1.6][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 24), 3.6, 2.4, "giantbark")
	_branch(image, Vector2(24 + lean, 30), Vector2(11, 19), 1.6, 1.0, "giantbark")
	_branch(image, Vector2(24 + lean, 27), Vector2(37, 18), 1.6, 1.0, "giantbark")
	_outline(image, _color("giantbark", 0))
	var crown: Image = _canvas(TREE)
	_mound(crown, Vector2(24 + lean, 17), Vector2(16, 10), "dreamleaf")
	for i: int in 14:  # fronds down to the peat
		var x: float = 9.0 + i * 2.2 + variant
		var length: int = 12 + posmod(i * 5 + variant * 4, 15)
		for y: int in length:
			var sway: float = sin(y * 0.3 + i * 1.3) * 0.7
			var step: int = 4 if posmod(i, 3) == 0 else (3 if y < length - 3 else 2)
			_dot(crown, roundi(x + sway), 20 + y, _color("dreamleaf", step))
	for spot: Vector2i in [Vector2i(16, 12), Vector2i(30, 15), Vector2i(22, 24)]:
		_dot(crown, spot.x + variant * 2, spot.y, DREAM[2])
	_outline(crown, _color("dreamleaf", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "marrow")
	return image


## A pine on the brow, where the wind is cold enough to frost it white on one side.
func _frost_pine(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [0.6, -0.8][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 10), 2.4, 1.0, "giantbark")
	_outline(image, _color("giantbark", 0))
	var crown: Image = _canvas(TREE)
	for i: int in 6:
		var y: float = 10.0 + i * 7.5
		var reach: float = 4.0 + i * 2.4
		for yy: int in range(int(y), int(y) + 9):
			var t: float = (yy - y) / 9.0
			var half: float = reach * t
			for x: int in range(ceili(24 + lean - half), floori(24 + lean + half) + 1):
				var frost: bool = x < 24 + lean - half * 0.3 and yy < y + 6
				_dot(
					crown, x, yy, _color("snow", 4) if frost else _color("pine", 3 if x < 24 else 2)
				)
	_outline(crown, _color("pine", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "bonedust")
	return image


## A tooth of the giant, as tall as a house, standing where it fell out.
func _tooth_stone(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: int = [14, 20][variant]
	for y: int in range(top, 61):
		var t: float = float(y - top) / (61 - top)
		var half: float = 5.0 + 7.0 * sin(clampf(t * 1.4, 0.0, 1.0) * PI * 0.5)
		if t > 0.75:  # the root splits in two
			var gap: float = (t - 0.75) * 14.0
			half = 11.0
			for x: int in range(ceili(24 - half), floori(24 + half) + 1):
				if absf(x - 24) < gap:
					continue
				_dot(image, x, y, _color("bone", 3 if x < 24 else 2))
			continue
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24) / half
			_dot(image, x, y, _color("bone", 5 if u < -0.4 else (4 if u < 0.3 else 3)))
	for y: int in range(top + 6, top + 22, 4):  # cracks in the enamel
		_dot(image, 22 + variant * 3, y, _color("ribrock", 2))
	_outline(image, _color("bone", 0))
	_mound(image, Vector2(24, 60.5), Vector2(10, 2.4), "bonedust")
	return image


## A tree of the red ground: its branches run like veins, and in the dark it beats.
func _vein_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.0, -1.2][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean, 28), 3.2, 2.0, "veinrock")
	var arms: Array = [
		[[24, 34], [12, 22], [6, 14]],
		[[24, 32], [36, 20], [42, 12]],
		[[24, 30], [22, 16], [18, 6]],
		[[24, 30], [30, 14], [32, 6]],
	]
	for arm: Array in arms:
		var a: Vector2 = Vector2(arm[0][0] + lean, arm[0][1])
		var b: Vector2 = Vector2(arm[1][0] + lean * (1 - variant * 2), arm[1][1])
		var c: Vector2 = Vector2(arm[2][0] + lean * (1 - variant * 2), arm[2][1])
		_branch(image, a, b, 1.6, 1.0, "veinrock")
		_branch(image, b, c, 1.0, 0.6, "veinrock")
	_outline(image, _color("veinrock", 0))
	var leaves: Image = _canvas(TREE)
	for spot: Vector2 in [Vector2(10, 16), Vector2(38, 14), Vector2(20, 8), Vector2(30, 8)]:
		_mound(leaves, spot + Vector2(lean, variant * 2), Vector2(6, 4.5), "flesh")
	_outline(leaves, _color("flesh", 0))
	_over(image, leaves)
	for spot: Vector2i in [Vector2i(12, 15), Vector2i(36, 13), Vector2i(24, 7)]:
		_dot(image, spot.x, spot.y, PULSE[1])
	_mound(image, Vector2(24, 60.5), Vector2(9, 2.4), "veinred")
	return image


# --- Props (32×32) ----------------------------------------------------------------------


## Little bones of the giant's fingers and toes, swept into a heap by somebody tidy.
func _bone_pile(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var bones: Array = [
		[[5, 24, 22, 20, 0, -2], [8, 18, 24, 26, 0, 1], [12, 14, 20, 22, 1, -1]],
		[[6, 22, 26, 24, 0, -2], [14, 14, 18, 26, 2, 0]],
	][variant]
	for b: Array in bones:
		var part: Image = _canvas(PROP)
		_bone(part, Vector2(b[0], b[1]), Vector2(b[2], b[3]), Vector2(b[4], b[5]), 1.8, "bone")
		_outline(part, _color("bone", 0))
		_over(image, part)
	return image


## One bone of the giant's back, as big as a cart, half sunk in the ground.
func _vertebra(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 21), Vector2(11 - variant, 7), "bone")
	_bone(image, Vector2(16, 18), Vector2(16, 5 + variant * 2), Vector2.ZERO, 2.2, "bone")
	for side: int in [-1, 1]:
		_bone(
			image,
			Vector2(16 + side * 5, 19),
			Vector2(16 + side * 14, 14),
			Vector2(0, -2),
			1.8,
			"bone"
		)
	_mound(image, Vector2(16, 22), Vector2(3.5, 2.5), "ribrock")
	_outline(image, _color("bone", 0))
	return image


## A lump of red stone that is warm to the touch, and beats if you wait long enough.
func _heart_stone(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_mound(image, Vector2(16, 21), Vector2(11 - variant * 2, 8), "veinrock")
	_mound(image, Vector2(13 + variant * 5, 17), Vector2(6, 4.5), "flesh")
	for i: int in 3:
		var a: Vector2 = Vector2(9 + i * 6, 15 + posmod(i, 2) * 3)
		_branch(image, a, a + Vector2(3, 8), 0.8, 0.5, "veinred")
	_dot(image, 14 + variant * 5, 16, PULSE[2])
	_outline(image, _color("veinrock", 0))
	return image


## Peat cut from the moor and stacked to dry. It never quite does.
func _peat_stack() -> Image:
	var image: Image = _canvas(PROP)
	for row: int in 3:
		for i: int in 3 - row:
			var at: Vector2i = Vector2i(7 + row * 3 + i * 7, 22 - row * 5)
			_block(image, Rect2i(at.x, at.y, 6, 5), _color("giantbark", 2))
			_block(image, Rect2i(at.x, at.y, 6, 1), _color("marrow", 3))
			_block(image, Rect2i(at.x + 5, at.y, 1, 5), _color("giantbark", 1))
	_outline(image, _color("giantbark", 0))
	return image


# --- Plants (16×16) ---------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "tallfell_a", _blades([[3, 6, -1], [6, 8, 0], [9, 5, 0], [12, 7, 1]], "fellgrass"))
	_put(sheet, "tallfell_b", _blades([[5, 7, -1], [8, 8, 0], [11, 6, 1]], "fellgrass"))
	_put(sheet, "bonechips_a", _bits([[4, 5], [10, 9], [6, 12], [13, 4]], "bone"))
	_put(sheet, "bonechips_b", _bits([[7, 7], [11, 11]], "bone"))
	_put(sheet, "dreamflower_a", _flowers([[4, 9], [10, 6], [8, 12]], DREAM))
	_put(sheet, "dreamflower_b", _flowers([[7, 8], [12, 11]], DREAM))
	_put(sheet, "moortuft_a", _blades([[4, 5, -1], [7, 6, 0], [10, 5, 1]], "marrow"))
	_put(sheet, "moortuft_b", _blades([[6, 6, -1], [9, 5, 1]], "marrow"))
	_put(sheet, "frostmoss_a", _bits([[3, 8], [6, 9], [9, 7], [12, 10]], "snow"))
	_put(sheet, "frostmoss_b", _bits([[5, 6], [10, 11]], "snow"))
	_put(sheet, "veinroot_a", _roots([Vector2i(3, 10), Vector2i(9, 6)]))
	_put(sheet, "veinroot_b", _roots([Vector2i(6, 9)]))
	_put(sheet, "pulsebud_a", _flowers([[5, 8], [11, 10]], PULSE))
	_put(sheet, "pulsebud_b", _flowers([[8, 9]], PULSE))
	_put(sheet, "dreamfloat_a", _float(Vector2(8, 8)))
	_put(sheet, "dreamfloat_b", _float(Vector2(6, 9)))


func _blades(blades: Array, ramp: String) -> Image:
	return _props.call(&"_blades", blades, ramp, 13)


## Chips and splinters, dropped and never missed.
func _bits(spots: Array, ramp: String) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		_dot(image, spot[0], spot[1], _color(ramp, 5))
		_dot(image, spot[0] + 1, spot[1], _color(ramp, 3))
		_dot(image, spot[0], spot[1] + 1, _color(ramp, 2))
	return image


## Small flowers on short stems, in `tones` (dark, middle, light).
func _flowers(spots: Array, tones: Array[Color]) -> Image:
	var image: Image = _tile()
	for spot: Array in spots:
		var at: Vector2i = Vector2i(spot[0], spot[1])
		for y: int in range(at.y + 1, at.y + 4):
			_dot(image, at.x, y, _color("fellgrass", 2))
		_dot(image, at.x, at.y, tones[2])
		_dot(image, at.x - 1, at.y, tones[1])
		_dot(image, at.x + 1, at.y, tones[1])
		_dot(image, at.x, at.y - 1, tones[1])
		_dot(image, at.x, at.y + 1, tones[0])
	return image


## Red roots running over the ground like veins.
func _roots(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for i: int in 6:
			_dot(
				image,
				at.x + i,
				at.y + roundi(sin(i * 1.1) * 1.4),
				_color("veinred", 3 + posmod(i, 2))
			)
		_dot(image, at.x + 2, at.y + 2, _color("veinred", 2))
	return image


## A floating seed of the dream willow on the water, glowing.
func _float(at: Vector2) -> Image:
	var image: Image = _tile()
	_lamp(image, at, 2.4, DREAM)
	_dot(image, int(at.x) + 3, int(at.y) + 1, DREAM[0])
	return image


# --- Houses ------------------------------------------------------------------------------


## A small square window with a warm light.
func _window(image: Image, at: Rect2i) -> void:
	_block(image, at.grow(1), _color("giantbark", 1))
	_block(image, at, GLOW)
	_block(
		image, Rect2i(at.position.x, at.position.y + at.size.y / 2, at.size.x, 1), Color("d9952b")
	)


func _door(image: Image, at: Rect2i, ramp: String) -> void:
	_block(image, at.grow(2), _color("giantbark", 1))
	for y: int in range(at.position.y, at.end.y):
		for x: int in range(at.position.x, at.end.x):
			_dot(image, x, y, _color(ramp, 2 if posmod(x - at.position.x, 4) > 0 else 1))
	_block(image, Rect2i(at.end.x - 4, at.position.y + at.size.y / 2, 2, 2), GLOW)


## Turf walls between `rect`'s edges: layers of sod.
func _sod_walls(image: Image, rect: Rect2i) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var course: bool = posmod(y - rect.position.y, 6) == 0
			var step: int = 1 if course else (3 if x < rect.position.x + rect.size.x / 2 else 2)
			_dot(image, x, y, _color("giantbark", step))


## A longhouse roofed with two rows of ribs and turf laid over them.
func _house_rib() -> Image:
	var image: Image = _canvas(HOUSE)
	_sod_walls(image, Rect2i(12, 40, 56, 38))
	for y: int in range(14, 42):  # the turf roof
		var t: float = float(y - 14) / 28.0
		var half: float = lerpf(10.0, 34.0, sqrt(t))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			_dot(image, x, y, _color("fellgrass", 3 if x < 40 - half * 0.2 else 2))
	for x: int in [16, 28, 40, 52, 64]:  # the ribs it is built on, showing through
		var top: float = 14.0 + absf(x - 40) * 0.55
		_bone(image, Vector2(x, 42), Vector2(x, top), Vector2((40 - x) * 0.12, 0), 1.4, "bone")
	_door(image, Rect2i(34, 58, 12, 20), "giantbark")
	_window(image, Rect2i(18, 52, 7, 6))
	_window(image, Rect2i(55, 52, 7, 6))
	_outline(image, _color("giantbark", 0))
	return image


## A round turf hut, the grass still growing on it.
func _house_turf() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(20, 78):
		var v: float = (y - 78) / 58.0
		var half: float = 32.0 * sqrt(maxf(0.0, 1.0 - v * v))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var grass: bool = y < 40 + absf(x - 40) * 0.3
			var ramp: String = "fellgrass" if grass else "giantbark"
			_dot(image, x, y, _color(ramp, 3 if x < 36 else 2))
	_block(image, Rect2i(52, 10, 6, 14), _color("ribrock", 2))
	_door(image, Rect2i(34, 58, 12, 20), "giantbark")
	_window(image, Rect2i(18, 54, 6, 6))
	_outline(image, _color("giantbark", 0))
	return image


## A tent of moor-hound hides over a frame of long bones, for those who stay on the move.
func _house_hide() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(16, 78):
		var t: float = float(y - 16) / 62.0
		var half: float = 4.0 + 32.0 * t
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var seam: bool = posmod(x - 40 + int(t * 8.0), 12) == 0
			_dot(image, x, y, _color("flesh", 1 if seam else (4 if x < 40 else 3)))
	for side: int in [-1, 1]:
		_bone(
			image, Vector2(40 + side * 3, 6), Vector2(40 + side * 34, 76), Vector2.ZERO, 1.4, "bone"
		)
	_door(image, Rect2i(34, 58, 12, 20), "giantbark")
	_outline(image, _color("flesh", 0))
	return image


## A lamp in a hollow knucklebone on a pole of shin.
func _bone_lamp() -> Image:
	var image: Image = _canvas(POLE)
	_bone(image, Vector2(24, 77), Vector2(24, 24), Vector2.ZERO, 1.8, "bone")
	_mound(image, Vector2(24, 18), Vector2(8, 7), "bone")
	_lamp(image, Vector2(24, 18), 4.0, [Color("d9952b"), GLOW, Color("fff0b8")])
	_outline(image, _color("bone", 0))
	return image


## The Knuckle: the giant's middle knuckle, sticking up out of the square.
func _the_knuckle() -> Image:
	var image: Image = _canvas(TALL)
	_mound(image, Vector2(40, 90), Vector2(30, 18), "bone")
	_mound(image, Vector2(40, 54), Vector2(24, 26), "bone")
	_mound(image, Vector2(40, 30), Vector2(19, 16), "bone")
	for i: int in 5:  # the creases of the skin, long gone to stone
		var y: int = 60 + i * 4
		_block(image, Rect2i(24 + i, y, 32 - i * 2, 1), _color("ribrock", 2))
	_mound(image, Vector2(40, 102), Vector2(24, 6), "fellgrass")
	_outline(image, _color("bone", 0))
	return image


## The Marrow Well: a split bone as wide as a room, full of something pink that glows.
func _marrow_well() -> Image:
	var image: Image = _canvas(TALL)
	_mound(image, Vector2(40, 84), Vector2(32, 20), "bone")
	_mound(image, Vector2(40, 80), Vector2(24, 12), "marrow")
	_lamp(image, Vector2(40, 80), 9.0, [Color("b8607a"), Color("f0a0b8"), Color("ffe0ea")])
	for side: int in [-1, 1]:
		_bone(
			image,
			Vector2(40 + side * 26, 92),
			Vector2(40 + side * 18, 22),
			Vector2(side * 4, 0),
			3.0,
			"bone"
		)
	_bone(image, Vector2(22, 24), Vector2(58, 24), Vector2(0, -6), 2.2, "bone")
	for i: int in 4:
		var at: Vector2 = Vector2(30 + i * 7, 18 - posmod(i, 2) * 5)
		_lamp(image, at, 1.6, DREAM)
	_outline(image, _color("bone", 0))
	return image


# --- Big landmarks (144×112) --------------------------------------------------------------


## The Great Rib: the one rib still standing, arched over the road like a gate.
func _great_rib() -> Image:
	var image: Image = _canvas(BIG)
	_bone(image, Vector2(22, 108), Vector2(122, 108), Vector2(0, -98), 6.0, "bone")
	var turf: Image = _canvas(BIG)
	for x: int in range(10, 134):
		var t: float = (x - 10) / 124.0
		var y: float = 108.0 - 98.0 * sin(t * PI) - 6.0
		if posmod(x, 5) < 3 and t > 0.2 and t < 0.8:
			_dot(turf, x, int(y), _color("fellgrass", 3))
			_dot(turf, x, int(y) - 1, _color("fellgrass", 4))
	_over(image, turf)
	for x: int in [22, 122]:
		_mound(image, Vector2(x, 108), Vector2(14, 4), "fellgrass")
	_outline(image, _color("bone", 0))
	return image


## The Eye: the giant's eye socket, a round white rim of bone around still, dark water.
func _the_eye() -> Image:
	var image: Image = _canvas(BIG)
	_mound(image, Vector2(72, 72), Vector2(66, 36), "bone")
	for y: int in range(48, 98):
		for x: int in range(18, 128):
			var u: Vector2 = (Vector2(x, y) - Vector2(72, 74)) / Vector2(50, 22)
			if u.length() > 1.0:
				continue
			var water: Color = Color("1a2a4a") if u.length() > 0.7 else Color("2a4a7a")
			if absf(u.y + 0.3) < 0.08 and absf(u.x + 0.2) < 0.4:
				water = Color("8ab0e0")
			_dot(image, x, y, water)
	_bone(image, Vector2(14, 44), Vector2(130, 44), Vector2(0, -22), 5.0, "bone")
	_mound(image, Vector2(72, 104), Vector2(40, 5), "bonedust")
	_outline(image, _color("bone", 0))
	return image


## The Heart: a mound of red rock in the pit, veined and warm, with a crack you could walk
## into. Something inside beats about once a day.
func _the_heart() -> Image:
	var image: Image = _canvas(BIG)
	_mound(image, Vector2(72, 66), Vector2(56, 42), "veinrock")
	_mound(image, Vector2(56, 52), Vector2(30, 22), "flesh")
	_mound(image, Vector2(92, 58), Vector2(26, 20), "flesh")
	for vein: Array in [
		[[40, 30], [60, 60], [52, 96]],
		[[100, 34], [86, 66], [96, 98]],
		[[72, 20], [74, 50], [70, 70]]
	]:
		var a: Vector2 = Vector2(vein[0][0], vein[0][1])
		var b: Vector2 = Vector2(vein[1][0], vein[1][1])
		var c: Vector2 = Vector2(vein[2][0], vein[2][1])
		_branch(image, a, b, 2.6, 1.6, "veinred")
		_branch(image, b, c, 1.6, 1.0, "veinred")
	for y: int in range(76, 106):  # the crack, glowing a little
		var half: float = 7.0 * (y - 76) / 30.0 + 2.0
		for x: int in range(ceili(72 - half), floori(72 + half) + 1):
			_dot(image, x, y, PULSE[0] if absf(x - 72) > half * 0.5 else Color("1a0810"))
	_lamp(image, Vector2(60, 46), 3.0, PULSE)
	_lamp(image, Vector2(88, 52), 2.4, PULSE)
	_outline(image, _color("veinrock", 0))
	return image
