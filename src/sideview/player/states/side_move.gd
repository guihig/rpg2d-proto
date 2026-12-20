extends PlayerState
## Side view Idle/Move (same script): run, fall, jump; walk bob on the ground.

const BOB_SPEED: float = 14.0

var _time: float = 0.0


func exit() -> void:
	player.sprite.position.y = 0.0


func physics_update(delta: float) -> void:
	var side_player: SidePlayer = player as SidePlayer
	side_player.step(delta)
	_time += delta
	var walking: bool = side_player.is_on_floor() and absf(side_player.velocity.x) > 10.0
	player.sprite.position.y = -1.0 if walking and fmod(_time * BOB_SPEED, TAU) < PI else 0.0


func handle_input(event: InputEvent) -> void:
	player.handle_action_input(self, event)
