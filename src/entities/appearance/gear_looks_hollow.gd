class_name GearLooksHollow
extends RefCounted
## Armor looks for GearLooks (same format) of the three sets the Hollow's bosses
## drop, plus the Regent's cloak. Their pieces on the body are drawn in
## assets/_source/heroes/gear_hollow.txt; the items are in
## tools/content/hollow_items.gd. Icons have a row of their own (ICON_ROW), so
## this list can grow to 16 looks without moving other icons.

const ICON_ROW: int = 53
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return [
		# Bellwarden: green bronze from the drowned belfry
		[&"bellwarden_helm", _bell_helm()],
		[&"bellwarden_pauldrons", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[&"bellwarden_plate", _bell_plate()],
		[&"bellwarden_greaves", {"parts": [], "legs": "btT"}],
		[&"bellwarden_sabatons", {"parts": [], "boots": "yYz"}],
		# Threadstalker: black leather and white silk
		[&"threadstalker_hood", GearLooksLoot.hood("K12", "5w")],
		[&"threadstalker_spaulders", _silk_mantle()],
		[
			&"threadstalker_jerkin",
			GearLooksLoot.tunic(
				"K12",
				[[Rect2(6, 32.5, 20, 2.4), "rRq"], [Rect2(8, 27, 16, 1.6), "5w"]] as Array[Array]
			)
		],
		[&"threadstalker_leggings", {"parts": [], "legs": "K12"}],
		[&"threadstalker_boots", {"parts": [], "boots": "K1R"}],
		# Lampwright: night blue and brass
		[&"lampwright_hat", _lamp_hat()],
		[&"lampwright_mantle", _lamp_mantle()],
		[
			&"lampwright_robe",
			GearLooksLoot.robe(
				"KbB",
				[[Rect2(4, 38.4, 24, 4), "yYz"], [Rect2(14.5, 24, 3.2, 17), "Tuw"]] as Array[Array]
			)
		],
		[&"lampwright_leggings", {"parts": [], "legs": "KbB"}],
		[&"lampwright_slippers", {"parts": [], "boots": "bYz"}],
		# The Pale Regent's own
		[&"regents_pall", GearLooksLoot.cloak("45w", "Pv")],
	]


static func _bell_helm() -> Dictionary:
	var p: Array[Dictionary] = []
	p.append(
		PuppetParts.ball(
			HEAD,
			GEAR,
			Vector2(16, 12),
			Vector2(9.5, 10.5),
			"yYYz",
			{"name": "helm", "gloss": true}
		)
	)
	p.append(PuppetParts.face_window(Vector2(18, 20), Vector2(6.4, 4.5), ["head", "helm"]))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 15), Vector2(13.6, 2.6), "yYz"))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 1.8), Vector2(2.4, 2), "yYz"))
	for at: Vector2 in [Vector2(11, 9), Vector2(20, 7), Vector2(22, 11)]:
		p.append(PuppetParts.ball(HEAD, GEAR + 2, at, Vector2(1.7, 1.5), "tT", {"flat": true}))
	return {"parts": p, "hides_hair": true}


static func _bell_plate() -> Dictionary:
	return GearLooksLoot.tunic(
		"btT", [[Rect2(6, 32.5, 20, 2.4), "yYz"], [Rect2(6, 24, 20, 3), "yYz"]] as Array[Array]
	)


static func _silk_mantle() -> Dictionary:
	var parts: Array[Dictionary] = [GearLooksLoot.mantle("45w")]
	for x: float in [9.0, 14.0, 19.0, 23.5]:
		parts.append(
			PuppetParts.limb(
				"body",
				PuppetParts.L_MANTLE + 1,
				[Vector2(x, 26), Vector2(x - 0.5, 31)],
				Vector2(1.1, 0.7),
				"5w"
			)
		)
	parts.append(
		PuppetParts.ball("body", PuppetParts.L_MANTLE + 2, Vector2(16, 25), Vector2(1.8, 1.8), "Rq")
	)
	return {"parts": parts}


static func _lamp_hat() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 10), Vector2(10, 6), "KbB", {"name": "hat"}),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 10, 22, 2.4), "yYz", ["hat"]),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 13.5), Vector2(14, 2.6), "KbB"),
		PuppetParts.ball(HEAD, GEAR + 3, Vector2(16, 3.6), Vector2(3.4, 3.6), "Yzw"),
	]
	return {"parts": p, "flat_hair": true}


static func _lamp_mantle() -> Dictionary:
	return {
		"parts":
		[
			GearLooksLoot.mantle("KbB"),
			PuppetParts.ball(
				"body", PuppetParts.L_MANTLE + 1, Vector2(16.5, 26), Vector2(2.4, 2.4), "Yzw"
			),
		]
	}
