extends PlayerState
## Entered on attack press. Releasing early = normal slash; holding for
## Player.CHARGE_TIME = charged attack. The player keeps walking meanwhile
## (a little slower, so charging still has a cost).

const MOVE_FACTOR: float = 0.75
## Glow only starts after this long, so quick taps don't flicker.
const GLOW_DELAY: float = 0.12

var _time: float = 0.0
var _charged: bool = false


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	_charged = false


func exit() -> void:
	player.set_charge_glow(0.0)


func physics_update(delta: float) -> void:
	_time += delta
	if not _charged and _time >= Player.CHARGE_TIME:
		_charged = true
	if _charged:
		# Pulse when fully charged.
		player.set_charge_glow(0.6 + 0.4 * sin(_time * 30.0))
	elif _time > GLOW_DELAY:
		player.set_charge_glow((_time - GLOW_DELAY) / (Player.CHARGE_TIME - GLOW_DELAY) * 0.5)

	var input: Vector2 = player.get_input_vector()
	if player.aim_with_mouse:
		player.face_mouse()
	else:
		player.update_facing(input)
	player.movement.accelerate_towards(input * MOVE_FACTOR, delta)
	player.movement.move(player)

	if not Input.is_action_pressed(&"attack"):
		transition_to(&"Attack", {"charged": _charged})


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dodge") and player.can_dodge():
		transition_to(&"Dodge")
