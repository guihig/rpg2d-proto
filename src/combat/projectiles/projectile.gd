class_name Projectile
extends Hitbox
## Pooled bullet. A Hitbox that flies straight, and returns to its pool when it
## hits a hurtbox, touches a wall (physics layer "world") or runs out of lifetime.

const WORLD_MASK: int = 1

var velocity: Vector2 = Vector2.ZERO
var active: bool = false
var pool: ProjectilePool
var color: Color = Color("ff4f6d")

var _life: float = 0.0
var _pierce_left: int = 0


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
	color = Color("ff4f6d") if p_team == &"enemy" else Color("6fe3ff")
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
	deactivate()


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		recycle()


func _on_body_entered(_body: Node2D) -> void:
	recycle()


func _on_hit(_hurtbox: Hurtbox, _info: DamageInfo) -> void:
	if _pierce_left > 0:
		_pierce_left -= 1
		return
	recycle()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.5, Color(0, 0, 0, 0.6))
	draw_circle(Vector2.ZERO, 2.5, color)
	draw_circle(Vector2.ZERO, 1.0, Color.WHITE)
