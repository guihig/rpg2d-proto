class_name HeroSheet
extends RefCounted
## Draws a character (an Appearance wearing GearLooks) into an animated sheet:
## one row, FRAMES columns, HeroMotion.FRAMES for each view in HeroPieces order
## (front, back, side). Hand-drawn HeroPieces are placed by the HeroMotion
## poses; arms and legs are drawn as short strokes, so any sleeve, trousers or
## boots animate. A 1 px outline in a dark shade of each color goes around it.
## Used at runtime (the look follows the gear) and by tools/build_art.gd for
## the townsfolk and portraits. No autoloads here.

const W: int = 24
const H: int = 24
## Row of the frame the feet stand on (the outline under the soles).
const FOOT: int = 22
const VIEWS: int = 3
const FRAMES: int = HeroMotion.FRAMES * VIEWS
## Sheets kept for reuse (key: look); cleared past this size.
const CACHE_LIMIT: int = 32
const OUTLINE_BRIGHTNESS: float = 0.3

const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE
const SKIN: String = PuppetParts.SKIN
const HAIR: String = PuppetParts.HAIR

## Draw order for each view, back to front. arm_* and leg_* are strokes.
const ORDER: Array[Array] = [
	[
		"cloak",
		"hairback",
		"leg_l",
		"leg_r",
		"torso",
		"arm_l",
		"arm_r",
		"shoulders",
		"mantle",
		"prop",
		"head",
		"eyes",
		"hair",
		"face",
		"circlet",
		"head_gear"
	],
	[
		"prop",
		"arm_l",
		"arm_r",
		"leg_l",
		"leg_r",
		"torso",
		"shoulders",
		"cloak",
		"mantle",
		"head",
		"hairback",
		"hair",
		"circlet",
		"head_gear"
	],
	[
		"arm_l",
		"leg_l",
		"leg_r",
		"torso",
		"cloak",
		"mantle",
		"arm_r",
		"shoulders",
		"prop",
		"hairback",
		"head",
		"eyes",
		"hair",
		"face",
		"circlet",
		"head_gear"
	],
]
## Parts that move with the head, and parts whose loose end sways.
const ON_HEAD: Array[String] = ["hairback", "head", "hair", "face", "circlet", "head_gear"]
const LOOSE: Array[String] = ["cloak", "hairback"]
## Rest places (left column, top row) for each view: shoulder, hip, sole.
const SHOULDER_R: Array[Vector2i] = [Vector2i(6, 16), Vector2i(16, 16), Vector2i(11, 16)]
const SHOULDER_L: Array[Vector2i] = [Vector2i(16, 16), Vector2i(6, 16), Vector2i(13, 16)]
const HIP_R: Array[Vector2i] = [Vector2i(9, 18), Vector2i(13, 18), Vector2i(10, 18)]
const HIP_L: Array[Vector2i] = [Vector2i(13, 18), Vector2i(9, 18), Vector2i(12, 18)]
const SOLE_ROW: int = 21
const ARM_LENGTH: int = 2
const EYE_ROW: int = 12
const EYES_X: Array[Array] = [[9, 14], [], [14]]

static var _cache: Dictionary[String, ImageTexture] = {}

var _body: Appearance
var _looks: Array[StringName] = []
var _sleeve: String = PuppetParts.BASE_SHIRT
var _legs: String = PuppetParts.BASE_PANTS
var _boots: String = ""
var _hides_hair: bool = false
var _flat_hair: bool = false


## The sheet for `body` wearing `looks`, cached.
static func texture_for(body: Appearance, looks: Array[StringName]) -> ImageTexture:
	var key: String = body.key() + "|" + ",".join(looks)
	if not _cache.has(key):
		if _cache.size() >= CACHE_LIMIT:
			_cache.clear()
		_cache[key] = ImageTexture.create_from_image(HeroSheet.create(body, looks).sheet())
	return _cache[key]


static func create(body: Appearance, looks: Array[StringName]) -> HeroSheet:
	var hero: HeroSheet = HeroSheet.new()
	hero._body = body
	hero._looks = looks
	for id: StringName in looks:
		var look: Dictionary = GearLooks.find(id)
		hero._sleeve = look.get("sleeve", hero._sleeve)
		hero._legs = look.get("legs", hero._legs)
		hero._boots = look.get("boots", hero._boots)
		hero._hides_hair = hero._hides_hair or look.get("hides_hair", false)
		hero._flat_hair = hero._flat_hair or look.get("flat_hair", false)
	hero._sleeve = hero._ramp(hero._sleeve)
	return hero


## Every frame of every view side by side.
func sheet() -> Image:
	var fill: Image = Image.create_empty(W * FRAMES, H, false, Image.FORMAT_RGBA8)
	for view: int in VIEWS:
		var poses: Array[HeroMotion.Pose] = HeroMotion.poses(view)
		for i: int in poses.size():
			var x: int = (view * HeroMotion.FRAMES + i) * W
			fill.blit_rect(frame(view, poses[i]), Rect2i(0, 0, W, H), Vector2i(x, 0))
	return _outlined(fill)


## One pose without its outline.
func frame(view: int, pose: HeroMotion.Pose) -> Image:
	var image: Image = Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for part: String in ORDER[view]:
		match part:
			"arm_r":
				_arm(image, view, SHOULDER_R[view] + pose.body, pose.hand_right, true)
			"arm_l":
				_arm(image, view, SHOULDER_L[view] + pose.body, pose.hand_left, false)
			"leg_r":
				_leg(image, view, HIP_R[view], pose.foot_right, true)
			"leg_l":
				_leg(image, view, HIP_L[view], pose.foot_left, false)
			"eyes":
				_eyes(image, view, pose)
			_:
				_pieces(image, part, view, pose)
	# Hems that dip below the soles when the body crouches are in the ground.
	image.fill_rect(Rect2i(0, FOOT, W, H - FOOT), Color(0, 0, 0, 0))
	return image if pose.turns == 0 else _turned(image, pose.turns)


# --- Pieces ---------------------------------------------------------------------------


func _pieces(image: Image, part: String, view: int, pose: HeroMotion.Pose) -> void:
	var offset: Vector2i = pose.head if part in ON_HEAD else pose.body
	var sway: int = pose.sway if part in LOOSE else 0
	for piece: String in _names(part):
		if not HeroPieces.has(piece, view):
			continue
		var ramp: String = _ramp(HeroPieces.tint_of(piece, view))
		var source: Image = HeroPieces.image_of(piece, view, ramp)
		var at: Vector2i = HeroPieces.position_of(piece, view) + offset
		_blend_swaying(image, source, at, sway)


## The piece names that fill `part` for this character.
func _names(part: String) -> Array[String]:
	var out: Array[String] = []
	match part:
		"head":
			out.append("head")
		"hair", "hairback":
			if not _hides_hair:
				var style: String = Appearance.HAIR_STYLES[_body.hair_style]
				if _flat_hair and style == "Spiky":
					style = "Short"
				out.append("%s.%s" % [part, style])
		"face":
			out.append("face." + Appearance.FACES[_body.face])
		_:
			for id: StringName in _looks:
				var piece: String = "%s.%s" % [part, id]
				if HeroPieces.has(piece, FRONT) or HeroPieces.has(piece, BACK):
					out.append(piece)
			if part == "torso" and out.is_empty():
				out.append("torso.shirt")
	return out


func _ramp(name: String) -> String:
	match name:
		SKIN:
			return Appearance.SKINS[_body.skin]
		HAIR:
			return Appearance.HAIR_COLORS[_body.hair_color]
	return name


## Blends `source` at `at`, its rows pushed sideways up to `sway` px at the end.
static func _blend_swaying(image: Image, source: Image, at: Vector2i, sway: int) -> void:
	var size: Vector2i = source.get_size()
	if sway == 0 or size.y < 2:
		image.blend_rect(source, Rect2i(Vector2i.ZERO, size), at)
		return
	for y: int in size.y:
		var push: int = roundi(float(sway) * y / (size.y - 1))
		image.blend_rect(source, Rect2i(0, y, size.x, 1), at + Vector2i(push, y))


func _eyes(image: Image, view: int, pose: HeroMotion.Pose) -> void:
	for x: int in EYES_X[view]:
		var at: Vector2i = Vector2i(x, EYE_ROW) + pose.head
		if pose.eyes_closed:
			var lid: Color = HeroPieces.tone(_ramp(SKIN), 1)
			image.fill_rect(Rect2i(at + Vector2i(0, 1), Vector2i(1, 1)), lid)
			continue
		image.fill_rect(Rect2i(at, Vector2i(1, 2)), PuppetRenderer.palette_color("k"))
		var iris: Color = PuppetRenderer.palette_color(Appearance.EYES[_body.eyes])
		image.fill_rect(Rect2i(at + Vector2i(0, 1), Vector2i(1, 1)), iris)


# --- Limbs ----------------------------------------------------------------------------


## Sleeve and hand: a 2 px stroke from the shoulder to the hand.
func _arm(image: Image, view: int, shoulder: Vector2i, reach: Vector2i, right: bool) -> void:
	var hand: Vector2i = shoulder + Vector2i(0, ARM_LENGTH) + reach
	var far: bool = view == SIDE and not right
	var light: Color = HeroPieces.tone(_sleeve, 1 if far else 3)
	var dark: Color = HeroPieces.tone(_sleeve, 1 if far else 2)
	var length: int = maxi(absi(hand.x - shoulder.x), absi(hand.y - shoulder.y))
	for i: int in length:
		var at: Vector2i = Vector2i(Vector2(shoulder).lerp(hand, float(i) / length).round())
		image.fill_rect(Rect2i(at, Vector2i(2, 1)), light)
		image.fill_rect(Rect2i(at + Vector2i.DOWN, Vector2i(2, 1)), dark)
	var skin: Color = HeroPieces.tone(_ramp(SKIN), 2 if far else 3)
	# Hanging hands show one row, reaching ones the whole fist.
	var fist: int = 1 if absi(reach.x) <= 2 and reach.y > -3 else 2
	image.fill_rect(Rect2i(hand, Vector2i(2, fist)), skin)


## Trouser leg and boot. From the side the boot has a toe pointing ahead.
func _leg(image: Image, view: int, hip: Vector2i, step: Vector2i, right: bool) -> void:
	var far: bool = view == SIDE and not right
	var sole: Vector2i = Vector2i(hip.x + step.x, SOLE_ROW + step.y)
	var cloth: Color = HeroPieces.tone(_legs, 1 if far else 2)
	for y: int in range(hip.y, sole.y):
		var t: float = float(y - hip.y) / maxi(1, sole.y - hip.y)
		image.fill_rect(Rect2i(hip.x + roundi(step.x * t), y, 2, 1), cloth)
	var boot: String = _boots if _boots != "" else _ramp(SKIN)
	var toe: int = 1 if view == SIDE else 0
	image.fill_rect(Rect2i(sole, Vector2i(2 + toe, 1)), HeroPieces.tone(boot, 1 if far else 2))
	if _boots != "" and step.y > -2:
		var shaft: Color = HeroPieces.tone(boot, 2 if far else 3)
		image.fill_rect(Rect2i(sole + Vector2i.UP, Vector2i(2, 1)), shaft)


# --- Whole frame ------------------------------------------------------------------------


## The drawing turned clockwise by quarters, standing on the same ground.
static func _turned(image: Image, turns: int) -> Image:
	var turned: Image = image.get_region(image.get_used_rect())
	for i: int in turns:
		turned.rotate_90(CLOCKWISE)
	var size: Vector2i = turned.get_size()
	var out: Image = Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	out.blit_rect(
		turned, Rect2i(Vector2i.ZERO, size), Vector2i((W - size.x) / 2, SOLE_ROW + 1 - size.y)
	)
	return out


## `fill` over a dark copy of itself moved 1 px each way. Whole-image calls,
## so a sheet of 75 frames costs no more than a few; frames need a 1 px margin.
static func _outlined(fill: Image) -> Image:
	var dark: Image = fill.duplicate()
	dark.adjust_bcs(OUTLINE_BRIGHTNESS, 1.0, 1.0)
	var out: Image = Image.create_empty(
		fill.get_width(), fill.get_height(), false, fill.get_format()
	)
	var area: Rect2i = Rect2i(Vector2i.ZERO, fill.get_size())
	for side: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		out.blend_rect(dark, area, side)
	out.blend_rect(fill, area, Vector2i.ZERO)
	return out
