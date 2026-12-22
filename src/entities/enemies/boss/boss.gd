class_name Boss
extends Enemy
## A multi-phase boss. Never staggers; crossing a phase threshold triggers a
## roar (invulnerable, clears bullets). The AI lives in the Fight state; this
## script holds phase tracking, telegraph drawing and attack helpers.

signal awakened
signal phase_changed(phase: int)

const BOSS_GROUP: StringName = &"boss"
const TELEGRAPH_COLOR: Color = Color(1.0, 0.25, 0.2)

var awake: bool = false
var phase: int = 0
## Telegraphs drawn under the sprite (0..1 progress; < 0 = hidden).
var slam_telegraph: float = -1.0
var charge_telegraph: float = -1.0
var charge_direction: Vector2 = Vector2.RIGHT

@onready var stats: StatsComponent = $Stats
@onready var emitter: PatternEmitter = $Emitter
@onready var slam_hitbox: Hitbox = $SlamHitbox
@onready var charge_hitbox: Hitbox = $ChargeHitbox


func _ready() -> void:
	super._ready()
	add_to_group(BOSS_GROUP)
	# Telegraphs (drawn here) stay readable in the dark; the body is lit normally.
	CaveLighting.unshaded(self, false)
	var boss_data: BossData = data as BossData
	(slam_hitbox.get_node(^"Shape").shape as CircleShape2D).radius = boss_data.slam_radius
	slam_hitbox.base_damage = boss_data.slam_damage
	charge_hitbox.base_damage = boss_data.charge_damage


func boss_data() -> BossData:
	return data as BossData


func health_ratio() -> float:
	return float(health.current) / float(maxi(1, health.max_health))


func wake() -> void:
	if awake:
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


func summon() -> void:
	var path: String = boss_data().summon_scene
	if path == "":
		return
	var scene: PackedScene = load(path)
	var room: int = maxi(0, boss_data().max_adds - living_adds())
	for i: int in mini(boss_data().summon_count, room):
		var add: Enemy = scene.instantiate()
		var angle: float = TAU * float(i) / float(boss_data().summon_count) + randf() * 0.5
		add.position = position + Vector2.from_angle(angle) * 26.0
		get_parent().add_child.call_deferred(add)
	Fx.float_text(get_parent(), global_position + Vector2(0, -30), "Rise!", TELEGRAPH_COLOR)


func _process(_delta: float) -> void:
	if slam_telegraph >= 0.0 or charge_telegraph >= 0.0:
		queue_redraw()


func clear_telegraphs() -> void:
	slam_telegraph = -1.0
	charge_telegraph = -1.0
	queue_redraw()


func _draw() -> void:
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
	EventBus.enemy_damaged.emit(info)
	if not awake:
		wake()


func _on_died() -> void:
	clear_telegraphs()
	emitter.stop()
	slam_hitbox.deactivate()
	charge_hitbox.deactivate()
	var pool: ProjectilePool = ProjectilePool.find(get_tree())
	if pool != null:
		pool.clear()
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
