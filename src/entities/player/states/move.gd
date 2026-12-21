extends PlayerState

## Walk bob: sprite hops 1px on a cycle while moving.
const BOB_SPEED: float = 14.0

var _time: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0


func exit() -> void:
	player.sprite.position.y = 0.0


func physics_update(delta: float) -> void:
	var input: Vector2 = player.get_input_vector()
	if input == Vector2.ZERO:
		transition_to(&"Idle")
		return
	player.update_facing(input)
	player.movement.accelerate_towards(input, delta)
	player.movement.move(player)
	if player.animator != null:
		return  # the walk frames carry their own bob
	_time += delta
	player.sprite.position.y = -1.0 if fmod(_time * BOB_SPEED, TAU) < PI else 0.0


func handle_input(event: InputEvent) -> void:
	player.handle_action_input(self, event)
