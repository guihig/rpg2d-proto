class_name GearLooksTide
extends RefCounted
## Armor looks for GearLooks (same format) found in the Undertide: eleven suits of five
## pieces and three cloaks, the first three suits of tier 3 and the rest of tier 4. Their
## pieces on the body are in assets/_source/heroes/gear_tide.txt; the items are in
## tools/content/tide_items.gd. Icons fill the rows from ICON_ROW on: append new looks at
## the end.

const ICON_ROW: int = 358
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _coast() + _uncommon() + _rare() + _epic()


## Tier 3: the Coral Steps and the Pearlfields.
static func _coast() -> Array[Array]:
	return [
		# Reefwarden: a suit the reef has moved into
		[&"reefwarden_helm", _reef_helm()],
		[&"reefwarden_pauldrons", {"parts": GearLooksLoot.pauldrons("RqS")}],
		[&"reefwarden_plate", _tunic("RqS", "nml", "aAw")],
		[&"reefwarden_greaves", {"parts": [], "legs": "rRq"}],
		[&"reefwarden_sabatons", {"parts": [], "boots": "rqS"}],
		# Pufferskin: yellow, spiny, one bad mood from round
		[&"pufferskin_cap", _puffer_cap()],
		[&"pufferskin_mantle", {"parts": [GearLooksLoot.mantle("yYz")]}],
		[&"pufferskin_vest", _tunic("yYz", "nml", "aAw")],
		[&"pufferskin_leggings", {"parts": [], "legs": "nml"}],
		[&"pufferskin_boots", {"parts": [], "boots": "dYz"}],
		# Nacre: a shell for a crown
		[&"nacre_crown", _nacre_crown()],
		[&"nacre_mantle", {"parts": [GearLooksLoot.mantle("vEw")]}],
		[&"nacre_robe", _robe("5Ew", "Pvw")],
		[&"nacre_hose", {"parts": [], "legs": "PvE"}],
		[&"nacre_slippers", {"parts": [], "boots": "vEw"}],
	]


static func _uncommon() -> Array[Array]:
	return [
		# Hullplate: riveted out of a ship's side
		[&"hullplate_helm", _hull_helm()],
		[&"hullplate_pauldrons", {"parts": GearLooksLoot.pauldrons("fsD")}],
		[&"hullplate_coat", _tunic("fsD", "123", "234")],
		[&"hullplate_greaves", {"parts": [], "legs": "nfs"}],
		[&"hullplate_boots", {"parts": [], "boots": "12s"}],
		# Shipwright: a bandana and a pencil
		[&"shipwright_bandana", _bandana()],
		[&"shipwright_mantle", {"parts": [GearLooksLoot.mantle("nml")]}],
		[&"shipwright_vest", _tunic("nml", "yYz", "1Bc")],
		[&"shipwright_trousers", {"parts": [], "legs": "b1B"}],
		[&"shipwright_boots", {"parts": [], "boots": "Knm"}],
		[&"sailcloth_cloak", GearLooksLoot.cloak("aAw", "qR")],
	]


static func _rare() -> Array[Array]:
	return [
		# Broadside: gun iron under a red plume
		[&"broadside_helm", _plume_helm()],
		[&"broadside_pauldrons", {"parts": GearLooksLoot.pauldrons("123")}],
		[&"broadside_plate", _tunic("K12", "yYz", "rRq")],
		[&"broadside_greaves", {"parts": [], "legs": "K12"}],
		[&"broadside_sabatons", {"parts": [], "boots": "K1Y"}],
		# Inkrunner: black, and violet in the folds
		[&"inkrunner_hood", _ink_hood()],
		[&"inkrunner_mantle", {"parts": [GearLooksLoot.mantle("KpP")]}],
		[&"inkrunner_leathers", _tunic("K12", "yYz", "pPv")],
		[&"inkrunner_leggings", {"parts": [], "legs": "K1p"}],
		[&"inkrunner_boots", {"parts": [], "boots": "KpP"}],
		# Purser: everything in it is accounted for
		[&"purser_hat", _tricorne()],
		[&"purser_mantle", {"parts": [GearLooksLoot.mantle("b1B")]}],
		[&"purser_coat", _robe("b1B", "yYz")],
		[&"purser_hose", {"parts": [], "legs": "aAw"}],
		[&"purser_shoes", {"parts": [], "boots": "K1Y"}],
		[&"signal_cape", GearLooksLoot.cloak("rRq", "Yz")],
	]


static func _epic() -> Array[Array]:
	return [
		# Bellwrought: a small diving bell, worn
		[&"bellwrought_helm", _bell_helm()],
		[&"bellwrought_pauldrons", {"parts": GearLooksLoot.pauldrons("dYz")}],
		[&"bellwrought_plate", _tunic("fdY", "nml", "Tuw")],
		[&"bellwrought_legplates", {"parts": [], "legs": "fdY"}],
		[&"bellwrought_sabatons", {"parts": [], "boots": "12Y"}],
		# Gulpjaw: you look out from between the teeth
		[&"gulpjaw_hood", _jaw_hood()],
		[&"gulpjaw_spaulders", {"parts": GearLooksLoot.pauldrons("b1B")}],
		[&"gulpjaw_jerkin", _tunic("b1B", "nml", "Tuw")],
		[&"gulpjaw_leggings", {"parts": [], "legs": "Kb1"}],
		[&"gulpjaw_boots", {"parts": [], "boots": "b1w"}],
		# Glimmerveil: a jellyfish that agreed to it
		[&"glimmerveil_hood", _jelly_hood()],
		[&"glimmerveil_mantle", {"parts": [GearLooksLoot.mantle("PvE")]}],
		[&"glimmerveil_robe", _robe("pPv", "Tuw")],
		[&"glimmerveil_leggings", {"parts": [], "legs": "pPv"}],
		[&"glimmerveil_slippers", {"parts": [], "boots": "PTu"}],
		[&"nightwater_cape", GearLooksLoot.cloak("Kb1", "uH")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


static func _dot(layer: int, at: Vector2, r: Vector2, ramp: String) -> Dictionary:
	return PuppetParts.ball(HEAD, GEAR + layer, at, r, ramp)


static func _spike(layer: int, from: Vector2, to: Vector2, wide: float, ramp: String) -> Dictionary:
	return PuppetParts.limb(HEAD, GEAR + layer, [from, to], Vector2(wide, 0.7), ramp)


## A helm in `ramp` with the face open and a band over the brow.
static func _helm(ramp: String, band: String) -> Array[Dictionary]:
	return [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), ramp, {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.8), band, ["h"]),
	]


static func _reef_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("rRqS", "aAw")
	for branch: Array in [[8.0, 3.0], [16.0, 0.0], [24.0, 3.0]]:
		var tip: Vector2 = Vector2(branch[0], branch[1])
		p.append(_spike(2, Vector2(lerpf(16.0, tip.x, 0.7), 10), tip, 2.0, "RqS"))
		p.append(_spike(2, tip + Vector2(0, 4), tip + Vector2(3.4, 1), 1.4, "RqS"))
	return {"parts": p, "hides_hair": true}


static func _puffer_cap() -> Dictionary:
	var p: Array[Dictionary] = [_dot(1, Vector2(16, 10), Vector2(11.4, 8), "yYzz")]
	for side: float in [-1.0, 1.0]:
		p.append(_dot(3, Vector2(16 + 5 * side, 9), Vector2(2.8, 2.6), "5w"))
		p.append(_dot(4, Vector2(16 + 5 * side, 9.4), Vector2(1.1, 1.1), "K"))
		for y: float in [4.0, 9.0]:
			var root: Vector2 = Vector2(16 + (8 + y * 0.2) * side, y + 2)
			p.append(_spike(0, root, root + Vector2(4.6 * side, -3.4), 1.6, "aAw"))
	p.append(_spike(0, Vector2(16, 4), Vector2(16, -1), 1.6, "aAw"))
	return {"parts": p, "flat_hair": true}


static func _nacre_crown() -> Dictionary:
	var p: Array[Dictionary] = [_dot(2, Vector2(16, 14), Vector2(11.4, 2.2), "Pvw")]
	for i: int in range(-2, 3):
		var tip: Vector2 = Vector2(16 + i * 5.2, 1.6 + absi(i) * 2.0)
		p.append(_spike(1, Vector2(16 + i * 2.0, 13), tip, 2.8, "vEww"))
		p.append(_dot(1, tip + Vector2(0, 1), Vector2(2.6, 2.2), "Eww"))
	p.append(_dot(3, Vector2(16, 12), Vector2(2.6, 2.6), "4Eww"))
	return {"parts": p}


static func _hull_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("nfsD", "123")
	p.append(PuppetParts.decal(HEAD, GEAR + 2, Rect2(14.6, 3, 3, 10), "123", ["h"]))
	for x: float in [8.0, 12.0, 20.0, 24.0]:
		p.append(_dot(3, Vector2(x, 13), Vector2(0.9, 0.9), "5w"))
	return {"parts": p, "hides_hair": true}


static func _bandana() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 10), Vector2(11.4, 7.4), "b1Bc"),
		_dot(2, Vector2(16, 14), Vector2(11.4, 1.8), "1Bc"),
		_spike(4, Vector2(23, 15), Vector2(28, 6), 1.3, "yYz"),
		_spike(0, Vector2(6, 13), Vector2(1, 19), 2.4, "b1B"),
	]
	for spot: Vector2 in [Vector2(10, 8), Vector2(16, 6), Vector2(21, 9), Vector2(14, 10)]:
		p.append(_dot(3, spot, Vector2(1, 1), "w"))
	return {"parts": p, "flat_hair": true}


static func _plume_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("K123", "yYz")
	p.append(_spike(3, Vector2(16, 5), Vector2(25, 0), 3.4, "rRq"))
	p.append(_spike(3, Vector2(24, 0.6), Vector2(29, 7), 2.4, "rRq"))
	return {"parts": p, "hides_hair": true}


static func _ink_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("K12", "pPv")
	var parts: Array = look.parts
	parts.append(_dot(3, Vector2(16, 9), Vector2(2.6, 1.9), "Pvw"))
	parts.append(_dot(4, Vector2(16, 9), Vector2(1, 1.4), "K"))
	return look


static func _tricorne() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 9), Vector2(9, 6.4), "b1B"),
		_dot(2, Vector2(16, 12.4), Vector2(14.4, 3), "yYz"),
		_dot(3, Vector2(16, 11.4), Vector2(14, 2.8), "b1B"),
		_spike(3, Vector2(5, 11), Vector2(1, 5), 2.8, "b1B"),
		_spike(3, Vector2(27, 11), Vector2(31, 5), 2.8, "b1B"),
		_dot(4, Vector2(16, 10), Vector2(2.2, 2.2), "yYz"),
	]
	return {"parts": p, "flat_hair": true}


static func _bell_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("fdDY", "yYz")
	p.append(_dot(2, Vector2(16, 3), Vector2(2.8, 1.8), "yYz"))
	for side: float in [-1.0, 1.0]:
		p.append(_dot(2, Vector2(16 + 10 * side, 16), Vector2(2.6, 3), "yYz"))
		p.append(_dot(3, Vector2(16 + 10 * side, 16), Vector2(1.2, 1.4), "K1"))
	return {"parts": p, "hides_hair": true}


static func _jaw_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Kb1B", "b1B")
	var parts: Array = look.parts
	for side: float in [-1.0, 1.0]:
		parts.append(_dot(3, Vector2(16 + 6.4 * side, 7.4), Vector2(2.2, 2.2), "Yz"))
		parts.append(_dot(4, Vector2(16 + 6.4 * side, 7.8), Vector2(0.9, 1), "K"))
	for x: float in [7.0, 11.0, 16.0, 21.0, 25.0]:
		parts.append(_spike(5, Vector2(x, 11.4), Vector2(x, 16), 1.5, "Aww"))
	parts.append(_spike(4, Vector2(16, 5), Vector2(19, 0.6), 1.0, "1B"))
	parts.append(_dot(5, Vector2(20.6, 1.8), Vector2(2.4, 2.2), "uHw"))
	return look


static func _jelly_hood() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(2, Vector2(16, 9.4), Vector2(12, 7.4), "pPvE"),
		_dot(3, Vector2(12, 6), Vector2(3, 1.6), "Ew"),
	]
	for i: int in 7:
		var x: float = 5.0 + i * 3.7
		p.append(_dot(3, Vector2(x, 14), Vector2(1.3, 1.3), "uw"))
		if i in [0, 1, 5, 6]:
			var low: Vector2 = Vector2(x + 0.8 * (1 if i > 3 else -1), 24 - (i % 2) * 3)
			p.append(_spike(1, Vector2(x, 14), low, 1.2, "Pvu" if i % 2 == 0 else "Tuw"))
	return {"parts": p, "flat_hair": true}
