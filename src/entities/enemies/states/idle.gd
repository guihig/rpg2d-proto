extends EnemyState
## Waits until the player comes within aggro range. A patrol
## member (Enemy.wandering) walks to its spot in the patrol at WALK speed.

## Fraction of full speed when walking a patrol.
const WALK: float = 0.5


func physics_update(delta: float) -> void:
	var to_spot: Vector2 = enemy.wander_target - enemy.global_position
	if enemy.wandering and to_spot.length() > 6.0:
		enemy.face(to_spot)
		enemy.movement.accelerate_towards(to_spot.normalized() * WALK, delta)
	else:
		enemy.movement.decelerate(delta)
	enemy.movement.move(enemy)
	if enemy.find_target() and enemy.distance_to_target() <= enemy.data.aggro_range:
		transition_to(&"Chase")
