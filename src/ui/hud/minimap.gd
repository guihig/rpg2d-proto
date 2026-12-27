class_name Minimap
extends CanvasLayer
## The round minimap in the open world's top-right corner: the world map
## picture (1 px per cell) around you at MAP_SCALE, with discovered waystones,
## rest spots, herbs and veins you can take and enemies near you, in a brass ring with
## the time of day on a sign below. The Overworld and OpenDungeon add it.

const GROUP: StringName = &"minimap"
## Screen px per map cell.
const MAP_SCALE: float = 2.0
const CENTER: Vector2 = Vector2(444, 36)
const RADIUS: float = float(HudSheet.MAP_RADIUS)
const EDGE_POINTS: int = 48
const PLAYER_COLOR: Color = Color.WHITE
const ENEMY_COLOR: Color = Color("ff5a4a")
const STONE_COLOR: Color = Color(0.45, 1.0, 0.9)
const REST_COLOR: Color = Color("ffb347")
const HERB_COLOR: Color = Color("b8e07a")
const VEIN_COLOR: Color = Color("f0a860")
const BODY_COLOR: Color = Color("e0a878")
const WOOD_COLOR: Color = Color("8a5a38")
const FISH_COLOR: Color = Color("f2eee6")

## The world's top-left cell (where the picture starts).
var map_origin: Vector2i = Vector2i.ZERO
## The map picture (1 px per cell).
var map_path: String = Lands.picture(Lands.HOME)
var _texture: Texture2D
var _canvas: Control
var _time: float = 0.0


func _ready() -> void:
	layer = 9
	add_to_group(GROUP)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_texture = load(map_path) if ResourceLoader.exists(map_path) else null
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


## Where world position `at` lands on the screen (may be outside the ring).
func to_screen(at: Vector2, center: Vector2) -> Vector2:
	return CENTER + (at - center) / 16.0 * MAP_SCALE


func _draw_map() -> void:
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null:
		return
	var center: Vector2 = player.global_position
	_draw_picture(center)
	_dots(&"gather_nodes", center, HERB_COLOR, 1.0, _is_herb)
	_dots(&"gather_nodes", center, VEIN_COLOR, 1.0, _is_vein)
	_dots(&"gather_nodes", center, BODY_COLOR, 1.0, _is_body)
	_dots(&"gather_nodes", center, FISH_COLOR, 1.0, _is_ripple)
	_dots(&"gather_nodes", center, WOOD_COLOR, 1.0, _is_wood)
	_dots(&"rest_spots", center, REST_COLOR, 1.5, Callable())
	_dots(&"waystones", center, STONE_COLOR, 1.5, _discovered)
	_dots(Enemy.GROUP, center, ENEMY_COLOR, 1.0, _alive)
	for node: Node in get_tree().get_nodes_in_group(InstanceMark.GROUP):
		var gate: TravelGate = node as TravelGate
		var at: Vector2 = to_screen(gate.global_position, center)
		if at.distance_to(CENTER) <= RADIUS - 6.0:
			InstanceMark.draw(_canvas, at, gate.raid, _time)
	var blink: float = 0.85 + 0.15 * sin(_time * 6.0)
	_canvas.draw_rect(Rect2(CENTER - Vector2(2.5, 2.5), Vector2(5, 5)), PixelText.INK)
	_canvas.draw_rect(
		Rect2(CENTER - Vector2(1.5, 1.5), Vector2(3, 3)), PLAYER_COLOR.darkened(1.0 - blink)
	)
	var ring: Rect2i = HudSheet.MAP_RING
	HudArt.piece(_canvas, ring, CENTER - Vector2(ring.size / 2))
	HudArt.clock_sign(_canvas, CENTER + Vector2(0, RADIUS - 3.0), player.character.clock)


## The map picture cut to the ring's hole. Past the picture's edge its border
## (open sea) repeats.
func _draw_picture(center: Vector2) -> void:
	if _texture == null:
		_canvas.draw_circle(CENTER, RADIUS, PixelText.INK)
		return
	var middle: Vector2 = center / 16.0 - Vector2(map_origin)
	var points: PackedVector2Array = []
	var uvs: PackedVector2Array = []
	for i: int in EDGE_POINTS:
		var spoke: Vector2 = Vector2.from_angle(TAU * i / EDGE_POINTS) * (RADIUS + 1.0)
		points.append(CENTER + spoke)
		uvs.append((middle + spoke / MAP_SCALE) / _texture.get_size())
	_canvas.draw_colored_polygon(points, Color.WHITE, uvs, _texture)


## A dot for each node in `group` inside the ring that passes `keep`.
func _dots(group: StringName, center: Vector2, color: Color, half: float, keep: Callable) -> void:
	for node: Node in get_tree().get_nodes_in_group(group):
		var item: Node2D = node as Node2D
		if item == null or (keep.is_valid() and not keep.call(item)):
			continue
		var at: Vector2 = to_screen(item.global_position, center).floor()
		if at.distance_to(CENTER) <= RADIUS - half:
			_canvas.draw_rect(Rect2(at - Vector2(half, half), Vector2(half, half) * 2.0), color)


func _is_herb(node: Node2D) -> bool:
	return _can_pick(node) and (node as GatherNode).data.skill == &"gathering"


func _is_vein(node: Node2D) -> bool:
	return _can_pick(node) and (node as GatherNode).data.skill == &"mining"


func _is_wood(node: Node2D) -> bool:
	return _can_pick(node) and (node is Deadwood or node is FallenTree)


func _is_ripple(node: Node2D) -> bool:
	return _can_pick(node) and node is Ripple


func _is_body(node: Node2D) -> bool:
	return _can_pick(node) and (node as GatherNode).data.skill == &"skinning"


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
