extends RefCounted
## A tiny solid modeler for the bosses (art_bosses.gd): a boss is built once out
## of balls, limbs, cones and boxes, and comes out as pixel art from the front,
## the back and the side. Every pixel takes a flat tone of a palette ramp (dark
## to light, letters of palette.gpl) by its light from the upper left, and
## a part gets a dark edge where another part is in front of it.
##
## Space: the boss stands on (0, 0, 0). x+ is its own LEFT, y+ is up, z+ is
## where it looks. Units are pixels.

const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE
## Screen pixels a point moves down for each pixel it is closer (seen from above).
const TILT: float = 0.3
const LIGHT: Vector3 = Vector3(-0.46, -0.72, 0.52)
## A part this much behind its neighbor gets a dark edge.
const EDGE: float = 2.6
const FAR: float = -1000.0

var view: int = FRONT
## Bends the whole boss: pixels its top (at 40 px) moves forward, to its left
## and up; feet stay where they are.
var lean: float = 0.0
var sway: float = 0.0
var bob: float = 0.0
## Radians the side view turns toward the viewer, so a boss that is much wider
## than deep keeps both arms in sight. Not for cones.
var turn: float = 0.0
## Moves the whole boss (jumps, lunges).
var shift: Vector3 = Vector3.ZERO
## Scales the whole boss about its feet, so a model can be drawn bigger without changing
## its numbers.
var grow: float = 1.0

var _size: int
var _foot: Vector2
var _depth: PackedFloat32Array
var _tone: PackedInt32Array
var _ramp: PackedInt32Array
var _ramps: Array[PackedColorArray] = []
var _ramp_ids: Dictionary[String, int] = {}


func _init(size: int) -> void:
	_size = size


## Starts a frame. `foot`: the row the boss stands on.
func begin(new_view: int, foot: int) -> void:
	view = new_view
	lean = 0.0
	sway = 0.0
	bob = 0.0
	turn = 0.0
	shift = Vector3.ZERO
	grow = 1.0
	_foot = Vector2(_size / 2.0, foot)
	_depth = PackedFloat32Array()
	_depth.resize(_size * _size)
	_depth.fill(FAR)
	_tone = PackedInt32Array()
	_tone.resize(_size * _size)
	_ramp = PackedInt32Array()
	_ramp.resize(_size * _size)


## An egg with radii `r`. `glows`: lit from inside (light in the middle).
func ball(at: Vector3, r: Vector3, ramp: String, glows: bool = false) -> void:
	r *= grow
	var c: Vector3 = _project(at)
	var seen: Vector2 = _seen(r)
	var a: float = seen.x
	var d: float = seen.y
	var id: int = _ramp_id(ramp)
	var steps: int = ramp.length()
	for y: int in range(maxi(0, floori(c.y - r.y)), mini(_size, ceili(c.y + r.y) + 1)):
		var v: float = (y + 0.5 - c.y) / r.y
		for x: int in range(maxi(0, floori(c.x - a)), mini(_size, ceili(c.x + a) + 1)):
			var u: float = (x + 0.5 - c.x) / a
			var left: float = 1.0 - u * u - v * v
			if left <= 0.0:
				continue
			var w: float = sqrt(left)
			var tone: int = int(w * steps)
			if not glows:
				tone = _light(Vector3(u / a, v / r.y, w / d), steps)
			_plot(x, y, c.z + w * d, id, mini(tone, steps - 1))


## A round bar from `a` to `b`, `ra` and `rb` thick at its ends.
func limb(a: Vector3, b: Vector3, ra: float, rb: float, ramp: String, glows: bool = false) -> void:
	ra *= grow
	rb *= grow
	var p: Vector3 = _project(a)
	var q: Vector3 = _project(b)
	var id: int = _ramp_id(ramp)
	var steps: int = ramp.length()
	var r: float = maxf(ra, rb) + 1.0
	var way: Vector2 = Vector2(q.x - p.x, q.y - p.y)
	var length: float = maxf(way.length_squared(), 0.0001)
	for y: int in range(
		maxi(0, floori(minf(p.y, q.y) - r)), mini(_size, ceili(maxf(p.y, q.y) + r))
	):
		for x: int in range(
			maxi(0, floori(minf(p.x, q.x) - r)), mini(_size, ceili(maxf(p.x, q.x) + r))
		):
			var at: Vector2 = Vector2(x + 0.5 - p.x, y + 0.5 - p.y)
			var t: float = clampf(at.dot(way) / length, 0.0, 1.0)
			var radius: float = lerpf(ra, rb, t)
			var off: Vector2 = at - way * t
			var left: float = radius * radius - off.length_squared()
			if left <= 0.0:
				continue
			var w: float = sqrt(left)
			var tone: int = int(w / radius * steps)
			if not glows:
				tone = _light(Vector3(off.x, off.y, w), steps)
			_plot(x, y, lerpf(p.z, q.z, t) + w, id, mini(tone, steps - 1))


## A robe, trunk or bell: from radii `low` (x, z) at `at` up to `high` at
## `at` + (0, height, 0) + `tip`. `folds`: how many pleats run around it;
## `hem`: px of ragged lower edge; `panel`: another ramp on the front, as
## wide as `panel_width` (radians to each side).
func cone(
	at: Vector3, height: float, low: Vector2, high: Vector2, ramp: String, more: Dictionary = {}
) -> void:
	low *= grow
	high *= grow
	var bottom: Vector3 = _project(at)
	var top: Vector3 = _project(at + Vector3(0, height, 0) + more.get("tip", Vector3.ZERO))
	var side: bool = view == SIDE
	var a0: float = low.y if side else low.x
	var a1: float = high.y if side else high.x
	var d0: float = low.x if side else low.y
	var d1: float = high.x if side else high.y
	var folds: float = more.get("folds", 0.0)
	var phase: float = more.get("phase", 0.0)
	var hem: float = more.get("hem", 0.0)
	var id: int = _ramp_id(ramp)
	var panel: String = more.get("panel", "")
	var panel_id: int = _ramp_id(panel) if panel != "" else 0
	var panel_width: float = more.get("panel_width", 0.5)
	var turn: float = [0.0, PI, -PI * 0.5][view]
	var tall: float = maxf(bottom.y - top.y, 1.0)
	var wide: float = maxf(a0, a1)
	var left: int = maxi(0, floori(minf(bottom.x, top.x) - wide))
	var right: int = mini(_size, ceili(maxf(bottom.x, top.x) + wide) + 1)
	for y: int in range(maxi(0, floori(top.y)), mini(_size, ceili(bottom.y + d0 * TILT) + 1)):
		for x: int in range(left, right):
			var t: float = clampf((bottom.y - y - 0.5) / tall, 0.0, 1.0)
			var u: float = 2.0
			var w: float = 0.0
			for i: int in 2:
				u = (x + 0.5 - lerpf(bottom.x, top.x, t)) / maxf(lerpf(a0, a1, t), 0.1)
				if absf(u) >= 1.0:
					break
				w = sqrt(1.0 - u * u)
				t = (bottom.y + w * lerpf(d0, d1, t) * TILT - y - 0.5) / tall
			if absf(u) >= 1.0 or t > 1.0:
				continue
			var around: float = atan2(u, w) + turn
			if t * tall < hem * (0.5 + 0.5 * sin(around * 11.0 + phase)):
				continue
			var normal: Vector3 = Vector3(u, -0.15, w)
			if folds > 0.0:
				normal.x += 0.75 * sin(around * folds + phase) * (1.0 - t * 0.6)
			var on_panel: bool = panel != "" and absf(wrapf(around, -PI, PI)) < panel_width
			var steps: int = panel.length() if on_panel else ramp.length()
			_plot(
				x,
				y,
				lerpf(bottom.z, top.z, t) + w * lerpf(d0, d1, t),
				panel_id if on_panel else id,
				_light(normal, steps)
			)


## A block with half sizes `half`: a front face and a lighter top.
func box(at: Vector3, half: Vector3, ramp: String) -> void:
	half *= grow
	var c: Vector3 = _project(at)
	var seen: Vector2 = _seen(half)
	var a: float = seen.x
	var d: float = seen.y
	var id: int = _ramp_id(ramp)
	var steps: int = ramp.length()
	var face: float = c.y - half.y + d * TILT
	for y: int in range(
		maxi(0, roundi(c.y - half.y - d * TILT)), mini(_size, roundi(face + half.y * 2.0))
	):
		for x: int in range(maxi(0, roundi(c.x - a)), mini(_size, roundi(c.x + a))):
			var tone: int = steps - 1 if y + 0.5 < face else maxi(0, steps - 2)
			if y + 0.5 >= face and x + 1.5 > c.x + a:
				tone = maxi(0, tone - 1)
			_plot(x, y, c.z + d, id, tone)


## Pixels (rows of palette letters, "." = nothing) centered on `at`, laid on
## what is there (up to `over` px in front of it). Only drawn in `views`.
func stamp(rows: Array[String], at: Vector3, views: Array[int], over: float = 4.0) -> void:
	if view not in views:
		return
	var c: Vector3 = _project(at)
	var corner: Vector2i = Vector2i(
		roundi(c.x - rows[0].length() / 2.0), roundi(c.y - rows.size() / 2.0)
	)
	for y: int in rows.size():
		for x: int in rows[y].length():
			if rows[y][x] == ".":
				continue
			var spot: Vector2i = corner + Vector2i(x, y)
			if not Rect2i(0, 0, _size, _size).has_point(spot):
				continue
			var i: int = spot.y * _size + spot.x
			if _depth[i] > c.z + over:
				continue
			_depth[i] = maxf(_depth[i], c.z)
			_ramp[i] = _ramp_id(rows[y][x])
			_tone[i] = 0


## A flat round pool on the ground, under everything else there.
func disc(radius: Vector2, ramp: String) -> void:
	radius *= grow
	var c: Vector3 = _project(Vector3.ZERO)
	var a: float = radius.y if view == SIDE else radius.x
	var b: float = (radius.x if view == SIDE else radius.y) * 0.42
	var id: int = _ramp_id(ramp)
	for y: int in range(floori(c.y - b), ceili(c.y + b) + 1):
		for x: int in range(floori(c.x - a), ceili(c.x + a) + 1):
			var off: float = Vector2((x + 0.5 - c.x) / a, (y + 0.5 - c.y) / b).length()
			if off < 1.0:
				_plot(x, y, -90.0, id, int((1.0 - off) * ramp.length()))


## One pixel of light in the air (sparks), hidden behind what is in front.
func spark(at: Vector3, key: String, tall: int = 1) -> void:
	var c: Vector3 = _project(at)
	for i: int in tall:
		_plot(floori(c.x), floori(c.y) - i, c.z, _ramp_id(key), 0)


## The frame, without the outline.
func image() -> Image:
	var out: Image = Image.create_empty(_size, _size, false, Image.FORMAT_RGBA8)
	for y: int in _size:
		for x: int in _size:
			var i: int = y * _size + x
			if _depth[i] == FAR:
				continue
			var ramp: PackedColorArray = _ramps[_ramp[i]]
			var tone: int = _tone[i]
			if ramp.size() > 1 and _is_behind(x, y, _depth[i]):
				tone = 0
			out.set_pixel(x, y, ramp[tone])
	return out


func _is_behind(x: int, y: int, depth: float) -> bool:
	var i: int = y * _size + x
	return (
		(x > 0 and _depth[i - 1] > depth + EDGE)
		or (x < _size - 1 and _depth[i + 1] > depth + EDGE)
		or (y > 0 and _depth[i - _size] > depth + EDGE)
		or (y < _size - 1 and _depth[i + _size] > depth + EDGE * 1.5)
	)


## Screen x, y and closeness (z) of a point of the boss.
func _project(p: Vector3) -> Vector3:
	p *= grow
	var high: float = p.y / 40.0
	p += Vector3(sway * high, bob * clampf(p.y / 14.0, 0.0, 1.0), lean * high) + shift
	var across: float = p.x
	var close: float = p.z
	if view == BACK:
		across = -p.x
		close = -p.z
	elif view == SIDE:
		across = p.z * cos(turn) + p.x * sin(turn)
		close = p.z * sin(turn) - p.x * cos(turn)
	return Vector3(_foot.x + across, _foot.y - p.y + close * TILT, close)


## How wide and how deep something with half sizes `r` is on screen.
func _seen(r: Vector3) -> Vector2:
	if view != SIDE:
		return Vector2(r.x, r.z)
	var across: Vector2 = Vector2(r.z * cos(turn), r.x * sin(turn))
	var close: Vector2 = Vector2(r.x * cos(turn), r.z * sin(turn))
	return Vector2(across.length(), close.length())


func _light(normal: Vector3, steps: int) -> int:
	var light: float = normal.normalized().dot(LIGHT) * 0.62 + 0.42
	return clampi(int(light * steps), 0, steps - 1)


func _plot(x: int, y: int, depth: float, ramp: int, tone: int) -> void:
	if x < 0 or y < 0 or x >= _size or y >= _size:
		return
	var i: int = y * _size + x
	if depth > _depth[i]:
		_depth[i] = depth
		_ramp[i] = ramp
		_tone[i] = tone


func _ramp_id(ramp: String) -> int:
	if not _ramp_ids.has(ramp):
		var colors: PackedColorArray = PackedColorArray()
		for key: String in ramp:
			colors.append(PuppetRenderer.palette_color(key))
		_ramp_ids[ramp] = _ramps.size()
		_ramps.append(colors)
	return _ramp_ids[ramp]
