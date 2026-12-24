extends PlayerState
## Short stagger while knockback plays out.

const DURATION: float = 0.16

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	player.movement.set_velocity(Vector2.ZERO)
	if player.animator != null:
		player.animator.play_hurt(DURATION)


func physics_update(delta: float) -> void:
	_time += delta
	player.movement.move(player)
	if _time >= DURATION:
		transition_to(&"Idle")
