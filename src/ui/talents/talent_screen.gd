class_name TalentScreen
extends MenuScreen
## The class talent branch: one point per level above 1. Nodes unlock in
## order; each shows its rank, effect and what it still needs.
## Enter/click: learn · Reset button: refund all points · T/Esc: close.

var _header: Label
var _points: Label
var _rows: VBoxContainer
var _buttons: Array[Button] = []


func _build(parent: Control) -> void:
	_header = label("", UiTheme.ACCENT)
	_header.position = Vector2(8, 4)
	parent.add_child(_header)
	_points = label("", UiTheme.GOOD)
	_points.position = Vector2(250, 4)
	_points.size = Vector2(150, 12)
	_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parent.add_child(_points)
	_rows = VBoxContainer.new()
	_rows.position = Vector2(8, 20)
	_rows.add_theme_constant_override(&"separation", 3)
	parent.add_child(_rows)


func _on_open() -> void:
	for child: Node in _rows.get_children():
		child.queue_free()
	_buttons.clear()
	var class_data: ClassData = character().class_data
	_header.text = "%s · %s talents" % [class_data.display_name, class_data.talent_branch_name]
	for i: int in class_data.talents.size():
		var button: Button = Button.new()
		button.custom_minimum_size = Vector2(392, 30)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_learn.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_rows.add_child(button)
		_buttons.append(button)
	var reset: Button = Button.new()
	reset.text = "Reset talents (refund all points)"
	reset.custom_minimum_size = Vector2(392, 16)
	reset.pressed.connect(_reset)
	reset.mouse_entered.connect(reset.grab_focus)
	_rows.add_child(reset)
	_refresh()
	if not _buttons.is_empty():
		_buttons[0].grab_focus.call_deferred()
	say("Enter/click: learn  ·  T/Esc: close")


func _refresh() -> void:
	var c: Character = character()
	_points.text = (
		"%d point%s to spend"
		% [c.talents.points_free(), "" if c.talents.points_free() == 1 else "s"]
	)
	for i: int in _buttons.size():
		var talent: TalentData = c.class_data.talents[i]
		var rank: int = c.talents.rank(talent.id)
		var reason: String = c.talents.block_reason(talent)
		var status: String = "" if reason == "" or reason == "No points" else "  (%s)" % reason
		_buttons[i].text = (
			"%s  %d/%d%s\n%s"
			% [talent.display_name, rank, talent.max_rank, status, talent.description]
		)
		var color: Color = UiTheme.TEXT
		if rank >= talent.max_rank:
			color = UiTheme.ACCENT
		elif rank > 0:
			color = UiTheme.GOOD
		elif reason != "" and reason != "No points":
			color = UiTheme.TEXT_DIM
		for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color"]:
			_buttons[i].add_theme_color_override(state, color)


func _learn(index: int) -> void:
	var c: Character = character()
	var talent: TalentData = c.class_data.talents[index]
	var reason: String = c.talents.block_reason(talent)
	if c.talents.learn(talent):
		say(
			(
				"Learned %s (%d/%d)."
				% [talent.display_name, c.talents.rank(talent.id), talent.max_rank]
			),
			UiTheme.GOOD
		)
	else:
		say(reason + ".", UiTheme.BAD)
	_refresh()


func _reset() -> void:
	character().talents.reset()
	say("All points refunded.", UiTheme.TEXT_DIM)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"talents"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)
