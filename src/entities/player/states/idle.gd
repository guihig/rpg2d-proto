extends PlayerState


func physics_update(delta: float) -> void:
	if player.get_input_vector() != Vector2.ZERO:
		transition_to(&"Move")
		return
	player.movement.decelerate(delta)
	player.movement.move(player)


func handle_input(event: InputEvent) -> void:
	player.handle_action_input(self, event)
