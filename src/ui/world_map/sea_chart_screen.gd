class_name SeaChartScreen
extends MenuScreen
## The sea chart, opened at a ship (Ferry): the lands as they lie in the sea, and a list
## of where the ships of this harbor go, with each land's levels colored by how they
## compare to yours. Up/down picks, accept sails. Nothing is locked, but the captain
## asks twice before taking you somewhere far above your level.

const GROUP: StringName = &"sea_chart"
const CHART: Rect2 = Rect2(5, 1, 288, 216)
const LIST_X: float = 301.0
const LIST_WIDTH: float = 102.0
const ROW_H: float = 23.0
const LIST_TOP: float = 32.0
## A land that starts this many levels above you gets a warning.
const DANGER_GAP: int = 3
const SEA: Color = Color("a9c4b4")
const SEA_LINE: Color = Color("7fa39b")
const ROUTE: Color = Color("a4483a")

var selected: int = 0
## The land the captain has warned about: accept again sails there.
var warned: StringName = &""
var _view: Control
var _time: float = 0.0
var _pictures: Dictionary[StringName, Texture2D] = {}


func _ready() -> void:
	super._ready()
	add_to_group(GROUP)


## The land you are in.
func here() -> StringName:
	return Lands.known(character().land)


func ports() -> Array[StringName]:
	return Lands.routes(here())


## How land `id` compares to a hero of `level`: red far above, gold a little above, green
## right for you, faded below you or safe.
static func level_color(id: StringName, level: int) -> Color:
	var levels: Vector2i = Lands.levels(id)
	if levels == Vector2i.ZERO or level > levels.y:
		return Paper.DIM
	if is_dangerous(id, level):
		return Paper.BAD
	return Paper.GOLD if level < levels.x else Paper.GOOD


static func is_dangerous(id: StringName, level: int) -> bool:
	return Lands.levels(id).x - level >= DANGER_GAP


static func level_text(id: StringName) -> String:
	var levels: Vector2i = Lands.levels(id)
	return "Safe harbor" if levels == Vector2i.ZERO else "Levels %d–%d" % [levels.x, levels.y]


## Sails to `id`. False when no ship goes there, or while the captain only warns.
func sail(id: StringName) -> bool:
	if not ports().has(id) or SceneRouter.is_busy():
		return false
	if is_dangerous(id, character().level) and warned != id:
		warned = id
		say("The captain frowns: it starts at level %d. Sail anyway?" % Lands.levels(id).x)
		_message.add_theme_color_override(&"font_color", Paper.BAD)
		Audio.play(&"denied")
		return false
	GameState.spawn_point = Lands.HARBOR
	close()
	Audio.play(&"travel")
	SceneRouter.change_scene(Lands.scene(id))
	return true


func _build(parent: Control) -> void:
	for id: StringName in Lands.ALL:
		var path: String = Lands.CHART_PICTURE % id
		if ResourceLoader.exists(path):
			_pictures[id] = load(path)
	_view = Control.new()
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	parent.add_child(_view)
	_message.position = Vector2(LIST_X, 146)
	_message.size = Vector2(LIST_WIDTH, 68)


func _on_open() -> void:
	selected = 0
	_greet()


func _greet() -> void:
	warned = &""
	say("Up and down: pick a land\nEnter: sail   Esc: stay")


func _process(delta: float) -> void:
	if visible:
		_time += delta
		_view.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var step: int = (
		int(event.is_action_pressed(&"ui_down")) - int(event.is_action_pressed(&"ui_up"))
	)
	if step != 0:
		selected = posmod(selected + step, ports().size())
		_greet()
		Audio.play(&"ui_move")
	elif event.is_action_pressed(&"ui_accept"):
		sail(ports()[selected])
	else:
		super._unhandled_input(event)
		return
	get_viewport().set_input_as_handled()


func _at(id: StringName) -> Vector2:
	return CHART.position + (Lands.ALL[id].chart as Vector2)


func _draw_view() -> void:
	_view.draw_rect(CHART.grow(1), Paper.INK)
	_view.draw_rect(CHART, SEA)
	_draw_sea()
	var wanted: StringName = ports()[selected]
	for id: StringName in ports():
		_draw_route(_at(here()), _at(id), id == wanted)
	for id: StringName in Lands.ALL:
		_draw_land(id, id == wanted)
	_draw_ship(_at(here()), _at(wanted))
	# The fold of the book runs under the chart.
	for x: int in range(-6, 7):
		var fold: float = 0.35 * pow(1.0 - absf(x) / 7.0, 1.6)
		_view.draw_rect(
			Rect2(PANEL_RECT.size.x / 2.0 + x, CHART.position.y, 1, CHART.size.y),
			Color(Paper.INK, fold)
		)
	_draw_list()


## Little inked waves, a frame of latitude marks and a compass.
func _draw_sea() -> void:
	for row: int in 13:
		for column: int in 11:
			var nudge: int = posmod(hash(Vector2i(column, row)), 17)
			var at: Vector2 = CHART.position + Vector2(column * 27 + nudge, 10 + row * 16)
			if posmod(hash(Vector2i(row, column)), 5) < 2 and at.x < CHART.end.x - 14:
				_view.draw_rect(Rect2(at, Vector2(3, 1)), SEA_LINE)
				_view.draw_rect(Rect2(at + Vector2(3, -1), Vector2(3, 1)), SEA_LINE)
				_view.draw_rect(Rect2(at + Vector2(6, 0), Vector2(3, 1)), SEA_LINE)
	for i: int in 18:
		var mark: Rect2 = Rect2(CHART.position + Vector2(i * 16, 0), Vector2(8, 2))
		_view.draw_rect(mark, Paper.DIM)
		mark.position.y = CHART.end.y - 2
		_view.draw_rect(mark, Paper.DIM)
	var rose: Vector2 = CHART.position + Vector2(24, 188)
	for turn: int in 4:
		var way: Vector2 = Vector2.UP.rotated(turn * PI / 2.0)
		var side: Vector2 = way.orthogonal() * 3.0
		var point: Vector2 = rose + way * 15.0
		_view.draw_colored_polygon([rose, rose + (way * 4.0 + side), point], Paper.INK)
		_view.draw_colored_polygon([rose, rose + (way * 4.0 - side), point], Color("f2dfb8"))
	PixelText.draw(_view, rose + Vector2(1, -17), "N", Paper.INK, PixelText.Align.CENTER, false)


func _draw_land(id: StringName, wanted: bool) -> void:
	var middle: Vector2 = _at(id)
	var size: Vector2 = Vector2(20, 14)
	if _pictures.has(id):
		size = _pictures[id].get_size()
		_view.draw_texture(_pictures[id], (middle - size / 2.0).round())
	var text: Vector2 = middle + Vector2(0, size.y / 2.0 + 8)
	var color: Color = PixelText.CREAM
	if wanted and int(_time * 3.0) % 2 == 0:
		color = Color("ffd860")
	PixelText.draw(_view, text, Lands.title(id), color, PixelText.Align.CENTER)


func _draw_route(from: Vector2, to: Vector2, wanted: bool) -> void:
	var length: float = from.distance_to(to)
	var bend: Vector2 = (to - from).orthogonal().normalized() * length * 0.12
	for i: int in int(length / 3.0):
		if i % 2 == 0:
			var at: Vector2 = _along(from, to, bend, i * 3.0 / length)
			_view.draw_rect(Rect2(at.round(), Vector2(2, 1)), ROUTE if wanted else SEA_LINE)


func _along(from: Vector2, to: Vector2, bend: Vector2, t: float) -> Vector2:
	return from.lerp(to, t) + bend * 4.0 * t * (1.0 - t)


## A small boat running along the picked route.
func _draw_ship(from: Vector2, to: Vector2) -> void:
	var bend: Vector2 = (to - from).orthogonal().normalized() * from.distance_to(to) * 0.12
	var t: float = 0.25 + 0.5 * fposmod(_time * 0.15, 1.0)
	var at: Vector2 = _along(from, to, bend, t).round()
	_view.draw_rect(Rect2(at + Vector2(-4, 0), Vector2(9, 2)), Paper.INK)
	_view.draw_rect(Rect2(at + Vector2(-3, 2), Vector2(7, 1)), Paper.INK)
	_view.draw_rect(Rect2(at + Vector2(0, -7), Vector2(1, 7)), Paper.INK)
	_view.draw_colored_polygon(
		[at + Vector2(1, -7), at + Vector2(5, -2), at + Vector2(1, -1)], Color("f7ebcf")
	)


func _draw_list() -> void:
	BookArt.title(_view, Vector2(LIST_X, 13), "Set sail")
	var level: int = character().level
	var lands: Array[StringName] = ports()
	for i: int in lands.size():
		var row: float = LIST_TOP + i * ROW_H
		if i == selected:
			_view.draw_rect(Rect2(LIST_X - 2, row - 9, LIST_WIDTH, 21), Color(Paper.GOLD, 0.25))
		var ink: Color = Paper.INK if i == selected else Paper.DIM
		BookArt.ink(_view, Vector2(LIST_X + 2, row), Lands.title(lands[i]), ink)
		var tone: Color = level_color(lands[i], level)
		BookArt.ink(_view, Vector2(LIST_X + 2, row + 9), level_text(lands[i]), tone)
