extends EnemyState
## The boss AI: dormant until the player comes close, then a loop of
## approach → telegraphed attack → recover, using the current phase's attack
## list. Phase changes interrupt with a roar. Attacks listed in BossData.casts
## show a cast bar while they wind up; breaking one staggers the boss and keeps it
## from casting for a while. Later phases chain attacks (BossData.combo) and
## circle the player while shooting (BossData.strafe). All timers use game time.

enum Step { DORMANT, ROAR, APPROACH, WINDUP, ACTING, RECOVER }

const APPROACH_DISTANCE: float = 48.0
const SLAM_RANGE: float = 60.0
const SLAM_ACTIVE: float = 0.15
const RECOVER_TIME: float = 0.35
const MAX_APPROACH_TIME: float = 1.6
## How long a broken cast leaves it open.
const STAGGER_TIME: float = 1.2
## The breath between two attacks of a chain.
const CHAIN_GAP: float = 0.2
## Closer than this, a strafing boss also steps back.
const STRAFE_NEAR: float = 56.0

var boss: Boss:
	get:
		return actor as Boss
var step: Step = Step.DORMANT
var attack: String = ""
var _timer: float = 0.0
var _attack_index: int = 0
var _windup_total: float = 1.0
var _approach_time: float = 0.0
## Attacks still to come in this chain without a pause.
var _chain_left: int = 0
var _strafe_side: float = 1.0
var _landed: bool = false


func enter(_previous: StringName, _data: Dictionary) -> void:
	step = Step.DORMANT


func physics_update(delta: float) -> void:
	boss.find_target()
	boss.emitter.target = boss.target
	_timer -= delta
	_check_phase()
	match step:
		Step.DORMANT:
			boss.movement.decelerate(delta)
			if boss.awake or (_may_wake() and boss.distance_to_target() < boss.data.aggro_range):
				boss.wake()
				_roar()
		Step.ROAR:
			boss.movement.decelerate(delta)
			if _timer <= 0.0:
				boss.hurtbox.invulnerable = false
				boss.sprite.modulate = Color.WHITE
				_start_approach()
		Step.APPROACH:
			_approach(delta)
		Step.WINDUP:
			_windup(delta)
		Step.ACTING:
			_acting(delta)
		Step.RECOVER:
			boss.movement.decelerate(delta)
			if _timer <= 0.0:
				if _chain_left > 0:
					_chain_next()
				else:
					_start_approach()
	boss.movement.move(boss)


func _may_wake() -> bool:
	return boss.target != null and not boss.held


func _check_phase() -> void:
	if step == Step.DORMANT or step == Step.ROAR:
		return
	var wanted: int = boss.boss_data().phase_for(boss.health_ratio())
	if wanted > boss.phase:
		_cancel_attack()
		boss.enter_phase(wanted)
		_roar()


func _roar() -> void:
	step = Step.ROAR
	_timer = boss.boss_data().roar_time
	boss.acted.emit(&"roar", _timer)
	_attack_index = 0
	boss.hurtbox.invulnerable = true
	boss.sprite.modulate = Color(1.6, 0.7, 0.7)
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	if pool != null:
		pool.clear()
	Fx.shake(0.5)
	Audio.play_at(&"boss_roar", boss.global_position)
	var text: String = (
		boss.boss_data().title if boss.phase == 0 else "%s roars!" % boss.boss_data().title
	)
	Fx.float_text(
		boss.get_parent(), boss.global_position + Vector2(0, -34), text, Boss.TELEGRAPH_COLOR
	)


func _start_approach() -> void:
	step = Step.APPROACH
	boss.acted.emit(&"idle", 0.0)
	_approach_time = 0.0
	attack = _next_attack()
	_chain_left = boss.boss_data().combo_for(boss.phase) - 1
	_timer = boss.boss_data().cooldown_for(boss.phase, boss.health_ratio())
	var spell: SpellData = boss.boss_data().casts.get(StringName(attack))
	if spell != null:
		_timer = maxf(Enemy.MIN_PAUSE, _timer - spell.extra_time())


## The next attack of a chain, straight away. A slam out of reach leaps or
## shoots instead.
func _chain_next() -> void:
	_chain_left -= 1
	attack = _next_attack()
	if attack == "slam" and boss.distance_to_target() > SLAM_RANGE:
		attack = "fan"
	_start_windup()


func _next_attack() -> String:
	var attacks: PackedStringArray = boss.boss_data().attacks_for(boss.phase)
	if attacks.is_empty():
		return "fan"
	for i: int in attacks.size():
		var candidate: String = attacks[_attack_index % attacks.size()]
		_attack_index += 1
		if candidate == "summon" and boss.living_adds() >= boss.boss_data().max_adds:
			continue
		if not _can_cast(candidate):
			continue
		return candidate
	return "fan"


## False for an interruptible cast while its spells are locked.
func _can_cast(candidate: String) -> bool:
	var spell: SpellData = boss.boss_data().casts.get(StringName(candidate))
	return spell == null or boss.caster.is_ready(spell)


func _approach(delta: float) -> void:
	_approach_time += delta
	var distance: float = boss.distance_to_target()
	var wants_close: bool = attack == "slam"
	var keep: float = SLAM_RANGE * 0.6 if wants_close else APPROACH_DISTANCE
	if boss.target and distance > keep:
		boss.movement.accelerate_towards(boss.direction_to_target(), delta)
		boss.face(boss.direction_to_target())
	else:
		boss.movement.decelerate(delta)
	var in_range: bool = not wants_close or distance <= SLAM_RANGE
	if _timer <= 0.0 and boss.target and (in_range or _approach_time > MAX_APPROACH_TIME):
		if wants_close and not in_range:
			attack = "fan"  # couldn't catch up: shoot instead
		_start_windup()


func _start_windup() -> void:
	step = Step.WINDUP
	var tuning: BossData = boss.boss_data()
	match attack:
		"slam":
			_windup_total = tuning.slam_windup
			boss.slam_telegraph = 0.0
		"charge":
			_windup_total = tuning.charge_windup
			boss.charge_direction = boss.direction_to_target()
			boss.charge_telegraph = 0.0
		"summon":
			_windup_total = 0.5
		"leap":
			_windup_total = tuning.leap_windup
			boss.aim_leap()
		_:
			_windup_total = 0.45
	var spell: SpellData = tuning.casts.get(StringName(attack))
	if spell != null:
		_windup_total = spell.cast_time
		boss.caster.begin(spell)
	_timer = _windup_total
	boss.face(boss.direction_to_target())
	var show: StringName = {"slam": &"windup", "charge": &"rear", "leap": &"windup"}.get(
		attack, &"cast"
	)
	boss.acted.emit(show, _windup_total)


func _windup(delta: float) -> void:
	boss.movement.decelerate(delta)
	boss.caster.advance(delta)
	var progress: float = clampf(1.0 - _timer / _windup_total, 0.0, 1.0)
	boss.sprite.modulate = Color.WHITE.lerp(Color(1.8, 0.6, 0.5), progress)
	if attack == "slam":
		boss.slam_telegraph = progress
	elif attack == "charge":
		boss.charge_telegraph = progress
	elif attack == "leap":
		boss.leap_telegraph = progress
	if _timer <= 0.0:
		boss.sprite.modulate = Color.WHITE
		_perform()


func _perform() -> void:
	step = Step.ACTING
	var tuning: BossData = boss.boss_data()
	var aim: Vector2 = boss.direction_to_target()
	var spell: SpellData = tuning.casts.get(StringName(attack))
	var pattern: BulletPattern = tuning.pattern_for(StringName(attack))
	if attack != "leap" and pattern != null:
		boss.emitter.fire(pattern if spell == null else spell.empowered(pattern), aim)
		_timer = pattern.duration() + 0.1
		_strafe_side = -_strafe_side
		boss.face(aim)
		boss.acted.emit(&"release", _timer + RECOVER_TIME)
		boss.queue_redraw()
		return
	match attack:
		"fan", "ring", "spiral":
			_timer = 0.1
		"leap":
			_landed = false
			_timer = tuning.leap_time
		"slam":
			boss.slam_telegraph = -1.0
			boss.slam_hitbox.activate()
			Audio.play_at(&"boss_slam", boss.global_position)
			Fx.shake(0.35)
			_timer = SLAM_ACTIVE
		"charge":
			boss.charge_telegraph = -1.0
			boss.charge_hitbox.activate()
			Audio.play_at(&"boss_charge", boss.global_position)
			boss.movement.set_velocity(boss.charge_direction * tuning.charge_speed)
			boss.face(boss.charge_direction)
			_timer = tuning.charge_time
		"summon":
			Audio.play_at(&"hatch", boss.global_position)
			boss.summon(spell.extra if spell != null else 0)
			_timer = 0.3
		"hazard":
			boss.drop_hazards(spell)
			_timer = 0.4
		"blink":
			boss.blink()
			_timer = 0.25
	if attack == "charge":
		boss.acted.emit(&"charge", _timer)
	else:
		boss.face(aim)
		boss.acted.emit(&"strike" if attack == "slam" else &"release", _timer + RECOVER_TIME)
	boss.queue_redraw()


func _acting(delta: float) -> void:
	if attack == "leap":
		_leaping()
		return
	if boss.boss_data().pattern_for(StringName(attack)) != null:
		_strafe(delta)
	if attack == "charge":
		boss.movement.set_velocity(boss.charge_direction * boss.boss_data().charge_speed)
		if boss.get_slide_collision_count() > 0:
			Fx.shake(0.3)
			_timer = 0.0
	if _timer <= 0.0:
		_end_attack()


func _end_attack() -> void:
	boss.slam_hitbox.deactivate()
	boss.charge_hitbox.deactivate()
	if attack == "leap":
		boss.clear_telegraphs()
	if attack == "charge":
		boss.movement.set_velocity(Vector2.ZERO)
		boss.acted.emit(&"idle", 0.0)
	step = Step.RECOVER
	_timer = CHAIN_GAP if _chain_left > 0 else RECOVER_TIME


## In the air, then down; the slam stays a moment after the landing.
func _leaping() -> void:
	if not _landed:
		var total: float = boss.boss_data().leap_time
		boss.fly_leap(clampf(1.0 - _timer / total, 0.0, 1.0))
		if _timer <= 0.0:
			_landed = true
			boss.land_leap()
			_timer = SLAM_ACTIVE
	elif _timer <= 0.0:
		_end_attack()


## Walks round the player while it shoots, stepping back when too close.
func _strafe(delta: float) -> void:
	var share: float = boss.boss_data().strafe_for(boss.phase)
	if share <= 0.0 or boss.target == null:
		boss.movement.decelerate(delta)
		return
	var toward: Vector2 = boss.direction_to_target()
	var way: Vector2 = toward.orthogonal() * _strafe_side
	if boss.distance_to_target() < STRAFE_NEAR:
		way = (way - toward).normalized()
	boss.movement.set_velocity(way * boss.stats.get_stat(&"move_speed") * share)


## Its cast was broken (Boss._on_interrupted): it stands open for a while.
func stagger(seconds: float = STAGGER_TIME) -> void:
	_cancel_attack()
	boss.movement.set_velocity(Vector2.ZERO)
	step = Step.RECOVER
	_timer = seconds
	boss.acted.emit(&"hurt", seconds)


func _cancel_attack() -> void:
	_chain_left = 0
	_landed = false
	boss.caster.stop()
	boss.acted.emit(&"idle", 0.0)
	boss.emitter.stop()
	boss.clear_telegraphs()
	boss.slam_hitbox.deactivate()
	boss.charge_hitbox.deactivate()
	boss.sprite.modulate = Color.WHITE
