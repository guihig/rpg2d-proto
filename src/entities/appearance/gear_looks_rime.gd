class_name GearLooksRime
extends RefCounted
## Armor looks for GearLooks (same format) found in the Rimelands: eight suits of five
## pieces and three cloaks. Their pieces on the body are in
## assets/_source/heroes/gear_rime.txt; the items are in tools/content/rime_items.gd.
## Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 314
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _uncommon() + _rare() + _epic()


static func _uncommon() -> Array[Array]:
	return [
		# Stovewood: red wool and sheepskin, for people who work outside anyway
		[&"stovewood_cap", _flap_cap()],
		[&"stovewood_mantle", {"parts": GearLooksLoot.pauldrons("aAw")}],
		[&"stovewood_coat", _tunic("rRq", "nml", "aAw")],
		[&"stovewood_trousers", {"parts": [], "legs": "678"}],
		[&"stovewood_boots", {"parts": [], "boots": "nma"}],
		# Icebreaker: iron scales, riveted by people in mittens
		[&"icebreaker_helm", _wedge_helm()],
		[&"icebreaker_pauldrons", {"parts": GearLooksLoot.pauldrons("234")}],
		[&"icebreaker_coat", _tunic("345", "nml", "789")],
		[&"icebreaker_greaves", {"parts": [], "legs": "234"}],
		[&"icebreaker_boots", {"parts": [], "boots": "123"}],
		[&"snowdrift_cloak", GearLooksLoot.cloak("45w", "wc")],
	]


static func _rare() -> Array[Array]:
	return [
		# Lakewarden: dark steel, a visor of ice
		[&"lakewarden_helm", _visor_helm()],
		[&"lakewarden_pauldrons", {"parts": GearLooksLoot.pauldrons("12c")}],
		[&"lakewarden_plate", _tunic("234", "yYz", "Bcu")],
		[&"lakewarden_greaves", {"parts": [], "legs": "123"}],
		[&"lakewarden_sabatons", {"parts": [], "boots": "13c"}],
		# Hushfeather: an owl's worth of silence
		[&"hushfeather_hood", _owl_hood()],
		[&"hushfeather_mantle", {"parts": [GearLooksLoot.mantle("45w")]}],
		[&"hushfeather_vest", _tunic("345", "yYz", "5ww")],
		[&"hushfeather_leggings", {"parts": [], "legs": "345"}],
		[&"hushfeather_boots", {"parts": [], "boots": "4wY"}],
		# Pilgrim: the color you can see from the next step
		[&"pilgrim_hat", _pilgrim_hat()],
		[&"pilgrim_mantle", {"parts": [GearLooksLoot.mantle("iaA")]}],
		[&"pilgrim_robe", _robe("rRq", "Yzw")],
		[&"pilgrim_hose", {"parts": [], "legs": "rRY"}],
		[&"pilgrim_sandals", {"parts": [], "boots": "nlj"}],
		[&"sealskin_cape", GearLooksLoot.cloak("234", "aA")],
	]


static func _epic() -> Array[Array]:
	return [
		# Wintersteel: the cold does not come through it. It comes from it.
		[&"wintersteel_helm", _ice_crown_helm()],
		[&"wintersteel_pauldrons", {"parts": GearLooksLoot.pauldrons("Bcu")}],
		[&"wintersteel_plate", _tunic("Bcu", "45w", "cuw")],
		[&"wintersteel_legplates", {"parts": [], "legs": "bBc"}],
		[&"wintersteel_sabatons", {"parts": [], "boots": "Bcu"}],
		# Whitemaw: a bear, more or less
		[&"whitemaw_hood", _bear_hood()],
		[&"whitemaw_spaulders", {"parts": GearLooksLoot.pauldrons("45w")}],
		[&"whitemaw_jerkin", _tunic("45w", "nml", "Bcu")],
		[&"whitemaw_leggings", {"parts": [], "legs": "35w"}],
		[&"whitemaw_boots", {"parts": [], "boots": "45w"}],
		# Skyweave: green, teal and violet, never the same twice
		[&"skyweave_circlet", _sky_circlet()],
		[&"skyweave_mantle", {"parts": [GearLooksLoot.mantle("ThH")]}],
		[&"skyweave_robe", _robe("pPv", "ThH")],
		[&"skyweave_leggings", {"parts": [], "legs": "pPT"}],
		[&"skyweave_slippers", {"parts": [], "boots": "PTH"}],
		[&"aurora_cape", GearLooksLoot.cloak("pPv", "hH")],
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


## Spikes of `ramp` standing on a brow: one per [x, top].
static func _spikes(spots: Array, ramp: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for spot: Array in spots:
		var root: Vector2 = Vector2(lerpf(16.0, spot[0], 0.84), 11)
		out.append(
			PuppetParts.limb(
				HEAD, GEAR + 2, [root, Vector2(spot[0], spot[1])], Vector2(2.4, 0.7), ramp
			)
		)
	return out


static func _flap_cap() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 9.6), Vector2(11, 7.6), "rRRq"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 13.4), Vector2(11.4, 2.8), "iaAw"),
	]
	for side: float in [-1.0, 1.0]:
		var top: Vector2 = Vector2(16 + 9.6 * side, 14)
		p.append(
			PuppetParts.limb(
				HEAD, GEAR + 3, [top, top + Vector2(0.4 * side, 8)], Vector2(3, 2.4), "iaAw"
			)
		)
	return {"parts": p, "flat_hair": true}


static func _wedge_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("2345w", "nml")
	p.append(
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(16, 12), Vector2(16, 1)], Vector2(3.6, 0.8), "45w"
		)
	)
	return {"parts": p, "hides_hair": true}


static func _visor_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("1234", "yYz")
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 16), Vector2(8.4, 2.6), "Bcuw"))
	p.append_array(_spikes([[16.0, 0.5]], "Bcu"))
	return {"parts": p, "hides_hair": true}


static func _owl_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("345w", "yYz")
	var parts: Array = look.parts
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = Vector2(16 + 4.6 * side, 8)
		parts.append(PuppetParts.ball(HEAD, GEAR + 3, eye, Vector2(3.6, 3.4), "aAw"))
		parts.append(PuppetParts.ball(HEAD, GEAR + 4, eye, Vector2(1.8, 1.8), "Yz"))
		parts.append(PuppetParts.ball(HEAD, GEAR + 5, eye, Vector2(0.8, 0.8), "K"))
		var tuft: Vector2 = Vector2(16 + 8 * side, 5)
		parts.append(
			PuppetParts.limb(
				HEAD, GEAR + 3, [tuft, tuft + Vector2(2 * side, -5)], Vector2(2, 0.7), "45w"
			)
		)
	parts.append(
		PuppetParts.limb(
			HEAD, GEAR + 5, [Vector2(16, 8), Vector2(16, 12)], Vector2(1.6, 0.6), "yYz"
		)
	)
	return look


static func _pilgrim_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 13.4), Vector2(14.5, 3.4), "yYz0"),
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(16, 12), Vector2(16, 3.6)], Vector2(8.4, 2.2), "yYz0"
		),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 3.4), Vector2(3.4, 1.8), "5w"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(26, 18), Vector2(1.8, 2), "yYz"),
	]
	return {"parts": p, "flat_hair": true}


static func _ice_crown_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("bBcu", "uw")
	p.append_array(
		_spikes([[6.0, 4.0], [10.6, 1.0], [16.0, 3.0], [21.4, 1.0], [26.0, 4.0]], "Bcuw")
	)
	return {"parts": p, "hides_hair": true}


static func _bear_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("345w", "45w")
	var parts: Array = look.parts
	parts.append(PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 9), Vector2(4, 2.8), "5w"))
	parts.append(PuppetParts.ball(HEAD, GEAR + 4, Vector2(16, 7.6), Vector2(1.6, 1.1), "K"))
	for side: float in [-1.0, 1.0]:
		parts.append(
			PuppetParts.ball(HEAD, GEAR + 3, Vector2(16 + 8 * side, 3.6), Vector2(3, 2.8), "45w")
		)
		parts.append(
			PuppetParts.ball(HEAD, GEAR + 4, Vector2(16 + 6 * side, 6.6), Vector2(0.9, 1), "K")
		)
		for x: float in [3.0, 6.0]:
			var root: Vector2 = Vector2(16 + x * side, 11.6)
			parts.append(
				PuppetParts.limb(
					HEAD, GEAR + 5, [root, root + Vector2(0, 3.4)], Vector2(1.1, 0.4), "Aw"
				)
			)
	return look


static func _sky_circlet() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 14), Vector2(11.6, 2.2), "pPv")
	]
	var ribbon: Array[Vector2] = [
		Vector2(4, 12), Vector2(9, 5), Vector2(15, 8), Vector2(21, 3), Vector2(28, 8)
	]
	for i: int in 4:
		var ramp: String = ["GhH", "ThH", "TuH", "Pvw"][i]
		p.append(PuppetParts.limb(HEAD, GEAR + 1, [ribbon[i], ribbon[i + 1]], Vector2(2, 2), ramp))
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 14), Vector2(2, 2), "Hw"))
	return {"parts": p}
