class_name DialogueBox
extends CanvasLayer
## Bottom-of-screen dialogue: speaker + lines, advanced with interact/accept.
## Pauses the game while shown. Use DialogueBox.show_lines(tree, name, lines).

signal finished

const GROUP: StringName = &"dialogue_box"
const BOX: Rect2 = Rect2(60, 200, 360, 54)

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
	get_tree().call_group(&"hud", &"hide")
	Audio.play(&"talk")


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
		Audio.play(&"talk")
		if _index >= _lines.size():
			_close()
	elif event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	get_tree().paused = false
	get_tree().call_group(&"hud", &"show")
	finished.emit()
	queue_free()


## A sheet of paper with the speaker's name on a wooden sign.
func _draw_box() -> void:
	_canvas.draw_style_box(BookArt.patch(BookSheet.CARD), BOX)
	HudArt.text_sign(_canvas, BOX.position + Vector2(8, -7), _speaker, HeroBar.GOLD)
	var text: String = _lines[mini(_index, _lines.size() - 1)]
	var y: float = 20.0
	for line: String in UiTheme.wrap(text, BOX.size.x - 24.0):
		BookArt.ink(_canvas, BOX.position + Vector2(12, y), line)
		y += 10.0
	if fmod(_time, 0.8) < 0.5:
		var tip: Vector2 = BOX.end - Vector2(14, 10)
		for row: int in 3:
			_canvas.draw_rect(Rect2(tip + Vector2(row, row), Vector2(5 - 2 * row, 1)), Paper.ACCENT)
