extends EnemyState
## Casting (added by Enemy to everyone with EnemyData.spells): stands still while
## the bar fills, taking hits without flinching, then the spell goes off. The
## player's interrupt breaks it (Enemy.interrupt). data: {"spell": SpellData}

const TELEGRAPH_COLOR: Color = Color(1.0, 0.6, 1.0)
const AFTER_DELAY: float = 0.35
const MEND_COLOR: Color = Color("6ee06e")

var emitter: PatternEmitter

var _spell: SpellData
## Seconds left after the spell went off.
var _after: float = -1.0
var _released: bool = false


func enter(_previous: StringName, data: Dictionary) -> void:
	_spell = data.spell
	_after = -1.0
	_released = false
	enemy.movement.set_velocity(Vector2.ZERO)
	enemy.face(enemy.direction_to_target())
	enemy.caster.begin(_spell)
	enemy.acted.emit(&"cast", _spell.cast_time)


func exit() -> void:
	enemy.caster.stop()
	emitter.stop()
	enemy.sprite.modulate = Color.WHITE
	enemy.start_attack_cooldown(_spell.extra_time() if _released else 0.0)
	enemy.acted.emit(&"idle", 0.0)


func physics_update(delta: float) -> void:
	enemy.movement.decelerate(delta)
	enemy.movement.move(enemy)
	if _released:
		_after -= delta
		if _after <= 0.0:
			transition_to(&"Chase")
		return
	enemy.sprite.modulate = Color.WHITE.lerp(TELEGRAPH_COLOR, enemy.caster.progress())
	enemy.face(enemy.direction_to_target())
	if enemy.caster.advance(delta):
		enemy.sprite.modulate = Color.WHITE
		_release()


func _release() -> void:
	_after = AFTER_DELAY
	_released = true
	match _spell.kind:
		SpellData.Kind.BOLTS:
			emitter.fire(_spell.empowered(_spell.pattern), enemy.direction_to_target())
			_after += _spell.pattern.duration()
		SpellData.Kind.GROUND:
			_mark_ground()
		SpellData.Kind.MEND:
			_mend()
	enemy.acted.emit(&"strike", _after)


## The first circle under the player, the others around it.
func _mark_ground() -> void:
	if enemy.target == null:
		return
	var rng: RandomNumberGenerator = GameState.rng
	var space: Node2D = enemy.get_parent() as Node2D
	for i: int in _spell.count:
		var offset: Vector2 = Vector2.ZERO
		if i > 0:
			var angle: float = TAU * i / maxf(_spell.count - 1.0, 1.0) + rng.randf()
			offset = Vector2.from_angle(angle) * _spell.spread * rng.randf_range(0.7, 1.0)
		var hazard: GroundHazard = GroundHazard.new()
		hazard.radius = _spell.radius
		hazard.delay = _spell.delay + 0.12 * i
		hazard.lasts = _spell.lasts
		hazard.slow = _spell.slow
		hazard.damage = _spell.damage
		hazard.power = _spell.power
		hazard.tint = _spell.tint
		hazard.source = enemy
		hazard.position = space.to_local(enemy.target.global_position + offset)
		space.add_child.call_deferred(hazard)


func _mend() -> void:
	for ally: Enemy in enemy.hurt_allies(_spell.reach):
		var healed: int = ally.health.heal(roundi(ally.health.max_health * _spell.heal_share))
		Fx.float_text(ally.get_parent(), ally.global_position, "+%d" % healed, MEND_COLOR)
