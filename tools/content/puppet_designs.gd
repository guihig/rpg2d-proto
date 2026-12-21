extends RefCounted
## The heroes and townsfolk as puppets (drawn by tools/content/art_puppets.gd).
## Frame is 32×48 (2× detail), facing right in a 3/4 view; the game flips it.
## Big round head (chibi), small body, stubby limbs. Parts draw in order, so
## list back limbs first and the head and its gear last.
##
## Parts (all coordinates in frame pixels):
##   ball(tag, c, r, ramp)                ellipsoid at c with radii r
##   limb(tag, a, b, r0, r1, ramp)         capsule from a to b, radius r0 -> r1
##   cone(tag, top, top_hw, bottom, bottom_hw, ramp, bulge)  upright frustum
##   decal(rect, ramp, clip)                recolors other parts inside rect
##   eye(c, r, key)                         flat eye with a white glint
## `ramp` is palette keys dark -> light (assets/_source/palette.gpl).
## Tags (head, body, arm_f, arm_b, leg_f, leg_b) pick how the part moves in
## the animation poses. Extra keys: name (for clip), gloss, flat, seam=false.
## Original designs: each class has one bold silhouette feature.

const SKIN: String = "sSS"
const HEAD_C: Vector2 = Vector2(16, 15.5)
const HEAD_R: Vector2 = Vector2(10.5, 9.5)


## Rows of assets/sprites/characters.png, in order (ClassData/Npc.sheet_row).
static func all() -> Array[Dictionary]:
	return [
		{"name": "warrior", "parts": _warrior()},
		{"name": "ranger", "parts": _ranger()},
		{"name": "mage", "parts": _mage()},
		{"name": "rogue", "parts": _rogue()},
		{"name": "summoner", "parts": _summoner()},
		{"name": "druid", "parts": _druid()},
		{"name": "merchant", "parts": _merchant()},
		{"name": "smith", "parts": _smith()},
		{"name": "elder", "parts": _elder()},
	]


# --- Part helpers -------------------------------------------------------------------


static func ball(
	tag: String, c: Vector2, r: Vector2, ramp: String, extra: Dictionary = {}
) -> Dictionary:
	return _with({"shape": "ball", "tag": tag, "c": c, "r": r, "ramp": ramp}, extra)


static func limb(
	tag: String, a: Vector2, b: Vector2, r0: float, r1: float, ramp: String, extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "limb", "tag": tag, "a": a, "b": b, "r0": r0, "r1": r1}
	part.ramp = ramp
	return _with(part, extra)


static func cone(
	tag: String,
	top: Vector2,
	top_hw: float,
	bottom: Vector2,
	bottom_hw: float,
	ramp: String,
	bulge: float = 0.0,
	extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "cone", "tag": tag, "top": top, "top_hw": top_hw}
	part.merge({"bottom": bottom, "bottom_hw": bottom_hw, "ramp": ramp, "bulge": bulge})
	return _with(part, extra)


static func decal(
	tag: String, rect: Rect2, ramp: String, clip: Array, extra: Dictionary = {}
) -> Dictionary:
	var part: Dictionary = {"shape": "decal", "tag": tag, "rect": rect, "ramp": ramp, "clip": clip}
	return _with(part, extra)


static func eye(c: Vector2, r: Vector2, key: String) -> Dictionary:
	return {"shape": "eye", "tag": "head", "c": c, "r": r, "ramp": key, "seam": false}


static func _with(part: Dictionary, extra: Dictionary) -> Dictionary:
	part.merge(extra, true)
	return part


# --- Shared body plan ---------------------------------------------------------------


## Back arm (drawn behind the body) or front arm: sleeve with a hand at the end.
static func arm(front: bool, sleeve: String, hand: String = SKIN, wide: float = 2.3) -> Array:
	var tag: String = "arm_f" if front else "arm_b"
	var a: Vector2 = Vector2(21.5, 27) if front else Vector2(10.5, 27)
	var b: Vector2 = Vector2(23, 33) if front else Vector2(9, 33)
	return [
		limb(tag, a, b, wide, wide - 0.3, sleeve, {"name": tag}),
		ball(tag, b + Vector2(0, 1.5), Vector2(2, 2), hand),
	]


static func legs(boots: String) -> Array:
	return [
		limb("leg_b", Vector2(13.5, 36), Vector2(13, 43), 2.4, 2.6, boots),
		limb("leg_f", Vector2(18.5, 36), Vector2(19, 43), 2.4, 2.6, boots),
	]


static func head(extra: Dictionary = {}) -> Dictionary:
	return ball("head", HEAD_C, HEAD_R, SKIN, _with({"name": "head"}, extra))


## Big 3/4 eyes: the near one wider.
static func eyes(key: String = "k", tall: float = 2.6) -> Array:
	return [
		eye(Vector2(14, 17), Vector2(1.3, tall), key),
		eye(Vector2(20.5, 17), Vector2(1.7, tall), key),
	]


static func blush() -> Dictionary:
	return decal("head", Rect2(21, 20.5, 3, 1.2), "q", ["head", "face"], {"flat": true})


static func tunic(ramp: String, bottom_y: float = 38.0, width: float = 7.0) -> Dictionary:
	return cone(
		"body", Vector2(16, 24), 5.0, Vector2(16, bottom_y), width, ramp, 1.0, {"name": "body"}
	)


## A skin "window" in a hood or helm, so the face shows.
static func face(c: Vector2, r: Vector2, clip: Array) -> Dictionary:
	return ball("head", c, r, SKIN, {"name": "face", "clip": clip, "seam": false})


# --- Characters ----------------------------------------------------------------------


## Steel helm with a red plume, red tabard over mail, round pauldrons.
static func _warrior() -> Array:
	var p: Array = []
	p.append_array(arm(false, "234"))
	p.append(ball("arm_b", Vector2(10.5, 26), Vector2(3.6, 3.2), "2345", {"gloss": true}))
	p.append_array(legs("nml"))
	p.append(tunic("234"))
	p.append(decal("body", Rect2(13, 24, 6.5, 16), "rRq", ["body"]))
	p.append(decal("body", Rect2(9, 33, 14, 1.6), "yYz", ["body"], {"gloss": true}))
	p.append_array(arm(true, "234"))
	p.append(ball("arm_f", Vector2(21.5, 26), Vector2(3.8, 3.4), "2345", {"gloss": true}))
	p.append(head())
	p.append(
		ball(
			"head", Vector2(16, 12.5), Vector2(11.2, 8.5), "12345", {"name": "helm", "gloss": true}
		)
	)
	p.append(face(Vector2(18.5, 18.5), Vector2(7, 5.5), ["head", "helm"]))
	p.append(decal("head", Rect2(6, 12, 20, 1.5), "yYz", ["helm"]))
	p.append(ball("head", Vector2(14.5, 4.5), Vector2(3, 3.4), "rRq"))
	p.append(ball("head", Vector2(11, 6), Vector2(2.6, 2.4), "rRq"))
	p.append_array(eyes())
	return p


## Green hood with a long tip and a cape, leather vest, quiver.
static func _ranger() -> Array:
	var p: Array = []
	p.append(cone("body", Vector2(15, 23), 6.0, Vector2(13.5, 40), 9.0, "gGh", 1.5))
	p.append(limb("body", Vector2(11, 23), Vector2(8.5, 33), 2.0, 2.0, "nml"))
	p.append(ball("body", Vector2(11.5, 22), Vector2(1.6, 1.6), "Rq"))
	p.append_array(arm(false, "gG"))
	p.append_array(legs("nm"))
	p.append(tunic("mlj"))
	p.append(decal("body", Rect2(9, 32.5, 14, 1.6), "nm", ["body"]))
	p.append(decal("body", Rect2(16, 24, 1.2, 9), "nm", ["body"]))
	p.append_array(arm(true, "gG"))
	p.append(head())
	p.append(limb("head", Vector2(9, 10), Vector2(4, 16), 3.2, 1.2, "gGh"))
	p.append(ball("head", Vector2(16, 14), Vector2(11.5, 10.5), "gGh", {"name": "hood"}))
	p.append(face(Vector2(18.5, 18), Vector2(7.5, 6.2), ["hood"]))
	p.append(decal("head", Rect2(12, 11.5, 13, 2.5), "nm", ["face"]))
	p.append_array(eyes())
	p.append(blush())
	return p


## Tall floppy violet hat with a gold band, blue robe with a white stripe.
static func _mage() -> Array:
	var p: Array = []
	p.append_array(arm(false, "bBc", SKIN, 2.6))
	p.append_array(legs("12"))
	p.append(
		cone("body", Vector2(16, 24), 5.5, Vector2(16, 40.5), 9.5, "bBc", 1.5, {"name": "body"})
	)
	p.append(decal("body", Rect2(16, 24, 2.2, 19), "5w", ["body"]))
	p.append(decal("body", Rect2(6, 39, 20, 2.5), "yYz", ["body"]))
	p.append_array(arm(true, "bBc", SKIN, 2.6))
	p.append(head())
	p.append(ball("head", Vector2(16, 11), Vector2(10, 5), "nml", {"clip": ["head"]}))
	p.append(cone("head", Vector2(6, 0.5), 0.0, Vector2(16, 10), 7.5, "pPv", 0.0, {"name": "hat"}))
	p.append(decal("head", Rect2(6, 7.5, 20, 2), "yYz", ["hat"], {"gloss": true}))
	p.append(ball("head", Vector2(16, 10.5), Vector2(13.5, 2.4), "pPv"))
	p.append_array(eyes())
	p.append(blush())
	return p


## Dark hood and face mask, glowing gold eyes, violet sash and scarf.
static func _rogue() -> Array:
	var p: Array = []
	p.append(limb("head", Vector2(12, 23), Vector2(5, 28), 2.2, 1.6, "pPv"))
	p.append_array(arm(false, "123", "12"))
	p.append_array(legs("K12"))
	p.append(tunic("123"))
	p.append(decal("body", Rect2(9, 30, 14, 2.4), "pPv", ["body"]))
	p.append(decal("body", Rect2(15, 24, 2, 7), "K1", ["body"]))
	p.append_array(arm(true, "123", "12"))
	p.append(head())
	p.append(ball("head", Vector2(16, 14), Vector2(11.5, 10.5), "123", {"name": "hood"}))
	p.append(cone("head", Vector2(11, 2.5), 0.0, Vector2(13, 8), 5.0, "123"))
	p.append(face(Vector2(18.5, 17.5), Vector2(7.3, 5.6), ["hood"]))
	p.append(decal("head", Rect2(10, 18.8, 16, 6), "K12", ["face"], {"name": "mask"}))
	p.append_array(eyes("Y", 1.6))
	return p


## Teal spirit hair with little horns, a gold circlet, white robe, teal trim.
static func _summoner() -> Array:
	var p: Array = []
	p.append_array(arm(false, "45w", SKIN, 2.6))
	p.append_array(legs("23"))
	p.append(
		cone("body", Vector2(16, 24), 5.5, Vector2(16, 40.5), 9.5, "345w", 1.5, {"name": "body"})
	)
	p.append(decal("body", Rect2(6, 38, 20, 3.5), "tTu", ["body"]))
	p.append(decal("body", Rect2(15, 24, 2.2, 15), "tTu", ["body"]))
	p.append_array(arm(true, "45w", SKIN, 2.6))
	p.append(limb("head", Vector2(11, 9), Vector2(8, 2.5), 1.8, 0.8, "tTu", {"gloss": true}))
	p.append(limb("head", Vector2(21, 9), Vector2(24, 2.5), 1.8, 0.8, "tTu", {"gloss": true}))
	p.append(head())
	p.append(ball("head", Vector2(15, 10), Vector2(11, 6), "tTu", {"name": "hair"}))
	p.append(ball("head", Vector2(7, 15.5), Vector2(2.5, 5), "tTu"))
	p.append(decal("head", Rect2(5, 11, 22, 1.6), "yYz", ["hair"], {"gloss": true}))
	p.append_array(eyes())
	p.append(blush())
	return p


## Antlers with a leaf crown, moss mantle, bark-brown robe.
static func _druid() -> Array:
	var p: Array = []
	p.append_array(arm(false, "nml", SKIN, 2.6))
	p.append_array(legs("nm"))
	p.append(
		cone("body", Vector2(16, 24), 5.5, Vector2(16, 40.5), 9.0, "nml", 1.5, {"name": "body"})
	)
	p.append(decal("body", Rect2(15.5, 28, 1.2, 13), "n", ["body"], {"flat": true}))
	p.append(ball("body", Vector2(16, 25.5), Vector2(9.5, 3.8), "gGh"))
	p.append_array(arm(true, "nml", SKIN, 2.6))
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 5.5 * side, 8)
		p.append(limb("head", base, base + Vector2(3.5 * side, -5.5), 1.6, 1.0, "mlj"))
		var fork: Vector2 = base + Vector2(1.8 * side, -2.8)
		p.append(limb("head", fork, fork + Vector2(3.5 * side, 0.5), 1.2, 0.8, "mlj"))
	p.append(head())
	p.append(ball("head", Vector2(15.5, 11.5), Vector2(11, 7), "nml", {"name": "hair"}))
	for leaf: Vector2 in [Vector2(10.5, 7.5), Vector2(16, 5.5), Vector2(21.5, 7.5)]:
		p.append(ball("head", leaf, Vector2(2.8, 2.2), "gGh"))
	p.append_array(eyes())
	p.append(blush())
	return p


## Brannoc the merchant: round red cap, moustache, white apron, coin pouch.
static func _merchant() -> Array:
	var p: Array = []
	p.append_array(arm(false, "mlj", SKIN, 2.6))
	p.append_array(legs("nm"))
	p.append(tunic("mlj", 38.5, 8.5))
	p.append(decal("body", Rect2(12, 26, 9, 14), "45w", ["body"]))
	p.append(ball("body", Vector2(22.5, 35), Vector2(2.4, 2.4), "yYz", {"gloss": true}))
	p.append_array(arm(true, "mlj", SKIN, 2.6))
	p.append(head())
	p.append(ball("head", Vector2(16, 10), Vector2(10, 5.5), "rRq", {"name": "cap"}))
	p.append(decal("head", Rect2(5, 12.5, 22, 1.8), "rR", ["cap"]))
	p.append(ball("head", Vector2(20, 21.5), Vector2(4, 1.6), "nml"))
	p.append_array(eyes("k", 2.0))
	return p


## Tovin the smith: bald, big sandy beard, leather apron, bare strong arms.
static func _smith() -> Array:
	var p: Array = []
	p.append_array(arm(false, SKIN, SKIN, 3.0))
	p.append_array(legs("12"))
	p.append(tunic("123", 38.5, 8.5))
	p.append(decal("body", Rect2(11, 27, 10, 13), "nml", ["body"]))
	p.append_array(arm(true, SKIN, SKIN, 3.0))
	p.append(head({"gloss": true}))
	p.append(ball("head", Vector2(18.5, 22.5), Vector2(7, 5.5), "890"))
	p.append(ball("head", Vector2(19.5, 19), Vector2(4, 1.4), "890"))
	p.append_array(eyes("k", 2.0))
	return p


## Elder Maribel: grey bun, violet shawl, earth-brown dress, walking stick.
static func _elder() -> Array:
	var p: Array = []
	p.append_array(arm(false, "pPv"))
	p.append_array(legs("nm"))
	p.append(cone("body", Vector2(16, 24), 5.5, Vector2(16, 41), 9.0, "789", 1.5, {"name": "body"}))
	p.append(ball("body", Vector2(16, 26), Vector2(9.5, 4.2), "pPv"))
	p.append(limb("", Vector2(25, 31), Vector2(25.5, 45), 1.1, 1.1, "mlj"))
	p.append_array(arm(true, "pPv"))
	p.append(ball("head", Vector2(10.5, 6.5), Vector2(4, 3.8), "345"))
	p.append(head())
	p.append(ball("head", Vector2(15.5, 11.5), Vector2(11, 6.5), "345", {"name": "hair"}))
	p.append_array(eyes("k", 1.2))
	p.append(blush())
	return p
