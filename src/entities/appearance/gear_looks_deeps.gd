class_name GearLooksDeeps
extends RefCounted
## Armor looks for GearLooks (same format) of the sets from the Drowned Belfry (two
## of four pieces) and the Gullet (three of four, and a cloak). Their pieces on the
## body are drawn in assets/_source/heroes/gear_deeps.txt; the items are in
## tools/content/belfry_items.gd and gullet_items.gd. Icons fill the rows from
## ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 169
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _belfry() + _gullet()


static func _belfry() -> Array[Array]:
	return [
		# Deepdiver: a brass helmet and waxed canvas
		[&"deepdiver_helm", _diving_helm()],
		[&"deepdiver_pauldrons", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[
			&"deepdiver_suit",
			GearLooksLoot.tunic(
				"70A",
				[[Rect2(6, 32.5, 20, 2.4), "nyY"], [Rect2(6, 22, 20, 3), "yYz"]] as Array[Array]
			)
		],
		[&"deepdiver_boots", {"parts": [], "boots": "123"}],
		# Evensong: the choir's white, grown over with coral
		[&"evensong_veil", _coral_veil()],
		[&"evensong_mantle", {"parts": [GearLooksLoot.mantle("RqE")]}],
		[
			&"evensong_robe",
			GearLooksLoot.robe(
				"45w",
				[[Rect2(4, 38.4, 24, 4), "tTu"], [Rect2(14.5, 24, 3.2, 15), "tTu"]] as Array[Array]
			)
		],
		[&"evensong_slippers", {"parts": [], "boots": "RqE"}],
	]


static func _gullet() -> Array[Array]:
	return [
		# Jawbound: teeth, and what they were set in
		[&"jawbound_helm", _jaw_helm()],
		[&"jawbound_pauldrons", {"parts": GearLooksLoot.pauldrons("iAw")}],
		[
			&"jawbound_plate",
			GearLooksLoot.tunic(
				"iAw",
				[[Rect2(6, 32.5, 20, 2.4), "rRq"], [Rect2(14, 22, 4, 11), "rRq"]] as Array[Array]
			)
		],
		[&"jawbound_boots", {"parts": [], "boots": "9iA"}],
		# Blackwake: a dead captain's good coat
		[&"blackwake_tricorn", _tricorn()],
		[&"blackwake_spaulders", {"parts": [GearLooksLoot.mantle("12Y")]}],
		[
			&"blackwake_coat",
			GearLooksLoot.tunic(
				"123",
				[[Rect2(14.6, 22, 2.6, 14), "yYz"], [Rect2(6, 31, 20, 1.8), "rRq"]] as Array[Array]
			)
		],
		[&"blackwake_boots", {"parts": [], "boots": "K12"}],
		# Brinewoven: shell, foam and deep-water violet
		[&"brinewoven_crown", _shell_crown()],
		[&"brinewoven_mantle", {"parts": [GearLooksLoot.mantle("Tuw")]}],
		[
			&"brinewoven_robe",
			GearLooksLoot.robe(
				"pPv",
				[[Rect2(4, 38.4, 24, 4), "Bcu"], [Rect2(14.5, 24, 3.2, 15), "vEw"]] as Array[Array]
			)
		],
		[&"brinewoven_slippers", {"parts": [], "boots": "Bcu"}],
		# Old Hunger's own
		[&"topsail_cape", GearLooksLoot.cloak("0Aw", "Rq")],
	]


static func _diving_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(12, 11), "nyYz", {"name": "h", "gloss": true}
		),
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 15), Vector2(7.6, 7), "nyY"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 15), Vector2(5.6, 5), "btTu"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(14, 13), Vector2(1.6, 1.4), "w", {"flat": true}),
	]
	return {"parts": p, "hides_hair": true}


static func _coral_veil() -> Dictionary:
	var veil: Dictionary = GearLooksLoot.hood("45w", "qEw")
	for x: float in [7.0, 11.5, 16.0, 20.5, 25.0]:
		(veil.parts as Array).append(
			PuppetParts.limb(
				HEAD,
				GEAR + 3,
				[Vector2(16 + (x - 16) * 0.7, 8), Vector2(x, 1.5 + absf(x - 16) * 0.3)],
				Vector2(1.6, 0.9),
				"RqE"
			)
		)
	return veil


static func _jaw_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 12), Vector2(12, 10), "9iAw", {"name": "h"}),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(4, 14, 24, 9), "rR", ["h"]),
	]
	for x: float in [7.0, 11.5, 16.0, 20.5, 25.0]:
		p.append(
			PuppetParts.limb(
				HEAD, GEAR + 2, [Vector2(x, 13), Vector2(x, 18)], Vector2(2.0, 0.6), "Aww"
			)
		)
	return {"parts": p, "hides_hair": true}


static func _tricorn() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 11), Vector2(8, 7), "K123"),
		PuppetParts.limb(
			HEAD, GEAR + 1, [Vector2(16, 15), Vector2(3, 9)], Vector2(3.4, 1.6), "K123"
		),
		PuppetParts.limb(
			HEAD, GEAR + 1, [Vector2(16, 15), Vector2(29, 9)], Vector2(3.4, 1.6), "K123"
		),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 17.5), Vector2(11, 1.4), "yYz"),
		PuppetParts.limb(
			HEAD, GEAR + 3, [Vector2(22, 10), Vector2(27, 3)], Vector2(2.4, 1.2), "rRq"
		),
	]
	return {"parts": p, "flat_hair": true}


static func _shell_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	for i: int in range(-3, 4):
		p.append(
			PuppetParts.limb(
				HEAD,
				GEAR,
				[Vector2(16, 16), Vector2(16 + i * 3.6, 4 + absi(i) * 1.6)],
				Vector2(1.6, 2.2),
				"vEw" if i % 2 else "cuw"
			)
		)
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 16), Vector2(11.5, 2.4), "yYz"))
	return {"parts": p, "flat_hair": true}
