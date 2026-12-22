class_name PuppetRenderer
extends RefCounted
## Draws a puppet (PuppetParts) into pixels: each pixel gets a 3D normal from
## its shape, is lit from the top-left, and the light is cut into 3 flat tones
## of a palette ramp (no blending), with a 1 px dark outline, so characters are
## plain pixel art (Archvale / Vagante feel). Parts are designed in a 32×48
## space (DESIGN) and drawn natively at SCALE into W×H frames (~18 px tall).
## A sheet is one row of FRAMES: 0-1 idle, 2-5 walk, 6-7 attack.
## Used at runtime (the player's look follows their gear) and by
## tools/build_art.gd (portraits, townsfolk, armor icons). No autoloads here.

const PALETTE_PATH: String = "res://assets/_source/palette.gpl"
## The space PuppetParts are designed in.
const DESIGN: Vector2i = Vector2i(32, 48)
## A frame: the design drawn at SCALE, moved by SHIFT (feet on row FOOT).
const W: int = 20
const H: int = 24
const SCALE: float = 0.42
const SHIFT: Vector2 = Vector2(3.3, 3.0)
const FOOT: int = 22
const FRAMES: int = 8
const LIGHT: Vector3 = Vector3(-0.45, -0.65, 0.62)
## Characters face right in their sheet (flipped to face left), so they are lit
## from the front: a lit face and a shaded back of the head read as "facing".
const HERO_LIGHT: Vector3 = Vector3(0.45, -0.65, 0.62)
## Chibi legs: hips drop this far (design px) toward the feet, and everything
## above them drops with them, so the feet stay on FOOT.
const LEG_CUT: float = 3.0
const FEET_Y: float = 43.5
const BANDS: int = 3
const AMBIENT: float = 0.42
## Inner contour lines between parts: off for characters (they muddy small
## sprites), on for props (a tree's leaf clumps).
const CONTOUR: float = 0.0
const PROP_CONTOUR: float = 0.5
const OUTLINE_MIX: float = 0.12
## Smallest eye (frame px) so faces survive the small scale.
const MIN_EYE: Vector2 = Vector2(0.55, 0.95)
## Rendered sheets kept for reuse (key: look); cleared past this size.
const CACHE_LIMIT: int = 32

## Per frame: tag -> [offset (px), angle (radians; limbs swing about their
## first point, positive = toward the back)].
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
		"body": [Vector2(-0.5, 0), 0.0],
		"head": [Vector2(-1, 0), 0.0],
		"arm_f": [Vector2(-0.5, 0), 0.7],
		"arm_b": [Vector2(-0.5, 0), -0.2],
		"leg_b": [Vector2.ZERO, 0.2],
	},
	{
		"body": [Vector2(1, 0), 0.0],
		"head": [Vector2(1.5, 0.5), 0.0],
		"arm_f": [Vector2(2, -0.5), -1.15],
		"arm_b": [Vector2(1, 0), -0.25],
		"leg_f": [Vector2(1, 0), -0.35],
		"leg_b": [Vector2.ZERO, 0.3],
	},
]

static var _palette: Dictionary[String, Color] = {}
static var _cache: Dictionary[String, ImageTexture] = {}

var _light: Vector3 = LIGHT.normalized()
var _contour: float = CONTOUR
var _half: Vector3 = (LIGHT.normalized() + Vector3(0, 0, 1)).normalized()
var _size: Vector2i = Vector2i(W, H)
var _color: PackedColorArray = PackedColorArray()
var _normal: PackedVector3Array = PackedVector3Array()
var _id: PackedInt32Array = PackedInt32Array()


## The animated sheet (FRAMES × W×H) for `body` wearing `looks`, cached.
static func texture_for(body: Appearance, looks: Array[StringName]) -> ImageTexture:
	var key: String = body.key() + "|" + ",".join(looks)
	if _cache.has(key):
		return _cache[key]
	if _cache.size() >= CACHE_LIMIT:
		_cache.clear()
	var sheet: Image = PuppetRenderer.new().sheet(PuppetParts.assemble(body, looks))
	var texture: ImageTexture = ImageTexture.create_from_image(sheet)
	_cache[key] = texture
	return texture


static func palette_color(key: String) -> Color:
	if _palette.is_empty():
		var text: String = FileAccess.get_file_as_string(PALETTE_PATH)
		for line: String in text.split("\n"):
			var words: PackedStringArray = line.replace("\t", " ").split(" ", false)
			if words.size() >= 4 and words[0].is_valid_int():
				_palette[words[3]] = Color8(int(words[0]), int(words[1]), int(words[2]))
	return _palette.get(key, Color.MAGENTA)


## 1 px outline around every shape in `rect` of `image`: each empty pixel next
## to a filled one takes a dark shade of that neighbour's color.
static func outline(image: Image, rect: Rect2i) -> void:
	var filled: Array[bool] = []
	filled.resize(rect.size.x * rect.size.y)
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			filled[y * rect.size.x + x] = image.get_pixelv(rect.position + Vector2i(x, y)).a > 0.5
	var dark: Color = palette_color("k")
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			if filled[y * rect.size.x + x]:
				continue
			for d: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
				var n: Vector2i = Vector2i(x, y) + d
				if n.x < 0 or n.y < 0 or n.x >= rect.size.x or n.y >= rect.size.y:
					continue
				if filled[n.y * rect.size.x + n.x]:
					var touched: Color = image.get_pixelv(rect.position + n)
					image.set_pixelv(
						rect.position + Vector2i(x, y), dark.lerp(touched, OUTLINE_MIX)
					)
					break


## All FRAMES poses side by side.
func sheet(parts: Array[Dictionary]) -> Image:
	var out: Image = Image.create_empty(W * FRAMES, H, false, Image.FORMAT_RGBA8)
	for frame: int in FRAMES:
		out.blit_rect(render(parts, POSES[frame]), Rect2i(0, 0, W, H), Vector2i(frame * W, 0))
	return out


## One pose as a W×H frame with a 1 px outline. Pose offsets count in frame
## pixels (a 1 px bob stays 1 px at any SCALE).
## Characters get chibi legs and the HERO_LIGHT.
func render(parts: Array[Dictionary], pose: Dictionary) -> Image:
	var moved: Dictionary = {}
	for tag: String in pose:
		moved[tag] = [(pose[tag][0] as Vector2) / SCALE, pose[tag][1]]
	_set_light(HERO_LIGHT)
	var image: Image = _draw(chibi(parts), moved, SCALE, Vector2i(W, H), 1, &"", SHIFT)
	_set_light(LIGHT)
	return image


## `parts` with short legs: leg tops (hips) drop by LEG_CUT and every other
## part drops with them (never below the feet). Returns copies.
static func chibi(parts: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for part: Dictionary in parts:
		var copy: Dictionary = part.duplicate()
		if String(part.get("tag", "")).begins_with("leg"):
			copy.a = (part.a as Vector2) + Vector2(0, LEG_CUT)
		else:
			for key: String in ["c", "a", "b", "top", "bottom"]:
				if copy.has(key):
					copy[key] = _dropped(copy[key])
			if copy.has("rect"):
				var rect: Rect2 = copy.rect
				copy.rect = Rect2(_dropped(rect.position), rect.size)
		out.append(copy)
	return out


static func _dropped(point: Vector2) -> Vector2:
	return Vector2(point.x, minf(point.y + LEG_CUT, maxf(point.y, FEET_Y)))


func _set_light(light: Vector3) -> void:
	_light = light.normalized()
	_half = (_light + Vector3(0, 0, 1)).normalized()


## Still shapes (a tree, a bush) drawn with the same shading on a `size`
## canvas, with `passes` px of outline. Used by the art builder for props.
func prop(parts: Array[Dictionary], size: Vector2i, passes: int = 1) -> Image:
	_contour = PROP_CONTOUR
	var image: Image = _draw(parts, {}, 1.0, size, passes)
	_contour = CONTOUR
	return image


## A 16×16 item icon for look `id`: a default body wearing it is drawn, then
## only the look's own pixels are kept (so a hood keeps its face opening),
## scaled to fill the icon, with a 1 px outline.
func icon(id: StringName) -> Image:
	var parts: Array[Dictionary] = PuppetParts.assemble(Appearance.new(), [id])
	if GearLooks.find(id).get("icon_alone", false):
		parts = parts.filter(func(part: Dictionary) -> bool: return part.get("look", &"") == id)
	var out: Image = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	var full: Image = _draw(parts, {}, 1.0, DESIGN, 0, id)
	var used: Rect2i = full.get_used_rect()
	if used.size == Vector2i.ZERO:
		return out
	var scale: float = minf(1.0, 14.0 / maxf(used.size.x, used.size.y))
	var size: Vector2i = Vector2i(ceili(DESIGN.x * scale), ceili(DESIGN.y * scale))
	var drawn: Image = _draw(parts, {}, scale, size, 1, id)
	used = drawn.get_used_rect()
	var crop: Vector2i = used.size.min(Vector2i(16, 16))
	out.blit_rect(drawn, Rect2i(used.position, crop), (Vector2i(16, 16) - crop) / 2)
	return out


## Draws `parts`; with `only` set, keeps just the pixels of that look's parts.
func _draw(
	parts: Array[Dictionary],
	pose: Dictionary,
	scale: float,
	size: Vector2i,
	passes: int,
	only: StringName = &"",
	shift: Vector2 = Vector2.ZERO
) -> Image:
	_size = size
	var count: int = size.x * size.y
	_color = PackedColorArray()
	_color.resize(count)
	_color.fill(Color(0, 0, 0, 0))
	_normal = PackedVector3Array()
	_normal.resize(count)
	_id = PackedInt32Array()
	_id.resize(count)
	_id.fill(-1)
	var names: Dictionary[String, int] = {}
	for index: int in parts.size():
		var part: Dictionary = _scaled(_posed(parts[index], pose), scale, shift)
		_paint(part, index, names)
		var part_name: String = part.get("name", "")
		if part_name != "":
			names[part_name] = index
	_contours(parts)
	var image: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for i: int in count:
		if only != &"":
			var owner: int = _id[i]
			if (
				owner < 0
				or parts[owner].get("look", &"") != only
				or parts[owner].get("window", false)
			):
				continue
		image.set_pixel(i % size.x, i / size.x, _color[i])
	for i: int in passes:
		outline(image, Rect2i(Vector2i.ZERO, size))
	return image


## A copy of `part` moved/rotated by the pose of its tag.
func _posed(part: Dictionary, pose: Dictionary) -> Dictionary:
	var entry: Array = pose.get(part.get("tag", ""), [])
	if entry.is_empty():
		return part
	var offset: Vector2 = entry[0]
	var out: Dictionary = part.duplicate()
	for key: String in ["c", "a", "top", "bottom"]:
		if out.has(key):
			out[key] = (out[key] as Vector2) + offset
	if out.has("rect"):
		out.rect = Rect2((out.rect as Rect2).position + offset, (out.rect as Rect2).size)
	if out.has("b"):
		var a: Vector2 = part.a
		out.b = a + ((part.b as Vector2) - a).rotated(entry[1]) + offset
	return out


func _scaled(part: Dictionary, scale: float, shift: Vector2 = Vector2.ZERO) -> Dictionary:
	if is_equal_approx(scale, 1.0) and shift == Vector2.ZERO:
		return part
	var out: Dictionary = part.duplicate()
	for key: String in ["c", "a", "b", "top", "bottom"]:
		if out.has(key):
			out[key] = (out[key] as Vector2) * scale + shift
	if out.has("r"):
		out.r = (out.r as Vector2) * scale
		if out.shape == "eye":
			out.r = (out.r as Vector2).max(MIN_EYE)
	for key: String in ["r0", "r1", "top_hw", "bottom_hw", "bulge"]:
		if out.has(key):
			out[key] = float(out[key]) * scale
	if out.has("rect"):
		out.rect = Rect2(
			(out.rect as Rect2).position * scale + shift, (out.rect as Rect2).size * scale
		)
	return out


func _paint(part: Dictionary, index: int, names: Dictionary[String, int]) -> void:
	var clip: Array[int] = []
	for target: String in part.get("clip", []):
		if names.has(target):
			clip.append(names[target])
	if part.has("clip") and clip.is_empty():
		return  # nothing to draw on (e.g. a helm's face window in an icon)
	var box: Rect2i = _bounds(part)
	for y: int in range(box.position.y, box.end.y):
		for x: int in range(box.position.x, box.end.x):
			var i: int = y * _size.x + x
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


## Pixel box that can contain the part, clamped to the image.
func _bounds(part: Dictionary) -> Rect2i:
	var box: Rect2
	match part.shape:
		"ball", "eye":
			box = Rect2((part.c as Vector2) - (part.r as Vector2), (part.r as Vector2) * 2.0)
		"limb":
			var r: float = maxf(part.r0, part.r1)
			box = Rect2(part.a, Vector2.ZERO).expand(part.b).grow(r)
		"cone":
			var w: float = maxf(part.top_hw, part.bottom_hw)
			box = Rect2(part.top, Vector2.ZERO).expand(part.bottom).grow_individual(
				w, 0, w, part.bulge
			)
		_:
			box = part.rect
	var low: Vector2i = Vector2i(floori(box.position.x), floori(box.position.y)).max(Vector2i.ZERO)
	var high: Vector2i = Vector2i(ceili(box.end.x), ceili(box.end.y)).min(_size)
	return Rect2i(low, (high - low).max(Vector2i.ZERO))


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
	var ab: Vector2 = (part.b as Vector2) - a
	var raw: float = (p - a).dot(ab) / maxf(ab.length_squared(), 0.001)
	if raw < part.get("from", -INF):
		return Vector3.ZERO
	var t: float = clampf(raw, 0.0, 1.0)
	var r: float = lerpf(part.r0, part.r1, t)
	if r <= 0.01:
		return Vector3.ZERO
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
	if t < 0.0:
		return Vector3.ZERO
	var center: float = lerpf(top.x, bottom.x, minf(t, 1.0))
	var half: float = lerpf(part.top_hw, part.bottom_hw, minf(t, 1.0))
	if half <= 0.01:
		return Vector3.ZERO
	var u: float = (p.x - center) / half
	if absf(u) > 1.0:
		return Vector3.ZERO
	# Round hem: the bottom edge bulges down in the middle.
	if p.y > bottom.y + float(part.get("bulge", 0.0)) * (1.0 - u * u):
		return Vector3.ZERO
	return Vector3(u, -0.25, sqrt(maxf(0.0, 1.0 - u * u))).normalized()


func _shade(part: Dictionary, n: Vector3, p: Vector2) -> Color:
	var ramp: String = part.ramp
	if part.shape == "eye":
		var glint: Vector2 = (
			(part.c as Vector2) + (part.r as Vector2) * Vector2(0.3 * signf(_light.x), -0.45)
		)
		if (
			(part.r as Vector2).x >= 1.0
			and p.distance_to(glint) < 0.9 * (part.r as Vector2).x / 1.5
		):
			return palette_color("w")
		return palette_color(ramp[0])
	if part.get("flat", false):
		return palette_color(ramp[0])
	var light: float = AMBIENT + (1.0 - AMBIENT) * maxf(0.0, n.dot(_light))
	light = roundf(light * (BANDS - 1)) / (BANDS - 1)
	var color: Color = _ramp_color(ramp, light)
	if part.get("gloss", false) and n.dot(_half) > 0.95:
		color = color.lerp(Color.WHITE, 0.6)
	return color


## `value` (0..1) along the ramp's colors, blended between neighbours.
func _ramp_color(ramp: String, value: float) -> Color:
	if ramp.length() == 1:
		return palette_color(ramp)
	var scaled: float = clampf(value, 0.0, 1.0) * (ramp.length() - 1)
	# Flat pixel-art tones: the nearest ramp color, no blending.
	return palette_color(ramp[mini(roundi(scaled), ramp.length() - 1)])


## A soft dark line on a part where a part drawn in front of it begins.
func _contours(parts: Array[Dictionary]) -> void:
	if _contour <= 0.0:
		return
	var lined: PackedColorArray = _color.duplicate()
	var dark: Color = palette_color("k")
	for y: int in _size.y:
		for x: int in _size.x:
			var i: int = y * _size.x + x
			var mine: int = _id[i]
			if mine < 0 or not parts[mine].get("seam", true):
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx < 0 or ny < 0 or nx >= _size.x or ny >= _size.y:
					continue
				var other: int = _id[ny * _size.x + nx]
				if (
					other > mine
					and parts[other].get("seam", true)
					and parts[other].shape != "decal"
				):
					lined[i] = _color[i].lerp(dark, _contour)
					break
	_color = lined
