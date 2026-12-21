extends RefCounted
## Heroes and townsfolk sheet for tools/build_art.gd: assets/sprites/characters.png.
## Each `= <name> hero <row>` map in assets/_source/art/heroes.txt is 16×24,
## facing right, head on rows 1-10, body 11-18, legs 19-22 (row 23 stays empty
## for the outline). It becomes one row of FRAMES frames, 16×24 each:
##   0-1 idle (the head dips 1 px on frame 1)
##   2-5 walk (stride, pass, other stride, pass; the body rises 1 px mid-stride)
## FrameAnimator (src/core/components/frame_animator.gd) plays them.

const W: int = 16
const H: int = 24
const FRAMES: int = 6
const LEG_TOP: int = 19
const HEAD_END: int = 10

var _b: Object


func _init(builder: Object) -> void:
	_b = builder


func build(heroes: Array[Dictionary]) -> Image:
	var rows: int = 0
	for hero: Dictionary in heroes:
		rows = maxi(rows, (hero.slot as Vector2i).y + 1)
	var sheet: Image = Image.create_empty(W * FRAMES, H * maxi(rows, 1), false, Image.FORMAT_RGBA8)
	for hero: Dictionary in heroes:
		var base: Array[String] = _keys(hero)
		if base.is_empty():
			continue
		var row: int = (hero.slot as Vector2i).y
		var frames: Array = [
			base,
			_dip_head(base),
			_stride(base, 1),
			_lift(base, 0),
			_stride(base, -1),
			_lift(base, 0),
		]
		for i: int in FRAMES:
			var origin: Vector2i = Vector2i(i * W, row * H)
			_paint(sheet, origin, frames[i])
			_b.call(&"outline", sheet, Rect2i(origin, Vector2i(W, H)))
	return sheet


func _keys(hero: Dictionary) -> Array[String]:
	var keys: Array[String] = []
	var rows: Array = hero.rows
	if rows.size() != H:
		_b.call(&"fail", hero, "has %d rows, needs %d" % [rows.size(), H])
		return keys
	for y: int in H:
		var line: String = rows[y]
		if line.length() != W:
			_b.call(&"fail", hero, "row %d is %d wide, needs %d" % [y, line.length(), W])
			return []
		for x: int in W:
			keys.append(line[x])
	return keys


func _at(keys: Array[String], x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= W or y >= H:
		return "."
	return keys[y * W + x]


func _paint(sheet: Image, origin: Vector2i, keys: Array[String]) -> void:
	for y: int in H:
		for x: int in W:
			sheet.set_pixelv(origin + Vector2i(x, y), _b.call(&"color", keys[y * W + x]))


## Idle frame 2: the head moves down 1 px (a breath), the body stays.
func _dip_head(base: Array[String]) -> Array[String]:
	var out: Array[String] = base.duplicate()
	for y: int in range(HEAD_END, 0, -1):
		for x: int in W:
			out[y * W + x] = _at(base, x, y - 1)
	return out


## The body rises `up` px (0 = unchanged) over the legs.
func _lift(base: Array[String], up: int) -> Array[String]:
	if up == 0:
		return base.duplicate()
	var out: Array[String] = base.duplicate()
	for y: int in LEG_TOP:
		for x: int in W:
			out[y * W + x] = _at(base, x, y + up)
	# Stretch the top of the legs into the gap.
	for x: int in W:
		out[(LEG_TOP - 1) * W + x] = _at(base, x, LEG_TOP)
	return out


## A stride: the leading leg (by `lead` = 1 front, -1 back) steps 1 px ahead,
## the other steps back with its foot raised; the body rises 1 px.
func _stride(base: Array[String], lead: int) -> Array[String]:
	var out: Array[String] = _lift(base, 1)
	# Split the legs at the middle of their pixels.
	var sum: int = 0
	var count: int = 0
	for y: int in range(LEG_TOP, H):
		for x: int in W:
			if _at(base, x, y) != ".":
				sum += x
				count += 1
	if count == 0:
		return out
	var middle: float = float(sum) / count
	for y: int in range(LEG_TOP, H):
		for x: int in W:
			out[y * W + x] = "."
	for y: int in range(LEG_TOP, H):
		for x: int in W:
			var key: String = _at(base, x, y)
			if key == ".":
				continue
			var front: bool = x >= middle
			var forward: bool = front == (lead > 0)
			var nx: int = x + (1 if forward else -1)
			var ny: int = y if forward else y - 1
			if ny >= LEG_TOP - 1 and nx >= 0 and nx < W:
				out[ny * W + nx] = key
	return out
