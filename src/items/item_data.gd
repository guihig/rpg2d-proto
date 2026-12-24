class_name ItemData
extends Resource
## Static definition of an item. Instances live in data/items/*.tres.
## Equipment uses the EquipmentData subclass.

enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

const RARITY_COLORS: Dictionary[Rarity, Color] = {
	Rarity.COMMON: Color("d9d9d9"),
	Rarity.UNCOMMON: Color("5fd35f"),
	Rarity.RARE: Color("4fa4ff"),
	Rarity.EPIC: Color("c15fff"),
	Rarity.LEGENDARY: Color("ffb43a"),
}
const RARITY_NAMES: Dictionary[Rarity, String] = {
	Rarity.COMMON: "Common",
	Rarity.UNCOMMON: "Uncommon",
	Rarity.RARE: "Rare",
	Rarity.EPIC: "Epic",
	Rarity.LEGENDARY: "Legendary",
}

@export var id: StringName
@export var display_name: String
@export var icon: Texture2D
@export var rarity: Rarity = Rarity.COMMON
@export_range(1, 999) var stack_size: int = 1
## Sell value in gold, for a whole `bundle`.
@export var value: int = 1
## Shops trade this many at a time (arrows come by the sheaf).
@export_range(1, 999) var bundle: int = 1
@export_multiline var description: String
## Consumables: HP restored when used (0 = not usable).
@export var heal_amount: int = 0


func get_rarity_color() -> Color:
	return RARITY_COLORS[rarity]


func get_rarity_name() -> String:
	return RARITY_NAMES[rarity]


func is_usable() -> bool:
	return heal_amount > 0


## Ore, herbs, silk…: things only recipes and quests want. The hero keeps them
## in the pouch (Inventory.pouch), not in the bag. Subclasses that are something
## else say so.
func is_material() -> bool:
	return not is_usable()


## Short type line for tooltips ("Consumable", "Sword", …).
func get_type_label() -> String:
	return "Consumable" if is_usable() else "Material"
