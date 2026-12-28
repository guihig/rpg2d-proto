class_name GearLooksBone
extends RefCounted
## Armor looks for GearLooks (same format) of Giantsfall's dungeons: the Marrow Well's two sets
## of four. Their pieces on the body are in assets/_source/heroes/gear_bone.txt; the items in
## tools/content/well_items.gd. Icons fill the rows from ICON_ROW on: append new looks at the
## end.

const ICON_ROW: int = 273
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _well()


static func _well() -> Array[Array]:
	return [
		# Marrowguard: bone grown over pink, marrow in the seams
		[&"marrowguard_helm", _marrow_helm()],
		[&"marrowguard_pauldrons", {"parts": GearLooksLoot.pauldrons("0aA")}],
		[&"marrowguard_plate", _tunic("0aA", "rRq", "seE")],
		[&"marrowguard_boots", {"parts": [], "boots": "90a"}],
		# Lullcloth: dusk violet, soft pink trim
		[&"lullcloth_cowl", GearLooksLoot.hood("pPv", "seE")],
		[&"lullcloth_mantle", {"parts": [GearLooksLoot.mantle("pPv")]}],
		[&"lullcloth_robe", _robe("pPv", "SE")],
		[&"lullcloth_slippers", {"parts": [], "boots": "pPv"}],
	]


static func _marrow_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), "90aA", {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(6, 9.4, 20, 1.4), "rRq", ["h"]),
	]
	return {"parts": p, "hides_hair": true}


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)
