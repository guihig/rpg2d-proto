class_name GearLooksDark
extends RefCounted
## Armor looks for GearLooks (same format) of the Beating Dark, Giantsfall's raid: three
## sets of five and a cloak, then its legendary armor, two pieces per class (the Last
## Lantern's shapes in the heart's colors). Their pieces on the body are in
## assets/_source/heroes/gear_dark.txt; the items are in tools/content/dark_items.gd. Icons
## fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 301
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _sets() + _legends()


static func _sets() -> Array[Array]:
	return [
		# Valveplate: gristle gone hard as iron
		[&"valveplate_helm", _valve_helm()],
		[&"valveplate_pauldrons", {"parts": GearLooksLoot.pauldrons("rRq")}],
		[&"valveplate_plate", _tunic("rRq", "KpP", "qEw")],
		[&"valveplate_greaves", {"parts": [], "legs": "rRp"}],
		[&"valveplate_sabatons", {"parts": [], "boots": "KrR"}],
		# Pulsehide: dark leather that beats
		[&"pulsehide_hood", GearLooksLoot.hood("KpP", "qq")],
		[&"pulsehide_spaulders", {"parts": GearLooksLoot.pauldrons("KpP")}],
		[&"pulsehide_jerkin", _tunic("KpP", "rRq", "qqE")],
		[&"pulsehide_leggings", {"parts": [], "legs": "KpP"}],
		[&"pulsehide_boots", {"parts": [], "boots": "KpP"}],
		# Heartstring: the cords that hold the valves
		[&"heartstring_cowl", _string_cowl()],
		[&"heartstring_mantle", {"parts": [GearLooksLoot.mantle("90a")]}],
		[&"heartstring_robe", _robe("90a", "pPv")],
		[&"heartstring_leggings", {"parts": [], "legs": "90a"}],
		[&"heartstring_slippers", {"parts": [], "boots": "905"}],
		# The Pulsehold's own
		[&"pericardium_cloak", GearLooksLoot.cloak("Kpv", "Rq")],
	]


static func _legends() -> Array[Array]:
	return [
		[&"lastbeat_helm", _lastbeat_helm()],
		[&"lastbeat_plate", _tunic("rRq", "rRq", "qEw")],
		[&"skyfall_jerkin", _tunic("pPv", "rRq", "qEw")],
		[&"starlit_cloak", GearLooksLoot.cloak("qEw", "rR")],
		[&"fevered_hat", _fever_hat()],
		[&"fevered_robe", _robe("KpP", "qEw")],
		[&"skipped_cowl", _skipped_cowl()],
		[&"skipped_leathers", _tunic("Kpp", "pPv", "qE")],
		[&"passengers_circlet", _passenger_circlet()],
		[&"passengers_vestment", _robe("0aw", "rRq")],
		[&"heartroot_crown", _heartroot_crown()],
		[&"heartroot_robe", _robe("rRq", "qEw")],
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
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), ramp, {"r0me": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.8), band, ["h"]),
	]


static func _dot(layer: int, at: Vector2, size: Vector2, ramp: String) -> Dictionary:
	return PuppetParts.ball(HEAD, GEAR + layer, at, size, ramp)


static func _spike(layer: int, from: Vector2, to: Vector2, wide: float, ramp: String) -> Dictionary:
	return PuppetParts.limb(HEAD, GEAR + layer, [from, to], Vector2(wide, 0.6), ramp)


## A cage of gristle over the dome and a drop of blood on top.
static func _valve_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("rRqE", "KpP")
	for x: float in [10.0, 16.0, 22.0]:
		p.append(_spike(1, Vector2(x, 12), Vector2(16 + (x - 16) * 0.5, 3.6), 1.0, "Kp"))
	p.append(_dot(2, Vector2(16, 2.6), Vector2(1.8, 2.6), "qqEw"))
	return {"parts": p, "hides_hair": true}


static func _string_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("90a", "pPv")
	(look.parts as Array).append(_spike(3, Vector2(16, 6), Vector2(19, 0.6), 1.4, "K90"))
	return look


## A heart at rest: a crown of red rays round a dark dome.
static func _lastbeat_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("KpPp", "rRq")
	for i: int in range(-2, 3):
		var root: Vector2 = Vector2(16 + i * 3.2, 6)
		var tip: Vector2 = Vector2(16 + i * 5.2, 0.4 + absi(i) * 1.4)
		p.append(_spike(1, root, tip, 1.6, "RqE"))
	p.append(_dot(2, Vector2(16, 7.2), Vector2(2.6, 2.0), "qqE"))
	return {"parts": p, "hides_hair": true}


static func _fever_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 14.6), Vector2(15, 3.4), "Kpp"),
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(16, 12), Vector2(15, 3)], Vector2(7.2, 3.6), "KpP"
		),
		_dot(3, Vector2(16, 11.6), Vector2(8, 1.2), "rRq"),
		_dot(4, Vector2(22.4, 12.6), Vector2(1.6, 2.4), "qqEw"),
	]
	return {"parts": p, "flat_hair": true}


static func _skipped_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Kpp", "rRq")
	(look.parts as Array).append(_spike(3, Vector2(16, 6), Vector2(16, -0.4), 3.2, "rRq"))
	return look


static func _passenger_circlet() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 14.4), Vector2(11.6, 2.2), "rRq")]
	p.append(_dot(1, Vector2(16, 10.6), Vector2(4.2, 3.4), "0aw"))
	p.append(_dot(2, Vector2(16, 10.6), Vector2(0.5, 3.0), "rm"))
	return {"parts": p, "flat_hair": true}


static func _heartroot_crown() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 15), Vector2(11.4, 2.0), "prR")]
	for i: int in [-2, -1, 0, 1, 2]:
		var at: Vector2 = Vector2(16 + i * 4.6, 11.4 - (2 - absi(i)) * 1.2)
		p.append(_dot(1, at, Vector2(2.0, 2.4), "RqqE"))
	return {"parts": p, "flat_hair": true}
