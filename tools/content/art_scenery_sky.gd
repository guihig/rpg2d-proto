extends RefCounted
## The Skyfold's part of the scenery sheet (see art_scenery.gd for the style): islands held
## up in the sky by the wind. Wind-bent pines and blue birches on the Kite Isles; white
## orchard trees that grow on cloud in the Gardens; dark oaks on the Tempest Stair; gold
## trees at Zenith, where the sun never sets. Kites everywhere. Slots are in scenery_sheet.gd.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const TILE: int = 16
const TREE: Vector2i = Vector2i(48, 64)
const PROP: Vector2i = Vector2i(32, 32)
const HOUSE: Vector2i = Vector2i(80, 80)
const POLE: Vector2i = Vector2i(48, 80)
const TALL: Vector2i = Vector2i(80, 112)
const BIG: Vector2i = Vector2i(144, 112)
const GLOW: Color = Color("ffcf6a")
const SUN: Array[Color] = [Color("d9952b"), Color("ffcf6a"), Color("fff4c8")]
const SPARK: Array[Color] = [Color("4a7ad0"), Color("a8d0ff"), Color("f4fbff")]
const BLUE: Array[Color] = [Color("2a4a9a"), Color("6a9ae0"), Color("dceaff")]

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
		_put(sheet, "galepine_" + letter, _gale_pine(i))
		_put(sheet, "cloudtree_" + letter, _cloud_tree(i))
		_put(sheet, "stormoak_" + letter, _storm_oak(i))
		_put(sheet, "gilttree_" + letter, _gilt_tree(i))
		_put(sheet, "bluebirch_" + letter, _blue_birch(i))
		_put(sheet, "kitepost_" + letter, _kite_post(i))
		_put(sheet, "cloudtuft_" + letter, _cloud_tuft(i))
		_put(sheet, "sunspar_" + letter, _sun_spar(i))
	_put(sheet, "windstone_a", _boulders([[16, 22.5, 11, 7.5]], "cloudrock"))
	_put(sheet, "windstone_b", _boulders([[20, 23, 8, 6.5], [10, 25.5, 6, 4]], "cloudrock"))
	_put(sheet, "stormstone_a", _boulders([[15, 22, 10, 8.5]], "stormslate"))
	_put(sheet, "stormstone_b", _boulders([[11, 23, 8, 6.5], [22, 25.5, 6, 4]], "stormslate"))
	_plants(sheet)
	_put(sheet, "house_kite", _house_kite())
	_put(sheet, "house_mill", _house_mill())
	_put(sheet, "house_cloud", _house_cloud())
	_put(sheet, "stall_sky", _amber.call(&"_stall", Color("8ab8e8"), Color("3a5a9a")))
	_put(sheet, "skylamp", _sky_lamp())
	_put(sheet, "the_tether", _the_tether())
	_put(sheet, "storm_rod", _storm_rod())
	_put(sheet, "last_post", _last_post())
	_put(sheet, "ship_sky", _amber.call(&"ship", Color("e8f0fa"), Color("8aa8cc"), &"kite"))
	_put(sheet, "great_kite", _great_kite())
	_put(sheet, "zenith_gate", _zenith_gate())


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


## A kite of `ramp` in a diamond centred on `at`, with a tail of bows.
func _kite(image: Image, at: Vector2, size: float, ramp: String, tail: int) -> void:
	for y: int in range(floori(at.y - size), ceili(at.y + size * 1.4) + 1):
		for x: int in range(floori(at.x - size), ceili(at.x + size) + 1):
			var u: Vector2 = Vector2(x, y) - at
			var dy: float = u.y / size if u.y < 0.0 else u.y / (size * 1.4)
			if absf(u.x) / size + absf(dy) > 1.0:
				continue
			var step: int = 4 if u.x < 0.0 else 2
			if u.y > 0.0:
				step -= 1
			_dot(image, x, y, _color(ramp, step))
	_branch(image, at + Vector2(0, -size), at + Vector2(0, size * 1.4), 0.5, 0.5, "bark")
	for i: int in tail:
		var bow: Vector2 = at + Vector2(sin(i * 1.3) * 2.0, size * 1.4 + 3.0 + i * 3.0)
		_dot(image, int(bow.x), int(bow.y), _color(ramp, 4))
		_dot(image, int(bow.x) + 1, int(bow.y), _color(ramp, 2))


# --- Trees (48×64, the foot at y 61) -------------------------------------------------------


## A pine bent by a wind that never stops, all its branches on the lee side.
func _gale_pine(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.0, -1.0][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean * 7, 12), 3.0, 1.4, "bark")
	_outline(image, _color("bark", 0))
	var crown: Image = _canvas(TREE)
	for i: int in 5:
		var y: float = 16.0 + i * 8.0
		var reach: float = 6.0 + i * 2.6
		var x: float = 24.0 + lean * (7.0 - i * 1.4)
		_mound(crown, Vector2(x + lean * reach * 0.45, y), Vector2(reach, 4.2), "pine")
	_outline(crown, _color("pine", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "leaf")
	return image


## An orchard tree of the Gardens: white leaves, roots in a little cloud.
func _cloud_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.2, -1.2][variant]
	_branch(image, Vector2(24, 60), Vector2(24 + lean, 28), 3.2, 2.0, "birchbark")
	_branch(image, Vector2(24 + lean, 34), Vector2(13, 24), 1.4, 0.9, "birchbark")
	_branch(image, Vector2(24 + lean, 32), Vector2(35, 22), 1.4, 0.9, "birchbark")
	_outline(image, _color("birchbark", 0))
	var crown: Image = _canvas(TREE)
	_mound(crown, Vector2(24 + lean, 18), Vector2(16, 11), "cloudleaf")
	_mound(crown, Vector2(14 + lean, 24), Vector2(8, 6), "cloudleaf")
	_mound(crown, Vector2(34 + lean, 24), Vector2(8, 6), "cloudleaf")
	for spot: Vector2i in [Vector2i(16, 14), Vector2i(29, 18), Vector2i(23, 25), Vector2i(33, 10)]:
		_dot(crown, spot.x + variant * 2, spot.y, Color("f0c8d8"))
		_dot(crown, spot.x + variant * 2 + 1, spot.y, Color("d890a8"))
	_outline(crown, _color("cloudleaf", 0))
	_over(image, crown)
	for i: int in 3:
		_mound(image, Vector2(16 + i * 8, 60), Vector2(6, 3), "cloudleaf")
	return image


## A dark oak of the Stair, low and broad and gripping the rock.
func _storm_oak(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.0, -1.0][variant]
	_branch(image, Vector2(24, 61), Vector2(24 + lean * 2, 32), 4.2, 2.8, "bark")
	_branch(image, Vector2(24 + lean * 2, 38), Vector2(9, 30), 2.0, 1.0, "bark")
	_branch(image, Vector2(24 + lean * 2, 36), Vector2(39, 28), 2.0, 1.0, "bark")
	_outline(image, _color("bark", 0))
	var crown: Image = _canvas(TREE)
	_mound(crown, Vector2(24 + lean * 2, 24), Vector2(19, 11), "stormleaf")
	_mound(crown, Vector2(12, 30), Vector2(9, 6), "stormleaf")
	_mound(crown, Vector2(36, 29), Vector2(9, 6), "stormleaf")
	_outline(crown, _color("stormleaf", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(10, 2.4), "stormslate")
	return image


## A gilt tree of the heights: a forked trunk under flat, wide tiers of gold leaf, like a sunshade
## (one tier on the first, two on the second).
func _gilt_tree(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.0, -1.5][variant]
	var fork: Vector2 = Vector2(24 + lean, 40)
	_branch(image, Vector2(24, 61), fork, 3.0, 2.2, "birchbark")
	_branch(image, fork, Vector2(12 + lean, 22 - variant * 4), 1.8, 0.9, "birchbark")
	_branch(image, fork, Vector2(36 + lean, 20 - variant * 4), 1.8, 0.9, "birchbark")
	_branch(image, fork, Vector2(25 + lean, 16), 1.4, 0.8, "birchbark")
	_outline(image, _color("birchbark", 0))
	var crown: Image = _canvas(TREE)
	var tiers: Array = [[Vector2(24 + lean, 19), Vector2(21, 6)]]
	if variant == 1:
		tiers = [[Vector2(24 + lean, 23), Vector2(21, 5)], [Vector2(25 + lean, 12), Vector2(14, 5)]]
	for tier: Array in tiers:
		_mound(crown, tier[0], tier[1], "goldleaf")
	for tier: Array in tiers:
		var at: Vector2 = tier[0]
		var r: Vector2 = tier[1]
		for k: int in 5:
			_dot(crown, int(at.x - r.x * 0.7 + k * r.x * 0.35), int(at.y - r.y * 0.4), SUN[2])
	_outline(crown, _color("goldleaf", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(8, 2.4), "gildgrass")
	return image


## A blue birch, tall and slim, its leaves in small loose clusters up the trunk, the color of the
## sky it grows in.
func _blue_birch(variant: int) -> Image:
	var image: Image = _canvas(TREE)
	var lean: float = [1.4, -1.0][variant]
	var top: Vector2 = Vector2(24 + lean, 8)
	_branch(image, Vector2(24, 61), top, 2.4, 1.0, "birchbark")
	var clusters: Array = [
		[Vector2(-7, 32), Vector2(7, 33), Vector2(-6, 21), Vector2(6, 15), Vector2(0, 8)],
		[Vector2(7, 35), Vector2(-7, 27), Vector2(6, 20), Vector2(-5, 13), Vector2(1, 7)],
	][variant]
	for spot: Vector2 in clusters:
		var on: Vector2 = Vector2(24 + lean * (61 - spot.y) / 53.0, spot.y)
		_branch(image, on, on + Vector2(spot.x * 0.7, -2), 1.0, 0.6, "birchbark")
	for y: int in range(14, 60, 5):  # the dark rings of a birch
		_dot(image, 23 + int(lean * (61 - y) / 53.0), y, _color("birchbark", 1))
	_outline(image, _color("birchbark", 0))
	var crown: Image = _canvas(TREE)
	for spot: Vector2 in clusters:
		var on: Vector2 = Vector2(24 + lean * (61 - spot.y) / 53.0 + spot.x, spot.y - 2)
		_mound(crown, on, Vector2(6, 4.5), "skyleaf")
	_outline(crown, _color("skyleaf", 0))
	_over(image, crown)
	_mound(image, Vector2(24, 60.5), Vector2(7, 2.4), "leaf")
	return image


# --- Props (32×32) ------------------------------------------------------------------------


## A post with a kite tied to it, flying.
func _kite_post(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(10, 30), Vector2(10, 14), 1.4, 1.2, "bark")
	_outline(image, _color("bark", 0))
	var kite: Image = _canvas(PROP)
	_kite(kite, Vector2(22, 7), 5.0, ["kitecloth", "skyleaf"][variant], 2)
	_outline(kite, _color("kitecloth", 0))
	_over(image, kite)
	for i: int in 9:  # the line
		_dot(image, 10 + i, 14 - int(i * 0.7), Color("e8e0d0"))
	return image


## A bit of cloud that came down to rest and stayed.
func _cloud_tuft(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var rocks: Array = [
		[[16, 20, 10, 6], [9, 23, 6, 4], [23, 23, 6, 4]], [[14, 22, 9, 6], [22, 24, 6, 4]]
	]
	for r: Array in rocks[variant]:
		_mound(image, Vector2(r[0], r[1]), Vector2(r[2], r[3]), "cloudleaf")
	_outline(image, _color("cloudrock", 1))
	return image


## A shard of something gold that fell out of the sun, they say, still warm.
func _sun_spar(variant: int) -> Image:
	var image: Image = _canvas(PROP)
	var side: float = [1.0, -1.0][variant]
	for y: int in range(4, 28):
		var half: float = 4.0 * (y - 4) / 24.0 + 1.0
		var x0: float = 16.0 + side * (28 - y) * 0.15
		for x: int in range(ceili(x0 - half), floori(x0 + half) + 1):
			_dot(
				image,
				x,
				y,
				SUN[2] if x < x0 - half * 0.3 else (SUN[1] if x < x0 + half * 0.3 else SUN[0])
			)
	_outline(image, _color("goldleaf", 0))
	_mound(image, Vector2(16, 28), Vector2(8, 2), "gildgrass")
	return image


func _plants(sheet: Image) -> void:
	_put(sheet, "kitegrass_a", _blades([[3, 6, 1], [6, 8, 1], [9, 5, 2], [12, 7, 2]], "leaf"))
	_put(sheet, "kitegrass_b", _blades([[5, 7, 1], [8, 8, 2], [11, 6, 2]], "leaf"))
	_put(sheet, "windflower_a", _flowers([[4, 9], [10, 6], [8, 12]], BLUE))
	_put(sheet, "windflower_b", _flowers([[7, 8], [12, 11]], BLUE))
	_put(sheet, "cloudclover_a", _bits([[3, 8], [6, 9], [9, 7], [12, 10]], "cloudleaf"))
	_put(sheet, "cloudclover_b", _bits([[5, 6], [10, 11]], "cloudleaf"))
	_put(sheet, "skylily_a", _lily(Vector2(8, 8)))
	_put(sheet, "skylily_b", _lily(Vector2(6, 9)))
	_put(sheet, "stormgrass_a", _blades([[4, 5, -1], [7, 6, 0], [10, 5, 1]], "stormleaf"))
	_put(sheet, "stormgrass_b", _blades([[6, 6, -1], [9, 5, 1]], "stormleaf"))
	_put(sheet, "rainpebbles_a", _bits([[4, 5], [10, 9], [6, 12], [13, 4]], "stormslate"))
	_put(sheet, "rainpebbles_b", _bits([[7, 7], [11, 11]], "stormslate"))
	_put(sheet, "gildbloom_a", _flowers([[5, 8], [11, 10], [8, 5]], SUN))
	_put(sheet, "gildbloom_b", _flowers([[8, 9]], SUN))
	_put(sheet, "sunmotes_a", _motes([Vector2i(4, 5), Vector2i(10, 9), Vector2i(7, 12)]))
	_put(sheet, "sunmotes_b", _motes([Vector2i(8, 7), Vector2i(12, 11)]))
	_put(sheet, "bluetuft_a", _blades([[4, 5, -1], [7, 6, 0], [10, 5, 1]], "skyleaf"))
	_put(sheet, "bluetuft_b", _blades([[6, 6, -1], [9, 5, 1]], "skyleaf"))
	# Ground details for the open fields (plan item 2): pale stones, fallen
	# feathers, gold blades.
	_put(sheet, "skystones_a", _stones([Vector2i(4, 9), Vector2i(10, 6), Vector2i(12, 12)]))
	_put(sheet, "skystones_b", _stones([Vector2i(7, 10)]))
	_put(sheet, "featherfall_a", _feathers([Vector2i(4, 6), Vector2i(10, 11)]))
	_put(sheet, "featherfall_b", _feathers([Vector2i(8, 8)]))
	_put(sheet, "giltblades_a", _blades([[4, 6, -1], [7, 8, 0], [11, 6, 1]], "gildgrass"))
	_put(sheet, "giltblades_b", _blades([[6, 7, 0], [10, 5, 1]], "gildgrass"))


func _blades(blades: Array, ramp: String) -> Image:
	return _props.call(&"_blades", blades, ramp, 13)


## Pebbles and clover leaves.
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
			_dot(image, at.x, y, _color("leaf", 2))
		_dot(image, at.x, at.y, tones[2])
		_dot(image, at.x - 1, at.y, tones[1])
		_dot(image, at.x + 1, at.y, tones[1])
		_dot(image, at.x, at.y - 1, tones[1])
		_dot(image, at.x, at.y + 1, tones[0])
	return image


## Specks of sunlight that hang in the air at Zenith.
func _motes(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		_dot(image, at.x, at.y, SUN[2])
		_dot(image, at.x + 1, at.y, SUN[1])
		_dot(image, at.x, at.y + 1, SUN[0])
	return image


## Small pale stones, each with a lit top and a shadow under it.
func _stones(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for x: int in range(at.x - 1, at.x + 2):
			_dot(image, x, at.y + 1, _color("rock", 1))
			_dot(image, x, at.y, _color("chalk", 3))
		_dot(image, at.x, at.y - 1, _color("chalk", 5))
		_dot(image, at.x - 1, at.y - 1, _color("chalk", 4))
	return image


## White feathers lying on the grass: a quill and a few barbs leaning off it.
func _feathers(spots: Array[Vector2i]) -> Image:
	var image: Image = _tile()
	for at: Vector2i in spots:
		for i: int in 4:
			_dot(image, at.x + i, at.y - i / 2, Color("e8eef4"))
			_dot(image, at.x + i, at.y - i / 2 + 1, Color("b8c4d0"))
		_dot(image, at.x - 1, at.y + 1, Color("8a96a4"))
	return image


## A white lily on the water, open to the sky.
func _lily(at: Vector2) -> Image:
	var image: Image = _tile()
	_mound(image, at + Vector2(0, 1), Vector2(4, 2), "leaf")
	_lamp(image, at, 2.0, [Color("c8d8e8"), Color("eef4fa"), Color("ffffff")])
	return image


# --- Houses ------------------------------------------------------------------------------


## A small square window with a warm light.
func _window(image: Image, at: Rect2i) -> void:
	_block(image, at.grow(1), _color("bark", 1))
	_block(image, at, GLOW)
	_block(
		image, Rect2i(at.position.x, at.position.y + at.size.y / 2, at.size.x, 1), Color("d9952b")
	)


func _door(image: Image, at: Rect2i, ramp: String) -> void:
	_block(image, at.grow(2), _color("bark", 1))
	for y: int in range(at.position.y, at.end.y):
		for x: int in range(at.position.x, at.end.x):
			_dot(image, x, y, _color(ramp, 2 if posmod(x - at.position.x, 4) > 0 else 1))
	_block(image, Rect2i(at.end.x - 4, at.position.y + at.size.y / 2, 2, 2), GLOW)


## Boards of pale wood between `rect`'s edges, bound with rope.
func _boards(image: Image, rect: Rect2i, ramp: String) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var seam: bool = posmod(x - rect.position.x, 7) == 0
			var step: int = 1 if seam else (3 if x < rect.position.x + rect.size.x / 2 else 2)
			_dot(image, x, y, _color(ramp, step))


## A pitched roof from `top` (y) down to `eave`, `half` wide at the eave.
func _roof(image: Image, top: int, eave: int, half: float, ramp: String) -> void:
	for y: int in range(top, eave):
		var t: float = float(y - top) / (eave - top)
		var w: float = lerpf(3.0, half, t)
		for x: int in range(ceili(40 - w), floori(40 + w) + 1):
			_dot(image, x, y, _color(ramp, 4 if x < 40 else 2))
		_dot(image, ceili(40 - w), y, _color(ramp, 1))


## A house of pale boards roped down at the corners, a kite flying from the gable.
func _house_kite() -> Image:
	var image: Image = _canvas(HOUSE)
	_boards(image, Rect2i(14, 42, 52, 36), "birchbark")
	_roof(image, 16, 44, 32.0, "skyleaf")
	for x: int in [12, 67]:  # the ropes that hold it down
		_branch(image, Vector2(x, 44), Vector2(x + (x - 40) * 0.1, 78), 0.6, 0.6, "bark")
	_door(image, Rect2i(34, 58, 12, 20), "bark")
	_window(image, Rect2i(19, 52, 7, 6))
	_window(image, Rect2i(54, 52, 7, 6))
	_outline(image, _color("bark", 0))
	var kite: Image = _canvas(HOUSE)
	_kite(kite, Vector2(62, 8), 5.0, "kitecloth", 2)
	_outline(kite, _color("kitecloth", 0))
	_over(image, kite)
	for i: int in 14:
		_dot(image, 40 + int(i * 1.6), 16 - int(i * 0.5), Color("e8e0d0"))
	return image


## A windmill house: the sails turn all day, and grind, and pump.
func _house_mill() -> Image:
	var image: Image = _canvas(HOUSE)
	_boards(image, Rect2i(18, 38, 44, 40), "birchbark")
	_roof(image, 22, 40, 26.0, "cloudrock")
	_door(image, Rect2i(34, 58, 12, 20), "bark")
	_window(image, Rect2i(22, 48, 6, 6))
	_outline(image, _color("bark", 0))
	var sails: Image = _canvas(HOUSE)
	var hub: Vector2 = Vector2(40, 24)
	for i: int in 4:
		var tip: Vector2 = hub + Vector2.from_angle(i * PI / 2.0 + 0.4) * 20.0
		_branch(sails, hub, tip, 0.8, 0.8, "bark")
		var side: Vector2 = Vector2.from_angle(i * PI / 2.0 + 0.4 + PI / 2.0) * 4.0
		_branch(sails, hub.lerp(tip, 0.35) + side, tip + side, 2.2, 2.2, "kitecloth")
	_mound(sails, hub, Vector2(2.4, 2.4), "bark")
	_outline(sails, _color("bark", 0))
	_over(image, sails)
	return image


## A round house that sits on a little cloud of its own.
func _house_cloud() -> Image:
	var image: Image = _canvas(HOUSE)
	for y: int in range(24, 74):
		var v: float = (y - 74) / 50.0
		var half: float = 28.0 * sqrt(maxf(0.0, 1.0 - v * v))
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var roof: bool = y < 42 + absf(x - 40) * 0.2
			var ramp: String = "skyleaf" if roof else "birchbark"
			_dot(image, x, y, _color(ramp, 3 if x < 36 else 2))
	_door(image, Rect2i(34, 58, 12, 18), "bark")
	_window(image, Rect2i(20, 52, 6, 6))
	_window(image, Rect2i(54, 52, 6, 6))
	_outline(image, _color("bark", 0))
	for i: int in 5:
		_mound(image, Vector2(16 + i * 12, 76), Vector2(9, 4), "cloudleaf")
	return image


## A lamp in a glass globe on a pole, roped to the ground in three places.
func _sky_lamp() -> Image:
	var image: Image = _canvas(POLE)
	_branch(image, Vector2(24, 77), Vector2(24, 24), 1.6, 1.2, "bark")
	_mound(image, Vector2(24, 18), Vector2(7, 7), "cloudrock")
	_lamp(image, Vector2(24, 18), 4.6, SUN)
	_outline(image, _color("bark", 0))
	return image


## The Tether: the great rope that moors Kitewharf to the sea far below, round a capstan.
func _the_tether() -> Image:
	var image: Image = _canvas(TALL)
	_mound(image, Vector2(40, 96), Vector2(26, 12), "cloudrock")
	_boards(image, Rect2i(24, 64, 32, 30), "bark")
	_mound(image, Vector2(40, 64), Vector2(18, 6), "bark")
	for i: int in 9:  # the rope, going up and up
		var y: float = 60.0 - i * 7.0
		_mound(image, Vector2(40 + sin(i * 0.9) * 1.5, y), Vector2(4.4, 4.0), "gold")
	_outline(image, _color("bark", 0))
	return image


## The Rod: a spire of copper and glass on the top step, where the lightning comes down.
func _storm_rod() -> Image:
	var image: Image = _canvas(TALL)
	_mound(image, Vector2(40, 98), Vector2(24, 10), "stormslate")
	for y: int in range(10, 96):
		var half: float = 1.0 + (y - 10) * 0.09
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			_dot(image, x, y, Color("c87a3a") if x < 40 else Color("8a4a24"))
	for y: int in [30, 52]:
		_lamp(image, Vector2(40, y), 3.6, SPARK)
	_lamp(image, Vector2(40, 8), 4.0, SPARK)
	# The housing at its foot, where the rodkeepers go in (the Stormloft's door).
	for y: int in range(64, 96):
		var half: float = 15.0 if y > 70 else 15.0 - (70 - y) * 1.4
		for x: int in range(ceili(40 - half), floori(40 + half) + 1):
			var lit: bool = x < 40 - half * 0.3
			_dot(image, x, y, Color("c87a3a") if lit else Color("9a5a2c"))
	for x: int in range(25, 56):
		_dot(image, x, 74, Color("6a3a1c"))
		_dot(image, x, 86, Color("6a3a1c"))
	_door(image, Rect2i(34, 76, 12, 20), "bark")
	_lamp(image, Vector2(40, 68), 2.6, SPARK)
	_outline(image, _color("stormslate", 0))
	return image


## The Last Post: a post at the very edge with a lamp on it and nothing past it, until the day
## the storm came right up to it: a great slow wheel of cloud with a calm bright hole in the
## bottom, which is the door of the Eye of the Storm.
func _last_post() -> Image:
	var image: Image = _canvas(TALL)
	var tones: Array[Color] = [
		Color("4c5670"), Color("6c7894"), Color("96a2bc"), Color("c2cce0"), Color("f0f4fc")
	]
	for y: int in range(14, 108):
		for x: int in range(4, 80):
			var d: Vector2 = Vector2((x - 44.0) / 34.0, (y - 62.0) / 44.0)
			var ragged: float = d.length() + 0.04 * sin(d.angle() * 9.0)
			if ragged > 1.0:
				continue
			# Arms that wind in, lit from above and to the left.
			var arm: float = fposmod(d.angle() / TAU * 3.0 + d.length() * 2.6, 1.0)
			var light: float = arm * 3.2 - (d.x + d.y) * 0.9 + 0.8
			_dot(image, x, y, tones[clampi(roundi(light), 0, 4)])
			var hole: float = Vector2((x - 44.0) / 14.0, (y - 84.0) / 23.0).length()
			if hole < 1.0:
				var glow: Color = Color("fff6d8") if hole < 0.55 else Color("cfe6f4")
				_dot(image, x, y, glow if hole < 0.84 else Color("8fa6c4"))
	_mound(image, Vector2(44, 107), Vector2(20, 4), "cloudrock")
	_branch(image, Vector2(13, 108), Vector2(13, 40), 2.6, 2.0, "bark")
	_branch(image, Vector2(13, 48), Vector2(23, 43), 1.4, 1.2, "bark")
	_lamp(image, Vector2(24, 49), 3.4, SUN)
	_outline(image, _color("bark", 0))
	return image


# --- Big landmarks (144×112) --------------------------------------------------------------


## The Great Kite: the one that carried the first people up. It is tied down now, and still
## pulls at its ropes when the wind changes.
func _great_kite() -> Image:
	var image: Image = _canvas(BIG)
	_kite(image, Vector2(72, 38), 30.0, "kitecloth", 6)
	for x: int in [40, 104]:  # the ropes to the stakes
		_branch(image, Vector2(72, 38), Vector2(x, 108), 0.8, 0.8, "bark")
		_mound(image, Vector2(x, 108), Vector2(4, 2), "bark")
	_outline(image, _color("kitecloth", 0))
	return image


## The Zenith Gate: two gold pillars and a lintel, and through them more sky; low down, where
## you would walk in, it is night (the door of the Hundred Nights).
func _zenith_gate() -> Image:
	var image: Image = _canvas(BIG)
	for x: int in [36, 108]:
		_block(image, Rect2i(x - 8, 24, 16, 84), _color("goldleaf", 3))
		_block(image, Rect2i(x - 8, 24, 5, 84), _color("goldleaf", 4))
		_block(image, Rect2i(x + 5, 24, 3, 84), _color("goldleaf", 2))
	_block(image, Rect2i(18, 14, 108, 12), _color("goldleaf", 3))
	_block(image, Rect2i(18, 14, 108, 3), _color("goldleaf", 5))
	for y: int in range(28, 108):
		for x: int in range(46, 98):
			_dot(image, x, y, Color("a8d4f8") if posmod(y + x / 9, 13) > 1 else Color("e8f4ff"))
	for y: int in range(58, 108):
		for x: int in range(46, 98):
			var d: Vector2 = Vector2((x - 71.5) / 24.0, (108 - y) / 46.0)
			var edge: float = d.length() + 0.05 * sin(x * 0.9) + 0.04 * sin(y * 1.3)
			if edge < 1.0:
				_dot(image, x, y, Color("0e1030") if edge < 0.86 else Color("2c3a78"))
			if edge < 0.84 and posmod(x * 37 + y * 61, 101) < 3:
				_dot(image, x, y, Color("fff0b0"))
	_lamp(image, Vector2(72, 12), 6.0, SUN)
	_outline(image, _color("goldleaf", 0))
	return image
