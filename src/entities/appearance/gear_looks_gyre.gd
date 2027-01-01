class_name GearLooksGyre
extends RefCounted
## Armor looks for GearLooks (same format) of the Eye of the Storm, the Skyfold's raid: three
## sets of five and a cloak, then its legendary armor, two pieces per class. Their pieces on the
## body are in assets/_source/heroes/gear_gyre.txt; the items are in
## tools/content/gyre_items.gd. Icons fill the right half of the rows from ICON_ROW on: append
## new looks at the end.

const ICON_ROW: int = 231
const ICON_COLUMN: int = 16
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _sets() + _legends()


static func _sets() -> Array[Array]:
	return [
		# Anchorhold: iron that stays where it is put, sea-green where the sea was
		[&"anchorhold_helm", _anchor_helm()],
		[&"anchorhold_pauldrons", {"parts": GearLooksLoot.pauldrons("234")}],
		[&"anchorhold_plate", _tunic("234", "K12", "tTu")],
		[&"anchorhold_greaves", {"parts": [], "legs": "123"}],
		[&"anchorhold_sabatons", {"parts": [], "boots": "K23"}],
		# Galerunner: pale hide, sewn close, a red scarf
		[&"galerunner_hood", GearLooksLoot.hood("mla", "rRq")],
		[&"galerunner_spaulders", {"parts": GearLooksLoot.pauldrons("mla")}],
		[&"galerunner_jerkin", _tunic("mla", "rRq", "nm")],
		[&"galerunner_leggings", {"parts": [], "legs": "nml"}],
		[&"galerunner_boots", {"parts": [], "boots": "rRq"}],
		# Weatherwise: a fine day, with a yellow hem
		[&"weatherwise_cowl", GearLooksLoot.hood("Bcu", "Yz")],
		[&"weatherwise_mantle", {"parts": [GearLooksLoot.mantle("45w")]}],
		[&"weatherwise_robe", _robe("Bcu", "Yz")],
		[&"weatherwise_leggings", {"parts": [], "legs": "bBc"}],
		[&"weatherwise_slippers", {"parts": [], "boots": "yYz"}],
		# What nobody came for
		[&"unclaimed_cloak", GearLooksLoot.cloak("mRq", "Yz")],
	]


static func _legends() -> Array[Array]:
	return [
		[&"eyewall_helm", _eyewall_helm()],
		[&"eyewall_plate", _tunic("K23", "5w", "cuw")],
		[&"headwind_jerkin", _tunic("tTu", "5ww", "Yz")],
		[&"longwind_cloak", GearLooksLoot.cloak("Bcu", "ww")],
		[&"stormcellar_hat", _storm_hat()],
		[&"stormcellar_robe", _robe("123", "Yz")],
		[&"downdraft_cowl", _downdraft_cowl()],
		[&"downdraft_leathers", _tunic("KKb", "cu", "cu")],
		[&"kitecaller_circlet", _kite_circlet()],
		[&"kitecaller_vestment", _robe("rRq", "cu")],
		[&"rainbearer_crown", _rain_crown()],
		[&"rainbearer_robe", _robe("gGh", "cu")],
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


## An anchor for a crest: a shank and two flukes that curl up.
static func _anchor_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("2345", "tTu")
	p.append(_spike(1, Vector2(16, 10), Vector2(16, 0.6), 1.6, "tTu"))
	for side: int in [-1, 1]:
		p.append(_spike(1, Vector2(16, 9.6), Vector2(16 + side * 6, 4.4), 1.5, "tTu"))
	return {"parts": p, "hides_hair": true}


## Storm grey with one white streak going round and round it.
static func _eyewall_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("K234", "5ww")
	for i: int in 9:
		var t: float = TAU * i / 7.0
		var r: float = 0.8 + i * 0.55
		p.append(_dot(2, Vector2(16 + cos(t) * r, 6.6 + sin(t) * r * 0.7), Vector2(1, 1), "uw"))
	return {"parts": p, "hides_hair": true}


static func _storm_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 14.6), Vector2(15, 3.4), "123"),
		_dot(2, Vector2(11, 8), Vector2(6, 5), "2345"),
		_dot(2, Vector2(20, 8.6), Vector2(6, 4.6), "234"),
		_dot(3, Vector2(16, 5), Vector2(6, 4.6), "345w"),
		_spike(4, Vector2(18, 10), Vector2(15, 14), 1.4, "Yz"),
		_spike(4, Vector2(15, 14), Vector2(18, 18), 1.2, "Yz"),
	]
	return {"parts": p, "flat_hair": true}


static func _downdraft_cowl() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("KKb", "cu")
	(look.parts as Array).append(_spike(3, Vector2(16, 6), Vector2(21, 1.0), 3.0, "Kbc"))
	return look


static func _kite_circlet() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 14.4), Vector2(11.6, 2.2), "yYz")]
	p.append(_spike(1, Vector2(16, 13.4), Vector2(16, 4.4), 3.4, "rRq"))
	p.append(_spike(2, Vector2(13.4, 10), Vector2(18.6, 10), 1.0, "cu"))
	return {"parts": p, "flat_hair": true}


static func _rain_crown() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 15), Vector2(11.4, 2.0), "gGh")]
	for i: int in [-2, -1, 0, 1, 2]:
		var at: Vector2 = Vector2(16 + i * 4.6, 11.4 - (2 - absi(i)) * 1.2)
		p.append(_dot(1, at, Vector2(1.8, 2.6), "GhH" if i % 2 == 0 else "Bcuw"))
	return {"parts": p, "flat_hair": true}
