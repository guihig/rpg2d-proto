class_name SoundMix
extends RefCounted
## The mixing desk: one audio bus per channel, the player's volume for each
## (0-10, kept in user://settings.cfg, not in the save), and what places and
## menus do to the sound (caves echo, an open book muffles the music).

const MUSIC: StringName = &"Music"
const EFFECTS: StringName = &"Effects"
const AMBIENCE: StringName = &"Ambience"
## Menu sounds: on their own bus (no echo), but they follow the Effects volume.
const INTERFACE: StringName = &"Interface"
## The channels the player sets.
const CHANNELS: Array[StringName] = [MUSIC, EFFECTS, AMBIENCE]
const STEPS: int = 10
const START_VOLUME: int = 7
const SECTION: String = "sound"
const MUFFLED_HZ: float = 900.0
## Lifts the whole mix: at the starting volumes the world plays at about
## -21 LUFS and a boss at -17.
const MAKEUP_DB: float = 5.0

## Overridable (tests point it at a scratch file).
var path: String = "user://settings.cfg"
var _volumes: Dictionary[StringName, int] = {}
var _echo: AudioEffectReverb
var _muffle: AudioEffectLowPassFilter


## The volume of a step in decibels: even steps to the ear, and 0 is silence.
static func decibels(step: int) -> float:
	return linear_to_db(pow(float(clampi(step, 0, STEPS)) / STEPS, 1.7))


## Makes the buses (once) and sets the saved volumes.
func set_up() -> void:
	for bus: StringName in [MUSIC, EFFECTS, AMBIENCE, INTERFACE]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	if AudioServer.get_bus_effect_count(0) == 0:
		# Ten blows at once never crackle.
		var limiter: AudioEffectHardLimiter = AudioEffectHardLimiter.new()
		limiter.pre_gain_db = MAKEUP_DB
		AudioServer.add_bus_effect(0, limiter)
	_echo = AudioEffectReverb.new()
	_echo.room_size = 0.55
	_echo.damping = 0.6
	_echo.wet = 0.16
	_echo.dry = 1.0
	_echo.hipass = 0.2
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = MUFFLED_HZ
	_only_effect(EFFECTS, _echo)
	_only_effect(MUSIC, _muffle)
	load_volumes()


func volume(channel: StringName) -> int:
	return _volumes.get(channel, START_VOLUME)


func set_volume(channel: StringName, step: int) -> void:
	_volumes[channel] = clampi(step, 0, STEPS)
	_apply()


func load_volumes() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)  # a missing file just means the defaults
	for channel: StringName in CHANNELS:
		_volumes[channel] = clampi(
			int(file.get_value(SECTION, String(channel).to_lower(), START_VOLUME)), 0, STEPS
		)
	_apply()


func save_volumes() -> Error:
	var file: ConfigFile = ConfigFile.new()
	file.load(path)  # keep other settings that may be in there
	for channel: StringName in CHANNELS:
		file.set_value(SECTION, String(channel).to_lower(), volume(channel))
	return file.save(path)


func set_cave(on: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(EFFECTS), 0, on)


func set_muffled(on: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(MUSIC), 0, on)


func _only_effect(bus: StringName, effect: AudioEffect) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	while AudioServer.get_bus_effect_count(index) > 0:
		AudioServer.remove_bus_effect(index, 0)
	AudioServer.add_bus_effect(index, effect)
	AudioServer.set_bus_effect_enabled(index, 0, false)


func _apply() -> void:
	for channel: StringName in CHANNELS:
		_set_bus(channel, volume(channel))
	_set_bus(INTERFACE, volume(EFFECTS))


func _set_bus(bus: StringName, step: int) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, step <= 0)
	AudioServer.set_bus_volume_db(index, decibels(maxi(step, 1)))
