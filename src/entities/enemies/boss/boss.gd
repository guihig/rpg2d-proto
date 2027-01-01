class_name Boss
extends Enemy
## A multi-phase boss. Never staggers; crossing a phase threshold triggers a
## roar (invulnerable, clears bullets). The AI lives in the Fight state; this
## script holds phase tracking, telegraph drawing and attack helpers.

signal awakened
signal phase_changed(phase: int)

const BOSS_GROUP: StringName = &"boss"
const TELEGRAPH_COLOR: Color = Color(1.0, 0.25, 0.2)
## How high a leap goes, in pixels.
const LEAP_HEIGHT: float = 34.0

var awake: bool = false
## Waits, unhurt, until its BossLair lets it fight.
var held: bool = false:
	set(value):
		held = value
		hurtbox.invulnerable = value
## Where it may stand (a blink stays inside; empty = anywhere).
var arena: Rect2 = Rect2()
var phase: int = 0
## Telegraphs drawn under the sprite (0..1 progress; < 0 = hidden).
var slam_telegraph: float = -1.0
var charge_telegraph: float = -1.0
var charge_direction: Vector2 = Vector2.RIGHT
## A leap: where it lands (global) and the mark there (0..1; < 0 = none).
var leap_to: Vector2 = Vector2.ZERO
var leap_telegraph: float = -1.0
var _leap_from: Vector2 = Vector2.ZERO

@onready var stats: StatsComponent = $Stats
@onready var emitter: PatternEmitter = $Emitter
@onready var slam_hitbox: Hitbox = $SlamHitbox
@onready var charge_hitbox: Hitbox = $ChargeHitbox


func _ready() -> void:
	add_to_group(BOSS_GROUP)
	super._ready()
	# Telegraphs (drawn here) stay readable in the dark; the body is lit normally.
	CaveLighting.unshaded(self, false)
	var boss_data: BossData = data as BossData
	(slam_hitbox.get_node(^"Shape").shape as CircleShape2D).radius = boss_data.slam_radius
	slam_hitbox.base_damage = boss_data.slam_damage
	charge_hitbox.base_damage = boss_data.charge_damage
	for hitbox: Hitbox in [slam_hitbox, charge_hitbox]:
		hitbox.armor_share = boss_data.armor_share
	emitter.armor_share = boss_data.armor_share


func boss_data() -> BossData:
	return data as BossData


func health_ratio() -> float:
	return float(health.current) / float(maxi(1, health.max_health))


func wake() -> void:
	if awake or held:
		return
	awake = true
	if is_locked_out():
		var drop: LootDropComponent = get_node_or_null(^"LootDrop")
		if drop != null:
			drop.loot_table = null
			drop.gold_range = Vector2i.ZERO
		var minutes: int = ceili(GameState.ensure_character().clock.time_to_reset() / 60.0)
		Fx.float_text(
			get_parent(),
			global_position + Vector2(0, -40),
			"Locked: no spoils until tomorrow (%d min)" % minutes,
			Color("94b0c2")
		)
	awakened.emit()


## True when this raid boss's loot was already taken today.
func is_locked_out() -> bool:
	var id: StringName = boss_data().lockout_id
	return id != &"" and GameState.ensure_character().clock.is_locked(id)


func enter_phase(new_phase: int) -> void:
	phase = new_phase
	stats.remove_modifiers_from(&"enrage")
	var bonus: float = boss_data().phase_speed_bonus[clampi(
		phase, 0, boss_data().phase_speed_bonus.size() - 1
	)]
	if bonus > 0.0:
		stats.add_modifier(StatModifier.create(&"move_speed", 0.0, bonus, &"enrage"))
	phase_changed.emit(phase)


## Adds alive in the same parent (summons count against max_adds).
func living_adds() -> int:
	var count: int = 0
	for node: Node in get_parent().get_children():
		var other: Enemy = node as Enemy
		if other != null and other != self and not other.health.is_dead():
			count += 1
	return count


## `extra` more than its data says (a cast that got through).
func summon(extra: int = 0) -> void:
	var path: String = boss_data().summon_scene
	if path == "":
		return
	var scene: PackedScene = load(path)
	var room: int = maxi(0, boss_data().max_adds - living_adds())
	var wanted: int = boss_data().summon_count + extra
	for i: int in mini(wanted, room):
		var add: Enemy = scene.instantiate()
		var angle: float = TAU * float(i) / float(wanted) + randf() * 0.5
		add.position = position + Vector2.from_angle(angle) * 26.0
		get_parent().add_child.call_deferred(add)
	Fx.float_text(get_parent(), global_position + Vector2(0, -30), "Rise!", TELEGRAPH_COLOR)


## The "hazard" attack: marks circles on the ground, the first one under the
## player and the others around them. A `spell` that got through makes it worse.
func drop_hazards(spell: SpellData = null) -> void:
	if target == null:
		return
	var tuning: BossData = boss_data()
	var rng: RandomNumberGenerator = GameState.rng
	var count: int = tuning.hazard_count + (spell.extra if spell != null else 0)
	for i: int in count:
		var offset: Vector2 = Vector2.ZERO
		if i > 0:
			var angle: float = TAU * i / maxf(count - 1.0, 1.0) + rng.randf()
			offset = Vector2.from_angle(angle) * tuning.hazard_spread * rng.randf_range(0.6, 1.0)
		var hazard: GroundHazard = GroundHazard.new()
		hazard.radius = tuning.hazard_radius
		hazard.delay = tuning.hazard_delay + 0.12 * i
		hazard.lasts = tuning.hazard_lasts
		hazard.slow = tuning.hazard_slow
		hazard.damage = tuning.hazard_damage
		hazard.power = spell.power if spell != null else 1.0
		hazard.tint = tuning.hazard_tint
		hazard.region = tuning.hazard_region
		hazard.falls = tuning.hazard_falls
		hazard.stats = stats
		hazard.source = self
		hazard.position = (get_parent() as Node2D).to_local(
			_inside_arena(target.global_position + offset, 8.0)
		)
		get_parent().add_child.call_deferred(hazard)


## Marks where a leap will land: where the player stands now.
func aim_leap() -> void:
	var at: Vector2 = target.global_position if target != null else global_position
	leap_to = _inside_arena(at, 20.0)
	_leap_from = global_position
	leap_telegraph = 0.0


## Moves along the leap (`progress` 0..1), high in the middle.
func fly_leap(progress: float) -> void:
	global_position = _leap_from.lerp(leap_to, progress)
	sprite.position.y = -LEAP_HEIGHT * sin(PI * progress)
	reset_physics_interpolation()


## Down: the slam where it lands, and its landing shots.
func land_leap() -> void:
	global_position = leap_to
	sprite.position.y = 0.0
	leap_telegraph = -1.0
	slam_hitbox.activate()
	Audio.play_at(&"boss_slam", global_position)
	Fx.shake(0.45)
	var shots: BulletPattern = boss_data().pattern_for(&"leap")
	if shots != null:
		emitter.fire(shots, direction_to_target())
	queue_redraw()


## The "blink" attack: gone, and back at another side of the player.
func blink() -> void:
	if target == null:
		return
	var rng: RandomNumberGenerator = GameState.rng
	var best: Vector2 = global_position
	var best_gap: float = -1.0
	for i: int in 6:
		var step: Vector2 = Vector2.from_angle(rng.randf() * TAU) * boss_data().blink_distance
		var spot: Vector2 = _inside_arena(target.global_position + step, 28.0)
		# The farthest from the player: not cut short by a wall.
		var gap: float = spot.distance_to(target.global_position)
		if gap > best_gap:
			best = spot
			best_gap = gap
	global_position = best
	Audio.play_at(&"boss_blink", best)
	reset_physics_interpolation()
	sprite.modulate.a = 0.0
	create_tween().tween_property(sprite, ^"modulate:a", 1.0, 0.25)


func _inside_arena(at: Vector2, margin: float) -> Vector2:
	if not arena.has_area():
		return at
	var inner: Rect2 = arena.grow(-margin)
	return at.clamp(inner.position, inner.end)


func _process(_delta: float) -> void:
	if slam_telegraph >= 0.0 or charge_telegraph >= 0.0 or leap_telegraph >= 0.0:
		queue_redraw()


func clear_telegraphs() -> void:
	slam_telegraph = -1.0
	charge_telegraph = -1.0
	leap_telegraph = -1.0
	sprite.position.y = 0.0
	queue_redraw()


func _draw() -> void:
	if leap_telegraph >= 0.0:
		var spot: Vector2 = to_local(leap_to)
		var reach: float = boss_data().slam_radius
		draw_circle(spot, reach, Color(TELEGRAPH_COLOR, 0.12))
		draw_circle(spot, reach * minf(leap_telegraph, 1.0), Color(TELEGRAPH_COLOR, 0.25))
		draw_arc(spot, reach, 0.0, TAU, 48, Color(TELEGRAPH_COLOR, 0.8), 1.0)
	if slam_telegraph >= 0.0:
		var radius: float = boss_data().slam_radius
		draw_circle(Vector2.ZERO, radius, Color(TELEGRAPH_COLOR, 0.12))
		draw_circle(Vector2.ZERO, radius * slam_telegraph, Color(TELEGRAPH_COLOR, 0.25))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(TELEGRAPH_COLOR, 0.8), 1.0)
	if charge_telegraph >= 0.0:
		var length: float = boss_data().charge_speed * boss_data().charge_time
		var side: Vector2 = charge_direction.orthogonal() * 9.0
		var tip: Vector2 = charge_direction * length * charge_telegraph
		draw_colored_polygon(
			PackedVector2Array([side, -side, -side + tip, side + tip]), Color(TELEGRAPH_COLOR, 0.25)
		)
		draw_line(Vector2.ZERO, charge_direction * length, Color(TELEGRAPH_COLOR, 0.7), 1.0)


func _on_hurt(info: DamageInfo) -> void:
	# Bosses don't stagger; the Fight state watches HP for phase changes.
	info.skill_xp_scale = data.skill_xp_scale
	EventBus.enemy_damaged.emit(info)
	if not awake:
		wake()


func _on_interrupted() -> void:
	Fx.shake(0.35)
	state_machine.current.call(&"stagger")


func can_be_stunned() -> bool:
	return false


func _on_stunned(seconds: float) -> void:
	state_machine.current.call(&"stagger", seconds)


func _on_died() -> void:
	caster.stop()
	clear_telegraphs()
	emitter.stop()
	slam_hitbox.deactivate()
	charge_hitbox.deactivate()
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	if pool != null:
		pool.clear()
	get_tree().call_group(GroundHazard.GROUP, &"queue_free")
	Fx.shake(0.8)
	Fx.hitstop(0.25)
	Fx.float_text(
		get_parent(),
		global_position + Vector2(0, -34),
		"%s falls!" % boss_data().title,
		Color("ffd23f")
	)
	if boss_data().lockout_id != &"" and not is_locked_out():
		GameState.ensure_character().clock.lock(boss_data().lockout_id)
	super._on_died()
