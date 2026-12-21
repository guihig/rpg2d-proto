class_name EquipmentData
extends ItemData
## Wearable item: goes in one slot, gives fixed modifiers plus random affixes
## (rolled per drop; the number of affixes depends on rarity). Armor (head,
## shoulders, chest, cloak, legs, feet) also changes how the character looks:
## `look` names its parts in GearLooks. Any class can wear any armor.

## New slots go at the end: .tres files store the number.
enum Slot { WEAPON, OFFHAND, ECHO, HEAD, SHOULDERS, CHEST, CLOAK, LEGS, FEET }

const SLOT_NAMES: Dictionary[Slot, String] = {
	Slot.WEAPON: "Weapon",
	Slot.OFFHAND: "Off-hand",
	Slot.ECHO: "Echo",
	Slot.HEAD: "Head",
	Slot.SHOULDERS: "Shoulders",
	Slot.CHEST: "Chest",
	Slot.CLOAK: "Cloak",
	Slot.LEGS: "Legs",
	Slot.FEET: "Feet",
}
const ARMOR_SLOTS: Array[Slot] = [
	Slot.HEAD, Slot.SHOULDERS, Slot.CHEST, Slot.CLOAK, Slot.LEGS, Slot.FEET
]
## Affixes rolled per rarity (index = Rarity).
const AFFIXES_PER_RARITY: Array[int] = [0, 1, 2, 3, 3]

@export var slot: Slot = Slot.WEAPON
## &"sword", &"axe", &"hammer", &"dagger", &"spear", &"wand", &"staff", &"shield"…
## ClassData.allowed_weapon_types decides who can equip it.
@export var weapon_type: StringName
@export var modifiers: Array[StatModifier] = []
@export var affix_pool: AffixPool
## Armor only: the GearLooks id drawn on the character when worn.
@export var look: StringName = &""


func is_armor() -> bool:
	return slot in ARMOR_SLOTS


func get_type_label() -> String:
	if weapon_type == &"":
		return SLOT_NAMES[slot]
	return "%s · %s" % [SLOT_NAMES[slot], String(weapon_type).capitalize()]


func affix_count() -> int:
	return AFFIXES_PER_RARITY[rarity]
