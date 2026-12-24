class_name SettingsScreen
extends MenuScreen
## The pause menu (Esc or Start, and "Sound" on the title): the volumes on the
## left page, the keys on the right one.

const ROW_Y: float = 28.0
const ROW_PITCH: float = 24.0
const KEYS: Array[Array] = [
	["WASD", "move"],
	["J / left mouse", "attack (hold: charged)"],
	["C / middle mouse", "shoot your bow, crossbow or wand"],
	["Space", "dodge"],
	["F / right mouse", "interrupt a cast"],
	["1  2  3", "skills"],
	["R", "Echo"],
	["Q", "drink a potion"],
	["E", "talk, use, pick"],
	["B  T  P  L  M", "bag, talents, skills, quests, map"],
	["Esc", "this page"],
]
const TITLES: Dictionary[StringName, String] = {
	SoundMix.MUSIC: "Music", SoundMix.EFFECTS: "Effects", SoundMix.AMBIENCE: "Ambience"
}

var rows: Dictionary[StringName, VolumeRow] = {}


func _build(parent: Control) -> void:
	for channel: StringName in SoundMix.CHANNELS:
		var row: VolumeRow = VolumeRow.new(TITLES[channel])
		row.volume_picked.connect(_on_volume_picked.bind(channel))
		parent.add_child(row)
		row.position = Vector2(LEFT_X, ROW_Y + rows.size() * ROW_PITCH)
		row.size = row.custom_minimum_size
		rows[channel] = row
	var back: Button = Button.new()
	back.text = "Back"
	back.pressed.connect(close)
	back.mouse_entered.connect(back.grab_focus)
	parent.add_child(back)
	back.position = Vector2(LEFT_X, ROW_Y + rows.size() * ROW_PITCH + 8.0)
	back.size = Vector2(PAGE_WIDTH, 16)
	_ink.draw.connect(_draw_keys)


func _on_open() -> void:
	set_heading(0, "Sound")
	set_heading(1, "Keys")
	hint("Left / Right: change   Esc: back")
	for channel: StringName in rows:
		rows[channel].step = Audio.mix.volume(channel)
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


func _draw_keys() -> void:
	for i: int in KEYS.size():
		var y: float = 34.0 + i * 15.0
		var key: String = KEYS[i][0]
		var does: String = KEYS[i][1]
		BookArt.ink(_ink, Vector2(RIGHT_X, y), key, Paper.ACCENT)
		BookArt.ink(_ink, Vector2(RIGHT_X + PAGE_WIDTH, y), does, Paper.INK, PixelText.Align.RIGHT)
