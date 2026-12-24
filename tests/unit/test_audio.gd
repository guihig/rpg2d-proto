extends GutTest
## The sound bank covers everything that asks for a sound by name, the scores can
## be played, and volumes are kept.

const MusicMaker = preload("res://tools/content/audio/music_maker.gd")
const SCORES: String = "res://assets/_source/music/"

var mix: SoundMix


func before_each() -> void:
	mix = SoundMix.new()
	mix.path = "user://test_settings_%d.cfg" % randi()


func after_each() -> void:
	if FileAccess.file_exists(mix.path):
		DirAccess.remove_absolute(mix.path)
	Audio.mix.set_up()


func _has(id: String) -> void:
	assert_true(Audio.has_sound(StringName(id)), id)


func test_every_take_of_every_sound_is_there() -> void:
	assert_gt(Audio.BANK.sounds.size(), 100)
	for sound: SoundData in Audio.BANK.sounds:
		assert_false(sound.files.is_empty(), "%s" % sound.id)
		for file: String in sound.files:
			assert_true(ResourceLoader.exists(file), file)


## Every id written out in the code: Audio.play(&"coins"), play_at(&"hatch", ...).
func test_every_sound_the_code_names_exists() -> void:
	var call: RegEx = RegEx.create_from_string("Audio\\.play(?:_at)?\\(([^\\n]*)")
	var name: RegEx = RegEx.create_from_string('&"([a-z_]+)"')
	var found: int = 0
	var folders: PackedStringArray = ["res://src"]
	while not folders.is_empty():
		var folder: String = folders[-1]
		folders.remove_at(folders.size() - 1)
		for sub: String in DirAccess.get_directories_at(folder):
			folders.append(folder.path_join(sub))
		for file: String in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd") or file == "audio.gd":
				continue
			for line: RegExMatch in call.search_all(
				FileAccess.get_file_as_string(folder.path_join(file))
			):
				for id: RegExMatch in name.search_all(line.get_string(1)):
					found += 1
					_has(id.get_string(1))
	assert_gt(found, 40)


func test_every_class_and_skill_has_its_own_sound() -> void:
	for data: ClassData in GameState.all_classes():
		_has("attack_%s" % data.id)
		_has("charged_%s" % data.id)
		_has(SoundCues.skill_sound(data.interrupt.id))
		for skill: SkillData in data.skills:
			_has(SoundCues.skill_sound(skill.id))


func test_every_enemy_has_a_voice() -> void:
	for file: String in ResourceLoader.list_directory("res://data/enemies/"):
		var data: EnemyData = load("res://data/enemies/" + file)
		assert_true(EnemyVoice.MATERIALS.has(data.voice), "%s: %s" % [data.id, data.voice])
	for voice: StringName in EnemyVoice.MATERIALS:
		_has("alert_%s" % voice)
		_has("die_%s" % voice)
		_has("hit_%s" % EnemyVoice.MATERIALS[voice])


func test_a_cast_never_outlasts_its_sound() -> void:
	for file: String in ResourceLoader.list_directory("res://data/spells/"):
		var spell: SpellData = load("res://data/spells/" + file)
		var id: StringName = &"cast_magic" if spell.interruptible else &"cast_heavy"
		var stream: AudioStream = Audio.BANK.take(Audio.BANK.find(id))
		var fastest: float = EnemyVoice.cast_pitch(spell) * 1.03
		assert_gte(stream.get_length() / fastest, spell.cast_time - 0.05, "%s" % spell.id)


func test_every_place_has_music_and_a_background() -> void:
	var pieces: Array[StringName] = [
		Soundscape.TITLE, Soundscape.NIGHT, Soundscape.BOSS, Soundscape.LAST_BOSS
	]
	for file: String in ResourceLoader.list_directory("res://data/zones/"):
		var zone: ZoneData = load("res://data/zones/" + file)
		assert_true(Soundscape.PLACES.has(zone.id), "%s" % zone.id)
	for place: StringName in Soundscape.PLACES:
		pieces.append(Soundscape.piece_for(place, false, true))
		assert_true(ResourceLoader.exists(Soundscape.AMBIENCE_PATH % Soundscape.PLACES[place][0]))
		assert_true(ResourceLoader.exists(Soundscape.AMBIENCE_PATH % Soundscape.PLACES[place][1]))
		_has("step_%s" % Soundscape.PLACES[place][2])
	for piece: StringName in pieces:
		assert_true(ResourceLoader.exists(Soundscape.MUSIC_PATH % piece), "%s" % piece)


func test_the_night_has_its_own_music_outdoors_only() -> void:
	assert_eq(Soundscape.piece_for(&"haven", false, false), &"haven")
	assert_eq(Soundscape.piece_for(&"haven", true, false), &"night")
	assert_eq(Soundscape.piece_for(&"mirefen", true, false), &"mirefen")
	assert_eq(Soundscape.piece_for(&"burrows", true, true), &"burrows")


func test_every_score_adds_up() -> void:
	for file: String in DirAccess.get_files_at(SCORES):
		var maker: MusicMaker = MusicMaker.new()
		maker.read(FileAccess.get_file_as_string(SCORES + file))
		assert_gt(maker.notes().size(), 100, file)
		assert_eq(maker.errors, PackedStringArray(), file)
		var built: AudioStream = load(Soundscape.MUSIC_PATH % file.get_basename())
		assert_almost_eq(built.get_length(), maker.seconds(), 0.05, "%s: rebuild it" % file)


func test_score_mistakes_are_named() -> void:
	var maker: MusicMaker = MusicMaker.new()
	maker.read("beats 4\nvoice lead flute\nplay A\npart A\nchords C | G\nlead c4 d4 | e4*4")
	assert_eq(maker.errors.size(), 1)
	assert_string_contains(maker.errors[0], "bar 1")


func test_notes_and_chords_are_read_right() -> void:
	assert_eq(MusicMaker.midi("c4"), 60)
	assert_eq(MusicMaker.midi("f#5"), 78)
	assert_eq(MusicMaker.midi("bb3"), 58)
	assert_eq(MusicMaker.midi("h4"), -1)
	assert_eq(MusicMaker.chord("F#m"), {"root": 6, "steps": [0, 3, 7, 10]})
	assert_eq(MusicMaker.chord("Bb").root, 10)


func test_volumes_are_kept() -> void:
	mix.set_up()
	assert_eq(mix.volume(SoundMix.MUSIC), SoundMix.START_VOLUME)
	mix.set_volume(SoundMix.MUSIC, 3)
	mix.set_volume(SoundMix.EFFECTS, 99)
	assert_eq(mix.save_volumes(), OK)
	var again: SoundMix = SoundMix.new()
	again.path = mix.path
	again.set_up()
	assert_eq(again.volume(SoundMix.MUSIC), 3)
	assert_eq(again.volume(SoundMix.EFFECTS), SoundMix.STEPS)


func test_zero_is_silent_and_menus_follow_the_effects() -> void:
	mix.set_up()
	mix.set_volume(SoundMix.EFFECTS, 0)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(SoundMix.EFFECTS)))
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(SoundMix.INTERFACE)))
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index(SoundMix.MUSIC)))
	assert_almost_eq(SoundMix.decibels(SoundMix.STEPS), 0.0, 0.01)
	assert_lt(SoundMix.decibels(3), SoundMix.decibels(4))
