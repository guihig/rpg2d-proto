extends RefCounted
## Draws the outdoor scenery sheet (assets/tilesets/scenery.png) for
## tools/build_art.gd: trees, bushes, rocks, ground plants, cave mouths and
## cliff faces. The slots are in scenery_sheet.gd, the colors in
## assets/_source/scenery.gpl. Everything is original and seeded, so a rebuild
## gives the same pixels.
##
## Style: pixel art with a cartoon shape. Crowns are piles of round lobes;
## every lobe is shingled with leaf clumps that are painted from the bottom up,
## so each clump hangs over the one below it. Colors are flat steps of a ramp
## (no dithering), light comes from the top-left, and the outline is a dark
## shade of the thing itself.

const Sheet = preload("res://tools/content/scenery_sheet.gd")
const Props = preload("res://tools/content/art_scenery_props.gd")
const PALETTE_PATH: String = "res://assets/_source/scenery.gpl"
const TILE: int = 16
const LIGHT: Vector3 = Vector3(-0.42, -0.7, 0.58)
const STEPS: int = 5
## Crowns are designed this much higher than they are drawn (short trunks).
const CROWN_DROP: Vector2 = Vector2(0, 6)

## Lobes per crown: [center, radii], back to front. The canvas is 48×64.
const OAKS: Array[Array] = [
	[
		[Vector2(23, 16), Vector2(14, 12)],
		[Vector2(11, 25), Vector2(9, 9)],
		[Vector2(37, 24), Vector2(9, 9)],
		[Vector2(24, 30), Vector2(15, 11)],
	],
	[
		[Vector2(29, 15), Vector2(12, 11)],
		[Vector2(15, 20), Vector2(11, 10)],
		[Vector2(36, 27), Vector2(9, 8)],
		[Vector2(22, 31), Vector2(14, 10)],
	],
	[
		[Vector2(24, 18), Vector2(15, 14)],
		[Vector2(14, 31), Vector2(10, 8)],
		[Vector2(33, 31), Vector2(11, 9)],
	],
]
const ROUND_CROWNS: Array[Array] = [
	[[Vector2(24, 24), Vector2(17, 16)], [Vector2(24, 33), Vector2(13, 8)]],
	[
		[Vector2(26, 19), Vector2(13, 12)],
		[Vector2(17, 29), Vector2(11, 9)],
		[Vector2(32, 31), Vector2(11, 9)],
	],
]
const DARK_CROWNS: Array[Array] = [
	[
		[Vector2(24, 13), Vector2(14, 10)],
		[Vector2(12, 21), Vector2(10, 8)],
		[Vector2(36, 21), Vector2(10, 8)],
		[Vector2(24, 26), Vector2(13, 9)],
		[Vector2(11, 34), Vector2(8, 6)],
		[Vector2(36, 34), Vector2(9, 7)],
	],
	[
		[Vector2(20, 14), Vector2(13, 11)],
		[Vector2(34, 20), Vector2(11, 9)],
		[Vector2(14, 29), Vector2(11, 9)],
		[Vector2(31, 32), Vector2(13, 9)],
	],
	[
		[Vector2(28, 12), Vector2(11, 9)],
		[Vector2(17, 20), Vector2(12, 9)],
		[Vector2(35, 25), Vector2(10, 8)],
		[Vector2(21, 32), Vector2(15, 9)],
	],
]

var palette: Dictionary[String, Color] = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	for line: String in FileAccess.get_file_as_string(PALETTE_PATH).split("\n"):
		var words: PackedStringArray = line.replace("\t", " ").split(" ", false)
		if words.size() == 4 and words[0].is_valid_int():
			palette[words[3]] = Color8(int(words[0]), int(words[1]), int(words[2]))


func build_sheet() -> Image:
	var sheet: Image = _canvas(Sheet.SHEET * TILE)
	for i: int in 3:
		var letter: String = "abc"[i]
		_place(sheet, "oak_" + letter, _leafy(OAKS[i], "leaf", 10 + i))
		_place(sheet, "dark_oak_" + letter, _leafy(DARK_CROWNS[i], "dusk", 30 + i, 5.0))
		_place(sheet, "pine_" + letter, _pine(i))
	for i: int in 2:
		var letter: String = "ab"[i]
		_place(sheet, "fruit_" + letter, _fruit_tree(i))
		_place(sheet, "willow_" + letter, _willow(i))
		_place(sheet, "dead_" + letter, _bare_tree(i, "grey", false))
		_place(sheet, "burnt_" + letter, _bare_tree(i + 2, "char", true))
	_place(sheet, "golden_a", _leafy(OAKS[1], "gold", 50))
	Props.new(self).paint(sheet)
	return sheet


func color(ramp: String, step: int) -> Color:
	return palette[ramp + str(clampi(step, 0, STEPS))]


func _canvas(size: Vector2i) -> Image:
	return Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)


func _place(sheet: Image, name: String, image: Image) -> void:
	sheet.blit_rect(
		image, Rect2i(Vector2i.ZERO, image.get_size()), Sheet.slot(StringName(name)) * TILE
	)


# --- Shared drawing (also used by art_scenery_props.gd) ----------------------------------


func dot(image: Image, x: int, y: int, value: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, value)


func filled(image: Image, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
		return false
	return image.get_pixel(x, y).a > 0.9


## A 1 px outline of `value` around everything drawn so far.
func outline(image: Image, value: Color) -> void:
	var edge: Array[Vector2i] = []
	for y: int in image.get_height():
		for x: int in image.get_width():
			if filled(image, x, y):
				continue
			for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if filled(image, x + d.x, y + d.y):
					edge.append(Vector2i(x, y))
					break
	for at: Vector2i in edge:
		image.set_pixelv(at, value)


## Step 1..STEPS of a ramp for a 0..1 tone.
func step_for(tone: float) -> int:
	return 1 + clampi(int(tone * STEPS), 0, STEPS - 1)


## One lobe of leaves: overlapping clumps, lowest first. Each clump has a lit
## top-left and a dark lower rim, on top of the lobe's own round shading.
func lobe(image: Image, at: Vector2, radii: Vector2, ramp: String, clump: float) -> void:
	var clumps: Array[Vector2] = []
	var gap: Vector2 = Vector2(clump * 1.45, clump * 1.05)
	var rows: int = ceili(radii.y / gap.y)
	for row: int in range(-rows, rows + 1):
		var shift: float = gap.x * 0.5 if posmod(row, 2) == 1 else 0.0
		var columns: int = ceili(radii.x / gap.x) + 1
		for column: int in range(-columns, columns + 1):
			var p: Vector2 = Vector2(column * gap.x + shift, row * gap.y)
			p += Vector2(_rng.randf_range(-0.9, 0.9), _rng.randf_range(-0.7, 0.7))
			if (p / (radii - Vector2.ONE * clump * 0.55)).length() <= 1.0:
				clumps.append(p)
	clumps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y > b.y)
	for p: Vector2 in clumps:
		var u: Vector2 = p / radii
		var normal: Vector3 = Vector3(u.x, u.y, sqrt(maxf(0.0, 1.0 - u.length_squared())))
		var lit: float = 0.40 + 0.42 * normal.normalized().dot(LIGHT.normalized())
		lit += _rng.randf_range(-0.05, 0.05)
		_clump(image, at + p, clump * _rng.randf_range(0.9, 1.1), lit, ramp)


func _clump(image: Image, at: Vector2, radius: float, lit: float, ramp: String) -> void:
	for y: int in range(floori(at.y - radius), ceili(at.y + radius) + 1):
		for x: int in range(floori(at.x - radius), ceili(at.x + radius) + 1):
			var d: Vector2 = (Vector2(x + 0.5, y + 0.5) - at) / radius
			var far: float = d.length()
			if far > 1.0:
				continue
			var tone: float = lit - 0.12 * d.x - 0.2 * d.y
			if far > 0.72 and d.y > 0.15:
				tone -= 0.2
			dot(image, x, y, color(ramp, step_for(tone)))


## A tapered, slightly bent branch or trunk from `a` to `b`, lit on its left.
func branch(image: Image, a: Vector2, b: Vector2, wide: float, thin: float, ramp: String) -> void:
	var length: int = maxi(1, ceili(a.distance_to(b) * 2.0))
	var side: Vector2 = (b - a).normalized().orthogonal()
	if side.x < 0.0:
		side = -side
	for i: int in length + 1:
		var t: float = i / float(length)
		var center: Vector2 = a.lerp(b, t)
		var half: float = lerpf(wide, thin, t)
		var w: float = -half
		while w <= half:
			var at: Vector2 = center + side * w
			var u: float = w / maxf(half, 0.5)
			var step: int = 4 if u < -0.45 else (3 if u < 0.2 else (2 if u < 0.7 else 1))
			dot(image, floori(at.x), floori(at.y), color(ramp, step))
			w += 0.5


# --- Trees (48×64, the foot at y 61) ------------------------------------------------------


## A stout trunk with flared roots; the crown's shadow falls on its top.
func _trunk(image: Image, top: float, half: float, ramp: String) -> void:
	branch(image, Vector2(24, 59), Vector2(24, top), half, half - 0.6, ramp)
	for root: Array in [
		[Vector2(24 - half - 3.5, 60.5), Vector2(24 - half + 1.5, 54)],
		[Vector2(24 + half + 3.0, 60.5), Vector2(24 + half - 1.5, 54)],
		[Vector2(23.5, 61.0), Vector2(24, 56)],
	]:
		branch(image, root[0], root[1], 1.0, 2.0, ramp)
	# Bark: a few short dark grooves.
	for groove: Vector2i in [Vector2i(24, 50), Vector2i(22, 54), Vector2i(26, 53)]:
		for i: int in 3:
			dot(image, groove.x, groove.y + i, color(ramp, 2 if i > 0 else 1))


## Darkens the trunk right under the crown.
func _crown_shade(image: Image, crown: Image, ramp: String) -> void:
	for y: int in image.get_height():
		for x: int in image.get_width():
			if not filled(image, x, y) or filled(crown, x, y):
				continue
			var near: int = 0
			for up: int in range(1, 7):
				if filled(crown, x, y - up):
					near = up
					break
			if near > 0:
				image.set_pixel(x, y, color(ramp, 1 if near < 5 else 2))


## Trunk + crown + outlines, the crown in front.
func _assemble(trunk: Image, crown: Image, bark: String, leaves: String) -> Image:
	_crown_shade(trunk, crown, bark)
	outline(trunk, color(bark, 0))
	outline(crown, color(leaves, 0))
	trunk.blend_rect(crown, Rect2i(Vector2i.ZERO, crown.get_size()), Vector2i.ZERO)
	return trunk


func _leafy(lobes: Array, ramp: String, salt: int, half: float = 4.0) -> Image:
	_rng.seed = 5000 + salt
	var trunk: Image = _canvas(Vector2i(48, 64))
	_trunk(trunk, 38.0, half, "bark")
	var crown: Image = _canvas(Vector2i(48, 64))
	for entry: Array in lobes:
		lobe(crown, (entry[0] as Vector2) + CROWN_DROP, entry[1], ramp, 4.2)
	return _assemble(trunk, crown, "bark", ramp)


func _fruit_tree(variant: int) -> Image:
	var image: Image = _leafy(ROUND_CROWNS[variant], "leaf", 20 + variant, 3.4)
	var fruits: Array[Vector2i] = [
		Vector2i(14, 26), Vector2i(31, 23), Vector2i(23, 33), Vector2i(36, 34), Vector2i(17, 40)
	]
	for at: Vector2i in fruits:
		if not filled(image, at.x + 2, at.y + 2):
			continue
		for y: int in 4:
			for x: int in 4:
				if (x == 0 or x == 3) and (y == 0 or y == 3):
					continue
				var key: Color = Color("c8374a") if x + y < 5 else Color("8c2440")
				dot(image, at.x + x, at.y + y, key)
		dot(image, at.x + 1, at.y + 1, Color("ffb09a"))
		dot(image, at.x + 1, at.y - 1, color("leaf", 1))
	return image


## A pine: skirts of needles, each hanging over the next.
func _pine(variant: int) -> Image:
	_rng.seed = 6100 + variant
	var trunk: Image = _canvas(Vector2i(48, 64))
	_trunk(trunk, 46.0, 3.0, "bark")
	var crown: Image = _canvas(Vector2i(48, 64))
	var tiers: int = [4, 5, 4][variant]
	var wide: float = [18.0, 16.0, 15.0][variant]
	var top: float = [14.0, 12.0, 20.0][variant]
	var foot: float = 53.0
	for i: int in range(tiers - 1, -1, -1):
		var t: float = (i + 1.0) / tiers
		var bottom: float = lerpf(top, foot, t)
		var height: float = (foot - top) / tiers * 1.75
		_skirt(crown, bottom, height, wide * (0.32 + 0.68 * t))
	return _assemble(trunk, crown, "bark", "pine")


func _skirt(image: Image, bottom: float, height: float, half: float) -> void:
	var points: int = maxi(3, roundi(half / 2.6))
	var phase: float = _rng.randf()
	for x: int in range(floori(24 - half), ceili(24 + half) + 1):
		var u: float = (x + 0.5 - 24.0) / half
		if absf(u) > 1.0:
			continue
		# Scalloped hem that sags in the middle.
		var wave: float = absf(sin((u * points * 0.5 + phase) * PI))
		var hem: float = bottom - 5.0 * u * u + 2.4 * wave - 1.0
		var start: float = bottom - height * (1.0 - pow(absf(u), 0.85))
		for y: int in range(floori(start), ceili(hem)):
			var down: float = clampf((y - start) / maxf(hem - start, 1.0), 0.0, 1.0)
			var tone: float = 0.52 - 0.3 * u + 0.16 * down
			if hem - y <= 2.0:
				tone += 0.14 if u < 0.25 else 0.0
			if wave < 0.3 and down > 0.45:
				tone -= 0.24  # the fold between two boughs
			if down < 0.3:
				tone -= 0.25  # under the skirt above
			dot(image, x, y, color("pine", step_for(tone)))


func _willow(variant: int) -> Image:
	_rng.seed = 6300 + variant
	var trunk: Image = _canvas(Vector2i(48, 64))
	_trunk(trunk, 30.0, 4.0, "grey")
	var crown: Image = _canvas(Vector2i(48, 64))
	# Hanging strands behind and around the dome.
	var x: float = 5.0
	while x < 44.0:
		var u: float = (x - 24.0) / 20.0
		var from: float = 18.0 + 8.0 * u * u
		var to: float = 46.0 + 5.0 * sin(x * 1.9 + variant * 2.0) - (6.0 if absf(u) < 0.3 else 0.0)
		var sway: float = _rng.randf_range(0.0, TAU)
		for y: int in range(int(from), int(to)):
			var bend: float = sin(y * 0.22 + sway) * 0.8
			var tone: float = 0.55 - 0.22 * u - 0.012 * (y - from)
			for w: int in 3:
				var step: int = step_for(tone + [0.12, 0.0, -0.2][w])
				if (y + int(sway * 3.0)) % 5 == 0:
					step -= 1
				if y < to - w:
					dot(crown, int(x + bend) + w, y, color("bog", maxi(1, step)))
		x += _rng.randf_range(3.0, 4.2)
	lobe(crown, Vector2(24, 15), Vector2(17, 11), "bog", 4.0)
	lobe(crown, Vector2(12, 21), Vector2(9, 7), "bog", 3.6)
	lobe(crown, Vector2(36, 21), Vector2(9, 7), "bog", 3.6)
	return _assemble(trunk, crown, "grey", "bog")


## A leafless, crooked tree. `embers`: glowing cracks (Ashen Ridge).
func _bare_tree(variant: int, ramp: String, embers: bool) -> Image:
	_rng.seed = 6500 + variant
	var image: Image = _canvas(Vector2i(48, 64))
	var lean: float = [-2.0, 3.0, 2.0, -3.0][variant]
	var knee: Vector2 = Vector2(24 + lean, 40)
	var crook: Vector2 = Vector2(24 - lean * 0.6, 26)
	for limb: Array in [
		[crook, Vector2(24 - lean * 2.2, 9), 2.4, 0.6],
		[knee, Vector2(9, 27), 2.2, 0.9],
		[Vector2(11, 28), Vector2(7, 15), 1.3, 0.5],
		[Vector2(15, 32), Vector2(16, 20), 1.0, 0.4],
		[crook, Vector2(37, 17), 2.0, 0.8],
		[Vector2(35, 18), Vector2(41, 8), 1.1, 0.4],
		[Vector2(31, 21), Vector2(31, 9), 1.0, 0.4],
	]:
		if embers and limb[2] < 1.05:
			continue
		branch(image, limb[0], limb[1], limb[2], limb[3], ramp)
	branch(image, knee, crook, 3.6, 2.6, ramp)
	branch(image, Vector2(24, 59), knee, 4.4, 3.6, ramp)
	for root: Array in [
		[Vector2(16.5, 60.5), Vector2(22, 53)], [Vector2(31, 60.5), Vector2(26, 53)]
	]:
		branch(image, root[0], root[1], 1.0, 2.2, ramp)
	outline(image, color(ramp, 0))
	if embers:
		for crack: Array in [[Vector2i(23, 47), 7], [Vector2i(25, 40), 4], [Vector2i(22, 55), 3]]:
			var at: Vector2i = crack[0]
			for i: int in crack[1]:
				at += Vector2i(_rng.randi_range(-1, 1), 1)
				if filled(image, at.x, at.y):
					dot(image, at.x, at.y, Color("ffb84d") if i % 3 == 1 else Color("e0522f"))
	else:
		# A knothole.
		for at: Vector2i in [
			Vector2i(24, 44), Vector2i(25, 44), Vector2i(24, 45), Vector2i(25, 45)
		]:
			dot(image, at.x, at.y, color(ramp, 0))
	return image
