class_name GearLooksUndermaw
extends RefCounted
## Armor looks for GearLooks (same format) of the sets from the Honeyed Door (two of
## four pieces) and the Rootvault (three of four, and a cloak). Their pieces on the
## body are drawn in assets/_source/heroes/gear_undermaw.txt; the items are in
## tools/content/hive_items.gd and vault_items.gd. Icons fill the rows from
## ICON_ROW on: append new looks at the end.

const ICON_ROW: int = 236
const HEAD: String = "head"
const GEAR: int = PuppetParts.L_HEAD_GEAR


static func all() -> Array[Array]:
	return _hive() + _vault()


static func _hive() -> Array[Array]:
	return [
		# Combplate: wax pressed until it rings
		[&"combplate_helm", _comb_helm()],
		[&"combplate_pauldrons", {"parts": GearLooksLoot.pauldrons("yYz")}],
		[&"combplate_plate", _tunic("yYz", "Knm", "Yzw")],
		[&"combplate_boots", {"parts": [], "boots": "nyY"}],
		# Vigil: tallow and old rose
		[&"vigil_crown", _candle_crown()],
		[&"vigil_mantle", {"parts": [GearLooksLoot.mantle("iAw")]}],
		[&"vigil_robe", _robe("rRq", "aAw")],
		[&"vigil_slippers", {"parts": [], "boots": "9iA"}],
	]


static func _vault() -> Array[Array]:
	return [
		# Copperbound: what the sentries were made of
		[&"copperbound_helm", _copper_helm()],
		[&"copperbound_pauldrons", {"parts": GearLooksLoot.pauldrons("mlj")}],
		[&"copperbound_plate", _tunic("mlj", "gtT", "tTu")],
		[&"copperbound_boots", {"parts": [], "boots": "gtT"}],
		# Livewire: dark cloth with the current left on
		[&"livewire_mask", _wire_mask()],
		[&"livewire_spaulders", {"parts": GearLooksLoot.pauldrons("K1c")}],
		[&"livewire_jerkin", _tunic("K12", "Bcu", "cuw")],
		[&"livewire_boots", {"parts": [], "boots": "KbB"}],
		# Deepsap: root and new leaf
		[&"deepsap_crown", _sap_crown()],
		[&"deepsap_mantle", {"parts": [GearLooksLoot.mantle("nml")]}],
		[&"deepsap_robe", _robe("gGh", "hHw")],
		[&"deepsap_slippers", {"parts": [], "boots": "nml"}],
		# The Taproot's own
		[&"canopy_cape", GearLooksLoot.cloak("nmh", "hH")],
	]


static func _tunic(ramp: String, belt: String, middle: String) -> Dictionary:
	return GearLooksLoot.tunic(
		ramp, [[GearLooksLoot.belt(), belt], [Rect2(14.5, 22, 3, 12), middle]] as Array[Array]
	)


static func _robe(ramp: String, trim: String) -> Dictionary:
	return GearLooksLoot.robe(
		ramp, [[Rect2(4, 38.4, 24, 4), trim], [Rect2(14.5, 24, 3.2, 15), trim]] as Array[Array]
	)


static func _comb_helm() -> Dictionary:
	var p: Array[Dictionary] = [
		PuppetParts.ball(HEAD, GEAR, Vector2(16, 13), Vector2(11.6, 10), "nyYz", {"name": "h"}),
		PuppetParts.face_window(Vector2(16, 18.5), Vector2(7.5, 5), ["head", "h"]),
		PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 12, 22, 1.6), "n", ["h"]),
		PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 9), Vector2(2.6, 2.8), "Yzw"),
	]
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(16 + 5 * side, 4)
		p.append(
			PuppetParts.limb(
				HEAD, GEAR + 1, [root, root + Vector2(3 * side, -3)], Vector2(1.1, 0.8), "nm"
			)
		)
	return {"parts": p, "hides_hair": true}


static func _candle_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	for i: int in range(-2, 3):
		var foot: Vector2 = Vector2(16 + i * 4.6, 15)
		var top: Vector2 = foot - Vector2(0, 7.0 - absi(i) * 1.2)
		p.append(PuppetParts.limb(HEAD, GEAR, [foot, top], Vector2(1.5, 1.5), "iAw"))
		p.append(PuppetParts.ball(HEAD, GEAR + 1, top - Vector2(0, 2.4), Vector2(1.2, 1.8), "Yzw"))
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 16), Vector2(11.5, 2.2), "yYz"))
	return {"parts": p, "flat_hair": true}


static func _copper_helm() -> Dictionary:
	return {
		"parts":
		(
			[
				PuppetParts.ball(
					HEAD,
					GEAR,
					Vector2(16, 13),
					Vector2(11.6, 10),
					"fdDS",
					{"name": "h", "gloss": true}
				),
				PuppetParts.face_window(Vector2(16, 17), Vector2(8, 3.4), ["head", "h"]),
				PuppetParts.decal(HEAD, GEAR + 1, Rect2(5, 11, 22, 1.8), "tTu", ["h"]),
				PuppetParts.limb(
					HEAD, GEAR + 1, [Vector2(16, 4), Vector2(16, 0.5)], Vector2(1.2, 1.6), "tTu"
				),
			]
			as Array[Dictionary]
		),
		"hides_hair": true
	}


static func _wire_mask() -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood("K12", "Bcu")
	for side: float in [-1.0, 1.0]:
		var bend: Vector2 = Vector2(16 + 4 * side, 5)
		var tip: Vector2 = Vector2(16 + 9 * side, 0.5)
		(look.parts as Array).append(
			PuppetParts.limb(HEAD, GEAR + 3, [Vector2(16, 8), bend, tip], Vector2(0.9, 0.7), "cuw")
		)
	return look


static func _sap_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	for i: int in [-2, -1, 1, 2]:
		var root: Vector2 = Vector2(16 + i * 4.2, 14)
		var tip: Vector2 = Vector2(16 + i * 5.8, 2.0 + absi(i) * 1.4)
		p.append(PuppetParts.limb(HEAD, GEAR, [root, tip], Vector2(1.7, 0.8), "nml"))
		p.append(PuppetParts.ball(HEAD, GEAR + 1, tip, Vector2(1.6, 1.4), "GhH"))
	p.append(PuppetParts.ball(HEAD, GEAR + 1, Vector2(16, 15), Vector2(11.4, 2.4), "nml"))
	p.append(PuppetParts.ball(HEAD, GEAR + 2, Vector2(16, 14), Vector2(2.4, 3), "GhHw"))
	return {"parts": p, "flat_hair": true}
