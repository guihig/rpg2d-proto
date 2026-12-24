class_name EquipmentData
extends ItemData
## Wearable item: goes in one slot, gives fixed modifiers plus random affixes
## (rolled per drop; the number of affixes depends on rarity). Armor (head,
## shoulders, chest, cloak, legs, feet) also changes how the character looks:
## `look` names its parts in GearLooks. Any class can wear any armor.

## New slots go at the end: .tres files store the number.
enum Slot { WEAPON, OFFHAND, ECHO, HEAD, SHOULDERS, CHEST, CLOAK, LEGS, FEET, RANGED }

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
	Slot.RANGED: "Ranged",
}
const ARMOR_SLOTS: Array[Slot] = [
	Slot.HEAD, Slot.SHOULDERS, Slot.CHEST, Slot.CLOAK, Slot.LEGS, Slot.FEET
]
## Weapon types that shoot arrows from the bag (wands need none).
const ARROW_TYPES: Array[StringName] = [&"bow", &"crossbow"]
## Affixes rolled per rarity (index = Rarity). Armor rolls fewer: there are six
## pieces of it. So do ranged weapons, which come on top of the main one.
const AFFIXES_PER_RARITY: Array[int] = [0, 1, 2, 3, 3]
const ARMOR_AFFIXES_PER_RARITY: Array[int] = [0, 1, 1, 2, 2]

@export var slot: Slot = Slot.WEAPON
## &"sword", &"axe", &"hammer", &"dagger", &"spear", &"wand", &"staff", &"shield"…
## ClassData.allowed_weapon_types decides who can equip it.
@export var weapon_type: StringName
@export var modifiers: Array[StatModifier] = []
@export_group("Ranged slot")
## Bows, crossbows and wands: what the weapon does to the class's shot (Shots).
## `shot_damage` only counts for shots, so a bow never sharpens a sword.
@export var shot_damage: int = 0
@export var shot_power: float = 1.0
@export var shot_speed: float = 1.0
@export var shot_pierce: int = 0
## Time each shot takes, against the class's own pace.
@export var shot_time: float = 1.0
## Wands: how the bolt looks (ProjectileLooks; &"" = the class's own).
@export var shot_look: StringName = &""
@export_group("")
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

## How strong it is: 1 for levels 1–9 (Hearthlands), 2 for 10–15 (Amberlands), and so
## on (GearTiers). Swaps and quest rewards stay within one tier; drops follow the
## enemy's level.
@export var tier: int = 1
## The boss that drops it ("" = found anywhere). Boss gear never comes from
## random drops, swaps, quests or shops.
@export var dropped_by: String = ""


func is_boss_only() -> bool:
	return dropped_by != ""


func is_armor() -> bool:
	return slot in ARMOR_SLOTS


func uses_arrows() -> bool:
	return weapon_type in ARROW_TYPES


func is_material() -> bool:
	return false


func get_type_label() -> String:
	if weapon_type == &"":
		return SLOT_NAMES[slot]
	return "%s · %s" % [SLOT_NAMES[slot], String(weapon_type).capitalize()]


func affix_count() -> int:
	if is_armor() or slot == Slot.RANGED:
		return ARMOR_AFFIXES_PER_RARITY[rarity]
	return AFFIXES_PER_RARITY[rarity]
