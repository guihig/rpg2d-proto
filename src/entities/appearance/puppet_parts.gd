class_name PuppetParts
extends RefCounted
## Builds a character "puppet" (the parts list PuppetRenderer draws) from an
## Appearance (body: skin, hair, eyes, face) and the looks of the armor worn
## (GearLooks). Designed in a 32×48 space (PuppetRenderer draws it smaller),
## facing right in a 3/4 view.
##
## Part dictionaries (coordinates in frame pixels):
##   ball:  c, r                    ellipsoid
##   limb:  a, b, r0, r1 [, from]   capsule from a to b, radius r0 -> r1; with
##                                  `from` (0..1) only the part past that point
##   cone:  top, top_hw, bottom, bottom_hw, bulge   upright frustum (robes, hats)
##   decal: rect, clip              recolors the clipped parts inside rect
##   eye:   c, r                    flat eye with a white glint
## Every part has: tag (head, body, arm_f, arm_b, leg_f, leg_b, or "" = still),
## ramp (palette keys dark -> light, or SKIN / HAIR placeholders), layer (draw
## order, the L_* constants), and optionally name (for clip), clip, gloss,
## flat, seam=false (no contour lines), window (a skin opening; not on icons),
## look (set by assemble(): the GearLooks id the part comes from, for icons).

## Draw layers, back to front.
const L_CLOAK: int = 0
const L_HAIR_BACK: int = 5
const L_ARM_B: int = 10
const L_ARM_B_GEAR: int = 12
const L_LEGS: int = 20
const L_FEET: int = 22
const L_BODY: int = 30
const L_BODY_GEAR: int = 32
const L_ARM_F: int = 40
const L_ARM_F_GEAR: int = 42
const L_MANTLE: int = 44
const L_BEHIND_HEAD: int = 46
const L_HEAD: int = 50
const L_HAIR: int = 54
const L_HEAD_GEAR: int = 56
const L_FACE_WINDOW: int = 60
const L_MASK: int = 65
const L_EYES: int = 70
const L_FACE: int = 72
const L_TOP: int = 80

## Ramp placeholders, replaced by the Appearance's colors.
const SKIN: String = "SKIN"
const HAIR: String = "HAIR"
## What the body wears with nothing equipped: linen shirt and trousers.
const BASE_SHIRT: String = "890"
const BASE_PANTS: String = "78"
const HEAD_C: Vector2 = Vector2(16, 15.5)
const HEAD_R: Vector2 = Vector2(10.5, 9.5)


## The full, draw-ordered parts list for a body wearing `looks` (GearLooks ids).
static func assemble(body: Appearance, looks: Array[StringName]) -> Array[Dictionary]:
	var style: Dictionary = {
		"sleeve": BASE_SHIRT, "sleeve_width": 2.3, "legs": BASE_PANTS, "boots": "", "hair": true
	}
	# Which look styled the sleeves / legs / boots (so icons can find them).
	var source: Dictionary = {"sleeve": &"", "legs": &"", "boots": &""}
	var parts: Array[Dictionary] = []
	var has_body: bool = false
	for id: StringName in looks:
		var look: Dictionary = GearLooks.find(id)
		for key: String in ["sleeve", "sleeve_width", "legs", "boots"]:
			if look.has(key):
				style[key] = look[key]
				if source.has(key):
					source[key] = id
		if look.get("hides_hair", false):
			style.hair = false
		for part: Dictionary in look.get("parts", []):
			parts.append(_with(part.duplicate(), {"look": id}))
			has_body = has_body or part.get("name", "") == "body"
	for part: Dictionary in _limbs(style):
		var key: String = "sleeve" if part.tag.begins_with("arm") else "legs"
		if part.get("layer") == L_FEET:
			key = "boots"
		if part.ramp != SKIN:
			part.look = source[key]
		parts.append(part)
	if not has_body:
		parts.append(tunic(BASE_SHIRT))
	parts.append(head_part())
	if style.hair:
		parts.append_array(hair(body.hair_style))
	parts.append_array(eyes(Appearance.EYES[body.eyes]))
	parts.append_array(face(body.face))
	return _resolve(_sorted(parts), body)


# --- Part helpers (used by GearLooks too) -----------------------------------------


static func ball(
	tag: String, layer: int, c: Vector2, r: Vector2, ramp: String, extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "ball", "tag": tag, "layer": layer, "c": c, "r": r}
	part.ramp = ramp
	return _with(part, extra)


static func limb(
	tag: String,
	layer: int,
	ends: Array[Vector2],
	radii: Vector2,
	ramp: String,
	extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "limb", "tag": tag, "layer": layer, "a": ends[0], "b": ends[1]}
	part.merge({"r0": radii.x, "r1": radii.y, "ramp": ramp})
	return _with(part, extra)


## Upright frustum: `top`/`bottom` centers with half widths `widths` (x top,
## y bottom); `bulge` rounds the hem.
static func cone(
	tag: String,
	layer: int,
	ends: Array[Vector2],
	widths: Vector2,
	ramp: String,
	bulge: float = 0.0,
	extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "cone", "tag": tag, "layer": layer, "top": ends[0]}
	part.merge({"bottom": ends[1], "top_hw": widths.x, "bottom_hw": widths.y, "bulge": bulge})
	part.ramp = ramp
	return _with(part, extra)


static func decal(
	tag: String, layer: int, rect: Rect2, ramp: String, clip: Array, extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "decal", "tag": tag, "layer": layer, "rect": rect}
	part.merge({"ramp": ramp, "clip": clip})
	return _with(part, extra)


static func tunic(ramp: String, bottom_y: float = 38.0, width: float = 7.0) -> Dictionary:
	return cone(
		"body",
		L_BODY,
		[Vector2(16, 24), Vector2(16, bottom_y)],
		Vector2(5, width),
		ramp,
		1.0,
		{"name": "body"}
	)


static func robe(ramp: String, width: float = 9.5) -> Dictionary:
	return cone(
		"body",
		L_BODY,
		[Vector2(16, 24), Vector2(16, 40.5)],
		Vector2(5.5, width),
		ramp,
		1.5,
		{"name": "body"}
	)


## A skin opening in a hood or helm, so the face shows.
static func face_window(c: Vector2, r: Vector2, clip: Array) -> Dictionary:
	return ball(
		"head",
		L_FACE_WINDOW,
		c,
		r,
		SKIN,
		{"name": "face", "clip": clip, "seam": false, "window": true}
	)


static func head_part() -> Dictionary:
	return ball("head", L_HEAD, HEAD_C, HEAD_R, SKIN, {"name": "head"})


## Big 3/4 eyes: the near one wider.
static func eyes(key: String, tall: float = 2.6) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for eye: Array in [
		[Vector2(14, 17), Vector2(1.3, tall)], [Vector2(20.5, 17), Vector2(1.7, tall)]
	]:
		out.append(
			{"shape": "eye", "tag": "head", "layer": L_EYES, "c": eye[0], "r": eye[1], "ramp": key}
		)
		out[-1].seam = false
	return out


static func hair(style: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if Appearance.HAIR_STYLES[style] == "Bald":
		return out
	out.append(ball("head", L_HAIR, Vector2(15.5, 10.5), Vector2(11, 6.2), HAIR, {"name": "hair"}))
	match Appearance.HAIR_STYLES[style]:
		"Short":
			out.append(ball("head", L_HAIR, Vector2(7.5, 15), Vector2(2.3, 4), HAIR))
		"Long":
			out.append(
				cone(
					"head",
					L_HAIR_BACK,
					[Vector2(14, 8), Vector2(13, 29)],
					Vector2(9, 9.5),
					HAIR,
					1.0
				)
			)
			out.append(ball("head", L_HAIR, Vector2(7, 17), Vector2(2.6, 6), HAIR))
		"Bun":
			out.append(ball("head", L_HAIR_BACK, Vector2(10, 5), Vector2(4, 3.8), HAIR))
		"Spiky":
			for spike: Array in [
				[Vector2(11, 7), Vector2(8, 1.5)], [Vector2(16, 6), Vector2(16, 0.8)]
			]:
				out.append(limb("head", L_HAIR, [spike[0], spike[1]], Vector2(2.8, 0.6), HAIR))
			out.append(
				limb("head", L_HAIR, [Vector2(21, 7), Vector2(24.5, 2)], Vector2(2.8, 0.6), HAIR)
			)
		"Ponytail":
			out.append(
				limb("head", L_HAIR_BACK, [Vector2(7, 9), Vector2(3, 21)], Vector2(3, 1.6), HAIR)
			)
	return out


static func face(style: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match Appearance.FACES[style]:
		"Blush":
			out.append(
				decal(
					"head", L_FACE, Rect2(21, 20.5, 3, 1.2), "q", ["head", "face"], {"flat": true}
				)
			)
		"Freckles":
			for at: Vector2 in [Vector2(19.5, 20.5), Vector2(21.5, 21), Vector2(23, 20.3)]:
				out.append(
					decal(
						"head",
						L_FACE,
						Rect2(at, Vector2.ONE),
						SKIN,
						["head", "face"],
						{"flat": true}
					)
				)
		"Moustache":
			out.append(ball("head", L_FACE, Vector2(20, 21.5), Vector2(4, 1.6), HAIR))
		"Beard":
			out.append(ball("head", L_FACE, Vector2(18.5, 22.5), Vector2(7, 5.5), HAIR))
			out.append(ball("head", L_FACE, Vector2(19.5, 19), Vector2(4, 1.4), HAIR))
	return out


# --- Body ----------------------------------------------------------------------------


static func _limbs(style: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.append(_sleeve(false, style.sleeve, style.sleeve_width))
	out.append(_hand(false))
	out.append_array(_legs(style.legs, L_LEGS))
	if style.boots != "":
		out.append_array(_boots(style.boots))
	out.append(_sleeve(true, style.sleeve, style.sleeve_width))
	out.append(_hand(true))
	return out


static func _sleeve(front: bool, ramp: String, width: float) -> Dictionary:
	var tag: String = "arm_f" if front else "arm_b"
	var ends: Array[Vector2] = [Vector2(21.5, 27), Vector2(23, 33)]
	if not front:
		ends = [Vector2(10.5, 27), Vector2(9, 33)]
	var layer: int = L_ARM_F if front else L_ARM_B
	return limb(tag, layer, ends, Vector2(width, width - 0.3), ramp, {"name": tag})


static func _hand(front: bool) -> Dictionary:
	var tag: String = "arm_f" if front else "arm_b"
	var arm_end: Vector2 = Vector2(23.3, 35.5) if front else Vector2(8.7, 35.5)
	# Same pivot as the sleeve so it swings with it; only the end is drawn.
	var pivot: Vector2 = Vector2(21.5, 27) if front else Vector2(10.5, 27)
	return limb(
		tag,
		(L_ARM_F if front else L_ARM_B) + 1,
		[pivot, arm_end],
		Vector2(2, 2.1),
		SKIN,
		{"from": 0.78}
	)


static func _legs(ramp: String, layer: int) -> Array[Dictionary]:
	return [
		limb("leg_b", layer, [Vector2(13.5, 36), Vector2(13, 43)], Vector2(2.4, 2.6), ramp),
		limb("leg_f", layer, [Vector2(18.5, 36), Vector2(19, 43)], Vector2(2.4, 2.6), ramp),
	]


## Boots: the lower half of each leg, a bit wider.
static func _boots(ramp: String) -> Array[Dictionary]:
	return [
		limb(
			"leg_b",
			L_FEET,
			[Vector2(13.5, 36), Vector2(13, 43)],
			Vector2(2.7, 2.9),
			ramp,
			{"from": 0.5}
		),
		limb(
			"leg_f",
			L_FEET,
			[Vector2(18.5, 36), Vector2(19, 43)],
			Vector2(2.7, 2.9),
			ramp,
			{"from": 0.5}
		),
	]


# --- Utilities --------------------------------------------------------------------------


static func _with(part: Dictionary, extra: Dictionary) -> Dictionary:
	part.merge(extra, true)
	return part


## Stable sort by layer (list order breaks ties).
static func _sorted(parts: Array[Dictionary]) -> Array[Dictionary]:
	var keyed: Array = []
	for i: int in parts.size():
		keyed.append([int(parts[i].get("layer", 0)), i, parts[i]])
	keyed.sort_custom(
		func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1])
	)
	var out: Array[Dictionary] = []
	for entry: Array in keyed:
		out.append(entry[2])
	return out


## Copies the parts with SKIN / HAIR placeholders replaced by `body`'s colors.
static func _resolve(parts: Array[Dictionary], body: Appearance) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for part: Dictionary in parts:
		var copy: Dictionary = part.duplicate()
		if copy.ramp == SKIN:
			copy.ramp = Appearance.SKINS[body.skin]
		elif copy.ramp == HAIR:
			copy.ramp = Appearance.HAIR_COLORS[body.hair_color]
		out.append(copy)
	return out
