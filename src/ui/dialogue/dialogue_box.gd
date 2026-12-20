class_name DialogueBox
extends CanvasLayer
## Bottom-of-screen dialogue: speaker + lines, advanced with interact/accept.
## Pauses the game while shown. Use DialogueBox.show_lines(tree, name, lines).

signal finished

const GROUP: StringName = &"dialogue_box"

var _speaker: String
var _lines: PackedStringArray
var _index: int = 0
var _time: float = 0.0
var _canvas: Control


static func show_lines(tree: SceneTree, speaker: String, lines: PackedStringArray) -> DialogueBox:
	if tree.paused or lines.is_empty():
		return null
	var box: DialogueBox = DialogueBox.new()
	box._speaker = speaker
	box._lines = lines
	var parent: Node = tree.current_scene if tree.current_scene != null else tree.root
	parent.add_child(box)
	return box


static func is_showing(tree: SceneTree) -> bool:
	return tree.get_first_node_in_group(GROUP) != null


func _ready() -> void:
	add_to_group(GROUP)
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_box)
	add_child(_canvas)
	get_tree().paused = true


func _process(delta: float) -> void:
	_time += delta
	_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var advance: bool = (
		event.is_action_pressed(&"interact")
		or event.is_action_pressed(&"ui_accept")
		or event.is_action_pressed(&"attack")
	)
	if advance and _time > 0.15:
		get_viewport().set_input_as_handled()
		_time = 0.0
		_index += 1
		if _index >= _lines.size():
			_close()
	elif event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	get_tree().paused = false
	finished.emit()
	queue_free()


func _draw_box() -> void:
	var rect: Rect2 = Rect2(40, 196, 400, 56)
	_canvas.draw_rect(rect, Color(UiTheme.BG, 0.95))
	_canvas.draw_rect(rect, UiTheme.BORDER, false, 1.0)
	UiTheme.draw_text(_canvas, rect.position + Vector2(8, 12), _speaker, UiTheme.ACCENT)
	var text: String = _lines[mini(_index, _lines.size() - 1)]
	var y: float = 26.0
	for line: String in text.split("\n"):
		UiTheme.draw_text(_canvas, rect.position + Vector2(8, y), line)
		y += 11.0
	if fmod(_time, 0.8) < 0.5:
		UiTheme.draw_text(_canvas, rect.end - Vector2(12, 6), "▼", UiTheme.ACCENT)
