class_name Companion
extends CharacterBody2D
## A living ally that does its class's interrupting (ClassInterrupt): the Ranger's
## Hound and the Druid's Treant. It follows the player and fights a little.
## An enemy it hits turns on it for `taunt_time` (Enemy.taunt; not bosses); their swings,
## bolts and fire hurt it when it is in the way, and while it is down the class can't
## interrupt. Near a big enemy it draws in front, so it never hides behind one.

## It reached the enemy it was sent at.
signal struck(enemy: Enemy)
signal fell

const GROUP: StringName = &"companions"
const SHEET: Texture2D = preload("res://assets/sprites/companions.png")
## An enemy this wide (body_radius) or more hides what stands just above it.
const BIG: float = 14.0
## Speed at which the walk plays at its normal pace.
const PACE_SPEED: float = 60.0
const WALKING: float = 8.0
const BAR_WIDTH: float = 14.0
const BAR_COLOR: Color = Color("74b84a")
const BAR_EMPTY: Color = Color("5e1a26")
## Unhurt for this long, it starts to heal.
const REST_TIME: float = 4.0
const REST_HEAL: float = 0.08
const FADE_TIME: float = 0.4

var player: Player
var health: HealthComponent
var hurtbox: Hurtbox
var facing: Vector2 = Vector2.DOWN
var max_health: int = 20
## Seconds an enemy it hits goes for it instead of the hero.
var taunt_time: float = 2.0
## The enemy whose cast it is off to break.
var prey: Enemy
var _sprite: Sprite2D
var _frames: FrameAnimator
var _since_hurt: float = 0.0
var _heal_timer: float = 0.0
var _attack_left: float = 0.0


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 0
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	health = HealthComponent.new()
	health.max_health = max_health
	add_child(health)
	hurtbox = Hurtbox.new()
	hurtbox.team = &"player"
	hurtbox.health = health
	hurtbox.invulnerability_time = 0.5
	hurtbox.collision_layer = 8
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	hurtbox.add_child(_box(body_size()))
	add_child(hurtbox)
	add_child(_box(Vector2(6, 6)))
	_sprite = Sprite2D.new()
	_sprite.texture = SHEET
	_sprite.hframes = FrameAnimator.HERO_FRAMES
	_sprite.vframes = EnemySheet.COMPANIONS.size()
	_sprite.offset = Vector2(0, -5)
	add_child(_sprite)
	_frames = FrameAnimator.new()
	_frames.sprite = _sprite
	_frames.row_offset = EnemySheet.COMPANIONS.find(kind()) * FrameAnimator.HERO_FRAMES
	_frames.play_idle()
	add_child(_frames)
	health.died.connect(_on_died)
	health.health_changed.connect(func(_now: int, _full: int) -> void: queue_redraw())
	hurtbox.hurt.connect(_on_hurt)


## Its row in the companion sheet.
func kind() -> StringName:
	return &""


func body_size() -> Vector2:
	return Vector2(12, 12)


## Goes for `enemy` to break its cast; emits `struck` when it gets there.
func send_at(enemy: Enemy) -> void:
	prey = enemy


## Up and free to be sent.
func is_ready_to_strike() -> bool:
	return not health.is_dead() and prey == null


func _physics_process(delta: float) -> void:
	if health.is_dead() or not is_instance_valid(player):
		return
	_attack_left = maxf(0.0, _attack_left - delta)
	_rest(delta)
	if prey != null and (not is_instance_valid(prey) or prey.health.is_dead()):
		prey = null
	velocity = Vector2.ZERO
	if player.health.is_dead():
		prey = null
	elif prey != null:
		_strike(delta)
	else:
		_live(delta)
	if velocity != Vector2.ZERO:
		_look(velocity)
		if prey == null:
			move_and_slide()
		else:
			position += velocity * delta  # leaps over whatever is in between
	if velocity.length() > WALKING:
		_frames.play_walk(clampf(velocity.length() / PACE_SPEED, 0.6, 1.8))
	else:
		_frames.play_idle()
	z_index = 1 if _behind_big_enemy() else 0


## True when it stands just above a big enemy, inside its picture (y-sorting would draw it
## behind).
func _behind_big_enemy() -> bool:
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		var wide: float = enemy.body_radius()
		if wide < BIG or enemy.health.is_dead():
			continue
		var gap: Vector2 = enemy.global_position - global_position
		if absf(gap.x) < wide + 6.0 and gap.y > 0.0 and gap.y < wide * 2.5:
			return true
	return false


## Every frame while it is on its way to `prey`.
func _strike(_delta: float) -> void:
	pass


## Every frame otherwise: follow the player, fight.
func _live(_delta: float) -> void:
	pass


func _look(direction: Vector2) -> void:
	facing = direction.normalized()
	_frames.face(facing)


## Hits `enemy` for the hero's attack stat × `power`, credited to the hero.
func _hit(enemy: Enemy, power: float) -> void:
	var class_data: ClassData = player.character.class_data
	var amount: float = player.stats.get_stat(class_data.attack_stat) * power
	var info: DamageInfo = DamageInfo.create(maxi(1, roundi(amount)), &"player")
	info.source = player
	info.skill = class_data.main_skill
	enemy.hurtbox.receive(info)
	enemy.taunt(self, taunt_time)


## The enemy nearest to it among those within `reach` px of `from`.
func _nearest_enemy(from: Vector2, reach: float) -> Enemy:
	var best: Enemy = null
	var best_gap: float = INF
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy.health.is_dead() or enemy.hurtbox.invulnerable:
			continue
		if from.distance_to(enemy.global_position) > reach + enemy.body_radius():
			continue
		var gap: float = global_position.distance_to(enemy.global_position)
		if gap < best_gap:
			best = enemy
			best_gap = gap
	return best


## Turns up beside the player (left behind, or stuck behind a wall).
func _rejoin() -> void:
	global_position = player.global_position + Vector2(0, 4)
	reset_physics_interpolation()
	_sprite.modulate.a = 0.0
	create_tween().tween_property(_sprite, ^"modulate:a", 1.0, 0.3)


func _rest(delta: float) -> void:
	_since_hurt += delta
	if _since_hurt < REST_TIME or health.current >= health.max_health:
		return
	_heal_timer += delta
	if _heal_timer >= 1.0:
		_heal_timer = 0.0
		health.heal(maxi(1, roundi(health.max_health * REST_HEAL)))


func _on_hurt(_info: DamageInfo) -> void:
	_since_hurt = 0.0
	if health.is_dead():
		return
	_sprite.modulate = Color(1.0, 0.45, 0.45)
	create_tween().tween_property(_sprite, ^"modulate", Color.WHITE, 0.2)


func _on_died() -> void:
	prey = null
	_frames.play_hurt(FADE_TIME)
	fell.emit()
	leave()


## Fades away.
func leave() -> void:
	remove_from_group(GROUP)
	hurtbox.set_deferred(&"monitorable", false)
	set_physics_process(false)
	var tween: Tween = create_tween()
	tween.tween_property(self, ^"modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(queue_free)


## A small life bar, so you can see your interrupt is in danger.
func _draw() -> void:
	var top: float = EnemySheet.COMPANION_TOPS[EnemySheet.COMPANIONS.find(kind())] - 24.0
	var bar: Rect2 = Rect2(-BAR_WIDTH / 2.0, top, BAR_WIDTH, 2)
	draw_rect(bar.grow(1), PixelText.INK)
	draw_rect(bar, BAR_EMPTY)
	var share: float = float(health.current) / float(maxi(1, health.max_health))
	draw_rect(Rect2(bar.position, Vector2(roundf(BAR_WIDTH * share), 2)), BAR_COLOR)


static func _box(size: Vector2) -> CollisionShape2D:
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	return shape
