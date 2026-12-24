extends PlayerState
## Quick roll with i-frames in the input direction (or facing if standing still).

const SPEED: float = 200.0
const DURATION: float = 0.2

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	var input: Vector2 = player.get_input_vector()
	var direction: Vector2 = input.normalized() if input != Vector2.ZERO else player.facing
	player.update_facing(direction)
	player.movement.set_velocity(direction * SPEED)
	player.hurtbox.invulnerable = true
	Audio.play(&"dodge")
	player.sprite.modulate.a = 0.7
	if player.animator != null:
		player.animator.play_roll(DURATION)


func exit() -> void:
	player.hurtbox.invulnerable = player.is_guarded()
	player.sprite.modulate.a = 1.0
	player.movement.set_velocity(player.movement.velocity * 0.3)
	player.start_dodge_cooldown()


func physics_update(delta: float) -> void:
	_time += delta
	player.movement.move(player)
	if _time >= DURATION:
		transition_to(&"Move" if player.get_input_vector() != Vector2.ZERO else &"Idle")
