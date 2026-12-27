class_name GearLooksUnderneath
extends RefCounted
## Armor looks for GearLooks (same format) of the Undertide's dungeons: the Unsinkable's
## two sets of four, then the Drain's three and its cloak. Their pieces on the body are in
## assets/_source/heroes/gear_underneath.txt; the items are in tools/content/liner_items.gd
## and drain_items.gd. Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 387
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _liner() + _drain()


static func _liner() -> Array[Array]:
	return [
		# Boilerplate: black iron, red paint and brass rivets
		[&"boilerplate_helm", _boiler_helm()],
		[&"boilerplate_pauldrons", {"parts": GearLooksLoot.pauldrons("K12")}],
		[&"boilerplate_plate", _tunic("K12", "yYz", "rRq")],
		[&"boilerplate_boots", {"parts": [], "boots": "K1Y"}],
		# Encore: violet silk and gold
		[&"encore_circlet", _feather_circlet()],
		[&"encore_mantle", {"parts": [GearLooksLoot.mantle("rRq")]}],
		[&"encore_gown", _robe("pPv", "yYz")],
		[&"encore_slippers", {"parts": [], "boots": "pPz"}],
	]


static func _drain() -> Array[Array]:
	return [
		# Stopcock: brass, gone green at the joints
		[&"stopcock_helm", _tap_helm()],
		[&"stopcock_pauldrons", {"parts": GearLooksLoot.pauldrons("gtT")}],
		[&"stopcock_plate", _tunic("yYz", "gtT", "tTu")],
		[&"stopcock_boots", {"parts": [], "boots": "nyT"}],
		# Pipecrawler: green oilskin and copper
		[&"pipecrawler_hood", _goggle_hood()],
		[&"pipecrawler_spaulders", {"parts": GearLooksLoot.pauldrons("fdD")}],
		[&"pipecrawler_jerkin", _tunic("gGh", "fdD", "DSz")],
		[&"pipecrawler_boots", {"parts": [], "boots": "gfD"}],
		# Clearwater: you can see right to the bottom of it
		[&"clearwater_cowl", _drop_cowl()],
		[&"clearwater_mantle", {"parts": [GearLooksLoot.mantle("45w")]}],
		[&"clearwater_robe", _robe("Bcu", "5ww")],
		[&"clearwater_slippers", {"parts": [], "boots": "Bcw"}],
		[&"shower_curtain", GearLooksLoot.cloak("45w", "Bc")],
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


static func _boiler_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("K1234", "yYz")
	p.append(_spike(1, Vector2(21, 5), Vector2(21.6, -0.4), 3.4, "rRq"))
	p.append(_dot(2, Vector2(12, 7.6), Vector2(3.2, 3.2), "yYz"))
	p.append(_dot(3, Vector2(12, 7.6), Vector2(1.9, 1.9), "Aw"))
	return {"parts": p, "hides_hair": true}


static func _feather_circlet() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 14.4), Vector2(11.6, 2.2), "yYz")]
	p.append(_spike(1, Vector2(21, 13), Vector2(26, 1), 3.2, "tTuw"))
	p.append(_dot(2, Vector2(21, 13.4), Vector2(2.6, 2.6), "rRqE"))
	return {"parts": p, "flat_hair": true}


static func _tap_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("nyYz", "gtT")
	p.append(_spike(1, Vector2(16, 5), Vector2(16, 0.6), 2.0, "yYz"))
	for side: float in [-1.0, 1.0]:
		p.append(_spike(2, Vector2(16, 1.4), Vector2(16 + side * 7.0, 1.4), 1.8, "rRq"))
		p.append(_dot(3, Vector2(16 + side * 7.0, 1.6), Vector2(1.9, 1.7), "Rq"))
	return {"parts": p, "hides_hair": true}


static func _goggle_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("gGh", "fdD")
	for x: float in [12.0, 20.0]:
		(look.parts as Array).append(_dot(3, Vector2(x, 6.4), Vector2(3.4, 3.2), "yYz"))
		(look.parts as Array).append(_dot(4, Vector2(x, 6.4), Vector2(2.1, 1.9), "Tuw"))
	return look


static func _drop_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Bcu", "5ww")
	for at: Vector2 in [Vector2(7, 4), Vector2(16, 1.8), Vector2(25, 4)]:
		(look.parts as Array).append(_dot(3, at, Vector2(2, 2.4), "Bcuw"))
	return look
