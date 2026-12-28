class_name GearLooksLoft
extends RefCounted
## Armor looks for GearLooks (same format) of the Skyfold's dungeons: two sets of four from the
## Stormloft. The items are in tools/content/loft_items.gd. Icons fill row ICON_ROW from
## ICON_COLUMN on (the left half is Giantsfall's dungeons'): append new looks at the end.

const ICON_ROW: int = 276
const ICON_COLUMN: int = 16
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return [
		# Rodguard: copper plate and wire, a spike on the helm
		[&"rodguard_helm", _rod_helm()],
		[&"rodguard_pauldrons", {"parts": GearLooksLoot.pauldrons("mlj")}],
		[&"rodguard_plate", _tunic("mlj", "nm", "Bc")],
		[&"rodguard_boots", {"parts": [], "boots": "nml"}],
		# Stormweave: thundercloud grey, a blue that crackles at the hems
		[&"stormweave_cowl", GearLooksLoot.hood("234", "Bc")],
		[&"stormweave_mantle", {"parts": [GearLooksLoot.mantle("234")]}],
		[&"stormweave_robe", _robe("234", "cu")],
		[&"stormweave_slippers", {"parts": [], "boots": "234"}],
	]


static func _rod_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), "nmlj", {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(15.2, 0.4, 1.6, 6), "ljw", ["h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(6, 9.4, 20, 1.4), "Bc", ["h"]),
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
