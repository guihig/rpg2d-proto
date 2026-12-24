extends RefCounted
## Plays the scores in assets/_source/music/*.txt into looping stereo sound, for
## tools/build_audio.gd. A score is plain text:
##
##   bpm 96            speed, in beats per minute
##   beats 4           beats in a bar
##   room 0.5 0.3      the hall: how long it rings (0-1) and how much of it
##   play A A B        the order of the parts; the whole thing loops
##   voice lead flute vol=-6 pan=0.2 oct=4 fold=g3 echo=0.3
##
##   part A
##   chords Dm | Bb | F C | A7        bars; two chords share a bar evenly
##   lead a4 d5 e5*2 | f5*3 - | ...   notes: pitch, *beats (1 if left out)
##   lead@.5 a4 d5 ...                the same with half a beat as the unit
##   harp@.5 ~ 1 3 5 8 5 3 1 3        ~ : notes of the bar's chord by number
##                                    (8 = 1 an octave up), + for several at once
##   drums@.5 k h s h                 a kit voice: letters of Instruments.drum()
##
## "-" is a rest, "%" repeats the bar before, "!" after a note is louder, ","
## softer. A line shorter than its part starts over. Every bar must add up to
## `beats`, or the build fails. Voice `oct` is where chord note 1 sits; `fold`
## keeps chord notes within an octave above that pitch (smooth pads); `echo`
## repeats notes, softer, three quarters of a beat later.

const Synth = preload("res://tools/content/audio/synth.gd")
const Instruments = preload("res://tools/content/audio/instruments.gd")
const PITCHES: Dictionary[String, int] = {"c": 0, "d": 2, "e": 4, "f": 5, "g": 7, "a": 9, "b": 11}
const CHORDS: Dictionary[String, Array] = {
	"": [0, 4, 7, 11],
	"m": [0, 3, 7, 10],
	"7": [0, 4, 7, 10],
	"dim": [0, 3, 6, 9],
	"sus": [0, 5, 7, 10],
}
const LOUDER: float = 1.35
const SOFTER: float = 0.62
## Loudness every piece is brought to (RMS of its loudest three seconds).
const LEVEL: float = 0.17

var errors: PackedStringArray = []
var _instruments: Instruments = Instruments.new()
var _bpm: float = 100.0
var _beats: float = 4.0
var _room: Vector2 = Vector2(0.5, 0.25)
var _order: PackedStringArray = []
var _voices: Dictionary[String, Dictionary] = {}
## Part name -> {"bars": int, "chords": [bar -> chord names], "lines": [...]}.
var _parts: Dictionary[String, Dictionary] = {}


## [left, right], or an empty array after a mistake (see `errors`).
func render(text: String) -> Array[PackedFloat32Array]:
	read(text)
	if not errors.is_empty():
		return []
	var size: int = roundi(seconds() * Synth.RATE)
	var tracks: Dictionary[String, PackedFloat32Array] = {}
	for voice: String in _voices:
		tracks[voice] = PackedFloat32Array()
		tracks[voice].resize(size)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(text)
	for note: Dictionary in notes():
		_place(note, tracks[note.voice], rng)
	return _mix_down(tracks, size)


func seconds() -> float:
	var bars: int = 0
	for part: String in _order:
		bars += _parts[part].bars
	return bars * _beats * 60.0 / _bpm


## Every note of the piece: {voice, at (beats), beats, midi or drum, gain}.
func notes() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var start: float = 0.0
	for part_name: String in _order:
		var part: Dictionary = _parts[part_name]
		for line: Dictionary in part.lines:
			for bar: int in part.bars:
				_play_bar(line, part.chords[bar], bar, start + bar * _beats, found)
		start += part.bars * _beats
	return found


# --- Reading ------------------------------------------------------------


func read(text: String) -> void:
	var part: Dictionary = {}
	for raw: String in text.split("\n"):
		var line: String = raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var words: PackedStringArray = line.split(" ", false)
		match words[0]:
			"bpm":
				_bpm = float(words[1])
			"beats":
				_beats = float(words[1])
			"room":
				_room = Vector2(float(words[1]), float(words[2]))
			"play":
				_order = words.slice(1)
			"voice":
				_read_voice(words)
			"part":
				part = {"bars": 0, "chords": [], "lines": []}
				_parts[words[1]] = part
			"chords":
				for bar: PackedStringArray in _bars(words.slice(1)):
					part.chords.append(bar)
				part.bars = part.chords.size()
			_:
				_read_line(words, part)
	for name: String in _order:
		if not _parts.has(name):
			errors.append("no part %s" % name)


func _read_voice(words: PackedStringArray) -> void:
	var voice: Dictionary = {
		"instrument": StringName(words[2]),
		"vol": 0.0,
		"pan": 0.0,
		"oct": 3,
		"fold": -1,
		"echo": 0.0
	}
	if not Instruments.has_instrument(voice.instrument):
		errors.append("no instrument %s" % words[2])
	for word: String in words.slice(3):
		var pair: PackedStringArray = word.split("=")
		voice[pair[0]] = midi(pair[1]) if pair[0] == "fold" else float(pair[1])
	_voices[words[1]] = voice


func _read_line(words: PackedStringArray, part: Dictionary) -> void:
	var name: PackedStringArray = words[0].split("@")
	if not _voices.has(name[0]):
		errors.append("no voice %s" % name[0])
		return
	var by_chord: bool = words.size() > 1 and words[1] == "~"
	var unit: float = float(name[1]) if name.size() > 1 else 1.0
	var line: Dictionary = {"voice": name[0], "by_chord": by_chord, "bars": []}
	for bar: PackedStringArray in _bars(words.slice(2 if by_chord else 1)):
		var tokens: Array[Dictionary] = []
		var total: float = 0.0
		for word: String in bar:
			var token: Dictionary = _token(word, unit)
			total += token.beats
			tokens.append(token)
		if not is_equal_approx(total, _beats):
			errors.append(
				"%s: bar %d adds up to %s beats: %s" % [words[0], line.bars.size() + 1, total, bar]
			)
		line.bars.append(tokens)
	part.lines.append(line)


func _bars(words: PackedStringArray) -> Array[PackedStringArray]:
	var bars: Array[PackedStringArray] = [PackedStringArray()]
	for word: String in words:
		if word == "|":
			bars.append(PackedStringArray())
		elif word == "%":
			bars[-1] = bars[-2].duplicate()
		else:
			bars[-1].append(word)
	return bars


func _token(word: String, unit: float) -> Dictionary:
	var gain: float = 1.0
	if word.ends_with("!"):
		gain = LOUDER
	elif word.ends_with(","):
		gain = SOFTER
	var pair: PackedStringArray = word.trim_suffix("!").trim_suffix(",").split("*")
	return {
		"what": pair[0], "beats": unit * (float(pair[1]) if pair.size() > 1 else 1.0), "gain": gain
	}


## "c4", "f#5", "bb3" as a MIDI number (c4 = 60), -1 if it isn't a note.
static func midi(name: String) -> int:
	if name.length() < 2 or not PITCHES.has(name[0]) or not name[-1].is_valid_int():
		return -1
	var pitch: int = PITCHES[name[0]] + 12 * (int(name[-1]) + 1)
	for sign: String in name.substr(1, name.length() - 2):
		pitch += 1 if sign == "#" else -1
	return pitch


## The root (0-11) and the steps above it of a chord name ("F#m", "Bb", "A7").
static func chord(name: String) -> Dictionary:
	var length: int = 2 if name.length() > 1 and name[1] in ["#", "b"] else 1
	var root: int = midi(name.substr(0, length).to_lower() + "0") - 12
	return {"root": posmod(root, 12), "steps": CHORDS.get(name.substr(length), [])}


# --- Playing ------------------------------------------------------------


func _play_bar(
	line: Dictionary, chords: PackedStringArray, bar: int, start: float, into: Array[Dictionary]
) -> void:
	var at: float = 0.0
	for token: Dictionary in line.bars[bar % line.bars.size()]:
		var here: float = at
		at += token.beats
		if token.what == "-":
			continue
		var now: String = chords[mini(int(here / _beats * chords.size()), chords.size() - 1)]
		for what: String in (token.what as String).split("+"):
			var note: Dictionary = {
				"voice": line.voice, "at": start + here, "beats": token.beats, "gain": token.gain
			}
			if _voices[line.voice].instrument == &"kit":
				note.drum = what
			elif line.by_chord:
				note.midi = _chord_note(now, int(what), _voices[line.voice])
			else:
				note.midi = midi(what)
			if note.get("midi", 0) < 0:
				errors.append("%s: %s is not a note" % [line.voice, what])
				continue
			into.append(note)


func _chord_note(name: String, number: int, voice: Dictionary) -> int:
	var harmony: Dictionary = chord(name)
	if harmony.steps.is_empty():
		errors.append("no chord %s" % name)
		return -1
	var step: int = [1, 3, 5, 7].find(posmod(number - 1, 7) + 1)
	if step < 0:
		errors.append("chords have no note %d" % number)
		return -1
	var note: int = harmony.root + harmony.steps[step]
	if voice.fold >= 0:
		return int(voice.fold) + posmod(note - int(voice.fold), 12)
	return note + 12 * (int(voice.oct) + 1) + 12 * floori((number - 1) / 7.0)


func _place(note: Dictionary, track: PackedFloat32Array, rng: RandomNumberGenerator) -> void:
	var voice: Dictionary = _voices[note.voice]
	var beat: float = 60.0 / _bpm
	# People are never exactly on time, nor equally loud.
	var at: float = maxf(0.0, note.at * beat + rng.randf_range(-0.005, 0.007))
	var gain: float = note.gain * db_to_linear(rng.randf_range(-1.2, 0.6))
	var sound: PackedFloat32Array
	if note.has("drum"):
		sound = _instruments.drum(note.drum)
	else:
		sound = _instruments.play(voice.instrument, note.midi, note.beats * beat * 0.96)
	Synth.mix(track, sound, int(at * Synth.RATE), gain, true)
	if voice.echo > 0.0:
		for again: int in [1, 2]:
			var later: int = int(fmod(at + beat * 0.75 * again, seconds()) * Synth.RATE)
			Synth.mix(track, sound, later, gain * pow(voice.echo, again), true)


func _mix_down(
	tracks: Dictionary[String, PackedFloat32Array], size: int
) -> Array[PackedFloat32Array]:
	var left: PackedFloat32Array = PackedFloat32Array()
	left.resize(size)
	var right: PackedFloat32Array = left.duplicate()
	var send: PackedFloat32Array = left.duplicate()
	for name: String in tracks:
		var voice: Dictionary = _voices[name]
		var gain: float = db_to_linear(voice.vol)
		var angle: float = (float(voice.pan) + 1.0) * PI / 4.0
		Synth.mix(left, tracks[name], 0, gain * cos(angle) * 1.414)
		Synth.mix(right, tracks[name], 0, gain * sin(angle) * 1.414)
		if name != "low" and name != "bass":
			Synth.mix(send, tracks[name], 0, gain)
	Synth.thin(send, 180.0)
	# The hall starts out ringing with the end of the piece, so it loops cleanly.
	var lead_in: int = mini(size, 2 * Synth.RATE)
	send = send.slice(size - lead_in) + send
	var sides: Array[PackedFloat32Array] = [left, right]
	for i: int in 2:
		Synth.mix(sides[i], Synth.room(send, _room.x, i * 23).slice(lead_in), 0, _room.y)
	var loud: float = maxf(Synth.loudness(left, 3.0), Synth.loudness(right, 3.0))
	for side: PackedFloat32Array in sides:
		Synth.scale(side, LEVEL / maxf(loud, 0.0001))
		Synth.limit(side)
	return sides
