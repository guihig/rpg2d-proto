extends SceneTree
## Writes the project's input map into project.godot. Re-run after editing ACTIONS:
##   godot --headless -s tools/setup_input_map.gd
## Keyboard uses physical keycodes so WASD stays in place on AZERTY/other layouts.

const DEADZONE: float = 0.2

# action -> list of [kind, code, (axis value)]
#   "key": physical keycode · "mouse": mouse button · "joy": gamepad button
#   "axis": gamepad axis + direction
const ACTIONS: Dictionary = {
	"move_up":
	[["key", KEY_W], ["key", KEY_UP], ["joy", JOY_BUTTON_DPAD_UP], ["axis", JOY_AXIS_LEFT_Y, -1.0]],
	"move_down":
	[
		["key", KEY_S],
		["key", KEY_DOWN],
		["joy", JOY_BUTTON_DPAD_DOWN],
		["axis", JOY_AXIS_LEFT_Y, 1.0]
	],
	"move_left":
	[
		["key", KEY_A],
		["key", KEY_LEFT],
		["joy", JOY_BUTTON_DPAD_LEFT],
		["axis", JOY_AXIS_LEFT_X, -1.0]
	],
	"move_right":
	[
		["key", KEY_D],
		["key", KEY_RIGHT],
		["joy", JOY_BUTTON_DPAD_RIGHT],
		["axis", JOY_AXIS_LEFT_X, 1.0]
	],
	# Hold to charge, release to fire the charged attack (handled in code).
	"attack": [["key", KEY_J], ["mouse", MOUSE_BUTTON_LEFT], ["joy", JOY_BUTTON_X]],
	"dodge": [["key", KEY_SPACE], ["key", KEY_K], ["joy", JOY_BUTTON_B]],
	"interact": [["key", KEY_E], ["joy", JOY_BUTTON_A]],
	"quick_potion": [["key", KEY_Q], ["joy", JOY_BUTTON_Y]],
	"inventory": [["key", KEY_B], ["key", KEY_TAB], ["joy", JOY_BUTTON_BACK]],
	# In the inventory / stash: sort and stack items (Y only while a menu is open).
	"sort_items": [["key", KEY_O], ["joy", JOY_BUTTON_Y]],
	# In the inventory screen: drop the selected item.
	"drop_item": [["key", KEY_X], ["key", KEY_DELETE]],
	# Equipped Echo's power.
	"echo": [["key", KEY_R], ["joy", JOY_BUTTON_RIGHT_SHOULDER]],
	"talents": [["key", KEY_T], ["joy", JOY_BUTTON_LEFT_STICK]],
	"skill_1": [["key", KEY_1]],
	"skill_2": [["key", KEY_2], ["joy", JOY_BUTTON_LEFT_SHOULDER]],
	"skill_3": [["key", KEY_3]],
	"pause": [["key", KEY_ESCAPE], ["joy", JOY_BUTTON_START]],
	# Side-view mode only (shares keys with dodge/interact, which it ignores).
	"jump": [["key", KEY_SPACE], ["key", KEY_K], ["joy", JOY_BUTTON_A]],
	"dash": [["key", KEY_SHIFT], ["key", KEY_L], ["joy", JOY_BUTTON_B]],
}


func _init() -> void:
	for action: String in ACTIONS:
		var events: Array[InputEvent] = []
		for spec: Array in ACTIONS[action]:
			events.append(_make_event(spec))
		ProjectSettings.set_setting("input/" + action, {"deadzone": DEADZONE, "events": events})
	var err: Error = ProjectSettings.save()
	print("Input map: %d actions written (%s)" % [ACTIONS.size(), error_string(err)])
	quit(0 if err == OK else 1)


func _make_event(spec: Array) -> InputEvent:
	match spec[0]:
		"key":
			var key: InputEventKey = InputEventKey.new()
			key.physical_keycode = spec[1]
			return key
		"mouse":
			var mouse: InputEventMouseButton = InputEventMouseButton.new()
			mouse.button_index = spec[1]
			return mouse
		"joy":
			var joy: InputEventJoypadButton = InputEventJoypadButton.new()
			joy.button_index = spec[1]
			return joy
		"axis":
			var axis: InputEventJoypadMotion = InputEventJoypadMotion.new()
			axis.axis = spec[1]
			axis.axis_value = spec[2]
			return axis
	push_error("Unknown input spec %s" % [spec])
	return null
