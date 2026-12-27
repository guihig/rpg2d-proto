class_name MenuScreen
extends CanvasLayer
## Base for full-screen menus opened in the world (shop, stash…): pauses the
## game, shows the open book, closes on Esc/Back and autosaves on close.
## Subclasses build their content in _build(panel) and refresh in _on_open().
## The hero's own pages (bag, talents…) extend BookPage.

signal closed

## The two pages together (`panel`), and each page's text area inside it.
const PANEL_RECT: Rect2 = Rect2(36, 28, 408, 218)
const LEFT_X: float = 10.0
const RIGHT_X: float = 218.0
const PAGE_WIDTH: float = 180.0
const MESSAGE_AT: Vector2 = Vector2(LEFT_X, 196)
const HINT_AT: Vector2 = Vector2(RIGHT_X, 206)
## The button that flips the right page between the bag and the materials pouch.
const POUCH_BUTTON: Rect2 = Rect2(RIGHT_X + 78, 3, 52, 13)
const TAB_AT: Vector2 = Vector2(48, 7)

var panel: Control
var _message: Label
var _hint: Label
var _book: TextureRect
## Draws the headings; screens that draw by hand connect to its `draw` too.
var _ink: Control
## [heading, note at the right] of the left and the right page.
var _headings: Array[PackedStringArray] = [["", ""], ["", ""]]


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var root: Control = Control.new()
	root.theme = Paper.get_theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(PixelText.INK, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	_build_tabs(root)
	_book = TextureRect.new()
	var pages: AtlasTexture = AtlasTexture.new()
	pages.atlas = BookArt.SHEET
	pages.region = BookSheet.BOOK
	_book.texture = pages
	_book.position = BookArt.BOOK_AT
	_book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_book)
	panel = Control.new()
	panel.position = PANEL_RECT.position
	panel.size = PANEL_RECT.size
	root.add_child(panel)
	_ink = Control.new()
	_ink.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(_draw_headings)
	panel.add_child(_ink)
	_message = label("", Paper.DIM)
	_message.position = MESSAGE_AT
	_message.size = Vector2(PAGE_WIDTH, 20)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	panel.add_child(_message)
	_hint = label("", Paper.DIM)
	_hint.position = HINT_AT
	_hint.size = Vector2(PAGE_WIDTH, 10)
	panel.add_child(_hint)
	_build(panel)


func is_open() -> bool:
	return visible


## Opens unless another menu already paused the game.
func open() -> bool:
	if visible or get_tree().paused:
		return false
	reveal()
	return true


## Shows the menu and pauses, whatever was open before.
func reveal() -> void:
	# Already paused: turned to from another page.
	Audio.play(&"page_turn" if get_tree().paused else &"book_open")
	visible = true
	get_tree().paused = true
	get_tree().call_group(&"hud", &"hide")
	say("")
	_on_open()


func close() -> void:
	if not visible:
		return
	visible = false
	Audio.play(&"book_close")
	get_tree().paused = false
	get_tree().call_group(&"hud", &"show")
	SaveManager.save_game()
	closed.emit()


## News for the player, at the bottom of the left page. Bad news has a sound.
func say(text: String, color: Color = Paper.DIM) -> void:
	if color == Paper.BAD:
		Audio.play(&"denied")
	_message.text = text
	_message.add_theme_color_override(&"font_color", color)


## The keys this menu uses, at the bottom of the right page.
## The key line under the right page.
func hint(text: String) -> void:
	_hint.text = fit_hint(text)


## `text` with its gaps narrowed until it fits the page (if it can).
static func fit_hint(text: String) -> String:
	while PixelText.width(text) > PAGE_WIDTH and "   " in text:
		text = text.replace("   ", "  ")
	return text


func character() -> Character:
	return GameState.ensure_character()


func label(text: String, color: Color = Paper.INK) -> Label:
	var result: Label = Label.new()
	result.text = text
	result.add_theme_color_override(&"font_color", color)
	return result


## Rich text for item descriptions at `rect` of `parent`.
func details_box(parent: Control, rect: Rect2) -> RichTextLabel:
	var box: RichTextLabel = RichTextLabel.new()
	box.bbcode_enabled = true
	box.scroll_active = false
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(box)
	box.position = rect.position
	box.size = rect.size
	return box


## A list that scrolls after its focused button, at `rect` of `parent`.
func scroll_list(parent: Control, rect: Rect2) -> VBoxContainer:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	scroll.position = rect.position
	scroll.size = rect.size
	Paper.style_scroll(scroll)
	var list: VBoxContainer = VBoxContainer.new()
	list.custom_minimum_size = Vector2(rect.size.x - 5.0, 0)
	scroll.add_child(list)
	return list


## Focuses the first button of `list` once this frame is over, if it still shows.
func focus_first(list: Control) -> void:
	_focus_first.call_deferred(list)


func _focus_first(list: Control) -> void:
	if list.is_visible_in_tree() and list.get_child_count() > 0:
		(list.get_child(0) as Control).grab_focus()


## The big heading of a page (0 left, 1 right) and a note at its right end.
func set_heading(side: int, text: String, note: String = "") -> void:
	_headings[side] = [text, note]
	_ink.queue_redraw()


func _draw_headings() -> void:
	for side: int in 2:
		var x: float = LEFT_X if side == 0 else RIGHT_X
		BookArt.title(_ink, Vector2(x, 13), _headings[side][0])
		BookArt.ink(
			_ink, Vector2(x + PAGE_WIDTH, 13), _headings[side][1], Paper.GOLD, PixelText.Align.RIGHT
		)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"inventory"):
		close()
		get_viewport().set_input_as_handled()


## Override: tabs along the top of the book.
func _build_tabs(_root: Control) -> void:
	pass


## Override: create the menu's controls under `parent`.
func _build(_parent: Control) -> void:
	pass


## Override: refresh contents and grab focus.
func _on_open() -> void:
	pass
