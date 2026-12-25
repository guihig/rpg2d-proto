extends RefCounted
## The Greenmaw's part of the scenery sheet (see art_scenery.gd for the style): jungle
## trees on wide roots, tree ferns, flowers as tall as trees, hollow drum trees, pale
## trees with lightning in them, houses on stilts and what the jungle left of its
## ruins. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("241a34")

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
		_put(sheet, "kapok_" + letter, _kapok(i))
		_put(sheet, "treefern_" + letter, _treefern(i))
		_put(sheet, "bloomtree_" + letter, _bloomtree(i))
		_put(sheet, "drumtree_" + letter, _drumtree(i))
		_put(sheet, "sparktree_" + letter, _sparktree(i))
		_put(sheet, "mosspillar_" + letter, _mosspillar(i))
		_put(sheet, "fernbush_" + letter, _fernbush(i))
		_put(sheet, "bigbloom_" + letter, _bigbloom(i))
		_put(sheet, "sparkstone_" + letter, _sparkstone(i))
	_put(sheet, "mossrock_a", _boulders([[16, 22.5, 11, 7.5]], "mossrock"))
	_put(sheet, "mossrock_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "mossrock"))
	_put(sheet, "idol_a", _idol())
	_put(sheet, "puffcap_a", _puffcaps())
	_put(sheet, "root_a", _root())
	_plants(sheet)
	_put(sheet, "house_stilt", _house_stilt())
	_put(sheet, "house_leaf", _house_leaf())
	_put(sheet, "stall_fruit", _amber.call(&"_stall", Color("3f9a5c"), Color("f4dc9a")))
	_put(sheet, "great_drum", _great_drum())
	_put(sheet, "mask_totem", _mask_totem())
	_put(sheet, "great_corolla", _great_corolla())
	_put(sheet, "ship_leaf", _amber.call(&"ship", Color("8fc06a"), Color("5f9a5c"), &"leaf"))
	_put(sheet, "stair_ruin", _stair_ruin())
	_put(sheet, "struck_giant", _struck_giant())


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


func _lobe(image: Image, at: Vector2, radii: Vector2, ramp: String, clump: float) -> void:
	_art.call(&"lobe", image, at, radii, ramp, clump)


func _block(image: Image, rect: Rect2i, value: Color) -> void:
	_props.call(&"_block", image, rect, value)


func _boulders(rocks: Array, ramp: String) -> Image:
	return _props.call(&"_boulders", rocks, ramp, true)


func _over(image: Image, top: Image) -> void:
	image.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)


## A hanging vine with a leaf here and there.
func _vine(image: Image, from: Vector2i, length: int) -> void:
	for i: int in length:
		var x: int = from.x + (1 if i % 7 > 4 else 0)
		_dot(image, x, from.y + i, _color("kapok", 1 if i % 3 > 0 else 2))
		if i % 4 == 2:
			_dot(image, x + (1 if i % 8 < 4 else -1), from.y + i, _color("kapok", 4))


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## A pale trunk on roots like sails, under a wide flat crown hung with vines.
func _kapok(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	for y: int in range(26, 62):
		var t: float = (y - 26) / 35.0
		var half: float = 3.4 + 9.0 * pow(t, 4.0)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24.0) / half
			var fold: float = sin(u * 7.0 + variant)
			var step: int = 4 if u < -0.3 else (3 if u < 0.4 else 2)
			if t > 0.5 and fold < -0.55:
				step -= 2
			_dot(trunk, x, y, _color("teak", maxi(1, step)))
	var crown: Image = _canvas(TREE)
	var lobes: Array = [
		[
			[Vector2(24, 29), Vector2(15, 6)],
			[Vector2(11, 23), Vector2(10, 7)],
			[Vector2(37, 22), Vector2(10, 7)],
			[Vector2(24, 14), Vector2(16, 10)],
		],
		[
			[Vector2(26, 31), Vector2(13, 6)],
			[Vector2(12, 26), Vector2(10, 7)],
			[Vector2(36, 24), Vector2(10, 8)],
			[Vector2(22, 17), Vector2(14, 9)],
		],
	][variant]
	for entry: Array in lobes:
		_lobe(crown, entry[0], entry[1], "kapok", 3.8)
	var out: Image = _art.call(&"_assemble", trunk, crown, "teak", "kapok")
	for at: Array in [[9, 29, 13], [15, 33, 8], [33, 32, 14], [40, 28, 9]]:
		_vine(out, Vector2i(at[0] + variant * 2, at[1] + variant), at[2])
	return out


## A shaggy stem and a wheel of fronds.
func _treefern(variant: int) -> Image:
	var top: Vector2 = [Vector2(24, 26), Vector2(26, 33)][variant]
	var trunk: Image = _canvas(TREE)
	for y: int in range(int(top.y), 62):
		var t: float = (y - top.y) / (61.0 - top.y)
		var middle: float = lerpf(top.x, 24.0, t)
		var half: float = lerpf(2.4, 4.2, t) + (0.8 if y % 4 == 0 else 0.0)
		for x: int in range(ceili(middle - half), floori(middle + half) + 1):
			var step: int = 3 if x < middle - 0.5 else 2
			_dot(trunk, x, y, _color("teak", step - (1 if y % 4 == 0 else 0)))
	_outline(trunk, _color("teak", 0))
	var back: Image = _canvas(TREE)
	var front: Image = _canvas(TREE)
	for d: Array in [[-168.0, 19.0], [-12.0, 19.0], [-130.0, 18.0], [-50.0, 18.0], [-92.0, 15.0]]:
		_frond(back, top, d[0], d[1], -1)
	for d: Array in [[168.0, 20.0], [12.0, 20.0], [135.0, 15.0], [45.0, 15.0]]:
		_frond(front, top, d[0], d[1], 0)
	_outline(back, _color("fernleaf", 0))
	_outline(front, _color("fernleaf", 0))
	_over(trunk, back)
	_over(trunk, front)
	# Young fronds, still curled.
	for x: int in [-3, 2]:
		var at: Vector2i = Vector2i(top) + Vector2i(x, -5)
		_block(trunk, Rect2i(at, Vector2i(3, 3)), _color("fernleaf", 5))
		_dot(trunk, at.x + 1, at.y + 1, _color("fernleaf", 2))
	return trunk


## One frond: a light rib with leaflets on both sides, sinking toward its tip.
func _frond(image: Image, top: Vector2, degrees: float, reach: float, dim: int) -> void:
	var dir: Vector2 = Vector2.from_angle(deg_to_rad(degrees))
	var steps: int = int(reach * 2.0)
	for i: int in steps + 1:
		var t: float = i / float(steps)
		var at: Vector2 = top + dir * reach * t + Vector2(0, 10.0 * t * t)
		var wide: float = 4.4 * sin(PI * clampf(0.15 + t * 0.85, 0.0, 1.0)) + 0.6
		for w: int in range(-ceili(wide), ceili(wide) + 1):
			if w != 0 and posmod(int(at.x) + absi(w), 3) == 0:
				continue
			var step: int = 5 if w == 0 else (4 if w < 0 else 3)
			if absf(w) > wide * 0.7:
				step -= 1
			_dot(image, floori(at.x), floori(at.y) + w, _color("fernleaf", maxi(1, step + dim)))


## A flower that forgot to stop: a green stalk, two leaves, a cup of petals.
func _bloomtree(variant: int) -> Image:
	var ramp: String = ["pinkpetal", "sunpetal"][variant]
	var head: Vector2 = [Vector2(23, 18), Vector2(26, 21)][variant]
	var image: Image = _canvas(TREE)
	_branch(image, Vector2(24, 61), Vector2(22, 44), 2.6, 2.2, "fernleaf")
	_branch(image, Vector2(22, 44), head, 2.2, 1.8, "fernleaf")
	for side: int in [-1, 1]:
		for i: int in 17:
			var t: float = i / 16.0
			var at: Vector2 = Vector2(23 + side * 17.0 * t, 52 - 12.0 * sin(t * 2.4))
			var wide: float = 4.0 * sin(PI * clampf(t * 0.95 + 0.05, 0.0, 1.0))
			for w: int in range(-ceili(wide), ceili(wide) + 1):
				var step: int = 5 if w == 0 else (4 if w < 0 else 2)
				_dot(image, int(at.x), int(at.y) + w, _color("fernleaf", step))
	_outline(image, _color("fernleaf", 0))
	var bloom: Image = _canvas(TREE)
	_petals(bloom, head, 19.0, 0.62, ramp, 9 - variant)
	_outline(bloom, _color(ramp, 0))
	_over(image, bloom)
	return image


## A flower seen at a slant: `count` petals of `reach` px, squashed by `squash`, around a
## seeded heart.
func _petals(
	image: Image, at: Vector2, reach: float, squash: float, ramp: String, count: int
) -> void:
	var heart: String = "sunpetal" if ramp == "pinkpetal" else "teak"
	for y: int in range(-ceili(reach), ceili(reach) + 1):
		for x: int in range(-ceili(reach), ceili(reach) + 1):
			var p: Vector2 = Vector2(x, y / squash)
			var turn: float = p.angle() / TAU * count
			var lobe: float = absf(sin(PI * (turn + 0.5)))
			var far: float = p.length() / reach
			var rim: float = 0.7 + 0.3 * sqrt(lobe)
			if far > rim:
				continue
			var step: int = 4 if far < 0.75 else 3
			if y > 0 and far > 0.55:
				step -= 1
			if y < 0 and far > 0.7:
				step += 1
			if lobe < 0.3 and far > 0.35:
				step = 2
			if far < 0.42 and far > 0.28:
				step = 2
			_dot(image, int(at.x) + x, int(at.y) + y, _color(ramp, clampi(step, 1, 5)))
			if far <= 0.28:
				var seed_step: int = 5 if posmod(x + y, 3) == 0 else (4 if y < 0 else 3)
				_dot(image, int(at.x) + x, int(at.y) + y, _color(heart, seed_step))


## A fat hollow trunk with a hide of lichen: it answers when you knock.
func _drumtree(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	var top: int = [22, 28][variant]
	for y: int in range(top, 62):
		var t: float = (y - top) / (61.0 - top)
		var half: float = 8.5 + 1.6 * cos(t * PI * 2.0) + 5.0 * pow(t, 6.0)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24.0) / half
			var step: int = 4 if u < -0.5 else (3 if u < 0.25 else 2)
			if posmod(x * 3 + int(2.0 * sin(y * 0.3)), 9) == 0:
				step -= 1
			_dot(trunk, x, y, _color("teak", maxi(1, step)))
	# Rings of growth, and the hole.
	for y: int in [top + 7, 55]:
		for x: int in range(16, 33):
			if _filled(trunk, x, y):
				_dot(trunk, x, y, _color("teak", 1))
				_dot(trunk, x, y + 1, _color("teak", 5))
	for y: int in range(-8, 9):
		for x: int in range(-5, 6):
			var d: float = Vector2(x / 5.0, y / 8.0).length()
			if d < 1.0:
				_dot(
					trunk, 23 + x, 44 + y, NIGHT if d < 0.75 else _color("teak", 5 if y < 0 else 1)
				)
	for i: int in 14:
		var at: Vector2i = Vector2i(14 + posmod(i * 11, 20), 50 + posmod(i * 5, 9))
		if _filled(trunk, at.x, at.y):
			_dot(trunk, at.x, at.y, _color("fernleaf", 3 + i % 2))
	var crown: Image = _canvas(TREE)
	var lift: float = variant * 6.0
	for entry: Array in [
		[Vector2(12, 25 + lift), Vector2(9, 6)],
		[Vector2(37, 24 + lift), Vector2(9, 6)],
		[Vector2(24, 17 + lift), Vector2(15, 9)],
	]:
		_lobe(crown, entry[0], entry[1], "fernleaf", 3.6)
	return _art.call(&"_assemble", trunk, crown, "teak", "fernleaf")


## Bone-pale and bare, with the last storm still running through it.
func _sparktree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var limbs: Array = [
		[
			[Vector2(24, 61), Vector2(22, 38), 3.6, 2.8],
			[Vector2(22, 38), Vector2(26, 20), 2.6, 1.6],
			[Vector2(26, 20), Vector2(22, 5), 1.6, 0.6],
			[Vector2(22, 38), Vector2(9, 27), 2.0, 1.2],
			[Vector2(9, 27), Vector2(7, 13), 1.2, 0.5],
			[Vector2(25, 29), Vector2(38, 21), 1.8, 1.0],
			[Vector2(38, 21), Vector2(41, 9), 1.0, 0.5],
		],
		[
			[Vector2(24, 61), Vector2(27, 42), 3.8, 3.0],
			[Vector2(27, 42), Vector2(20, 26), 2.8, 1.8],
			[Vector2(20, 26), Vector2(24, 11), 1.6, 0.6],
			[Vector2(27, 42), Vector2(40, 32), 2.0, 1.2],
			[Vector2(40, 32), Vector2(39, 18), 1.2, 0.5],
			[Vector2(20, 26), Vector2(8, 21), 1.4, 0.6],
		],
	][variant]
	for foot: float in [13.0, 34.0]:
		_branch(image, Vector2(foot, 61), Vector2(24, 54), 1.0, 2.4, "ghostwood")
	for limb: Array in limbs:
		_branch(image, limb[0], limb[1], limb[2], limb[3], "ghostwood")
	_outline(image, _color("ghostwood", 0))
	for limb: Array in limbs:
		var steps: int = int((limb[0] as Vector2).distance_to(limb[1]))
		for i: int in steps:
			var at: Vector2 = (limb[0] as Vector2).lerp(limb[1], i / float(steps))
			at.x += 1.2 * sin(i * 1.9)
			if posmod(i, 6) < 4:
				_dot(image, int(at.x), int(at.y), _color("spark", 3 if i % 3 > 0 else 5))
	var last: Vector2 = limbs[2][1]
	_block(image, Rect2i(Vector2i(last) - Vector2i(1, 1), Vector2i(3, 3)), _color("spark", 4))
	return image


## A column of the old city; the moss holds it up now.
func _mosspillar(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var top: int = [12, 30][variant]
	for y: int in range(top, 61):
		var foot: bool = y > 54
		var cap: bool = variant == 0 and y < top + 6
		var half: float = 11.0 if foot or cap else 7.5
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			if variant == 1 and y < top + 5 and (x + y * 2) % 11 < 6 - (y - top):
				continue
			var u: float = (x - 24.0) / half
			var step: int = 4 if u < -0.4 else (3 if u < 0.35 else 2)
			if not foot and not cap and posmod(x, 5) == 0:
				step -= 1
			if (y - top) % 13 == 12:
				step = 1
			elif (foot and y == 55) or y == top:
				step = 5
			_dot(image, x, y, _color("ruinstone", step))
	_outline(image, _color("ruinstone", 0))
	for x: int in range(12, 37):
		var hang: int = 2 + posmod(x * 5, 7)
		for i: int in hang:
			if _filled(image, x, top + i):
				_dot(image, x, top + i, _color("kapok", 4 if i < 2 else (3 if i < 4 else 2)))
	_vine(image, Vector2i(18, top + 4), 26 if variant == 0 else 16)
	_vine(image, Vector2i(29, top + 5), 15 if variant == 0 else 9)
	for x: int in range(12, 37, 3):
		for i: int in 3 + posmod(x, 3):
			_dot(image, x + i / 2, 61 - i, _color("kapok", 2 + i / 2))
	return image


# --- Props (32×32) ------------------------------------------------------------------------


func _fernbush(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var from: Vector2 = Vector2(16, 24)
	for d: Array in [[-170.0, 11.0], [-10.0, 11.0], [-135.0, 12.0], [-45.0, 12.0], [-90.0, 11.0]]:
		_frond(image, from, d[0] + variant * 9.0, d[1], 0)
	_outline(image, _color("fernleaf", 0))
	return image


func _bigbloom(variant: int) -> Image:
	var ramp: String = ["sunpetal", "pinkpetal"][variant]
	var image: Image = _canvas(PROP)
	for side: int in [-1, 1]:
		_branch(image, Vector2(16, 27), Vector2(16 + side * 11, 25), 2.4, 0.8, "fernleaf")
	_outline(image, _color("fernleaf", 0))
	var bloom: Image = _canvas(PROP)
	_petals(bloom, Vector2(16, 18), 11.0, 0.66, ramp, 6 + variant)
	_outline(bloom, _color(ramp, 0))
	_over(image, bloom)
	return image


## Split stones with light in the crack.
func _sparkstone(variant: int) -> Image:
	var rocks: Array = [[[15, 21, 10, 9]], [[20, 23, 8, 7], [9, 25, 5.5, 4.5]]][variant]
	var image: Image = _props.call(&"_boulders", rocks, "ruinstone", false)
	var at: Vector2i = Vector2i(16 + variant * 4, 13 + variant * 4)
	for i: int in 13 - variant * 3:
		at.x += [0, 1, 1, 0, -1, -1][i % 6]
		if _filled(image, at.x, at.y + i):
			_dot(image, at.x, at.y + i, _color("spark", 5 if i % 3 == 0 else 3))
			_dot(image, at.x + 1, at.y + i, _color("spark", 2))
	return image


## A squat stone face with its mouth open: the Maw's old god, or its cook.
func _idol() -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(6, 30):
		var half: float = 9.0 if y > 8 else 7.0
		for x: int in range(int(16 - half), int(16 + half)):
			var step: int = 4 if x < 12 else (3 if x < 20 else 2)
			_dot(image, x, y, _color("mossrock", step))
	_block(image, Rect2i(7, 11, 18, 2), _color("mossrock", 1))
	for x: int in [10, 18]:
		_block(image, Rect2i(x, 13, 4, 4), NIGHT)
		_dot(image, x + 1, 14, Color("ffcf6a"))
	_block(image, Rect2i(10, 20, 12, 7), NIGHT)
	for x: int in [10, 13, 16, 19]:
		_block(image, Rect2i(x, 20, 2, 2), _color("mossrock", 5))
		_block(image, Rect2i(x + 1, 25, 2, 2), _color("mossrock", 5))
	for x: int in range(7, 25):
		for i: int in 1 + posmod(x * 5, 4):
			_dot(image, x, 5 + i, _color("kapok", 4 - i / 2))
	_outline(image, _color("mossrock", 0))
	return image


func _puffcaps() -> Image:
	var image: Image = _canvas(PROP)
	for cap: Array in [[10, 17, 8, 5], [22, 21, 6, 4], [15, 25, 4, 3]]:
		_block(image, Rect2i(cap[0] - 1, cap[1], 4, 29 - cap[1]), _color("ghostwood", 4))
		_block(image, Rect2i(cap[0] + 1, cap[1], 2, 29 - cap[1]), _color("ghostwood", 3))
		for y: int in range(-cap[3], 3):
			for x: int in range(-cap[2], cap[2] + 1):
				var d: float = Vector2(x / float(cap[2]), y / (cap[3] if y < 0 else 2.6)).length()
				if d <= 1.0:
					var step: int = 5 if x < -2 and y < -1 else (4 if y < 0 else 2)
					_dot(image, cap[0] + x + 1, cap[1] + y, _color("spark", step - 1))
		_dot(image, cap[0] + 3, cap[1] - 2, _color("spark", 5))
	_outline(image, _color("spark", 0))
	return image


## A root that came up to look around and went down again.
func _root() -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(4, 28), Vector2(9, 17), 2.8, 2.6, "teak")
	_branch(image, Vector2(9, 17), Vector2(19, 15), 2.6, 2.4, "teak")
	_branch(image, Vector2(19, 15), Vector2(28, 28), 2.4, 2.8, "teak")
	_branch(image, Vector2(15, 28), Vector2(18, 16), 1.2, 1.8, "teak")
	_outline(image, _color("teak", 0))
	for x: int in range(6, 24):
		for y: int in 32:
			if _filled(image, x, y) and posmod(x * 3, 7) < 4:
				_dot(image, x, y + 1, _color("fernleaf", 4))
				_dot(image, x, y + 2, _color("fernleaf", 2))
				break
	return image


# --- Ground plants (16×16) ------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "fronds_a", _small_fern([Vector2i(8, 13)], 6))
	_put(sheet, "fronds_b", _small_fern([Vector2i(5, 13), Vector2i(11, 12)], 4))
	_put(sheet, "fronds_c", _small_fern([Vector2i(7, 12)], 5))
	_put(sheet, "petals_a", _specks([[3, 5], [9, 3], [12, 9], [6, 11]], "pinkpetal"))
	_put(sheet, "petals_b", _specks([[4, 8], [10, 6], [8, 12]], "sunpetal"))
	_put(sheet, "orchid_a", _orchid([Vector2i(5, 5), Vector2i(11, 7)], "pinkpetal"))
	_put(sheet, "orchid_b", _orchid([Vector2i(8, 5)], "sunpetal"))
	_put(sheet, "spores_a", _spores([[4, 10, 2], [9, 11, 3], [12, 8, 1]]))
	_put(sheet, "spores_b", _spores([[6, 11, 3], [11, 12, 2]]))
	_put(sheet, "leafmould_a", _specks([[2, 6], [7, 9], [11, 4], [10, 12]], "teak"))
	_put(sheet, "leafmould_b", _specks([[5, 4], [9, 7], [3, 11]], "drumhide"))
	_put(sheet, "bluegrass_a", _blades([[5, 6, 3], [7, 8, 4], [10, 6, 4]], "spark", 13))
	_put(sheet, "bluegrass_b", _blades([[4, 5, 3], [8, 7, 3]], "spark", 12))
	_put(sheet, "sparks_a", _sparks([Vector2i(5, 6), Vector2i(10, 10)]))
	_put(sheet, "sparks_b", _sparks([Vector2i(8, 8)]))
	_put(sheet, "padbloom_a", _padbloom())


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


func _small_fern(feet: Array[Vector2i], reach: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for foot: Vector2i in feet:
		for side: int in [-1, 0, 1]:
			for i: int in reach + 1:
				var x: int = foot.x + side * i
				var y: int = (
					foot.y - int(reach * sin(i / float(reach) * (1.9 if side != 0 else 1.5)))
				)
				_dot(image, x, y, _color("fernleaf", 4 if i > reach / 2 else 3))
				_dot(image, x, y + 1, _color("fernleaf", 2))
	return image


## Fallen petals or leaves.
func _specks(spots: Array, ramp: String) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for i: int in spots.size():
		var at: Vector2i = Vector2i(spots[i][0], spots[i][1])
		_block(image, Rect2i(at, Vector2i(3, 1) if i % 2 == 0 else Vector2i(2, 2)), _color(ramp, 3))
		_dot(image, at.x, at.y, _color(ramp, 4))
		_dot(image, at.x + 1, at.y + 1 + (i + 1) % 2, _color(ramp, 1))
	return image


func _orchid(spots: Array[Vector2i], ramp: String) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		for y: int in range(at.y + 2, 14):
			_dot(image, at.x, y, _color("fernleaf", 2))
		_dot(image, at.x - 1, 12, _color("fernleaf", 3))
		_dot(image, at.x + 1, 11, _color("fernleaf", 3))
		for arm: Vector2i in [Vector2i(-2, -1), Vector2i(2, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
			_dot(image, at.x + arm.x, at.y + arm.y, _color(ramp, 4))
			_dot(image, at.x + arm.x / 2, at.y + arm.y, _color(ramp, 3))
		_dot(image, at.x, at.y - 2, _color(ramp, 5))
		_dot(image, at.x, at.y - 1, _color(ramp, 4))
		_dot(image, at.x, at.y, Color("ffe08a"))
	return image


func _spores(caps: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for cap: Array in caps:
		_block(image, Rect2i(cap[0], cap[1], 1, 14 - cap[1]), _color("ghostwood", 4))
		_block(
			image, Rect2i(cap[0] - cap[2] / 2 - 1, cap[1] - 1, cap[2] + 1, 2), _color("spark", 3)
		)
		_dot(image, cap[0] - 1, cap[1] - 2, _color("spark", 5))
	return image


func _sparks(spots: Array[Vector2i]) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		for arm: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_dot(image, at.x + arm.x, at.y + arm.y, _color("spark", 3))
		_dot(image, at.x, at.y, _color("spark", 5))
	return image


## A lily pad you could sit on, with its flower.
func _padbloom() -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for y: int in range(-4, 5):
		for x: int in range(-7, 8):
			var d: float = Vector2(x / 7.0, y / 4.2).length()
			if d < 1.0 and not (x > 1 and absi(y) < 1):
				_dot(
					image, 8 + x, 9 + y, _color("fernleaf", 1 if d > 0.82 else (4 if y < 0 else 3))
				)
	_block(image, Rect2i(4, 6, 4, 3), _color("pinkpetal", 4))
	_dot(image, 5, 5, _color("pinkpetal", 5))
	_dot(image, 5, 7, Color("ffe08a"))
	return image


# --- Houses --------------------------------------------------------------------------------


## A plank house on legs, under a thatch like a pulled-down hat.
func _house_stilt() -> Image:
	var image: Image = _canvas(HOUSE)
	for x: int in [12, 30, 48, 66]:
		_branch(image, Vector2(x, 78), Vector2(x + (1 if x < 40 else -1), 58), 1.8, 1.8, "teak")
	for y: int in range(64, 74):
		for x: int in range(14, 66):
			if not _filled(image, x, y):
				_dot(image, x, y, Color(NIGHT, 0.55))
	_block(image, Rect2i(7, 58, 66, 4), _color("teak", 4))
	_block(image, Rect2i(7, 61, 66, 1), _color("teak", 1))
	for y: int in range(38, 58):
		for x: int in range(12, 68):
			var board: int = (x - 12) / 5
			var step: int = 4 if board % 2 == 0 else 3
			if (x - 12) % 5 == 4 or y < 42:
				step = 1 if (x - 12) % 5 == 4 else 2
			_dot(image, x, y, _color("teak", step))
	_block(image, Rect2i(33, 42, 13, 16), NIGHT)
	_block(image, Rect2i(35, 44, 9, 14), Color("7c3f2c"))
	_block(image, Rect2i(35, 44, 9, 2), GLOW)
	for x: int in [18, 53]:
		_block(image, Rect2i(x - 1, 45, 10, 8), _color("teak", 1))
		_block(image, Rect2i(x, 46, 8, 6), GLOW)
		_block(image, Rect2i(x + 3, 46, 1, 6), _color("teak", 2))
	_thatch(image, 8, 44, 14.0, 38.0)
	# The ladder.
	for y: int in range(59, 79):
		_dot(image, 35, y, _color("teak", 5))
		_dot(image, 44, y, _color("teak", 3))
		if y % 4 == 0:
			_block(image, Rect2i(35, y, 10, 1), _color("teak", 4))
	_outline(image, _color("teak", 0))
	return image


## A shaggy roof from row `top` to `foot`, `narrow` to `wide` px to each side.
func _thatch(image: Image, top: int, foot: int, narrow: float, wide: float) -> void:
	for y: int in range(top, foot + 5):
		var t: float = clampf((y - top) / float(foot - top), 0.0, 1.0)
		var half: float = lerpf(narrow, wide, pow(t, 0.8))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			if y > foot - 1 + posmod(x * 7, 6):
				continue
			var u: float = (x - 40.0) / half
			var tone: float = 0.8 - 0.22 * u - 0.2 * t
			var band: int = posmod(y - top + int(2.0 * absf(u)), 9)
			if band > 6:
				tone -= 0.32
			if posmod(x * 5 + y / 3, 7) == 0:
				tone -= 0.2
			_dot(image, x, y, _color("thatch", _art.call(&"step_for", clampf(tone, 0.0, 0.99))))
	_block(image, Rect2i(int(41 - narrow), top - 2, int(narrow * 2) - 1, 3), _color("thatch", 2))
	_block(image, Rect2i(int(41 - narrow), top - 2, int(narrow * 2) - 1, 1), _color("thatch", 5))


## A round hut roofed with one leaf after another.
func _house_leaf() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(46, 79):
		for x: int in range(12, 69):
			var u: float = (x - 40.0) / 28.0
			var step: int = 5 if u < -0.2 else (4 if u < 0.5 else 3)
			if y < 51:
				step -= 2
			if y > 73:
				_dot(image, x, y, _color("mossrock", 2 if posmod(x, 7) == 0 else 4))
			elif posmod(x + (y / 4) * 3, 12) == 0:
				_dot(image, x, y, _color("drumhide", step - 1))
			else:
				_dot(image, x, y, _color("drumhide", step))
	# A band of painted waves around the wall.
	for x: int in range(13, 68):
		var y: int = 69 + int(1.6 * sin(x * 0.7))
		_block(image, Rect2i(x, y, 1, 2), Color("c8503c"))
	for y: int in range(-11, 12):
		for x: int in range(-7, 8):
			if y > 0 or Vector2(x / 7.5, y / 11.0).length() < 1.0:
				var edge: bool = absi(x) > 5 or (y < 0 and Vector2(x / 5.5, y / 9.0).length() > 1.0)
				_dot(image, 40 + x, 67 + y, _color("teak", 4) if edge else NIGHT)
	for x: int in range(35, 46):
		for y: int in range(60, 70 - posmod(x, 3)):
			_dot(image, x, y, Color("c8503c") if (x / 2) % 2 == 0 else Color("f4dc9a"))
	for x: int in [21, 56]:
		_block(image, Rect2i(x - 1, 56, 7, 7), _color("teak", 2))
		_block(image, Rect2i(x, 57, 5, 5), GLOW)
	# The leaves, from the hem up.
	for row: int in 5:
		var y: int = 46 - row * 8
		var half: float = 36.0 - row * 6.5
		var count: int = 7 - row
		for i: int in count:
			var x: float = 40.0 + (i - (count - 1) / 2.0) * (half * 2.0 / count)
			_leaf(image, Vector2(x, y), half / count + 2.4, 10.0, i % 2)
	_leaf(image, Vector2(40, 7), 5.0, 8.0, 0)
	_outline(image, _color("kapok", 0))
	return image


## One broad leaf hanging down from `at`.
func _leaf(image: Image, at: Vector2, half: float, tall: float, shade: int) -> void:
	for y: int in range(-4, int(tall) + 1):
		var t: float = (y + 4) / (tall + 4.0)
		var wide: float = half * sqrt(maxf(0.0, 1.0 - pow(maxf(t * 2.0 - 1.0, 0.0), 2.0)))
		for x: int in range(ceili(-wide), floori(wide) + 1):
			var step: int = 4 - shade if x < 0 else 3 - shade
			if x == 0:
				step = 5
			elif absf(x) > wide - 1.0:
				step = 1
			elif posmod(y + absi(x), 4) == 0:
				step -= 1
			_dot(image, int(at.x) + x, int(at.y) + y, _color("kapok", maxi(1, step)))


## A drum as wide as a cart; three people beat it on feast days.
func _great_drum() -> Image:
	var image: Image = _canvas(Vector2i(48, 48))
	for y: int in range(20, 46):
		var half: float = 19.0 - 3.0 * sin((y - 20) / 26.0 * PI)
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			var u: float = (x - 24.0) / half
			_dot(image, x, y, _color("teak", 4 if u < -0.45 else (3 if u < 0.3 else 2)))
	for x: int in range(6, 43):
		var y: int = 27 + absi(posmod(x, 12) - 6) * 2
		if _filled(image, x, y):
			_block(image, Rect2i(x, y, 1, 2), Color("f4dc9a"))
	_block(image, Rect2i(5, 42, 38, 3), Color("c8503c"))
	for y: int in range(-7, 8):
		for x: int in range(-20, 21):
			var d: float = Vector2(x / 20.0, y / 7.0).length()
			if d <= 1.0:
				var step: int = 1 if d > 0.92 else (5 if d < 0.55 and x < 4 else 4)
				_dot(image, 24 + x, 19 + y, _color("drumhide", step))
	for x: int in [15, 24, 33]:
		_block(image, Rect2i(x - 2, 18, 4, 2), Color("c8503c"))
	_outline(image, _color("teak", 0))
	return image


## Three carved faces, one on another; the top one is laughing.
func _mask_totem() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	for side: int in [-1, 1]:  # wings
		for i: int in 14:
			var y: int = 22 - i / 2
			_block(
				image, Rect2i(24 + side * (9 + i), y, 1, 9 - i / 3), _color("sunpetal", 4 - i % 3)
			)
	var paints: Array[Color] = [Color("4fb0a0"), Color("c8503c"), Color("e8b84a")]
	for face: int in 3:
		var top: int = 12 + face * 22
		for y: int in range(top, top + 22):
			var half: float = 10.0 - (1.5 if (y - top) in [0, 21] else 0.0)
			for x: int in range(ceili(24 - half), floori(24 + half) + 1):
				var u: float = (x - 24.0) / half
				_dot(image, x, y, _color("teak", 4 if u < -0.4 else (3 if u < 0.35 else 2)))
		_block(image, Rect2i(14, top + 1, 21, 3), paints[face])
		for x: int in [17, 27]:
			_block(image, Rect2i(x, top + 7, 5, 4), Color("f4ecd8"))
			_block(image, Rect2i(x + 1 + face % 2, top + 8, 2, 3), NIGHT)
			_block(image, Rect2i(x, top + 5, 5, 1), paints[face].darkened(0.25))
		_block(image, Rect2i(23, top + 9, 3, 5), _color("teak", 5))
		_block(image, Rect2i(17, top + 16, 15, 4), NIGHT)
		for x: int in range(18, 32, 3):
			_block(image, Rect2i(x, top + 16, 2, 2 if face > 0 else 1), Color("f4ecd8"))
	_outline(image, _color("teak", 0))
	return image


## The flower everybody in Blossomdeep sets their clock by.
func _great_corolla() -> Image:
	var image: Image = _canvas(HOUSE)
	_branch(image, Vector2(40, 78), Vector2(38, 44), 4.6, 3.6, "fernleaf")
	for side: int in [-1, 1]:
		for i: int in 33:
			var t: float = i / 32.0
			var at: Vector2 = Vector2(39 + side * 34.0 * t, 74 - 14.0 * sin(t * 2.6))
			var wide: float = 6.0 * sin(PI * clampf(t * 0.95 + 0.05, 0.0, 1.0))
			for w: int in range(-ceili(wide), ceili(wide) + 1):
				var step: int = 5 if w == 0 else (4 if w < 0 else 2)
				_dot(image, int(at.x), int(at.y) + w, _color("fernleaf", step))
	_outline(image, _color("fernleaf", 0))
	var outer: Image = _canvas(HOUSE)
	_petals(outer, Vector2(40, 30), 38.0, 0.68, "pinkpetal", 9)
	_outline(outer, _color("pinkpetal", 0))
	_petals(outer, Vector2(40, 28), 22.0, 0.66, "sunpetal", 8)
	_over(image, outer)
	for i: int in 9:  # stamens
		var tip: Vector2 = Vector2(40, 26) + Vector2.from_angle(i * TAU / 9.0) * Vector2(11, 7)
		_branch(image, Vector2(40, 26), tip - Vector2(0, 5), 0.5, 0.5, "drumhide")
		_block(image, Rect2i(Vector2i(tip) - Vector2i(1, 6), Vector2i(3, 2)), Color("fff2b8"))
	return image


## The Green Stair: a stepped temple the jungle is still climbing.
func _stair_ruin() -> Image:
	var image: Image = _canvas(BIG)
	for level: int in 5:
		var top: int = 14 + level * 18
		var half: int = 24 + level * 11
		for y: int in range(top, top + 19):
			for x: int in range(72 - half, 72 + half):
				var row: int = (y - top) / 6
				var joint: bool = (y - top) % 6 == 5 or posmod(x + row * 7 + level * 3, 13) == 0
				var u: float = (x - 72.0) / half
				var step: int = 4 if u < -0.2 else 3
				if y - top < 3:
					step = 5 if u < 0.4 else 4
				elif joint:
					step -= 2
				_dot(image, x, y, _color("mossrock", maxi(1, step)))
			_dot(image, 72 + half - 1, y, _color("mossrock", 1))
	# The stairs, up the middle.
	for y: int in range(18, 105):
		for x: int in range(60, 85):
			var step: int = 5 if (y - 18) % 4 == 0 else (3 if (y - 18) % 4 < 3 else 1)
			if x in [60, 61, 83, 84]:
				step = 2
			_dot(image, x, y, _color("mossrock", step))
	# The shrine on top, with something looking out.
	_block(image, Rect2i(56, 2, 33, 16), _color("mossrock", 3))
	_block(image, Rect2i(53, 0, 39, 4), _color("mossrock", 5))
	_block(image, Rect2i(65, 6, 15, 12), NIGHT)
	for x: int in [68, 75]:
		_block(image, Rect2i(x, 10, 2, 2), GLOW)
	_outline(image, _color("mossrock", 0))
	for x: int in range(6, 138):  # moss and creepers over every ledge
		for level: int in 5:
			var y: int = 14 + level * 18
			var hang: int = maxi(0, posmod(x * 7 + level * 5, 13) - 5)
			if absi(x - 72) < 14 or not _filled(image, x, y + 1):
				continue
			for i: int in hang:
				_dot(image, x, y + i, _color("kapok", 4 if i < 2 else (3 if i < 4 else 2)))
	var crown: Image = _canvas(BIG)
	_lobe(crown, Vector2(24, 88), Vector2(16, 10), "kapok", 4.0)
	_lobe(crown, Vector2(121, 72), Vector2(14, 10), "kapok", 4.0)
	_lobe(crown, Vector2(112, 38), Vector2(9, 7), "kapok", 3.6)
	_outline(crown, _color("kapok", 0))
	_over(image, crown)
	return image


## The tree the lightning never leaves alone: split to the root, still standing.
func _struck_giant() -> Image:
	var image: Image = _canvas(BIG)
	for foot: Array in [[14, 106], [40, 110], [104, 110], [130, 105]]:
		_branch(image, Vector2(foot[0], foot[1]), Vector2(72, 82), 3.0, 9.0, "ghostwood")
	_branch(image, Vector2(66, 98), Vector2(56, 52), 14.0, 9.0, "ghostwood")
	_branch(image, Vector2(80, 98), Vector2(92, 56), 13.0, 8.0, "ghostwood")
	for limb: Array in [
		[Vector2(56, 52), Vector2(38, 26), 8.0, 4.0],
		[Vector2(38, 26), Vector2(14, 16), 4.0, 1.5],
		[Vector2(40, 30), Vector2(44, 5), 3.6, 1.2],
		[Vector2(92, 56), Vector2(104, 30), 7.0, 4.0],
		[Vector2(104, 30), Vector2(98, 6), 3.6, 1.2],
		[Vector2(103, 33), Vector2(132, 18), 4.0, 1.4],
		[Vector2(58, 62), Vector2(26, 50), 3.4, 1.2],
		[Vector2(94, 64), Vector2(122, 54), 3.4, 1.2],
	]:
		_branch(image, limb[0], limb[1], limb[2], limb[3], "ghostwood")
	_outline(image, _color("ghostwood", 0))
	# The split, full of light.
	for y: int in range(48, 104):
		var t: float = (y - 48) / 55.0
		var half: float = 9.0 * (1.0 - t) * (1.0 - t) + 1.2
		var middle: float = 73.0 + 1.6 * sin(y * 0.55)
		for x: int in range(ceili(middle - half - 1), floori(middle + half + 1) + 1):
			if not _filled(image, x, y):
				continue
			var u: float = absf(x - middle) / half
			_dot(image, x, y, _color("spark", 5 if u < 0.4 else (3 if u < 0.85 else 1)))
	for bolt: Array in [
		[Vector2(70, 84), Vector2(48, 44)],
		[Vector2(48, 44), Vector2(24, 21)],
		[Vector2(77, 84), Vector2(98, 46)],
		[Vector2(98, 46), Vector2(120, 25)],
		[Vector2(66, 90), Vector2(36, 107)],
		[Vector2(80, 90), Vector2(112, 106)],
	]:
		for i: int in 41:
			var at: Vector2 = (bolt[0] as Vector2).lerp(bolt[1], i / 40.0)
			at += Vector2(2.4 * sin(i * 1.3), 1.4 * sin(i * 2.1))
			if _filled(image, int(at.x), int(at.y)):
				_dot(image, int(at.x), int(at.y), _color("spark", 4 if i % 4 > 0 else 5))
				_dot(image, int(at.x) + 1, int(at.y), _color("spark", 2))
	for x: int in range(10, 134):
		if posmod(x * 7, 13) < 5:
			_dot(image, x, 108 - posmod(x, 3), _color("spark", 3))
	return image
