extends EnemyState
## Flinch: knockback plays out, then back to chasing.

const DURATION: float = 0.18

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	enemy.movement.set_velocity(Vector2.ZERO)
	enemy.acted.emit(&"hurt", DURATION)


func physics_update(delta: float) -> void:
	_time += delta
	enemy.movement.move(enemy)
	if _time >= DURATION:
		transition_to(&"Chase")
