class_name GearLooksLoot
extends RefCounted
## More armor looks for GearLooks (same format): the pieces found as loot, by
## slot, plain ones first and legendaries last. Items: tools/content/armor_loot.gd.
## Append new looks at the end of a slot's list; then rebuild art and content,
## since the icon cells follow this order.

const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _heads() + _shoulders() + _chests() + _cloaks() + _legs_and_feet()


# --- Head -------------------------------------------------------------------------------


static func _heads() -> Array[Array]:
	return [
		[&"padded_cap", {"parts": _cap("890", "78"), "flat_hair": true}],
		[&"kettle_helm", _kettle_helm()],
		[&"feathered_cap", _feathered_cap()],
		[&"scholars_cap", _scholars_cap()],
		[&"knights_greathelm", _greathelm("345w", "yYz", "bBc")],
		[&"mirage_hood", _hood("890", "tTu")],
		[&"moonsilk_hat", _hat("45w", "pPv")],
		[&"ashen_warhelm", _ashen_warhelm()],
		[&"briar_crown", _briar_crown()],
		[&"sunforged_helm", _sunforged_helm()],
		[&"starbrim_hat", _starbrim_hat()],
		[&"nameless_cowl", _nameless_cowl()],
		[&"lanternhorn_circlet", _lanternhorn_circlet()],
		[&"eldertide_crown", _eldertide_crown()],
	]


static func _cap(ramp: String, band: String) -> Array[Dictionary]:
	return [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 10.5), Vector2(11, 6.5), ramp, {"name": "cap"}),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(4, 12.5, 24, 2.4), band, ["cap"]),
	]


static func _kettle_helm() -> Dictionary:
	var p: Array[Dictionary] = []
	p.append(
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 9), Vector2(9.5, 6.5), "2345", {"gloss": true})
	)
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 12.5), Vector2(14, 2.4), "234"))
	return {"parts": p, "flat_hair": true}


static func _feathered_cap() -> Dictionary:
	var p: Array[Dictionary] = _cap("gGh", "nm")
	p.append(_stroke(HEAD, GEAR + 2, Vector2(9, 11), Vector2(3.5, 1), Vector2(2.2, 1), "rRq"))
	return {"parts": p, "flat_hair": true}


static func _scholars_cap() -> Dictionary:
	var p: Array[Dictionary] = _cap("bBB", "yYz")
	p.append(PuppetParts.decal(HEAD, GEAR + 2, Rect2(3, 4, 26, 3), "bB", ["cap"]))
	p.append(_stroke(HEAD, GEAR + 3, Vector2(24, 7), Vector2(27.5, 13), Vector2(1.2, 1.6), "yYz"))
	return {"parts": p, "flat_hair": true}


## Closed helm with a brow band and a crest on top.
static func _greathelm(ramp: String, band: String, crest: String) -> Dictionary:
	var p: Array[Dictionary] = []
	p.append(
		PuppetParts.ball(
			HEAD, GEAR, Vector2(16, 14), Vector2(11.4, 10.5), ramp, {"name": "helm", "gloss": true}
		)
	)
	p.append(PuppetParts.face_window(Vector2(19, 17.6), Vector2(6.6, 3.6), ["head", "helm"]))
	p.append(PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 11.2, 22, 2.2), band, ["helm"]))
	p.append(_stroke(HEAD, GEAR + 2, Vector2(19, 3.5), Vector2(8, 5), Vector2(2.4, 3), crest))
	return {"parts": p, "hides_hair": true}


## Hood with a colored hem over the brow.
static func _hood(ramp: String, hem: String) -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 14), Vector2(11.5, 10.5), ramp, {"name": "hood"}),
		PuppetParts.face_window(Vector2(18.5, 17.8), Vector2(7.4, 6), ["hood"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(7, 9.4, 21, 2.6), hem, ["hood"]),
	]
	return {"parts": p, "hides_hair": true}


static func _hat(ramp: String, band: String, brim: float = 13.5) -> Dictionary:
	var p: Array[Dictionary] = [
		# A crown under the point, so no hair pokes out beside it.
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 9), Vector2(11, 5.5), ramp),
		PuppetParts.cone(
			HEAD,
			GEAR,
			[Vector2(7, 0.5), Vector2(16, 10)],
			Vector2(0, 8),
			ramp,
			0.0,
			{"name": "hat"}
		),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 7, 22, 2.4), band, ["hat"]),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 10.5), Vector2(brim, 2.6), ramp),
	]
	return {"parts": p, "flat_hair": true}


static func _ashen_warhelm() -> Dictionary:
	var look: Dictionary = _greathelm("K122", "RqY", "Rqz")
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 9 * side, 10)
		(look.parts as Array).append(
			_stroke(
				HEAD, GEAR + 3, base, base + Vector2(4.5 * side, -7.5), Vector2(2.4, 0.9), "123"
			)
		)
	return look


static func _briar_crown() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 10), Vector2(11.5, 2.6), "ngG")
	]
	for x: float in [6.0, 11.0, 21.0, 26.0]:
		p.append(_stroke(HEAD, GEAR, Vector2(x, 9.5), Vector2(x - 1, 4), Vector2(1.5, 0.8), "nm"))
	for at: Vector2 in [Vector2(9, 9.5), Vector2(16.5, 8), Vector2(23.5, 9.5)]:
		p.append(PuppetParts.ball(HEAD, GEAR + 1, at, Vector2(2.7, 2.5), "rRq"))
	return {"parts": p, "flat_hair": true}


static func _sunforged_helm() -> Dictionary:
	var look: Dictionary = _greathelm("yYz", "5w", "5w")
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 9.5 * side, 13)
		for tip: Vector2 in [Vector2(4.5, -9), Vector2(5, -4.5)]:
			(look.parts as Array).append(
				_stroke(
					HEAD, GEAR + 3, base, base + Vector2(tip.x * side, tip.y), Vector2(2, 1.1), "5w"
				)
			)
	return look


static func _starbrim_hat() -> Dictionary:
	var look: Dictionary = _hat("KbB", "yYz", 15.0)
	var parts: Array[Dictionary] = look.parts
	parts.append(PuppetParts.ball(HEAD, GEAR + 4, Vector2(7.5, 1.8), Vector2(2.6, 2.4), "zw"))
	for at: Vector2 in [Vector2(6, 10.5), Vector2(16, 11), Vector2(26, 10.5)]:
		parts.append(PuppetParts.ball(HEAD, GEAR + 4, at, Vector2(1.3, 1.3), "z"))
	return look


## No face under this hood, just two lights.
static func _nameless_cowl() -> Dictionary:
	var look: Dictionary = _hood("K12", "pPv")
	var parts: Array[Dictionary] = look.parts
	parts.append(PuppetParts.decal(HEAD, PuppetParts.L_MASK, Rect2(8, 9, 20, 18), "K", ["face"]))
	for x: float in [16.0, 22.0]:
		parts.append(
			PuppetParts.ball(
				HEAD, PuppetParts.L_TOP, Vector2(x, 17), Vector2(1.7, 1.6), "u", {"flat": true}
			)
		)
	return look


static func _lanternhorn_circlet() -> Dictionary:
	var p: Array[Dictionary] = []
	var behind: int = PuppetParts.L_BEHIND_HEAD
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 6 * side, 9)
		var tip: Vector2 = base + Vector2(5 * side, -5)
		p.append(_stroke(HEAD, behind, base, tip, Vector2(2.1, 1.3), "yYz"))
		p.append(PuppetParts.ball(HEAD, behind + 1, tip, Vector2(2.6, 2.6), "Tuw"))
	p.append(PuppetParts.decal(HEAD, GEAR, Rect2(5, 10.5, 22, 2.4), "yYz", ["hair", "head"]))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(18, 11), Vector2(2.2, 2.2), "Tuw"))
	return {"parts": p}


static func _eldertide_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	var behind: int = PuppetParts.L_BEHIND_HEAD
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 5 * side, 8)
		var tip: Vector2 = base + Vector2(8 * side, -6.5)
		p.append(_stroke(HEAD, behind, base, tip, Vector2(2.0, 1.1), "45w"))
		for at: float in [0.35, 0.7]:
			var fork: Vector2 = base.lerp(tip, at)
			p.append(_stroke(HEAD, behind, fork, fork + Vector2(0, -5), Vector2(1.5, 0.9), "45w"))
	for at: Vector2 in [Vector2(8, 9), Vector2(12.5, 7.5), Vector2(20, 7.5), Vector2(24.5, 9)]:
		p.append(PuppetParts.ball(HEAD, GEAR, at, Vector2(2.8, 2.3), "GhH"))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16.5, 7.5), Vector2(2.5, 2.5), "Yzw"))
	return {"parts": p}


# --- Shoulders --------------------------------------------------------------------------


static func _shoulders() -> Array[Array]:
	var mantle: int = PuppetParts.L_MANTLE
	var horned: Array[Dictionary] = _pauldrons("K12")
	horned.append(_stroke("arm_b", 43, Vector2(9.5, 25), Vector2(5, 20), Vector2(1.9, 0.9), "RqY"))
	horned.append(
		_stroke("arm_f", 13, Vector2(22.5, 25), Vector2(27, 20), Vector2(1.9, 0.9), "RqY")
	)
	var feathers: Array[Dictionary] = [_mantle("5ww")]
	for x: float in [9.0, 13.5, 18.5, 23.0]:
		feathers.append(
			_stroke("body", mantle + 1, Vector2(x, 27), Vector2(x, 31.5), Vector2(1.7, 1.0), "Tu")
		)
	var bear: Array[Dictionary] = [_mantle("677", 5.0)]
	for x: float in [10.0, 22.0]:
		bear.append(PuppetParts.ball("body", mantle + 1, Vector2(x, 24.5), Vector2(3.2, 3), "789"))
	var runes: Array[Dictionary] = [_mantle("K12", 4.5)]
	for x: float in [10.0, 15.5, 21.0]:
		runes.append(
			PuppetParts.ball("body", mantle + 1, Vector2(x, 26.5), Vector2(1.4, 1.6), "Tu")
		)
	return [
		[&"canvas_spaulders", {"parts": _pauldrons("890")}],
		[&"fur_collar", {"parts": [_mantle("nml")]}],
		[&"studded_spaulders", {"parts": _pauldrons("nmY")}],
		[&"scribes_mantle", {"parts": [_mantle("bBc")]}],
		[&"bear_mantle", {"parts": bear}],
		[&"runed_mantle", {"parts": runes}],
		[&"emberhorn_pauldrons", {"parts": horned}],
		[&"wispfeather_mantle", {"parts": feathers}],
	]


static func _pauldrons(ramp: String) -> Array[Dictionary]:
	return [
		PuppetParts.ball(
			"arm_b", PuppetParts.L_ARM_B_GEAR, Vector2(10.5, 26), Vector2(3.8, 3.4), ramp
		),
		PuppetParts.ball(
			"arm_f", PuppetParts.L_ARM_F_GEAR, Vector2(21.5, 26), Vector2(4, 3.6), ramp
		),
	]


static func _mantle(ramp: String, tall: float = 4.0) -> Dictionary:
	return PuppetParts.ball(
		"body", PuppetParts.L_MANTLE, Vector2(16, 25.8), Vector2(9.5, tall), ramp
	)


# --- Chest ------------------------------------------------------------------------------


static func _chests() -> Array[Array]:
	return [
		[&"chain_hauberk", _tunic("234", [[_belt(), "nm"], [_collar(), "45"]])],
		[&"hunters_vest", _tunic("gGh", [[_belt(), "nm"], [_middle(), "mlj"]])],
		[&"adept_robe", _robe("pPv", [[_hem(), "yYz"], [_middle(), "yYz"]])],
		[&"steel_cuirass", _tunic("45w", [[_belt(), "bBc"], [_middle(), "34"]])],
		[&"shadestitched_leathers", _tunic("K12", [[_belt(), "tTu"], [_middle(), "tT"]])],
		[&"moonsilk_robe", _robe("45w", [[_hem(), "pPv"], [_middle(), "Pv"]])],
		[&"obsidian_plate", _tunic("K12", [[_belt(), "RqY"], [_middle(), "Rq"]])],
		[&"voidsilk_robe", _robe("KpP", [[_hem(), "Pvw"], [_middle(), "vw"]])],
		[&"wyrmhide_jerkin", _tunic("rRq", [[_belt(), "K1"], [_middle(), "yYz"]])],
		[&"sunforged_plate", _tunic("yYz", [[_belt(), "bBc"], [_middle(), "5w"]])],
		[&"galewoven_jerkin", _tunic("tTu", [[_belt(), "yYz"], [_middle(), "5w"]])],
		[&"quiet_stars_robe", _starry_robe()],
		[&"nightweave_leathers", _tunic("Kpp", [[_belt(), "Tu"], [_middle(), "Pv"]])],
		[&"many_voices_vestment", _robe("5ww", [[_hem(), "Tu"], [_middle(), "yYz"]])],
		[&"heartgrove_robe", _robe("gGh", [[_hem(), "yYz"], [_middle(), "hH"]])],
	]


static func _belt() -> Rect2:
	return Rect2(6, 32.5, 20, 2.4)


static func _middle() -> Rect2:
	return Rect2(14.5, 24, 3.2, 17)


static func _hem() -> Rect2:
	return Rect2(4, 38.4, 24, 4)


static func _collar() -> Rect2:
	return Rect2(6, 24, 20, 3)


static func _tunic(ramp: String, bands: Array[Array]) -> Dictionary:
	return {"sleeve": ramp, "parts": _banded(PuppetParts.tunic(ramp), bands)}


static func _robe(ramp: String, bands: Array[Array]) -> Dictionary:
	return {"sleeve": ramp, "sleeve_width": 2.6, "parts": _banded(PuppetParts.robe(ramp), bands)}


## `bands` are [rect, ramp] stripes on the garment; the first is drawn on top.
static func _banded(garment: Dictionary, bands: Array[Array]) -> Array[Dictionary]:
	var p: Array[Dictionary] = [garment]
	for i: int in range(bands.size() - 1, -1, -1):
		p.append(
			PuppetParts.decal("body", PuppetParts.L_BODY_GEAR, bands[i][0], bands[i][1], ["body"])
		)
	return p


static func _starry_robe() -> Dictionary:
	var look: Dictionary = _robe("KbB", [[_hem(), "yYz"]])
	for at: Vector2 in [Vector2(12.5, 29), Vector2(19, 27), Vector2(17, 33), Vector2(11.5, 36)]:
		(look.parts as Array).append(
			PuppetParts.ball(
				"body", PuppetParts.L_BODY_GEAR + 1, at, Vector2(1.4, 1.4), "z", {"flat": true}
			)
		)
	return look


# --- Cloaks -----------------------------------------------------------------------------


static func _cloaks() -> Array[Array]:
	var wings: Dictionary = _cloak("tTu", "Yz")
	for i: int in 3:
		for side: float in [-1.0, 1.0]:
			var base: Vector2 = Vector2(14 + 4 * side, 26 + i * 4)
			(wings.parts as Array).append(
				_stroke(
					"body",
					PuppetParts.L_CLOAK + 1,
					base,
					base + Vector2(7 * side, 3),
					Vector2(2.2, 1.0),
					"5w"
				)
			)
	return [
		[&"grey_cloak", _cloak("234", "nm")],
		[&"rust_cloak", _cloak("678", "Yz")],
		[&"tidecloth_cloak", _cloak("bBc", "5w")],
		[&"emberlined_cloak", _cloak("rRq", "yY")],
		[&"mist_cloak", _cloak("45w", "Tu")],
		[&"cinder_cloak", _cinder_cloak()],
		[&"galewing_cloak", wings],
	]


static func _cloak(ramp: String, clasp: String) -> Dictionary:
	return {
		"icon_alone": true,
		"parts":
		[
			PuppetParts.cone(
				"body",
				PuppetParts.L_CLOAK,
				[Vector2(15, 23), Vector2(13.5, 40)],
				Vector2(6, 9),
				ramp,
				1.5,
				{"name": "cloak"}
			),
			PuppetParts.ball(
				"body", PuppetParts.L_MANTLE, Vector2(19, 24.5), Vector2(1.7, 1.7), clasp
			),
		]
	}


static func _cinder_cloak() -> Dictionary:
	var look: Dictionary = _cloak("K12", "Yz")
	for band: Array in [[Rect2(2, 35, 24, 3), "Rq"], [Rect2(2, 38, 24, 5), "qYz"]]:
		(look.parts as Array).append(
			PuppetParts.decal("body", PuppetParts.L_CLOAK + 1, band[0], band[1], ["cloak"])
		)
	return look


# --- Legs, feet -------------------------------------------------------------------------


static func _legs_and_feet() -> Array[Array]:
	var out: Array[Array] = []
	var legs: Dictionary[StringName, String] = {
		&"patched_breeches": "890",
		&"riveted_greaves": "345",
		&"fleet_trousers": "gGh",
		&"steel_greaves": "45w",
		&"moonsilk_leggings": "Pvw",
		&"obsidian_legplates": "KRq",
	}
	var boots: Dictionary[StringName, String] = {
		&"wooden_clogs": "mlj",
		&"iron_sabatons": "345",
		&"trail_boots": "gGh",
		&"steel_sabatons": "45w",
		&"fenstrider_boots": "tTu",
		&"cinderstep_boots": "RqY",
	}
	for id: StringName in legs:
		out.append([id, {"parts": [], "legs": legs[id]}])
	for id: StringName in boots:
		out.append([id, {"parts": [], "boots": boots[id]}])
	return out


static func _stroke(
	tag: String, layer: int, from: Vector2, to: Vector2, radii: Vector2, ramp: String
) -> Dictionary:
	return PuppetParts.limb(tag, layer, [from, to], radii, ramp)
