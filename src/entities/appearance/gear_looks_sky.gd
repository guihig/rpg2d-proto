class_name GearLooksSky
extends RefCounted
## Armor looks for GearLooks (same format) of the Skyfold, tier 6: eight suits of five pieces
## and three cloaks, cut like the Brass Reach's in the sky's colors (silver and blue, gold at
## Zenith). Their pieces on the body are in assets/_source/heroes/gear_sky.txt; the items are
## in tools/content/sky_items.gd. Icons fill columns ICON_COLUMN+ of the rows from ICON_ROW on
## (beside the Brass Reach's): append new looks at the end. Written by .tmp/sky2/looks.py.

const ICON_ROW: int = 475
const ICON_COLUMN: int = 16
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _uncommon() + _rare() + _epic()


static func _uncommon() -> Array[Array]:
	return [
		# Gustplate: bright steel, blue studs
		[&"gustplate_helm", _gust_helm()],
		[&"gustplate_pauldrons", {"parts": GearLooksLoot.pauldrons("234")}],
		[&"gustplate_plate", _tunic("234", "bBc", "Bcu")],
		[&"gustplate_greaves", {"parts": [], "legs": "123"}],
		[&"gustplate_boots", {"parts": [], "boots": "12B"}],
		# Kiterunner: blue kite silk, light trim
		[&"kiterunner_cap", _kite_cap()],
		[&"kiterunner_mantle", {"parts": [GearLooksLoot.mantle("bBc")]}],
		[&"kiterunner_apron", _tunic("bBc", "zcu", "123")],
		[&"kiterunner_trousers", {"parts": [], "legs": "123"}],
		[&"kiterunner_boots", {"parts": [], "boots": "1bB"}],
		[&"windsock_cloak", GearLooksLoot.cloak("345", "21")],
	]


static func _rare() -> Array[Array]:
	return [
		# Stormplate: blue steel with a glass dome on the brow
		[&"stormplate_helm", _storm_helm()],
		[&"stormplate_pauldrons", {"parts": GearLooksLoot.pauldrons("bBc")}],
		[&"stormplate_plate", _tunic("bBc", "123", "aAw")],
		[&"stormplate_greaves", {"parts": [], "legs": "bBc"}],
		[&"stormplate_sabatons", {"parts": [], "boots": "Bbc"}],
		# Cloudstrider: grey and white, gold buckles
		[&"cloudstrider_hood", GearLooksLoot.hood("123", "yY")],
		[&"cloudstrider_mantle", {"parts": [GearLooksLoot.mantle("123")]}],
		[&"cloudstrider_leathers", _tunic("123", "yYc", "23")],
		[&"cloudstrider_leggings", {"parts": [], "legs": "123"}],
		[&"cloudstrider_boots", {"parts": [], "boots": "12y"}],
		# Skyscribe: sky blue and ink
		[&"skyscribe_hat", _scribe_hat()],
		[&"skyscribe_mantle", {"parts": [GearLooksLoot.mantle("Bcw")]}],
		[&"skyscribe_coat", _robe("Bcw", "Bcu")],
		[&"skyscribe_hose", {"parts": [], "legs": "aAw"}],
		[&"skyscribe_shoes", {"parts": [], "boots": "1Bc"}],
		[&"stormfront_cape", GearLooksLoot.cloak("Yzc", "cu")],
	]


static func _epic() -> Array[Array]:
	return [
		# Halcyon: silver, a gold core
		[&"halcyon_helm", _halcyon_helm()],
		[&"halcyon_pauldrons", {"parts": GearLooksLoot.pauldrons("345")}],
		[&"halcyon_plate", _tunic("2345", "123", "yYz")],
		[&"halcyon_legplates", {"parts": [], "legs": "234"}],
		[&"halcyon_sabatons", {"parts": [], "boots": "235"}],
		# Galewalker: blue leather and silver coils
		[&"galewalker_hood", _gale_hood()],
		[&"galewalker_spaulders", {"parts": GearLooksLoot.pauldrons("bBB")}],
		[&"galewalker_jerkin", _tunic("bBB", "bBc", "cuw")],
		[&"galewalker_leggings", {"parts": [], "legs": "1bB"}],
		[&"galewalker_boots", {"parts": [], "boots": "bBc"}],
		# Starweave: a sky-blue robe full of little stars
		[&"starweave_hood", _star_hood()],
		[&"starweave_mantle", {"parts": [GearLooksLoot.mantle("cwc")]}],
		[&"starweave_robe", _robe("Bcw", "cuw")],
		[&"starweave_leggings", {"parts": [], "legs": "Bcw"}],
		[&"starweave_slippers", {"parts": [], "boots": "Bcu"}],
		[&"skyveil_cape", GearLooksLoot.cloak("45w", "aw")],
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


static func _gust_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("1234", "bBc")
	p.append(PuppetParts.decal(HEAD, GEAR + 2, Rect2(14.6, 3, 3, 10), "bBc", ["h"]))
	for x: float in [8.0, 12.0, 20.0, 24.0]:
		p.append(_dot(3, Vector2(x, 13), Vector2(0.9, 0.9), "cu"))
	return {"parts": p, "hides_hair": true}


static func _kite_cap() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 10), Vector2(11.4, 7.4), "123"),
		_dot(2, Vector2(16, 14), Vector2(11.4, 1.8), "bBc"),
		_dot(3, Vector2(9, 13), Vector2(2.4, 1.6), "zc"),
	]
	return {"parts": p, "flat_hair": true}


static func _storm_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("BbBc", "123")
	p.append(_dot(2, Vector2(16, 6.4), Vector2(3.4, 3.4), "aAw"))
	p.append(_spike(3, Vector2(16, 6.6), Vector2(18, 4.6), 0.6, "Y"))
	return {"parts": p, "hides_hair": true}


static func _scribe_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		_dot(1, Vector2(16, 9), Vector2(8.4, 6), "Bcw"),
		_dot(2, Vector2(16, 12.6), Vector2(14.6, 2.6), "Bcw"),
		_dot(3, Vector2(16, 11), Vector2(8.6, 1.1), "Bcu"),
	]
	return {"parts": p, "flat_hair": true}


static func _halcyon_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("2345", "yYz")
	for side: float in [-1.0, 1.0]:
		p.append(_dot(2, Vector2(16 + 10 * side, 16), Vector2(2.6, 3), "345"))
		p.append(_dot(3, Vector2(16 + 10 * side, 16), Vector2(1.2, 1.4), "Yz"))
	p.append(_spike(2, Vector2(16, 6), Vector2(16, 1), 2.6, "234"))
	return {"parts": p, "hides_hair": true}


static func _gale_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("1bB", "bBB")
	var parts: Array = look.parts
	for side: float in [-1.0, 1.0]:
		parts.append(_dot(3, Vector2(16 + 5 * side, 8), Vector2(2.4, 2.4), "Bcu"))
		parts.append(_dot(4, Vector2(16 + 5 * side, 8), Vector2(1.2, 1.2), "cw"))
	return look


static func _star_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Bcw", "Bcu")
	var parts: Array = look.parts
	parts.append(_dot(3, Vector2(16, 8.4), Vector2(3, 3), "Bcu"))
	parts.append(_dot(4, Vector2(16, 8.4), Vector2(2, 2), "aw"))
	parts.append(_spike(5, Vector2(16, 8.4), Vector2(16, 6.8), 0.5, "1"))
	return look
