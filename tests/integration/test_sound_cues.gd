extends GutTest
## Sounds go off where things happen: blows, casts, menus, bosses. Audio.heard lists
## what was played (headless runs are silent, but they play all the same).

const HUD: PackedScene = preload("res://src/ui/hud/hud.tscn")
const SHADE: PackedScene = preload("res://src/entities/enemies/hollow_shade.tscn")

var _old_path: String


func before_each() -> void:
	_old_path = Audio.mix.path
	Audio.mix.path = "user://test_settings_%d.cfg" % randi()
	GameState.reseed(5)
	GameState.new_character(&"warrior")
	Audio.heard.clear()


func after_each() -> void:
	get_tree().paused = false
	if FileAccess.file_exists(Audio.mix.path):
		DirAccess.remove_absolute(Audio.mix.path)
	Audio.mix.path = _old_path
	Audio.mix.load_volumes()


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await wait_process_frames(2)


func _shade() -> Enemy:
	var enemy: Enemy = SHADE.instantiate()
	add_child_autofree(enemy)
	return enemy


func test_a_blow_and_a_death_are_heard() -> void:
	var enemy: Enemy = _shade()
	await wait_physics_frames(2)
	enemy.hurtbox.receive(DamageInfo.create(1, &"player"))
	assert_has(Audio.heard, &"hit_spirit")
	assert_does_not_have(Audio.heard, &"die_spirit")
	enemy.hurtbox.receive(DamageInfo.create(9999, &"player"))
	assert_has(Audio.heard, &"die_spirit")


func test_the_hum_of_a_cast_stops_when_it_breaks() -> void:
	var enemy: Enemy = _shade()
	await wait_physics_frames(2)
	var hum: AudioStreamPlayer2D = (enemy.get_node(^"Voice") as EnemyVoice).get_child(0)
	enemy.caster.begin(enemy.data.spells[0])
	assert_true(hum.playing)
	assert_true(enemy.caster.interrupt(3.0))
	assert_false(hum.playing)
	assert_does_not_have(Audio.heard, &"cast_done")
	enemy.caster.begin(enemy.data.spells[1])
	enemy.caster.advance(99.0)
	assert_false(hum.playing)
	assert_has(Audio.heard, &"cast_done")


func test_the_same_sound_is_not_stacked() -> void:
	for i: int in 5:
		Audio.play(&"hit_flesh")
	assert_eq(Audio.heard.count(&"hit_flesh"), 1)


func test_esc_opens_the_volumes_and_keeps_them() -> void:
	var hud: CanvasLayer = HUD.instantiate()
	add_child_autofree(hud)
	await wait_process_frames(2)
	var screen: SettingsScreen = hud.get_node(^"SettingsScreen")
	await _press(&"pause")
	assert_true(screen.is_open())
	assert_true(get_tree().paused)
	assert_has(Audio.heard, &"book_open")
	var before: int = Audio.mix.volume(SoundMix.MUSIC)
	await _press(&"ui_left")
	assert_eq(Audio.mix.volume(SoundMix.MUSIC), before - 1)
	assert_eq(screen.rows[SoundMix.MUSIC].step, before - 1)
	await _press(&"pause")
	assert_false(screen.is_open())
	assert_false(get_tree().paused)
	Audio.mix.set_volume(SoundMix.MUSIC, 0)
	Audio.mix.load_volumes()
	assert_eq(Audio.mix.volume(SoundMix.MUSIC), before - 1)


func test_esc_closes_another_page_first() -> void:
	var hud: CanvasLayer = HUD.instantiate()
	add_child_autofree(hud)
	await wait_process_frames(2)
	await _press(&"quests")
	assert_true((hud.get_node(^"QuestScreen") as MenuScreen).is_open())
	var esc: InputEventKey = InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await wait_process_frames(3)
	assert_false((hud.get_node(^"QuestScreen") as MenuScreen).is_open())
	assert_false((hud.get_node(^"SettingsScreen") as MenuScreen).is_open())


func test_clicking_a_notch() -> void:
	assert_eq(VolumeRow.step_at(0.0), 0)
	assert_eq(VolumeRow.step_at(VolumeRow.BAR_X + 1.0), 1)
	assert_eq(VolumeRow.step_at(VolumeRow.BAR_X + 9.5 * VolumeRow.PITCH), 10)
	assert_eq(VolumeRow.step_at(999.0), 10)


func test_loops_fade_into_each_other_and_come_back() -> void:
	var fader: LoopFader = LoopFader.new(SoundMix.MUSIC, -10.0)
	add_child_autofree(fader)
	fader.fade_to(Soundscape.MUSIC_PATH % &"haven", 0.05)
	assert_true(fader.is_playing())
	await wait_seconds(0.2)
	fader.fade_to(Soundscape.MUSIC_PATH % &"boss", 0.05)
	await wait_seconds(0.2)
	var playing: int = 0
	for player: AudioStreamPlayer in fader.get_children():
		playing += int(player.playing)
	assert_eq(playing, 1, "the old one stops after the fade")
	fader.fade_to("", 0.05)
	assert_false(fader.is_playing())
