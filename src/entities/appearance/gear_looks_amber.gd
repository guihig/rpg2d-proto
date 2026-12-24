class_name GearLooksAmber
extends RefCounted
## Armor looks for GearLooks (same format) found in the Amberlands: six suits of
## five pieces, two per rarity from uncommon to epic, and two cloaks. Their
## pieces on the body are in assets/_source/heroes/gear_amber.txt; the items are
## in tools/content/amber_items.gd. Icons fill the rows from ICON_ROW on: append
## new looks at the end.

const ICON_ROW: int = 92
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _uncommon() + _rare() + _epic() + _cloaks()


static func _uncommon() -> Array[Array]:
	return [
		# Dunewalker: sun-bleached cloth, a red band against the glare
		[&"dunewalker_wrap", GearLooksLoot.hood("iaA", "rRq")],
		[&"dunewalker_mantle", {"parts": [GearLooksLoot.mantle("7ia")]}],
		[&"dunewalker_tunic", _tunic("iaA", "7iR", "aAw")],
		[&"dunewalker_trousers", {"parts": [], "legs": "67i"}],
		[&"dunewalker_boots", {"parts": [], "boots": "iaA"}],
		# Harborguard: bronze scale and sea-blue cloth
		[&"harborguard_helm", _crested_helm("mlj", "bBc")],
		[&"harborguard_pauldrons", {"parts": GearLooksLoot.pauldrons("mlj")}],
		[&"harborguard_mail", _tunic("mlj", "nyY", "bBc")],
		[&"harborguard_greaves", {"parts": [], "legs": "bBc"}],
		[&"harborguard_sabatons", {"parts": [], "boots": "mlj"}],
	]


static func _rare() -> Array[Array]:
	return [
		# Palmweave: plaited leaf over cream linen
		[&"palmweave_hat", _straw_hat()],
		[&"palmweave_mantle", {"parts": [GearLooksLoot.mantle("GhH")]}],
		[&"palmweave_robe", _robe("aAw", "gGh")],
		[&"palmweave_leggings", {"parts": [], "legs": "GhH"}],
		[&"palmweave_sandals", {"parts": [], "boots": "mlj"}],
		# Caravaneer: riveted leather for the long road
		[&"caravaneer_helm", _crested_helm("fsS", "tTu")],
		[&"caravaneer_spaulders", {"parts": GearLooksLoot.pauldrons("nsD")}],
		[&"caravaneer_brigandine", _tunic("fsD", "nmj", "yYz")],
		[&"caravaneer_chaps", {"parts": [], "legs": "nfs"}],
		[&"caravaneer_boots", {"parts": [], "boots": "fsY"}],
	]


static func _epic() -> Array[Array]:
	return [
		# Sunplate: gilded plate with the noon sun on it
		[&"sunplate_helm", _sun_helm()],
		[&"sunplate_pauldrons", {"parts": GearLooksLoot.pauldrons("Yzw")}],
		[&"sunplate_cuirass", _tunic("yYz", "nrR", "qww")],
		[&"sunplate_legguards", {"parts": [], "legs": "yYz"}],
		[&"sunplate_sabatons", {"parts": [], "boots": "Yzw"}],
		# Noonsilk: crimson silk, gold thread
		[&"noonsilk_veil", GearLooksLoot.hood("rRq", "Yzw")],
		[&"noonsilk_mantle", {"parts": [GearLooksLoot.mantle("zww")]}],
		[&"noonsilk_robe", _robe("rRq", "Yzw")],
		[&"noonsilk_leggings", {"parts": [], "legs": "rRq"}],
		[&"noonsilk_slippers", {"parts": [], "boots": "Yzw"}],
	]


static func _cloaks() -> Array[Array]:
	return [
		[&"saltwind_cloak", GearLooksLoot.cloak("Bcu", "5w")],
		[&"goldthread_cape", GearLooksLoot.cloak("nrY", "zw")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[Rect2(6, 32.5, 20, 2.4), belt], [Rect2(14, 22, 4, 11), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


static func _crested_helm(ramp: String, crest: String) -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 9.5), Vector2(10.5, 7.5), ramp, {"gloss": true}),
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 13.5), Vector2(12.5, 2.4), ramp),
		PuppetParts.limb(HEAD, GEAR + 2, [Vector2(20, 3), Vector2(8, 4)], Vector2(2.6, 2.6), crest),
	]
	return {"parts": p, "flat_hair": true}


static func _straw_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 8.5), Vector2(8.5, 6), "ljA", {"name": "hat"}),
		PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 13), Vector2(14.5, 2.8), "ljA"),
		PuppetParts.decal(HEAD, GEAR + 2, Rect2(5, 9, 22, 2.4), "gGh", ["hat"]),
	]
	return {"parts": p, "flat_hair": true}


static func _sun_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 13.5), Vector2(11, 10.5), "yYzw", {"name": "h", "gloss": true}
		),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(8, 13, 18, 3), "KK", ["h"]),
	]
	for side: float in [-1.0, 1.0]:
		for tip: Vector2 in [Vector2(5, -9), Vector2(6, -3)]:
			var base: Vector2 = Vector2(16 + 9 * side, 10)
			var end: Vector2 = base + Vector2(tip.x * side, tip.y)
			p.append(PuppetParts.limb(HEAD, GEAR + 3, [base, end], Vector2(2, 1), "Yzw"))
	p.append(PuppetParts.ball(HEAD, GEAR + 4, Vector2(17, 7), Vector2(3, 3), "Rqw"))
	return {"parts": p, "hides_hair": true}
