class_name GearLooksKiln
extends RefCounted
## Armor looks for GearLooks (same format) of the Kiln: its three sets of five and a
## cloak, then the Amberlands' legendary armor, two pieces per class. Their pieces on
## the body are drawn in assets/_source/heroes/gear_kiln.txt; the items are in
## tools/content/kiln_items.gd. Icons fill the rows from ICON_ROW on: append new
## looks at the end.

const ICON_ROW: int = 242
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _sets() + _legends()


static func _sets() -> Array[Array]:
	return [
		# Kilnforged: black iron, brick red, and a fire kept in
		[&"kilnforged_helm", _furnace_helm()],
		[&"kilnforged_pauldrons", {"parts": GearLooksLoot.pauldrons("K1Y")}],
		[&"kilnforged_plate", _tunic("123", "yYz", "rRq")],
		[&"kilnforged_greaves", {"parts": [], "legs": "K12"}],
		[&"kilnforged_sabatons", {"parts": [], "boots": "KmY"}],
		# Cinderglass: soot, with what the fire left in it
		[&"cinderglass_hood", _splinter_hood()],
		[&"cinderglass_spaulders", {"parts": GearLooksLoot.pauldrons("tTu")}],
		[&"cinderglass_jerkin", _tunic("K12", "rRq", "Tuw")],
		[&"cinderglass_leggings", {"parts": [], "legs": "6r1"}],
		[&"cinderglass_boots", {"parts": [], "boots": "KtT"}],
		# Noonglaze: the color of the sky over the kiln
		[&"noonglaze_cowl", GearLooksLoot.hood("yYz", "Rqz")],
		[&"noonglaze_mantle", {"parts": [GearLooksLoot.mantle("rRq")]}],
		[&"noonglaze_robe", _robe("yYz", "rRq")],
		[&"noonglaze_leggings", {"parts": [], "legs": "nyY"}],
		[&"noonglaze_slippers", {"parts": [], "boots": "rRq"}],
		# The Caught Noon's own
		[&"ashfall_cloak", GearLooksLoot.cloak("12m", "Yz")],
	]


static func _legends() -> Array[Array]:
	return [
		[&"zenith_helm", _sun_helm()],
		[&"zenith_plate", _tunic("rRq", "yYz", "Yzw")],
		[&"highwind_jerkin", _tunic("5ww", "bBc", "cuw")],
		[&"kitewing_cloak", GearLooksLoot.cloak("Rqz", "zw")],
		[&"perihelion_hat", _orbit_hat()],
		[&"perihelion_robe", _robe("KbB", "Yzw")],
		[&"shadowless_cowl", GearLooksLoot.hood("iAw", "Yzw")],
		[&"shadowless_leathers", _tunic("iaA", "yYz", "Yzw")],
		[&"thousandface_circlet", _face_circlet()],
		[&"thousandface_vestment", _robe("aAw", "pPv")],
		[&"rainroot_crown", _rain_crown()],
		[&"rainroot_robe", _robe("gGh", "bBc")],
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


static func _furnace_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("K123", "yYz")
	p.append(
		PuppetParts.limb(HEAD, GEAR + 1, [Vector2(16, 5), Vector2(16, 1)], Vector2(2.6, 2.6), "nms")
	)
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 0.6), Vector2(2, 1.2), "qYz"))
	return {"parts": p, "hides_hair": true}


static func _splinter_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("K16", "rRq")
	for i: int in [-2, -1, 1, 2]:
		var root: Vector2 = Vector2(16 + i * 3.4, 7)
		var tip: Vector2 = Vector2(16 + i * 5.2, -0.5 + absi(i) * 1.4)
		(look.parts as Array).append(
			PuppetParts.limb(HEAD, GEAR + 3, [root, tip], Vector2(1.6, 0.6), "tTuw")
		)
	return look


static func _sun_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("rRRq", "yYz")
	for i: int in range(-2, 3):
		var turn: float = i * 0.62
		var way: Vector2 = Vector2(sin(turn), -cos(turn))
		var from: Vector2 = Vector2(16, 7)
		p.append(
			PuppetParts.limb(HEAD, GEAR + 1, [from, from + way * 8.0], Vector2(1.6, 0.8), "Yzw")
		)
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 7), Vector2(4.4, 4.4), "Yzzw"))
	return {"parts": p, "hides_hair": true}


static func _orbit_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 14.6), Vector2(15, 3.4), "bBc"),
		PuppetParts.limb(
			HEAD, GEAR + 2, [Vector2(16, 12), Vector2(18, 1.5)], Vector2(7.4, 2.4), "KbB"
		),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 11.6), Vector2(8, 1.2), "yYz"),
		PuppetParts.ball(HEAD, GEAR + 4, Vector2(21.6, 7), Vector2(2.6, 2.6), "Yzw"),
		PuppetParts.ball(HEAD, GEAR + 4, Vector2(10, 6), Vector2(1.2, 1.2), "cuw"),
	]
	return {"parts": p, "flat_hair": true}


static func _face_circlet() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 14.4), Vector2(11.6, 2.2), "pPv")
	]
	for i: int in range(-1, 2):
		var at: Vector2 = Vector2(16 + i * 8.0, 10.6 - (1 - absi(i)) * 2.4)
		p.append(PuppetParts.ball(HEAD, GEAR + 1, at, Vector2(3.6, 4.2), "iaAw"))
		for side: float in [-1.0, 1.0]:
			p.append(
				PuppetParts.ball(
					HEAD, GEAR + 2, at + Vector2(side * 1.3, -0.4), Vector2(0.8, 1.0), "p"
				)
			)
	return {"parts": p, "flat_hair": true}


static func _rain_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	for i: int in [-2, -1, 1, 2]:
		var root: Vector2 = Vector2(16 + i * 4.2, 14)
		var tip: Vector2 = Vector2(16 + i * 5.6, 3.0 + absi(i) * 1.2)
		p.append(PuppetParts.limb(HEAD, GEAR, [root, tip], Vector2(1.6, 0.7), "nmlj"))
		p.append(PuppetParts.ball(HEAD, GEAR + 1, tip, Vector2(2.2, 1.7), "GhH"))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 15), Vector2(11.4, 2.2), "nmlj"))
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 11.6), Vector2(2.6, 3.8), "Bcuw"))
	return {"parts": p, "flat_hair": true}
