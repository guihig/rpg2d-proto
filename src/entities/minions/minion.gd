class_name Minion
extends Node2D
## A Summoner's bound spirit: orbits its player, shoots the nearest enemy in
## range with `pattern` (scaled by the player's stats, credited to the player)
## and fades after `lifetime`. Can't be hurt.

const GROUP: StringName = &"minions"
const FIRE_INTERVAL: float = 0.85
const RANGE: float = 130.0
const ORBIT_RADIUS: float = 20.0
const ORBIT_SPEED: float = 1.6
const FOLLOW_RATE: float = 8.0

var player: Player
var pattern: BulletPattern
var lifetime: float = 15.0
var texture: Texture2D
var orbit_offset: float = 0.0
var _time: float = 0.0
var _fire_timer: float = 0.3
var _sprite: Sprite2D
var _emitter: PatternEmitter


func _ready() -> void:
	add_to_group(GROUP)
	z_index = 1
	_sprite = Sprite2D.new()
	_sprite.texture = texture
	if texture != null and texture.get_width() > texture.get_height():
		# A strip of frames side by side (e.g. the summoner's flickering spirit).
		_sprite.hframes = texture.get_width() / texture.get_height()
		var frames: FrameAnimator = FrameAnimator.new()
		frames.sprite = _sprite
		frames.count = _sprite.hframes
		frames.fps = 5.0
		add_child(frames)
	_sprite.modulate = Color(0.85, 0.75, 1.0, 0.85)
	add_child(_sprite)
	_emitter = PatternEmitter.new()
	_emitter.team = &"player"
	_emitter.hurtbox_mask = 16
	_emitter.stats = player.stats
	_emitter.attack_stat = player.character.class_data.attack_stat
	_emitter.skill = player.character.class_data.main_skill
	_emitter.source = player
	add_child(_emitter)


func time_left() -> float:
	return lifetime - _time


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.health.is_dead():
		queue_free()
		return
	_time += delta
	if _time >= lifetime:
		queue_free()
		return
	var angle: float = orbit_offset + _time * ORBIT_SPEED
	var target: Vector2 = player.global_position + Vector2.from_angle(angle) * ORBIT_RADIUS
	global_position = global_position.lerp(target, 1.0 - exp(-FOLLOW_RATE * delta))
	_sprite.position.y = roundf(sin(_time * 4.0) * 1.5)
	# Blink when about to fade.
	_sprite.visible = time_left() > 2.0 or fmod(_time, 0.2) < 0.13
	_fire_timer -= delta
	if _fire_timer <= 0.0 and pattern != null:
		var enemy: Node2D = _nearest_enemy()
		if enemy != null:
			_emitter.fire(pattern, enemy.global_position - global_position)
			_fire_timer = FIRE_INTERVAL


func _nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_distance: float = RANGE
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP):
		var enemy: Enemy = node as Enemy
		if enemy == null or enemy.health.is_dead():
			continue
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best
