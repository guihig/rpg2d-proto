class_name Minimap
extends CanvasLayer
## The corner minimap in the open world (open world phase 8): the world map
## picture (1 px per cell) around you at MAP_SCALE, with discovered waystones,
## rest spots, herbs you can pick and enemies near you. The Overworld adds it.

const MAP_PATH: String = "res://assets/sprites/world_map.png"
const SIZE: Vector2 = Vector2(76, 56)
## Screen px per map cell.
const MAP_SCALE: float = 2.0
## Bottom-right, above the key hints.
const POS: Vector2 = Vector2(480 - 6 - 76, 256 - 4 - 56)
const PLAYER_COLOR: Color = Color.WHITE
const ENEMY_COLOR: Color = Color("ff5a4a")
const STONE_COLOR: Color = Color(0.45, 1.0, 0.9)
const REST_COLOR: Color = Color("ffb347")
const HERB_COLOR: Color = Color("b8e07a")

## The world's top-left cell (where the picture starts).
var map_origin: Vector2i = Vector2i.ZERO
var _texture: Texture2D
var _canvas: Control
var _time: float = 0.0


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_texture = load(MAP_PATH) if ResourceLoader.exists(MAP_PATH) else null
	_canvas = Control.new()
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_map)
	add_child(_canvas)


## Hidden while a menu or dialogue has the game paused.
func _process(delta: float) -> void:
	_time += delta
	_canvas.visible = not get_tree().paused
	_canvas.queue_redraw()


## Where world position `at` lands on the screen (may be outside the frame).
func to_screen(at: Vector2, center: Vector2) -> Vector2:
	return POS + SIZE / 2.0 + (at - center) / 16.0 * MAP_SCALE


func _draw_map() -> void:
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	if player == null:
		return
	var center: Vector2 = player.global_position
	var frame: Rect2 = Rect2(POS, SIZE)
	_canvas.draw_rect(frame.grow(2), Color(0.05, 0.03, 0.08, 0.85))
	_canvas.draw_rect(frame, Color(0.02, 0.02, 0.03))
	if _texture != null:
		var view: Vector2 = SIZE / MAP_SCALE
		var src: Rect2 = Rect2(center / 16.0 - Vector2(map_origin) - view / 2.0, view)
		var inside: Rect2 = src.intersection(Rect2(Vector2.ZERO, _texture.get_size()))
		if inside.has_area():
			var dest: Rect2 = Rect2(
				POS + (inside.position - src.position) * MAP_SCALE, inside.size * MAP_SCALE
			)
			_canvas.draw_texture_rect_region(_texture, dest, inside)
	_dots(&"gather_nodes", center, frame, HERB_COLOR, 1.0, _can_pick)
	_dots(&"rest_spots", center, frame, REST_COLOR, 1.5, Callable())
	_dots(&"waystones", center, frame, STONE_COLOR, 1.5, _discovered)
	_dots(Enemy.GROUP, center, frame, ENEMY_COLOR, 1.0, _alive)
	var blink: float = 0.6 + 0.4 * sin(_time * 6.0)
	_canvas.draw_rect(
		Rect2(POS + SIZE / 2.0 - Vector2(1.5, 1.5), Vector2(3, 3)), PLAYER_COLOR * blink
	)
	_canvas.draw_rect(frame.grow(1), UiTheme.BORDER, false, 1.0)


## A dot for each node in `group` inside the frame that passes `keep`.
func _dots(
	group: StringName, center: Vector2, frame: Rect2, color: Color, half: float, keep: Callable
) -> void:
	for node: Node in get_tree().get_nodes_in_group(group):
		var item: Node2D = node as Node2D
		if item == null or (keep.is_valid() and not keep.call(item)):
			continue
		var at: Vector2 = to_screen(item.global_position, center).floor()
		if frame.grow(-half).has_point(at):
			_canvas.draw_rect(Rect2(at - Vector2(half, half), Vector2(half, half) * 2.0), color)


func _can_pick(node: Node2D) -> bool:
	var spot: GatherNode = node as GatherNode
	return (
		spot != null
		and spot.can_pick()
		and spot.data.check(GameState.ensure_character(), true) != GatherData.Result.LOW_SKILL
	)


func _discovered(node: Node2D) -> bool:
	return (node as Waystone).is_discovered()


func _alive(node: Node2D) -> bool:
	var enemy: Enemy = node as Enemy
	return enemy != null and not enemy.health.is_dead()
