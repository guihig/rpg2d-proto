class_name SoundBank
extends Resource
## Every sound effect of the game (data/audio/sounds.tres), found by id.

const PATH: String = "res://data/audio/sounds.tres"

@export var sounds: Array[SoundData] = []

var _by_id: Dictionary[StringName, SoundData] = {}
var _streams: Dictionary[String, AudioStream] = {}


func find(id: StringName) -> SoundData:
	if _by_id.is_empty():
		for sound: SoundData in sounds:
			_by_id[sound.id] = sound
	return _by_id.get(id)


## One of the takes of `sound`, loaded the first time it is heard.
func take(sound: SoundData) -> AudioStream:
	if sound.files.is_empty():
		return null
	var path: String = sound.files[randi() % sound.files.size()]
	if not _streams.has(path):
		_streams[path] = load(path) as AudioStream
	return _streams[path]
