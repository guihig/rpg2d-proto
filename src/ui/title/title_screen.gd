class_name TitleScreen
extends Control
## Title screen: Continue (the slot saved last), New Game -> a slot -> class select ->
## character creator (CharacterCreator), Load (a slot), Settings (SettingsScreen), Quit.
## Built in code so it stays in sync with GameState.CLASSES automatically.

const TITLE: String = "RPG2D"
const CHART_SIZE: Vector2 = Vector2(300, 220)

var _menu: VBoxContainer
var _class_select: GridContainer
var _creator: CharacterCreator
var _info: Label
var _settings: SettingsScreen
var _time: float = 0.0
var _in_slots: bool = false
var _chart: ChartArt


func _ready() -> void:
	theme = Paper.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_chart = ChartArt.new()
	_settings = SettingsScreen.new()
	_settings.closed.connect(_show_menu)
	add_child(_settings)
	_build_menu()
	_build_class_select()
	_creator = CharacterCreator.new()
	_creator.confirmed.connect(_start_new_game)
	_creator.cancelled.connect(_show_class_select)
	add_child(_creator)
	_show_menu()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PixelText.INK)
	if _creator == null or not _creator.visible:
		_draw_chart()
	# Drifting embers.
	for i: int in 40:
		var x: float = fposmod(i * 53.7 + _time * (6.0 + i % 5), size.x)
		var y: float = fposmod(i * 97.3 - _time * (10.0 + i % 7), size.y)
		draw_rect(Rect2(roundf(x), roundf(y), 1, 1), Color(HeroBar.GOLD, 0.15 + (i % 4) * 0.1))
	if _creator != null and _creator.visible:
		return
	var bob: float = roundf(sin(_time * 2.0) * 2.0)
	# The title hangs on a plank, like Haven's signs.
	var sign_at: Vector2 = Vector2(180, 32 + bob)
	draw_style_box(BookArt.patch(BookSheet.PLANK), Rect2(sign_at, Vector2(120, 26)))
	PixelText.draw_title(self, sign_at + Vector2(60, 18), TITLE, HeroBar.GOLD)
	PixelText.draw(
		self,
		Vector2(size.x / 2.0, 72),
		"working title, prototype build",
		PixelText.CREAM,
		PixelText.Align.CENTER
	)


## Every land on the sea chart behind the menu, drifting a little, under a dark wash so
## the buttons read.
func _draw_chart() -> void:
	var drift: Vector2 = Vector2(sin(_time * 0.05) * 6.0, cos(_time * 0.04) * 4.0).round()
	var chart: Rect2 = Rect2(Vector2(90, 26) + drift, CHART_SIZE)
	_chart.draw_sea(self, chart)
	for id: StringName in Lands.ALL:
		_chart.draw_land(self, chart, id)
	draw_rect(Rect2(Vector2.ZERO, size), Color(PixelText.INK, 0.62))


func _unhandled_input(event: InputEvent) -> void:
	if (_class_select.visible or _in_slots) and event.is_action_pressed(&"ui_cancel"):
		_back_to_menu()
		get_viewport().set_input_as_handled()


# --- Main menu ----------------------------------------------------------


func _build_menu() -> void:
	if _menu == null:
		_menu = VBoxContainer.new()
		add_child(_menu)
	_clear_menu(Vector2(180, 104), 120.0)
	_in_slots = false
	var latest: String = SaveManager.latest_slot()
	if latest != "":
		_menu.add_child(_button("Continue", _load_slot.bind(latest)))
	_menu.add_child(_button("New Game", _show_slots.bind(true)))
	if latest != "":
		_menu.add_child(_button("Load", _show_slots.bind(false)))
	_menu.add_child(_button("Settings", _settings.open))
	_menu.add_child(_button("Quit", get_tree().quit))


func _clear_menu(at: Vector2, width: float) -> void:
	for child: Node in _menu.get_children():
		_menu.remove_child(child)
		child.queue_free()
	_menu.position = at
	_menu.custom_minimum_size = Vector2(width, 0)
	_menu.size = _menu.custom_minimum_size


## The three save slots: `fresh` to start a hero in one, otherwise to load one.
func _show_slots(fresh: bool) -> void:
	_clear_menu(Vector2(120, 96), 240.0)
	_in_slots = true
	_menu.add_child(_heading("Start in which slot?" if fresh else "Load which hero?"))
	for i: int in SaveManager.SLOTS.size():
		var slot_id: String = SaveManager.SLOTS[i]
		var info: Dictionary = SaveManager.peek(slot_id)
		var pick: Callable = (
			_pick_new_slot.bind(slot_id, info) if fresh else _load_slot.bind(slot_id)
		)
		var button: Button = _button(slot_text(i, info), pick)
		button.disabled = not fresh and info.is_empty()
		_menu.add_child(button)
	_menu.add_child(_button("Back", _back_to_menu))
	for child: Node in _menu.get_children():
		if child is Button and not (child as Button).disabled:
			(child as Button).grab_focus()
			break


## "2  Ranger, level 14  The Amberlands" or "3  (empty)".
static func slot_text(index: int, info: Dictionary) -> String:
	if info.is_empty():
		return "%d  (empty)" % (index + 1)
	var class_data: ClassData = GameState.get_class_data(StringName(info.class_id))
	var name: String = class_data.display_name if class_data != null else String(info.class_id)
	var land: String = Lands.title(StringName(info.land)) if info.land != "" else ""
	return "%d  %s, level %d  %s" % [index + 1, name, info.level, land]


## A hero already in the slot is lost if you start anew there, so ask first.
func _pick_new_slot(slot_id: String, info: Dictionary) -> void:
	if info.is_empty():
		SaveManager.slot = slot_id
		_show_class_select()
		return
	_clear_menu(Vector2(120, 104), 240.0)
	_menu.add_child(_heading("Replace this hero?"))
	_menu.add_child(_heading(slot_text(SaveManager.SLOTS.find(slot_id), info)))
	_menu.add_child(_button("Keep it", _show_slots.bind(true)))
	_menu.add_child(_button("Start anew", _start_in.bind(slot_id)))
	(_menu.get_child(2) as Button).grab_focus()


func _start_in(slot_id: String) -> void:
	SaveManager.slot = slot_id
	_show_class_select()


func _heading(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override(&"font_color", PixelText.CREAM)
	return label


func _back_to_menu() -> void:
	_build_menu()
	_show_menu()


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


func _load_slot(slot_id: String) -> void:
	SaveManager.slot = slot_id
	if SaveManager.load_game() == OK:
		GameState.spawn_point = Overworld.SAVED_SPAWN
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
	_info.add_theme_color_override(&"font_color", PixelText.CREAM)
	add_child(_info)


## Compact card: portrait on the left; name, stats and blurb on the right.
func _class_card(class_data: ClassData) -> Button:
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(144, 78)
	card.add_theme_stylebox_override(&"normal", BookArt.patch(BookSheet.CARD))
	card.pressed.connect(_open_creator.bind(class_data))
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
	box.add_child(_label(class_data.display_name, Paper.ACCENT))
	var stats: StatBlock = class_data.base_stats
	var main_stat: String = "MAG" if class_data.attack_stat == &"magic" else "ATK"
	var main_value: int = stats.magic if class_data.attack_stat == &"magic" else stats.attack
	box.add_child(
		_label(
			"HP %d %s %d DEF %d" % [stats.max_hp, main_stat, main_value, stats.defense], Paper.INK
		)
	)
	var description: Label = _label(class_data.description, Paper.INK)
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


func _open_creator(class_data: ClassData) -> void:
	_menu.visible = false
	_class_select.visible = false
	_info.visible = false
	_creator.open(class_data)


func _start_new_game(
	class_id: StringName, body: Appearance = null, home: StringName = Lands.HOME
) -> void:
	if SceneRouter.is_busy():
		return
	GameState.reseed()
	GameState.new_character(class_id, body)
	GameState.character.land = home
	SaveManager.save_game()
	SceneRouter.change_scene(GameState.start_scene())
