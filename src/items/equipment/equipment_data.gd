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
## Affixes rolled per rarity (index = Rarity). Armor rolls fewer: there are six
## pieces of it.
const AFFIXES_PER_RARITY: Array[int] = [0, 1, 2, 3, 3]
const ARMOR_AFFIXES_PER_RARITY: Array[int] = [0, 1, 1, 2, 2]

@export var slot: Slot = Slot.WEAPON
## &"sword", &"axe", &"hammer", &"dagger", &"spear", &"wand", &"staff", &"shield"…
## ClassData.allowed_weapon_types decides who can equip it.
@export var weapon_type: StringName
@export var modifiers: Array[StatModifier] = []
@export var affix_pool: AffixPool
## Armor only: the GearLooks id drawn on the character when worn.
@export var look: StringName = &""
## Legendaries: the class it is themed for (drops lean toward that class; who can
## equip it doesn't change) and its power. `specials` are the named effects
## talents use too (see TalentData); `power_text` says what they do.
@export var made_for: StringName = &""
@export var specials: Dictionary[StringName, float] = {}
@export var power_text: String = ""
## The GearSetData this is a piece of (&"" = none).
@export var set_id: StringName = &""

## The boss that drops it ("" = found anywhere). Boss gear never comes from
## random drops, swaps, quests or shops.
@export var dropped_by: String = ""


func is_boss_only() -> bool:
	return dropped_by != ""


func is_armor() -> bool:
	return slot in ARMOR_SLOTS


func get_type_label() -> String:
	if weapon_type == &"":
		return SLOT_NAMES[slot]
	return "%s · %s" % [SLOT_NAMES[slot], String(weapon_type).capitalize()]


func affix_count() -> int:
	return ARMOR_AFFIXES_PER_RARITY[rarity] if is_armor() else AFFIXES_PER_RARITY[rarity]
