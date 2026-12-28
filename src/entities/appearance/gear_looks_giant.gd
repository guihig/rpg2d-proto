class_name GearLooksGiant
extends RefCounted
## Armor looks for GearLooks (same format) of Giantsfall, tier 5: the Brass Reach's rare and
## epic shapes in the giant's colors, eight suits and two capes. Their pieces on the body are
## in assets/_source/heroes/gear_giant.txt; the items are in tools/content/giant_items.gd.
## Icons fill the rows from ICON_ROW on: append new looks at the end. Written by
## .tmp/gf2/looks.py.

const ICON_ROW: int = 190
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _rare() + _epic()


static func _rare() -> Array[Array]:
	return [
		# Ribplate: giant's bone, sod brown
		[&"ribplate_helm", _rib_helm()],
		[&"ribplate_pauldrons", {"parts": GearLooksLoot.pauldrons("345")}],
		[&"ribplate_cuirass", _tunic("345", "nml", "45E")],
		[&"ribplate_greaves", {"parts": [], "legs": "345"}],
		[&"ribplate_sabatons", {"parts": [], "boots": "235"}],
		# Fleecewalker: white fleece over hide
		[&"fleecewalker_hood", GearLooksLoot.hood("34w", "FS")],
		[&"fleecewalker_mantle", {"parts": [GearLooksLoot.mantle("34w")]}],
		[&"fleecewalker_jerkin", _tunic("34w", "FS5", "4w")],
		[&"fleecewalker_leggings", {"parts": [], "legs": "34w"}],
		[&"fleecewalker_boots", {"parts": [], "boots": "34F"}],
		# Moorweaver: marrowcap pink and bone
		[&"moorweaver_hat", _moor_hat()],
		[&"moorweaver_mantle", {"parts": [GearLooksLoot.mantle("rqS")]}],
		[&"moorweaver_robe", _robe("rqS", "345")],
		[&"moorweaver_hose", {"parts": [], "legs": "aAw"}],
		[&"moorweaver_shoes", {"parts": [], "boots": "Kr4"}],
		[&"bonebell_cape", GearLooksLoot.cloak("45w", "ww")],
	]


static func _epic() -> Array[Array]:
	return [
		# Skyforged: skyiron blue, a red heart
		[&"skyforged_helm", _sky_helm()],
		[&"skyforged_pauldrons", {"parts": GearLooksLoot.pauldrons("Bcw")}],
		[&"skyforged_plate", _tunic("bBcw", "KbB", "rRq")],
		[&"skyforged_legplates", {"parts": [], "legs": "bBc"}],
		[&"skyforged_sabatons", {"parts": [], "boots": "bBw"}],
		# Browstalker: brow grey and fleece
		[&"browstalker_hood", _brow_hood()],
		[&"browstalker_spaulders", {"parts": GearLooksLoot.pauldrons("234")}],
		[&"browstalker_jerkin", _tunic("234", "23l", "5ww")],
		[&"browstalker_leggings", {"parts": [], "legs": "K23"}],
		[&"browstalker_boots", {"parts": [], "boots": "235"}],
		# Dreamweave: the violet of loose dreams
		[&"dreamweave_hood", _dream_hood()],
		[&"dreamweave_mantle", {"parts": [GearLooksLoot.mantle("Pvc")]}],
		[&"dreamweave_robe", _robe("pPv", "cuw")],
		[&"dreamweave_leggings", {"parts": [], "legs": "pPv"}],
		[&"dreamweave_slippers", {"parts": [], "boots": "pcu"}],
		[&"heartbeat_cape", GearLooksLoot.cloak("rRq", "Rq")],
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


static func _rib_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("2345", "nml")
	p.append(_dot(2, Vector2(16, 6.4), Vector2(3.4, 3.4), "45E"))
	p.append(_spike(3, Vector2(16, 6.6), Vector2(18, 4.6), 0.6, "R"))
	return {"parts": p, "hides_hair": true}


static func _moor_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 9), Vector2(8.4, 6), "rqS"),
		_dot(2, Vector2(16, 12.6), Vector2(14.6, 2.6), "rqS"),
		_dot(3, Vector2(16, 11), Vector2(8.6, 1.1), "345"),
	]
	return {"parts": p, "flat_hair": true}


static func _sky_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("bBcw", "rRq")
	for side: float in [-1.0, 1.0]:
		p.append(_dot(2, Vector2(16 + 10 * side, 16), Vector2(2.6, 3), "Bcw"))
		p.append(_dot(3, Vector2(16 + 10 * side, 16), Vector2(1.2, 1.4), "Rq"))
	p.append(_spike(2, Vector2(16, 6), Vector2(16, 1), 2.6, "bBc"))
	return {"parts": p, "hides_hair": true}


static func _brow_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("K23", "234")
	var parts: Array = look.parts
	for side: float in [-1.0, 1.0]:
		parts.append(_dot(3, Vector2(16 + 5 * side, 8), Vector2(2.4, 2.4), "45w"))
		parts.append(_dot(4, Vector2(16 + 5 * side, 8), Vector2(1.2, 1.2), "K1"))
	return look


static func _dream_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("pPv", "ycu")
	var parts: Array = look.parts
	parts.append(_dot(3, Vector2(16, 8.4), Vector2(3, 3), "ycu"))
	parts.append(_dot(4, Vector2(16, 8.4), Vector2(2, 2), "aw"))
	parts.append(_spike(5, Vector2(16, 8.4), Vector2(16, 6.8), 0.5, "K"))
	return look
