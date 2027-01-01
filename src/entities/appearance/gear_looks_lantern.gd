class_name GearLooksLantern
extends RefCounted
## Armor looks for GearLooks (same format) of the Last Lantern, the Duskmere's raid: three
## sets of five and a cloak, then its legendary armor, two pieces per class. Their pieces
## on the body are in assets/_source/heroes/gear_lantern.txt; the items are in
## tools/content/lantern_items.gd. Icons fill the rows from ICON_ROW on: append new looks at
## the end.

const ICON_ROW: int = 458
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _sets() + _legends()


static func _sets() -> Array[Array]:
	return [
		# Beaconguard: brass, kept polished for the light to see itself in
		[&"beaconguard_helm", _cage_helm()],
		[&"beaconguard_pauldrons", {"parts": GearLooksLoot.pauldrons("nyY")}],
		[&"beaconguard_plate", _tunic("nyY", "K12", "Yzw")],
		[&"beaconguard_greaves", {"parts": [], "legs": "ny1"}],
		[&"beaconguard_sabatons", {"parts": [], "boots": "Kny"}],
		# Lampblack: soot from the great glass
		[&"lampblack_hood", GearLooksLoot.hood("K12", "qY")],
		[&"lampblack_spaulders", {"parts": GearLooksLoot.pauldrons("K12")}],
		[&"lampblack_jerkin", _tunic("K12", "nyY", "qYz")],
		[&"lampblack_leggings", {"parts": [], "legs": "K12"}],
		[&"lampblack_boots", {"parts": [], "boots": "K12"}],
		# Wickweave: plaited wick, soaked in oil, never lit
		[&"wickweave_cowl", _wick_cowl()],
		[&"wickweave_mantle", {"parts": [GearLooksLoot.mantle("iaA")]}],
		[&"wickweave_robe", _robe("iaA", "bBc")],
		[&"wickweave_leggings", {"parts": [], "legs": "iaA"}],
		[&"wickweave_slippers", {"parts": [], "boots": "ia5"}],
		# The keepers' own
		[&"keepers_oilcloth", GearLooksLoot.cloak("Kbc", "yY")],
	]


static func _legends() -> Array[Array]:
	return [
		[&"dawnless_helm", _dawnless_helm()],
		[&"dawnless_plate", _tunic("rRq", "nyY", "Yzw")],
		[&"farsight_jerkin", _tunic("bBc", "nyY", "Yzw")],
		[&"beamcatcher_cloak", GearLooksLoot.cloak("Yzw", "ny")],
		[&"lamplit_hat", _lamp_hat()],
		[&"lamplit_robe", _robe("KbB", "Yzw")],
		[&"snuffer_cowl", _snuffer_cowl()],
		[&"snuffer_leathers", _tunic("K1p", "pPv", "Yz")],
		[&"logbook_circlet", _log_circlet()],
		[&"logbook_vestment", _robe("aAw", "nyY")],
		[&"ember_crown", _ember_crown()],
		[&"ember_robe", _robe("rRq", "Yzw")],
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


## A lamp-cage: brass bars over the dome and a flame on top.
static func _cage_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("nyYz", "K12")
	for x: float in [10.0, 16.0, 22.0]:
		p.append(_spike(1, Vector2(x, 12), Vector2(16 + (x - 16) * 0.5, 3.6), 1.0, "K1"))
	p.append(_dot(2, Vector2(16, 2.6), Vector2(1.8, 2.6), "qYzw"))
	return {"parts": p, "hides_hair": true}


static func _wick_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("iaA", "bBc")
	(look.parts as Array).append(_spike(3, Vector2(16, 6), Vector2(19, 0.6), 1.4, "Kia"))
	return look


## A sunrise that never came: rays of brass round a dark dome.
static func _dawnless_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("K12b", "nyY")
	for i: int in range(-2, 3):
		var root: Vector2 = Vector2(16 + i * 3.2, 6)
		var tip: Vector2 = Vector2(16 + i * 5.2, 0.4 + absi(i) * 1.4)
		p.append(_spike(1, root, tip, 1.6, "yYz"))
	p.append(_dot(2, Vector2(16, 7.2), Vector2(2.6, 2.0), "qYz"))
	return {"parts": p, "hides_hair": true}


static func _lamp_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 14.6), Vector2(15, 3.4), "K1b"),
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(16, 12), Vector2(15, 3)], Vector2(7.2, 3.6), "KbB"
		),
		_dot(3, Vector2(16, 11.6), Vector2(8, 1.2), "nyY"),
		_dot(4, Vector2(22.4, 12.6), Vector2(1.6, 2.4), "qYzw"),
	]
	return {"parts": p, "flat_hair": true}


static func _snuffer_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("K1p", "nyY")
	(look.parts as Array).append(_spike(3, Vector2(16, 6), Vector2(16, -0.4), 3.2, "nyY"))
	return look


static func _log_circlet() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 14.4), Vector2(11.6, 2.2), "nyY")]
	p.append(_dot(1, Vector2(16, 10.6), Vector2(4.2, 3.4), "aAw"))
	p.append(_dot(2, Vector2(16, 10.6), Vector2(0.5, 3.0), "nm"))
	return {"parts": p, "flat_hair": true}


static func _ember_crown() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 15), Vector2(11.4, 2.0), "1rR")]
	for i: int in [-2, -1, 0, 1, 2]:
		var at: Vector2 = Vector2(16 + i * 4.6, 11.4 - (2 - absi(i)) * 1.2)
		p.append(_dot(1, at, Vector2(2.0, 2.4), "RqYz"))
	return {"parts": p, "flat_hair": true}
