class_name TalentScreen
extends BookPage
## The talent wheel, full screen in a wooden frame: pick a talent to see its
## price and path, pick it again to take it (with the path) or give it back.
## Arrows/stick: move · Enter/click: take or refund · +/-, triggers or wheel:
## zoom · F: find · 1: skills page · T/Esc: close.

const SCREEN: Rect2 = Rect2(0, 0, 480, 270)
const CARD: Rect2 = Rect2(10, 174, 176, 76)
const HINT: String = "Enter: take or refund   +/-: zoom   F: find"
const HINT_PAD: String = "A: take or refund   LT/RT: zoom"
const TOP_BAR: Rect2 = Rect2(-4, -4, 488, 30)
const BOTTOM_BAR: Rect2 = Rect2(-4, 252, 488, 24)
const FRAME_SIDE: float = 6.0
const DIRECTIONS: Dictionary[StringName, Vector2] = {
	&"move_left": Vector2.LEFT,
	&"move_right": Vector2.RIGHT,
	&"move_up": Vector2.UP,
	&"move_down": Vector2.DOWN,
}
const KIND_NAMES: Dictionary[TalentData.Kind, String] = {
	TalentData.Kind.SMALL: "Small talent",
	TalentData.Kind.MAJOR: "Major talent",
	TalentData.Kind.CLASS: "Class talent",
	TalentData.Kind.CAPSTONE: "Capstone",
	TalentData.Kind.START: "Class start",
}

var view: WheelView
var _points: Label
var _card: Panel
var _name: Label
var _kind: Label
var _effect: Label
var _status: Label
var _find: LineEdit
var _reset_button: Button
## Stick held over: one step per push.
var _stick_held: bool = false


func page() -> Page:
	return Page.TALENTS


func open_action() -> StringName:
	return &"talents"


func _build(parent: Control) -> void:
	_book.visible = false
	_hint.visible = false
	parent.position = SCREEN.position
	parent.size = SCREEN.size
	view = WheelView.new()
	parent.add_child(view)
	view.position = Vector2.ZERO
	view.size = SCREEN.size
	view.selected.connect(func(_spot: int) -> void: _refresh())
	view.picked.connect(_pick)
	_build_frame(parent)
	_build_card(parent)
	_message.autowrap_mode = TextServer.AUTOWRAP_OFF
	_message.position = Vector2(100, 256)
	_message.size = Vector2(270, 10)
	parent.move_child(_message, -1)
	# The tabs hang on the frame, over the wheel.
	var root: Node = parent.get_parent()
	for other: Page in _tabs:
		root.move_child(_tabs[other], -1)


func _build_frame(parent: Control) -> void:
	var side: Vector2 = Vector2(FRAME_SIDE + 4.0, SCREEN.size.y)
	for rect: Rect2 in [
		Rect2(Vector2(-4, 0), side),
		Rect2(Vector2(SCREEN.size.x - FRAME_SIDE, 0), side),
		TOP_BAR,
		BOTTOM_BAR
	]:
		_plank(parent, rect)
	_points = label("", BookArt.GOLD_RING)
	parent.add_child(_points)
	_points.position = Vector2(364, 9)
	_points.size = Vector2(108, 10)
	_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_find = LineEdit.new()
	_find.placeholder_text = "F: find"
	_find.text_changed.connect(_on_find_changed)
	_find.text_submitted.connect(_on_find_submitted)
	parent.add_child(_find)
	_find.position = Vector2(10, 254)
	_find.size = Vector2(80, 14)
	_reset_button = UiTheme.small_button(parent, "Refund all", Rect2(414, 254, 56, 14))
	_reset_button.pressed.connect(_reset)


func _plank(parent: Control, rect: Rect2) -> void:
	var plank: NinePatchRect = NinePatchRect.new()
	plank.texture = BookArt.SHEET
	plank.region_rect = BookSheet.PLANK
	for edge: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		plank.set_patch_margin(edge, BookSheet.PATCH_MARGIN)
	plank.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	plank.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	parent.add_child(plank)
	plank.position = rect.position
	plank.size = rect.size


func _build_card(parent: Control) -> void:
	_card = Panel.new()
	parent.add_child(_card)
	_card.position = CARD.position
	_card.size = CARD.size
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = _card_line(5, Paper.ACCENT)
	_kind = _card_line(15, Paper.DIM)
	_effect = _card_line(28, Paper.INK)
	_status = _card_line(61, Paper.GOOD)


func _card_line(y: float, color: Color) -> Label:
	var line: Label = label("", color)
	line.position = Vector2(8, y)
	_card.add_child(line)
	return line


func _on_open() -> void:
	_find.text = ""
	view.show_book(character().talents)
	say(HINT if Input.get_connected_joypads().is_empty() else HINT_PAD)
	view.grab_focus.call_deferred()
	_refresh()


## The bottom bar is wood, so news is written light on it.
func say(text: String, color: Color = Paper.DIM) -> void:
	var light: Dictionary[Color, Color] = {Paper.GOOD: UiTheme.GOOD, Paper.BAD: Color("ff9d8a")}
	super.say(text, light.get(color, PixelText.CREAM))


func _refresh() -> void:
	var talents: TalentBook = character().talents
	var wheel: TalentWheel = talents.wheel
	var free: int = talents.points_free()
	_points.text = "%d of %d points left" % [free, talents.points_total()]
	var talent: TalentData = wheel.talents[view.spot]
	var wedge: int = wheel.wedges[view.spot]
	_name.text = talent.display_name
	_kind.text = "%s, %s" % [KIND_NAMES[talent.kind], wheel.wedge_names[wedge]]
	_effect.text = "\n".join(UiTheme.wrap(talent.description, CARD.size.x - 16.0))
	if talent.kind == TalentData.Kind.SMALL:
		_effect.text = "Leads on to stronger talents."
	var reason: String = talents.block_reason(view.spot)
	var good: bool = reason == ""
	if talent.kind == TalentData.Kind.START:
		_status.text = "" if talents.has(view.spot) else reason
	elif talents.has(view.spot):
		_status.text = "Taken. Pick again to refund."
		good = true
	elif good:
		var price: int = talents.path_to(view.spot).size()
		_status.text = "Take for %d point%s" % [price, "" if price == 1 else "s"]
	else:
		_status.text = reason
	_status.add_theme_color_override(&"font_color", Paper.GOOD if good else Paper.BAD)


## Takes the talent and the path to it, or gives it back.
func _pick(spot: int) -> void:
	var talents: TalentBook = character().talents
	var talent: TalentData = talents.wheel.talents[spot]
	if talent.kind == TalentData.Kind.START:
		return
	if talents.has(spot):
		var freed: int = talents.refund(spot)
		Audio.play(&"talent_back")
		say("Refunded %d point%s." % [freed, "" if freed == 1 else "s"])
	elif talents.learn(spot):
		Audio.play(&"talent")
		say("Learned %s." % talent.display_name, Paper.GOOD)
	else:
		say(talents.block_reason(spot) + ".", Paper.BAD)
	view.refresh()
	_refresh()


func _reset() -> void:
	character().talents.reset()
	Audio.play(&"talent_back")
	say("All points refunded.")
	view.refresh()
	_refresh()


# --- Find ---------------------------------------------------------------


func _on_find_changed(text: String) -> void:
	var wheel: TalentWheel = character().talents.wheel
	var found: PackedInt32Array = []
	for spot: int in wheel.size():
		var talent: TalentData = wheel.talents[spot]
		var words: String = (talent.display_name + " " + talent.description).to_lower()
		if text.length() >= 2 and words.contains(text.to_lower()):
			if wheel.is_open_to(spot, character().class_data.id):
				found.append(spot)
	view.matches = found
	view.queue_redraw()


## Enter jumps to the next match and gives the keys back to the wheel.
func _on_find_submitted(_text: String) -> void:
	view.grab_focus()
	if view.matches.is_empty():
		say("Nothing found.", Paper.BAD)
		return
	var next: int = (view.matches.find(view.spot) + 1) % view.matches.size()
	view.select(view.matches[next])


# --- Input --------------------------------------------------------------


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _find.has_focus():
		if event.is_action_pressed(&"ui_cancel"):
			view.grab_focus()
			get_viewport().set_input_as_handled()
		return
	if _move(event) or _command(event):
		get_viewport().set_input_as_handled()


func _move(event: InputEvent) -> bool:
	if event is InputEventJoypadMotion:
		var stick: Vector2 = Input.get_vector(
			&"move_left", &"move_right", &"move_up", &"move_down", 0.5
		)
		if stick == Vector2.ZERO:
			_stick_held = false
		elif not _stick_held:
			_stick_held = true
			view.step(stick.normalized())
		return stick != Vector2.ZERO
	for action: StringName in DIRECTIONS:
		if event.is_action_pressed(action, true):
			view.step(DIRECTIONS[action])
			return true
	return false


func _command(event: InputEvent) -> bool:
	var key: InputEventKey = event as InputEventKey
	var code: Key = key.keycode if key != null and key.pressed else KEY_NONE
	var pulled: bool = event is InputEventJoypadMotion
	if event.is_action_pressed(&"ui_accept"):
		_pick(view.spot)
	elif (
		code in [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD]
		or (pulled and ClassSkills.is_press(event, &"skill_3"))
	):
		view.zoom_by(WheelView.ZOOM_STEP)
	elif (
		code in [KEY_MINUS, KEY_KP_SUBTRACT] or (pulled and ClassSkills.is_press(event, &"skill_1"))
	):
		view.zoom_by(1.0 / WheelView.ZOOM_STEP)
	elif code == KEY_F:
		_find.grab_focus()
	elif not pulled and event.is_action_pressed(&"skill_1"):
		turn_to(Page.SKILLS)
	else:
		return false
	return true
