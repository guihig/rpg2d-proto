extends RefCounted
## The low half of the scenery sheet (see art_scenery.gd): bushes, rocks,
## stumps, ground plants, shadows, cave mouths and cliff faces. Props are 32×32
## with their foot at y 29; ground plants are 16×16.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const Amber = preload("res://tools/content/art_scenery_amber.gd")
const Harbor = preload("res://tools/content/art_scenery_harbor.gd")
const Maw = preload("res://tools/content/art_scenery_maw.gd")
const Marches = preload("res://tools/content/art_scenery_marches.gd")
const Rime = preload("res://tools/content/art_scenery_rime.gd")
const Tide = preload("res://tools/content/art_scenery_tide.gd")
const Dusk = preload("res://tools/content/art_scenery_dusk.gd")
const Brass = preload("res://tools/content/art_scenery_brass.gd")
const Giant = preload("res://tools/content/art_scenery_giant.gd")
const SkyArt = preload("res://tools/content/art_scenery_sky.gd")
const Skerry = preload("res://tools/content/art_scenery_skerry.gd")
const HavenArt = preload("res://tools/content/art_scenery_haven.gd")
const TILE: int = 16
const PROP: Vector2i = Vector2i(32, 32)
const CAVE: Vector2i = Vector2i(48, 48)
## Where the cliff face starts and ends in a cave picture.
const FACE_TOP: int = 8
const FACE_FOOT: int = 40
const SHADE: Color = Color(0.07, 0.06, 0.14)
const VOID: Color = Color("120d1c")

var _art: Object
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(art: Object) -> void:
	_art = art


func paint(sheet: Image) -> void:
	_rng.seed = 7000
	_put(sheet, &"bush_a", _bush([[Vector2(16, 23), Vector2(11, 7)]], false))
	_put(
		sheet,
		&"bush_b",
		_bush([[Vector2(11, 24), Vector2(7, 5.5)], [Vector2(20, 22.5), Vector2(8.5, 7)]], false)
	)
	_put(sheet, &"bush_c", _bush([[Vector2(16, 22.5), Vector2(10, 7.5)]], true))
	_put(sheet, &"stone_a", _boulders([[16, 23, 10, 7]], "rock", true))
	_put(sheet, &"stone_b", _boulders([[20, 23, 7.5, 6.5], [11, 25.5, 5.5, 4]], "rock", false))
	_put(sheet, &"slag_a", _boulders([[17, 23, 9, 7], [8, 26.5, 4, 3]], "slag", false))
	_put(sheet, &"obsidian_a", _obsidian())
	_put(sheet, &"stump_a", _stump("bark", false))
	_put(sheet, &"charred_stump_a", _stump("char", true))
	_put(sheet, &"log_a", _log())
	_put(sheet, &"tree_shadow", _shadow(Vector2i(48, 16), Vector2(17, 5.5)))
	_put(sheet, &"prop_shadow", _shadow(Vector2i(32, 16), Vector2(12, 4)))
	_plants(sheet)
	_cave(sheet, &"cave_timber")
	_cave(sheet, &"cave_roots")
	_cave(sheet, &"cave_obsidian")
	_cave(sheet, &"cave_cistern")
	_cave(sheet, &"cave_tombs")
	_cave(sheet, &"cave_belfry")
	_cave(sheet, &"cave_gullet")
	_cave(sheet, &"cave_hive")
	_cave(sheet, &"cave_vault")
	_cave(sheet, &"cave_barrow")
	_cave(sheet, &"cave_kiln")
	var amber: Amber = Amber.new(_art, self)
	amber.paint(sheet)
	var harbor: Harbor = Harbor.new(_art, self, amber)
	harbor.paint(sheet)
	Skerry.new(_art, self, amber, harbor).paint(sheet)
	var maw: Maw = Maw.new(_art, self, amber)
	maw.paint(sheet)
	HavenArt.new(_art, self, amber, harbor, maw).paint(sheet)
	Marches.new(_art, self, amber).paint(sheet)
	Rime.new(_art, self, amber).paint(sheet)
	Tide.new(_art, self, amber).paint(sheet)
	Dusk.new(_art, self, amber).paint(sheet)
	Brass.new(_art, self, amber).paint(sheet)
	Giant.new(_art, self, amber).paint(sheet)
	SkyArt.new(_art, self, amber).paint(sheet)
	for ramp: StringName in Sheet.CLIFFS:
		_cliffs(sheet, ramp)


func _put(sheet: Image, name: StringName, image: Image) -> void:
	sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Sheet.slot(name) * TILE)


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
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			_dot(image, x, y, value)


# --- Low props --------------------------------------------------------------------------


func _shadow(size: Vector2i, radii: Vector2) -> Image:
	var image: Image = _canvas(size)
	var center: Vector2 = Vector2(size) / 2.0
	for y: int in size.y:
		for x: int in size.x:
			var d: float = ((Vector2(x + 0.5, y + 0.5) - center) / radii).length()
			if d <= 1.0:
				image.set_pixel(x, y, Color(SHADE, 0.34 if d < 0.78 else 0.2))
	return image


func _bush(lobes: Array, berries: bool) -> Image:
	var image: Image = _canvas(PROP)
	for entry: Array in lobes:
		_art.call(&"lobe", image, entry[0], entry[1], "leaf", 3.4)
	if berries:
		for at: Vector2i in [
			Vector2i(10, 21), Vector2i(17, 18), Vector2i(20, 24), Vector2i(14, 26)
		]:
			_block(image, Rect2i(at, Vector2i(2, 2)), Color("a83a6a"))
			_dot(image, at.x, at.y, Color("f08ab0"))
	_outline(image, _color("leaf", 0))
	return image


## Faceted boulders [x, y, rx, ry]: a lit top plane, a mid side, a dark foot.
func _boulders(rocks: Array, ramp: String, moss: bool) -> Image:
	var image: Image = _canvas(PROP)
	for rock: Array in rocks:
		var at: Vector2 = Vector2(rock[0], rock[1])
		var r: Vector2 = Vector2(rock[2], rock[3])
		var stone: Image = _canvas(PROP)
		for y: int in PROP.y:
			for x: int in PROP.x:
				var d: Vector2 = (Vector2(x + 0.5, y + 0.5) - at) / r
				# Between an ellipse and a box: chunky, with a flat foot.
				var far: float = pow(pow(absf(d.x), 2.6) + pow(absf(d.y), 2.6), 1.0 / 2.6)
				if far > 1.0:
					continue
				var step: int = 3
				if d.y + 0.35 * d.x < -0.32:
					step = 4
					if d.y + 0.2 * d.x < -0.62 and d.x < 0.35:
						step = 5
				elif d.x - 0.5 * d.y > 0.42:
					step = 2
				if d.y > 0.62:
					step = mini(step, 2) if d.x < 0.2 else 1
				_dot(stone, x, y, _color(ramp, step))
		# A crack from the lit plane down.
		var crack: Vector2i = Vector2i(at + Vector2(r.x * 0.15, -r.y * 0.2))
		for i: int in int(r.y * 0.7):
			crack += Vector2i(1 if i % 2 == 0 else 0, 1)
			_dot(stone, crack.x, crack.y, _color(ramp, 1))
		if moss:
			for x: int in range(int(at.x - r.x), int(at.x + r.x * 0.4)):
				var drop: int = 2 + int(2.0 * absf(sin(x * 1.1)))
				var from: int = 0
				while from < PROP.y and not _filled(stone, x, from):
					from += 1
				for i: int in drop:
					if _filled(stone, x, from + i):
						_dot(stone, x, from + i, _color("leaf", 4 if i == 0 else 3 - i / 2))
		_outline(stone, _color(ramp, 0))
		image.blend_rect(stone, Rect2i(Vector2i.ZERO, PROP), Vector2i.ZERO)
	return image


func _obsidian() -> Image:
	var image: Image = _canvas(PROP)
	# Shards [base x, half width, top y, lean].
	for shard: Array in [[10, 3.5, 17, -3.0], [22, 3.5, 15, 3.0], [16, 4.5, 8, 0.5]]:
		for y: int in range(int(shard[2]), 30):
			var t: float = (y - shard[2]) / (29.0 - shard[2])
			var half: float = lerpf(0.4, shard[1], minf(1.0, t * 1.6))
			var center: float = shard[0] + shard[3] * (1.0 - t)
			for x: int in range(ceili(center - half), floori(center + half) + 1):
				var u: float = (x - center) / maxf(half, 0.5)
				var key: Color = Color("5b4a86") if u < -0.3 else Color("2f2450")
				if u < -0.3 and t < 0.45:
					key = Color("a58fd6")
				elif u > 0.45:
					key = Color("1d1534")
				_dot(image, x, y, key)
	_outline(image, Color("0e0a1c"))
	return image


func _stump(ramp: String, embers: bool) -> Image:
	var image: Image = _canvas(PROP)
	_branch(image, Vector2(16, 27), Vector2(16, 20), 6.5, 5.6, ramp)
	for root: Array in [
		[Vector2(7, 28.5), Vector2(12, 24)],
		[Vector2(25, 28.5), Vector2(20, 24)],
		[Vector2(15, 29), Vector2(16, 25)],
	]:
		_branch(image, root[0], root[1], 1.0, 2.2, ramp)
	for y: int in range(15, 23):
		for x: int in range(9, 24):
			var d: float = (Vector2(x + 0.5 - 16.5, (y + 0.5 - 19.0) * 1.9)).length()
			if d > 6.8:
				continue
			var ring: bool = d > 5.6 or (d > 2.4 and d < 3.5)
			var key: Color = _color(ramp, 3 if ring else 5)
			if embers:
				key = Color("e0522f") if d < 2.4 else _color(ramp, 2 if ring else 3)
			_dot(image, x, y, key)
	if not embers:
		for at: Vector2i in [Vector2i(9, 25), Vector2i(10, 24), Vector2i(10, 25), Vector2i(11, 26)]:
			_dot(image, at.x, at.y, _color("leaf", 4 if at.y == 24 else 3))
	_outline(image, _color(ramp, 0))
	return image


func _log() -> Image:
	var image: Image = _canvas(PROP)
	for y: int in range(18, 29):
		for x: int in range(3, 26):
			var v: float = (y + 0.5 - 23.5) / 5.2
			if absf(v) > 1.0:
				continue
			var step: int = 4 if v < -0.5 else (3 if v < 0.15 else (2 if v < 0.65 else 1))
			if (x * 7 + y * 13) % 17 == 0 and step > 1:
				step -= 1
			_dot(image, x, y, _color("bark", step))
	for y: int in range(17, 30):
		for x: int in range(21, 31):
			var d: float = Vector2((x + 0.5 - 25.5) * 1.35, y + 0.5 - 23.5).length()
			if d <= 5.4:
				_dot(image, x, y, _color("bark", 3 if d > 4.3 or (d > 1.8 and d < 2.7) else 5))
	# Moss on its back.
	for x: int in range(6, 17):
		for i: int in 1 + int(2.4 * absf(sin(x * 0.9))):
			_dot(image, x, 18 + i, _color("leaf", 4 if i == 0 else 3))
	_outline(image, _color("bark", 0))
	return image


# --- Ground plants ------------------------------------------------------------------------


func _plants(sheet: Image) -> void:
	var red: Array[Color] = [Color("e8604c"), Color("a8324a"), Color("ffe08a")]
	var white: Array[Color] = [Color("f6f2e8"), Color("b9b4d0"), Color("ffc94a")]
	var blue: Array[Color] = [Color("9a8cf0"), Color("5a4bb0"), Color("ffe9a0")]
	_put(sheet, &"flowers_a", _flowers([Vector2i(4, 5), Vector2i(10, 9)], red))
	_put(sheet, &"flowers_b", _flowers([Vector2i(3, 8), Vector2i(8, 4), Vector2i(12, 9)], white))
	_put(sheet, &"flowers_c", _flowers([Vector2i(5, 9), Vector2i(10, 5)], blue))
	# Blades: [foot x, height, lean].
	_put(sheet, &"tall_grass_a", _blades([[5, 5, -2], [7, 7, 0], [9, 5, 2]], "grass", 13))
	_put(sheet, &"tall_grass_b", _blades([[6, 4, -2], [8, 5, 1]], "grass", 11))
	_put(
		sheet, &"tall_grass_c", _blades([[3, 4, -2], [5, 6, 0], [9, 6, 1], [11, 4, 2]], "grass", 13)
	)
	_put(sheet, &"ferns_a", _fern(Vector2i(8, 13), 6))
	_put(sheet, &"ferns_b", _fern(Vector2i(7, 12), 5))
	_put(sheet, &"mushrooms_a", _mushrooms([Vector3i(5, 6, 3), Vector3i(11, 10, 2)]))
	_put(sheet, &"mushrooms_b", _mushrooms([Vector3i(9, 8, 2), Vector3i(5, 11, 2)]))
	_put(sheet, &"reeds_a", _blades([[4, 8, -2], [6, 11, -1], [8, 12, 0], [10, 9, 2]], "bog", 14))
	_put(sheet, &"reeds_b", _blades([[5, 7, -2], [8, 10, 1], [10, 7, 2]], "bog", 14))
	_put(sheet, &"cattails_a", _cattails([[5, 10], [10, 12]]))
	_put(sheet, &"cattails_b", _cattails([[4, 8], [8, 12], [12, 9]]))
	_put(sheet, &"lilies_a", _lilies([Vector3i(6, 8, 4), Vector3i(12, 12, 2)], true))
	_put(sheet, &"lilies_b", _lilies([Vector3i(9, 7, 3), Vector3i(4, 12, 2)], false))
	_put(sheet, &"embers_a", _embers([Vector2i(4, 6), Vector2i(10, 10)]))
	_put(sheet, &"embers_b", _embers([Vector2i(8, 8)]))
	_put(sheet, &"ash_tuft_a", _blades([[5, 5, -2], [7, 6, 0], [9, 4, 2]], "slag", 12))
	_put(sheet, &"ash_tuft_b", _blades([[6, 4, -1], [8, 5, 1]], "slag", 11))


func _flowers(spots: Array, tones: Array[Color]) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		for i: int in 4:
			_dot(image, at.x, at.y + 2 + i, _color("leaf", 1))
		_dot(image, at.x - 1, at.y + 4, _color("leaf", 3))
		_dot(image, at.x + 1, at.y + 3, _color("leaf", 3))
		for d: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			_dot(image, at.x + d.x, at.y + d.y, tones[1] if d == Vector2i.DOWN else tones[0])
		_dot(image, at.x, at.y, tones[2])
	return image


func _blades(blades: Array, ramp: String, foot: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for blade: Array in blades:
		for i: int in blade[1]:
			var t: float = i / float(blade[1])
			var x: int = roundi(blade[0] + blade[2] * t * t)
			var step: int = 1 if t < 0.4 else (2 if t < 0.65 else 4)
			_dot(image, x, foot - i, _color(ramp, step))
			if t < 0.4:
				_dot(image, x + 1, foot - i, _color(ramp, 1))
	return image


func _fern(foot: Vector2i, reach: int) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for frond: Vector2 in [
		Vector2(-1.0, -0.35),
		Vector2(1.0, -0.35),
		Vector2(-0.6, -0.95),
		Vector2(0.6, -0.95),
		Vector2(0, -1.15)
	]:
		for i: int in reach:
			var droop: float = 0.09 * i * i * absf(frond.x)
			var at: Vector2i = Vector2i(Vector2(foot) + frond * i + Vector2(0, droop))
			_dot(image, at.x, at.y + 1, _color("dusk", 1))
			_dot(image, at.x, at.y, _color("dusk", 4 if i > reach / 2 else 3))
	return image


## Mushrooms: Vector3i(cap center x, cap y, cap radius).
func _mushrooms(caps: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for cap: Vector3i in caps:
		_block(image, Rect2i(cap.x - 1, cap.y + 1, 2, 3), Color("e8dcc8"))
		_dot(image, cap.x, cap.y + 2, Color("b39c94"))
		for y: int in range(-cap.z, 1):
			var half: int = roundi(sqrt(maxf(0.0, (cap.z + 0.5) ** 2 - y * y)))
			for x: int in range(-half, half):
				_dot(
					image,
					cap.x + x,
					cap.y + y,
					Color("8f2c46") if x > half / 2 else Color("d6503f")
				)
		_dot(image, cap.x - 1, cap.y - cap.z + 1, Color("ffe6cf"))
		_dot(image, cap.x + 1, cap.y - 1, Color("ffe6cf"))
	return image


func _cattails(stalks: Array) -> Image:
	var image: Image = _blades([[3, 5, -1], [7, 6, 1], [11, 5, 2]], "bog", 14)
	for stalk: Array in stalks:
		for i: int in stalk[1]:
			_dot(image, stalk[0], 14 - i, _color("bog", 2))
		var top: int = 14 - stalk[1]
		_block(image, Rect2i(stalk[0], top, 2, 4), _color("bark", 2))
		_block(image, Rect2i(stalk[0], top, 1, 3), _color("bark", 4))
		_dot(image, stalk[0], top - 1, _color("bog", 4))
	return image


func _lilies(pads: Array, bloom: bool) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for pad: Vector3i in pads:
		for y: int in range(-pad.z, pad.z + 1):
			for x: int in range(-pad.z, pad.z + 1):
				var d: float = Vector2(x, y * 1.4).length()
				if d > pad.z + 0.3 or (y < 0 and x > 0 and absi(x + y) < 1):
					continue
				var edge: bool = d > pad.z - 0.8
				_dot(image, pad.x + x, pad.y + y, _color("bog", 2 if edge and y > 0 else 3))
				if edge and y > 0:
					_dot(image, pad.x + x, pad.y + y + 1, Color(SHADE, 0.4))
	if bloom:
		var at: Vector3i = pads[0]
		for d: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			_dot(image, at.x + d.x, at.y + d.y, Color("f4c6de"))
		_dot(image, at.x, at.y, Color("ffe08a"))
	return image


func _embers(spots: Array) -> Image:
	var image: Image = _canvas(Vector2i(TILE, TILE))
	for at: Vector2i in spots:
		_block(image, Rect2i(at.x - 2, at.y, 5, 2), _color("slag", 0))
		_block(image, Rect2i(at.x - 1, at.y - 1, 3, 1), _color("slag", 1))
		_block(image, Rect2i(at.x - 1, at.y, 3, 1), Color("e0522f"))
		_dot(image, at.x, at.y, Color("ffb84d"))
	return image


# --- Cave mouths (48×48; see scenery_sheet.gd CAVES) -----------------------------------------


func _cave(sheet: Image, name: StringName) -> void:
	var image: Image = _canvas(CAVE)
	match name:
		&"cave_timber":
			_opening(image, 11.0, 15, false)
			_timber(image)
		&"cave_roots":
			_opening(image, 11.0, 14, false)
			_arch(image, "cliff", 11.0, 14)
			_roots(image)
		&"cave_obsidian":
			_opening(image, 10.0, 13, true)
			_arch(image, "slag", 10.0, 13)
			_obsidian_posts(image)
		&"cave_cistern":
			_opening(image, 11.0, 14, false)
			_arch(image, "sandstone", 11.0, 14)
			_cistern_front(image)
		&"cave_tombs":
			_opening(image, 9.0, 15, false)
			_arch(image, "sandstone", 9.0, 15)
			_tomb_front(image)
		&"cave_belfry":
			_opening(image, 9.0, 18, false)
			_arch(image, "belfry", 9.0, 18)
			_belfry_front(image)
		&"cave_gullet":
			_opening(image, 14.0, 13, false)
			_gullet_front(image)
		&"cave_hive":
			_opening(image, 9.0, 16, false)
			_arch(image, "hive", 9.0, 16)
			_hive_front(image)
		&"cave_vault":
			_opening(image, 10.0, 15, false)
			_arch(image, "vault", 10.0, 15)
			_vault_front(image)
		&"cave_kiln":
			_opening(image, 9.0, 16, false)
			_kiln_front(image)
		&"cave_barrow":
			_opening(image, 8.0, 17, false)
			_barrow_front(image)
	_doorstep(image)
	sheet.blit_rect(image, Rect2i(Vector2i.ZERO, CAVE), Sheet.CAVES[name] * TILE)


## True inside a round-topped doorway of half width `half` starting at `top`.
func _in_arch(x: int, y: int, half: float, top: int) -> bool:
	var u: float = absf(x + 0.5 - 24.0) / half
	if y >= FACE_FOOT or u > 1.0:
		return false
	return y >= top + half * 0.75 * (1.0 - sqrt(1.0 - u * u))


## The dark way in: black at the back, the floor catching a little light.
func _opening(image: Image, half: float, top: int, fire: bool) -> void:
	for y: int in CAVE.y:
		for x: int in CAVE.x:
			if not _in_arch(x, y, half, top):
				continue
			var depth: float = (FACE_FOOT - y) / float(FACE_FOOT - top)
			var key: Color = VOID
			if fire:
				key = VOID.lerp(Color("d8452e"), clampf(0.95 - depth * 1.5, 0.0, 0.9))
				key = key if int(depth * 9.0) % 2 == 0 else key.darkened(0.12)
			elif depth < 0.34:
				# Three worn steps going down into the dark.
				var step: int = int(depth / 0.115)
				key = Color("6d4c40").lerp(VOID, 0.2 + 0.27 * step)
				if y % 3 == 0:
					key = key.lightened(0.1)
			_dot(image, x, y, key)


## A ring of cut stones around the doorway.
func _arch(image: Image, ramp: String, half: float, top: int) -> void:
	var ring: Image = _canvas(CAVE)
	for y: int in range(0, FACE_FOOT):
		for x: int in CAVE.x:
			if _in_arch(x, y, half, top) or not _in_arch(x, y, half + 5.0, top - 5):
				continue
			var angle: float = atan2(y - (top + half), x + 0.5 - 24.0)
			var along: float = angle * 3.6 if y < top + half else y / 5.0
			var step: int = 4 if x < 24 else 3
			if absf(along - roundf(along)) < 0.13:
				step = 1
			elif not _in_arch(x, y - 1, half + 5.0, top - 5):
				step = 5
			elif _in_arch(x, y + 1, half, top) or _in_arch(x + 1, y, half, top):
				step = 2
			_dot(ring, x, y, _color(ramp, step))
	_outline(ring, _color(ramp, 0))
	for y: int in CAVE.y:
		for x: int in CAVE.x:
			var value: Color = ring.get_pixel(x, y)
			if value.a > 0.0 and y < FACE_FOOT + 1:
				image.set_pixel(x, y, value)


## The Burrows: a miners' frame of posts and a lintel, with a lantern.
func _timber(image: Image) -> void:
	var frame: Image = _canvas(CAVE)
	_branch(frame, Vector2(12, 39), Vector2(12.5, 13), 2.4, 2.2, "bark")
	_branch(frame, Vector2(36, 39), Vector2(35.5, 13), 2.4, 2.2, "bark")
	_branch(frame, Vector2(15, 21), Vector2(20, 15), 1.2, 1.2, "bark")
	_branch(frame, Vector2(33, 21), Vector2(28, 15), 1.2, 1.2, "bark")
	for y: int in range(9, 15):
		for x: int in range(6, 42):
			var step: int = [5, 4, 3, 3, 2, 1][y - 9]
			if (x * 5 + y * 11) % 23 == 0:
				step = maxi(1, step - 1)
			_dot(frame, x, y, _color("bark", step))
	for x: int in [12, 35]:
		_dot(frame, x, 11, _color("bark", 0))
	_outline(frame, _color("bark", 0))
	image.blend_rect(frame, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	# A lantern under the lintel.
	_block(image, Rect2i(30, 15, 1, 3), _color("bark", 0))
	_block(image, Rect2i(28, 18, 5, 6), _color("bark", 0))
	_block(image, Rect2i(29, 19, 3, 4), Color("ffb84d"))
	_block(image, Rect2i(30, 20, 1, 2), Color("fff0b0"))
	_rubble(image, "cliff")


## The Hollow: old roots grown over a stone arch, glowing caps at its feet.
func _roots(image: Image) -> void:
	var roots: Image = _canvas(CAVE)
	for path: Array in [
		[Vector2(25, 7), Vector2(13, 11), Vector2(8, 22), Vector2(6, 39)],
		[Vector2(22, 8), Vector2(35, 11), Vector2(40, 23), Vector2(42, 39)],
		[Vector2(17, 9), Vector2(16, 18), Vector2(17, 24)],
		[Vector2(31, 10), Vector2(32, 16), Vector2(31, 21)],
	]:
		var wide: float = 2.6 if path.size() == 4 else 1.2
		for i: int in path.size() - 1:
			_branch(roots, path[i], path[i + 1], wide - 0.25 * i, wide - 0.25 * (i + 1), "bark")
	_outline(roots, _color("bark", 0))
	image.blend_rect(roots, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	for at: Vector2i in [Vector2i(10, 36), Vector2i(13, 38), Vector2i(37, 37)]:
		_block(image, Rect2i(at.x, at.y, 1, 3), Color("cfe8d8"))
		_block(image, Rect2i(at.x - 1, at.y - 1, 3, 1), Color("3bb8b0"))
		_dot(image, at.x, at.y - 2, Color("9ff5e6"))


## The Obsidian Gate: two shards beside the doorway, runes on the arch.
func _obsidian_posts(image: Image) -> void:
	var posts: Image = _canvas(CAVE)
	for post: Array in [[7.0, 1.0], [41.0, -1.0]]:
		for y: int in range(3, FACE_FOOT):
			var t: float = (y - 3) / 36.0
			var half: float = lerpf(0.4, 4.6, minf(1.0, t * 2.2))
			var center: float = post[0] + post[1] * 2.0 * (1.0 - t)
			for x: int in range(ceili(center - half), floori(center + half) + 1):
				var u: float = (x - center) / maxf(half, 0.5)
				var key: Color = Color("4c3d74") if u < 0.0 else Color("2a2048")
				if u < -0.45 and t < 0.6:
					key = Color("9280c6")
				_dot(posts, x, y, key)
	_outline(posts, Color("0e0a1c"))
	image.blend_rect(posts, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	for at: Vector2i in [Vector2i(24, 10), Vector2i(17, 13), Vector2i(31, 13)]:
		_block(image, Rect2i(at.x - 1, at.y, 2, 2), Color("ff7a45"))
		_dot(image, at.x - 1, at.y, Color("ffd27a"))


## The Sunken Cistern: blue tiles around the arch, water down the steps, a cup
## carved over the door.
func _cistern_front(image: Image) -> void:
	for y: int in range(28, FACE_FOOT):
		for x: int in range(20, 28):
			if (x * 3 + y * 5) % 7 != 0:
				var step: float = 0.35 if (y + x / 3) % 4 == 0 else 0.0
				_dot(image, x, y, Color("2f8f9c").lerp(Color("bff3ee"), step))
	for x: int in [6, 38]:
		_pillar(image, x, 4, 13, "sandstone")
		for y: int in range(17, 33, 5):
			_block(image, Rect2i(x + 1, y, 2, 2), Color("2f9aa6"))
			_dot(image, x + 1, y, Color("8fe6e0"))
	_block(image, Rect2i(21, 5, 7, 1), Color("bff3ee"))
	_block(image, Rect2i(21, 6, 7, 2), Color("3fb0b8"))
	_block(image, Rect2i(22, 8, 5, 1), Color("2f8f9c"))
	_block(image, Rect2i(24, 9, 1, 2), Color("2f8f9c"))


## The Hourglass Tombs: two thick columns, a lintel, and a gold hourglass.
func _tomb_front(image: Image) -> void:
	for x: int in [5, 38]:
		_pillar(image, x, 5, 11, "sandstone")
		_block(image, Rect2i(x, 19, 5, 2), Color("c98a2e"))
		_block(image, Rect2i(x, 19, 2, 1), Color("ffd878"))
	var lintel: Image = _canvas(CAVE)
	for y: int in range(5, 11):
		for x: int in range(3, 45):
			_dot(lintel, x, y, _color("sandstone", [5, 5, 4, 3, 3, 2][y - 5]))
	_outline(lintel, _color("sandstone", 0))
	image.blend_rect(lintel, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	var glass: Image = _canvas(CAVE)
	for y: int in range(1, 14):
		var half: int = 4 if y in [1, 13] else maxi(0, ceili(absf(y - 7) * 0.6))
		for x: int in range(24 - half, 25 + half):
			var gold: bool = y in [1, 13] or y > 10 or (y < 7 and y > 4) or x == 24
			_dot(glass, x, y, Color("ffc94d") if gold else Color("d8eef0"))
	_outline(glass, Color("5a3514"))
	image.blend_rect(glass, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	for x: int in [16, 31]:
		_block(image, Rect2i(x, 6, 2, 3), Color("c98a2e"))


## The Drowned Belfry: the tower's own top, sunk to its bell, and light from the water.
func _belfry_front(image: Image) -> void:
	for y: int in range(30, FACE_FOOT):
		for x: int in range(18, 30):
			if (x * 3 + y * 5) % 6 == 0:
				_dot(image, x, y, Color("4fb6c8"))
	for x: int in [7, 37]:
		_pillar(image, x, 4, 9, "belfry")
	var roof: Image = _canvas(CAVE)
	for y: int in range(1, 11):
		var half: int = 9 + y
		for x: int in range(24 - half, 24 + half):
			var step: int = 6 if y % 3 == 1 else (5 if x < 24 else 3)
			_dot(roof, x, y, _color("belfry", step - (2 if y >= 9 else 0)))
	_outline(roof, _color("belfry", 0))
	image.blend_rect(roof, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	var bell: Image = _canvas(CAVE)
	for y: int in range(8, 19):
		var half: int = [1, 2, 3, 3, 4, 4, 4, 5, 6, 6, 1][y - 8]
		for x: int in range(24 - half, 24 + half):
			var key: Color = Color("c98a2e") if x < 25 else Color("8a5a22")
			key = Color("ffd878") if x == 24 - half + 1 and y < 17 else key
			_dot(bell, x, y, Color("5a3514") if y in [15, 18] else key)
	_outline(bell, Color("3a2412"))
	image.blend_rect(bell, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


## The Gullet: gums around the hole and teeth in them, above and below.
func _gullet_front(image: Image) -> void:
	var gums: Image = _canvas(CAVE)
	for y: int in range(0, FACE_FOOT):
		for x: int in CAVE.x:
			if _in_arch(x, y, 14.0, 13) or not _in_arch(x, y, 19.0, 8):
				continue
			var inner: bool = _in_arch(x, y, 15.5, 11)
			var step: int = 3 if inner else (6 if y < 14 and x < 30 else 5)
			_dot(gums, x, y, _color("gullet", step - (1 if (x * 3 + y) % 11 == 0 else 0)))
	_outline(gums, _color("gullet", 0))
	image.blend_rect(gums, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	var teeth: Image = _canvas(CAVE)
	# Middle, root row, length (up from the root when negative).
	for tooth: Array in [
		[14, 18, 8], [19, 15, 6], [24, 14, 9], [29, 15, 6], [34, 18, 8], [13, 39, -7], [35, 39, -7]
	]:
		var long: int = absi(tooth[2])
		for i: int in long:
			var half: int = roundi(2.0 * (1.0 - i / float(long)))
			for x: int in range(tooth[0] - half, tooth[0] + half + 1):
				var key: Color = Color("fff3d6") if x <= tooth[0] else Color("d9bf94")
				_dot(teeth, x, tooth[1] + i * signi(tooth[2]), key)
	_outline(teeth, Color("5a3a34"))
	image.blend_rect(teeth, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


## The Honeyed Door: the palace's front, comb all over it, and honey in the doorway.
func _hive_front(image: Image) -> void:
	for y: int in range(28, FACE_FOOT):
		for x: int in range(17, 31):
			if (x * 5 + y * 3) % 7 == 0:
				_dot(image, x, y, Color("e0962c"))
	for x: int in [6, 37]:
		_pillar(image, x, 5, 8, "hive")
	var comb: Image = _canvas(CAVE)
	for y: int in range(1, 18):
		for x: int in range(5, 43):
			var off: Vector2 = Vector2((x - 23.5) / 19.0, (y - 10.0) / 9.0)
			if off.length() > 1.0 or _in_arch(x, y, 9.0, 16):
				continue
			var row: int = y / 4
			var wall: bool = y % 4 == 0 or (x + row % 2 * 2) % 5 == 0
			var step: int = 2 if wall else (5 if off.x + off.y < 0.1 else 4)
			_dot(comb, x, y, _color("hive", step))
	for drip: Array in [[10, 16, 7], [16, 17, 4], [31, 17, 5], [37, 15, 9]]:
		for i: int in drip[2]:
			_dot(comb, drip[0], drip[1] + i, Color("ffd860"))
			_dot(comb, drip[0] + 1, drip[1] + i, Color("d9952b"))
	_outline(comb, _color("hive", 0))
	image.blend_rect(comb, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


## The Rootvault: a copper door frame gone green, with roots through it.
func _vault_front(image: Image) -> void:
	for y: int in range(28, FACE_FOOT):
		for x: int in range(16, 32):
			if (x * 7 + y * 3) % 11 == 0:
				_dot(image, x, y, Color("5fb0ec"))
	var frame: Image = _canvas(CAVE)
	for y: int in range(2, FACE_FOOT):
		for x: int in range(4, 44):
			if _in_arch(x, y, 11.0, 13) or not _in_arch(x, y, 16.0, 6):
				continue
			var green: bool = (x * 3 + y * 5) % 9 < 2
			var copper: Color = Color("c08058") if x < 24 and y < 26 else Color("8a5238")
			_dot(frame, x, y, Color("3bb8b0") if green else copper)
	_outline(frame, Color("56281e"))
	image.blend_rect(frame, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	var roots: Image = _canvas(CAVE)
	for root: Array in [[7, 2, 1.0], [15, 0, -0.8], [33, 0, 0.7], [41, 2, -0.9]]:
		for y: int in range(root[1], FACE_FOOT - 4):
			var bend: float = root[2] * sin(y * 0.24) * 2.6
			for i: int in 3:
				var lit: bool = i == 1 and y % 13 > 7
				var bark: Color = Color(["a0663a", "74432a", "4a2a1e"][i])
				_dot(roots, roundi(root[0] + bend) + i, y, Color("9ff5e6") if lit else bark)
	_outline(roots, Color("241824"))
	image.blend_rect(roots, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


## The Kiln: a beehive oven of brick as big as a hall, its fire showing in the door.
func _kiln_front(image: Image) -> void:
	for y: int in range(26, FACE_FOOT):
		for x: int in range(17, 31):
			if (x * 5 + y * 3) % 9 < 2:
				_dot(image, x, y, Color("e0702c") if y < 34 else Color("ffc04c"))
	var oven: Image = _canvas(CAVE)
	for y: int in range(1, FACE_FOOT):
		for x: int in range(3, 45):
			var off: Vector2 = Vector2((x - 23.5) / 20.0, (y - 24.0) / 21.0)
			if (off.length() > 1.0 and y < 24) or absf(off.x) > 1.0 or _in_arch(x, y, 9.0, 16):
				continue
			var row: int = y / 4
			var joint: bool = y % 4 == 0 or (x + row % 2 * 3) % 7 == 0
			var step: int = 1 if joint else (4 if off.x + off.y * 0.6 < -0.5 else 3)
			if _in_arch(x, y, 12.0, 13):
				step = 1 if x % 4 == 0 else 5
			_dot(oven, x, y, _color("kiln", step))
	for vent: Array in [[9, 20], [37, 20], [23, 6]]:
		for i: int in 3:
			_dot(oven, vent[0] + i, vent[1], Color("ffc04c"))
			_dot(oven, vent[0] + i, vent[1] + 1, Color("a33a3a"))
	_outline(oven, _color("kiln", 0))
	image.blend_rect(oven, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


## The Muster Barrow: three great stones under a turf roof, a ribbon of each side on them.
func _barrow_front(image: Image) -> void:
	var stones: Image = _canvas(CAVE)
	for y: int in range(4, FACE_FOOT):
		for x: int in range(5, 43):
			if _in_arch(x, y, 8.0, 17):
				continue
			var lintel: bool = y >= 9 and y < 17
			var post: bool = y >= 17 and absf(x - 23.5) < 17.0
			if not lintel and not post:
				continue
			var lit: float = (0.5 if x < 24 else -0.4) - (y - 9) * 0.03
			var chip: int = (x * 7 + y * 11) % 13
			var step: int = 4 if lit > 0.2 else 3
			step += 1 if chip == 0 else (-1 if chip < 3 else 0)
			if y == 9:
				step = 5
			elif y == 16 or (post and absi(x - 24) > 15):
				step = 2
			_dot(stones, x, y, _color("barrow", step))
	for side: int in 2:
		var cloth: Array = [["a3303a", "e0584a"], ["2f62b0", "5fb0ec"]][side]
		for i: int in 14:
			var at: int = 9 + i if side == 0 else 38 - i
			_dot(stones, at, 12 + i / 5, Color(cloth[1]))
			_dot(stones, at, 13 + i / 5, Color(cloth[0]))
		for i: int in 12:
			var end: int = 10 if side == 0 else 36
			_dot(stones, end + (i / 4) % 2, 14 + i, Color(cloth[1]))
			_dot(stones, end + 1 + (i / 4) % 2, 14 + i, Color(cloth[0]))
	_outline(stones, _color("barrow", 0))
	image.blend_rect(stones, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)
	var turf: Image = _canvas(CAVE)
	for x: int in range(2, 46):
		var hump: int = 1 + absi(x - 24) / 6 + (x * 5) % 3 / 2
		for y: int in range(hump, 9 + (x * 7) % 4):
			var tone: Color = Color("c0772c") if y < hump + 2 else Color("8a4a2a")
			_dot(turf, x, y, tone if (x * 3 + y * 5) % 7 else Color("d9a04a"))
	_outline(turf, Color("3c1f26"))
	image.blend_rect(turf, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


func _pillar(image: Image, at: int, wide: int, top: int, ramp: String) -> void:
	var post: Image = _canvas(CAVE)
	for y: int in range(top, FACE_FOOT):
		var cap: int = 1 if y < top + 3 or y > FACE_FOOT - 4 else 0
		for x: int in range(at - cap, at + wide + cap):
			var step: int = 5 if x <= at else (2 if x >= at + wide - 1 else 4)
			_dot(post, x, y, _color(ramp, step - (1 if y == top + 3 else 0)))
	_outline(post, _color(ramp, 0))
	image.blend_rect(post, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


func _rubble(image: Image, ramp: String) -> void:
	for stone: Array in [[5, 38, 4, 3], [43, 38, 3.5, 3], [9, 40, 2.5, 2]]:
		var pile: Image = _canvas(CAVE)
		for y: int in CAVE.y:
			for x: int in CAVE.x:
				var d: Vector2 = Vector2(x + 0.5 - stone[0], y + 0.5 - stone[1])
				d /= Vector2(stone[2], stone[3])
				if d.length() <= 1.0:
					_dot(
						pile, x, y, _color(ramp, 5 if d.y + d.x < -0.6 else (4 if d.y < 0.2 else 2))
					)
		_outline(pile, _color(ramp, 0))
		image.blend_rect(pile, Rect2i(Vector2i.ZERO, CAVE), Vector2i.ZERO)


## The doorway's shadow on the ground in front, fading out.
func _doorstep(image: Image) -> void:
	for y: int in range(FACE_FOOT, CAVE.y):
		var fade: float = 1.0 - (y - FACE_FOOT) / float(CAVE.y - FACE_FOOT)
		for x: int in CAVE.x:
			var u: float = absf(x + 0.5 - 24.0) / (15.0 + 3.0 * fade)
			if u < 1.0 and image.get_pixel(x, y).a < 0.1:
				image.set_pixel(x, y, Color(SHADE, 0.42 * fade))


# --- Cliff faces (dual grid; see art_terrain.gd) ---------------------------------------------


## Cliff amount (0..1, edge at 0.5) at pixel (x, y) of the tile for `mask`.
## Matches art_terrain.gd's plateau edge, so the top and the face line up.
func _field(mask: int, x: int, y: int) -> float:
	var u: float = (x + 0.5) / TILE
	var v: float = (y + 0.5) / TILE
	return lerpf(lerpf(mask & 1, (mask >> 1) & 1, u), lerpf((mask >> 2) & 1, (mask >> 3) & 1, u), v)


func _inside(mask: int, x: int, y: int) -> bool:
	return _field(mask, clampi(x, 0, TILE - 1), clampi(y, 0, TILE - 1)) > 0.5


func _cliffs(sheet: Image, ramp: StringName) -> void:
	var side: int = TILE * Sheet.CLIFF_PHASE
	var stones: Image = _stones(String(ramp), side)
	for phase: int in Sheet.CLIFF_PHASE * Sheet.CLIFF_PHASE:
		var from: Vector2i = Vector2i(phase % Sheet.CLIFF_PHASE, phase / Sheet.CLIFF_PHASE) * TILE
		for mask: int in 16:
			var slot: Vector2i = (Sheet.CLIFFS[ramp] + Vector2i(mask, phase)) * TILE
			for y: int in TILE:
				for x: int in TILE:
					var value: Color = _cliff_pixel(mask, x, y, stones, from, String(ramp))
					sheet.set_pixel(slot.x + x, slot.y + y, value)


func _cliff_pixel(mask: int, x: int, y: int, stones: Image, from: Vector2i, ramp: String) -> Color:
	if _inside(mask, x, y):
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			if not _inside(mask, x + d.x, y + d.y):
				return _color(ramp, 0)
		var value: Color = stones.get_pixel(from.x + x, from.y + y)
		# Darker toward the foot, so the wall stands on the ground.
		for down: int in range(1, 6):
			if y + down < TILE and not _inside(mask, x, y + down):
				return value.lerp(_color(ramp, 0), 0.5 - 0.08 * down)
		return value
	# The wall's shadow on the ground below and beside it.
	for up: int in range(1, 7):
		if y - up >= 0 and _inside(mask, x, y - up):
			return Color(SHADE, 0.46 - 0.06 * up)
	for beside: int in range(1, 7):
		if x - beside >= 0 and _inside(mask, x - beside, y):
			return Color(SHADE, 0.42 - 0.06 * beside)
	return Color(0, 0, 0, 0)


## A rock wall that repeats every `side` px: tall, uneven blocks of different
## sizes, each lit on top and on its left, dark in the cracks.
func _stones(ramp: String, side: int) -> Image:
	_rng.seed = 8814
	# Block centers [x, y, size]: hand-placed so no rows line up.
	var blocks: Array[Vector3] = [
		Vector3(5, 5, 1.15),
		Vector3(16, 2, 0.95),
		Vector3(26, 7, 1.2),
		Vector3(11, 14, 1.1),
		Vector3(21, 17, 1.0),
		Vector3(1, 19, 1.0),
		Vector3(30, 22, 1.05),
		Vector3(9, 26, 1.0),
		Vector3(19, 28, 1.1),
	]
	var image: Image = _canvas(Vector2i(side, side))
	for y: int in side:
		for x: int in side:
			var best: float = INF
			var second: float = INF
			var delta: Vector2 = Vector2.ZERO
			var owner: int = 0
			for i: int in blocks.size():
				var d: Vector2 = Vector2(x + 0.5 - blocks[i].x, y + 0.5 - blocks[i].y)
				d.x = wrapf(d.x, -side / 2.0, side / 2.0)
				d.y = wrapf(d.y, -side / 2.0, side / 2.0)
				# Between round and square, so the blocks look broken, not laid.
				var far: float = (0.6 * d.length() + 0.4 * (absf(d.x) + absf(d.y))) / blocks[i].z
				if far < best:
					second = best
					best = far
					delta = d
					owner = i
				elif far < second:
					second = far
			var gap: float = second - best
			var step: int = 3
			if gap < 1.0:
				step = 1
			elif gap < 3.4 and delta.y < 0.0 and delta.x < 3.0:
				step = 5 if owner % 3 == 0 else 4
			elif gap < 4.0 and delta.x + delta.y > 0.0:
				step = 2
			image.set_pixel(x, y, _color(ramp, step))
	return image
