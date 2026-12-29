class_name ChoiceRow
extends Button
## A setting with a few named choices: its name, then "< choice >". Left / Right or a
## click step through them.

signal choice_picked(index: int)

var title: String = ""
var choices: PackedStringArray = []
var index: int = 0:
	set(value):
		index = posmod(value, maxi(1, choices.size()))
		queue_redraw()


func _init(p_title: String = "", p_choices: PackedStringArray = []) -> void:
	title = p_title
	choices = p_choices
	custom_minimum_size = Vector2(MenuScreen.PAGE_WIDTH, 18)


func _ready() -> void:
	mouse_entered.connect(grab_focus)


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_left", true):
		_pick(index - 1)
	elif event.is_action_pressed(&"ui_right", true) or event.is_action_pressed(&"ui_accept"):
		_pick(index + 1)
	elif event is InputEventMouseButton and event.pressed:
		if (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		_pick(index + 1)
	else:
		return
	accept_event()


func _pick(wanted: int) -> void:
	index = wanted
	choice_picked.emit(index)


func _draw() -> void:
	BookArt.ink(self, Vector2(8, 12), title)
	var shown: String = "< %s >" % choices[index] if not choices.is_empty() else ""
	BookArt.ink(self, Vector2(size.x - 6, 12), shown, Paper.ACCENT, PixelText.Align.RIGHT)
