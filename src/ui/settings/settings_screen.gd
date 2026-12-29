class_name SettingsScreen
extends MenuScreen
## The pause menu (Esc or Start, and "Settings" on the title): the volumes and the window
## on the left page, the keys on the right one (KeyBindings, DisplayMode; all kept in
## user://settings.cfg, not in the save).

const ROW_Y: float = 28.0
const ROW_PITCH: float = 22.0
const KEYS_Y: float = 24.0
## Keys no row changes, under the left page's buttons (named as bound).
const FIXED_KEYS: Array[StringName] = [&"talents", &"skill_page", &"quests"]
const TITLES: Dictionary[StringName, String] = {
	SoundMix.MUSIC: "Music", SoundMix.EFFECTS: "Effects", SoundMix.AMBIENCE: "Ambience"
}

var rows: Dictionary[StringName, VolumeRow] = {}
var display: ChoiceRow
var shake: ChoiceRow
var flashes: ChoiceRow
var key_rows: Array[KeyRow] = []


func _build(parent: Control) -> void:
	for channel: StringName in SoundMix.CHANNELS:
		var row: VolumeRow = VolumeRow.new(TITLES[channel])
		row.volume_picked.connect(_on_volume_picked.bind(channel))
		_place(parent, row, ROW_Y + rows.size() * ROW_PITCH)
		rows[channel] = row
	display = ChoiceRow.new("Window", DisplayMode.NAMES)
	display.choice_picked.connect(_on_display_picked)
	_place(parent, display, ROW_Y + rows.size() * ROW_PITCH)
	shake = ChoiceRow.new("Shake", Comfort.SHAKES)
	shake.choice_picked.connect(_on_comfort_picked)
	_place(parent, shake, ROW_Y + (rows.size() + 1) * ROW_PITCH)
	flashes = ChoiceRow.new("Flashes", Comfort.FLASHES)
	flashes.choice_picked.connect(_on_comfort_picked)
	_place(parent, flashes, ROW_Y + (rows.size() + 2) * ROW_PITCH)
	var y: float = ROW_Y + (rows.size() + 3) * ROW_PITCH + 4.0
	_place(parent, _button("Reset keys", _on_reset_keys), y)
	_place(parent, _button("Back", close), y + 20.0)
	for i: int in KeyBindings.ACTIONS.size():
		var action: StringName = KeyBindings.ACTIONS[i][0]
		var key_row: KeyRow = KeyRow.new(action, KeyBindings.ACTIONS[i][1])
		key_row.key_picked.connect(_on_key_picked.bind(action))
		parent.add_child(key_row)
		key_row.position = Vector2(RIGHT_X, KEYS_Y + i * KeyRow.HEIGHT)
		key_row.size = key_row.custom_minimum_size
		key_rows.append(key_row)
	_ink.draw.connect(_draw_fixed_keys)


func _place(parent: Control, row: Control, y: float) -> void:
	parent.add_child(row)
	row.position = Vector2(LEFT_X, y)
	row.size = Vector2(PAGE_WIDTH, maxf(16.0, row.custom_minimum_size.y))


func _button(text: String, callback: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.pressed.connect(callback)
	button.mouse_entered.connect(button.grab_focus)
	return button


func _on_open() -> void:
	set_heading(0, "Settings")
	set_heading(1, "Keys")
	hint("Left/Right: change   Enter: set a key")
	for channel: StringName in rows:
		rows[channel].step = Audio.mix.volume(channel)
	display.index = DisplayMode.saved()
	shake.index = Comfort.shake
	flashes.index = Comfort.flashes
	rows[SoundMix.MUSIC].grab_focus.call_deferred()


func close() -> void:
	if visible:
		Audio.mix.save_volumes()
	super.close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		elif not open():
			return
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(event)


func _on_volume_picked(step: int, channel: StringName) -> void:
	Audio.mix.set_volume(channel, step)
	if channel == SoundMix.EFFECTS:
		Audio.play(&"ui_press")


func _on_display_picked(mode: int) -> void:
	DisplayMode.apply(mode)
	DisplayMode.save(mode)


func _on_comfort_picked(_index: int) -> void:
	Comfort.shake = shake.index
	Comfort.flashes = flashes.index
	Comfort.save()


func _on_key_picked(physical: Key, action: StringName) -> void:
	var taken: StringName = KeyBindings.bind(action, physical)
	KeyBindings.save()
	for key_row: KeyRow in key_rows:
		key_row.queue_redraw()
	if taken != &"":
		say("%s moved to the old key" % _title_of(taken))


func _on_reset_keys() -> void:
	KeyBindings.reset()
	for key_row: KeyRow in key_rows:
		key_row.queue_redraw()
	say("Keys are back as they were")


static func _title_of(action: StringName) -> String:
	for row: Array in KeyBindings.ACTIONS:
		if row[0] == action:
			return String(row[1]).capitalize()
	return String(action)


func _draw_fixed_keys() -> void:
	var names: PackedStringArray = []
	for action: StringName in FIXED_KEYS:
		names.append(InputNames.of(action))
	var text: String = "%s: talents, skills, quests" % " ".join(names)
	BookArt.ink(_ink, Vector2(LEFT_X, 214), text, Paper.DIM)
