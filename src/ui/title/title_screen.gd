extends Control
## Title screen: Continue (if a save exists), New Game -> class select, Quit.
## Built in code so it stays in sync with GameState.CLASSES automatically.

const TITLE: String = "RPG2D"

var _menu: VBoxContainer
var _class_select: GridContainer
var _info: Label
var _time: float = 0.0


func _ready() -> void:
	theme = UiTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_menu()
	_build_class_select()
	_show_menu()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiTheme.BG)
	# Drifting embers.
	for i: int in 40:
		var x: float = fposmod(i * 53.7 + _time * (6.0 + i % 5), size.x)
		var y: float = fposmod(i * 97.3 - _time * (10.0 + i % 7), size.y)
		draw_rect(Rect2(roundf(x), roundf(y), 1, 1), Color(UiTheme.ACCENT, 0.15 + (i % 4) * 0.1))
	var bob: float = roundf(sin(_time * 2.0) * 2.0)
	UiTheme.draw_text(
		self, Vector2(0, 52 + bob), TITLE, UiTheme.ACCENT, 16, HORIZONTAL_ALIGNMENT_CENTER, size.x
	)
	UiTheme.draw_text(
		self,
		Vector2(0, 66),
		"working title  ·  prototype build",
		UiTheme.TEXT_DIM,
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_CENTER,
		size.x
	)


func _unhandled_input(event: InputEvent) -> void:
	if _class_select.visible and event.is_action_pressed(&"ui_cancel"):
		_show_menu()
		get_viewport().set_input_as_handled()


# --- Main menu ----------------------------------------------------------


func _build_menu() -> void:
	if _menu == null:
		_menu = VBoxContainer.new()
		_menu.position = Vector2(180, 104)
		_menu.custom_minimum_size = Vector2(120, 0)
		add_child(_menu)
	for child: Node in _menu.get_children():
		_menu.remove_child(child)
		child.queue_free()
	if SaveManager.has_save():
		_menu.add_child(_button("Continue", _on_continue))
	_menu.add_child(_button("New Game", _show_class_select))
	if GameState.side_view:
		_menu.add_child(_button("Back to Top-down", _toggle_mode))
	else:
		_menu.add_child(_button("Side-view (prototype)", _toggle_mode))
	_menu.add_child(_button("Quit", get_tree().quit))


## Switches between the top-down game and the side-view prototype (own save).
func _toggle_mode() -> void:
	GameState.set_side_view(not GameState.side_view)
	_build_menu()
	_show_menu()
	if GameState.side_view:
		_info.visible = true
		_info.text = "Side-view: jump Space/K · dash Shift/L · W/S + attack aims up/down"


func _button(text: String, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 16)
	button.pressed.connect(callback)
	button.mouse_entered.connect(button.grab_focus)
	return button


func _show_menu() -> void:
	_menu.visible = true
	_class_select.visible = false
	_info.visible = false
	(_menu.get_child(0) as Button).grab_focus()


func _on_continue() -> void:
	if SaveManager.load_game() == OK:
		GameState.side_checkpoint = Vector2.INF
		SceneRouter.change_scene(GameState.start_scene())
	else:
		_info.visible = true
		_info.text = "The save could not be loaded."


# --- Class select -------------------------------------------------------


func _build_class_select() -> void:
	_class_select = GridContainer.new()
	_class_select.columns = 3
	_class_select.position = Vector2(18, 80)
	_class_select.add_theme_constant_override(&"h_separation", 6)
	_class_select.add_theme_constant_override(&"v_separation", 6)
	add_child(_class_select)
	for class_data: ClassData in GameState.all_classes():
		_class_select.add_child(_class_card(class_data))
	_info = Label.new()
	_info.position = Vector2(48, 250)
	_info.size = Vector2(384, 12)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.add_theme_color_override(&"font_color", UiTheme.TEXT_DIM)
	add_child(_info)


## Compact card: portrait on the left; name, stats and blurb on the right.
func _class_card(class_data: ClassData) -> Button:
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(144, 78)
	card.pressed.connect(_start_new_game.bind(class_data.id))
	card.mouse_entered.connect(card.grab_focus)
	card.focus_entered.connect(_on_card_focused.bind(class_data))

	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 4
	row.offset_top = 4
	row.offset_right = -4
	row.offset_bottom = -4
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)

	var portrait: TextureRect = TextureRect.new()
	portrait.texture = class_data.sprite
	portrait.custom_minimum_size = Vector2(24, 24)
	portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 0)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(box)
	box.add_child(_label(class_data.display_name, UiTheme.ACCENT))
	var stats: StatBlock = class_data.base_stats
	var main_stat: String = "MAG" if class_data.attack_stat == &"magic" else "ATK"
	var main_value: int = stats.magic if class_data.attack_stat == &"magic" else stats.attack
	box.add_child(
		_label(
			"HP %d %s %d DEF %d" % [stats.max_hp, main_stat, main_value, stats.defense],
			UiTheme.TEXT
		)
	)
	var description: Label = _label(class_data.description, UiTheme.TEXT_DIM)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size = Vector2(108, 0)
	box.add_child(description)
	return card


func _label(text: String, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override(&"font_color", color)
	return label


func _show_class_select() -> void:
	_menu.visible = false
	_class_select.visible = true
	_info.visible = true
	_info.text = "Choose a class  ·  Esc: back"
	(_class_select.get_child(0) as Button).grab_focus()


func _on_card_focused(class_data: ClassData) -> void:
	var weapons: PackedStringArray = []
	for weapon_type: StringName in class_data.allowed_weapon_types:
		weapons.append(String(weapon_type).capitalize())
	_info.text = "%s gear: %s   ·   Esc: back" % [class_data.display_name, ", ".join(weapons)]


func _start_new_game(class_id: StringName) -> void:
	if SceneRouter.is_busy():
		return
	GameState.reseed()
	GameState.new_character(class_id)
	GameState.side_checkpoint = Vector2.INF
	SaveManager.save_game()
	SceneRouter.change_scene(GameState.start_scene())
