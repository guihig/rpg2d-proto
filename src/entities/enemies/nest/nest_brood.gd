extends EnemyState
## A Nest's only state while it lives: near the player it casts its hatching (the
## first spell in its data), swelling as it goes. An interrupt sets it back a
## whole hatch_time on top of the lock.

var nest: Nest:
	get:
		return actor as Nest
var _timer: float = 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_timer = nest.hatch_time / 3.0


func exit() -> void:
	nest.caster.stop()
	nest.sprite.scale = Vector2.ONE


func physics_update(delta: float) -> void:
	if nest.find_target() == null or nest.distance_to_target() > nest.data.aggro_range:
		nest.sprite.scale = Vector2.ONE
		nest.caster.stop()
		return
	var caster: EnemyCaster = nest.caster
	if caster.is_casting():
		nest.sprite.scale = Vector2.ONE * (1.0 + 0.15 * caster.progress())
		if caster.advance(delta):
			_timer = nest.hatch_time
			nest.sprite.scale = Vector2.ONE
			nest.acted.emit(&"strike", 0.3)
			nest.hatch()
		return
	if nest.hatched >= nest.hatch_limit or nest.living_brood() >= nest.max_brood:
		return
	_timer -= delta
	var hatching: SpellData = nest.data.spells[0]
	if _timer <= hatching.cast_time and caster.is_ready(hatching):
		caster.begin(hatching)
		nest.acted.emit(&"cast", hatching.cast_time)


## The cast was broken: it has to start over.
func set_back() -> void:
	_timer = nest.hatch_time + nest.caster.lock_left
	nest.sprite.scale = Vector2.ONE
