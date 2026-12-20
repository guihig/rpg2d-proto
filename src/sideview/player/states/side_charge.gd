extends PlayerState
## Side view charge: keep running/jumping (slower) while attack is held.
## Release early = basic attack; after Player.CHARGE_TIME = charged attack.

const MOVE_FACTOR: float = 0.75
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
		player.set_charge_glow(0.6 + 0.4 * sin(_time * 30.0))
	elif _time > GLOW_DELAY:
		player.set_charge_glow((_time - GLOW_DELAY) / (Player.CHARGE_TIME - GLOW_DELAY) * 0.5)
	if player.aim_with_mouse:
		player.face_mouse()
	(player as SidePlayer).step(delta, MOVE_FACTOR)
	if not Input.is_action_pressed(&"attack"):
		transition_to(&"Attack", {"charged": _charged})
