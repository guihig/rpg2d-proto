class_name GearLooksDusk
extends RefCounted
## Armor looks for GearLooks (same format) found in the Duskmere, all of tier 4: eight
## suits of five pieces and three cloaks. Their pieces on the body are in
## assets/_source/heroes/gear_dusk.txt; the items are in tools/content/dusk_items.gd.
## Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 407
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _uncommon() + _rare() + _epic()


static func _uncommon() -> Array[Array]:
	return [
		# Waxplate: dipped, more than once
		[&"waxplate_helm", _wax_helm()],
		[&"waxplate_pauldrons", {"parts": GearLooksLoot.pauldrons("aAw")}],
		[&"waxplate_coat", _tunic("aAw", "nml", "iaA")],
		[&"waxplate_greaves", {"parts": [], "legs": "iaA"}],
		[&"waxplate_boots", {"parts": [], "boots": "iaw"}],
		# Lamplighter: a flat cap with a badge
		[&"lamplighter_cap", _flat_cap()],
		[&"lamplighter_mantle", {"parts": [GearLooksLoot.mantle("nml")]}],
		[&"lamplighter_vest", _tunic("123", "yYz", "nml")],
		[&"lamplighter_trousers", {"parts": [], "legs": "K12"}],
		[&"lamplighter_boots", {"parts": [], "boots": "Knm"}],
		[&"blackout_cloak", GearLooksLoot.cloak("K12", "23")],
	]


static func _rare() -> Array[Array]:
	return [
		# Candleguard: three lights on the crest, and one of them is always for you
		[&"candleguard_helm", _candle_helm()],
		[&"candleguard_pauldrons", {"parts": GearLooksLoot.pauldrons("234")}],
		[&"candleguard_plate", _tunic("234", "yYz", "aAw")],
		[&"candleguard_greaves", {"parts": [], "legs": "123"}],
		[&"candleguard_sabatons", {"parts": [], "boots": "12Y"}],
		# Mothwing: soft and brown, with eyes in the back
		[&"mothwing_hood", _moth_hood()],
		[&"mothwing_mantle", {"parts": [GearLooksLoot.mantle("lj0")]}],
		[&"mothwing_leathers", _tunic("lj0", "nml", "rRq")],
		[&"mothwing_leggings", {"parts": [], "legs": "nml"}],
		[&"mothwing_boots", {"parts": [], "boots": "mlj"}],
		# Stargazer: a tall hat for a sky that isn't there
		[&"stargazer_hat", _star_hat()],
		[&"stargazer_mantle", {"parts": [GearLooksLoot.mantle("b1B")]}],
		[&"stargazer_robe", _robe("b1B", "yYz")],
		[&"stargazer_hose", {"parts": [], "legs": "Kb1"}],
		[&"stargazer_shoes", {"parts": [], "boots": "b1Y"}],
		[&"evening_cape", GearLooksLoot.cloak("pPq", "qY")],
	]


static func _epic() -> Array[Array]:
	return [
		# Eclipsed: black in the middle, and burning where it ends
		[&"eclipsed_helm", _eclipse_helm()],
		[&"eclipsed_pauldrons", {"parts": GearLooksLoot.pauldrons("K1z")}],
		[&"eclipsed_plate", _tunic("K12", "yYz", "qYz")],
		[&"eclipsed_legplates", {"parts": [], "legs": "K12"}],
		[&"eclipsed_sabatons", {"parts": [], "boots": "K1Y"}],
		# Longshadow: it goes on for a while behind you
		[&"longshadow_hood", _shadow_hood()],
		[&"longshadow_spaulders", {"parts": GearLooksLoot.pauldrons("Kb1")}],
		[&"longshadow_jerkin", _tunic("Kb1", "123", "pPv")],
		[&"longshadow_leggings", {"parts": [], "legs": "Kb1"}],
		[&"longshadow_boots", {"parts": [], "boots": "Kb2"}],
		# Daybreak: what everyone in Wickwater is waiting for
		[&"daybreak_halo", _halo()],
		[&"daybreak_mantle", {"parts": [GearLooksLoot.mantle("qYz")]}],
		[&"daybreak_robe", _robe("EAw", "qYz")],
		[&"daybreak_leggings", {"parts": [], "legs": "aAw"}],
		[&"daybreak_slippers", {"parts": [], "boots": "qYz"}],
		[&"duskfall_cape", GearLooksLoot.cloak("Kb1", "Yz")],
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


static func _candle(at: Vector2, tall: float) -> Array[Dictionary]:
	var top: Vector2 = at - Vector2(0, tall)
	return [
		PuppetParts.limb(HEAD, GEAR + 3, [at, top], Vector2(1.6, 1.5), "aAw"),
		_dot(4, top - Vector2(0, 2), Vector2(1.5, 2.2), "Yzw"),
	]


static func _wax_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("iaAw", "ia")
	for drip: Array in [[7.0, 19.0], [11.0, 16.0], [22.0, 17.0], [25.0, 20.0]]:
		p.append(_spike(2, Vector2(drip[0], 12), Vector2(drip[0], drip[1]), 1.5, "aAw"))
	return {"parts": p, "hides_hair": true}


static func _flat_cap() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 9), Vector2(11.8, 5.6), "nmlj"),
		_dot(2, Vector2(16, 13), Vector2(9.6, 2.0), "nm"),
		_dot(3, Vector2(16, 9.4), Vector2(2.2, 2.2), "yYz"),
	]
	return {"parts": p, "flat_hair": true}


static func _candle_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("1234", "yYz")
	p.append_array(_candle(Vector2(9, 9), 4.0))
	p.append_array(_candle(Vector2(16, 7), 4.4))
	p.append_array(_candle(Vector2(23, 9), 4.0))
	return {"parts": p, "hides_hair": true}


static func _moth_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("mlj0", "nml")
	var parts: Array = look.parts
	for side: float in [-1.0, 1.0]:
		parts.append(_spike(4, Vector2(16 + 3 * side, 6), Vector2(16 + 10 * side, 0), 1.3, "nj"))
		parts.append(_dot(4, Vector2(16 + 6 * side, 8.4), Vector2(2.2, 1.8), "rRq"))
	return look


static func _star_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.limb(
			HEAD, GEAR + 1, [Vector2(16, 11), Vector2(17, 5), Vector2(22, 0)], Vector2(8, 1), "b1B"
		),
		_dot(2, Vector2(16, 12.4), Vector2(14, 2.8), "b1B"),
		_dot(3, Vector2(16, 11), Vector2(8.4, 1.3), "yYz"),
	]
	for spot: Vector2 in [Vector2(13, 7), Vector2(18, 5), Vector2(17, 9)]:
		p.append(_dot(4, spot, Vector2(1, 1), "zw"))
	return {"parts": p, "flat_hair": true}


static func _eclipse_helm() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 11), Vector2(12.6, 10.4), "qYzw")]
	p.append_array(_helm("K123", "yYz"))
	p.append(_dot(3, Vector2(16, 7), Vector2(2.8, 2.8), "Yzw"))
	p.append(_dot(4, Vector2(16.8, 7.2), Vector2(2.1, 2.2), "K1"))
	return {"parts": p, "hides_hair": true}


static func _shadow_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Kb12", "Kb1")
	var parts: Array = look.parts
	parts.append(_spike(4, Vector2(20, 5), Vector2(30, 1), 3.0, "Kb1"))
	for side: float in [-1.0, 1.0]:
		parts.append(_dot(5, Vector2(16 + 4 * side, 10), Vector2(1.2, 1.2), "Pv"))
	return look


static func _halo() -> Dictionary:
	var p: Array[Dictionary] = []
	for i: int in 9:
		var way: Vector2 = Vector2.from_angle(PI + i * PI / 8.0)
		p.append(_spike(0, Vector2(16, 12) + way * 8.0, Vector2(16, 12) + way * 14.0, 1.8, "qYzw"))
	p.append(_dot(1, Vector2(16, 11), Vector2(11, 7.4), "EAww"))
	p.append(_dot(2, Vector2(16, 13.6), Vector2(11.2, 1.8), "yYz"))
	p.append(_dot(3, Vector2(16, 13), Vector2(2.6, 2.6), "zww"))
	return {"parts": p, "flat_hair": true}
