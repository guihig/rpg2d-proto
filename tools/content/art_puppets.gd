extends RefCounted
## Heroes and townsfolk for tools/build_art.gd: assets/sprites/characters.png.
##
## Characters are "puppets" built from shapes (tools/content/puppet_designs.gd):
## balls (ellipsoids), limbs (tapered capsules), cones (robes, hats) and decals
## clipped onto other parts. Each pixel gets a 3D normal from its shape, is lit
## like a soft toy from the top-left, and the light is cut into a few bands
## along a palette ramp, so it stays clean like pixel art. Parts in front get a
## soft contour line, and the whole figure a thick dark outline.
##
## Drawn at 2× detail (W×H = 32×48) and shown at half scale in the game, so a
## character covers 16×24 world pixels but keeps fine detail.
## One row per character, FRAMES frames of W×H:
##   0-1 idle (breath) · 2-5 walk (stride, pass, stride, pass) · 6-7 attack
##   (wind-up, strike)
## FrameAnimator (src/core/components/frame_animator.gd) plays them.

const Designs = preload("res://tools/content/puppet_designs.gd")
const W: int = 32
const H: int = 48
const FRAMES: int = 8
const LIGHT: Vector3 = Vector3(-0.45, -0.65, 0.62)
const BANDS: int = 6
const AMBIENT: float = 0.42
const CONTOUR: float = 0.5
const OUTLINE_PASSES: int = 2

## Per frame: tag -> [offset (px), angle (radians, limbs swing about their
## first point; positive = toward the back)].
const POSES: Array[Dictionary] = [
	{},
	{
		"head": [Vector2(0, 1), 0.0],
		"arm_f": [Vector2(0, 0.5), 0.0],
		"arm_b": [Vector2(0, 0.5), 0.0]
	},
	{
		"arm_f": [Vector2.ZERO, 0.5],
		"arm_b": [Vector2.ZERO, -0.5],
		"leg_f": [Vector2.ZERO, -0.42],
		"leg_b": [Vector2.ZERO, 0.42],
	},
	{
		"body": [Vector2(0, -1), 0.0],
		"head": [Vector2(0, -1), 0.0],
		"arm_f": [Vector2(0, -1), 0.0],
		"arm_b": [Vector2(0, -1), 0.0],
		"leg_b": [Vector2(0, -2), 0.0],
	},
	{
		"arm_f": [Vector2.ZERO, -0.5],
		"arm_b": [Vector2.ZERO, 0.5],
		"leg_f": [Vector2.ZERO, 0.42],
		"leg_b": [Vector2.ZERO, -0.42],
	},
	{
		"body": [Vector2(0, -1), 0.0],
		"head": [Vector2(0, -1), 0.0],
		"arm_f": [Vector2(0, -1), 0.0],
		"arm_b": [Vector2(0, -1), 0.0],
		"leg_f": [Vector2(0, -2), 0.0],
	},
	{
		"body": [Vector2(-1, 0), 0.0],
		"head": [Vector2(-1.5, 0), 0.0],
		"arm_f": [Vector2(-1, 0), 1.1],
		"arm_b": [Vector2(-1, 0), -0.3],
		"leg_b": [Vector2.ZERO, 0.2],
	},
	{
		"body": [Vector2(1.5, 0), 0.0],
		"head": [Vector2(2.5, 0.5), 0.0],
		"arm_f": [Vector2(1.5, 0), -1.6],
		"arm_b": [Vector2(1, 0), 0.6],
		"leg_f": [Vector2(1, 0), -0.35],
		"leg_b": [Vector2.ZERO, 0.3],
	},
]

var _b: Object
var _light: Vector3 = LIGHT.normalized()
var _half: Vector3 = (LIGHT.normalized() + Vector3(0, 0, 1)).normalized()
# Frame buffers.
var _color: PackedColorArray = PackedColorArray()
var _normal: PackedVector3Array = PackedVector3Array()
var _id: PackedInt32Array = PackedInt32Array()


func _init(builder: Object) -> void:
	_b = builder


func build() -> Image:
	var designs: Array[Dictionary] = Designs.all()
	var sheet: Image = Image.create_empty(W * FRAMES, H * designs.size(), false, Image.FORMAT_RGBA8)
	for row: int in designs.size():
		var parts: Array = designs[row].parts
		for frame: int in FRAMES:
			var image: Image = _render(parts, POSES[frame])
			sheet.blit_rect(image, Rect2i(0, 0, W, H), Vector2i(frame * W, row * H))
	return sheet


## Rows in the sheet, by name (for checks and docs).
static func names() -> PackedStringArray:
	var out: PackedStringArray = []
	for design: Dictionary in Designs.all():
		out.append(design.name)
	return out


func _render(parts: Array, pose: Dictionary) -> Image:
	_color = PackedColorArray()
	_color.resize(W * H)
	_color.fill(Color(0, 0, 0, 0))
	_normal = PackedVector3Array()
	_normal.resize(W * H)
	_id = PackedInt32Array()
	_id.resize(W * H)
	_id.fill(-1)
	var names: Dictionary[String, int] = {}
	for index: int in parts.size():
		var part: Dictionary = parts[index]
		names[part.get("name", "")] = index
		_paint(_posed(part, pose), index, names)
	_contours(parts)
	var image: Image = Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for i: int in W * H:
		image.set_pixel(i % W, i / W, _color[i])
	for i: int in OUTLINE_PASSES:
		_b.call(&"outline", image, Rect2i(0, 0, W, H))
	return image


## A copy of `part` moved/rotated by the pose of its tag.
func _posed(part: Dictionary, pose: Dictionary) -> Dictionary:
	var entry: Array = pose.get(part.get("tag", ""), [])
	if entry.is_empty():
		return part
	var offset: Vector2 = entry[0]
	var angle: float = entry[1]
	var out: Dictionary = part.duplicate()
	for key: String in ["c", "a", "top", "bottom", "rect"]:
		if not out.has(key):
			continue
		if key == "rect":
			out.rect = Rect2((out.rect as Rect2).position + offset, (out.rect as Rect2).size)
		else:
			out[key] = (out[key] as Vector2) + offset
	if out.has("b"):
		var a: Vector2 = part.a
		out.b = a + ((part.b as Vector2) - a).rotated(angle) + offset
	return out


func _paint(part: Dictionary, index: int, names: Dictionary[String, int]) -> void:
	var clip: Array[int] = []
	for target: String in part.get("clip", []):
		if names.has(target):
			clip.append(names[target])
	for y: int in H:
		for x: int in W:
			var i: int = y * W + x
			if not clip.is_empty() and not _id[i] in clip:
				continue
			var p: Vector2 = Vector2(x + 0.5, y + 0.5)
			var n: Vector3 = _shape_normal(part, p)
			if n == Vector3.ZERO:
				continue
			if part.shape == "decal":
				n = _normal[i]
			_normal[i] = n
			_id[i] = index
			_color[i] = _shade(part, n, p)


## The surface normal at `p` if it is inside the part, else ZERO.
func _shape_normal(part: Dictionary, p: Vector2) -> Vector3:
	match part.shape:
		"ball", "eye":
			var d: Vector2 = (p - (part.c as Vector2)) / (part.r as Vector2)
			var dd: float = d.length_squared()
			if dd > 1.0:
				return Vector3.ZERO
			return Vector3(d.x, d.y, sqrt(1.0 - dd)).normalized()
		"limb":
			return _limb_normal(part, p)
		"cone":
			return _cone_normal(part, p)
		"decal":
			return Vector3(0, 0, 1) if (part.rect as Rect2).has_point(p) else Vector3.ZERO
	return Vector3.ZERO


func _limb_normal(part: Dictionary, p: Vector2) -> Vector3:
	var a: Vector2 = part.a
	var b: Vector2 = part.b
	var ab: Vector2 = b - a
	var t: float = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	var r: float = lerpf(part.r0, part.r1, t)
	var d: Vector2 = (p - (a + ab * t)) / r
	var dd: float = d.length_squared()
	if dd > 1.0:
		return Vector3.ZERO
	return Vector3(d.x, d.y, sqrt(1.0 - dd)).normalized()


## A rounded frustum standing upright: robes, tunics, hats.
func _cone_normal(part: Dictionary, p: Vector2) -> Vector3:
	var top: Vector2 = part.top
	var bottom: Vector2 = part.bottom
	var t: float = (p.y - top.y) / maxf(bottom.y - top.y, 0.001)
	var center: float = lerpf(top.x, bottom.x, clampf(t, 0.0, 1.0))
	var half: float = lerpf(part.top_hw, part.bottom_hw, clampf(t, 0.0, 1.0))
	if half <= 0.01:
		return Vector3.ZERO
	var u: float = (p.x - center) / half
	if absf(u) > 1.0 or t < 0.0:
		return Vector3.ZERO
	# Round hem: the bottom edge bulges down in the middle.
	var hem: float = bottom.y + part.get("bulge", 0.0) * (1.0 - u * u)
	if p.y > hem:
		return Vector3.ZERO
	return Vector3(u, -0.25, sqrt(maxf(0.0, 1.0 - u * u))).normalized()


func _shade(part: Dictionary, n: Vector3, p: Vector2) -> Color:
	var ramp: String = part.ramp
	if part.shape == "eye":
		if p.distance_to((part.c as Vector2) + (part.r as Vector2) * Vector2(-0.3, -0.45)) < 0.9:
			return _b.call(&"color", "w")
		return _b.call(&"color", ramp[0])
	if part.get("flat", false):
		return _b.call(&"color", ramp[0])
	var light: float = AMBIENT + (1.0 - AMBIENT) * maxf(0.0, n.dot(_light))
	light = roundf(light * (BANDS - 1)) / (BANDS - 1)
	var color: Color = _ramp_color(ramp, light)
	if part.get("gloss", false) and n.dot(_half) > 0.95:
		color = color.lerp(Color.WHITE, 0.6)
	return color


## `value` (0..1) along the ramp's colors, blended between neighbours.
func _ramp_color(ramp: String, value: float) -> Color:
	if ramp.length() == 1:
		return _b.call(&"color", ramp)
	var scaled: float = clampf(value, 0.0, 1.0) * (ramp.length() - 1)
	var low: int = mini(int(scaled), ramp.length() - 2)
	var low_color: Color = _b.call(&"color", ramp[low])
	return low_color.lerp(_b.call(&"color", ramp[low + 1]), scaled - low)


## A soft dark line on a part where a part drawn in front of it begins.
func _contours(parts: Array) -> void:
	var lined: PackedColorArray = _color.duplicate()
	for y: int in H:
		for x: int in W:
			var i: int = y * W + x
			var mine: int = _id[i]
			if mine < 0 or not parts[mine].get("seam", true):
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx < 0 or ny < 0 or nx >= W or ny >= H:
					continue
				var other: int = _id[ny * W + nx]
				if (
					other > mine
					and parts[other].get("seam", true)
					and parts[other].shape != "decal"
				):
					lined[i] = _color[i].lerp(_b.call(&"color", "k"), CONTOUR)
					break
	_color = lined
