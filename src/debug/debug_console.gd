extends CanvasLayer
## The debug console (autoload DebugConsole): ` or F1 opens it over the game and pauses;
## type a command (DebugCommands; "help" lists them) and Enter. Tab completes the last word
## (twice shows the choices), Up/Down walks back through what you typed, Esc or ` closes.

const HEIGHT: float = 150.0
const WIDTH: float = 480.0
const MAX_LINES: int = 300
const ERROR: Color = Color("ef5d5d")
const ECHO: Color = Color("ffcd75")

var commands: DebugCommands
var history: PackedStringArray = []

var _panel: PanelContainer
var _log: RichTextLabel
var _line: LineEdit
var _back: int = 0
var _was_paused: bool = false
var _last_tab: String = ""


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	commands = DebugCommands.new(get_tree())
	_build()
	_panel.visible = false


func is_open() -> bool:
	return _panel.visible


func open() -> void:
	if is_open():
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	_panel.visible = true
	_line.clear()
	_line.grab_focus.call_deferred()
	if _log.get_parsed_text() == "":
		_print("Debug console. Type help.", UiTheme.TEXT_DIM)


func close() -> void:
	if not is_open():
		return
	_panel.visible = false
	_line.release_focus()
	get_tree().paused = _was_paused


## Runs a line as if typed (tests call this too) and returns what it printed.
func submit(line: String) -> String:
	line = line.strip_edges()
	if line == "":
		return ""
	if history.is_empty() or history[history.size() - 1] != line:
		history.append(line)
	_back = history.size()
	_print("> " + line, ECHO)
	var said: String = commands.run(line)
	if said != "":
		_print(said.trim_prefix("! "), ERROR if said.begins_with("!") else UiTheme.TEXT)
	return said


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_console"):
		if is_open():
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
		return
	if not is_open() or not event is InputEventKey or not event.pressed:
		return
	var key: Key = (event as InputEventKey).keycode
	var used: bool = true
	match key:
		KEY_ESCAPE:
			close()
		KEY_UP:
			_walk(-1)
		KEY_DOWN:
			_walk(1)
		KEY_TAB:
			_complete()
		_:
			used = false
	if used:
		get_viewport().set_input_as_handled()


func _walk(step: int) -> void:
	if history.is_empty():
		return
	_back = clampi(_back + step, 0, history.size())
	_line.text = history[_back] if _back < history.size() else ""
	_line.caret_column = _line.text.length()


## Fills in the last word as far as every choice agrees; a second Tab lists them.
func _complete() -> void:
	var line: String = _line.text
	var found: PackedStringArray = commands.complete(line)
	if found.is_empty():
		return
	var words: PackedStringArray = line.split(" ")
	var common: String = found[0]
	for choice: String in found:
		while not choice.begins_with(common):
			common = common.left(common.length() - 1)
	words[words.size() - 1] = common + (" " if found.size() == 1 else "")
	_line.text = " ".join(words)
	_line.caret_column = _line.text.length()
	if found.size() > 1 and _last_tab == line:
		var shown: PackedStringArray = found.slice(0, DebugCommands.MAX_LIST)
		var more: String = " ..." if found.size() > shown.size() else ""
		_print("  ".join(shown) + more, UiTheme.TEXT_DIM)
	_last_tab = line


func _print(text: String, color: Color) -> void:
	_log.push_color(color)
	_log.add_text(text + "\n")
	_log.pop()
	if _log.get_line_count() > MAX_LINES:
		_log.remove_paragraph(0)


func _on_submitted(line: String) -> void:
	_line.clear()
	submit(line)


func _build() -> void:
	_panel = PanelContainer.new()
	_panel.theme = UiTheme.get_theme()
	add_child(_panel)
	_panel.position = Vector2.ZERO
	_panel.size = Vector2(WIDTH, HEIGHT)
	var column: VBoxContainer = VBoxContainer.new()
	_panel.add_child(column)
	_log = RichTextLabel.new()
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.focus_mode = Control.FOCUS_NONE
	_log.add_theme_font_size_override(&"normal_font_size", UiTheme.FONT_SIZE)
	column.add_child(_log)
	_line = LineEdit.new()
	_line.placeholder_text = "help"
	_line.keep_editing_on_text_submit = true
	_line.add_theme_font_size_override(&"font_size", UiTheme.FONT_SIZE)
	_line.text_submitted.connect(_on_submitted)
	column.add_child(_line)
