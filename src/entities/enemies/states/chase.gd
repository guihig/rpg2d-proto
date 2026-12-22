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
	if distance <= enemy.data.attack_range and enemy.attack_ready():
		transition_to(attack_state)
