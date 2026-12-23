class_name TalentScreen
extends MenuScreen
## The talent wheel, full screen: pick a talent to see its price and path, pick
## it again to take it (with the path) or give it back. A second page lists the
## class skills (keys 1–3) as the talents tune them.
## Arrows/stick: move · Enter/click: take or refund · +/- or wheel: zoom ·
## F: find · 1: skills · T/Esc: close.

const SCREEN: Rect2 = Rect2(0, 0, 480, 270)
const CARD: Rect2 = Rect2(6, 192, 176, 72)
const HINT: String = "Enter/click: take or refund  ·  +/-: zoom  ·  F: find  ·  Esc: close"
const HINT_PAD: String = "A: take or refund  ·  LB/RB: zoom  ·  LT: skills  ·  B: close"
const TOP_BAR: float = 24.0
const HINT_BAR: Rect2 = Rect2(182, 252, 298, 18)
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
var _header: Label
var _points: Label
var _card: Panel
var _name: Label
var _kind: Label
var _effect: Label
var _status: Label
var _find: LineEdit
var _skill_page: Panel
var _skill_rows: VBoxContainer
var _page_button: Button
var _reset_button: Button
## Stick held over: one step per push.
var _stick_held: bool = false


func _build(parent: Control) -> void:
	parent.position = SCREEN.position
	parent.size = SCREEN.size
	view = WheelView.new()
	parent.add_child(view)
	view.position = Vector2.ZERO
	view.size = SCREEN.size
	view.selected.connect(func(_spot: int) -> void: _refresh())
	view.picked.connect(_pick)
	_build_top(parent)
	_build_card(parent)
	_build_skill_page(parent)
	_message.position = Vector2(188, 255)
	parent.move_child(_message, -1)


func _build_top(parent: Control) -> void:
	_bar(parent, Rect2(0, 0, SCREEN.size.x, TOP_BAR))
	_bar(parent, HINT_BAR)
	_header = label("", UiTheme.ACCENT)
	_header.position = Vector2(8, 5)
	parent.add_child(_header)
	_points = label("", UiTheme.GOOD)
	_points.position = Vector2(122, 5)
	parent.add_child(_points)
	_find = LineEdit.new()
	_find.placeholder_text = "F: find"
	_find.add_theme_stylebox_override(&"normal", UiTheme.box(UiTheme.BG, UiTheme.BORDER, 1, 4, 0))
	_find.text_changed.connect(_on_find_changed)
	_find.text_submitted.connect(_on_find_submitted)
	parent.add_child(_find)
	_find.position = Vector2(272, 4)
	_find.size = Vector2(80, 14)
	_page_button = UiTheme.small_button(parent, "1: Skills", Rect2(356, 4, 50, 14))
	_page_button.pressed.connect(_flip_page)
	_reset_button = UiTheme.small_button(parent, "Refund all", Rect2(410, 4, 62, 14))
	_reset_button.pressed.connect(_reset)


## A dark strip so text never sits on top of the wheel.
func _bar(parent: Control, rect: Rect2) -> void:
	var bar: ColorRect = ColorRect.new()
	bar.color = WheelView.DARK
	parent.add_child(bar)
	bar.position = rect.position
	bar.size = rect.size


func _build_card(parent: Control) -> void:
	_card = Panel.new()
	parent.add_child(_card)
	_card.position = CARD.position
	_card.size = CARD.size
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = _card_line(3, UiTheme.ACCENT)
	_kind = _card_line(14, UiTheme.TEXT_DIM)
	_effect = _card_line(26, UiTheme.TEXT)
	_status = _card_line(58, UiTheme.GOOD)


func _card_line(y: float, color: Color) -> Label:
	var line: Label = label("", color)
	line.position = Vector2(6, y)
	line.add_theme_constant_override(&"line_spacing", -1)
	_card.add_child(line)
	return line


func _build_skill_page(parent: Control) -> void:
	_skill_page = Panel.new()
	parent.add_child(_skill_page)
	_skill_page.position = Vector2(20, 26)
	_skill_page.size = Vector2(440, 222)
	_skill_page.add_theme_stylebox_override(&"panel", UiTheme.box(UiTheme.BG, UiTheme.BORDER))
	_skill_rows = VBoxContainer.new()
	_skill_rows.position = Vector2(10, 10)
	_skill_rows.add_theme_constant_override(&"separation", 10)
	_skill_page.add_child(_skill_rows)


func _on_open() -> void:
	_find.text = ""
	view.show_book(character().talents)
	_show_skills(false)


func is_showing_skills() -> bool:
	return _skill_page.visible


func _flip_page() -> void:
	_show_skills(not _skill_page.visible)


func _show_skills(on: bool) -> void:
	_skill_page.visible = on
	_card.visible = not on
	_page_button.text = "1: Talents" if on else "1: Skills"
	if on:
		_fill_skills()
		say("1: talents  ·  Esc: close")
	else:
		say(HINT if Input.get_connected_joypads().is_empty() else HINT_PAD)
		view.grab_focus.call_deferred()
	_refresh()


## The class's three skills with the talents applied, and which ones apply.
func _fill_skills() -> void:
	for child: Node in _skill_rows.get_children():
		child.queue_free()
	var c: Character = character()
	for slot: int in c.class_data.skills.size():
		var skill: SkillData = c.talents.tuned_skill(c.class_data.skills[slot])
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 6)
		var icon: TextureRect = TextureRect.new()
		icon.texture = skill.icon
		icon.custom_minimum_size = Vector2(16, 16)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		var unlocked: bool = c.level >= skill.unlock_level
		if not unlocked:
			icon.modulate = Color(0.4, 0.4, 0.45)
		row.add_child(icon)
		var status: String = "" if unlocked else "  (unlocks at level %d)" % skill.unlock_level
		var column: VBoxContainer = VBoxContainer.new()
		column.add_child(
			label(
				"[%d] %s%s\n%s" % [slot + 1, skill.summary(), status, skill.description],
				UiTheme.TEXT if unlocked else UiTheme.TEXT_DIM
			)
		)
		var names: PackedStringArray = _talents_on(skill)
		if not names.is_empty():
			var lines: PackedStringArray = UiTheme.wrap("Talents: " + ", ".join(names), 390.0)
			column.add_child(label("\n".join(lines), UiTheme.GOOD))
		row.add_child(column)
		_skill_rows.add_child(row)


func _talents_on(skill: SkillData) -> PackedStringArray:
	var names: PackedStringArray = []
	for talent: TalentData in character().talents.taken_talents():
		if talent.changes_skill(skill):
			names.append("%s (%s)" % [talent.display_name, talent.description.trim_suffix(".")])
	return names


func _refresh() -> void:
	var talents: TalentBook = character().talents
	var wheel: TalentWheel = talents.wheel
	var free: int = talents.points_free()
	_header.text = "%s · talent wheel" % talents.class_data.display_name
	_points.text = "%d of %d points left" % [free, talents.points_total()]
	var talent: TalentData = wheel.talents[view.spot]
	var wedge: int = wheel.wedges[view.spot]
	_name.text = talent.display_name
	_kind.text = "%s · %s" % [KIND_NAMES[talent.kind], wheel.wedge_names[wedge]]
	_effect.text = "\n".join(UiTheme.wrap(talent.description, CARD.size.x - 14.0))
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
	_status.add_theme_color_override(&"font_color", UiTheme.GOOD if good else UiTheme.BAD)


## Takes the talent and the path to it, or gives it back.
func _pick(spot: int) -> void:
	var talents: TalentBook = character().talents
	var talent: TalentData = talents.wheel.talents[spot]
	if talent.kind == TalentData.Kind.START:
		return
	if talents.has(spot):
		var freed: int = talents.refund(spot)
		say("Refunded %d point%s." % [freed, "" if freed == 1 else "s"])
	elif talents.learn(spot):
		say("Learned %s." % talent.display_name, UiTheme.GOOD)
	else:
		say(talents.block_reason(spot) + ".", UiTheme.BAD)
	view.refresh()
	_refresh()


func _reset() -> void:
	character().talents.reset()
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
		say("Nothing found.", UiTheme.BAD)
		return
	var next: int = (view.matches.find(view.spot) + 1) % view.matches.size()
	view.select(view.matches[next])


# --- Input --------------------------------------------------------------


func _input(event: InputEvent) -> void:
	if not visible or _skill_page.visible:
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
	var pad: InputEventJoypadButton = event as InputEventJoypadButton
	var button: JoyButton = pad.button_index if pad != null and pad.pressed else JOY_BUTTON_INVALID
	if event.is_action_pressed(&"ui_accept"):
		_pick(view.spot)
	elif code in [KEY_PLUS, KEY_EQUAL, KEY_KP_ADD] or button == JOY_BUTTON_RIGHT_SHOULDER:
		view.zoom_by(WheelView.ZOOM_STEP)
	elif code in [KEY_MINUS, KEY_KP_SUBTRACT] or button == JOY_BUTTON_LEFT_SHOULDER:
		view.zoom_by(1.0 / WheelView.ZOOM_STEP)
	elif code == KEY_F:
		_find.grab_focus()
	else:
		return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if visible and ClassSkills.is_press(event, &"skill_1"):
		_flip_page()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"talents"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)
