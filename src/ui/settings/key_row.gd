class_name KeyRow
extends Button
## One action on the keys page: what it does, and its key. Enter or a click waits for
## the next key (Esc: never mind) and hands it to KeyBindings through `key_picked`.

signal key_picked(physical: Key)

const HEIGHT: float = 10.0

var action: StringName
var title: String = ""
var listening: bool = false:
	set(value):
		listening = value
		queue_redraw()


func _init(p_action: StringName = &"", p_title: String = "") -> void:
	action = p_action
	title = p_title
	custom_minimum_size = Vector2(MenuScreen.PAGE_WIDTH, HEIGHT)
	flat = true
	pressed.connect(func() -> void: listening = true)


func _ready() -> void:
	mouse_entered.connect(grab_focus)
	focus_exited.connect(func() -> void: listening = false)


func _input(event: InputEvent) -> void:
	if not listening or not event is InputEventKey or not event.pressed or event.echo:
		return
	get_viewport().set_input_as_handled()
	var key: InputEventKey = event as InputEventKey
	listening = false
	if key.physical_keycode != KEY_ESCAPE:
		key_picked.emit(key.physical_keycode)


func _draw() -> void:
	var color: Color = Paper.ACCENT if has_focus() else Paper.INK
	BookArt.ink(self, Vector2(2, 8), title, color)
	var shown: String = "press a key" if listening else KeyBindings.key_name(action)
	BookArt.ink(self, Vector2(size.x - 2, 8), shown, Paper.GOLD, PixelText.Align.RIGHT)
