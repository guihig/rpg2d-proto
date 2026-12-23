class_name CharacterCreator
extends Control
## New-character look: skin, hairstyle, hair color, eyes and face, shown live
## on the class's starter outfit. Everything else about the look comes from
## gear later. Built in code like the title screen.
##   Up/Down: pick a row · Left/Right (or click / right-click): change it
##   Randomize · Begin · Esc: back to the classes

signal confirmed(class_id: StringName, body: Appearance)
signal cancelled

const OPTIONS: Array[StringName] = [&"skin", &"hair_style", &"hair_color", &"eyes", &"face"]
const OPTION_NAMES: Array[String] = ["Skin", "Hair", "Hair color", "Eyes", "Face"]
const PREVIEW_AT: Vector2 = Vector2(96, 70)
## The preview is drawn at 4× the sheet so details read.
const PREVIEW_SCALE: float = 4.0
const PREVIEW_VIEWS: Array[int] = [HeroPieces.FRONT, HeroPieces.SIDE, HeroPieces.BACK]
const PREVIEW_VIEW_TIME: float = 2.4
const ROWS_AT: Vector2 = Vector2(232, 78)
const ROW_SIZE: Vector2 = Vector2(150, 16)

var body: Appearance = Appearance.new()
var _class: ClassData
var _looks: Array[StringName] = []
var _rows: Array[Button] = []
var _time: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box: VBoxContainer = VBoxContainer.new()
	box.position = ROWS_AT
	box.custom_minimum_size = Vector2(ROW_SIZE.x, 0)
	add_child(box)
	for i: int in OPTIONS.size():
		var row: Button = _button(box, "")
		row.pressed.connect(_change.bind(i, 1))
		row.gui_input.connect(_on_row_input.bind(i))
		_rows.append(row)
	_button(box, "Randomize").pressed.connect(_randomize)
	_button(box, "Begin").pressed.connect(_confirm)
	visible = false


## Shows the creator for `class_data`, starting from its default look.
func open(class_data: ClassData) -> void:
	_class = class_data
	body = Appearance.from_dict(class_data.default_appearance)
	_looks.clear()
	for item: ItemData in class_data.starting_items:
		var gear: EquipmentData = item as EquipmentData
		if gear != null and gear.is_armor() and gear.look != &"":
			_looks.append(gear.look)
	visible = true
	_refresh()
	_rows[0].grab_focus()


func close() -> void:
	visible = false


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func _draw() -> void:
	if _class == null:
		return
	UiTheme.draw_text(
		self,
		Vector2(0, 52),
		"Create your %s" % _class.display_name,
		UiTheme.ACCENT,
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_CENTER,
		size.x
	)
	var frame: Vector2 = Vector2(HeroSheet.W, HeroSheet.H)
	var shown: Vector2 = frame * PREVIEW_SCALE
	draw_rect(Rect2(PREVIEW_AT - Vector2(6, 6), shown + Vector2(12, 12)), UiTheme.PANEL)
	draw_rect(Rect2(PREVIEW_AT - Vector2(6, 6), shown + Vector2(12, 12)), UiTheme.BORDER, false)
	# Turn around like a mannequin: each view stands for a moment, then walks.
	var view: int = PREVIEW_VIEWS[int(_time / PREVIEW_VIEW_TIME) % PREVIEW_VIEWS.size()]
	var index: int = int(_time * FrameAnimator.IDLE_FPS) % HeroMotion.IDLE_COUNT
	if fmod(_time, PREVIEW_VIEW_TIME) > PREVIEW_VIEW_TIME * 0.5:
		index = int(_time * FrameAnimator.WALK_FPS) % HeroMotion.WALK_COUNT
		index += HeroMotion.WALK_FIRST
	index += view * HeroMotion.FRAMES
	var sheet: Texture2D = HeroSheet.texture_for(body, _looks)
	draw_texture_rect_region(
		sheet, Rect2(PREVIEW_AT, shown), Rect2(Vector2(index * frame.x, 0), frame)
	)
	UiTheme.draw_text(
		self,
		Vector2(0, 254),
		"Up/Down: choose  ·  Left/Right: change  ·  Esc: back",
		UiTheme.TEXT_DIM,
		UiTheme.FONT_SIZE,
		HORIZONTAL_ALIGNMENT_CENTER,
		size.x
	)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		cancelled.emit()
		get_viewport().set_input_as_handled()


func _on_row_input(event: InputEvent, row: int) -> void:
	if event.is_action_pressed(&"ui_left"):
		_change(row, -1)
	elif event.is_action_pressed(&"ui_right"):
		_change(row, 1)
	elif event is InputEventMouseButton and event.pressed:
		if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
			_change(row, -1)
	else:
		return
	accept_event()


func _change(row: int, delta: int) -> void:
	body.cycle(OPTIONS[row], delta)
	_refresh()


func _randomize() -> void:
	body.randomize_all()
	_refresh()


func _confirm() -> void:
	close()
	confirmed.emit(_class.id, body.duplicate_look())


func _refresh() -> void:
	for i: int in OPTIONS.size():
		_rows[i].text = "%s:  < %s >" % [OPTION_NAMES[i], body.option_label(OPTIONS[i])]
	queue_redraw()


func _button(parent: Control, text: String) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, ROW_SIZE.y)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.mouse_entered.connect(button.grab_focus)
	parent.add_child(button)
	return button
