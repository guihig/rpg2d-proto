class_name GearLooksDusk
extends RefCounted
## Armor looks for GearLooks (same format) of the Duskmere's dungeons: the Chrysalis's two
## sets of four, then Noonfall's two. Their pieces on the body are in
## assets/_source/heroes/gear_dusk.txt; the items are in tools/content/chrysalis_items.gd and
## noonfall_items.gd. Icons fill the rows from ICON_ROW on:
## append new looks at the end.

const ICON_ROW: int = 425
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _chrysalis() + _noonfall()


static func _chrysalis() -> Array[Array]:
	return [
		# Lampwarden: brass blacked with soot, a light on the brow
		[&"lampwarden_helm", _lamp_helm()],
		[&"lampwarden_pauldrons", {"parts": GearLooksLoot.pauldrons("nyY")}],
		[&"lampwarden_plate", _tunic("K12", "yYz", "yYz")],
		[&"lampwarden_boots", {"parts": [], "boots": "K1y"}],
		# Dustweave: moth grey, violet in the folds
		[&"dustweave_hood", _moth_hood()],
		[&"dustweave_mantle", {"parts": [GearLooksLoot.mantle("pPv")]}],
		[&"dustweave_robe", _robe("345", "pPv")],
		[&"dustweave_slippers", {"parts": [], "boots": "34v"}],
	]


static func _noonfall() -> Array[Array]:
	return [
		# Furnaceguard: iron blacked at the furnace, a smoked-glass visor
		[&"furnaceguard_helm", _visor_helm()],
		[&"furnaceguard_pauldrons", {"parts": GearLooksLoot.pauldrons("K12")}],
		[&"furnaceguard_plate", _tunic("K12", "0987", "qY")],
		[&"furnaceguard_boots", {"parts": [], "boots": "K10"}],
		# Prismweave: white, with every color at the edges
		[&"prismweave_circlet", _prism_circlet()],
		[&"prismweave_mantle", {"parts": [GearLooksLoot.mantle("5Aw")]}],
		[&"prismweave_robe", _robe("5Aw", "tTu")],
		[&"prismweave_slippers", {"parts": [], "boots": "5Au"}],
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


static func _lamp_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), "K123", {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.8), "yYz", ["h"]),
	]
	p.append(_dot(2, Vector2(16, 6.4), Vector2(3.6, 3.4), "yYz"))
	p.append(_dot(3, Vector2(16, 6.0), Vector2(2.0, 2.0), "zw"))
	return {"parts": p, "hides_hair": true}


static func _moth_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("345", "pPv")
	for side: float in [-1.0, 1.0]:
		(look.parts as Array).append(
			_dot(3, Vector2(16 + side * 6.0, 2.4), Vector2(2.2, 3.4), "pPv")
		)
	return look


static func _visor_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), "K12", {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 15.2, 22, 2.4), "P5w", ["h"]),
	]
	p.append(_dot(2, Vector2(16, 5.2), Vector2(2.4, 2.2), "qYz"))
	return {"parts": p, "hides_hair": true}


static func _prism_circlet() -> Dictionary:
	var p: Array[Dictionary] = [_dot(0, Vector2(16, 14.4), Vector2(11.6, 2.2), "5Aw")]
	p.append(_dot(1, Vector2(16, 13.6), Vector2(2.6, 2.8), "tTuw"))
	return {"parts": p, "flat_hair": true}
