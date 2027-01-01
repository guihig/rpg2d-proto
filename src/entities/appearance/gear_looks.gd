class_name GearLooks
extends RefCounted
## The armor looks: look id -> body styling for the hero sheet, plus the shapes
## its item icon is drawn from. On a character the look itself is the pixel
## pieces named after the id in assets/_source/heroes/gear.txt (HeroPieces).
##   parts        icon shapes (see PuppetParts for the format)
##   sleeve       ramp for both sleeves (a chest piece); PuppetParts.SKIN = bare
##   sleeve_width thicker sleeves for robes
##   legs         ramp for the legs (trousers)
##   boots        ramp for boots over the lower legs
##   hides_hair   true for helms and hoods
##   flat_hair    true for hats: spiky hair lies down under them
##   icon_alone   draw the icon without the body (things worn behind it)
## EquipmentData.look picks one. Looks marked "npc" are townsfolk outfits with
## no item. Each item look gets an icon in the world atlas (rows ICON_ROW+),
## drawn by tools/build_art.gd in catalog order; see icon_slot().
## Looks for the armor that only drops, sells or gets forged are in GearLooksLoot,
## the dungeon sets in GearLooksHollow and GearLooksDeep, the Amberlands' in
## GearLooksAmber, those of its dungeons in GearLooksTombs, of the Skerrows' in
## GearLooksDeeps, of the Greenmaw in GearLooksMaw and
## GearLooksUndermaw, of the Kiln in GearLooksKiln, of the Russet Marches in
## GearLooksMarches, of its dungeons in GearLooksOldWar, and the smith's own in GearLooksForge.
## Original designs; the style is chibi "toy" (see docs/ART_PIPELINE.md).

const ICON_ROW: int = 45
const ICON_COLUMNS: int = 16

static var _catalog: Dictionary[StringName, Dictionary] = {}
static var _order: Array[StringName] = []


static func find(id: StringName) -> Dictionary:
	_ensure()
	return _catalog.get(id, {})


static func has(id: StringName) -> bool:
	_ensure()
	return _catalog.has(id)


## Item looks in icon order (the later catalogs come last) (townsfolk-only looks excluded).
static func item_looks() -> Array[StringName]:
	_ensure()
	var out: Array[StringName] = []
	for id: StringName in _order:
		if not _catalog[id].get("npc", false):
			out.append(id)
	return out


## Atlas cell (in tiles) of the item icon for look `id`.
static func icon_slot(id: StringName) -> Vector2i:
	var index: int = item_looks().find(id)
	if index < 0:
		return Vector2i(-1, -1)
	# The later catalogs, at the end of the list, have icon rows of their own.
	var first: int = item_looks().size()
	for block: Array in [
		[GearLooksGyre.all().size(), GearLooksGyre.ICON_ROW, GearLooksGyre.ICON_COLUMN],
		[GearLooksLoft.all().size(), GearLooksLoft.ICON_ROW, GearLooksLoft.ICON_COLUMN],
		[GearLooksSky.all().size(), GearLooksSky.ICON_ROW, GearLooksSky.ICON_COLUMN],
		[GearLooksDark.all().size(), GearLooksDark.ICON_ROW],
		[GearLooksBone.all().size(), GearLooksBone.ICON_ROW],
		[GearLooksGiant.all().size(), GearLooksGiant.ICON_ROW],
		[GearLooksWorks.all().size(), GearLooksWorks.ICON_ROW],
		[GearLooksBrass.all().size(), GearLooksBrass.ICON_ROW],
		[GearLooksLantern.all().size(), GearLooksLantern.ICON_ROW],
		[GearLooksDusk.all().size(), GearLooksDusk.ICON_ROW],
		[GearLooksUnderneath.all().size(), GearLooksUnderneath.ICON_ROW],
		[GearLooksTide.all().size(), GearLooksTide.ICON_ROW],
		[GearLooksWinter.all().size(), GearLooksWinter.ICON_ROW],
		[GearLooksRime.all().size(), GearLooksRime.ICON_ROW],
		[GearLooksOldWar.all().size(), GearLooksOldWar.ICON_ROW],
		[GearLooksMarches.all().size(), GearLooksMarches.ICON_ROW],
		[GearLooksKiln.all().size(), GearLooksKiln.ICON_ROW],
		[GearLooksUndermaw.all().size(), GearLooksUndermaw.ICON_ROW],
		[GearLooksMaw.all().size(), GearLooksMaw.ICON_ROW],
		[GearLooksDeeps.all().size(), GearLooksDeeps.ICON_ROW],
		[GearLooksSkerry.all().size(), GearLooksSkerry.ICON_ROW],
		[GearLooksHide.all().size(), GearLooksHide.ICON_ROW],
		[GearLooksForge.all().size(), GearLooksForge.ICON_ROW],
		[GearLooksTombs.all().size(), GearLooksTombs.ICON_ROW],
		[GearLooksAmber.all().size(), GearLooksAmber.ICON_ROW],
		[GearLooksDeep.all().size(), GearLooksDeep.ICON_ROW],
		[GearLooksHollow.all().size(), GearLooksHollow.ICON_ROW],
	]:
		first -= block[0]
		if index >= first:
			var place: int = index - first
			var column: int = block[2] if block.size() > 2 else 0
			return Vector2i(column + place % ICON_COLUMNS, block[1] + place / ICON_COLUMNS)
	return Vector2i(index % ICON_COLUMNS, ICON_ROW + index / ICON_COLUMNS)


static func _ensure() -> void:
	if not _catalog.is_empty():
		return
	var catalogs: Array[Array] = [
		_all(),
		GearLooksLoot.all(),
		GearLooksHollow.all(),
		GearLooksDeep.all(),
		GearLooksAmber.all(),
		GearLooksTombs.all(),
		GearLooksForge.all(),
		GearLooksHide.all(),
		GearLooksSkerry.all(),
		GearLooksDeeps.all(),
		GearLooksMaw.all(),
		GearLooksUndermaw.all(),
		GearLooksKiln.all(),
		GearLooksMarches.all(),
		GearLooksOldWar.all(),
		GearLooksRime.all(),
		GearLooksWinter.all(),
		GearLooksTide.all(),
		GearLooksUnderneath.all(),
		GearLooksDusk.all(),
		GearLooksLantern.all(),
		GearLooksBrass.all(),
		GearLooksWorks.all(),
		GearLooksGiant.all(),
		GearLooksBone.all(),
		GearLooksDark.all(),
		GearLooksSky.all(),
		GearLooksLoft.all(),
		GearLooksGyre.all(),
	]
	for entry: Array in catalogs.reduce(func(sum: Array, more: Array) -> Array: return sum + more):
		_catalog[entry[0]] = entry[1]
		_order.append(entry[0])


static func _all() -> Array[Array]:
	return [
		# Head
		[&"squire_helm", _squire_helm()],
		[&"woodland_hood", _woodland_hood()],
		[&"pointed_hat", _pointed_hat()],
		[&"shadow_hood", _shadow_hood()],
		[&"spirit_circlet", _spirit_circlet()],
		[&"antler_crown", _antler_crown()],
		# Shoulders
		[&"iron_pauldrons", _iron_pauldrons()],
		[&"moss_mantle", {"parts": [_mantle("gGh")]}],
		# Chest
		[&"squire_mail", _squire_mail()],
		[&"leather_jerkin", _leather_jerkin()],
		[&"apprentice_robe", _apprentice_robe()],
		[&"shadow_leathers", _shadow_leathers()],
		[&"spirit_robe", _spirit_robe()],
		[&"bark_robe", _bark_robe()],
		# Cloak
		[&"green_cloak", _cloak("gGh", "Rq")],
		[&"violet_scarf", _scarf()],
		# Legs
		[&"travel_trousers", {"parts": [], "legs": "nm"}],
		[&"dark_trousers", {"parts": [], "legs": "K12"}],
		[&"mail_chausses", {"parts": [], "legs": "234"}],
		# Feet
		[&"leather_boots", {"parts": [], "boots": "nml"}],
		[&"soft_shoes", {"parts": [], "boots": "12"}],
		[&"sandals", {"parts": [], "boots": "mlj"}],
		# Townsfolk outfits (no items)
		[&"merchant_cap", _merchant_cap()],
		[&"merchant_apron", _merchant_apron()],
		[&"smith_apron", _smith_apron()],
		[&"elder_shawl", {"parts": [_mantle("pPv")], "npc": true}],
		[&"elder_dress", _elder_dress()],
	]


# --- Head -------------------------------------------------------------------------------


static func _squire_helm() -> Dictionary:
	var p: Array[Dictionary] = []
	var gear: int = PuppetParts.L_HEAD_GEAR
	p.append(
		PuppetParts.ball(
			"head",
			gear,
			Vector2(16, 12.5),
			Vector2(11.2, 8.5),
			"12345",
			{"name": "helm", "gloss": true}
		)
	)
	p.append(PuppetParts.face_window(Vector2(18.5, 18.5), Vector2(7, 5.5), ["head", "helm"]))
	p.append(PuppetParts.decal("head", gear + 1, Rect2(6, 12, 20, 1.5), "yYz", ["helm"]))
	p.append(PuppetParts.ball("head", gear + 2, Vector2(14.5, 4.5), Vector2(3, 3.4), "rRq"))
	p.append(PuppetParts.ball("head", gear + 2, Vector2(11, 6), Vector2(2.6, 2.4), "rRq"))
	return {"parts": p, "hides_hair": true}


static func _hood(ramp: String) -> Array[Dictionary]:
	var gear: int = PuppetParts.L_HEAD_GEAR
	return [
		PuppetParts.ball(
			"head", gear, Vector2(16, 14), Vector2(11.5, 10.5), ramp, {"name": "hood"}
		),
		PuppetParts.face_window(Vector2(18.5, 17.8), Vector2(7.4, 6), ["hood"]),
	]


static func _woodland_hood() -> Dictionary:
	var p: Array[Dictionary] = []
	p.append(
		PuppetParts.limb(
			"head", PuppetParts.L_HAIR, [Vector2(9, 10), Vector2(4, 16)], Vector2(3.2, 1.2), "gGh"
		)
	)
	p.append_array(_hood("gGh"))
	p.append(
		PuppetParts.decal(
			"head", PuppetParts.L_FACE_WINDOW + 1, Rect2(12, 11.5, 13, 2.5), "nm", ["face"]
		)
	)
	return {"parts": p, "hides_hair": true}


static func _pointed_hat() -> Dictionary:
	var gear: int = PuppetParts.L_HEAD_GEAR
	var p: Array[Dictionary] = []
	p.append(
		PuppetParts.cone(
			"head",
			gear,
			[Vector2(6, 0.5), Vector2(16, 10)],
			Vector2(0, 7.5),
			"pPv",
			0.0,
			{"name": "hat"}
		)
	)
	p.append(
		PuppetParts.decal("head", gear + 1, Rect2(6, 7.5, 20, 2), "yYz", ["hat"], {"gloss": true})
	)
	p.append(PuppetParts.ball("head", gear + 2, Vector2(16, 10.5), Vector2(13.5, 2.4), "pPv"))
	return {"parts": p, "flat_hair": true}


static func _shadow_hood() -> Dictionary:
	var p: Array[Dictionary] = _hood("123")
	p.append(
		PuppetParts.cone(
			"head",
			PuppetParts.L_HEAD_GEAR + 1,
			[Vector2(11, 2.5), Vector2(13, 8)],
			Vector2(0, 5),
			"123"
		)
	)
	p.append(PuppetParts.decal("head", PuppetParts.L_MASK, Rect2(10, 19.6, 16, 6), "K12", ["face"]))
	return {"parts": p, "hides_hair": true}


static func _spirit_circlet() -> Dictionary:
	var p: Array[Dictionary] = []
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 5 * side, 9)
		p.append(
			PuppetParts.limb(
				"head",
				PuppetParts.L_BEHIND_HEAD,
				[base, base + Vector2(3 * side, -6.5)],
				Vector2(1.8, 0.8),
				"tTu",
				{"gloss": true}
			)
		)
	p.append(
		PuppetParts.decal(
			"head",
			PuppetParts.L_HEAD_GEAR,
			Rect2(5, 11, 22, 1.6),
			"yYz",
			["hair", "head"],
			{"gloss": true}
		)
	)
	return {"parts": p}


static func _antler_crown() -> Dictionary:
	var p: Array[Dictionary] = []
	for side: float in [-1.0, 1.0]:
		var base: Vector2 = Vector2(16 + 5.5 * side, 8)
		p.append(
			PuppetParts.limb(
				"head",
				PuppetParts.L_BEHIND_HEAD,
				[base, base + Vector2(3.5 * side, -5.5)],
				Vector2(1.6, 1.0),
				"mlj"
			)
		)
		var fork: Vector2 = base + Vector2(1.8 * side, -2.8)
		p.append(
			PuppetParts.limb(
				"head",
				PuppetParts.L_BEHIND_HEAD,
				[fork, fork + Vector2(3.5 * side, 0.5)],
				Vector2(1.2, 0.8),
				"mlj"
			)
		)
	for leaf: Vector2 in [Vector2(10.5, 7.5), Vector2(16, 5.5), Vector2(21.5, 7.5)]:
		p.append(PuppetParts.ball("head", PuppetParts.L_HEAD_GEAR, leaf, Vector2(2.8, 2.2), "gGh"))
	return {"parts": p}


static func _merchant_cap() -> Dictionary:
	var gear: int = PuppetParts.L_HEAD_GEAR
	return {
		"npc": true,
		"parts":
		[
			PuppetParts.ball(
				"head", gear, Vector2(16, 10), Vector2(10, 5.5), "rRq", {"name": "cap"}
			),
			PuppetParts.decal("head", gear + 1, Rect2(5, 12.5, 22, 1.8), "rR", ["cap"]),
		],
	}


# --- Shoulders, cloaks ---------------------------------------------------------------------


static func _iron_pauldrons() -> Dictionary:
	return {
		"parts":
		[
			PuppetParts.ball(
				"arm_b",
				PuppetParts.L_ARM_B_GEAR,
				Vector2(10.5, 26),
				Vector2(3.6, 3.2),
				"2345",
				{"gloss": true}
			),
			PuppetParts.ball(
				"arm_f",
				PuppetParts.L_ARM_F_GEAR,
				Vector2(21.5, 26),
				Vector2(3.8, 3.4),
				"2345",
				{"gloss": true}
			),
		]
	}


static func _mantle(ramp: String) -> Dictionary:
	return PuppetParts.ball("body", PuppetParts.L_MANTLE, Vector2(16, 25.8), Vector2(9.5, 4), ramp)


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
				1.5
			),
			PuppetParts.ball(
				"body", PuppetParts.L_MANTLE, Vector2(19, 24.5), Vector2(1.7, 1.7), clasp
			),
		]
	}


static func _scarf() -> Dictionary:
	return {
		"icon_alone": true,
		"parts":
		[
			PuppetParts.limb(
				"head",
				PuppetParts.L_CLOAK,
				[Vector2(12, 23), Vector2(5, 28)],
				Vector2(2.2, 1.6),
				"pPv"
			),
			PuppetParts.ball(
				"body", PuppetParts.L_MANTLE, Vector2(16, 24.3), Vector2(6.5, 2), "pPv"
			),
		]
	}


# --- Chest ----------------------------------------------------------------------------------


static func _band(rect: Rect2, ramp: String, extra: Dictionary = {}) -> Dictionary:
	return PuppetParts.decal("body", PuppetParts.L_BODY_GEAR, rect, ramp, ["body"], extra)


static func _squire_mail() -> Dictionary:
	return {
		"sleeve": "234",
		"parts":
		[
			PuppetParts.tunic("234"),
			_band(Rect2(13, 24, 6.5, 16), "rRq"),
			_band(Rect2(9, 33, 14, 1.6), "yYz", {"gloss": true}),
		],
	}


static func _leather_jerkin() -> Dictionary:
	return {
		"sleeve": "mlj",
		"parts":
		[
			PuppetParts.tunic("mlj"),
			_band(Rect2(9, 32.5, 14, 1.6), "nm"),
			_band(Rect2(16, 24, 1.2, 9), "nm"),
		],
	}


static func _apprentice_robe() -> Dictionary:
	return {
		"sleeve": "bBc",
		"sleeve_width": 2.6,
		"parts":
		[
			PuppetParts.robe("bBc"),
			_band(Rect2(16, 24, 2.2, 19), "5w"),
			_band(Rect2(6, 39, 20, 2.5), "yYz"),
		],
	}


static func _shadow_leathers() -> Dictionary:
	return {
		"sleeve": "123",
		"parts":
		[
			PuppetParts.tunic("123"),
			_band(Rect2(9, 30, 14, 2.4), "pPv"),
			_band(Rect2(15, 24, 2, 7), "K1"),
		],
	}


static func _spirit_robe() -> Dictionary:
	return {
		"sleeve": "45w",
		"sleeve_width": 2.6,
		"parts":
		[
			PuppetParts.robe("345w"),
			_band(Rect2(6, 38, 20, 3.5), "tTu"),
			_band(Rect2(15, 24, 2.2, 15), "tTu"),
		],
	}


static func _bark_robe() -> Dictionary:
	return {
		"sleeve": "nml",
		"sleeve_width": 2.6,
		"parts":
		[PuppetParts.robe("nml", 9.0), _band(Rect2(15.5, 28, 1.2, 13), "G", {"flat": true})],
	}


static func _merchant_apron() -> Dictionary:
	return {
		"npc": true,
		"sleeve": "mlj",
		"sleeve_width": 2.6,
		"parts":
		[
			PuppetParts.tunic("mlj", 38.5, 8.5),
			_band(Rect2(12, 26, 9, 14), "45w"),
			PuppetParts.ball(
				"body",
				PuppetParts.L_BODY_GEAR + 1,
				Vector2(22.5, 35),
				Vector2(2.4, 2.4),
				"yYz",
				{"gloss": true}
			),
		],
	}


static func _smith_apron() -> Dictionary:
	return {
		"npc": true,
		"sleeve": PuppetParts.SKIN,
		"sleeve_width": 3.0,
		"parts": [PuppetParts.tunic("234", 38.5, 8.5), _band(Rect2(11, 27, 10, 13), "nml")],
	}


static func _elder_dress() -> Dictionary:
	return {
		"npc": true,
		"sleeve": "pPv",
		"parts":
		[
			PuppetParts.robe("789", 9.0),
			PuppetParts.limb(
				"",
				PuppetParts.L_ARM_F - 1,
				[Vector2(25, 31), Vector2(25.5, 45)],
				Vector2(1.1, 1.1),
				"mlj"
			),
		],
	}
