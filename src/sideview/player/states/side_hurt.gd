extends PlayerState
## Side view flinch: knockback plays out under gravity.

const DURATION: float = 0.18

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	player.movement.velocity.x = 0.0


func physics_update(delta: float) -> void:
	_time += delta
	(player as SidePlayer).apply_gravity(delta)
	player.movement.move(player)
	if _time >= DURATION:
		transition_to(&"Move")
