extends SceneTree
## Makes all of the game's sound from text sources, like the art:
##   assets/audio/sfx/*.wav        effects (tools/content/audio/sfx_content.gd)
##   assets/audio/ambience/*.ogg   places (tools/content/audio/ambience_content.gd)
##   assets/audio/music/*.ogg      pieces (assets/_source/music/*.txt; the format is
##                                 at the top of tools/content/audio/music_maker.gd)
##   data/audio/sounds.tres        the SoundBank: volumes and takes
##   godot --headless -s tools/build_audio.gd [-- sfx | ambience | music | <piece>…]
##   godot --headless --import     (then re-import)
## Takes about a minute. Needs ffmpeg for the .ogg files. OVERWRITES its outputs:
## edit the sources instead. The same source always gives the same sound.

const Synth = preload("res://tools/content/audio/synth.gd")
const SfxMaker = preload("res://tools/content/audio/sfx_maker.gd")
const SfxContent = preload("res://tools/content/audio/sfx_content.gd")
const Ambience = preload("res://tools/content/audio/ambience_content.gd")
const MusicMaker = preload("res://tools/content/audio/music_maker.gd")
const SCORES: String = "res://assets/_source/music/"
const SFX: String = "res://assets/audio/sfx/"
const AMBIENCE: String = "res://assets/audio/ambience/"
const MUSIC: String = "res://assets/audio/music/"
## Vorbis quality (0-10): about 70 kbit/s for stereo at our rate.
const QUALITY: String = "3"

var _jobs: Array[Callable] = []
var _errors: PackedStringArray = []
var _lock: Mutex = Mutex.new()


func _init() -> void:
	for folder: String in [SFX, AMBIENCE, MUSIC, SoundBank.PATH.get_base_dir()]:
		DirAccess.make_dir_recursive_absolute(folder)
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	var all: bool = wanted.is_empty()
	for file: String in DirAccess.get_files_at(SCORES):
		if all or wanted.has("music") or wanted.has(file.get_basename()):
			_jobs.append(_build_piece.bind(file.get_basename()))
	if all or wanted.has("ambience"):
		for place: StringName in Ambience.LOOPS:
			_jobs.append(_build_ambience.bind(place))
	if all or wanted.has("sfx"):
		var content: SfxContent = SfxContent.new()
		_save_bank(content.recipes)
		for recipe: Dictionary in content.recipes:
			_jobs.append(_build_sfx.bind(recipe))
	var group: int = WorkerThreadPool.add_group_task(
		func(i: int) -> void: _jobs[i].call(), _jobs.size(), -1, true
	)
	WorkerThreadPool.wait_for_group_task_completion(group)
	for error: String in _errors:
		push_error(error)
	print("Audio: %d built, %d problems" % [_jobs.size() - _errors.size(), _errors.size()])
	quit(0 if _errors.is_empty() else 1)


func _build_sfx(recipe: Dictionary) -> void:
	for take: int in recipe.get("takes", 1):
		var sound: PackedFloat32Array = SfxMaker.render(recipe, take)
		_check(Synth.save_wav(_sfx_path(recipe, take), [sound]) == OK, "can't write " + recipe.id)


func _build_ambience(place: StringName) -> void:
	_save_ogg(AMBIENCE + place + ".ogg", [Ambience.new().render(place)])


func _build_piece(piece: String) -> void:
	var maker: MusicMaker = MusicMaker.new()
	var sides: Array[PackedFloat32Array] = maker.render(
		FileAccess.get_file_as_string(SCORES + piece + ".txt")
	)
	for error: String in maker.errors:
		_check(false, "%s: %s" % [piece, error])
	if not sides.is_empty():
		_save_ogg(MUSIC + piece + ".ogg", sides)


func _save_ogg(path: String, sides: Array[PackedFloat32Array]) -> void:
	var out: String = ProjectSettings.globalize_path(path)
	var wav: String = OS.get_temp_dir().path_join("rpg2d_" + path.get_file() + ".wav")
	Synth.save_wav(wav, sides)
	var said: Array = []
	var exact: PackedStringArray = ["-fflags", "+bitexact", "-flags:a", "+bitexact"]
	var arguments: PackedStringArray = ["-v", "error", "-y", "-i", wav, "-map_metadata", "-1"]
	arguments.append_array(["-c:a", "libvorbis", "-q:a", QUALITY])
	arguments.append_array(exact)
	arguments.append(out)
	var code: int = OS.execute("ffmpeg", arguments, said, true)
	DirAccess.remove_absolute(wav)
	_check(code == 0, "ffmpeg (%d) on %s: %s" % [code, path, said])


func _save_bank(recipes: Array[Dictionary]) -> void:
	var bank: SoundBank = SoundBank.new()
	for recipe: Dictionary in recipes:
		var sound: SoundData = SoundData.new()
		sound.id = StringName(recipe.id)
		for take: int in recipe.get("takes", 1):
			sound.files.append(_sfx_path(recipe, take))
		sound.volume_db = recipe.volume
		sound.jitter = recipe.get("jitter", 0.06)
		sound.gap = recipe.get("gap", 0.03)
		sound.bus = &"Interface" if recipe.get("ui", false) else &"Effects"
		bank.sounds.append(sound)
	_check(ResourceSaver.save(bank, SoundBank.PATH) == OK, "can't write the sound bank")


func _sfx_path(recipe: Dictionary, take: int) -> String:
	if recipe.get("takes", 1) == 1:
		return "%s%s.wav" % [SFX, recipe.id]
	return "%s%s_%d.wav" % [SFX, recipe.id, take + 1]


func _check(ok: bool, error: String) -> void:
	if ok:
		return
	_lock.lock()
	_errors.append(error)
	_lock.unlock()
