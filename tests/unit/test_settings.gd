extends GutTest
## Save slots, key bindings and the window setting.

const SCRATCH: String = "user://test_settings/"

var _old_dir: String
var _old_slot: String
var _old_keys: String


func before_each() -> void:
	_old_dir = SaveManager.save_dir
	_old_slot = SaveManager.slot
	_old_keys = KeyBindings.path
	SaveManager.save_dir = SCRATCH
	KeyBindings.path = SCRATCH + "settings.cfg"
	DirAccess.make_dir_recursive_absolute(SCRATCH)
	for file: String in DirAccess.get_files_at(SCRATCH):
		DirAccess.remove_absolute(SCRATCH + file)


func after_each() -> void:
	KeyBindings.reset()
	SaveManager.save_dir = _old_dir
	SaveManager.slot = _old_slot
	KeyBindings.path = _old_keys


func test_slots_are_apart_and_peek_shows_the_hero() -> void:
	GameState.new_character(&"ranger")
	GameState.character.level = 7
	SaveManager.slot = "slot_2"
	assert_eq(SaveManager.save_game(), OK)
	assert_true(SaveManager.peek("slot_1").is_empty())
	var info: Dictionary = SaveManager.peek("slot_2")
	assert_eq(info.class_id, "ranger")
	assert_eq(info.level, 7)
	assert_eq(SaveManager.latest_slot(), "slot_2")
	assert_string_contains(TitleScreen.slot_text(1, info), "level 7")
	assert_string_contains(TitleScreen.slot_text(2, {}), "empty")


func test_a_taken_key_moves_to_the_old_one() -> void:
	var attack: String = KeyBindings.key_name(&"attack")
	var dodge: String = KeyBindings.key_name(&"dodge")
	var dodge_key: Key = _keys(&"dodge")[0]
	var taken: StringName = KeyBindings.bind(&"attack", dodge_key)
	assert_eq(taken, &"dodge")
	assert_eq(KeyBindings.key_name(&"attack"), dodge)
	assert_eq(KeyBindings.key_name(&"dodge"), attack)
	assert_true(InputMap.action_has_event(&"attack", _mouse(MOUSE_BUTTON_LEFT)), "the mouse stays")


func test_keys_are_saved_and_reset() -> void:
	var up: String = KeyBindings.key_name(&"move_up")
	KeyBindings.bind(&"move_up", KEY_I)
	KeyBindings.save()
	KeyBindings.reset()
	assert_eq(KeyBindings.key_name(&"move_up"), up)
	var file: ConfigFile = ConfigFile.new()
	file.load(KeyBindings.path)
	file.set_value(KeyBindings.SECTION, "move_up", KEY_I)
	file.save(KeyBindings.path)
	KeyBindings.load_saved()
	assert_eq(KeyBindings.key_name(&"move_up"), "I")
	assert_eq(_keys(&"move_up").size(), 2, "the arrow key stays too")


func test_the_window_choice_is_kept() -> void:
	var old: String = DisplayMode.path
	DisplayMode.path = SCRATCH + "settings.cfg"
	assert_eq(DisplayMode.saved(), DisplayMode.DEFAULT)
	DisplayMode.save(DisplayMode.FULL)
	assert_eq(DisplayMode.saved(), DisplayMode.FULL)
	DisplayMode.path = old


func _keys(action: StringName) -> Array[Key]:
	var out: Array[Key] = []
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			out.append((event as InputEventKey).physical_keycode)
	return out


func _mouse(button: MouseButton) -> InputEventMouseButton:
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = button
	return click
