extends PlayerState
## Working a vein (GatherNode) for as long as `interact` is held: STRIKES swings
## of the tool, the last one brings it down. Letting go, walking off, fighting or
## being hit stops it, and the next try starts over.
## data: {"node": GatherNode}

const STRIKES: int = 3
## The tool lands at this share of each swing.
const LANDS_AT: float = 0.55
const SWING_ARC: float = 1.9

var _node: GatherNode
var _time: float = 0.0
var _seconds: float = 1.0
var _swings: int = 0
var _landed: int = 0
var _tween: Tween


func enter(_previous: StringName, data: Dictionary) -> void:
	_node = data.get("node")
	_time = 0.0
	_swings = 0
	_landed = 0
	_seconds = maxf(_node.data.work_seconds(player.character), 0.1)
	player.movement.set_velocity(Vector2.ZERO)
	player.update_facing(_node.global_position - player.global_position)
	var used: ToolData = player.character.belt.tool(_node.data.tool)
	player.weapon_sprite.texture = used.icon if used != null else _node.data.hand
	player.weapon_sprite.rotation = ClassAbilities.WEAPON_TURN
	player.weapon_sprite.visible = true


func exit() -> void:
	if _tween != null:
		_tween.kill()
	player.weapon_sprite.visible = false
	if is_instance_valid(_node):
		_node.set_progress(0.0)


func physics_update(delta: float) -> void:
	player.movement.move(player)
	var stopped: bool = (
		not is_instance_valid(_node)
		or not _node.is_ready()
		or not Input.is_action_pressed(&"interact")
		or player.get_input_vector() != Vector2.ZERO
	)
	if stopped:
		transition_to(&"Idle")
		return
	_time += delta
	var swing: float = _seconds / STRIKES
	if _swings < STRIKES and _time >= _swings * swing:
		_swing(swing)
	if _landed < _swings and _time >= (_landed + LANDS_AT) * swing:
		_landed += 1
		_node.struck(_landed)
	_node.set_progress(_time / _seconds)
	if _time >= _seconds:
		_node.harvest(player.character)
		transition_to(&"Idle")


func _swing(seconds: float) -> void:
	_swings += 1
	if player.animator != null:
		player.animator.play_attack(seconds * 0.9)
	var angle: float = player.facing.angle()
	# Down onto the rock from above, whichever side it is on.
	var side: float = -1.0 if player.facing.x >= 0.0 else 1.0
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	player.weapon_pivot.rotation = angle + side * SWING_ARC * 0.5
	(
		_tween
		. tween_property(
			player.weapon_pivot, "rotation", angle + side * SWING_ARC * 0.7, seconds * 0.25
		)
		. set_ease(Tween.EASE_OUT)
	)
	(
		_tween
		. tween_property(player.weapon_pivot, "rotation", angle, seconds * (LANDS_AT - 0.25))
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)


func handle_input(event: InputEvent) -> void:
	if not event.is_action(&"interact"):
		player.handle_action_input(self, event)
