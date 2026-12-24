extends Node
## All sound goes through here. Audio.play(&"coins") for what belongs to the hero
## or a menu, Audio.play_at(&"die_beast", position) for what happens somewhere.
## Ids and volumes: data/audio/sounds.tres, made by tools/build_audio.gd. Music and
## ambience choose themselves (`scape`), volumes are in `mix`.

const BANK: SoundBank = preload("res://data/audio/sounds.tres")
const VOICES: int = 16
const PLACED_VOICES: int = 24
## Farther than this from the middle of the screen nothing is heard (px).
const EARSHOT: float = 420.0

var mix: SoundMix = SoundMix.new()
var scape: Soundscape
## The last sounds played, newest last (for tests and bots).
var heard: Array[StringName] = []
var _voices: Array[AudioStreamPlayer] = []
var _placed: Array[AudioStreamPlayer2D] = []
## Sound id -> seconds until it may play again.
var _gaps: Dictionary[StringName, float] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mix.set_up()
	for i: int in VOICES:
		_voices.append(AudioStreamPlayer.new())
		add_child(_voices[i])
	for i: int in PLACED_VOICES:
		_placed.append(make_placed())
		add_child(_placed[i])
	scape = Soundscape.new(mix)
	scape.name = "Soundscape"
	add_child(scape)
	var cues: SoundCues = SoundCues.new()
	cues.name = "SoundCues"
	add_child(cues)


func _process(delta: float) -> void:
	# Hitstop slows delta down; sound goes on.
	var passed: float = delta / maxf(Engine.time_scale, 0.0001)
	for id: StringName in _gaps.keys():
		_gaps[id] -= passed
		if _gaps[id] <= 0.0:
			_gaps.erase(id)


func has_sound(id: StringName) -> bool:
	return BANK.find(id) != null


## Plays a sound as loud everywhere, `louder` dB over its own volume and `after`
## seconds from now.
func play(id: StringName, louder: float = 0.0, pitch: float = 1.0, after: float = 0.0) -> void:
	if after > 0.0:
		get_tree().create_timer(after).timeout.connect(play.bind(id, louder, pitch))
		return
	var sound: SoundData = _begin(id)
	if sound == null:
		return
	# The free voice, or the one that has been at it longest.
	var voice: AudioStreamPlayer = _voices[0]
	for other: AudioStreamPlayer in _voices:
		if not other.playing:
			voice = other
			break
		if other.get_playback_position() > voice.get_playback_position():
			voice = other
	voice.stream = BANK.take(sound)
	voice.bus = sound.bus
	voice.volume_db = sound.volume_db + louder
	voice.pitch_scale = pitch * _wobble(sound)
	voice.play()


## Plays a sound at a place in the world: softer from afar, and from its side.
func play_at(id: StringName, at: Vector2, louder: float = 0.0, pitch: float = 1.0) -> void:
	if _is_far(at):
		return
	for voice: AudioStreamPlayer2D in _placed:
		if voice.playing:
			continue
		var sound: SoundData = _begin(id)
		if sound == null:
			return
		start(voice, sound, louder, pitch)
		voice.global_position = at
		return


## A voice for something that keeps its own (a cast that may be cut short).
func make_placed() -> AudioStreamPlayer2D:
	var voice: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	voice.max_distance = EARSHOT
	voice.attenuation = 1.4
	voice.panning_strength = 0.8
	return voice


func start(
	voice: AudioStreamPlayer2D, sound: SoundData, louder: float = 0.0, pitch: float = 1.0
) -> void:
	voice.stream = BANK.take(sound)
	voice.bus = sound.bus
	voice.volume_db = sound.volume_db + louder
	voice.pitch_scale = pitch * _wobble(sound)
	voice.play()


func _begin(id: StringName) -> SoundData:
	var sound: SoundData = BANK.find(id)
	if sound == null:
		push_warning("Audio: no sound called %s" % id)
		return null
	if _gaps.has(id):
		return null
	_gaps[id] = sound.gap
	heard.append(id)
	if heard.size() > 64:
		heard.pop_front()
	return sound


func _wobble(sound: SoundData) -> float:
	return randf_range(1.0 - sound.jitter, 1.0 + sound.jitter)


func _is_far(at: Vector2) -> bool:
	var camera: Camera2D = get_viewport().get_camera_2d()
	return camera != null and camera.get_screen_center_position().distance_to(at) > EARSHOT


func _exit_tree() -> void:
	for voice: Node in _voices + _placed:
		voice.call(&"stop")
		voice.set(&"stream", null)
