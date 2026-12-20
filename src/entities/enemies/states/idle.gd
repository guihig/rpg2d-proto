extends EnemyState
## Waits (with a slow bob) until the player comes within aggro range.

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = randf() * TAU


func exit() -> void:
	enemy.sprite.position.y = 0.0


func physics_update(delta: float) -> void:
	_time += delta
	enemy.sprite.position.y = roundf(sin(_time * 3.0))
	enemy.movement.decelerate(delta)
	enemy.movement.move(enemy)
	if enemy.find_target() and enemy.distance_to_target() <= enemy.data.aggro_range:
		transition_to(&"Chase")
