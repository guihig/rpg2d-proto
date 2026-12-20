class_name ClassData
extends Resource
## A playable class: stats and growth, attack style, allowed weapons, look.
## Instances live in data/classes/*.tres.

enum AttackStyle { MELEE, RANGED }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
## Character sprite (16×16 region of the tileset).
@export var sprite: Texture2D
@export var base_stats: StatBlock
## Added once per level above 1.
@export var growth: StatBlock
@export var attack_style: AttackStyle = AttackStyle.MELEE
## Stat that scales this class's attacks (&"attack" or &"magic").
@export var attack_stat: StringName = &"attack"
## Skill that levels from this class's attacks (&"melee", &"ranged", &"magic").
@export var main_skill: StringName = &"melee"
## RANGED only: patterns for tap and charged attacks.
@export var basic_pattern: BulletPattern
@export var charged_pattern: BulletPattern
@export var allowed_weapon_types: Array[StringName] = []
## Equipped (if possible) or added to the inventory on character creation.
@export var starting_items: Array[ItemData] = []
## Talent branch, in unlock order (each node needs the previous one).
@export var talents: Array[TalentData] = []
@export var talent_branch_name: String = ""


func stats_at_level(level: int) -> StatBlock:
	return base_stats.plus(growth, maxi(0, level - 1))


## Echoes suit every class; other gear must match an allowed weapon type.
func can_use(item: ItemData) -> bool:
	if item is EchoData:
		return true
	var equipment: EquipmentData = item as EquipmentData
	return equipment != null and equipment.weapon_type in allowed_weapon_types


func find_talent(id: StringName) -> TalentData:
	for talent: TalentData in talents:
		if talent.id == id:
			return talent
	return null
