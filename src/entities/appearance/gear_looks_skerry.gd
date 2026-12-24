class_name GearLooksSkerry
extends RefCounted
## Armor looks for GearLooks (same format) found in the Skerrows: four suits of five
## pieces, two uncommon and two rare, and two cloaks. Their pieces on the body are in
## assets/_source/heroes/gear_skerry.txt; the items are in
## tools/content/skerry_items.gd. Icons fill the rows from ICON_ROW on: append new
## looks at the end.

const ICON_ROW: int = 139
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return [
		# Oilskin: tarred yellow cloth against the spray
		[&"oilskin_hat", _brimmed_hat("yYz", "nml")],
		[&"oilskin_shoulders", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[&"oilskin_coat", _tunic("yYz", "nml", "m0")],
		[&"oilskin_trousers", {"parts": [], "legs": "nyY"}],
		[&"oilskin_boots", {"parts": [], "boots": "123"}],
		# Saltwool: thick knits, sea blue on cream
		[&"saltwool_hood", GearLooksLoot.hood("iaA", "bBc")],
		[&"saltwool_shawl", {"parts": [GearLooksLoot.mantle("bBc")]}],
		[&"saltwool_robe", _robe("iaA", "bBc")],
		[&"saltwool_leggings", {"parts": [], "legs": "bBc"}],
		[&"saltwool_socks", {"parts": [], "boots": "aAw"}],
		# Bellwright: cast bronze gone green at the edges
		[&"bellwright_helm", _bell_helm()],
		[&"bellwright_pauldrons", {"parts": GearLooksLoot.pauldrons("mlj")}],
		[&"bellwright_plate", _tunic("mlj", "tTu", "0w")],
		[&"bellwright_greaves", {"parts": [], "legs": "nml"}],
		[&"bellwright_sabatons", {"parts": [], "boots": "lj0"}],
		# Tidesinger: green water, white foam
		[&"tidesinger_hat", _tall_hat("tTu", "5ww")],
		[&"tidesinger_mantle", {"parts": [GearLooksLoot.mantle("5ww")]}],
		[&"tidesinger_robe", _robe("tTu", "5ww")],
		[&"tidesinger_leggings", {"parts": [], "legs": "tT5"}],
		[&"tidesinger_slippers", {"parts": [], "boots": "Tuw"}],
		# Cloaks
		[&"gannet_cloak", GearLooksLoot.cloak("5ww", "Yz")],
		[&"fogbank_cloak", GearLooksLoot.cloak("234", "Tu")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[Rect2(6, 32.5, 20, 2.4), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 37.6, 24, 3), trim], [Rect2(4, 32, 24, 2), trim]] as Array[Array]
	)


## A fisher's hat: a round crown and a wide, drooping brim.
static func _brimmed_hat(ramp: String, band: String) -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 8.5), Vector2(9.5, 7), ramp, {"name": "hat"}),
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(15, 13), Vector2(14.5, 3), ramp),
		PuppetParts.decal(HEAD, GEAR + 2, Rect2(5, 9, 22, 2.4), band, ["hat"]),
	]
	return {"parts": p, "flat_hair": true}


static func _tall_hat(ramp: String, band: String) -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 8), Vector2(10, 5.5), ramp),
		PuppetParts.cone(
			HEAD,
			GEAR,
			[Vector2(12, -2), Vector2(16, 10)],
			Vector2(0, 8),
			ramp,
			0.0,
			{"name": "hat"}
		),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 8, 22, 2.4), band, ["hat"]),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 11), Vector2(13.5, 2.6), ramp),
	]
	return {"parts": p, "flat_hair": true}


## A bell with a window in it.
static func _bell_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11, 10.5), "mlj0", {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(19, 17.6), Vector2(6.6, 3.6), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 10.5, 22, 2.4), "tTu", ["h"]),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 3), Vector2(2.6, 2.6), "yYz"),
	]
	return {"parts": p, "hides_hair": true}
