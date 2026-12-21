class_name SidePlayer
extends Player
## The player for the side-view mode: same character, gear, classes, talents
## and Echo as the top-down Player, plus gravity. Run with A/D, jump (coyote
## time, input buffer, hold for height), dash (one in the air), attack in the
## aimed direction (W up, S down in the air). A down-slash that hits bounces
## you up ("pogo"). Holding toward a wall in the air slides down it slowly;
## jump off it to wall-jump (the dash also comes back). Interact with E or up.

const GRAVITY: float = 900.0
const MAX_FALL_SPEED: float = 430.0
const JUMP_SPEED: float = 320.0
## Releasing jump early keeps this much of the upward speed.
const JUMP_CUT: float = 0.35
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER: float = 0.12
const POGO_SPEED: float = 270.0
## Side view runs faster than top-down walking (jump reach ~5 tiles).
const RUN_FACTOR: float = 1.3
## Wall slide / wall jump.
const WALL_SLIDE_SPEED: float = 55.0
const WALL_JUMP_KICK: float = 170.0
const WALL_JUMP_RISE: float = 0.92
## After a wall jump, input can't pull you straight back for this long.
const WALL_JUMP_LOCK: float = 0.15
const WALL_COYOTE: float = 0.08
## States a dash can start from.
const DASH_FROM: Array[StringName] = [&"Idle", &"Move", &"Charge", &"Attack"]

## Where spikes put you back: refreshed while standing on solid ground.
const SAFE_GROUND_DELAY: float = 0.25
## Just below the feet (the body's bottom is 8 px under its origin).
const SAFE_GROUND_PROBE: float = 10.0

## -1 left, 1 right: where the body faces (facing can point up/down to aim).
var side: float = 1.0
var air_dash_used: bool = false
var safe_position: Vector2 = Vector2.ZERO
var _grounded_time: float = 0.0
var _coyote_left: float = 0.0
var _jump_buffer_left: float = 0.0
var _jumping: bool = false
## Normal (x) of the wall last touched in the air (1 = wall on the left).
var _wall_normal_x: float = 0.0
var _wall_coyote_left: float = 0.0
var _wall_lock_left: float = 0.0


func _ready() -> void:
	super._ready()
	slash_hitbox.hit.connect(_on_slash_hit)
	facing = Vector2.RIGHT


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_on_floor():
		_coyote_left = COYOTE_TIME
		air_dash_used = false
		_grounded_time += delta
		if _grounded_time >= SAFE_GROUND_DELAY and _is_safe_ground():
			safe_position = global_position
	else:
		_grounded_time = 0.0
		_coyote_left -= delta
	if is_on_wall_only():
		_wall_normal_x = signf(get_wall_normal().x)
		_wall_coyote_left = WALL_COYOTE
		air_dash_used = false
	else:
		_wall_coyote_left -= delta
	_wall_lock_left -= delta
	_jump_buffer_left -= delta
	if health.is_dead():
		return
	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer_left = JUMP_BUFFER
	# Variable jump height: letting go early cuts the rise.
	if _jumping and movement.velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		movement.velocity.y *= JUMP_CUT
		_jumping = false
	if movement.velocity.y >= 0.0:
		_jumping = false
	if Input.is_action_just_pressed(&"dash") and can_dash():
		var state: State = state_machine.current
		if state != null and state.name in DASH_FROM and not state.get(&"_dashing"):
			state_machine.transition_to(&"Dodge")


## Horizontal only: up/down aim attacks instead of moving.
func get_input_vector() -> Vector2:
	return Vector2(Input.get_axis(&"move_left", &"move_right"), 0.0)


func update_facing(direction: Vector2) -> void:
	if absf(direction.x) > 0.01:
		side = signf(direction.x)
		sprite.flip_h = side < 0.0
	facing = Vector2(side, 0.0)


## Mouse aim keeps any angle (ranged classes); the body still turns.
func face_mouse() -> void:
	var to_mouse: Vector2 = get_global_mouse_position() - global_position
	update_facing(to_mouse)
	facing = to_mouse.normalized() if to_mouse != Vector2.ZERO else facing


## Attack direction from the keys: up, down (only in the air), else ahead.
func aim_direction() -> Vector2:
	if Input.is_action_pressed(&"move_up"):
		return Vector2.UP
	if Input.is_action_pressed(&"move_down") and not is_on_floor():
		return Vector2.DOWN
	return Vector2(side, 0.0)


func can_dash() -> bool:
	return can_dodge() and (is_on_floor() or not air_dash_used)


func apply_gravity(delta: float) -> void:
	var max_fall: float = WALL_SLIDE_SPEED if is_wall_sliding() else MAX_FALL_SPEED
	movement.velocity.y = minf(movement.velocity.y + GRAVITY * delta, max_fall)


## In the air, against a wall and holding toward it.
func is_wall_sliding() -> bool:
	if is_on_floor() or not is_on_wall_only():
		return false
	var input: float = get_input_vector().x
	return input != 0.0 and signf(input) == -signf(get_wall_normal().x)


## Horizontal acceleration toward the input at `factor` of max speed.
func run(delta: float, factor: float = 1.0) -> void:
	if _wall_lock_left > 0.0:
		return
	var input: float = get_input_vector().x
	var target: float = input * movement.get_max_speed() * RUN_FACTOR * factor
	var rate: float = movement.acceleration if input != 0.0 else movement.friction
	movement.velocity.x = move_toward(movement.velocity.x, target, rate * delta)
	if input != 0.0 and not aim_with_mouse:
		update_facing(Vector2(input, 0.0))


## Jumps if a buffered press meets ground (or coyote time), or kicks off a
## wall touched in the air. True if it jumped.
func try_jump() -> bool:
	if _jump_buffer_left <= 0.0:
		return false
	if not is_on_floor() and _coyote_left <= 0.0:
		if _wall_coyote_left <= 0.0:
			return false
		movement.velocity = Vector2(_wall_normal_x * WALL_JUMP_KICK, -JUMP_SPEED * WALL_JUMP_RISE)
		update_facing(Vector2(_wall_normal_x, 0.0))
		_wall_lock_left = WALL_JUMP_LOCK
		_wall_coyote_left = 0.0
		_jump_buffer_left = 0.0
		_jumping = true
		return true
	movement.velocity.y = -JUMP_SPEED
	_jump_buffer_left = 0.0
	_coyote_left = 0.0
	_jumping = true
	return true


## Standard ground/air movement for a frame (used by most states).
func step(delta: float, factor: float = 1.0) -> void:
	run(delta, factor)
	apply_gravity(delta)
	try_jump()
	movement.move(self)


## Jump/dash/dodge keys are polled in _physics_process; up also interacts.
func handle_action_input(state: State, event: InputEvent) -> bool:
	if event.is_action(&"jump") or event.is_action(&"dash") or event.is_action(&"dodge"):
		return false
	if event.is_action_pressed(&"move_up") and is_instance_valid(focused_interactable):
		focused_interactable.interact(self)
		return true
	return super.handle_action_input(state, event)


## Spikes put you back where you last stood safely, briefly invulnerable.
func return_to_safe_ground() -> void:
	global_position = safe_position
	movement.velocity = Vector2.ZERO
	knockback.velocity = Vector2.ZERO
	_grounded_time = 0.0
	guard(0.6, Color(1, 1, 1, 0.6))
	camera.reset_smoothing()


## Solid ground right under the middle of the body (not hanging off an edge)
## and no spikes touching.
func _is_safe_ground() -> bool:
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = global_position + Vector2(0, SAFE_GROUND_PROBE)
	query.collision_mask = 1
	if get_world_2d().direct_space_state.intersect_point(query, 1).is_empty():
		return false
	for hazard: Node in get_tree().get_nodes_in_group(SideHazard.GROUP):
		if (hazard as Area2D).overlaps_body(self):
			return false
	return true


func _on_slash_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	if facing.y > 0.5 and not is_on_floor():
		movement.velocity.y = -POGO_SPEED
		_jumping = false
		air_dash_used = false
