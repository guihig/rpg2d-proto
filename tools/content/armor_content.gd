extends RefCounted
## Armor items for tools/build_content.gd: one item per item look in GearLooks
## (same id), the class starter outfits (looks from tools/content/art_puppets.gd
## BAKED), shop stock and forge recipes. Calls back into the builder for
## _item/_save/_icon.
##
## Balance: the common armor here is about looks. Only chest pieces give a stat
## (+1 defense, robes +1 magic), so starter outfits barely move combat balance.
## Stronger armor (uncommon to legendary) is in armor_loot.gd. Any class can
## wear any armor.

const ArmorLoot = preload("res://tools/content/armor_loot.gd")
const AmberItems = preload("res://tools/content/amber_items.gd")
const ArmorHide = preload("res://tools/content/armor_hide.gd")
const SkerryItems = preload("res://tools/content/skerry_items.gd")
const MawItems = preload("res://tools/content/maw_items.gd")
const MarchesItems = preload("res://tools/content/marches_items.gd")
const RimeItems = preload("res://tools/content/rime_items.gd")
const TideItems = preload("res://tools/content/tide_items.gd")
const BrassItems = preload("res://tools/content/brass_items.gd")
const GiantItems = preload("res://tools/content/giant_items.gd")
const SkyItems = preload("res://tools/content/sky_items.gd")
const DungeonGear = preload("res://tools/content/dungeon_gear.gd")
const ArtPuppets = preload("res://tools/content/art_puppets.gd")

## id -> [name, slot, [[stat, flat, percent?], ...], description]
const DEFS: Dictionary[StringName, Array] = {
	&"squire_helm": ["Squire's Helm", "HEAD", [], "Dented, plumed, honest."],
	&"woodland_hood": ["Woodland Hood", "HEAD", [], "Smells of pine and rain."],
	&"pointed_hat": ["Pointed Hat", "HEAD", [], "Taller than it needs to be."],
	&"shadow_hood": ["Shadow Hood", "HEAD", [], "Hides a face and a smile."],
	&"spirit_circlet": ["Spirit Circlet", "HEAD", [], "Two little horns of light."],
	&"antler_crown": ["Antler Crown", "HEAD", [], "Shed by a forest elder, freely."],
	&"iron_pauldrons": ["Iron Pauldrons", "SHOULDERS", [], "Round and loud."],
	&"moss_mantle": ["Moss Mantle", "SHOULDERS", [], "Still growing."],
	&"squire_mail": ["Squire's Mail", "CHEST", [[&"defense", 1]], "Mail under a red tabard."],
	&"leather_jerkin": ["Leather Jerkin", "CHEST", [[&"defense", 1]], "Stitched for long walks."],
	&"apprentice_robe": ["Apprentice Robe", "CHEST", [[&"magic", 1]], "Ink stains included."],
	&"shadow_leathers": ["Shadow Leathers", "CHEST", [[&"defense", 1]], "Soft-soled, dark-dyed."],
	&"spirit_robe": ["Spirit Robe", "CHEST", [[&"magic", 1]], "Cool to the touch."],
	&"bark_robe": ["Bark Robe", "CHEST", [[&"defense", 1]], "Woven from fallen bark."],
	&"green_cloak": ["Green Cloak", "CLOAK", [], "Blends with the brush."],
	&"violet_scarf": ["Violet Scarf", "CLOAK", [], "Long enough to trail."],
	&"travel_trousers": ["Travel Trousers", "LEGS", [], "Patched at both knees."],
	&"dark_trousers": ["Dark Trousers", "LEGS", [], "Quiet cloth."],
	&"mail_chausses": ["Mail Chausses", "LEGS", [], "Clink, clink."],
	&"leather_boots": ["Leather Boots", "FEET", [], "Broken in."],
	&"soft_shoes": ["Soft Shoes", "FEET", [], "Made for tiptoeing."],
	&"sandals": ["Sandals", "FEET", [], "Breezy."],
}
## Sold by Brannoc, so looks can be mixed early.
const SHOP: Array[StringName] = [
	&"leather_boots",
	&"travel_trousers",
	&"leather_jerkin",
	&"woodland_hood",
	&"green_cloak",
	&"pointed_hat"
]
## [output, smithing level, gold, xp, {material: count}] for Tovin's forge.
const RECIPES: Array[Array] = [
	[&"squire_helm", 1, 8, 30, {&"iron_bar": 2}],
	[&"iron_pauldrons", 1, 8, 30, {&"iron_bar": 2}],
	[&"squire_mail", 2, 15, 50, {&"iron_bar": 3, &"spider_silk": 2}],
]

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Saves every armor item into `items` (data/items/<id>.tres).
func build_items(affixes: AffixPool, items: Dictionary[StringName, ItemData]) -> void:
	for id: StringName in GearLooks.item_looks():
		var def: Array = _def(id)
		if def.is_empty():
			push_error("Armor: look %s has no item definition" % id)
			continue
		var values: Dictionary = {
			"id": id,
			"name": def[0],
			"icon": GearLooks.icon_slot(id),
			"rarity": ItemData.Rarity[def[2]],
			"slot": EquipmentData.Slot[def[1]],
			"type": &"",
			"affixes": affixes if def[2] != "COMMON" else null,
			"mods": def[3],
			"text": def[4],
		}
		if not DungeonGear.armor(id).is_empty():
			values["dropped_by"] = DungeonGear.boss_name(def[5])
			values["tier"] = DungeonGear.armor_tier(id)
			if def.size() > 6:
				values["power"] = def.slice(6)
		elif def.size() > 5:
			values["power"] = def.slice(5)
		if AmberItems.ARMOR.has(id):
			values["tier"] = AmberItems.TIER
		if MawItems.ARMOR.has(id):
			values["tier"] = MawItems.armor_tier(id)
		if MarchesItems.ARMOR.has(id) or RimeItems.ARMOR.has(id):
			values["tier"] = MarchesItems.TIER
		if TideItems.COAST_ARMOR.has(id):
			values["tier"] = TideItems.COAST_TIER
		if TideItems.ARMOR.has(id):
			values["tier"] = TideItems.TIER
		if BrassItems.ARMOR.has(id) or GiantItems.ARMOR.has(id):
			values["tier"] = BrassItems.TIER
		if SkyItems.ARMOR.has(id):
			values["tier"] = SkyItems.TIER
		if ArmorHide.tier(id) > 0:
			values["tier"] = ArmorHide.tier(id)
		var item: EquipmentData = _builder.call(&"_item", values)
		item.look = id
		items[id] = _builder.call(&"_save", item, "res://data/items/%s.tres" % id)


## [name, slot, rarity, modifiers, description, ...] of armor `id` ([] if none).
func _def(id: StringName) -> Array:
	if DEFS.has(id):
		var def: Array = DEFS[id]
		return [def[0], def[1], "COMMON", def[2], def[3]]
	var dungeon_def: Array = DungeonGear.armor(id)
	if not dungeon_def.is_empty():
		return dungeon_def
	if AmberItems.ARMOR.has(id):
		return AmberItems.ARMOR[id]
	if ArmorHide.DEFS.has(id):
		return ArmorHide.DEFS[id]
	for more: Dictionary in [
		SkerryItems.ARMOR,
		MawItems.ARMOR,
		MarchesItems.ARMOR,
		RimeItems.ARMOR,
		TideItems.COAST_ARMOR,
		TideItems.ARMOR,
		BrassItems.ARMOR,
		GiantItems.ARMOR,
		SkyItems.ARMOR,
		ArmorLoot.DEFS
	]:
		if more.has(id):
			return more[id]
	return ArmorLoot.LEGENDARIES.get(id, [])


## The starter outfit of prebaked row `row_name` (see ArtPuppets.BAKED).
func outfit(row_name: String, items: Dictionary[StringName, ItemData]) -> Array[ItemData]:
	var out: Array[ItemData] = []
	var row: int = ArtPuppets.row_of(row_name)
	for look: StringName in ArtPuppets.looks_of(ArtPuppets.BAKED[row]):
		if items.has(look):
			out.append(items[look])
	return out


## The class's starting body (ClassData.default_appearance).
func default_appearance(row_name: String) -> Dictionary:
	return ArtPuppets.appearance_of(ArtPuppets.BAKED[ArtPuppets.row_of(row_name)]).to_dict()
