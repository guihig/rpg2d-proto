class_name ItemData
extends Resource
## Static definition of an item. Instances live in data/items/*.tres.

enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

const RARITY_COLORS: Dictionary[Rarity, Color] = {
	Rarity.COMMON: Color("d9d9d9"),
	Rarity.UNCOMMON: Color("5fd35f"),
	Rarity.RARE: Color("4fa4ff"),
	Rarity.EPIC: Color("c15fff"),
	Rarity.LEGENDARY: Color("ffb43a"),
}

@export var id: StringName
@export var display_name: String
@export var icon: Texture2D
@export var rarity: Rarity = Rarity.COMMON
@export_range(1, 999) var stack_size: int = 1
## Sell value in gold.
@export var value: int = 1
@export_multiline var description: String


func get_rarity_color() -> Color:
	return RARITY_COLORS[rarity]
