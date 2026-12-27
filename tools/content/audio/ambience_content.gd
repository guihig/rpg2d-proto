extends RefCounted
## The background of each kind of place, for tools/build_audio.gd: seamless loops
## of wind, water and fire (moving noise) with small things scattered over them
## (birds, crickets, frogs, drips).

const Synth = preload("res://tools/content/audio/synth.gd")
const Maker = preload("res://tools/content/audio/sfx_maker.gd")
const RATE: int = Synth.RATE
const SECONDS: float = 24.0
const OVERLAP: float = 2.0
## Name -> loudness (RMS of its loudest second).
const LOOPS: Dictionary[StringName, float] = {
	&"meadow": 0.05,
	&"night": 0.045,
	&"wood": 0.055,
	&"marsh": 0.055,
	&"ridge": 0.075,
	&"cave": 0.05,
	&"deep": 0.07,
	&"fire": 0.07,
	&"shore": 0.06,
	&"dunes": 0.05,
	&"blizzard": 0.055,
	&"undersea": 0.05,
	&"glass": 0.04,
	&"hush": 0.02,
}

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _out: PackedFloat32Array


func render(name: StringName) -> PackedFloat32Array:
	_rng.seed = hash(name)
	_out = PackedFloat32Array()
	_out.resize(int(SECONDS * RATE))
	match name:
		&"meadow":
			_wind(420.0, 0.5, 2)
			_scatter(16, _bird)
		&"night":
			_wind(260.0, 0.35, 2)
			for from: float in [4100.0, 4450.0, 3800.0]:
				_crickets(from)
		&"wood":
			_wind(620.0, 0.7, 3)
			_scatter(7, _bird)
			_scatter(4, _owl)
		&"marsh":
			_wind(230.0, 0.45, 2)
			_scatter(13, _frog)
			_scatter(26, _bubble)
		&"ridge":
			_wind(150.0, 1.3, 3)
			_wind(900.0, 0.18, 5)
			_scatter(18, _lava)
		&"cave":
			_wind(170.0, 0.8, 2)
			_scatter(15, _drip)
		&"deep":
			_wind(110.0, 1.5, 2)
			_drone()
			_scatter(5, _drip)
		&"fire":
			_wind(300.0, 0.35, 7)
			_scatter(150, _crackle)
		&"shore":
			_wind(300.0, 0.3, 3)
			_waves()
			_scatter(5, _gull)
		&"dunes":
			_wind(520.0, 0.6, 2)
			_wind(1700.0, 0.12, 5)
			_scatter(3, _bird)
		&"blizzard":
			_wind(210.0, 0.9, 3)
			_wind(640.0, 0.5, 4)
			_wind(2300.0, 0.1, 7)
		&"undersea":
			_wind(120.0, 1.0, 2)
			_wind(320.0, 0.45, 3)
			_scatter(16, _bubble)
		&"glass":
			_wind(420.0, 0.6, 3)
			_wind(1500.0, 0.16, 5)
			_scatter(9, _chime)
		&"hush":
			_wind(90.0, 1.0, 1)
			_wind(260.0, 0.15, 2)
	Synth.scale(_out, LOOPS[name] / maxf(Synth.loudness(_out, 1.0), 0.0001))
	Synth.limit(_out)
	return _out


## Noise under `cutoff` that swells `gusts` times per loop.
func _wind(cutoff: float, gain: float, gusts: int) -> void:
	var air: PackedFloat32Array = Synth.noise(int((SECONDS + OVERLAP) * RATE), _rng)
	Synth.soften(air, cutoff)
	Synth.soften(air, cutoff * 1.6)
	air = Synth.seamless(air, OVERLAP)
	for i: int in air.size():
		var turn: float = TAU * i / air.size()
		air[i] *= 0.65 + 0.25 * sin(turn * gusts) + 0.1 * sin(turn * (gusts * 2 + 1) + 1.0)
	# As loud as `gain` says, whatever the filter left of it.
	Synth.mix(_out, air, 0, gain * 0.05 / maxf(Synth.loudness(air, 1.0), 0.0001))


## Swells that roll in and drain off the sand, one every six seconds.
func _waves() -> void:
	var foam: PackedFloat32Array = Synth.noise(int((SECONDS + OVERLAP) * RATE), _rng)
	Synth.soften(foam, 1100.0)
	foam = Synth.seamless(foam, OVERLAP)
	for i: int in foam.size():
		var turn: float = fmod(float(i) / RATE, 6.0) / 6.0
		var swell: float = smoothstep(0.0, 0.3, turn) * (1.0 - smoothstep(0.3, 1.0, turn))
		foam[i] *= swell * swell
	Synth.mix(_out, foam, 0, 0.05 / maxf(Synth.loudness(foam, 1.0), 0.0001))


func _gull(at: float) -> void:
	var from: float = _rng.randf_range(1100.0, 1500.0)
	for i: int in _rng.randi_range(2, 4):
		_put(at + i * 0.34, 0.07, _blip(from * 1.3, from * 0.8, 0.26, {"a": 0.04, "p": 1.3}))


func _scatter(count: int, make: Callable) -> void:
	for i: int in count:
		var at: float = (i + _rng.randf_range(0.05, 0.95)) / count * SECONDS
		make.call(at)


func _put(at: float, gain: float, sound: PackedFloat32Array) -> void:
	Synth.mix(_out, sound, int(fmod(at, SECONDS) * RATE), gain, true)


func _blip(from: float, to: float, seconds: float, more: Dictionary = {}) -> PackedFloat32Array:
	return Maker.render(
		{"id": str(_rng.randi()), "layers": [Maker.layer("sine", from, to, seconds, 1.0, more)]}, 0
	)


func _bird(at: float) -> void:
	var base: float = _rng.randf_range(2300.0, 3900.0)
	var gain: float = _rng.randf_range(0.06, 0.2)
	for i: int in _rng.randi_range(2, 5):
		var to: float = base * _rng.randf_range(0.8, 1.3)
		_put(at + i * 0.13, gain, _blip(base, to, 0.09, {"a": 0.015, "p": 1.5, "bend": 1}))


func _owl(at: float) -> void:
	for i: int in 3:
		var late: float = [0.0, 0.42, 0.6][i]
		_put(at + late, 0.13, _blip(390, 345, 0.32, {"a": 0.06, "p": 1.4, "vib": [6.0, 0.01]}))


func _crickets(from: float) -> void:
	var chirp: PackedFloat32Array = _blip(
		from, from, 0.17, {"trem": [58.0, 1.0], "a": 0.03, "p": 1}
	)
	var every: float = SECONDS / _rng.randi_range(24, 34)
	var gain: float = _rng.randf_range(0.03, 0.07)
	var at: float = _rng.randf()
	while at < SECONDS:
		if _rng.randf() < 0.8:
			_put(at, gain, chirp)
		at += every


func _frog(at: float) -> void:
	var from: float = _rng.randf_range(150.0, 260.0)
	var croak: Dictionary = {"trem": [34.0, 1.0], "fm": [2.0, 0.5], "a": 0.03, "p": 1.2}
	for i: int in _rng.randi_range(1, 3):
		_put(at + i * 0.36, _rng.randf_range(0.08, 0.2), _blip(from, from * 1.2, 0.24, croak))


func _bubble(at: float) -> void:
	var from: float = _rng.randf_range(200.0, 480.0)
	_put(at, _rng.randf_range(0.05, 0.16), _blip(from, from * 2.2, 0.07, {"bend": 1}))


## Daylight, ringing a little in the broken glass.
func _chime(at: float) -> void:
	var base: float = [1318.5, 1568.0, 1760.0, 2349.3][_rng.randi_range(0, 3)]
	_put(at, _rng.randf_range(0.03, 0.09), _blip(base, base, 0.9, {"a": 0.004, "p": 4.0}))


func _lava(at: float) -> void:
	var from: float = _rng.randf_range(60.0, 110.0)
	_put(at, _rng.randf_range(0.2, 0.5), _blip(from, from * 1.9, 0.2, {"bend": 1, "a": 0.02}))


func _drip(at: float) -> void:
	var from: float = _rng.randf_range(900.0, 1900.0)
	var drop: PackedFloat32Array = _blip(from, from * 1.5, 0.06, {"bend": 1})
	drop.resize(int(1.4 * RATE))
	Synth.mix(drop, Synth.room(drop, 0.9), 0, 0.8)
	_put(at, _rng.randf_range(0.08, 0.25), drop)


func _crackle(at: float) -> void:
	var snap: Dictionary = {
		"id": str(_rng.randi()),
		"layers":
		[
			Maker.layer(
				"noise", 0, 0, _rng.randf_range(0.008, 0.03), 1.0, {"bp": [2600, 1500], "p": 4}
			)
		]
	}
	_put(at, _rng.randf_range(0.05, 0.45), Maker.render(snap, 0))


## Two very low notes that beat against each other (whole turns per loop).
func _drone() -> void:
	for low: float in [55.0, 82.5, 55.25]:
		var step: float = TAU * roundf(low * SECONDS) / SECONDS / RATE
		for i: int in _out.size():
			_out[i] += sin(i * step) * 0.02
