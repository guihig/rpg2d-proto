extends "res://src/entities/player/states/attack.gd"
## Side view attack: the top-down Attack (slash/spin/shots/shadowstep/summon/
## bloom) aimed up, down or ahead, with gravity and running kept. Shadowstep
## always dashes horizontally.


func enter(previous: StringName, data: Dictionary) -> void:
	var side_player: SidePlayer = player as SidePlayer
	var shadowstep: bool = (
		data.get("charged", false) and player.character.class_data.charged_action == &"shadowstep"
	)
	if shadowstep:
		player.facing = Vector2(side_player.side, 0.0)
	elif not player.aim_with_mouse:
		player.facing = side_player.aim_direction()
	super.enter(previous, data)


func exit() -> void:
	super.exit()
	var side_player: SidePlayer = player as SidePlayer
	if not player.aim_with_mouse:
		player.facing = Vector2(side_player.side, 0.0)


## Lunge/recoil only nudge horizontally (never cancel a jump or fall).
func _nudge(velocity: Vector2) -> void:
	if player.get_input_vector() == Vector2.ZERO:
		player.movement.velocity.x = velocity.x


func physics_update(delta: float) -> void:
	var side_player: SidePlayer = player as SidePlayer
	_time += delta
	if _second_pulse and _time >= _duration * 0.5 and _hitbox != null:
		_second_pulse = false
		_hitbox.pulse()
	if _dashing:
		player.movement.set_velocity(Vector2(signf(player.facing.x), 0.0) * SHADOWSTEP_SPEED)
		player.movement.move(player)
	else:
		side_player.step(delta, _move_factor)
	if _time >= _duration:
		transition_to(&"Charge" if _queued else &"Move")


func handle_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"attack"):
		_queued = true
		player.aim_with_mouse = event is InputEventMouseButton
