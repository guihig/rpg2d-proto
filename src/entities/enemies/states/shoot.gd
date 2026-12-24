extends EnemyState
## Ranged attack: telegraph for pattern.windup, then fire the next BulletPattern
## at the player and wait until it finishes.

const TELEGRAPH_COLOR: Color = Color(1.0, 0.6, 1.0)
const AFTER_DELAY: float = 0.25

@export var emitter: PatternEmitter

var _time: float = 0.0
var _pattern: BulletPattern
var _fired: bool = false


func enter(_previous: StringName, _data: Dictionary) -> void:
	_time = 0.0
	_fired = false
	_pattern = enemy.next_pattern()
	enemy.movement.set_velocity(Vector2.ZERO)
	enemy.sprite.modulate = TELEGRAPH_COLOR
	if _pattern == null:
		transition_to(&"Chase")
		return
	enemy.acted.emit(&"windup", _pattern.windup)


func exit() -> void:
	emitter.stop()
	enemy.sprite.modulate = Color.WHITE
	enemy.sprite.scale = Vector2.ONE
	enemy.start_attack_cooldown()
	enemy.acted.emit(&"idle", 0.0)


func physics_update(delta: float) -> void:
	_time += delta
	enemy.movement.decelerate(delta)
	enemy.movement.move(enemy)
	if not _fired:
		# Swell during the telegraph.
		enemy.sprite.scale = Vector2.ONE * (1.0 + 0.25 * minf(1.0, _time / _pattern.windup))
		if _time >= _pattern.windup:
			_fired = true
			_time = 0.0
			enemy.sprite.modulate = Color.WHITE
			enemy.sprite.scale = Vector2.ONE
			emitter.fire(_pattern, enemy.direction_to_target())
			enemy.acted.emit(&"strike", _pattern.duration() + AFTER_DELAY)
	elif _time >= _pattern.duration() + AFTER_DELAY:
		transition_to(&"Chase")
