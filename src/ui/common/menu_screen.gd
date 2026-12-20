class_name MenuScreen
extends CanvasLayer
## Base for full-screen menus opened in the world (shop, stash…): pauses the
## game, builds a themed panel, closes on Esc/Back and autosaves on close.
## Subclasses build their content in _build(panel) and refresh in _on_open().

signal closed

const PANEL_RECT: Rect2 = Rect2(36, 18, 408, 234)

var panel: Panel
var _message: Label


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var root: Control = Control.new()
	root.theme = UiTheme.get_theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	panel = Panel.new()
	panel.position = PANEL_RECT.position
	panel.size = PANEL_RECT.size
	root.add_child(panel)
	_message = label("", UiTheme.TEXT_DIM)
	_message.position = Vector2(8, PANEL_RECT.size.y - 26)
	panel.add_child(_message)
	_build(panel)


func is_open() -> bool:
	return visible


## Opens unless another menu already paused the game.
func open() -> bool:
	if visible or get_tree().paused:
		return false
	visible = true
	get_tree().paused = true
	say("")
	_on_open()
	return true


func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	SaveManager.save_game()
	closed.emit()


func say(text: String, color: Color = UiTheme.TEXT_DIM) -> void:
	_message.text = text
	_message.add_theme_color_override(&"font_color", color)


func character() -> Character:
	return GameState.ensure_character()


func label(text: String, color: Color = UiTheme.TEXT) -> Label:
	var result: Label = Label.new()
	result.text = text
	result.add_theme_color_override(&"font_color", color)
	return result


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"inventory"):
		close()
		get_viewport().set_input_as_handled()


## Override: create the menu's controls under `parent`.
func _build(_parent: Control) -> void:
	pass


## Override: refresh contents and grab focus.
func _on_open() -> void:
	pass
