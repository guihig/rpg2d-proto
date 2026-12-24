extends EnemyState
## Approaches the player. Ranged enemies (data.preferred_distance > 0) hold that
## distance and strafe, backing off slower than they come (so melee can catch
## them). Switches to `attack_state` when in range and off cooldown.

## Speed kept while backing away from a target that came too close.
const RETREAT_FACTOR: float = 0.6

@export var attack_state: StringName = &"Attack"

var _strafe_sign: float = 1.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_strafe_sign = 1.0 if randf() < 0.5 else -1.0


func physics_update(delta: float) -> void:
	if enemy.find_target() == null or enemy.distance_to_target() > enemy.data.leash_range:
		transition_to(&"Idle")
		return
	var distance: float = enemy.distance_to_target()
	var to_target: Vector2 = enemy.direction_to_target()
	var direction: Vector2 = to_target
	var keep: float = enemy.data.preferred_distance
	if keep > 0.0:
		if distance < keep - 12.0:
			direction = -to_target * RETREAT_FACTOR
		elif distance <= keep + 12.0:
			direction = to_target.orthogonal() * _strafe_sign
	enemy.face(to_target)
	enemy.movement.accelerate_towards(direction, delta)
	enemy.movement.move(enemy)
	if enemy.get_slide_collision_count() > 0:
		_strafe_sign = -_strafe_sign
	_attack(distance)


## A spell first, then what the roles allow at this distance. A pure caster whose
## spells are locked or cooling down has nothing else to do.
func _attack(distance: float) -> void:
	if not enemy.attack_ready():
		return
	var data: EnemyData = enemy.data
	if not data.spells.is_empty():
		var hurt: bool = data.spells.any(
			func(s: SpellData) -> bool:
				return s.kind == SpellData.Kind.MEND and not enemy.hurt_allies(s.reach).is_empty()
		)
		var spell: SpellData = enemy.caster.choose(data.spells, distance, hurt)
		if spell != null:
			transition_to(&"Cast", {"spell": spell})
			return
	var melee: bool = data.has_role(EnemyData.MELEE)
	if distance <= data.attack_range:
		if melee or data.has_role(EnemyData.RANGED):
			transition_to(attack_state)
	elif melee and data.has_role(EnemyData.RANGED):
		if distance <= data.shoot_range and enemy.shoot_ready():
			enemy.start_shoot_cooldown()
			transition_to(&"Shoot")
