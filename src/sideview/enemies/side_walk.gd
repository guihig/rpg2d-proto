extends EnemyState
## Side view ground enemy (used as both Idle and Chase): patrols its platform,
## turning at walls and ledges; when the player is close and at about the same
## height it runs at them (stopping at ledges). Hurts on contact through
## `contact_hitbox`, re-checked every PULSE seconds while touching.

const GRAVITY: float = 900.0
const MAX_FALL_SPEED: float = 400.0
const CHASE_RANGE: float = 110.0
const HEIGHT_TOLERANCE: float = 24.0
const CHASE_SPEED_FACTOR: float = 1.35
const PATROL_SPEED_FACTOR: float = 0.6
const PULSE: float = 0.45
## How far ahead/below to look for ground before walking off.
const LEDGE_PROBE: Vector2 = Vector2(7, 10)

@export var contact_hitbox: Hitbox

var _direction: float = 1.0
var _pulse_left: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	if contact_hitbox != null and not contact_hitbox.monitoring:
		contact_hitbox.activate()


func physics_update(delta: float) -> void:
	var speed: float = enemy.movement.get_max_speed() * PATROL_SPEED_FACTOR
	var target: Player = enemy.find_target()
	var chasing: bool = false
	if target != null:
		var offset: Vector2 = target.global_position - enemy.global_position
		chasing = absf(offset.x) < CHASE_RANGE and absf(offset.y) < HEIGHT_TOLERANCE
		if chasing and absf(offset.x) > 2.0:
			_direction = signf(offset.x)
	if chasing:
		speed = enemy.movement.get_max_speed() * CHASE_SPEED_FACTOR
	if enemy.is_on_floor():
		if not _ground_ahead():
			if chasing:
				speed = 0.0  # wait at the edge
			else:
				_direction = -_direction
		elif enemy.is_on_wall() and not chasing:
			_direction = -_direction
	var velocity: Vector2 = enemy.movement.velocity
	velocity.x = move_toward(velocity.x, _direction * speed, enemy.movement.acceleration * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	enemy.movement.velocity = velocity
	enemy.face(Vector2(_direction, 0.0))
	enemy.movement.move(enemy)
	_pulse_left -= delta
	if _pulse_left <= 0.0 and contact_hitbox != null:
		_pulse_left = PULSE
		contact_hitbox.pulse()


func exit() -> void:
	if contact_hitbox != null:
		contact_hitbox.deactivate()


func _ground_ahead() -> bool:
	var query: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	query.position = enemy.global_position + Vector2(LEDGE_PROBE.x * _direction, LEDGE_PROBE.y)
	query.collision_mask = 1
	return not enemy.get_world_2d().direct_space_state.intersect_point(query, 1).is_empty()
