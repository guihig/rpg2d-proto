class_name LoopFader
extends Node
## Plays one long loop at a time (a piece of music, a place's ambience) and
## crossfades to the next. A piece you come back to goes on where it was.

const SILENT_DB: float = -60.0

## Resource path of what plays now ("" = nothing).
var current: String = ""
var _volume_db: float = 0.0
var _players: Array[AudioStreamPlayer] = []
var _tweens: Array[Tween] = [null, null]
var _active: int = 0
## Path -> seconds into it when it was last faded out.
var _places: Dictionary[String, float] = {}


func _init(bus: StringName = &"Master", volume_db: float = 0.0) -> void:
	_volume_db = volume_db
	for i: int in 2:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = bus
		player.volume_db = SILENT_DB
		add_child(player)
		_players.append(player)


## Fades to the loop at `path` ("" = to silence). `resume` goes on where it was.
func fade_to(path: String, seconds: float, resume: bool = true) -> void:
	if path == current:
		return
	var old: AudioStreamPlayer = _players[_active]
	if current != "":
		_places[current] = old.get_playback_position()
	_fade(_active, SILENT_DB, seconds)
	current = path
	if path == "":
		return
	_active = 1 - _active
	var player: AudioStreamPlayer = _players[_active]
	player.stream = _looping(path)
	player.volume_db = SILENT_DB
	player.play(_places.get(path, 0.0) if resume else 0.0)
	_fade(_active, _volume_db, seconds)


func is_playing() -> bool:
	return current != ""


func _exit_tree() -> void:
	for player: AudioStreamPlayer in _players:
		player.stop()
		player.stream = null


func _looping(path: String) -> AudioStream:
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	return stream


func _fade(index: int, to_db: float, seconds: float) -> void:
	if _tweens[index] != null:
		_tweens[index].kill()
	var player: AudioStreamPlayer = _players[index]
	var tween: Tween = create_tween()
	_tweens[index] = tween
	# In loudness, not decibels, or a fade in is silent for most of its time.
	tween.tween_method(
		func(share: float) -> void: player.volume_db = linear_to_db(maxf(share, 0.001)),
		db_to_linear(player.volume_db),
		db_to_linear(to_db),
		seconds
	)
	if to_db <= SILENT_DB:
		tween.tween_callback(player.stop)
