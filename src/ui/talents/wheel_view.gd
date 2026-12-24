class_name WheelView
extends Control
## Draws the talent wheel and moves around it: drag or wheel with the mouse,
## step between talents with directions. It only shows and selects; the
## TalentScreen decides what a pick does.

signal selected(spot: int)
signal picked(spot: int)

const RADII: Dictionary[TalentData.Kind, float] = {
	TalentData.Kind.SMALL: 11.0,
	TalentData.Kind.MAJOR: 26.0,
	TalentData.Kind.CLASS: 19.0,
	TalentData.Kind.CAPSTONE: 31.0,
	TalentData.Kind.START: 27.0,
}
const RIM: float = 1285.0
const HUB: float = 110.0
const MAX_ZOOM: float = 1.0
const START_ZOOM: float = 0.42
const ZOOM_STEP: float = 1.25
## A press that moves less than this is a click, not a drag.
const CLICK_SLOP: float = 4.0
const NAME_ZOOM: float = 0.6
const CLASS_NAME_ZOOM: float = 0.25
const DARK: Color = Color("140c1c")
const LINE: Color = Color("625f7a")
const DIM: Color = Color("2e2c3f")
const DIM_EDGE: Color = Color("45435a")
const TAKEN: Color = Color("ffd860")
const PATH: Color = Color("f2eee6")

var book: TalentBook
var spot: int = -1
var matches: PackedInt32Array = []

var _center: Vector2 = Vector2.ZERO
var _zoom: float = START_ZOOM
var _path: Dictionary[int, bool] = {}
var _pressed: bool = false
var _dragged: float = 0.0


func _ready() -> void:
	clip_contents = true
	focus_mode = Control.FOCUS_ALL


## Shows `new_book` with its class start selected.
func show_book(new_book: TalentBook) -> void:
	book = new_book
	matches = []
	_zoom = START_ZOOM
	select(book.wheel.start_of(book.class_data.id))


func select(new_spot: int, center: bool = true) -> void:
	spot = new_spot
	if center:
		_center = book.wheel.positions[spot]
	refresh()
	selected.emit(spot)


## Call after the book changed.
func refresh() -> void:
	_path.clear()
	if not book.has(spot):
		for step: int in book.path_to(spot):
			_path[step] = true
	queue_redraw()


func zoom_by(factor: float, at: Vector2 = size / 2.0) -> void:
	var before: Vector2 = _to_wheel(at)
	_zoom = clampf(_zoom * factor, minf(size.x, size.y) / (RIM * 2.3), MAX_ZOOM)
	_center += before - _to_wheel(at)
	# Zoomed all the way out, the whole wheel sits in the middle.
	var shown: float = minf(size.x, size.y) / 2.0 / _zoom
	_center = _center.limit_length(maxf(RIM + 60.0 - shown, 0.0))
	queue_redraw()


## Selects the best talent in `direction`: a linked one if it lies that way,
## else the closest. Big talents win over small ones about as far away.
func step(direction: Vector2) -> void:
	var wheel: TalentWheel = book.wheel
	var best: int = -1
	var best_score: float = INF
	for other: int in wheel.size():
		var offset: Vector2 = wheel.positions[other] - wheel.positions[spot]
		var turn: float = absf(direction.angle_to(offset))
		if other == spot or turn > PI / 3.0:
			continue
		var score: float = offset.length() * (1.0 + turn * 2.0)
		if other in wheel.neighbors(spot):
			score *= 0.4
		if wheel.talents[other].kind != TalentData.Kind.SMALL:
			score *= 0.7  # the ones worth stopping at
		if score < best_score:
			best = other
			best_score = score
	if best >= 0:
		select(best)


func spot_at(point: Vector2) -> int:
	var wheel: TalentWheel = book.wheel
	var where: Vector2 = _to_wheel(point)
	var best: int = -1
	var best_gap: float = maxf(6.0, 5.0 / _zoom)
	for other: int in wheel.size():
		var gap: float = where.distance_to(wheel.positions[other])
		gap -= RADII[wheel.talents[other].kind]
		if gap < best_gap:
			best = other
			best_gap = gap
	return best


func _to_wheel(point: Vector2) -> Vector2:
	return _center + (point - size / 2.0) / _zoom


func _gui_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_pressed = button.pressed
		if button.pressed:
			_dragged = 0.0
			grab_focus()
		elif _dragged < CLICK_SLOP:
			_click(button.position)
		accept_event()
	elif button != null and button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_UP:
		zoom_by(ZOOM_STEP, button.position)
		accept_event()
	elif button != null and button.pressed and button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		zoom_by(1.0 / ZOOM_STEP, button.position)
		accept_event()
	elif motion != null and _pressed:
		_dragged += motion.relative.length()
		if _dragged >= CLICK_SLOP:
			_center = (_center - motion.relative / _zoom).limit_length(RIM)
			queue_redraw()
		accept_event()


## First click selects (and shows the path), a second one picks.
func _click(point: Vector2) -> void:
	var hit: int = spot_at(point)
	if hit < 0:
		return
	if hit == spot:
		picked.emit(spot)
	else:
		select(hit, false)


# --- Drawing ------------------------------------------------------------


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DARK)
	if book == null:
		return
	draw_set_transform(size / 2.0 - _center * _zoom, 0.0, Vector2.ONE * _zoom)
	_draw_ground()
	_draw_links()
	var view: Rect2 = Rect2(_to_wheel(Vector2.ZERO), size / _zoom).grow(60.0)
	for other: int in book.wheel.size():
		if view.has_point(book.wheel.positions[other]):
			_draw_spot(other)
	_draw_names(view)


func _draw_ground() -> void:
	var wheel: TalentWheel = book.wheel
	for w: int in wheel.wedge_names.size():
		var mine: bool = wheel.wedge_classes[w] == book.class_data.id
		var from: float = deg_to_rad(w * 60.0 - 150.0)
		var points: PackedVector2Array = [Vector2.ZERO]
		for i: int in 25:
			points.append(Vector2.from_angle(from + deg_to_rad(i * 2.5)) * RIM)
		draw_colored_polygon(points, DARK.lerp(wheel.wedge_colors[w], 0.17 if mine else 0.08))
	draw_circle(Vector2.ZERO, HUB, DARK)
	draw_arc(Vector2.ZERO, HUB, 0.0, TAU, 48, LINE, 5.0)
	for i: int in 6:
		var tip: float = deg_to_rad(i * 60.0 - 120.0)
		draw_colored_polygon(
			[
				Vector2.from_angle(tip) * 88.0,
				Vector2.from_angle(tip + 0.5) * 26.0,
				Vector2.from_angle(tip - 0.5) * 26.0,
			],
			TAKEN
		)


func _draw_links() -> void:
	var wheel: TalentWheel = book.wheel
	for i: int in wheel.link_radii.size():
		var a: int = wheel.links[i * 2]
		var b: int = wheel.links[i * 2 + 1]
		var color: Color = LINE
		var width: float = 4.0
		if book.has(a) and book.has(b):
			color = TAKEN
			width = 8.0
		elif (_path.has(a) or book.has(a)) and (_path.has(b) or book.has(b)):
			color = PATH
			width = 6.0
		width = maxf(width, 1.0 / _zoom)
		if wheel.link_radii[i] == 0.0:
			draw_line(wheel.positions[a], wheel.positions[b], color, width)
			continue
		var from: float = wheel.positions[a].angle()
		var turn: float = angle_difference(from, wheel.positions[b].angle())
		draw_arc(Vector2.ZERO, wheel.link_radii[i], from, from + turn, 6, color, width)


func _draw_spot(other: int) -> void:
	var wheel: TalentWheel = book.wheel
	var talent: TalentData = wheel.talents[other]
	var at: Vector2 = wheel.positions[other]
	var radius: float = RADII[talent.kind]
	var tone: Color = wheel.wedge_colors[wheel.wedges[other]]
	var open: bool = wheel.is_open_to(other, book.class_data.id)
	var fill: Color = DARK.lerp(tone, 0.45) if open else DIM
	var edge: Color = tone if open else DIM_EDGE
	if book.has(other):
		fill = TAKEN
		edge = Color.WHITE
	elif _path.has(other):
		edge = PATH
	var shape: PackedVector2Array = _shape(talent.kind, at, radius)
	draw_colored_polygon(shape, edge)
	draw_colored_polygon(_shape(talent.kind, at, radius - 3.5), fill)
	var icon: Texture2D = _icon(talent, wheel.class_of(other))
	if talent.kind != TalentData.Kind.SMALL and icon != null:
		var side: float = 32.0 if talent.glyph == &"" else radius * 1.05
		var tint: Color = DARK if book.has(other) and talent.glyph != &"" else Color.WHITE
		tint.a = 1.0 if open else 0.35
		draw_texture_rect(
			icon, Rect2(at - Vector2.ONE * side / 2.0, Vector2.ONE * side), false, tint
		)
	if other == spot or other in matches:
		var ring: Color = Color.WHITE if other == spot else UiTheme.GOOD
		draw_arc(at, radius + 12.0, 0.0, TAU, 32, ring, maxf(5.0, 1.0 / _zoom))


func _shape(kind: TalentData.Kind, at: Vector2, radius: float) -> PackedVector2Array:
	var corners: int = 14
	var turn: float = 0.0
	match kind:
		TalentData.Kind.MAJOR:
			corners = 4
		TalentData.Kind.CLASS:
			corners = 4
			turn = PI / 4.0
			radius *= sqrt(2.0)
		TalentData.Kind.CAPSTONE:
			corners = 8
			turn = PI / 8.0
	var points: PackedVector2Array = []
	for i: int in corners:
		points.append(at + Vector2.from_angle(turn + TAU * i / corners) * radius)
	return points


## A class talent about a skill shows that skill's icon.
func _icon(talent: TalentData, class_id: StringName) -> Texture2D:
	if talent.glyph != &"":
		return TalentGlyphs.texture(talent.glyph)
	for skill: SkillData in GameState.get_class_data(class_id).skills:
		if skill.id == talent.skill_id:
			return skill.icon
	return null


func _draw_names(view: Rect2) -> void:
	var wheel: TalentWheel = book.wheel
	for w: int in wheel.wedge_names.size():
		var out: Vector2 = Vector2.from_angle(deg_to_rad(w * 60.0 - 120.0)) * (RIM - 45.0)
		var tone: Color = wheel.wedge_colors[w].lerp(Color.WHITE, 0.25)
		_name(out, wheel.wedge_names[w], tone, 10)
	for other: int in wheel.size():
		var kind: TalentData.Kind = wheel.talents[other].kind
		if kind == TalentData.Kind.START and _zoom < CLASS_NAME_ZOOM:
			continue
		if kind == TalentData.Kind.START:
			_name(
				wheel.positions[other] + Vector2(0, 130),
				wheel.talents[other].display_name,
				UiTheme.TEXT,
				8
			)
		elif _zoom >= NAME_ZOOM and view.has_point(wheel.positions[other]):
			if kind == TalentData.Kind.MAJOR or kind == TalentData.Kind.CAPSTONE:
				_name(
					wheel.positions[other] + Vector2(0, 76),
					wheel.talents[other].display_name,
					UiTheme.TEXT_DIM,
					7
				)


## Text at a wheel position, always `font_size` pixels tall on screen.
func _name(at: Vector2, text: String, color: Color, font_size: int) -> void:
	var where: Vector2 = size / 2.0 + (at - _center) * _zoom
	draw_set_transform(Vector2.ZERO)
	var from: Vector2 = where - Vector2(60, -3)
	draw_string_outline(
		ThemeDB.fallback_font, from, text, HORIZONTAL_ALIGNMENT_CENTER, 120, font_size, 3, DARK
	)
	UiTheme.draw_text(self, from, text, color, font_size, HORIZONTAL_ALIGNMENT_CENTER, 120)
	draw_set_transform(size / 2.0 - _center * _zoom, 0.0, Vector2.ONE * _zoom)
