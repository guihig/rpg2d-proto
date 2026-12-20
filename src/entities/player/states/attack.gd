extends PlayerState
## Slash (arc in front) or charged spin (full circle around the player).
## data: {"charged": bool}

const SLASH_TIME: float = 0.26
const SPIN_TIME: float = 0.42
const SLASH_ARC: float = 2.2
const LUNGE_SPEED: float = 60.0

var _time: float = 0.0
var _duration: float = 0.0
var _hitbox: Hitbox
var _tween: Tween


func enter(_previous: StringName, data: Dictionary) -> void:
	var charged: bool = data.get("charged", false)
	_time = 0.0
	_duration = SPIN_TIME if charged else SLASH_TIME
	_hitbox = player.spin_hitbox if charged else player.slash_hitbox
	_hitbox.activate()

	var base_angle: float = player.facing.angle()
	player.weapon_sprite.visible = true
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if charged:
		player.weapon_pivot.rotation = base_angle
		_tween.tween_property(player.weapon_pivot, "rotation", base_angle + TAU, _duration)
		player.movement.set_velocity(Vector2.ZERO)
		Fx.shake(0.2)
	else:
		player.weapon_pivot.rotation = base_angle - SLASH_ARC / 2.0
		_tween.tween_property(
			player.weapon_pivot, "rotation", base_angle + SLASH_ARC / 2.0, _duration * 0.6
		)
		player.movement.set_velocity(player.facing * LUNGE_SPEED)


func exit() -> void:
	if _tween:
		_tween.kill()
	_hitbox.deactivate()
	player.weapon_sprite.visible = false


func physics_update(delta: float) -> void:
	_time += delta
	player.movement.decelerate(delta)
	player.movement.move(player)
	if _time >= _duration:
		transition_to(&"Move" if player.get_input_vector() != Vector2.ZERO else &"Idle")


func handle_input(event: InputEvent) -> void:
	# Dodge-cancel the recovery half of an attack.
	if event.is_action_pressed(&"dodge") and player.can_dodge() and _time > _duration * 0.5:
		transition_to(&"Dodge")
