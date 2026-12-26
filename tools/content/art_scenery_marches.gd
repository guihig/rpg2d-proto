extends RefCounted
## The Russet Marches' part of the scenery sheet (see art_scenery.gd for the style):
## apple trees and birches, oaks and maples in their last colors, bare trees full of
## crows, what two armies left lying in the stubble, timbered houses, a mill, the Crow
## Gate and the Broken Crown. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const NIGHT: Color = Color("241a34")
const APPLE: Array[Color] = [Color("8c1e34"), Color("d83c40"), Color("ffa078")]
const STEEL: Array[Color] = [Color("4c5068"), Color("8a90a4"), Color("d4dae2")]
const GOLD: Array[Color] = [Color("8c5518"), Color("d9952b"), Color("ffd860")]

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
		_put(sheet, "appletree_" + letter, _apple_tree(i))
		_put(sheet, "russetoak_" + letter, _broad_tree(i, "russetleaf"))
		_put(sheet, "maple_" + letter, _broad_tree(i + 2, "crimsonleaf"))
		_put(sheet, "crowtree_" + letter, _crow_tree(i))
		_put(sheet, "birch_" + letter, _birch(i))
		_put(sheet, "deadbanner_" + letter, _dead_banner(i))
		_put(sheet, "haybale_" + letter, _hay(i))
		_put(sheet, "pumpkin_" + letter, _pumpkins(i))
		_put(sheet, "leafpile_" + letter, _leaf_pile(["russetleaf", "goldleaf"][i]))
		_put(sheet, "spears_" + letter, _spears(i))
		_put(sheet, "grave_" + letter, _grave(i))
		_put(sheet, "crownshard_" + letter, _crown_shard(i))
	_put(sheet, "applecrate_a", _apple_crate())
	_put(sheet, "oldshields_a", _old_shields())
	_put(sheet, "marchrock_a", _boulders([[16, 22.5, 11, 7.5]], "marchrock"))
	_put(sheet, "marchrock_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "marchrock"))
	_plants(sheet)
	_put(sheet, "house_timber", _house_timber("russetleaf"))
	_put(sheet, "house_barn", _house_timber("goldleaf"))
	_put(sheet, "stall_apple", _amber.call(&"_stall", Color("b8403c"), Color("f4dc9a")))
	_put(sheet, "scarecrow", _scarecrow())
	_put(sheet, "warbanner", _war_banner())
	_put(sheet, "windmill", _windmill())
	_put(sheet, "ship_apple", _amber.call(&"ship", Color("d8864a"), Color("b0603a"), &"apple"))
	_put(sheet, "crow_gate", _crow_gate())
	_put(sheet, "broken_crown", _broken_crown())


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
	return _props.call(&"_boulders", rocks, ramp, false)


func _over(image: Image, top: Image) -> void:
	image.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)


func _apple(image: Image, at: Vector2i) -> void:
	_block(image, Rect2i(at, Vector2i(3, 3)), APPLE[1])
	_block(image, Rect2i(at + Vector2i(0, 2), Vector2i(3, 1)), APPLE[0])
	_dot(image, at.x, at.y, APPLE[2])


## A crow of 7×6 px, looking left or right.
func _crow(image: Image, at: Vector2i, side: int) -> void:
	for cell: Vector2i in [
		Vector2i(-3, -4),
		Vector2i(-2, -4),
		Vector2i(-2, -5),
		Vector2i(-2, -3),
		Vector2i(-1, -3),
		Vector2i(-1, -2),
		Vector2i(0, -3),
		Vector2i(0, -2),
		Vector2i(1, -2),
		Vector2i(1, -1),
		Vector2i(0, -1),
		Vector2i(2, -1),
		Vector2i(3, 0),
		Vector2i(-1, -1),
	]:
		_dot(image, at.x + cell.x * side, at.y + cell.y, Color("40386a"))
	_dot(image, at.x - 3 * side, at.y - 4, GOLD[1])
	_dot(image, at.x - 2 * side, at.y - 5, Color("7a70a8"))
	_dot(image, at.x, at.y - 3, Color("6a6098"))
	_dot(image, at.x + side, at.y - 2, Color("6a6098"))


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## Low and round, more apple than leaf.
func _apple_tree(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	_branch(trunk, Vector2(24, 61), Vector2(22, 44), 4.4, 3.2, "bark")
	_branch(trunk, Vector2(22, 46), Vector2(13, 34), 2.6, 1.6, "bark")
	_branch(trunk, Vector2(23, 46), Vector2(34, 34), 2.6, 1.6, "bark")
	for foot: float in [17.0, 31.0]:
		_branch(trunk, Vector2(foot, 61), Vector2(24, 55), 1.0, 2.4, "bark")
	var crown: Image = _canvas(TREE)
	var ramp: String = ["goldleaf", "russetleaf"][variant]
	for entry: Array in [
		[Vector2(24, 36), Vector2(15, 7)],
		[Vector2(12, 31), Vector2(9, 8)],
		[Vector2(36, 30 + variant), Vector2(9, 8)],
		[Vector2(23 + variant * 2, 23), Vector2(14, 10)],
	]:
		_lobe(crown, entry[0], entry[1], ramp, 3.8)
	var out: Image = _art.call(&"_assemble", trunk, crown, "bark", ramp)
	for at: Array in [
		[9, 32], [17, 25], [27, 20], [34, 29], [25, 34], [15, 38], [38, 35], [29, 41]
	]:
		if _filled(out, at[0] + 1, at[1] + 3):
			_apple(out, Vector2i(at[0] + variant, at[1] - variant))
	for at: Array in [[10, 59], [36, 58]]:
		_apple(out, Vector2i(at[0] - variant, at[1]))
	return out


## An oak or a maple in its last weeks: 0–1 broad, 2–3 tall like a flame.
func _broad_tree(shape: int, ramp: String) -> Image:
	var trunk: Image = _canvas(TREE)
	_branch(trunk, Vector2(24, 61), Vector2(24, 36), 4.6, 3.4, "bark")
	for foot: float in [16.0, 33.0]:
		_branch(trunk, Vector2(foot, 61), Vector2(24, 54), 1.0, 2.8, "bark")
	var crown: Image = _canvas(TREE)
	var lobes: Array = [
		[
			[Vector2(24, 39), Vector2(16, 7)],
			[Vector2(12, 31), Vector2(10, 9)],
			[Vector2(36, 30), Vector2(10, 9)],
			[Vector2(24, 18), Vector2(16, 12)],
		],
		[
			[Vector2(25, 41), Vector2(14, 6)],
			[Vector2(13, 34), Vector2(11, 8)],
			[Vector2(37, 34), Vector2(9, 8)],
			[Vector2(20, 22), Vector2(13, 11)],
			[Vector2(33, 20), Vector2(10, 9)],
			[Vector2(25, 31), Vector2(9, 8)],
		],
		[
			[Vector2(24, 42), Vector2(13, 6)],
			[Vector2(15, 34), Vector2(9, 8)],
			[Vector2(34, 33), Vector2(9, 9)],
			[Vector2(24, 23), Vector2(13, 11)],
			[Vector2(25, 11), Vector2(7, 8)],
		],
		[
			[Vector2(24, 40), Vector2(15, 7)],
			[Vector2(14, 30), Vector2(9, 9)],
			[Vector2(35, 32), Vector2(8, 8)],
			[Vector2(26, 19), Vector2(12, 11)],
			[Vector2(18, 13), Vector2(7, 8)],
			[Vector2(24, 29), Vector2(8, 8)],
		],
	][shape]
	for entry: Array in lobes:
		_lobe(crown, entry[0], entry[1], ramp, 4.2)
	return _art.call(&"_assemble", trunk, crown, "bark", ramp)


## Bare, black, and never empty.
func _crow_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var limbs: Array = [
		[
			[Vector2(24, 61), Vector2(26, 38), 4.4, 3.0],
			[Vector2(26, 38), Vector2(20, 22), 2.8, 1.8],
			[Vector2(20, 22), Vector2(25, 6), 1.6, 0.6],
			[Vector2(26, 40), Vector2(39, 29), 2.2, 1.2],
			[Vector2(39, 29), Vector2(43, 15), 1.2, 0.5],
			[Vector2(21, 26), Vector2(8, 20), 1.8, 1.0],
			[Vector2(8, 20), Vector2(5, 9), 1.0, 0.5],
			[Vector2(38, 30), Vector2(33, 19), 1.0, 0.5],
		],
		[
			[Vector2(24, 61), Vector2(20, 42), 4.6, 3.2],
			[Vector2(20, 42), Vector2(27, 27), 2.8, 1.8],
			[Vector2(27, 27), Vector2(22, 11), 1.6, 0.6],
			[Vector2(20, 43), Vector2(7, 32), 2.2, 1.0],
			[Vector2(7, 32), Vector2(8, 18), 1.0, 0.5],
			[Vector2(27, 29), Vector2(41, 24), 1.8, 1.0],
			[Vector2(41, 24), Vector2(42, 12), 1.0, 0.5],
		],
	][variant]
	for foot: float in [14.0, 34.0]:
		_branch(image, Vector2(foot, 61), Vector2(24, 53), 1.0, 2.8, "crowbark")
	for limb: Array in limbs:
		_branch(image, limb[0], limb[1], limb[2], limb[3], "crowbark")
	_outline(image, _color("crowbark", 0))
	for y: int in 4:
		for x: int in 3:
			_dot(image, 23 + x - variant * 2, 48 + y, NIGHT)
	var perches: Array = [
		[[Vector2i(11, 20), 1], [Vector2i(34, 28), -1], [Vector2i(24, 9), 1]],
		[[Vector2i(33, 25), -1], [Vector2i(12, 33), 1]],
	][variant]
	for perch: Array in perches:
		_crow(image, perch[0], perch[1])
	return image


## White and slim, with a purse of gold.
func _birch(variant: int) -> Image:
	var trunk: Image = _canvas(TREE)
	_branch(trunk, Vector2(23, 61), Vector2(25 - variant * 3, 20), 2.8, 1.6, "birchbark")
	_branch(trunk, Vector2(24, 40), Vector2(34, 30), 1.4, 0.8, "birchbark")
	for y: int in range(22, 60, 5):
		for x: int in 48:
			if _filled(trunk, x, y) and posmod(x + y, 4) > 0:
				_dot(trunk, x, y, _color("birchbark", 0 if posmod(y, 2) == 0 else 1))
	var crown: Image = _canvas(TREE)
	for entry: Array in [
		[Vector2(17, 36), Vector2(7, 7)],
		[Vector2(32, 30), Vector2(8, 8)],
		[Vector2(19 + variant * 3, 23), Vector2(9, 8)],
		[Vector2(25 - variant * 2, 12), Vector2(8, 8)],
	]:
		_lobe(crown, entry[0], entry[1], "goldleaf", 3.2)
	return _art.call(&"_assemble", trunk, crown, "birchbark", "goldleaf")


## A standard nobody came back for: a pole, a crossbar, and what the wind left of it.
func _dead_banner(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [-4.0, 5.0][variant]
	var top: Vector2 = Vector2(24 + lean, 8)
	_branch(image, Vector2(24, 61), top, 1.6, 1.2, "bark")
	_branch(image, top + Vector2(-10, 5), top + Vector2(10, 3), 1.0, 1.0, "bark")
	for x: int in range(-9, 10):
		var hang: int = 24 + int(6.0 * sin(x * 0.9 + variant * 2.0)) - posmod(x * 7, 9)
		for y: int in hang:
			if y > 10 and posmod(x * 5 + y * 3, 23) == 0:
				continue
			var step: int = 4 if posmod(x + 9, 7) < 2 else (3 if posmod(x + 9, 7) < 5 else 2)
			if y < 2:
				step = 1
			var at: Vector2i = Vector2i(top) + Vector2i(x + int(1.5 * sin(y * 0.3)), 5 + y)
			_dot(image, at.x, at.y, _color(["banner", "slate"][variant], step))
	for i: int in 6:  # what is left of its sign
		_block(
			image, Rect2i(Vector2i(top) + Vector2i(-3 + i, 14 - i % 2 * 3), Vector2i(1, 5)), GOLD[1]
		)
	_outline(image, _color("bark", 0))
	_block(image, Rect2i(Vector2i(top) - Vector2i(1, 5), Vector2i(3, 5)), GOLD[1])
	_dot(image, int(top.x), int(top.y) - 6, GOLD[2])
	for x: int in range(17, 32):
		_dot(image, x, 61, _color("stubble", 2 + posmod(x, 3)))
	return image


# --- Props (32×32) ------------------------------------------------------------------------


func _hay(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	if variant == 0:  # a rolled bale
		for y: int in range(-10, 11):
			for x: int in range(-12, 13):
				var d: float = Vector2(x / 12.0, y / 10.0).length()
				if d > 1.0:
					continue
				var ring: bool = posmod(int(d * 10.0 + atan2(y, x)), 3) == 0
				var step: int = 4 if x + y < 0 else 3
				_dot(image, 16 + x, 19 + y, _color("goldleaf", step - (1 if ring else 0)))
	else:  # a stook
		for y: int in range(7, 30):
			var half: float = 5.0 + 6.0 * absf((y - 14) / 15.0)
			for x: int in range(ceili(16 - half), floori(16 + half) + 1):
				var step: int = 4 if posmod(x * 3, 5) < 2 else (3 if x < 18 else 2)
				_dot(image, x, y, _color("goldleaf", step))
		for x: int in range(8, 25):
			_dot(image, x, 6 + posmod(x * 5, 4), _color("goldleaf", 5))
		_block(image, Rect2i(10, 14, 12, 2), Color("a03c2c"))
	_outline(image, _color("goldleaf", 0))
	return image


func _pumpkins(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var all: Array = [[Vector2(15, 20), Vector2(10, 8)], [Vector2(25, 25), Vector2(5, 4)]]
	if variant == 1:
		all = [[Vector2(20, 22), Vector2(8, 6.5)], [Vector2(9, 24), Vector2(6, 5)]]
	for entry: Array in all:
		var at: Vector2 = entry[0]
		var r: Vector2 = entry[1]
		for y: int in range(-ceili(r.y), ceili(r.y) + 1):
			for x: int in range(-ceili(r.x), ceili(r.x) + 1):
				var u: Vector2 = Vector2(x, y) / r
				if u.length() > 1.0:
					continue
				var rib: float = absf(sin(asin(clampf(u.x, -1.0, 1.0)) * 3.0))
				var step: int = 4 if u.x + u.y < 0.1 else 3
				if rib < 0.25:
					step -= 1
				if u.y > 0.6:
					step -= 1
				_dot(image, int(at.x) + x, int(at.y) + y, _color("russetleaf", step))
		_block(image, Rect2i(int(at.x) - 1, int(at.y - r.y) - 2, 3, 3), _color("fernleaf", 2))
	_outline(image, _color("russetleaf", 0))
	for i: int in 9:
		_dot(image, 4 + i * 3, 29 - posmod(i, 2), _color("fernleaf", 3))
	return image


func _apple_crate() -> Image:
	var image: Image = _canvas(PROP)
	_block(image, Rect2i(5, 17, 22, 12), _color("bark", 3))
	for y: int in [17, 21, 25]:
		_block(image, Rect2i(5, y, 22, 1), _color("bark", 5))
		_block(image, Rect2i(5, y + 3, 22, 1), _color("bark", 1))
	for x: int in [5, 24]:
		_block(image, Rect2i(x, 16, 3, 13), _color("bark", 4))
	for i: int in 7:
		_apple(image, Vector2i(6 + i * 3, 14 - posmod(i * 2, 3)))
	for i: int in 4:
		_apple(image, Vector2i(9 + i * 4, 11))
	_outline(image, _color("bark", 0))
	return image


func _leaf_pile(ramp: String) -> Image:
	var image: Image = _canvas(PROP)
	_lobe(image, Vector2(16, 24), Vector2(13, 5), ramp, 2.6)
	_lobe(image, Vector2(15, 20), Vector2(8, 5), ramp, 2.4)
	_outline(image, _color(ramp, 0))
	return image


## Spears stuck in the ground, and a helmet that won't be needed.
func _spears(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var all: Array = [
		[[9, 29, 5, 5], [16, 29, 18, 3], [23, 29, 29, 8]], [[12, 29, 17, 4], [21, 29, 15, 7]]
	][variant]
	for spear: Array in all:
		var foot: Vector2 = Vector2(spear[0], spear[1])
		var tip: Vector2 = Vector2(spear[2], spear[3])
		_branch(image, foot, tip, 0.7, 0.7, "bark")
		_block(image, Rect2i(Vector2i(tip) - Vector2i(1, 1), Vector2i(3, 4)), STEEL[1])
		_dot(image, int(tip.x), int(tip.y) - 2, STEEL[2])
		_dot(image, int(tip.x), int(tip.y), STEEL[2])
	var at: Vector2i = [Vector2i(20, 26), Vector2i(8, 26)][variant]
	for y: int in range(-5, 3):
		for x: int in range(-5, 6):
			if Vector2(x / 5.0, minf(y, 0.0) / 5.0).length() <= 1.0:
				_dot(
					image,
					at.x + x,
					at.y + y,
					STEEL[2 if x < -1 and y < -1 else (1 if x < 3 else 0)]
				)
	_block(image, Rect2i(at.x - 5, at.y + 1, 11, 1), STEEL[0])
	_outline(image, Color("2a2438"))
	return image


func _old_shields() -> Image:
	var image: Image = _canvas(PROP)
	for entry: Array in [
		[Vector2(21, 17), "slate", Vector2(8, 9)], [Vector2(11, 21), "banner", Vector2(8, 8)]
	]:
		var at: Vector2 = entry[0]
		var part: Image = _canvas(PROP)
		var r: Vector2 = entry[2]
		for y: int in range(-10, 11):
			for x: int in range(-10, 11):
				var d: float = (Vector2(x, y) / r).length()
				if d > 1.0:
					continue
				var key: Color = _color(entry[1], 4 if x + y < 0 else 3)
				if d > 0.8:
					key = STEEL[1 if x + y < 2 else 0]
				elif absi(x) < 2:
					key = _color("plaster", 4 if y < 0 else 3)
				if d < 0.28:
					key = STEEL[2]
				_dot(part, int(at.x) + x, int(at.y) + y, key)
		_outline(part, Color("2a2438"))
		_over(image, part)
	return image


## A stone for somebody: one with a name, one with only a helmet.
func _grave(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(9, 29):
		var half: float = 7.0 if y > 13 else 7.0 * sqrt(1.0 - pow((13 - y) / 5.0, 2.0))
		for x: int in range(ceili(16 - half), floori(16 + half) + 1):
			_dot(
				image,
				x + (1 if variant == 1 and y < 18 else 0),
				y,
				_color("marchrock", 4 if x < 14 else 3)
			)
	for y: int in [16, 19, 22]:
		_block(image, Rect2i(12, y, 8 - posmod(y, 3), 1), _color("marchrock", 1))
	_block(image, Rect2i(7, 28, 18, 2), _color("marchrock", 2))
	_outline(image, _color("marchrock", 0))
	if variant == 1:
		_crow(image, Vector2i(17, 8), 1)
	for x: int in range(6, 27, 2):
		_dot(image, x, 30 - posmod(x, 3), _color("goldleaf", 3))
	return image


## A piece of the crown: a standing stone with gold still in its cracks.
func _crown_shard(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var points: Array = [[8, 3, 7.0], [21, 11, 6.0]] if variant == 0 else [[17, 6, 7.5]]
	for point: Array in points:
		for y: int in range(point[1], 30):
			var t: float = (y - point[1]) / float(30 - point[1])
			var half: float = lerpf(1.0, point[2], pow(t, 0.7))
			var middle: float = point[0] + 2.0 * (1.0 - t) + 1
			for x: int in range(ceili(middle - half), floori(middle + half) + 1):
				var u: float = (x - middle) / half
				_dot(image, x, y, _color("crownrock", 5 if u < -0.5 else (4 if u < 0.1 else 2)))
	_outline(image, _color("crownrock", 0))
	for i: int in 13:
		var at: Vector2i = Vector2i(9 + variant * 8 + [0, 1, 1, 0, -1][i % 5], 13 + i)
		_dot(image, at.x, at.y, GOLD[2 if i % 3 == 0 else 1])
	return image


# --- Ground plants (16×16) ------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	_put(sheet, "fallen_a", _specks([[3, 5], [9, 3], [12, 9], [6, 11]], "russetleaf"))
	_put(sheet, "fallen_b", _specks([[4, 8], [10, 6], [8, 12]], "goldleaf"))
	_put(sheet, "fallen_c", _specks([[2, 4], [11, 11]], "crimsonleaf"))
	_put(sheet, "straw_a", _blades([[3, 5, 1], [6, 7, 0], [9, 5, 1], [12, 6, -1]], "goldleaf", 13))
	_put(sheet, "straw_b", _blades([[4, 6, 0], [8, 4, 1], [11, 6, 0]], "stubble", 12))
	_put(sheet, "aster_a", _asters([Vector2i(5, 6), Vector2i(11, 8)], Color("a86cc8")))
	_put(sheet, "aster_b", _asters([Vector2i(8, 6)], Color("e8e0f4")))
	_put(sheet, "feather_a", _feather(Vector2i(4, 11), 1))
	_put(sheet, "feather_b", _feather(Vector2i(12, 12), -1))
	_put(sheet, "russula_a", _russula([[4, 10, 2], [10, 11, 3]]))
	_put(sheet, "russula_b", _russula([[7, 11, 3], [12, 8, 1]]))
	_put(sheet, "maplefall_a", _specks([[3, 9], [8, 4], [12, 7], [7, 12]], "crimsonleaf"))
	_put(sheet, "maplefall_b", _specks([[5, 5], [11, 10]], "crimsonleaf"))
	_put(sheet, "oldarrow_a", _old_arrow(5, 11))
	_put(sheet, "oldarrow_b", _old_arrow(11, 6))


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	return _props.call(&"_blades", blades, ramp, foot)


func _specks(spots: Array, ramp: String) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for i: int in spots.size():
		var at: Vector2i = Vector2i(spots[i][0], spots[i][1])
		_block(image, Rect2i(at, Vector2i(3, 1) if i % 2 == 0 else Vector2i(2, 2)), _color(ramp, 3))
		_dot(image, at.x, at.y, _color(ramp, 4))
		_dot(image, at.x + 1, at.y + 1 + (i + 1) % 2, _color(ramp, 1))
	return image


func _asters(spots: Array[Vector2i], tone: Color) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		for y: int in range(at.y + 1, 14):
			_dot(image, at.x, y, _color("auburn", 1))
		_dot(image, at.x + 1, 11, _color("auburn", 2))
		for arm: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			_dot(image, at.x + arm.x, at.y + arm.y, tone)
			_dot(image, at.x + arm.x + arm.y, at.y + arm.y - arm.x, tone.darkened(0.25))
		_dot(image, at.x, at.y, GOLD[2])
	return image


func _feather(from: Vector2i, side: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for i: int in 8:
		_dot(image, from.x + i * side, from.y - i / 2, Color("6a6088"))
		if i > 2:
			_dot(image, from.x + i * side, from.y - i / 2 - 1, NIGHT)
			_dot(image, from.x + i * side, from.y - i / 2 + 1, NIGHT)
	return image


func _russula(caps: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for cap: Array in caps:
		_block(image, Rect2i(cap[0], cap[1], 1, 14 - cap[1]), _color("birchbark", 4))
		_block(
			image,
			Rect2i(cap[0] - cap[2] / 2 - 1, cap[1] - 1, cap[2] + 2, 2),
			_color("crimsonleaf", 3)
		)
		_block(image, Rect2i(cap[0] - cap[2] / 2, cap[1] - 2, cap[2], 1), _color("crimsonleaf", 4))
	return image


func _old_arrow(x: int, y: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for i: int in 8:
		_dot(image, x + i / 3, y + 2 - i, _color("bark", 3 if i % 3 > 0 else 4))
	for i: int in 3:
		_dot(image, x + 1 + i / 2, y - 5 - i, Color("d8d0c4"))
		_dot(image, x + 3 + i / 2, y - 5 - i, _color("banner", 3))
	return image


# --- Houses --------------------------------------------------------------------------------


## White plaster between dark beams, under a roof of wooden shingles.
func _house_timber(roof: String) -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(40, 78):
		for x: int in range(9, 72):
			var step: int = 5 if x < 30 else (4 if x < 58 else 3)
			if y < 47:
				step -= 2
			if y > 72:
				_dot(image, x, y, _color("marchrock", 2 if posmod(x + (y / 3) * 4, 8) == 0 else 4))
			else:
				_dot(image, x, y, _color("plaster", step))
	for x: int in [9, 28, 49, 68]:
		_block(image, Rect2i(x, 42, 3, 31), _color("bark", 2))
		_block(image, Rect2i(x, 42, 1, 31), _color("bark", 3))
	_block(image, Rect2i(9, 57, 62, 2), _color("bark", 2))
	_block(image, Rect2i(9, 72, 62, 1), _color("bark", 1))
	for i: int in 13:  # braces
		_block(image, Rect2i(13 + i, 71 - i, 2, 1), _color("bark", 2))
		_block(image, Rect2i(66 - i, 71 - i, 2, 1), _color("bark", 2))
	_block(image, Rect2i(33, 57, 15, 21), _color("bark", 1))
	_block(image, Rect2i(35, 59, 11, 19), Color("7c3f2c"))
	_block(image, Rect2i(40, 59, 1, 19), Color("5c2c24"))
	_dot(image, 44, 69, GOLD[2])
	for x: int in [16, 55]:
		_block(image, Rect2i(x - 1, 47, 10, 9), _color("bark", 1))
		_block(image, Rect2i(x, 48, 8, 7), GLOW)
		_block(image, Rect2i(x + 4, 48, 1, 7), _color("bark", 2))
		_block(image, Rect2i(x, 51, 8, 1), _color("bark", 2))
	# The roof, one row of shingles over the other, and a chimney.
	for y: int in range(8, 47):
		var t: float = (y - 8) / 38.0
		var half: float = lerpf(16.0, 38.0, t)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var row: int = (y - 8) / 5
			var step: int = 4 if x < 40 - half * 0.2 else 3
			if (y - 8) % 5 == 4:
				step -= 2
			elif posmod(x + row * 3, 6) == 0:
				step -= 1
			elif (y - 8) % 5 == 0:
				step += 1
			_dot(image, x, y, _color(roof, maxi(1, step)))
	_block(image, Rect2i(24, 7, 33, 2), _color(roof, 5))
	for y: int in range(3, 18):
		for x: int in range(54, 63):
			_dot(image, x, y, _color("marchrock", 5 if y < 5 else (4 if x < 58 else 2)))
	_outline(image, _color("bark", 0))
	return image


## It has been standing here so long that the crows bring it things.
func _scarecrow() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	_branch(image, Vector2(24, 78), Vector2(24, 20), 1.8, 1.4, "bark")
	_branch(image, Vector2(5, 35), Vector2(43, 33), 1.4, 1.4, "bark")
	for y: int in range(32, 62):
		var half: float = 7.0 + (y - 32) * 0.14
		if y > 55 and posmod(y * 3, 5) == 0:
			half -= 2.0
		for x: int in range(ceili(24 - half), floori(24 + half) + 1):
			if y > 56 and posmod(x * 5, 7) < y - 56:
				continue
			_dot(image, x, y, _color("banner", 4 if x < 21 else (3 if x < 28 else 2)))
	for side: int in [-1, 1]:
		for i: int in 14:
			for y: int in range(-3, 4 + posmod(i * 5, 4)):
				_dot(image, 24 + side * (6 + i), 35 + y, _color("banner", 3 if y < 1 else 2))
		_block(image, Rect2i(23 + side * 20, 32, 3, 6), _color("goldleaf", 4))
	_block(image, Rect2i(17, 44, 15, 2), _color("goldleaf", 3))
	_block(image, Rect2i(19, 50, 5, 5), _color("slate", 3))
	for y: int in range(-7, 8):
		for x: int in range(-7, 8):
			if Vector2(x, y).length() < 7.4:
				_dot(image, 24 + x, 22 + y, _color("thatch", 5 if x < -1 else 4))
	for x: int in [19, 26]:
		_block(image, Rect2i(x, 20, 3, 3), NIGHT)
	for i: int in 9:
		_dot(image, 20 + i, 26 + (1 if i in [2, 3, 4, 5, 6] else 0), NIGHT)
	_block(image, Rect2i(13, 15, 23, 3), _color("bark", 3))
	_block(image, Rect2i(18, 6, 13, 9), _color("bark", 3))
	_block(image, Rect2i(18, 6, 4, 9), _color("bark", 4))
	_block(image, Rect2i(18, 13, 13, 2), _color("banner", 3))
	_outline(image, _color("bark", 0))
	_crow(image, Vector2i(38, 31), -1)
	return image


## The standard of the Last Line: as tall as a house, and somebody still mends it.
func _war_banner() -> Image:
	var image: Image = _canvas(Vector2i(48, 80))
	_branch(image, Vector2(24, 78), Vector2(24, 6), 2.2, 1.6, "bark")
	_branch(image, Vector2(5, 13), Vector2(43, 13), 1.4, 1.4, "bark")
	for y: int in range(14, 62):
		for x: int in range(7, 42):
			var tail: int = 61 - absi(posmod(x - 7, 18) - 9) - (6 if y > 50 and x > 34 else 0)
			if y > tail:
				continue
			var fold: float = sin(x * 0.45 + y * 0.06)
			var step: int = 4 if fold > 0.4 else (3 if fold > -0.5 else 2)
			var key: Color = _color("banner", step)
			if x < 10 or x > 38 or y < 17:
				key = GOLD[2 if fold > 0.4 else 1]
			_dot(image, x, y, key)
	for y: int in range(25, 42):  # a crown, whole
		for x: int in range(14, 35):
			var tooth: int = 5 - absi(posmod(x - 14, 7) - 3) * 3 if x < 35 else 0
			if y >= 35 - maxi(0, tooth + 4):
				_dot(image, x, y, GOLD[2 if x < 21 or y == 36 else 1])
	for x: int in [17, 24, 31]:
		_block(image, Rect2i(x - 1, 38, 2, 2), APPLE[1])
	for patch: Array in [[29, 46, 6, 5], [12, 48, 5, 6]]:
		_block(image, Rect2i(patch[0], patch[1], patch[2], patch[3]), _color("slate", 3))
	_outline(image, _color("bark", 0))
	_block(image, Rect2i(22, 1, 5, 5), GOLD[1])
	_block(image, Rect2i(23, 0, 2, 5), GOLD[2])
	for stone: Array in [[17, 74, 7], [29, 75, 6]]:
		_block(image, Rect2i(stone[0] - 3, stone[1], stone[2], 5), _color("marchrock", 3))
		_block(image, Rect2i(stone[0] - 3, stone[1], stone[2], 1), _color("marchrock", 5))
	return image


## The Old Press: a windmill that turns apples into cider.
func _windmill() -> Image:
	var image: Image = _canvas(Vector2i(80, 112))
	for y: int in range(36, 110):
		var t: float = (y - 36) / 73.0
		var half: float = lerpf(15.0, 24.0, t)
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var u: float = (x - 40.0) / half
			var step: int = 5 if u < -0.35 else (4 if u < 0.3 else 3)
			if y > 92:
				_dot(
					image,
					x,
					y,
					_color("marchrock", 2 if posmod(x + (y / 4) * 5, 9) == 0 else step - 1)
				)
			else:
				_dot(image, x, y, _color("plaster", step - (1 if posmod(y, 12) == 0 else 0)))
	for y: int in range(18, 38):
		var half: float = 18.0 * sqrt(clampf((y - 17) / 20.0, 0.0, 1.0))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			_dot(image, x, y, _color("russetleaf", (4 if x < 36 else 3) - (1 if y % 5 == 0 else 0)))
	_block(image, Rect2i(33, 88, 15, 22), _color("bark", 1))
	_block(image, Rect2i(35, 90, 11, 20), Color("7c3f2c"))
	for y: int in [50, 70]:
		_block(image, Rect2i(35, y, 10, 10), _color("bark", 1))
		_block(image, Rect2i(36, y + 1, 8, 8), GLOW)
		_block(image, Rect2i(39, y + 1, 1, 8), _color("bark", 2))
	_outline(image, _color("bark", 0))
	var sails: Image = _canvas(Vector2i(80, 112))
	for i: int in 4:
		var way: Vector2 = Vector2.from_angle(PI * 0.5 * i + 0.62)
		var side: Vector2 = way.orthogonal()
		for step: int in 60 * 16:
			var d: float = 8.0 + (step / 16) * 0.5
			var w: float = 1.0 + (step % 16) * 0.5
			var at: Vector2 = Vector2(40, 34) + way * d + side * w
			var bar: bool = fmod(d, 7.0) < 1.0 or w > 7.5
			_dot(sails, int(at.x), int(at.y), _color("bark", 4) if bar else _color("plaster", 5))
		_branch(sails, Vector2(40, 34), Vector2(40, 34) + way * 38.0, 1.2, 0.8, "bark")
	_outline(sails, _color("bark", 0))
	_over(image, sails)
	_block(image, Rect2i(38, 32, 5, 5), GOLD[1])
	for i: int in 6:
		_apple(image, Vector2i(56 + i * 3, 106 - posmod(i, 2) * 2))
	return image


## Two towers and the arch between them. Every stone has a crow, every crow has a name.
func _crow_gate() -> Image:
	var image: Image = _canvas(BIG)
	for tower: Array in [[30, 14], [114, 26]]:
		for y: int in range(tower[1], 109):
			for x: int in range(tower[0] - 17, tower[0] + 18):
				if y < tower[1] + 7 and posmod(x - tower[0] + 17, 12) > 6:
					continue
				var row: int = (y - tower[1]) / 6
				var u: float = (x - tower[0]) / 17.0
				var step: int = 4 if u < -0.35 else (3 if u < 0.4 else 2)
				if (y - tower[1]) % 6 == 5 or posmod(x + row * 5, 11) == 0:
					step -= 1
				_dot(image, x, y, _color("marchrock", maxi(1, step)))
		for y: int in [tower[1] + 22, tower[1] + 48]:
			_block(image, Rect2i(tower[0] - 3, y, 6, 12), NIGHT)
			_block(image, Rect2i(tower[0] - 1, y + 4, 2, 4), Color("c8503c"))
	for y: int in range(34, 109):
		for x: int in range(47, 97):
			var d: Vector2 = Vector2((x - 72) / 19.0, (y - 74) / 30.0)
			if d.length() < 1.0 or (y > 74 and absi(x - 72) < 19):
				continue
			if y < 40 and posmod(x * 3, 13) < 40 - y:
				continue
			var ring: bool = d.length() < 1.24 and y < 80
			var step: int = 4 if ring else 3
			if posmod(x + (y / 6) * 5, 11) == 0 or y % 6 == 5:
				step -= 1
			_dot(image, x, y, _color("marchrock", step))
	_outline(image, _color("marchrock", 0))
	# The portcullis, half down for good.
	for x: int in range(55, 91, 6):
		var top: int = 74 - int(29.0 * sqrt(maxf(0.0, 1.0 - pow((x - 72) / 19.0, 2.0))))
		_block(image, Rect2i(x, top, 2, 72 - top + posmod(x * 5, 9)), STEEL[0])
	_block(image, Rect2i(56, 58, 33, 2), STEEL[0])
	for x: int in range(66, 79):  # a black banner over the arch
		for y: int in range(36, 52 - posmod(x, 4)):
			_dot(image, x, y, NIGHT if absi(x - 72) + absi(y - 43) > 4 else Color("c8503c"))
	for perch: Array in [
		[17, 14, 1],
		[36, 14, -1],
		[104, 26, 1],
		[122, 26, -1],
		[58, 34, 1],
		[88, 35, -1],
		[50, 108, 1]
	]:
		_crow(image, Vector2i(perch[0], perch[1]), perch[2])
	return image


## Five towers on a ring wall, all broken: from far off it looks like a crown.
func _broken_crown() -> Image:
	var image: Image = _canvas(BIG)
	for tower: Array in [[72, 4, 10, 76], [38, 20, 10, 84], [107, 14, 10, 84]]:
		_crown_tower(image, tower[0], tower[1], tower[2], tower[3])
	for y: int in range(66, 98):
		for x: int in range(16, 129):
			if y < 72 and posmod(x * 5, 17) < 72 - y:
				continue
			_dot(image, x, y, _brick(x, y, 4 if x < 50 else (3 if x < 100 else 2)))
	for tower: Array in [[16, 40, 11, 104], [128, 34, 11, 104]]:
		_crown_tower(image, tower[0], tower[1], tower[2], tower[3])
	_outline(image, _color("crownrock", 0))
	# The gate, and the stair that still expects a king.
	for y: int in range(70, 108):
		for x: int in range(58, 87):
			var arch: float = Vector2((x - 72) / 11.0, (y - 84) / 13.0).length()
			if y < 98 and absi(x - 72) < 11 and (y > 84 or arch < 1.0):
				_dot(image, x, y, NIGHT)
			elif y >= 98 and absi(x - 72) < 11 + (y - 98) / 2:
				_dot(image, x, y, _color("crownrock", 5 if (y - 98) % 3 == 0 else 3))
			elif y < 98 and arch < 1.3 and y > 68:
				_dot(image, x, y, GOLD[1 if posmod(x + y, 5) > 0 else 2])
	for x: int in range(62, 83, 5):
		_block(image, Rect2i(x, 60 - (4 if (x - 62) % 10 == 0 else 0), 2, 8), GOLD[2])
	_block(image, Rect2i(61, 66, 23, 3), GOLD[1])
	for at: Array in [[30, 98, 9], [116, 99, 8], [47, 103, 5]]:
		var pile: Image = _canvas(BIG)
		_lobe(pile, Vector2(at[0], at[1]), Vector2(at[2] + 4, at[2] * 0.7), "crimsonleaf", 3.0)
		_outline(pile, _color("crimsonleaf", 0))
		_over(image, pile)
	return image


func _crown_tower(image: Image, at: int, top: int, half: int, foot: int) -> void:
	for y: int in range(top, foot):
		for x: int in range(at - half, at + half + 1):
			# A slanting break instead of a roof.
			if y < top + 12 and (x - at + half) * 0.6 + posmod(x * 7, 5) > y - top + 4:
				continue
			var u: float = (x - at) / float(half)
			_dot(
				image,
				x,
				y,
				_brick(x, y, 5 if u < -0.5 else (4 if u < 0.0 else (3 if u < 0.6 else 2)))
			)
	for y: int in range(top + 18, foot - 8, 20):
		_block(image, Rect2i(at - 2, y, 4, 8), NIGHT)
	for x: int in range(at - half, at + half + 1):
		if posmod(x, 4) > 0:
			_dot(image, x, top + 14, GOLD[1])
			_dot(image, x, top + 15, GOLD[0])


func _brick(x: int, y: int, step: int) -> Color:
	if y % 6 == 5 or posmod(x + (y / 6) * 5, 12) == 0:
		step -= 1
	return _color("crownrock", maxi(1, step))
