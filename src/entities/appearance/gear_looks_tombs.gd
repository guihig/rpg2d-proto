class_name GearLooksTombs
extends RefCounted
## Armor looks for GearLooks (same format) of the sets from the Sunken Cistern (two
## of four pieces) and the Hourglass Tombs (three of five, and a cloak). Their
## pieces on the body are drawn in assets/_source/heroes/gear_tombs.txt; the items
## are in tools/content/cistern_items.gd and tombs_items.gd. Icons fill the rows
## from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 109
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _cistern() + _tombs()


static func _cistern() -> Array[Array]:
	return [
		# Sluicewarden: green bronze, a valve wheel for a crest
		[&"sluicewarden_helm", _sluice_helm()],
		[&"sluicewarden_pauldrons", {"parts": GearLooksLoot.pauldrons("tTu")}],
		[
			&"sluicewarden_plate",
			GearLooksLoot.tunic(
				"btT",
				[[Rect2(6, 32.5, 20, 2.4), "nyY"], [Rect2(14, 22, 4, 11), "yYz"]] as Array[Array]
			)
		],
		[&"sluicewarden_boots", {"parts": [], "boots": "btT"}],
		# Lotusborne: petals over deep green
		[&"lotusborne_crown", _lotus_crown()],
		[&"lotusborne_mantle", {"parts": [GearLooksLoot.mantle("vEw")]}],
		[
			&"lotusborne_robe",
			GearLooksLoot.robe(
				"gGh",
				[[Rect2(4, 38.4, 24, 4), "vEw"], [Rect2(14.5, 24, 3.2, 15), "Tuw"]] as Array[Array]
			)
		],
		[&"lotusborne_sandals", {"parts": [], "boots": "GhE"}],
	]


static func _tombs() -> Array[Array]:
	return [
		# Tombguard: the captain's own company, blue and gold over linen
		[&"tombguard_helm", _guard_helm()],
		[&"tombguard_pauldrons", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[
			&"tombguard_plate",
			GearLooksLoot.tunic(
				"iaA",
				[[Rect2(6, 32.5, 20, 2.4), "bBc"], [Rect2(6, 22, 20, 4), "yYz"]] as Array[Array]
			)
		],
		[&"tombguard_greaves", {"parts": [], "legs": "9ia"}],
		[&"tombguard_sandals", {"parts": [], "boots": "nyY"}],
		# Scarabhide: black-blue shell with gold seams
		[&"scarabhide_hood", GearLooksLoot.hood("KbB", "yYz")],
		[&"scarabhide_spaulders", {"parts": GearLooksLoot.pauldrons("bBc")}],
		[
			&"scarabhide_jerkin",
			GearLooksLoot.tunic(
				"KbB",
				[[Rect2(14.6, 22, 2.6, 14), "yYz"], [Rect2(6, 31, 20, 1.8), "nyY"]] as Array[Array]
			)
		],
		[&"scarabhide_leggings", {"parts": [], "legs": "Kb1"}],
		[&"scarabhide_boots", {"parts": [], "boots": "KbY"}],
		# Hourkeeper: violet and gold, and time running down the front
		[&"hourkeeper_cowl", GearLooksLoot.hood("pPv", "Yzw")],
		[&"hourkeeper_mantle", {"parts": [GearLooksLoot.mantle("yYz")]}],
		[
			&"hourkeeper_robe",
			GearLooksLoot.robe(
				"pPv",
				[[Rect2(4, 38.4, 24, 4), "yYz"], [Rect2(14.5, 24, 3.2, 15), "Yzw"]] as Array[Array]
			)
		],
		[&"hourkeeper_leggings", {"parts": [], "legs": "KpP"}],
		[&"hourkeeper_slippers", {"parts": [], "boots": "yYz"}],
		# The King of Hours' own
		[&"last_hour_cape", GearLooksLoot.cloak("KpP", "Yz")],
	]


static func _sluice_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 11), Vector2(11, 9), "btTu", {"gloss": true}),
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 15), Vector2(12, 2.6), "nyY"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 6), Vector2(5, 5), "rRq"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 6), Vector2(2, 2), "Yz", {"flat": true}),
	]
	return {"parts": p, "hides_hair": true}


static func _lotus_crown() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 12), Vector2(11.5, 3), "gGh")
	]
	for x: float in [6.0, 11.0, 16.0, 21.0, 26.0]:
		p.append(
			PuppetParts.limb(
				HEAD,
				GEAR + 1,
				[Vector2(x, 11), Vector2(x + (x - 16.0) * 0.25, 4)],
				Vector2(2.6, 0.9),
				"vEw"
			)
		)
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 9), Vector2(2.4, 2.4), "Yzw"))
	return {"parts": p, "flat_hair": true}


static func _guard_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 12.5), Vector2(11.5, 10.5), "bBc", {"name": "h"}),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 3), "yYz", ["h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(9, 15, 15, 8), "KK", ["h"]),
	]
	for x: float in [10.0, 22.0]:
		p.append(
			PuppetParts.limb(
				HEAD, GEAR + 2, [Vector2(x, 3), Vector2(x, 11)], Vector2(1.2, 1.2), "yYz"
			)
		)
	p.append(
		PuppetParts.limb(HEAD, GEAR + 3, [Vector2(16, 11), Vector2(16, 4)], Vector2(1.6, 1), "Yz")
	)
	return {"parts": p, "hides_hair": true}
