class_name VolumeRow
extends Button
## One volume on the settings page: a name and ten notches. Left / Right change
## it, a click sets the notch under the mouse.

signal volume_picked(step: int)

const BAR_X: float = 74.0
const PITCH: float = 9.0
const NOTCH: Vector2 = Vector2(7, 8)
const NOTCH_Y: float = 5.0

var title: String = ""
var step: int = 0:
	set(value):
		step = clampi(value, 0, SoundMix.STEPS)
		queue_redraw()


func _init(p_title: String = "") -> void:
	title = p_title
	custom_minimum_size = Vector2(MenuScreen.PAGE_WIDTH, 18)


func _ready() -> void:
	mouse_entered.connect(grab_focus)


## The step a click at `x` asks for: left of the first notch is silence.
static func step_at(x: float) -> int:
	return clampi(floori((x - BAR_X) / PITCH) + 1, 0, SoundMix.STEPS)


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_left", true):
		_pick(step - 1)
	elif event.is_action_pressed(&"ui_right", true):
		_pick(step + 1)
	elif event is InputEventMouseButton and event.pressed:
		if (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		_pick(step_at((event as InputEventMouseButton).position.x))
	else:
		return
	accept_event()


func _pick(wanted: int) -> void:
	step = wanted
	volume_picked.emit(step)


func _draw() -> void:
	BookArt.ink(self, Vector2(8, 12), title)
	for i: int in SoundMix.STEPS:
		var notch: Rect2 = Rect2(Vector2(BAR_X + i * PITCH, NOTCH_Y), NOTCH)
		draw_rect(notch, Paper.INK)
		draw_rect(notch.grow(-1), Paper.ACCENT if i < step else Paper.FAINT)
	if step == 0:
		BookArt.ink(self, Vector2(size.x - 6, 12), "off", Paper.DIM, PixelText.Align.RIGHT)
