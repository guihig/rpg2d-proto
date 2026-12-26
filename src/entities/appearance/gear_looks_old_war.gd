class_name GearLooksOldWar
extends RefCounted
## Armor looks for GearLooks (same format) of the sets from the Muster Barrow (two of
## four pieces) and the Crownless Hall (three of four, and a cloak). Their pieces on the
## body are drawn in assets/_source/heroes/gear_oldwar.txt; the items are in
## tools/content/barrow_items.gd and hall_items.gd. Icons fill the rows from
## ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 299
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _barrow() + _hall()


static func _barrow() -> Array[Array]:
	return [
		# Last Muster: steel, one shoulder's worth of each side
		[&"muster_helm", _ribbon_kettle()],
		[&"muster_pauldrons", {"parts": GearLooksLoot.pauldrons("bBc")}],
		[&"muster_plate", _tunic("345", "nml", "RBc")],
		[&"muster_boots", {"parts": [], "boots": "234"}],
		# Mourning: black on black, and a candle under it
		[&"mourning_veil", _black_veil()],
		[&"mourning_mantle", {"parts": [GearLooksLoot.mantle("K12")]}],
		[&"mourning_robe", _robe("K12", "Tuw")],
		[&"mourning_slippers", {"parts": [], "boots": "K13"}],
	]


static func _hall() -> Array[Array]:
	return [
		# Standing Guard: polished every day for a hundred years
		[&"standing_helm", _plumed_helm()],
		[&"standing_pauldrons", {"parts": GearLooksLoot.pauldrons("45w")}],
		[&"standing_plate", _tunic("45w", "yYz", "pPv")],
		[&"standing_boots", {"parts": [], "boots": "45w"}],
		# Livery: violet, brass buttons, and a wig
		[&"livery_wig", _powdered_wig()],
		[&"livery_epaulettes", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[&"livery_coat", _tunic("pPv", "yYz", "5ww")],
		[&"livery_pumps", {"parts": [], "boots": "K1z"}],
		# Masquerade: nobody has seen the face under it since the ball
		[&"masque_mask", _gold_mask()],
		[&"masque_ruff", {"parts": [GearLooksLoot.mantle("45w")]}],
		[&"masque_gown", _robe("rRq", "Yzw")],
		[&"masque_slippers", {"parts": [], "boots": "rRz"}],
		# Nobody's own
		[&"throne_drape", GearLooksLoot.cloak("rRq", "zw")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


static func _helm(ramp: String) -> Array[Dictionary]:
	return [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), ramp, {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.5), Vector2(7.6, 4.6), ["head", "h"]),
	]


static func _ribbon_kettle() -> Dictionary:
	var p: Array[Dictionary] = _helm("2345")
	p.append(PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 9, 11, 2), "rRq", ["h"]))
	p.append(PuppetParts.decal(HEAD, GEAR + 1, Rect2(16, 9, 11, 2), "bBc", ["h"]))
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 14), Vector2(14.5, 2.6), "345w"))
	return {"parts": p, "hides_hair": true}


static func _black_veil() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("K12", "12")
	(look.parts as Array).append(
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(9, 6), Vector2(2.8, 2.6), "rRq")
	)
	return look


static func _plumed_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("345w")
	p.append(PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.8), "234", ["h"]))
	p.append(
		PuppetParts.limb(HEAD, GEAR + 2, [Vector2(16, 5), Vector2(20, 1)], Vector2(2.6, 1.8), "pPv")
	)
	return {"parts": p, "hides_hair": true}


static func _powdered_wig() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 11), Vector2(12, 9), "45ww", {"name": "h"}),
		PuppetParts.face_window(Vector2(16, 18.5), Vector2(7.8, 6), ["head", "h"]),
	]
	for side: float in [-1.0, 1.0]:
		for i: int in 3:
			var curl: Vector2 = Vector2(16 + 10.4 * side, 13.0 + i * 4.4)
			p.append(PuppetParts.ball(HEAD, GEAR + 1, curl, Vector2(3, 2.4), "45w"))
	return {"parts": p, "hides_hair": true}


static func _gold_mask() -> Dictionary:
	var p: Array[Dictionary] = []
	p.append(PuppetParts.ball(HEAD, GEAR, Vector2(16, 17), Vector2(10.4, 4.6), "yYzw"))
	for side: float in [-1.0, 1.0]:
		p.append(
			PuppetParts.ball(HEAD, GEAR + 1, Vector2(16 + 4.6 * side, 17), Vector2(2.6, 1.8), "k1")
		)
	p.append(
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(24, 15), Vector2(29, 3)], Vector2(2.2, 0.8), "tTu"
		)
	)
	p.append(
		PuppetParts.limb(
			HEAD, GEAR + 1, [Vector2(23, 15), Vector2(24, 4)], Vector2(2.0, 0.8), "rRq"
		)
	)
	return {"parts": p, "flat_hair": true}
