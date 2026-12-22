extends EnemyState
## Ambush idle (the Bog Lurker): sunk in the mud, only a dim hump shows and
## it can't be hit. When the player comes within aggro range it surfaces
## (a short rise with a splash) and goes for them.

const SUNK_COLOR: Color = Color(1, 1, 1, 0.3)
const SUNK_DEPTH: float = 5.0

@export var rise_time: float = 0.35

var _rising: float = -1.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_rising = -1.0
	_set_sunk(true)


func exit() -> void:
	_set_sunk(false)


func physics_update(delta: float) -> void:
	enemy.movement.decelerate(delta)
	enemy.movement.move(enemy)
	if _rising >= 0.0:
		_rising += delta
		var t: float = clampf(_rising / rise_time, 0.0, 1.0)
		enemy.sprite.position.y = roundf(SUNK_DEPTH * (1.0 - t))
		enemy.sprite.modulate = SUNK_COLOR.lerp(Color.WHITE, t)
		if _rising >= rise_time:
			transition_to(&"Chase")
		return
	if enemy.find_target() and enemy.distance_to_target() <= enemy.data.aggro_range:
		_rising = 0.0
		enemy.hurtbox.set_deferred(&"monitorable", true)
		Fx.float_text(enemy.get_parent(), enemy.global_position + Vector2(0, -10), "!", Color.WHITE)


## Hidden (dim, sunk, not hittable) or back to normal.
func _set_sunk(sunk: bool) -> void:
	enemy.sprite.modulate = SUNK_COLOR if sunk else Color.WHITE
	enemy.sprite.position.y = SUNK_DEPTH if sunk else 0.0
	enemy.hurtbox.set_deferred(&"monitorable", not sunk)


## True while it hides (tests and bots ask).
func is_hidden() -> bool:
	return _rising < 0.0
