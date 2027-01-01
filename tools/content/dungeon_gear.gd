extends RefCounted
## The gear of every open dungeon for the content builders, one <id>_items.gd each,
## in one place. Each of their bosses drops exactly one thing of its list per run
## (LootTable.personal), and nothing else in the game gives an item listed
## in ARMOR, WEAPONS or RANGED (EquipmentData.dropped_by).

const HollowItems = preload("res://tools/content/hollow_items.gd")
const BurrowsItems = preload("res://tools/content/burrows_items.gd")
const HeartItems = preload("res://tools/content/heart_items.gd")
const CisternItems = preload("res://tools/content/cistern_items.gd")
const TombsItems = preload("res://tools/content/tombs_items.gd")
const BelfryItems = preload("res://tools/content/belfry_items.gd")
const GulletItems = preload("res://tools/content/gullet_items.gd")
const HiveItems = preload("res://tools/content/hive_items.gd")
const VaultItems = preload("res://tools/content/vault_items.gd")
const KilnItems = preload("res://tools/content/kiln_items.gd")
const BarrowItems = preload("res://tools/content/barrow_items.gd")
const HallItems = preload("res://tools/content/hall_items.gd")
const BreathItems = preload("res://tools/content/breath_items.gd")
const WinterItems = preload("res://tools/content/winter_items.gd")
const LinerItems = preload("res://tools/content/liner_items.gd")
const DrainItems = preload("res://tools/content/drain_items.gd")
const ChrysalisItems = preload("res://tools/content/chrysalis_items.gd")
const NoonfallItems = preload("res://tools/content/noonfall_items.gd")
const LanternItems = preload("res://tools/content/lantern_items.gd")
const AssemblyItems = preload("res://tools/content/assembly_items.gd")
const FireboxItems = preload("res://tools/content/firebox_items.gd")
const WellItems = preload("res://tools/content/well_items.gd")
const LoftItems = preload("res://tools/content/loft_items.gd")
const NightsItems = preload("res://tools/content/nights_items.gd")
const GyreItems = preload("res://tools/content/gyre_items.gd")
const EyeItems = preload("res://tools/content/eye_items.gd")
const DarkItems = preload("res://tools/content/dark_items.gd")


static func sources() -> Array[GDScript]:
	return [
		BurrowsItems,
		HollowItems,
		HeartItems,
		CisternItems,
		TombsItems,
		BelfryItems,
		GulletItems,
		HiveItems,
		VaultItems,
		KilnItems,
		BarrowItems,
		HallItems,
		BreathItems,
		WinterItems,
		LinerItems,
		DrainItems,
		ChrysalisItems,
		NoonfallItems,
		LanternItems,
		AssemblyItems,
		FireboxItems,
		WellItems,
		LoftItems,
		NightsItems,
		GyreItems,
		EyeItems,
		DarkItems
	]


## The definition of armor `id`, in ArmorLoot.DEFS format plus its boss ([] if none).
static func armor(id: StringName) -> Array:
	for source: GDScript in sources():
		if (source.ARMOR as Dictionary).has(id):
			return source.ARMOR[id]
	return []


## The gear tier (EquipmentData.tier) of armor `id`.
static func armor_tier(id: StringName) -> int:
	for source: GDScript in sources():
		if (source.ARMOR as Dictionary).has(id):
			return tier_of(source)
	return 1


static func tier_of(source: GDScript) -> int:
	return source.get_script_constant_map().get("TIER", 1)


## The legendaries a dungeon's bosses have for themselves ({} if none).
static func _legends(source: GDScript) -> Dictionary:
	return source.get_script_constant_map().get("LEGENDS", {})


static func boss_name(boss: StringName) -> String:
	for source: GDScript in sources():
		if (source.BOSSES as Dictionary).has(boss):
			return source.BOSSES[boss]
	return ""


static func sets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for source: GDScript in sources():
		out.append(source.SETS)
	return out


## A boss's list as [item id, weight], armor first and what is rare last: legendaries
## (LEGENDS, and those in ARMOR) and the Warden's extras.
static func drops_of(boss: StringName) -> Array[Array]:
	var out: Array[Array] = []
	var extras: Array = HeartItems.EXTRAS.get(boss, [])
	for source: GDScript in sources():
		var legends: Dictionary = _legends(source)
		for id: StringName in legends:
			if legends[id][5] == boss:
				extras = extras + [[id, 1]]
		for id: StringName in source.ARMOR:
			if source.ARMOR[id][5] == boss and source.ARMOR[id][2] == "LEGENDARY":
				extras = extras + [[id, 1]]
	for source: GDScript in sources():
		for defs: Dictionary in [source.ARMOR, source.WEAPONS, source.RANGED]:
			for id: StringName in defs:
				if defs[id][5] == boss and defs[id][2] != "LEGENDARY":
					out.append([id, 1 if extras.is_empty() else HeartItems.OWN_WEIGHT])
	out.append_array(extras)
	return out


## Saves the weapons (the armor comes with every other look: armor_content.gd).
static func build_weapons(
	builder: Object, affixes: AffixPool, items: Dictionary[StringName, ItemData]
) -> void:
	for source: GDScript in sources():
		var tier: int = tier_of(source)
		_build_list(builder, affixes, items, source.WEAPONS, source.WEAPON_ICONS, tier)
		_build_list(builder, affixes, items, source.RANGED, source.RANGED_ICONS, tier)
		var legends: Dictionary = _legends(source)
		if not legends.is_empty():
			_build_list(builder, affixes, items, legends, source.LEGEND_ICONS, tier)


static func _build_list(
	builder: Object,
	affixes: AffixPool,
	items: Dictionary[StringName, ItemData],
	defs: Dictionary,
	first_icon: Vector2i,
	tier: int
) -> void:
	var icon: Vector2i = first_icon
	for id: StringName in defs:
		var def: Array = defs[id]
		var values: Dictionary = {
			"id": id,
			"name": def[0],
			"icon": icon,
			"rarity": ItemData.Rarity[def[2]],
			"slot": EquipmentData.Slot.WEAPON,
			"type": def[1],
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
			"dropped_by": boss_name(def[5]),
			"tier": tier,
		}
		if def.size() > 6:
			values["power"] = def.slice(6)
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		icon.x += 1
