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
	# The bow, crossbow or wand (casters and the ranger also shoot with "attack").
	"shoot": [["key", KEY_C], ["mouse", MOUSE_BUTTON_MIDDLE], ["joy", JOY_BUTTON_RIGHT_STICK]],
	"dodge": [["key", KEY_SPACE], ["key", KEY_K], ["joy", JOY_BUTTON_B]],
	"interact": [["key", KEY_E], ["joy", JOY_BUTTON_A]],
	"quick_potion": [["key", KEY_Q], ["joy", JOY_BUTTON_Y]],
	"inventory": [["key", KEY_B], ["key", KEY_TAB], ["joy", JOY_BUTTON_BACK]],
	# In the inventory / stash: sort and stack items (Y only while a menu is open).
	"sort_items": [["key", KEY_O], ["joy", JOY_BUTTON_Y]],
	# In the inventory, shop and stash: flip between the bag and the materials pouch.
	"pouch": [["key", KEY_G], ["joy", JOY_BUTTON_X]],
	"debug_console": [["key", KEY_QUOTELEFT], ["key", KEY_F1]],
	# In the inventory screen: drop the selected item.
	"drop_item": [["key", KEY_X], ["key", KEY_DELETE]],
	# Equipped Echo's power.
	"echo": [["key", KEY_R], ["joy", JOY_BUTTON_RIGHT_SHOULDER]],
	# On a gamepad the talents page is a turn (LB/RB) away from the bag page.
	"talents": [["key", KEY_T]],
	# Breaks an enemy's cast (ClassInterrupt).
	"interrupt": [["key", KEY_F], ["mouse", MOUSE_BUTTON_RIGHT], ["joy", JOY_BUTTON_LEFT_STICK]],
	# So is the map.
	"world_map": [["key", KEY_M]],
	# On the world map: zoom out to every land and back (the mouse wheel too).
	"map_zoom": [["key", KEY_Z], ["joy", JOY_BUTTON_Y]],
	"quests": [["key", KEY_L]],
	"skill_page": [["key", KEY_P]],
	# While the book is open: turn to the page before or after.
	"page_prev": [["key", KEY_PAGEUP], ["joy", JOY_BUTTON_LEFT_SHOULDER]],
	"page_next": [["key", KEY_PAGEDOWN], ["joy", JOY_BUTTON_RIGHT_SHOULDER]],
	"skill_1": [["key", KEY_1], ["axis", JOY_AXIS_TRIGGER_LEFT, 1.0]],
	"skill_2": [["key", KEY_2], ["joy", JOY_BUTTON_LEFT_SHOULDER]],
	"skill_3": [["key", KEY_3], ["axis", JOY_AXIS_TRIGGER_RIGHT, 1.0]],
	"pause": [["key", KEY_ESCAPE], ["joy", JOY_BUTTON_START]],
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
