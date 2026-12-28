class_name WorldMapScreen
extends BookPage
## The world map (M): the picture tools/build_world.gd draws (1 px per cell),
## zone names, discovered waystones and landmarks, and where you are. Standing
## at a discovered waystone you can pick another one (up/down) and travel
## there (accept): the overworld reloads at that waystone. It also shows the
## world clock and whether the raid's spoils are taken today. Zooming out (map_zoom,
## or the mouse wheel) shows every land on the sea chart, with where you are.

## Where the picture goes: a small land is drawn as large as fits.
const MAP_RECT: Rect2 = Rect2(5, 1, 288, 216)
const LIST_X: float = 301.0
const LIST_WIDTH: float = 102.0
const ROW_H: float = 12.0
## The zoomed-out list of lands: its first row and the height of a row (name + levels).
const LANDS_TOP: float = 30.0
const LANDS_ROW_H: float = 20.0
const HERE_COLOR: Color = Color("ff5a4a")
## How close to a waystone you must stand to travel from it.
const TRAVEL_RADIUS: float = 40.0
const TENT_COLOR: Color = Color("ffb347")
const WALL_COLOR: Color = Color("e0b070")
const ROOF_COLOR: Color = Color("7aa0d8")
const STONE_COLOR: Color = Color(0.45, 1.0, 0.9)
## Raids listed under the clock: [lockout id, name].
const RAIDS: Array[Array] = [
	[&"warden_heart", "Warden's Heart"],
	[&"kiln_noon", "Kiln"],
	[&"winter_guest", "Long Winter"],
	[&"last_flame", "Last Lantern"],
]

## The world's top-left cell (where the picture starts). Set by the builder.
@export var map_origin: Vector2i = Vector2i.ZERO
## The land this map shows (Lands). Set by the builder.
@export var land: StringName = Lands.HOME

var selected: int = 0
var _texture: Texture2D
## Screen px per map cell, and the picture's top-left corner.
var _zoom: int = 1
var _corner: Vector2 = MAP_RECT.position
var _view: Control
var _time: float = 0.0
## True while the map is zoomed out to the whole world.
var _world: bool = false
var _chart: ChartArt


func page() -> Page:
	return Page.MAP


func open_action() -> StringName:
	return &"world_map"


func _build(parent: Control) -> void:
	var picture: String = Lands.picture(land)
	_texture = load(picture) if ResourceLoader.exists(picture) else null
	if _texture != null:
		var fits: Vector2 = (MAP_RECT.size / _texture.get_size()).floor()
		_zoom = maxi(1, int(minf(fits.x, fits.y)))
		_corner = (MAP_RECT.position + (MAP_RECT.size - _texture.get_size() * _zoom) / 2.0).floor()
	_chart = ChartArt.new()
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	parent.add_child(_view)
	_message.position = Vector2(LIST_X, 150)
	_message.size = Vector2(LIST_WIDTH, 64)


func _on_open() -> void:
	var stones: Array[Waystone] = discovered()
	selected = 0
	var here: Waystone = standing_at()
	if here != null:
		selected = maxi(0, stones.find(here))
	set_world(false)


## Zooms out to every land on the sea chart (true) or in to this land's map (false).
func set_world(world: bool) -> void:
	_world = world
	if world:
		say("Z: zoom in")
	elif standing_at() == null:
		say("Stand at a waystone to travel.\nZ: zoom out")
	else:
		say("Up and down: pick a waystone\nEnter: travel   Z: zoom out")
	_view.queue_redraw()


func is_world() -> bool:
	return _world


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
			say("You are already here.", Paper.DIM)
		return false
	GameState.spawn_point = marker
	close()
	Audio.play(&"travel")
	SceneRouter.change_scene(Lands.scene(land))
	return true


func _process(delta: float) -> void:
	if visible:
		_time += delta
		_view.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var count: int = discovered().size() if visible and not _world else 0
	var zoom: int = _zoom_step(event) if visible else 0
	if zoom != 0:
		if (zoom < 0) != _world:
			set_world(zoom < 0)
			Audio.play(&"ui_move")
	elif count > 0 and event.is_action_pressed(&"ui_up"):
		selected = posmod(selected - 1, count)
		Audio.play(&"ui_move")
	elif count > 0 and event.is_action_pressed(&"ui_down"):
		selected = posmod(selected + 1, count)
		Audio.play(&"ui_move")
	elif visible and not _world and event.is_action_pressed(&"ui_accept"):
		travel(selected)
	else:
		super._unhandled_input(event)
		return
	get_viewport().set_input_as_handled()


## -1 to zoom out, 1 to zoom in, 0 for neither: map_zoom flips, the wheel goes one way.
func _zoom_step(event: InputEvent) -> int:
	if event.is_action_pressed(&"map_zoom"):
		return 1 if _world else -1
	var wheel: InputEventMouseButton = event as InputEventMouseButton
	if wheel == null or not wheel.pressed:
		return 0
	if wheel.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		return -1
	return 1 if wheel.button_index == MOUSE_BUTTON_WHEEL_UP else 0


## Map pixel (inside the panel) of a world position.
func _to_map(at: Vector2) -> Vector2:
	return _corner + ((at / 16.0).floor() - Vector2(map_origin)) * _zoom


func _draw_view() -> void:
	if _world:
		_draw_world()
		return
	if _texture != null:
		var picture: Rect2 = Rect2(_corner, _texture.get_size() * _zoom)
		_view.draw_rect(picture.grow(1), Paper.INK)
		_view.draw_texture_rect(_texture, picture, false)
		ChartArt.draw_fold(_view, PANEL_RECT.size.x / 2.0, picture)
	_draw_zones()
	for node: Node in get_tree().get_nodes_in_group(&"landmarks"):
		var place: Landmark = node as Landmark
		if place != null and character().has_flag(Landmark.flag_for(place.id)):
			_view.draw_rect(
				Rect2(_to_map(place.global_position) - Vector2.ONE, Vector2(2, 2)), PixelText.CREAM
			)
	var entrances: Array[Node] = get_tree().get_nodes_in_group(InstanceMark.GROUP)
	for node: Node in entrances:
		var gate: TravelGate = node as TravelGate
		InstanceMark.draw(_view, _to_map(gate.global_position), gate.raid, _time)
	var camp: HomeCamp = character().camp
	if camp.is_up() and camp.land == land:
		_draw_tent(_to_map(camp.at))
	for plot: HomePlot in get_tree().get_nodes_in_group(HomePlot.GROUP):
		if character().home.owns(land):
			_draw_house(_to_map(plot.global_position + HomePlot.HOUSE_AT), plot.has_house())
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
		_view.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), Color("ff5a4a"))
	var pointer: Vector2 = _view.get_local_mouse_position()
	var hover: TravelGate = InstanceMark.hovered(entrances, pointer, _to_map)
	if hover != null:
		var at: Vector2 = _to_map(hover.global_position)
		InstanceMark.tooltip(_view, at, hover, character().level, MAP_RECT)
	_draw_list(stones)


## The hero's own camp: a little tent.
func _draw_tent(at: Vector2) -> void:
	for row: int in 5:
		_view.draw_rect(Rect2(at.x - row - 1, at.y - 4 + row, row * 2 + 3, 1), Color.BLACK)
	for row: int in range(1, 4):
		_view.draw_rect(Rect2(at.x - row + 1, at.y - 4 + row, row * 2 - 1, 1), TENT_COLOR)


## The hero's plot: a little house, or its bare ground while nothing stands there.
func _draw_house(at: Vector2, built: bool) -> void:
	if not built:
		_view.draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 5)), Color.BLACK, false)
		return
	_view.draw_rect(Rect2(at - Vector2(4, 2), Vector2(9, 5)), Color.BLACK)
	_view.draw_rect(Rect2(at - Vector2(3, 1), Vector2(7, 3)), WALL_COLOR)
	for row: int in 4:
		_view.draw_rect(Rect2(at.x - row - 1, at.y - 6 + row, row * 2 + 3, 1), Color.BLACK)
	for row: int in range(1, 4):
		_view.draw_rect(Rect2(at.x - row + 1, at.y - 6 + row, row * 2 - 1, 1), ROOF_COLOR)


func _draw_zones() -> void:
	var world: Node = get_parent()
	var zones: Array = world.get(&"zones") if world != null and &"zones" in world else []
	for zone: ZoneData in zones:
		if zone.level_min <= 0:
			continue
		var center: Vector2 = _to_map(Vector2(zone.label) * 16.0)
		var text: String = "%s %d–%d" % [zone.display_name, zone.level_min, zone.level_max]
		PixelText.draw(_view, center + Vector2(0, 3), text, PixelText.CREAM, PixelText.Align.CENTER)


func _draw_clock(top: float) -> void:
	var clock: WorldClock = character().clock
	BookArt.ink(_view, Vector2(LIST_X, top), clock.text(), Paper.GOLD)
	for raid: Array in RAIDS:
		var text: String = "%s: ready" % raid[1]
		var color: Color = Paper.GOOD
		if clock.is_locked(raid[0]):
			text = "%s: %d min" % [raid[1], ceili(clock.time_to_reset() / 60.0)]
			color = Paper.DIM
		BookArt.ink(_view, Vector2(LIST_X, top + ROW_H), text, color)
		top += ROW_H


func _draw_list(stones: Array[Waystone]) -> void:
	BookArt.title(_view, Vector2(LIST_X, 13), "Waystones")
	var here: Waystone = standing_at()
	for i: int in stones.size():
		var color: Color = Paper.INK if i == selected else Paper.DIM
		var text: String = stones[i].title.trim_suffix(" Waystone")
		if stones[i] == here:
			text += " (here)"
		var row: float = 28 + i * ROW_H
		if i == selected:
			_view.draw_rect(Rect2(LIST_X - 2, row - 8, LIST_WIDTH, 11), Color(Paper.GOLD, 0.25))
		BookArt.ink(_view, Vector2(LIST_X + 2, row), text, color)
	_draw_clock(30 + (stones.size() + 1) * ROW_H)


## Zoomed out: every land on the sea chart, this one in gold with a blinking dot where
## you are, and the list of lands with their levels.
func _draw_world() -> void:
	_chart.draw_sea(_view, MAP_RECT)
	for id: StringName in Lands.ALL:
		_chart.draw_land(_view, MAP_RECT, id)
	for id: StringName in Lands.ALL:
		_chart.draw_name(_view, MAP_RECT, id, Color("ffd860") if id == land else PixelText.CREAM)
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	if player != null and _texture != null and int(_time * 3.0) % 3 != 0:
		var cell: Vector2 = (player.global_position / 16.0).floor() - Vector2(map_origin)
		var fraction: Vector2 = (cell / _texture.get_size()).clampf(0.0, 1.0)
		var at: Vector2 = _chart.on_land(MAP_RECT, land, fraction)
		_view.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), HERE_COLOR)
	ChartArt.draw_fold(_view, PANEL_RECT.size.x / 2.0, MAP_RECT)
	BookArt.title(_view, Vector2(LIST_X, 13), "The world")
	var level: int = character().level
	var row: float = LANDS_TOP
	for id: StringName in Lands.ALL:
		var name: String = Lands.title(id) + (" (here)" if id == land else "")
		BookArt.ink(_view, Vector2(LIST_X + 2, row), name, Paper.INK if id == land else Paper.DIM)
		var levels: String = SeaChartScreen.level_text(id)
		BookArt.ink(
			_view, Vector2(LIST_X + 2, row + 8), levels, SeaChartScreen.level_color(id, level)
		)
		row += LANDS_ROW_H
