class_name GroundHazard
extends Node2D
## A marked circle on the ground (boss attack "hazard"): a warning fills it for
## `delay` seconds, then it strikes. With `lasts` > 0 it stays that long, hurting
## every PULSE seconds and, with `slow` > 0, dragging at the player's feet.
## Made by Boss.drop_hazards(); its look is a sprite from the atlas.

const GROUP: StringName = &"ground_hazards"
const SHEET: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const PULSE: float = 0.8
const STRIKE: float = 0.12
const FADE: float = 0.25
const SLOW_SOURCE: StringName = &"ground_hazard"
## How far above the ground a falling thing starts.
const DROP_HEIGHT: float = 90.0

var radius: float = 24.0
var delay: float = 0.9
var lasts: float = 0.0
var slow: float = 0.0
var damage: int = 5
## Multiplies the whole hit.
var power: float = 1.0
var tint: Color = Boss.TELEGRAPH_COLOR
## Atlas region shown on it (none = only the circle).
var region: Rect2 = Rect2()
## The sprite falls from above during the warning; otherwise it fades in.
var falls: bool = false
var stats: StatsComponent
var source: Node

var _time: float = 0.0
var _pulse: float = 0.0
var _struck: bool = false
var _hitbox: Hitbox
var _sprite: Sprite2D
var _slowed: Player


func _ready() -> void:
	add_to_group(GROUP)
	z_index = -1
	CaveLighting.unshaded(self, false)
	_hitbox = Hitbox.new()
	_hitbox.team = &"enemy"
	_hitbox.base_damage = damage
	_hitbox.power = power
	_hitbox.stats = stats
	_hitbox.source_node = source
	_hitbox.knockback_force = 60.0
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = 8
	_hitbox.monitoring = false
	_hitbox.monitorable = false
	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	_hitbox.add_child(shape)
	add_child(_hitbox)
	if region.has_area():
		_sprite = Sprite2D.new()
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = SHEET
		atlas.region = region
		_sprite.texture = atlas
		_sprite.modulate.a = 0.0
		if falls:
			_sprite.offset = Vector2(0, -region.size.y / 2.0 + 6.0)
			_sprite.z_index = 2
		add_child(_sprite)
	tree_exiting.connect(_release)


## True while standing in it hurts or is about to.
func is_dangerous() -> bool:
	return _time < delay + STRIKE + lasts


func _physics_process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _sprite != null:
		_animate()
	if _time < delay:
		return
	if not _struck:
		_struck = true
		Audio.play_at(&"hazard", global_position)
		_hitbox.activate()
		if falls:
			Fx.shake(0.25)
	var after: float = _time - delay
	if after < STRIKE:
		return
	if after >= STRIKE + lasts:
		_hitbox.deactivate()
		_release()
		if after >= STRIKE + lasts + FADE:
			queue_free()
		return
	_pulse += delta
	if _pulse >= PULSE:
		_pulse = 0.0
		_hitbox.pulse()
	if slow > 0.0:
		_drag()


func _animate() -> void:
	var warned: float = clampf(_time / delay, 0.0, 1.0)
	if falls:
		_sprite.position.y = -DROP_HEIGHT * (1.0 - warned * warned)
		_sprite.modulate.a = minf(1.0, warned * 2.0)
	else:
		_sprite.modulate.a = 0.35 * warned if not _struck else 1.0
	var over: float = _time - delay - STRIKE - lasts
	if over > 0.0:
		_sprite.modulate.a = clampf(1.0 - over / FADE, 0.0, 1.0)


## Slows the player while they stand in it.
func _drag() -> void:
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null:
		return
	var inside: bool = player.global_position.distance_to(global_position) < radius
	if inside and _slowed == null:
		_slowed = player
		# One slow at a time, however many webs overlap.
		player.stats.remove_modifiers_from(SLOW_SOURCE)
		player.stats.add_modifier(StatModifier.create(&"move_speed", 0.0, -slow, SLOW_SOURCE))
	elif not inside:
		_release()


func _release() -> void:
	if _slowed != null and is_instance_valid(_slowed):
		_slowed.stats.remove_modifiers_from(SLOW_SOURCE)
	_slowed = null


func _draw() -> void:
	if not is_dangerous():
		return
	var filled: float = clampf(_time / delay, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius, Color(tint, 0.12))
	draw_circle(Vector2.ZERO, radius * filled, Color(tint, 0.2))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(tint, 0.8), 1.0)
