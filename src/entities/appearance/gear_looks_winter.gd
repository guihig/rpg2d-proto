class_name GearLooksWinter
extends RefCounted
## Armor looks for GearLooks (same format) of the Rimelands' dungeons: two sets of four
## from the Breathing Hole, three sets of five and a cloak from the Long Winter, then
## its legendary armor, two pieces per class. Their pieces on the body are in
## assets/_source/heroes/gear_winter.txt; the items are in tools/content/breath_items.gd
## and winter_items.gd. Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 340
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _breath() + _winter() + _legends()


static func _breath() -> Array[Array]:
	return [
		# Fathom: brass and canvas, made for walking on the bottom
		[&"fathom_helm", _diving_helm()],
		[&"fathom_pauldrons", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[&"fathom_plate", _tunic("789", "yYz", "nyY")],
		[&"fathom_boots", {"parts": [], "boots": "nyY"}],
		# Held Breath: the green of deep ice
		[&"heldbreath_hood", _bubble_hood()],
		[&"heldbreath_mantle", {"parts": [GearLooksLoot.mantle("tTu")]}],
		[&"heldbreath_robe", _robe("btT", "Bcu")],
		[&"heldbreath_slippers", {"parts": [], "boots": "btT"}],
	]


static func _winter() -> Array[Array]:
	return [
		# Overwinter: white steel and fur, for whoever means to stay
		[&"overwinter_helm", _knocker_helm()],
		[&"overwinter_pauldrons", {"parts": GearLooksLoot.pauldrons("45w")}],
		[&"overwinter_plate", _tunic("45w", "bBc", "aAw")],
		[&"overwinter_greaves", {"parts": [], "legs": "345"}],
		[&"overwinter_sabatons", {"parts": [], "boots": "4wc"}],
		# Frostfern: what grows on a window overnight
		[&"frostfern_hood", _fern_hood()],
		[&"frostfern_spaulders", {"parts": GearLooksLoot.pauldrons("Bcu")}],
		[&"frostfern_jerkin", _tunic("KbB", "Bcu", "cuw")],
		[&"frostfern_leggings", {"parts": [], "legs": "KbB"}],
		[&"frostfern_boots", {"parts": [], "boots": "bBu"}],
		# Hearthlight: the one warm room, to wear
		[&"hearthlight_cowl", _candle_cowl()],
		[&"hearthlight_mantle", {"parts": [GearLooksLoot.mantle("aAw")]}],
		[&"hearthlight_robe", _robe("nrR", "yYz")],
		[&"hearthlight_leggings", {"parts": [], "legs": "nrR"}],
		[&"hearthlight_slippers", {"parts": [], "boots": "rRz"}],
		# The guest's own
		[&"good_blanket", GearLooksLoot.cloak("rRq", "Yz")],
	]


static func _legends() -> Array[Array]:
	return [
		[&"thawbreaker_helm", _thaw_helm()],
		[&"thawbreaker_plate", _tunic("gGh", "yYz", "cuw")],
		[&"snowline_jerkin", _tunic("Gw5", "gGh", "Bcu")],
		[&"goosewing_cloak", GearLooksLoot.cloak("345", "1w")],
		[&"stillpoint_hat", _star_hat()],
		[&"stillpoint_robe", _robe("Kb1", "cuw")],
		[&"lastlight_cowl", GearLooksLoot.hood("KbB", "Rqz")],
		[&"lastlight_leathers", _tunic("KbB", "rRq", "Yzw")],
		[&"namesake_circlet", _card_circlet()],
		[&"namesake_vestment", _robe("aAw", "yYz")],
		[&"snowdrop_crown", _snowdrop_crown()],
		[&"snowdrop_robe", _robe("Ghw", "5ww")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


## A helm in `ramp` with the face open and a band over the brow.
static func _helm(ramp: String, band: String) -> Array[Dictionary]:
	return [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), ramp, {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.8), band, ["h"]),
	]


static func _dot(layer: int, at: Vector2, size: Vector2, ramp: String) -> Dictionary:
	return PuppetParts.ball(HEAD, GEAR + layer, at, size, ramp)


static func _spike(layer: int, from: Vector2, to: Vector2, wide: float, ramp: String) -> Dictionary:
	return PuppetParts.limb(HEAD, GEAR + layer, [from, to], Vector2(wide, 0.6), ramp)


static func _diving_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("nyYz", "nyY")
	for side: float in [-1.0, 1.0]:
		p.append(_dot(1, Vector2(16 + side * 10.0, 14), Vector2(3, 3.2), "nyY"))
		p.append(_dot(2, Vector2(16 + side * 10.4, 14), Vector2(1.8, 2), "Bcu"))
	p.append(_dot(2, Vector2(16, 3.4), Vector2(3.4, 1.8), "yYz"))
	return {"parts": p, "hides_hair": true}


static func _bubble_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("btT", "Bcu")
	for at: Vector3 in [Vector3(7, 4.6, 2.6), Vector3(24, 3.6, 3.2), Vector3(16, 1.8, 1.8)]:
		(look.parts as Array).append(_dot(3, Vector2(at.x, at.y), Vector2(at.z, at.z), "cuuw"))
	return look


static func _knocker_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("45ww", "aAw")
	p.append(_spike(1, Vector2(16, 5), Vector2(16, -0.6), 2.4, "Bcuw"))
	p.append(_dot(2, Vector2(16, 9), Vector2(3, 3), "yYz"))
	p.append(_dot(3, Vector2(16, 9.4), Vector2(1.4, 1.4), "k"))
	return {"parts": p, "hides_hair": true}


static func _fern_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("KbB", "Bcu")
	for i: int in range(-2, 3):
		var root: Vector2 = Vector2(16 + i * 2.4, 12)
		var tip: Vector2 = Vector2(16 + i * 4.6, 2.4 + absi(i) * 1.6)
		(look.parts as Array).append(_spike(3, root, tip, 1.0, "cuw"))
	return look


static func _candle_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("nrR", "yYz")
	(look.parts as Array).append(_spike(3, Vector2(16, 9), Vector2(16, 4), 1.9, "aAw"))
	(look.parts as Array).append(_dot(4, Vector2(16, 1.6), Vector2(1.7, 2.6), "qYzw"))
	return look


static func _thaw_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("gGhH", "yYz")
	for i: int in 3:
		p.append(
			_spike(1, Vector2(7 + i * 3.6, 11), Vector2(5 + i * 4.0, 2.6 - i * 0.8), 2.6, "Bcuw")
		)
	p.append(_dot(2, Vector2(21.4, 7.4), Vector2(2.8, 2.8), "Yzw"))
	return {"parts": p, "hides_hair": true}


static func _star_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 14.6), Vector2(15, 3.4), "b1B"),
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(16, 12), Vector2(17, 2)], Vector2(7.4, 3.2), "Kb1"
		),
		_dot(3, Vector2(16, 11.6), Vector2(8, 1.2), "Bcu"),
	]
	for i: int in 6:
		var way: Vector2 = Vector2.from_angle(i * TAU / 6.0 + 0.5)
		p.append(_spike(4, Vector2(21.6, 5.6), Vector2(21.6, 5.6) + way * 4.4, 1.0, "cuw"))
	return {"parts": p, "flat_hair": true}


static func _card_circlet() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 14.4), Vector2(11.6, 2.2), "yYz")]
	for i: int in range(-1, 2):
		var at: Vector2 = Vector2(16 + i * 8.0, 10.4 - (1 - absi(i)) * 2.2)
		p.append(_dot(1, at, Vector2(3.4, 4.2), "aAww"))
		p.append(_dot(2, at + Vector2(0, 0.4), Vector2(2, 0.7), "pP"))
	return {"parts": p, "flat_hair": true}


static func _snowdrop_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	for i: int in [-2, -1, 1, 2]:
		var root: Vector2 = Vector2(16 + i * 4.2, 14)
		var tip: Vector2 = Vector2(16 + i * 5.4, 3.2 + absi(i) * 1.4)
		p.append(_spike(0, root, tip, 1.2, "gGh"))
		p.append(_dot(1, tip + Vector2(signi(i) * 1.0, 2.4), Vector2(2, 2.7), "5www"))
	p.append(_dot(1, Vector2(16, 15), Vector2(11.4, 2.0), "gGhH"))
	p.append(_dot(2, Vector2(16, 11.8), Vector2(2.6, 2.6), "Yzw"))
	return {"parts": p, "flat_hair": true}
