class_name GearLooksMaw
extends RefCounted
## Armor looks for GearLooks (same format) found in the Greenmaw: four suits of five
## pieces (Fernweave and Barkmail for its lower jaw, Drumhide and Stormroot for the
## upper one) and two cloaks. Their pieces on the body are in
## assets/_source/heroes/gear_maw.txt; the items are in tools/content/maw_items.gd.
## Icons fill the rows from ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 210
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return [
		# Fernweave: young green fronds, curled where they end
		[&"fernweave_hood", _curled_hood()],
		[&"fernweave_mantle", {"parts": [GearLooksLoot.mantle("GhH")]}],
		[&"fernweave_robe", _robe("GhH", "yYz")],
		[&"fernweave_leggings", {"parts": [], "legs": "gGh"}],
		[&"fernweave_sandals", {"parts": [], "boots": "mlj"}],
		# Barkmail: plates of bark over moss
		[&"barkmail_helm", _bark_helm()],
		[&"barkmail_pauldrons", {"parts": GearLooksLoot.pauldrons("nml")}],
		[&"barkmail_cuirass", _tunic("nml", "gGh", "Gh")],
		[&"barkmail_greaves", {"parts": [], "legs": "nmg"}],
		[&"barkmail_boots", {"parts": [], "boots": "nml"}],
		# Drumhide: pale skin on red wood, and a face to wear
		[&"drumhide_mask", _mask()],
		[&"drumhide_spaulders", {"parts": GearLooksLoot.pauldrons("lj0")}],
		[&"drumhide_vest", _tunic("mlj", "rRq", "0A")],
		[&"drumhide_kilt", {"parts": [], "legs": "rRq"}],
		[&"drumhide_boots", {"parts": [], "boots": "lj0"}],
		# Stormroot: night blue with the lightning still in it
		[&"stormroot_crown", _storm_crown()],
		[&"stormroot_mantle", {"parts": [GearLooksLoot.mantle("Bcw")]}],
		[&"stormroot_robe", _robe("KbB", "Bcw")],
		[&"stormroot_leggings", {"parts": [], "legs": "Kbc"}],
		[&"stormroot_boots", {"parts": [], "boots": "bBc"}],
		# Cloaks
		[&"petalfall_cloak", GearLooksLoot.cloak("qeE", "Gh")],
		[&"thunderhide_cape", GearLooksLoot.cloak("pbB", "cw")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


static func _curled_hood() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("GhH", "yYz")
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(16 + 7 * side, 6)
		var tip: Vector2 = root + Vector2(4 * side, -4)
		(look.parts as Array).append(
			PuppetParts.limb(HEAD, GEAR + 1, [root, tip], Vector2(1.6, 1.2), "GhH")
		)
		(look.parts as Array).append(
			PuppetParts.ball(HEAD, GEAR + 2, tip, Vector2(2.6, 2.6), "gGH")
		)
	return look


static func _bark_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 12.5), Vector2(11.2, 9), "nmlj", {"name": "h"}),
		PuppetParts.face_window(Vector2(18.5, 18.5), Vector2(7, 5.5), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 11.5, 22, 2), "gGh", ["h"]),
	]
	for tip: Vector2 in [Vector2(11, 0.5), Vector2(20, -0.5)]:
		p.append(PuppetParts.limb(HEAD, GEAR + 2, [Vector2(15, 5), tip], Vector2(1.2, 2.6), "GhH"))
	return {"parts": p, "hides_hair": true}


static func _mask() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 14.5), Vector2(11, 11.5), "lj0A", {"name": "h"}),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(8, 9, 16, 2), "rRq", ["h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(9.5, 12.5, 4, 4), "KK", ["h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(18.5, 12.5, 4, 4), "KK", ["h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(11, 20, 10, 2.6), "rR", ["h"]),
	]
	for side: float in [-1.0, 0.0, 1.0]:
		var root: Vector2 = Vector2(16 + 4 * side, 4)
		p.append(
			PuppetParts.limb(
				HEAD,
				PuppetParts.L_BEHIND_HEAD,
				[root, root + Vector2(4 * side, -5)],
				Vector2(1.4, 2),
				"gGh" if side == 0.0 else "rRq"
			)
		)
	return {"parts": p, "hides_hair": true}


static func _storm_crown() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 14), Vector2(11.5, 2.8), "123")
	]
	var behind: int = PuppetParts.L_BEHIND_HEAD
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(16 + 6 * side, 13)
		var bend: Vector2 = root + Vector2(1.0 * side, -4.5)
		p.append(PuppetParts.limb(HEAD, behind, [root, bend], Vector2(1.8, 1.4), "bBc"))
		for tip: Vector2 in [Vector2(5, -3.5), Vector2(-2, -4)]:
			var end: Vector2 = bend + Vector2(tip.x * side, tip.y)
			p.append(PuppetParts.limb(HEAD, behind, [bend, end], Vector2(1.3, 0.8), "Bcw"))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 13.5), Vector2(2.4, 2.4), "Bcw"))
	return {"parts": p}
