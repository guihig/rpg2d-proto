class_name GearLooksDeep
extends RefCounted
## Armor looks for GearLooks (same format) of the sets from the Burrows (two of
## four pieces) and the Warden's Heart (three of five, and a cloak). Their
## pieces on the body are drawn in assets/_source/heroes/gear_deep.txt; the
## items are in tools/content/burrows_items.gd and heart_items.gd. Icons fill
## the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 67
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _burrows() + _heart()


static func _burrows() -> Array[Array]:
	return [
		# Delver: iron, leather and a lamp on the brow
		[&"delver_helm", _delver_helm()],
		[&"delver_pauldrons", {"parts": GearLooksLoot.pauldrons("234")}],
		[
			&"delver_jack",
			GearLooksLoot.tunic(
				"nml",
				[[Rect2(6, 32.5, 20, 2.4), "234"], [Rect2(14, 22, 4, 11), "yYz"]] as Array[Array]
			)
		],
		[&"delver_boots", {"parts": [], "boots": "123"}],
		# Rootwoven: bark, moss and pale flowers
		[&"rootwoven_crown", _root_crown()],
		[&"rootwoven_mantle", {"parts": [GearLooksLoot.mantle("gGh")]}],
		[
			&"rootwoven_robe",
			GearLooksLoot.robe(
				"nml",
				[[Rect2(4, 38.4, 24, 4), "gGh"], [Rect2(14.5, 24, 3.2, 15), "Pvw"]] as Array[Array]
			)
		],
		[&"rootwoven_sandals", {"parts": [], "boots": "gGl"}],
	]


static func _heart() -> Array[Array]:
	return [
		# Vowkeeper: grey plate with an oath still burning in it
		[&"vowkeeper_helm", _vow_helm()],
		[&"vowkeeper_pauldrons", {"parts": GearLooksLoot.pauldrons("245")}],
		[
			&"vowkeeper_plate",
			GearLooksLoot.tunic(
				"234",
				[[Rect2(6, 32.5, 20, 2.4), "rRq"], [Rect2(14, 22, 4, 11), "RqY"]] as Array[Array]
			)
		],
		[&"vowkeeper_greaves", {"parts": [], "legs": "123"}],
		[&"vowkeeper_sabatons", {"parts": [], "boots": "245"}],
		# Slagscale: cooled lava, not quite cooled
		[&"slagscale_hood", GearLooksLoot.hood("K12", "RqY")],
		[&"slagscale_spaulders", _scale_mantle()],
		[
			&"slagscale_jerkin",
			GearLooksLoot.tunic(
				"K12",
				[[Rect2(6, 26, 20, 1.8), "RqY"], [Rect2(6, 31, 20, 1.8), "rRq"]] as Array[Array]
			)
		],
		[&"slagscale_leggings", {"parts": [], "legs": "K1r"}],
		[&"slagscale_boots", {"parts": [], "boots": "KRq"}],
		# Marrowsong: violet and bone
		[&"marrowsong_cowl", GearLooksLoot.hood("pPv", "aAw")],
		[&"marrowsong_mantle", {"parts": [GearLooksLoot.mantle("aAw")]}],
		[
			&"marrowsong_robe",
			GearLooksLoot.robe(
				"KpP",
				[[Rect2(4, 38.4, 24, 4), "aAw"], [Rect2(14.5, 24, 3.2, 15), "aAw"]] as Array[Array]
			)
		],
		[&"marrowsong_leggings", {"parts": [], "legs": "KpP"}],
		[&"marrowsong_slippers", {"parts": [], "boots": "aAw"}],
		# The Hollow Warden's own
		[&"wardens_shroud", GearLooksLoot.cloak("KrR", "Yz")],
	]


static func _delver_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 9.5), Vector2(10.5, 7.5), "234", {"gloss": true}),
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 13.5), Vector2(13, 2.4), "123"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(18, 7.5), Vector2(3.6, 3.6), "yYz"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(18, 7.5), Vector2(1.8, 1.8), "zw", {"flat": true}),
	]
	return {"parts": p, "flat_hair": true}


static func _root_crown() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 11), Vector2(11.5, 3), "nml")
	]
	for x: float in [6.0, 11.5, 20.5, 26.0]:
		p.append(
			PuppetParts.limb(
				HEAD,
				GEAR,
				[Vector2(x, 10), Vector2(x + (x - 16.0) * 0.15, 3)],
				Vector2(1.6, 0.8),
				"nml"
			)
		)
	for at: Vector2 in [Vector2(8.5, 10), Vector2(16, 8.5), Vector2(23.5, 10)]:
		p.append(PuppetParts.ball(HEAD, GEAR + 1, at, Vector2(2.6, 2.4), "vww"))
	return {"parts": p, "flat_hair": true}


static func _vow_helm() -> Dictionary:
	var p: Array[Dictionary] = []
	p.append(
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13.5), Vector2(11, 10.5), "2345", {"name": "h", "gloss": true}
		)
	)
	p.append(PuppetParts.decal(HEAD, GEAR + 1, Rect2(8, 13, 18, 3), "KK", ["h"]))
	for x: float in [13.0, 21.0]:
		p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(x, 14.5), Vector2(1.5, 1.2), "Yz"))
	p.append(
		PuppetParts.limb(HEAD, GEAR + 2, [Vector2(18, 3), Vector2(5, 5)], Vector2(2.6, 2), "rRq")
	)
	return {"parts": p, "hides_hair": true}


static func _scale_mantle() -> Dictionary:
	var parts: Array[Dictionary] = [GearLooksLoot.mantle("K12")]
	for x: float in [8.0, 13.0, 18.5, 23.5]:
		parts.append(
			PuppetParts.ball(
				"body", PuppetParts.L_MANTLE + 1, Vector2(x, 26.5), Vector2(1.8, 1.5), "RqY"
			)
		)
	return {"parts": parts}
