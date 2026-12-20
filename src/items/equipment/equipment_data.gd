class_name EquipmentData
extends ItemData
## Wearable item: goes in one slot, gives fixed modifiers plus random affixes
## (rolled per drop; the number of affixes depends on rarity).

enum Slot { WEAPON, OFFHAND, ECHO }

const SLOT_NAMES: Dictionary[Slot, String] = {
	Slot.WEAPON: "Weapon", Slot.OFFHAND: "Off-hand", Slot.ECHO: "Echo"
}
## Affixes rolled per rarity (index = Rarity).
const AFFIXES_PER_RARITY: Array[int] = [0, 1, 2, 3, 3]

@export var slot: Slot = Slot.WEAPON
## &"sword", &"axe", &"hammer", &"dagger", &"spear", &"wand", &"staff", &"shield"…
## ClassData.allowed_weapon_types decides who can equip it.
@export var weapon_type: StringName
@export var modifiers: Array[StatModifier] = []
@export var affix_pool: AffixPool


func get_type_label() -> String:
	return "%s · %s" % [SLOT_NAMES[slot], String(weapon_type).capitalize()]


func affix_count() -> int:
	return AFFIXES_PER_RARITY[rarity]
