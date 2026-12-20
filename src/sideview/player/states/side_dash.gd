extends PlayerState
## Side view dash (the "Dodge" state): a quick horizontal burst with i-frames
## that ignores gravity. One per jump; resets on landing or a pogo.

const SPEED: float = 260.0
const DURATION: float = 0.17

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	var side_player: SidePlayer = player as SidePlayer
	_time = 0.0
	var input: float = player.get_input_vector().x
	side_player.update_facing(Vector2(input if input != 0.0 else side_player.side, 0.0))
	player.movement.set_velocity(Vector2(side_player.side * SPEED, 0.0))
	if not side_player.is_on_floor():
		side_player.air_dash_used = true
	player.hurtbox.invulnerable = true
	player.sprite.modulate.a = 0.5


func exit() -> void:
	player.hurtbox.invulnerable = false
	player.sprite.modulate.a = 1.0
	player.movement.velocity.x *= 0.35
	player.start_dodge_cooldown()


func physics_update(delta: float) -> void:
	_time += delta
	player.movement.velocity.y = 0.0
	player.movement.move(player)
	if _time >= DURATION:
		transition_to(&"Move")
