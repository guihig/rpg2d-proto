class_name Projectile
extends Hitbox
## Pooled bullet. A Hitbox that flies straight (a hero's wand bolts bend a little),
## and returns to its pool when it hits a hurtbox, touches a wall (physics layer
## "world") or runs out of lifetime. ProjectileLooks says how it looks and what it is.

const WORLD_MASK: int = 1
const SHEET: Texture2D = preload(ProjectileLooks.PATH)
## A thing in the air throws a shadow this far below it.
const HEIGHT: float = 7.0
const SHADOW: Color = Color(0.0, 0.0, 0.0, 0.28)
const FLICKER: float = 0.09
## Homing bullets look for foes this near and this far off their way.
const SEEK_RANGE: float = 70.0
const SEEK_ARC: float = 0.9
const SEEK_EVERY: float = 0.08
const STURDY_RING: Color = Color(0.08, 0.02, 0.1, 0.85)

var velocity: Vector2 = Vector2.ZERO
var active: bool = false
var pool: ProjectilePool
var look: StringName = ProjectileLooks.FALLBACK
## Radians per second it turns toward the closest foe ahead.
var homing: float = 0.0
## Flight shaped by a boss pattern (BulletPattern "Flight"): speed change per
## second within min..max, a turn toward `chase` after `turn_left` seconds, a
## ring of `burst_count` when its life runs out.
var accel: float = 0.0
var min_speed: float = 0.0
var max_speed: float = INF
var turn_left: float = -1.0
var turn_speed: float = 0.0
var chase: Node2D
var burst_count: int = 0
var burst_speed: float = 0.0
## Swings don't cut it (ProjectilePool.cut).
var sturdy: bool = false

var _life: float = 0.0
var _pierce_left: int = 0
var _age: float = 0.0
var _frame: int = 0
var _seek_left: float = 0.0
var _prey: Node2D
## Where it is going even while standing still.
var _heading: Vector2 = Vector2.RIGHT


func _ready() -> void:
	super._ready()
	CaveLighting.unshaded(self)  # bullets always read, even in the dark
	body_entered.connect(_on_body_entered)
	hit.connect(_on_hit)
	hit_once_per_target = true


func launch(
	pos: Vector2,
	p_velocity: Vector2,
	p_team: StringName,
	damage: int,
	hurtbox_mask: int,
	lifetime: float
) -> void:
	global_position = pos
	velocity = p_velocity
	team = p_team
	base_damage = damage
	power = 1.0
	collision_mask = hurtbox_mask | WORLD_MASK
	look = ProjectileLooks.FALLBACK
	damage_type = DamageCalc.MAGIC
	knockback_force = 60.0
	homing = 0.0
	accel = 0.0
	min_speed = 0.0
	max_speed = INF
	turn_left = -1.0
	chase = null
	burst_count = 0
	sturdy = false
	armor_share = 1.0
	_heading = p_velocity.normalized() if p_velocity != Vector2.ZERO else Vector2.RIGHT
	_age = 0.0
	_frame = 0
	_seek_left = 0.0
	_prey = null
	_life = lifetime
	_pierce_left = 0
	source_node = null
	stats = null
	attack_stat = &"attack"
	skill = &""
	bonuses = null
	active = true
	visible = true
	set_physics_process(true)
	activate()
	queue_redraw()


## Who fired it and how it scales. Call right after launch().
func configure_source(
	p_source: Node,
	p_stats: StatsComponent,
	p_attack_stat: StringName,
	p_skill: StringName,
	p_pierce: int
) -> void:
	source_node = p_source
	stats = p_stats
	attack_stat = p_attack_stat
	skill = p_skill
	_pierce_left = p_pierce


## Takes the pattern's look, and with it what kind of hit this is.
func dress(pattern: BulletPattern) -> void:
	look = pattern.look if ProjectileLooks.has(pattern.look) else ProjectileLooks.FALLBACK
	damage_type = DamageCalc.MAGIC if ProjectileLooks.is_magic(look) else DamageCalc.PHYSICAL
	knockback_force = pattern.knockback
	homing = deg_to_rad(pattern.homing)
	sturdy = pattern.sturdy
	queue_redraw()


## Takes the pattern's flight: speed change, a turn toward `target`, a burst.
func shape_flight(pattern: BulletPattern, target: Node2D) -> void:
	accel = pattern.accel
	min_speed = pattern.min_speed
	max_speed = pattern.max_speed
	turn_left = pattern.retarget_after if pattern.retarget_after > 0.0 else -1.0
	turn_speed = pattern.retarget_speed
	chase = target
	burst_count = pattern.burst_count
	burst_speed = pattern.burst_speed


## Returns the projectile to the pool. Safe to call more than once.
func recycle() -> void:
	if not active:
		return
	park()
	if pool != null:
		pool.release(self)


## Inactive state: invisible, not moving, not monitoring.
func park() -> void:
	active = false
	visible = false
	velocity = Vector2.ZERO
	set_physics_process(false)
	stats = null
	source_node = null
	bonuses = null
	chase = null
	deactivate()


func _physics_process(delta: float) -> void:
	if homing > 0.0:
		_bend(delta)
	if accel != 0.0 or turn_left >= 0.0:
		_steer(delta)
	position += velocity * delta
	_life -= delta
	_age += delta
	var frame: int = int(_age / FLICKER) % ProjectileLooks.FRAMES
	if frame != _frame and damage_type == DamageCalc.MAGIC:
		_frame = frame
		queue_redraw()
	if _life <= 0.0:
		_leave_mark(false)
		if burst_count > 0:
			_burst()
		recycle()


func _steer(delta: float) -> void:
	if velocity != Vector2.ZERO:
		_heading = velocity.normalized()
	var speed: float = clampf(velocity.length() + accel * delta, min_speed, max_speed)
	if turn_left >= 0.0:
		turn_left -= delta
		if turn_left < 0.0:
			if is_instance_valid(chase) and chase.global_position != global_position:
				_heading = (chase.global_position - global_position).normalized()
			speed = turn_speed
			accel = 0.0
			queue_redraw()
	velocity = _heading * speed


## Its life ran out: it breaks into a ring of the same shot.
func _burst() -> void:
	if pool == null:
		return
	var start: float = _heading.angle() + PI / burst_count
	for i: int in burst_count:
		var dir: Vector2 = Vector2.from_angle(start + TAU * i / burst_count)
		var shard: Projectile = pool.spawn(
			global_position, dir * burst_speed, team, base_damage, collision_mask, 2.4
		)
		if shard == null:
			return
		shard.power = power
		shard.look = look
		shard.damage_type = damage_type
		shard.knockback_force = knockback_force
		shard.sturdy = sturdy
		shard.armor_share = armor_share
		shard.configure_source(source_node, stats, attack_stat, skill, 0)


func _bend(delta: float) -> void:
	_seek_left -= delta
	if _seek_left <= 0.0:
		_seek_left = SEEK_EVERY
		_prey = _closest_ahead()
	if not is_instance_valid(_prey):
		return
	var off: float = velocity.angle_to(_prey.global_position - global_position)
	velocity = velocity.rotated(clampf(off, -homing * delta, homing * delta))
	queue_redraw()


func _closest_ahead() -> Node2D:
	var best: Node2D = null
	var best_distance: float = SEEK_RANGE
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy == null or enemy.health.is_dead() or _already_hit.has(enemy.hurtbox):
			continue
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length() < best_distance and absf(velocity.angle_to(offset)) < SEEK_ARC:
			best = enemy
			best_distance = offset.length()
	return best


func _on_body_entered(_body: Node2D) -> void:
	if active:
		_leave_mark(false)
		if team == &"player":
			Audio.play_at(
				&"magic_fizz" if damage_type == DamageCalc.MAGIC else &"arrow_stick",
				global_position
			)
	recycle()


func _on_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	_leave_mark(true)
	if _pierce_left > 0:
		_pierce_left -= 1
		return
	recycle()


## A spell bursts; a thing breaks on a body, and sticks in anything else.
func _leave_mark(on_body: bool) -> void:
	var kind: ShotMark.Kind = ShotMark.Kind.BURST
	if damage_type != DamageCalc.MAGIC:
		kind = ShotMark.Kind.SPLINTERS if on_body else ShotMark.Kind.STUCK
	if pool != null:
		ShotMark.leave(
			pool.get_parent(), global_position, kind, look, velocity.angle(), team == &"enemy"
		)


func _draw() -> void:
	var cell: Vector2 = Vector2.ONE * ProjectileLooks.CELL
	var region: Rect2 = ProjectileLooks.region(look, velocity.angle(), _frame, team == &"enemy")
	if damage_type == DamageCalc.MAGIC:
		var glow: Color = ProjectileLooks.bright(look)
		draw_circle(Vector2.ZERO, 9.0, Color(glow, 0.1))
		draw_circle(Vector2.ZERO, 6.0, Color(glow, 0.16))
	else:
		draw_texture_rect_region(
			SHEET, Rect2(-cell / 2.0 + Vector2(0, HEIGHT), cell), region, SHADOW
		)
	draw_texture_rect_region(SHEET, Rect2(-cell / 2.0, cell), region)
	if sturdy:
		draw_arc(Vector2.ZERO, 5.5, 0.0, TAU, 16, STURDY_RING, 1.5)
