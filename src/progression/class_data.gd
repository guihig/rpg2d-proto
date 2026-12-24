class_name ClassData
extends Resource
## A playable class: stats and growth, attack style, allowed weapons, look.
## Instances live in data/classes/*.tres.

enum AttackStyle { MELEE, RANGED }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
## Portrait: the first frame of the character (title screen, menus).
@export var sprite: Texture2D
## Row in the prebaked hero sheet (assets/sprites/characters.png): the class
## portrait with its default look and starter outfit.
@export var sheet_row: int = -1
## A new character's starting body (Appearance.to_dict()); the creator starts
## from it. The look itself comes from the armor worn.
@export var default_appearance: Dictionary = {}
@export var base_stats: StatBlock
## Added once per level above 1.
@export var growth: StatBlock
@export var attack_style: AttackStyle = AttackStyle.MELEE
## Stat that scales this class's attacks (&"attack" or &"magic").
@export var attack_stat: StringName = &"attack"
## Skill that levels from this class's attacks (&"melee", &"ranged", &"magic").
@export var main_skill: StringName = &"melee"
## The class's own shot, before its bow or wand adds to it (Shots), and the
## seconds it takes. RANGED classes tap for it, the others press C.
@export var basic_pattern: BulletPattern
@export var shot_time: float = 0.2
## RANGED only: the charged attack, and the arrows it takes with a bow.
@export var charged_pattern: BulletPattern
@export var charged_arrows: int = 1
@export var allowed_weapon_types: Array[StringName] = []
@export_group("Charged attack")
## &"" = default (melee spin / ranged charged_pattern), &"shadowstep" (dash
## strike), &"summon" (bind a spirit minion), &"bloom" (heal + charged_pattern).
@export var charged_action: StringName = &""
## Mana the charged attack costs; without enough it becomes a basic attack.
@export var charged_mana_cost: int = 0
## Melee swing speed multiplier (1 = Warrior).
@export var attack_speed: float = 1.0
## Summon: the minion's look, shot, cap and lifetime.
@export var minion_texture: Texture2D
@export var minion_pattern: BulletPattern
@export var max_minions: int = 0
@export var minion_lifetime: float = 15.0
## Bloom: heals this much plus the attack stat.
@export var bloom_heal: int = 0
@export_group("")
## Active skills on keys 1–3, in key order (SkillData.unlock_level gates them).
@export var skills: Array[SkillData] = []
## Breaks an enemy's cast (F); every class has it from level 1.
@export var interrupt: SkillData
## Equipped (if possible) or added to the inventory on character creation.
@export var starting_items: Array[ItemData] = []


func stats_at_level(level: int) -> StatBlock:
	return base_stats.plus(growth, maxi(0, level - 1))


## Echoes suit every class; other gear must match an allowed weapon type.
func can_use(item: ItemData) -> bool:
	if item is EchoData:
		return true
	var equipment: EquipmentData = item as EquipmentData
	if equipment != null and equipment.is_armor():
		return true  # any class wears any armor; it changes the look
	return equipment != null and equipment.weapon_type in allowed_weapon_types
