extends RefCounted
## Armor items for tools/build_content.gd: one item per item look in GearLooks
## (same id), the class starter outfits (looks from tools/content/art_puppets.gd
## BAKED), shop stock and forge recipes. Calls back into the builder for
## _item/_save/_icon.
##
## Balance: armor is about looks for now. Only chest pieces give a stat (+1
## defense, robes +1 magic), so starter outfits barely move combat balance.
## Stronger armor (rarer, with affixes) can come with drops later. Any class
## can wear any armor.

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
	[&"squire_helm", 1, 8, 30, {&"iron_ore": 3}],
	[&"iron_pauldrons", 1, 8, 30, {&"iron_ore": 3}],
	[&"squire_mail", 2, 15, 50, {&"iron_ore": 5, &"spider_silk": 2}],
]

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Saves every armor item into `items` (data/items/<id>.tres).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	for id: StringName in GearLooks.item_looks():
		if not DEFS.has(id):
			push_error("Armor: look %s has no item definition" % id)
			continue
		var def: Array = DEFS[id]
		var cell: Vector2i = GearLooks.icon_slot(id)
		var item: EquipmentData = (
			_builder
			. call(
				&"_item",
				{
					"id": id,
					"name": def[0],
					"icon": cell,
					"rarity": ItemData.Rarity.COMMON,
					"slot": EquipmentData.Slot[def[1]],
					"type": &"",
					"affixes": null,
					"mods": def[2],
					"text": def[3],
				}
			)
		)
		item.look = id
		items[id] = _builder.call(&"_save", item, "res://data/items/%s.tres" % id)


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
