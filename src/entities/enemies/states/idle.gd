extends EnemyState
## Waits (with a slow bob) until the player comes within aggro range. A patrol
## member (Enemy.wandering) walks to its spot in the patrol at WALK speed.

## Fraction of full speed when walking a patrol.
const WALK: float = 0.5

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = randf() * TAU


func exit() -> void:
	enemy.sprite.position.y = 0.0


func physics_update(delta: float) -> void:
	_time += delta
	enemy.sprite.position.y = roundf(sin(_time * 3.0))
	var to_spot: Vector2 = enemy.wander_target - enemy.global_position
	if enemy.wandering and to_spot.length() > 6.0:
		enemy.face(to_spot)
		enemy.movement.accelerate_towards(to_spot.normalized() * WALK, delta)
	else:
		enemy.movement.decelerate(delta)
	enemy.movement.move(enemy)
	if enemy.find_target() and enemy.distance_to_target() <= enemy.data.aggro_range:
		transition_to(&"Chase")
