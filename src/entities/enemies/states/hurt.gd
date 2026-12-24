extends EnemyState
## Flinch: knockback plays out, then back to chasing. data: {"time": seconds} for
## a longer one (an interrupted cast).

const DURATION: float = 0.18

var _time: float = 0.0
var _duration: float = DURATION


func enter(_previous: StringName, data: Dictionary) -> void:
	_time = 0.0
	_duration = data.get("time", DURATION)
	enemy.acted.emit(&"hurt", _duration)
	enemy.movement.set_velocity(Vector2.ZERO)


func physics_update(delta: float) -> void:
	_time += delta
	enemy.movement.move(enemy)
	if _time >= _duration:
		transition_to(&"Chase")
