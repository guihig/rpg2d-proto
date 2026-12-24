extends EnemyState
## A Nest's only state while it lives: near the player it swells, then hatches.

const SWELL: float = 0.6

var nest: Nest:
	get:
		return actor as Nest
var _timer: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_timer = nest.hatch_time / 3.0


func exit() -> void:
	nest.sprite.scale = Vector2.ONE


func physics_update(delta: float) -> void:
	if nest.find_target() == null or nest.distance_to_target() > nest.data.aggro_range:
		nest.sprite.scale = Vector2.ONE
		return
	if nest.hatched >= nest.hatch_limit or nest.living_brood() >= nest.max_brood:
		return
	_timer -= delta
	var swell: float = clampf(1.0 - _timer / SWELL, 0.0, 1.0)
	nest.sprite.scale = Vector2.ONE * (1.0 + 0.15 * swell)
	if _timer <= 0.0:
		_timer = nest.hatch_time
		nest.sprite.scale = Vector2.ONE
		nest.hatch()
