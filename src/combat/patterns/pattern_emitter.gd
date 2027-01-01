class_name PatternEmitter
extends Node2D
## Fires BulletPatterns through the level's ProjectilePool. Waves are ticked in
## _physics_process (no awaits), so freeing the owner mid-pattern is safe.

signal finished

@export var team: StringName = &"enemy"
## Physics layer bits of the hurtboxes this emitter's bullets can hit.
## Default 8 = layer 4 "player_hurtbox".
@export_flags_2d_physics var hurtbox_mask: int = 8
## Optional: shooter's stats; bullets then add `attack_stat` and can crit.
@export var stats: StatsComponent
@export var attack_stat: StringName = &"attack"
## Skill credited with bullet hits (e.g. &"ranged", &"magic").
@export var skill: StringName = &""
## Who gets credit for hits (default: the scene owner). Set it for emitters
## built in code, which have no owner (Echo bursts, minions).
var source: Node
## What the shooter's talents change about the hits (null = nothing).
var bonuses: HitBonuses
## Who the shots are for: waves that aim again and bullets that turn look here.
var target: Node2D
## Share of the target's armor its shots meet (a boss's: BossData.armor_share).
var armor_share: float = 1.0

var _pattern: BulletPattern
var _aim: Vector2 = Vector2.RIGHT
var _wave: int = 0
var _wave_timer: float = 0.0


func is_firing() -> bool:
	return _pattern != null


func fire(pattern: BulletPattern, aim: Vector2) -> void:
	_pattern = pattern
	_aim = aim if aim != Vector2.ZERO else Vector2.RIGHT
	_wave = 0
	_wave_timer = 0.0


func stop() -> void:
	_pattern = null


func _physics_process(delta: float) -> void:
	if _pattern == null:
		return
	_wave_timer -= delta
	if _wave_timer > 0.0:
		return
	if _pattern.aim_each_wave and _wave > 0 and is_instance_valid(target):
		var toward: Vector2 = target.global_position - global_position
		if toward != Vector2.ZERO:
			_aim = toward.normalized()
	_emit_wave()
	_wave += 1
	if _wave >= _pattern.waves:
		_pattern = null
		finished.emit()
	else:
		_wave_timer = _pattern.wave_delay


func _emit_wave() -> void:
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	if pool == null:
		push_warning("PatternEmitter: no ProjectilePool in the scene")
		return
	if team == &"enemy":  # the hero's shots sound like the class (Attack)
		var magic: bool = ProjectileLooks.is_magic(_pattern.look)
		Audio.play_at(&"enemy_magic" if magic else &"enemy_shot", global_position)
	var lifetime: float = _pattern.lifetime
	var pierce: int = _pattern.pierce
	if bonuses != null:
		lifetime *= 1.0 + bonuses.reach
		pierce += bonuses.pierce
	var speeds: PackedFloat32Array = _pattern.speeds()
	for dir: Vector2 in _pattern.directions(_aim, _wave):
		for speed: float in speeds:
			_launch(pool, dir * speed, lifetime, pierce)


func _launch(pool: ProjectilePool, velocity: Vector2, lifetime: float, pierce: int) -> void:
	var projectile: Projectile = pool.spawn(
		global_position, velocity, team, _pattern.damage, hurtbox_mask, lifetime
	)
	if projectile == null:
		return
	projectile.power = _pattern.power
	projectile.dress(_pattern)
	projectile.configure_source(
		source if source != null else owner, stats, attack_stat, skill, pierce
	)
	projectile.bonuses = bonuses
	projectile.armor_share = armor_share
	if _pattern.shapes_flight():
		projectile.shape_flight(_pattern, target)
