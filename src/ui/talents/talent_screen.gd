class_name TalentScreen
extends MenuScreen
## The class talent branch: one point per level above 1. Nodes unlock in
## order; each shows its rank, effect and what it still needs. A second page
## lists the class skills (keys 1–3) and when they unlock.
## Enter/click: learn · Reset button: refund all points · T/Esc: close.

var _header: Label
var _points: Label
var _rows: VBoxContainer
var _buttons: Array[Button] = []
var _skill_rows: VBoxContainer
var _page_button: Button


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
	_skill_rows = VBoxContainer.new()
	_skill_rows.position = Vector2(8, 20)
	_skill_rows.add_theme_constant_override(&"separation", 6)
	parent.add_child(_skill_rows)
	_page_button = UiTheme.small_button(parent, "1: Skills", Rect2(186, 3, 60, 13))
	_page_button.pressed.connect(_flip_page)


func _on_open() -> void:
	for child: Node in _rows.get_children():
		child.queue_free()
	_buttons.clear()
	var class_data: ClassData = character().class_data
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
	_fill_skills()
	_show_skills(false)
	say("Enter/click: learn  ·  1: skills  ·  T/Esc: close")


func is_showing_skills() -> bool:
	return _skill_rows.visible


func _flip_page() -> void:
	_show_skills(not _skill_rows.visible)


func _show_skills(on: bool) -> void:
	_skill_rows.visible = on
	_rows.visible = not on
	_points.visible = not on
	_page_button.text = "1: Talents" if on else "1: Skills"
	var class_data: ClassData = character().class_data
	_header.text = (
		"%s · skills (keys 1–3)" % class_data.display_name
		if on
		else "%s · %s talents" % [class_data.display_name, class_data.talent_branch_name]
	)
	if not on and not _buttons.is_empty():
		_buttons[0].grab_focus.call_deferred()


## The class's three skills: icon, key, cost, cooldown, unlock level, effect.
func _fill_skills() -> void:
	for child: Node in _skill_rows.get_children():
		child.queue_free()
	var c: Character = character()
	for slot: int in c.class_data.skills.size():
		var skill: SkillData = c.class_data.skills[slot]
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
		var text: Label = label(
			"[%d] %s%s\n%s" % [slot + 1, skill.summary(), status, skill.description],
			UiTheme.TEXT if unlocked else UiTheme.TEXT_DIM
		)
		row.add_child(text)
		_skill_rows.add_child(row)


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
	if visible and event.is_action_pressed(&"skill_1"):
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
