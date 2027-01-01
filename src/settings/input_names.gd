class_name InputNames
extends RefCounted
## What to call an action's key in prompts and hints: the keyboard key (KeyBindings),
## or the gamepad button once the last thing pressed was on a gamepad. SceneRouter
## feeds it every input event (`note`).

## Gamepad buttons by JoyButton index, named as on most pads.
const BUTTONS: Dictionary[int, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "Up",
	JOY_BUTTON_DPAD_DOWN: "Down",
	JOY_BUTTON_DPAD_LEFT: "Left",
	JOY_BUTTON_DPAD_RIGHT: "Right",
}
## A stick has to lean this far before it counts as the gamepad being used.
const LEAN: float = 0.5
## The most letters a key's name has under a HUD slot.
const SHORT: int = 3

## The last input came from a gamepad.
static var pad: bool = false


## Keeps track of which device was used last.
static func note(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.is_pressed():
		pad = true
	elif event is InputEventJoypadMotion:
		pad = pad or absf((event as InputEventJoypadMotion).axis_value) > LEAN
	elif event is InputEventKey or event is InputEventMouseButton:
		pad = false


## The name of `action`'s key or button ("E", "A", "RT").
static func of(action: StringName) -> String:
	if pad:
		var button: String = pad_name(action)
		if button != "":
			return button
	return KeyBindings.key_name(action)


## `of`, cut to fit a 16 px slot ("Space" -> "Spa").
static func short(action: StringName) -> String:
	return of(action).left(SHORT)


## The first gamepad button or trigger of `action`, or "".
static func pad_name(action: StringName) -> String:
	if not InputMap.has_action(action):
		return ""
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			return BUTTONS.get((event as InputEventJoypadButton).button_index, "?")
		if event is InputEventJoypadMotion:
			var axis: JoyAxis = (event as InputEventJoypadMotion).axis
			if axis == JOY_AXIS_TRIGGER_LEFT:
				return "LT"
			if axis == JOY_AXIS_TRIGGER_RIGHT:
				return "RT"
	return ""


## The four move keys together ("WASD"), or "Stick" on a gamepad.
static func moves() -> String:
	if pad:
		return "Stick"
	var names: PackedStringArray = []
	for action: StringName in [&"move_up", &"move_left", &"move_down", &"move_right"]:
		names.append(KeyBindings.key_name(action))
	for name: String in names:
		if name.length() > 1:
			return " ".join(names)
	return "".join(names)
