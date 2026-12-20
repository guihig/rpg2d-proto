extends EnemyState
## Side view flinch: knockback plays out under gravity, then back to Chase.

const DURATION: float = 0.18
const GRAVITY: float = 900.0

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	enemy.movement.velocity.x = 0.0


func physics_update(delta: float) -> void:
	_time += delta
	enemy.movement.velocity.y += GRAVITY * delta
	enemy.movement.move(enemy)
	if _time >= DURATION:
		transition_to(&"Chase")
