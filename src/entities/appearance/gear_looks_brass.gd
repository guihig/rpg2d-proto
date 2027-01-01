class_name GearLooksBrass
extends RefCounted
## Armor looks for GearLooks (same format) of the Brass Reach, tier 5: eight suits of five
## pieces and three cloaks. Their pieces on the body are in
## assets/_source/heroes/gear_brass.txt; the items are in tools/content/brass_items.gd.
## Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 475
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _uncommon() + _rare() + _epic()


static func _uncommon() -> Array[Array]:
	return [
		# Rivetplate: gunmetal, brass rivets
		[&"rivetplate_helm", _rivet_helm()],
		[&"rivetplate_pauldrons", {"parts": GearLooksLoot.pauldrons("123")}],
		[&"rivetplate_plate", _tunic("123", "nyY", "yYz")],
		[&"rivetplate_greaves", {"parts": [], "legs": "K12"}],
		[&"rivetplate_boots", {"parts": [], "boots": "K1y"}],
		# Stoker: black leather, scorched orange
		[&"stoker_cap", _stoker_cap()],
		[&"stoker_mantle", {"parts": [GearLooksLoot.mantle("nml")]}],
		[&"stoker_apron", _tunic("nml", "qYz", "K12")],
		[&"stoker_trousers", {"parts": [], "legs": "K12"}],
		[&"stoker_boots", {"parts": [], "boots": "Knm"}],
		[&"soot_cloak", GearLooksLoot.cloak("234", "1K")],
	]


static func _rare() -> Array[Array]:
	return [
		# Gaugeplate: polished brass with a dial on the brow
		[&"gaugeplate_helm", _gauge_helm()],
		[&"gaugeplate_pauldrons", {"parts": GearLooksLoot.pauldrons("nyY")}],
		[&"gaugeplate_plate", _tunic("nyY", "K12", "aAw")],
		[&"gaugeplate_greaves", {"parts": [], "legs": "nyY"}],
		[&"gaugeplate_sabatons", {"parts": [], "boots": "mnY"}],
		# Sootwalker: a sweep's black, copper buckles
		[&"sootwalker_hood", GearLooksLoot.hood("K12", "dD")],
		[&"sootwalker_mantle", {"parts": [GearLooksLoot.mantle("K12")]}],
		[&"sootwalker_leathers", _tunic("K12", "dDY", "12")],
		[&"sootwalker_leggings", {"parts": [], "legs": "K12"}],
		[&"sootwalker_boots", {"parts": [], "boots": "K1d"}],
		# Draftsman: teal and ink
		[&"draftsman_hat", _draft_hat()],
		[&"draftsman_mantle", {"parts": [GearLooksLoot.mantle("tTu")]}],
		[&"draftsman_coat", _robe("tTu", "yYz")],
		[&"draftsman_hose", {"parts": [], "legs": "aAw"}],
		[&"draftsman_shoes", {"parts": [], "boots": "KtY"}],
		[&"smokesignal_cape", GearLooksLoot.cloak("RqY", "Yz")],
	]


static func _epic() -> Array[Array]:
	return [
		# Colossus: grey iron of the works, a red core
		[&"colossus_helm", _colossus_helm()],
		[&"colossus_pauldrons", {"parts": GearLooksLoot.pauldrons("234")}],
		[&"colossus_plate", _tunic("1234", "K12", "rRq")],
		[&"colossus_legplates", {"parts": [], "legs": "123"}],
		[&"colossus_sabatons", {"parts": [], "boots": "124"}],
		# Springheel: leather and brass coils
		[&"springheel_hood", _spring_hood()],
		[&"springheel_spaulders", {"parts": GearLooksLoot.pauldrons("nmy")}],
		[&"springheel_jerkin", _tunic("nmy", "nml", "Yzw")],
		[&"springheel_leggings", {"parts": [], "legs": "Knm"}],
		[&"springheel_boots", {"parts": [], "boots": "nmY"}],
		# Clockwright: a deep teal robe full of little gears
		[&"clockwright_hood", _clock_hood()],
		[&"clockwright_mantle", {"parts": [GearLooksLoot.mantle("TuY")]}],
		[&"clockwright_robe", _robe("tTu", "Yzw")],
		[&"clockwright_leggings", {"parts": [], "legs": "tTu"}],
		[&"clockwright_slippers", {"parts": [], "boots": "tYz"}],
		[&"steamveil_cape", GearLooksLoot.cloak("34w", "aw")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


static func _dot(layer: int, at: Vector2, size: Vector2, ramp: String) -> Dictionary:
	return PuppetParts.ball(HEAD, GEAR + layer, at, size, ramp)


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


static func _rivet_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("K123", "nyY")
	p.append(PuppetParts.decal(HEAD, GEAR + 2, Rect2(14.6, 3, 3, 10), "nyY", ["h"]))
	for x: float in [8.0, 12.0, 20.0, 24.0]:
		p.append(_dot(3, Vector2(x, 13), Vector2(0.9, 0.9), "Yz"))
	return {"parts": p, "hides_hair": true}


static func _stoker_cap() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 10), Vector2(11.4, 7.4), "K12"),
		_dot(2, Vector2(16, 14), Vector2(11.4, 1.8), "nml"),
		_dot(3, Vector2(9, 13), Vector2(2.4, 1.6), "qY"),
	]
	return {"parts": p, "flat_hair": true}


static func _gauge_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("mnyY", "K12")
	p.append(_dot(2, Vector2(16, 6.4), Vector2(3.4, 3.4), "aAw"))
	p.append(_spike(3, Vector2(16, 6.6), Vector2(18, 4.6), 0.6, "R"))
	return {"parts": p, "hides_hair": true}


static func _draft_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 9), Vector2(8.4, 6), "tTu"),
		_dot(2, Vector2(16, 12.6), Vector2(14.6, 2.6), "tTu"),
		_dot(3, Vector2(16, 11), Vector2(8.6, 1.1), "yYz"),
	]
	return {"parts": p, "flat_hair": true}


static func _colossus_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("1234", "rRq")
	for side: float in [-1.0, 1.0]:
		p.append(_dot(2, Vector2(16 + 10 * side, 16), Vector2(2.6, 3), "234"))
		p.append(_dot(3, Vector2(16 + 10 * side, 16), Vector2(1.2, 1.4), "Rq"))
	p.append(_spike(2, Vector2(16, 6), Vector2(16, 1), 2.6, "123"))
	return {"parts": p, "hides_hair": true}


static func _spring_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Knm", "nmy")
	var parts: Array = look.parts
	for side: float in [-1.0, 1.0]:
		parts.append(_dot(3, Vector2(16 + 5 * side, 8), Vector2(2.4, 2.4), "yYz"))
		parts.append(_dot(4, Vector2(16 + 5 * side, 8), Vector2(1.2, 1.2), "Tu"))
	return look


static func _clock_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("tTu", "yYz")
	var parts: Array = look.parts
	parts.append(_dot(3, Vector2(16, 8.4), Vector2(3, 3), "yYz"))
	parts.append(_dot(4, Vector2(16, 8.4), Vector2(2, 2), "aw"))
	parts.append(_spike(5, Vector2(16, 8.4), Vector2(16, 6.8), 0.5, "K"))
	return look
