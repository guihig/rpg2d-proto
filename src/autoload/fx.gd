extends Node
## Game-feel helpers: hitstop, screen shake, floating text, sparks.
## Cosmetic randomness here uses randf() on purpose: it must not consume
## GameState.rng, or visuals would change loot/combat outcomes.

const TEXT_RISE: float = 14.0
const TEXT_TIME: float = 0.6
const SPARK_COLOR: Color = Color(1.0, 0.95, 0.75)
const SPARK_TIME: float = 0.16

## Unscaled seconds of hitstop left. Counted in frame time (not wall-clock), so
## it stays correct when frames are slow (recording, weak machines).
var _hitstop_left: float = 0.0
var _label_settings: Dictionary[Color, LabelSettings] = {}
# Stacking for texts spawned close together, so they don't overlap.
var _last_text_pos: Vector2 = Vector2.INF
var _last_text_frame: int = -1000
var _text_stack: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if _hitstop_left <= 0.0:
		return
	# delta is scaled by Engine.time_scale; undo that to count real frame time.
	_hitstop_left -= delta / maxf(Engine.time_scale, 0.0001)
	if _hitstop_left <= 0.0:
		_hitstop_left = 0.0
		Engine.time_scale = 1.0


## Briefly slows time so hits feel heavy. Overlapping calls extend, never shorten.
func hitstop(duration: float, time_scale: float = 0.05) -> void:
	if duration <= _hitstop_left:
		return
	_hitstop_left = duration
	Engine.time_scale = time_scale


## Adds trauma to the active camera if it supports it (ShakeCamera).
func shake(trauma: float) -> void:
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera != null and camera.has_method(&"add_trauma"):
		camera.call(&"add_trauma", trauma)


## A tiny flash at a world position (a bullet cut by a swing).
func spark(parent: Node, world_pos: Vector2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var flash: Polygon2D = Polygon2D.new()
	flash.polygon = PackedVector2Array(
		[Vector2(0, -3), Vector2(3, 0), Vector2(0, 3), Vector2(-3, 0)]
	)
	flash.color = SPARK_COLOR
	flash.z_index = 40
	flash.rotation = randf() * TAU
	CaveLighting.unshaded(flash)
	parent.add_child(flash)
	flash.global_position = world_pos
	var tween: Tween = flash.create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector2(2.2, 2.2), SPARK_TIME)
	tween.tween_property(flash, "modulate:a", 0.0, SPARK_TIME)
	tween.chain().tween_callback(flash.queue_free)


## Floating text (damage numbers, pickup names) at a world position.
func float_text(parent: Node, world_pos: Vector2, text: String, color: Color) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var label: Label = Label.new()
	label.text = text
	label.label_settings = _settings_for(color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(64, 12)
	label.z_index = 50
	CaveLighting.unshaded(label)
	var frame: int = Engine.get_physics_frames()
	if frame - _last_text_frame < 12 and world_pos.distance_to(_last_text_pos) < 24.0:
		_text_stack += 1
	else:
		_text_stack = 0
	_last_text_frame = frame
	_last_text_pos = world_pos
	label.position = world_pos + Vector2(-32 + randf_range(-3, 3), -14 - 11 * _text_stack)
	parent.add_child(label)
	var tween: Tween = label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - TEXT_RISE, TEXT_TIME).set_ease(
		Tween.EASE_OUT
	)
	tween.tween_property(label, "modulate:a", 0.0, TEXT_TIME * 0.4).set_delay(TEXT_TIME * 0.6)
	tween.chain().tween_callback(label.queue_free)


func _settings_for(color: Color) -> LabelSettings:
	if not _label_settings.has(color):
		var settings: LabelSettings = LabelSettings.new()
		settings.font_size = 8
		settings.font_color = color
		settings.outline_size = 3
		settings.outline_color = Color(0.08, 0.05, 0.1)
		_label_settings[color] = settings
	return _label_settings[color]
