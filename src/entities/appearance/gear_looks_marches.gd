class_name GearLooksMarches
extends RefCounted
## Armor looks for GearLooks (same format) found in the Russet Marches: eight suits of
## five pieces and three cloaks. Their pieces on the body are in
## assets/_source/heroes/gear_marches.txt; the items are in
## tools/content/marches_items.gd. Icons fill the rows from ICON_ROW on: append new
## looks at the end.

const ICON_ROW: int = 266
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _uncommon() + _rare() + _epic()


static func _uncommon() -> Array[Array]:
	return [
		# Orchardhand: what the pickers wear, green cloth and a straw hat
		[&"orchardhand_hat", _picker_hat()],
		[&"orchardhand_spaulders", {"parts": GearLooksLoot.pauldrons("mlj")}],
		[&"orchardhand_jerkin", _tunic("gGh", "nml", "rRq")],
		[&"orchardhand_trousers", {"parts": [], "legs": "789"}],
		[&"orchardhand_boots", {"parts": [], "boots": "nml"}],
		# Levy: quilted by the hundred, with a kettle on top
		[&"levy_kettle", _kettle()],
		[&"levy_pauldrons", {"parts": GearLooksLoot.pauldrons("9ia")}],
		[&"levy_gambeson", _tunic("9ia", "bBc", "678")],
		[&"levy_hose", {"parts": [], "legs": "bBB"}],
		[&"levy_boots", {"parts": [], "boots": "678"}],
		[&"leaffall_cloak", GearLooksLoot.cloak("yYq", "Gh")],
	]


static func _rare() -> Array[Array]:
	return [
		# Bannerguard: red cloth over steel, a gold line around both
		[&"bannerguard_helm", _crested_helm()],
		[&"bannerguard_pauldrons", {"parts": GearLooksLoot.pauldrons("rRz")}],
		[&"bannerguard_surcoat", _tunic("345", "yYz", "rRq")],
		[&"bannerguard_greaves", {"parts": [], "legs": "234"}],
		[&"bannerguard_sabatons", {"parts": [], "boots": "245"}],
		# Crowfeather: black on black, and nothing rattles
		[&"crowfeather_hood", _beaked_hood()],
		[&"crowfeather_mantle", {"parts": [GearLooksLoot.mantle("Kb2")]}],
		[&"crowfeather_vest", _tunic("Kb1", "K12", "pPv")],
		[&"crowfeather_leggings", {"parts": [], "legs": "K1b"}],
		[&"crowfeather_boots", {"parts": [], "boots": "KyY"}],
		# Magister: court violet and white fur
		[&"magister_cap", _velvet_cap()],
		[&"magister_mantle", {"parts": [GearLooksLoot.mantle("aAw")]}],
		[&"magister_robe", _robe("pPv", "yYz")],
		[&"magister_hose", {"parts": [], "legs": "KpP"}],
		[&"magister_slippers", {"parts": [], "boots": "pPz"}],
		[&"truce_cape", GearLooksLoot.cloak("rRq", "Bw")],
	]


static func _epic() -> Array[Array]:
	return [
		# Crownsteel: kingsilver plate that remembers a coronation
		[&"crownsteel_helm", _half_crown_helm()],
		[&"crownsteel_pauldrons", {"parts": GearLooksLoot.pauldrons("Bcz")}],
		[&"crownsteel_plate", _tunic("Bcw", "yYz", "pPv")],
		[&"crownsteel_legplates", {"parts": [], "legs": "bBc"}],
		[&"crownsteel_sabatons", {"parts": [], "boots": "Bcw"}],
		# Harthide: red leather, gilded antler
		[&"harthide_hood", _antler_hood()],
		[&"harthide_spaulders", {"parts": GearLooksLoot.pauldrons("Fsz")}],
		[&"harthide_jerkin", _tunic("Fsj", "nml", "yYz")],
		[&"harthide_leggings", {"parts": [], "legs": "nFs"}],
		[&"harthide_boots", {"parts": [], "boots": "nsz"}],
		# Leafcourt: every leaf that ever fell on the throne
		[&"leafcourt_crown", _leaf_crown()],
		[&"leafcourt_mantle", {"parts": [GearLooksLoot.mantle("RqY")]}],
		[&"leafcourt_robe", _robe("rRq", "Yzw")],
		[&"leafcourt_leggings", {"parts": [], "legs": "rRY"}],
		[&"leafcourt_slippers", {"parts": [], "boots": "RYz"}],
		[&"regent_cape", GearLooksLoot.cloak("pPv", "zw")],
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


static func _picker_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 14), Vector2(14.5, 3.4), "yYzA"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 9.6), Vector2(8, 6), "yYzA"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 13), Vector2(8.2, 1.3), "rRq"),
		PuppetParts.ball(HEAD, GEAR + 4, Vector2(21, 9.6), Vector2(3, 2.9), "rRqE"),
		PuppetParts.ball(HEAD, GEAR + 5, Vector2(23, 6.4), Vector2(2, 1.2), "gGh"),
	]
	return {"parts": p, "flat_hair": true}


static func _kettle() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 13.6), Vector2(14, 3.2), "2345"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 9.4), Vector2(9, 6.6), "2345w"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 12.8), Vector2(9, 1.1), "bBc"),
	]
	return {"parts": p, "flat_hair": true}


static func _crested_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("2345w", "yYz")
	p.append(
		PuppetParts.limb(HEAD, GEAR + 2, [Vector2(16, 7), Vector2(16, 0.5)], Vector2(3, 2), "rRq")
	)
	return {"parts": p, "hides_hair": true}


static func _beaked_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("Kb1", "yYz")
	for i: int in [-2, -1, 1, 2]:
		var root: Vector2 = Vector2(16 + i * 3.2, 7)
		var tip: Vector2 = Vector2(16 + i * 5.0, -0.5 + absi(i) * 1.6)
		(look.parts as Array).append(
			PuppetParts.limb(HEAD, GEAR + 3, [root, tip], Vector2(1.8, 0.8), "Kb2")
		)
	(look.parts as Array).append(
		PuppetParts.limb(
			HEAD, GEAR + 4, [Vector2(16, 10), Vector2(16, 17)], Vector2(3.6, 0.8), "yYz"
		)
	)
	return look


static func _velvet_cap() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 8.4), Vector2(12.5, 5.6), "pPv"),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 13), Vector2(10.6, 2.4), "aAww"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 2.8), Vector2(1.6, 1.6), "Yzw"),
	]
	for x: float in [9.0, 13.6, 18.4, 23.0]:
		p.append(PuppetParts.ball(HEAD, GEAR + 3, Vector2(x, 13), Vector2(0.8, 1), "K"))
	return {"parts": p, "flat_hair": true}


static func _half_crown_helm() -> Dictionary:
	var p: Array[Dictionary] = _helm("Bc5w", "yYz")
	for i: int in 3:
		var x: float = 8.0 + i * 5.0
		p.append(
			PuppetParts.limb(
				HEAD, GEAR + 2, [Vector2(x, 11), Vector2(x, 2.5)], Vector2(2.4, 0.7), "yYzw"
			)
		)
	p.append(PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 12), Vector2(2, 2), "rRqE"))
	return {"parts": p, "hides_hair": true}


static func _antler_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("nFs", "yYz")
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(16 + 6 * side, 7)
		var bend: Vector2 = root + Vector2(4.5 * side, -4)
		for bone: Array in [
			[root, bend, "mlj"],
			[bend, bend + Vector2(1.5 * side, -4), "Yzw"],
			[bend, bend + Vector2(4.5 * side, -1), "Yzw"],
			[root + Vector2(2 * side, -2), root + Vector2(0.5 * side, -7), "Yzw"],
		]:
			(look.parts as Array).append(
				PuppetParts.limb(HEAD, GEAR + 3, [bone[0], bone[1]], Vector2(1.5, 1.0), bone[2])
			)
	return look


static func _leaf_crown() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 14), Vector2(11.6, 2.4), "yYz")
	]
	for i: int in range(-2, 3):
		var root: Vector2 = Vector2(16 + i * 4.6, 13)
		var tip: Vector2 = Vector2(16 + i * 6.0, 3.5 + absi(i) * 1.8)
		var ramp: String = "rRq" if i % 2 == 0 else "RqY"
		p.append(PuppetParts.limb(HEAD, GEAR + 1, [root, tip], Vector2(3, 0.9), ramp))
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 13), Vector2(2.4, 2.4), "Yzw"))
	return {"parts": p}
