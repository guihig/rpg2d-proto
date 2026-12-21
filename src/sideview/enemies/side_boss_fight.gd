extends EnemyState
## Side-view boss AI (the Brood Matron) with gravity. Dormant until the player
## comes close, then: walk toward the player → telegraph (flash + crouch) →
## attack → recover. Attacks come from the phase list in BossData:
##   leap    jump to where the player stands; landing slams and sends a
##           shockwave along the floor both ways (BossData.spiral_pattern,
##           fired from the GroundEmitter node at her feet)
##   charge  rush along the floor; hitting a wall stuns her (punish window)
##   spit    fan of bullets at the player (fan_pattern)
##   burst   high jump, ring of bullets at the top (ring_pattern)
##   summon  calls ground spiders (summon_scene, capped by max_adds)
## Crossing a phase threshold interrupts with a roar.

enum Step { DORMANT, ROAR, WALK, WINDUP, AIRBORNE, CHARGE, ACTING, STUNNED, RECOVER }

const GRAVITY: float = 900.0
const MAX_FALL_SPEED: float = 480.0
const LEAP_SPEED: float = 360.0
const BURST_SPEED: float = 430.0
const KEEP_DISTANCE: float = 44.0
const LAND_ACTIVE: float = 0.15
const STUN_TIME: float = 1.1
const RECOVER_TIME: float = 0.4
const MAX_LEAP_X: float = 200.0
## The scene's sprite scale (squashed while winding up).
const SPRITE_SCALE: Vector2 = Vector2(3.0, 3.0)

var boss: Boss:
	get:
		return actor as Boss
var step: Step = Step.DORMANT
var attack: String = ""
var _timer: float = 0.0
var _windup_total: float = 1.0
var _attack_index: int = 0
var _airborne_time: float = 0.0
var _fired_at_apex: bool = false


func enter(_previous: StringName, _data: Dictionary) -> void:
	step = Step.DORMANT


func physics_update(delta: float) -> void:
	boss.find_target()
	_timer -= delta
	_check_phase()
	var velocity: Vector2 = boss.movement.velocity
	match step:
		Step.DORMANT:
			velocity.x = 0.0
			if boss.awake or (boss.target and boss.distance_to_target() < boss.data.aggro_range):
				boss.wake()
				_roar()
		Step.ROAR, Step.STUNNED, Step.RECOVER, Step.ACTING:
			velocity.x = move_toward(velocity.x, 0.0, boss.movement.friction * delta)
			if _timer <= 0.0:
				_after_timer()
		Step.WALK:
			velocity.x = _walk_speed(delta)
			if _timer <= 0.0 and boss.target and boss.is_on_floor():
				_start_windup()
		Step.WINDUP:
			velocity.x = 0.0
			var progress: float = clampf(1.0 - _timer / _windup_total, 0.0, 1.0)
			boss.sprite.modulate = Color.WHITE.lerp(Color(1.8, 0.6, 0.5), progress)
			boss.sprite.scale = SPRITE_SCALE * Vector2(1.0 + 0.15 * progress, 1.0 - 0.2 * progress)
			if attack == "charge":
				boss.charge_telegraph = progress
			if _timer <= 0.0:
				boss.sprite.modulate = Color.WHITE
				boss.sprite.scale = SPRITE_SCALE
				_perform()
				velocity = boss.movement.velocity
		Step.AIRBORNE:
			_airborne_time += delta
			if attack == "burst" and not _fired_at_apex and velocity.y >= 0.0:
				_fired_at_apex = true
				boss.emitter.fire(boss.boss_data().ring_pattern, Vector2.DOWN)
			if boss.is_on_floor() and _airborne_time > 0.1:
				velocity.x = 0.0
				_land()
		Step.CHARGE:
			boss.charge_telegraph = -1.0
			velocity.x = boss.charge_direction.x * boss.boss_data().charge_speed
			if boss.is_on_wall() and _timer < boss.boss_data().charge_time - 0.1:
				_stun()
				velocity.x = 0.0
			elif _timer <= 0.0:
				_end_attack()
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	boss.movement.velocity = velocity
	boss.movement.move(boss)


func _walk_speed(delta: float) -> float:
	var current: float = boss.movement.velocity.x
	if boss.target == null:
		return move_toward(current, 0.0, boss.movement.friction * delta)
	var dx: float = boss.target.global_position.x - boss.global_position.x
	boss.face(Vector2(dx, 0.0))
	var wanted: float = 0.0
	if absf(dx) > KEEP_DISTANCE:
		wanted = signf(dx) * boss.movement.get_max_speed()
	return move_toward(current, wanted, boss.movement.acceleration * delta)


func _after_timer() -> void:
	match step:
		Step.ROAR:
			boss.hurtbox.invulnerable = false
			boss.sprite.modulate = Color.WHITE
			_start_walk()
		Step.ACTING:
			_end_attack()
		Step.STUNNED:
			boss.sprite.modulate = Color.WHITE
			_start_walk()
		Step.RECOVER:
			boss.slam_hitbox.deactivate()
			_start_walk()


func _check_phase() -> void:
	if step == Step.DORMANT or step == Step.ROAR:
		return
	var wanted: int = boss.boss_data().phase_for(boss.health_ratio())
	if wanted > boss.phase and boss.is_on_floor():
		_cancel_attack()
		boss.enter_phase(wanted)
		_roar()


func _roar() -> void:
	step = Step.ROAR
	_timer = boss.boss_data().roar_time
	_attack_index = 0
	boss.hurtbox.invulnerable = true
	boss.sprite.modulate = Color(1.6, 0.7, 0.7)
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	if pool != null:
		pool.clear()
	Fx.shake(0.5)
	var title: String = boss.boss_data().title
	var text: String = title if boss.phase == 0 else "%s shrieks!" % title
	Fx.float_text(
		boss.get_parent(), boss.global_position + Vector2(0, -36), text, Boss.TELEGRAPH_COLOR
	)


func _start_walk() -> void:
	step = Step.WALK
	_timer = boss.boss_data().cooldown_for(boss.phase)
	attack = _next_attack()


func _next_attack() -> String:
	var attacks: PackedStringArray = boss.boss_data().attacks_for(boss.phase)
	for i: int in attacks.size():
		var candidate: String = attacks[_attack_index % attacks.size()]
		_attack_index += 1
		if candidate == "summon" and boss.living_adds() >= boss.boss_data().max_adds:
			continue
		return candidate
	return "spit"


func _start_windup() -> void:
	step = Step.WINDUP
	var tuning: BossData = boss.boss_data()
	_windup_total = 0.45
	match attack:
		"leap", "burst":
			_windup_total = tuning.slam_windup
		"charge":
			_windup_total = tuning.charge_windup
			var dx: float = boss.target.global_position.x - boss.global_position.x
			boss.charge_direction = Vector2(signf(dx) if dx != 0.0 else 1.0, 0.0)
			boss.face(boss.charge_direction)
			boss.charge_telegraph = 0.0
	_timer = _windup_total


func _perform() -> void:
	var tuning: BossData = boss.boss_data()
	match attack:
		"leap":
			var dx: float = clampf(
				boss.target.global_position.x - boss.global_position.x, -MAX_LEAP_X, MAX_LEAP_X
			)
			var air_time: float = 2.0 * LEAP_SPEED / GRAVITY
			boss.movement.velocity = Vector2(dx / air_time, -LEAP_SPEED)
			_go_airborne()
		"burst":
			boss.movement.velocity = Vector2(0.0, -BURST_SPEED)
			_go_airborne()
		"charge":
			step = Step.CHARGE
			boss.charge_telegraph = -1.0
			boss.charge_hitbox.activate()
			_timer = tuning.charge_time
		"summon":
			_summon()
			step = Step.ACTING
			_timer = 0.4
		_:
			var pattern: BulletPattern = tuning.fan_pattern
			boss.emitter.fire(pattern, boss.direction_to_target())
			step = Step.ACTING
			_timer = pattern.duration() + 0.15
	boss.queue_redraw()


func _go_airborne() -> void:
	step = Step.AIRBORNE
	_airborne_time = 0.0
	_fired_at_apex = false
	boss.charge_hitbox.activate()


func _land() -> void:
	boss.charge_hitbox.deactivate()
	boss.slam_hitbox.activate()
	Fx.shake(0.35)
	if attack == "leap":
		var ground: PatternEmitter = boss.get_node(^"GroundEmitter")
		ground.fire(boss.boss_data().spiral_pattern, Vector2.RIGHT)
	step = Step.RECOVER
	_timer = LAND_ACTIVE + RECOVER_TIME


func _stun() -> void:
	boss.charge_hitbox.deactivate()
	Fx.shake(0.45)
	Fx.float_text(
		boss.get_parent(), boss.global_position + Vector2(0, -30), "Stunned!", Color("ffd23f")
	)
	boss.sprite.modulate = Color(0.7, 0.7, 1.0)
	step = Step.STUNNED
	_timer = STUN_TIME


## Ground spiders next to her, on both sides.
func _summon() -> void:
	var path: String = boss.boss_data().summon_scene
	if path == "":
		return
	var scene: PackedScene = load(path)
	var room: int = maxi(0, boss.boss_data().max_adds - boss.living_adds())
	for i: int in mini(boss.boss_data().summon_count, room):
		var add: Enemy = scene.instantiate()
		add.position = boss.position + Vector2(-10.0 if i % 2 == 0 else 10.0, -6.0)
		boss.get_parent().add_child.call_deferred(add)
	Fx.float_text(
		boss.get_parent(), boss.global_position + Vector2(0, -30), "Brood!", Boss.TELEGRAPH_COLOR
	)


func _end_attack() -> void:
	boss.charge_hitbox.deactivate()
	step = Step.RECOVER
	_timer = RECOVER_TIME


func _cancel_attack() -> void:
	boss.emitter.stop()
	boss.clear_telegraphs()
	boss.slam_hitbox.deactivate()
	boss.charge_hitbox.deactivate()
	boss.sprite.modulate = Color.WHITE
	boss.sprite.scale = SPRITE_SCALE
