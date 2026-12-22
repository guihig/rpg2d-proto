class_name WorldMapScreen
extends MenuScreen
## The world map (M): the picture tools/build_world.gd draws (1 px per cell),
## zone names, discovered waystones and landmarks, and where you are. Standing
## at a discovered waystone you can pick another one (up/down) and travel
## there (accept): the overworld reloads at that waystone. It also shows the
## world clock and whether the raid's spoils are taken today.

const MAP_PATH: String = "res://assets/sprites/world_map.png"
const MAP_POS: Vector2 = Vector2(8, 8)
const LIST_X: float = 232.0
const ROW_H: float = 12.0
## How close to a waystone you must stand to travel from it.
const TRAVEL_RADIUS: float = 40.0
const STONE_COLOR: Color = Color(0.45, 1.0, 0.9)
## Raids listed under the clock: [lockout id, name].
const RAIDS: Array[Array] = [[&"warden_heart", "Warden's Heart"]]

## The world's top-left cell (where the picture starts). Set by the builder.
@export var map_origin: Vector2i = Vector2i.ZERO

var selected: int = 0
var _texture: Texture2D
var _view: Control
var _time: float = 0.0


func _build(parent: Control) -> void:
	_texture = load(MAP_PATH) if ResourceLoader.exists(MAP_PATH) else null
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	parent.add_child(_view)


func _on_open() -> void:
	var stones: Array[Waystone] = discovered()
	selected = 0
	var here: Waystone = standing_at()
	if here != null:
		selected = maxi(0, stones.find(here))
	if here == null:
		say("Stand at a waystone to travel.  M/Esc: close")
	else:
		say("Up/down: pick a waystone · Enter: travel · M/Esc: close")
	_view.queue_redraw()


## Discovered waystones, west to east.
func discovered() -> Array[Waystone]:
	var out: Array[Waystone] = []
	for node: Node in get_tree().get_nodes_in_group(&"waystones"):
		var stone: Waystone = node as Waystone
		if stone != null and stone.is_discovered():
			out.append(stone)
	out.sort_custom(func(a: Waystone, b: Waystone) -> bool: return a.position.x < b.position.x)
	return out


## The discovered waystone the player stands at, or null.
func standing_at() -> Waystone:
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	if player == null:
		return null
	for stone: Waystone in discovered():
		if stone.global_position.distance_to(player.global_position) < TRAVEL_RADIUS:
			return stone
	return null


## The spawn marker travel to discovered waystone `index` would use, or &""
## when you can't go (not standing at a waystone, or it's the one you're at).
func travel_target(index: int) -> StringName:
	var stones: Array[Waystone] = discovered()
	var here: Waystone = standing_at()
	if here == null or index < 0 or index >= stones.size() or stones[index] == here:
		return &""
	return Waystone.marker_for(stones[index].id)


## Travels to discovered waystone `index`: the overworld reloads there.
func travel(index: int) -> bool:
	var marker: StringName = travel_target(index)
	if marker == &"":
		if standing_at() != null:
			say("You are already here.", UiTheme.TEXT_DIM)
		return false
	GameState.spawn_point = marker
	close()
	SceneRouter.change_scene(GameState.WORLD_SCENE)
	return true


func _process(delta: float) -> void:
	if visible:
		_time += delta
		_view.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"world_map"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
		return
	if not visible:
		return
	var count: int = discovered().size()
	if event.is_action_pressed(&"ui_up") and count > 0:
		selected = posmod(selected - 1, count)
	elif event.is_action_pressed(&"ui_down") and count > 0:
		selected = posmod(selected + 1, count)
	elif event.is_action_pressed(&"ui_accept"):
		travel(selected)
	else:
		super._unhandled_input(event)
		return
	get_viewport().set_input_as_handled()


## Map pixel (inside the panel) of a world position.
func _to_map(at: Vector2) -> Vector2:
	return MAP_POS + (at / 16.0).floor() - Vector2(map_origin)


func _draw_view() -> void:
	if _texture != null:
		_view.draw_rect(
			Rect2(MAP_POS - Vector2.ONE, _texture.get_size() + Vector2(2, 2)), Color.BLACK
		)
		_view.draw_texture(_texture, MAP_POS)
	_draw_zones()
	for node: Node in get_tree().get_nodes_in_group(&"landmarks"):
		var place: Landmark = node as Landmark
		if place != null and character().has_flag(Landmark.flag_for(place.id)):
			_view.draw_rect(
				Rect2(_to_map(place.global_position) - Vector2.ONE, Vector2(2, 2)), UiTheme.ACCENT
			)
	var stones: Array[Waystone] = discovered()
	for i: int in stones.size():
		var at: Vector2 = _to_map(stones[i].global_position)
		_view.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), Color.BLACK)
		_view.draw_rect(Rect2(at, Vector2.ONE), STONE_COLOR)
		if i == selected and int(_time * 4.0) % 2 == 0:
			_view.draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), Color.WHITE, false)
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	if player != null and int(_time * 3.0) % 3 != 0:
		var at: Vector2 = _to_map(player.global_position)
		_view.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), UiTheme.BAD)
	_draw_list(stones)


func _draw_zones() -> void:
	var world: Node = get_parent()
	var zones: Array = world.get(&"zones") if world != null and &"zones" in world else []
	for zone: ZoneData in zones:
		if zone.level_min <= 0:
			continue
		var center: Vector2 = (
			MAP_POS
			+ Vector2(
				zone.rect.get_center().x - map_origin.x, zone.rect.position.y + 8 - map_origin.y
			)
		)
		var text: String = "%s %d–%d" % [zone.display_name, zone.level_min, zone.level_max]
		for shadow: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			UiTheme.draw_text(
				_view,
				center + shadow + Vector2(-60, 3),
				text,
				Color.BLACK,
				8,
				HORIZONTAL_ALIGNMENT_CENTER,
				120
			)
		UiTheme.draw_text(
			_view, center + Vector2(-60, 3), text, UiTheme.TEXT, 8, HORIZONTAL_ALIGNMENT_CENTER, 120
		)


func _draw_clock(top: float) -> void:
	var clock: WorldClock = character().clock
	UiTheme.draw_text(_view, Vector2(LIST_X, top), clock.text(), UiTheme.ACCENT)
	for raid: Array in RAIDS:
		var text: String = "%s: spoils ready" % raid[1]
		var color: Color = UiTheme.GOOD
		if clock.is_locked(raid[0]):
			text = "%s: looted (%d min)" % [raid[1], ceili(clock.time_to_reset() / 60.0)]
			color = UiTheme.TEXT_DIM
		UiTheme.draw_text(_view, Vector2(LIST_X, top + ROW_H), text, color)
		top += ROW_H


func _draw_list(stones: Array[Waystone]) -> void:
	UiTheme.draw_text(_view, Vector2(LIST_X, 16), "Waystones", UiTheme.ACCENT)
	var here: Waystone = standing_at()
	for i: int in stones.size():
		var color: Color = UiTheme.TEXT if i == selected else UiTheme.TEXT_DIM
		var text: String = stones[i].title.trim_suffix(" Waystone")
		if stones[i] == here:
			text += "  (here)"
		UiTheme.draw_text(
			_view, Vector2(LIST_X, 30 + i * ROW_H), ("> " if i == selected else "  ") + text, color
		)
	_draw_clock(30 + (stones.size() + 1) * ROW_H)
