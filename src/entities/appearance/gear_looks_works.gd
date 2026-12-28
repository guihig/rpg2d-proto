class_name GearLooksWorks
extends RefCounted
## Armor looks for GearLooks (same format) of the Brass Reach's dungeons: the Assembly's two
## sets of four. Their pieces on the body are in assets/_source/heroes/gear_works.txt; the
## items are in tools/content/assembly_items.gd. Icons fill the rows from ICON_ROW on:
## append new looks at the end.

const ICON_ROW: int = 478
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _assembly()


static func _assembly() -> Array[Array]:
	return [
		# Pressguard: gunmetal stamped in one blow, brass rivets, a lamp for an eye
		[&"pressguard_helm", _press_helm()],
		[&"pressguard_pauldrons", {"parts": GearLooksLoot.pauldrons("123")}],
		[&"pressguard_plate", _tunic("123", "nyY", "yYz")],
		[&"pressguard_boots", {"parts": [], "boots": "K12"}],
		# Blueprint: blue cloth, white lines
		[&"blueprint_hood", GearLooksLoot.hood("bBc", "Aw")],
		[&"blueprint_mantle", {"parts": [GearLooksLoot.mantle("bBc")]}],
		[&"blueprint_robe", _robe("bBc", "Aw")],
		[&"blueprint_slippers", {"parts": [], "boots": "bBw"}],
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


static func _press_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), "1234", {"name": "h", "gloss": true}
		),
		PuppetParts.face_window(Vector2(16, 18.4), Vector2(7.6, 4), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.8), "nyY", ["h"]),
	]
	p.append(_dot(2, Vector2(16, 6.4), Vector2(3.0, 2.8), "qYz"))
	return {"parts": p, "hides_hair": true}
