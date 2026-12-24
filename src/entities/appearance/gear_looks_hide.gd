class_name GearLooksHide
extends RefCounted
## Armor looks for GearLooks (same format) that the leatherworker makes: five sets of
## six, each cut from one beast. On the body: assets/_source/heroes/gear_hide.txt;
## items: tools/content/armor_hide.gd. Icons fill the rows from ICON_ROW on: append
## new looks at the end.

const ICON_ROW: int = 125
const EAR: int = GearLooksLoot.GEAR + 3


static func all() -> Array[Array]:
	return (
		_outfit(
			&"duskfang",
			_horned("123", "pP", Vector2(1.5, -7), "23"),
			{"parts": [GearLooksLoot.mantle("3PP", 5.0)]},
			GearLooksLoot.tunic(
				"123", [[GearLooksLoot.belt(), "pP"], [GearLooksLoot.middle(), "34"]]
			),
			GearLooksLoot.cloak("123", "Yz"),
			["122", "K12"]
		)
		+ _outfit(
			&"lurkerskin",
			_horned("tgG", "gG", Vector2(-2, -4), "Hz"),
			{"parts": [GearLooksLoot.mantle("tgG", 5.0)]},
			GearLooksLoot.tunic(
				"tgG", [[GearLooksLoot.belt(), "tTu"], [GearLooksLoot.middle(), "Gh"]]
			),
			GearLooksLoot.cloak("tgG", "Tu"),
			["tgG", "ttg"]
		)
		+ _outfit(
			&"ashscale",
			_horned("134", "rR", Vector2(2.5, -6), "RqY"),
			{"parts": GearLooksLoot.pauldrons("13q")},
			GearLooksLoot.tunic(
				"234", [[GearLooksLoot.belt(), "rR"], [GearLooksLoot.middle(), "Rq"]]
			),
			GearLooksLoot.cloak("R23", "qY"),
			["123", "1Rq"]
		)
		+ _outfit(
			&"palmcat",
			_horned("mlj", "nm", Vector2(0.5, -4), "lj"),
			{"parts": [GearLooksLoot.mantle("lj0", 5.0)]},
			GearLooksLoot.tunic(
				"lj0", [[GearLooksLoot.belt(), "rR"], [GearLooksLoot.middle(), "0A"]]
			),
			GearLooksLoot.cloak("mlj", "zw"),
			["mlj", "nml"]
		)
		+ _outfit(
			&"skittershell",
			_claws("yYz"),
			{"parts": GearLooksLoot.pauldrons("yYz")},
			GearLooksLoot.tunic(
				"yYz", [[GearLooksLoot.belt(), "nm"], [GearLooksLoot.middle(), "mY"]]
			),
			GearLooksLoot.cloak("nmY", "zw"),
			["nyY", "yYz"]
		)
	)


## Six looks; `low` is the ramp of the leggings and of the boots.
static func _outfit(
	from: StringName,
	head: Dictionary,
	shoulders: Dictionary,
	chest: Dictionary,
	back: Dictionary,
	low: Array[String]
) -> Array[Array]:
	return [
		[_id(from, "helm" if from == &"skittershell" else "hood"), head],
		[_id(from, "pauldrons" if from == &"skittershell" else "mantle"), shoulders],
		[_id(from, "cuirass" if from == &"skittershell" else "jerkin"), chest],
		[_id(from, "cloak"), back],
		[_id(from, "leggings"), {"parts": [], "legs": low[0]}],
		[_id(from, "boots"), {"parts": [], "boots": low[1]}],
	]


static func _id(from: StringName, piece: String) -> StringName:
	return StringName("%s_%s" % [from, piece])


## A hood with what the beast had on its head: ears, eyes or a crest, `tip` away
## from their roots.
static func _horned(ramp: String, hem: String, tip: Vector2, ears: String) -> Dictionary:
	var look: Dictionary = GearLooksLoot.hood(ramp, hem)
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(16 + 7 * side, 7)
		(look.parts as Array).append(
			PuppetParts.limb(
				GearLooksLoot.HEAD,
				EAR,
				[root, root + Vector2(tip.x * side, tip.y)],
				Vector2(2.8, 1.1 if tip.y < -5.0 else 2.2),
				ears
			)
		)
	return look


static func _claws(ramp: String) -> Dictionary:
	var parts: Array[Dictionary] = [
		PuppetParts.ball(
			GearLooksLoot.HEAD,
			GearLooksLoot.GEAR,
			Vector2(16, 10),
			Vector2(10.5, 7.5),
			ramp,
			{"gloss": true}
		),
		PuppetParts.ball(
			GearLooksLoot.HEAD, GearLooksLoot.GEAR + 1, Vector2(16, 13.5), Vector2(13, 2.4), "nyY"
		),
	]
	for side: float in [-1.0, 1.0]:
		var root: Vector2 = Vector2(16 + 9 * side, 8)
		parts.append(
			PuppetParts.limb(
				GearLooksLoot.HEAD,
				EAR,
				[root, root + Vector2(3.5 * side, -4), root + Vector2(0.5 * side, -7)],
				Vector2(2.2, 1.0),
				ramp
			)
		)
	return {"parts": parts, "flat_hair": true}
