class_name DamageInfo
extends RefCounted
## One hit, travelling from a Hitbox to a Hurtbox.

var amount: int = 0
var type: StringName = &"physical"
var is_crit: bool = false
var knockback: Vector2 = Vector2.ZERO
var team: StringName = &""
var source: Node
## Skill that earns XP from this hit (&"melee", &"ranged", &"magic", or &"").
var skill: StringName = &""
## Skill XP per point of damage, against the usual (EnemyData.skill_xp_scale).
var skill_xp_scale: float = 1.0
## Share of the target's armor that counts against it (a boss's hits: less than all).
var armor_share: float = 1.0


static func create(
	p_amount: int, p_team: StringName, p_type: StringName = &"physical"
) -> DamageInfo:
	var info: DamageInfo = DamageInfo.new()
	info.amount = p_amount
	info.team = p_team
	info.type = p_type
	return info
