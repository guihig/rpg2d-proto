class_name KeyBindings
extends RefCounted
## Which keyboard key does what, for the actions on the settings page. A new key
## replaces the action's first keyboard key (the arrows, mouse and gamepad stay); an
## action that had that key gets the old one, so nothing is left without a key. Kept in
## user://settings.cfg (physical keycodes), applied over project.godot's map at start.

const SECTION: String = "keys"
## [action, what the page calls it]
const ACTIONS: Array[Array] = [
	[&"move_up", "move up"],
	[&"move_down", "move down"],
	[&"move_left", "move left"],
	[&"move_right", "move right"],
	[&"attack", "attack"],
	[&"shoot", "shoot"],
	[&"dodge", "dodge"],
	[&"interrupt", "interrupt"],
	[&"skill_1", "skill 1"],
	[&"skill_2", "skill 2"],
	[&"skill_3", "skill 3"],
	[&"echo", "Echo"],
	[&"quick_potion", "potion"],
	[&"interact", "talk, use"],
	[&"inventory", "bag"],
	[&"world_map", "map"],
]

static var path: String = "user://settings.cfg"
## project.godot's keys, kept the first time anything is changed (for reset()).
static var _defaults: Dictionary[StringName, Array] = {}


## The first keyboard key of `action`, as a name ("W", "Space"), or "-".
static func key_name(action: StringName) -> String:
	var key: InputEventKey = _first_key(action)
	if key == null:
		return "-"
	var code: Key = key.physical_keycode
	# The key on this keyboard's layout (AZERTY shows A for the QWERTY Q); headless has none.
	if DisplayServer.get_name() != "headless":
		code = DisplayServer.keyboard_get_keycode_from_physical(code)
	return OS.get_keycode_string(code)


## Puts `physical` on `action`. Returns the action that lost it ("" if none).
static func bind(action: StringName, physical: Key) -> StringName:
	_keep_defaults()
	var old: InputEventKey = _first_key(action)
	var old_code: Key = old.physical_keycode if old != null else KEY_NONE
	var taken: StringName = &""
	for row: Array in ACTIONS:
		var other: StringName = row[0]
		if other != action and _swap(other, physical, old_code):
			taken = other
	_set_first(action, physical)
	return taken


static func save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)
	for row: Array in ACTIONS:
		var key: InputEventKey = _first_key(row[0])
		file.set_value(SECTION, String(row[0]), key.physical_keycode if key != null else 0)
	file.save(path)


static func load_saved() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK or not file.has_section(SECTION):
		return
	_keep_defaults()
	for row: Array in ACTIONS:
		var code: int = int(file.get_value(SECTION, String(row[0]), -1))
		if code > 0:
			_set_first(row[0], code as Key)


## Back to project.godot's keys (and saved so).
static func reset() -> void:
	_keep_defaults()
	for action: StringName in _defaults:
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventKey:
				InputMap.action_erase_event(action, event)
		for event: InputEvent in _defaults[action]:
			InputMap.action_add_event(action, event)
	save()


static func _keep_defaults() -> void:
	if not _defaults.is_empty():
		return
	for row: Array in ACTIONS:
		var keys: Array = []
		for event: InputEvent in InputMap.action_get_events(row[0]):
			if event is InputEventKey:
				keys.append(event.duplicate())
		_defaults[row[0]] = keys


static func _first_key(action: StringName) -> InputEventKey:
	if not InputMap.has_action(action):
		return null
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey:
			return event as InputEventKey
	return null


## Changes `action`'s key `from` to `to` in its place (dropped for KEY_NONE). True if it
## had `from`.
static func _swap(action: StringName, from: Key, to: Key) -> bool:
	var events: Array[InputEvent] = InputMap.action_get_events(action)
	var at: int = events.find_custom(
		func(e: InputEvent) -> bool: return e is InputEventKey and e.physical_keycode == from
	)
	if at < 0:
		return false
	InputMap.action_erase_events(action)
	for i: int in events.size():
		if i != at:
			InputMap.action_add_event(action, events[i])
		elif to != KEY_NONE:
			InputMap.action_add_event(action, _key(to))
	return true


## Makes `physical` the first keyboard key of `action`, in place of the old first one.
static func _set_first(action: StringName, physical: Key) -> void:
	var old: InputEventKey = _first_key(action)
	var events: Array[InputEvent] = InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	var placed: bool = false
	for event: InputEvent in events:
		if event == old:
			InputMap.action_add_event(action, _key(physical))
			placed = true
		elif not (event is InputEventKey and (event as InputEventKey).physical_keycode == physical):
			InputMap.action_add_event(action, event)
	if not placed:
		InputMap.action_add_event(action, _key(physical))


static func _key(physical: Key) -> InputEventKey:
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = physical
	return key
