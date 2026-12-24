extends RefCounted
## The orchestra of tools/content/audio/music_maker.gd: `play(name, midi, seconds)`
## gives one note, its fading tail included. Sustained instruments read a wave
## table that goes from bright to dark, plucked ones are a string of noise
## (Karplus-Strong), bells are a few loose partials, drums are noise and a falling
## tone. Notes are cached: pieces repeat a lot of them.

const Synth = preload("res://tools/content/audio/synth.gd")
const RATE: int = Synth.RATE

## Sustained instruments. `bright` and `dark`: how fast the harmonics fall off
## (higher = softer) at the attack and once settled; `odd` leaves the even
## harmonics this strong; the rest is seconds, cents and shares.
const TONES: Dictionary[StringName, Dictionary] = {
	&"flute":
	{"bright": 2.4, "dark": 3.0, "attack": 0.06, "release": 0.14, "vibrato": 14.0, "breath": 0.035},
	&"ocarina":
	{"bright": 3.4, "dark": 4.2, "attack": 0.05, "release": 0.18, "vibrato": 10.0, "breath": 0.02},
	&"reed":
	{
		"bright": 1.3,
		"dark": 1.7,
		"odd": 0.12,
		"attack": 0.04,
		"release": 0.1,
		"vibrato": 8.0,
		"breath": 0.012
	},
	&"strings":
	{
		"bright": 1.55,
		"dark": 1.8,
		"attack": 0.22,
		"release": 0.45,
		"vibrato": 9.0,
		"detune": [-7.0, 0.0, 8.0]
	},
	&"cello":
	{
		"bright": 1.3,
		"dark": 1.75,
		"attack": 0.07,
		"release": 0.2,
		"vibrato": 9.0,
		"detune": [-4.0, 4.0]
	},
	&"pad": {"bright": 2.4, "dark": 2.8, "attack": 0.6, "release": 1.1, "detune": [-9.0, 0.0, 9.0]},
	&"horn":
	{
		"bright": 1.25,
		"dark": 1.9,
		"attack": 0.06,
		"release": 0.18,
		"vibrato": 6.0,
		"detune": [-3.0, 3.0],
		"settle": 0.25
	},
	&"choir":
	{
		"formants": [[620.0, 1.0], [1080.0, 0.55], [2500.0, 0.16]],
		"attack": 0.3,
		"release": 0.6,
		"vibrato": 16.0,
		"detune": [-11.0, 0.0, 10.0],
		"breath": 0.012
	},
	&"pulse":
	{
		"bright": 1.15,
		"dark": 1.5,
		"odd": 0.35,
		"attack": 0.008,
		"release": 0.07,
		"vibrato": 10.0,
		"settle": 0.12,
		"sag": 0.5
	},
	&"bass":
	{"bright": 1.7, "dark": 2.6, "attack": 0.01, "release": 0.12, "settle": 0.18, "sag": 0.45},
}
## Plucked strings: [how long it rings (seconds at middle C), softness 0..1, body].
const STRINGS: Dictionary[StringName, Array] = {
	&"harp": [2.4, 0.55, 0.25], &"lute": [1.3, 0.3, 0.45], &"pizz": [0.32, 0.6, 0.6]
}
## Struck things: [seconds, [[partial, strength, how much faster it dies]...]].
const BELLS: Dictionary[StringName, Array] = {
	&"bell": [2.6, [[1.0, 1.0, 1.0], [2.76, 0.45, 1.8], [5.4, 0.22, 3.2], [8.9, 0.08, 5.0]]],
	&"marimba": [0.7, [[1.0, 1.0, 1.0], [3.93, 0.28, 3.0], [9.2, 0.07, 6.0]]],
	&"toll":
	[
		5.0,
		[[0.5, 0.6, 0.6], [1.0, 1.0, 1.0], [1.19, 0.6, 1.2], [2.0, 0.45, 1.8], [2.74, 0.25, 2.6]]
	],
}

var _cache: Dictionary[String, PackedFloat32Array] = {}
var _tables: Dictionary[String, PackedFloat32Array] = {}


static func has_instrument(name: StringName) -> bool:
	return name == &"kit" or TONES.has(name) or STRINGS.has(name) or BELLS.has(name)


static func hertz(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)


func play(name: StringName, midi: int, seconds: float) -> PackedFloat32Array:
	var key: String = "%s %d %.3f" % [name, midi, seconds]
	if not _cache.has(key):
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = hash(key)
		if TONES.has(name):
			_cache[key] = _tone(name, hertz(midi), seconds, rng)
		elif STRINGS.has(name):
			_cache[key] = _string(STRINGS[name], midi, seconds, rng)
		else:
			_cache[key] = _bell(BELLS[name], hertz(midi))
	return _cache[key]


## One hit of the kit. k: kick, s: snare, h: hat, x: shaker, r: rim, t: tom,
## T: great drum, c: cymbal, j: tambourine.
func drum(hit: String) -> PackedFloat32Array:
	var key: String = "drum " + hit
	if _cache.has(key):
		return _cache[key]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(key)
	match hit:
		"k":
			_cache[key] = _thump(118.0, 46.0, 0.26, 0.12, 2600.0, rng)
		"t":
			_cache[key] = _thump(190.0, 98.0, 0.4, 0.1, 2200.0, rng)
		"T":
			_cache[key] = _thump(96.0, 52.0, 0.95, 0.22, 900.0, rng)
		"s":
			_cache[key] = _thump(230.0, 170.0, 0.2, 0.75, 6500.0, rng)
		"r":
			_cache[key] = _thump(820.0, 760.0, 0.05, 0.3, 7000.0, rng)
		"h":
			_cache[key] = _hiss(0.06, 7000.0, 0.0, rng)
		"x":
			_cache[key] = _hiss(0.1, 5200.0, 0.022, rng)
		"j":
			_cache[key] = _hiss(0.2, 6400.0, 0.004, rng)
		"c":
			_cache[key] = _hiss(1.9, 3800.0, 0.004, rng)
	return _cache.get(key, PackedFloat32Array())


func _tone(
	name: StringName, freq: float, seconds: float, rng: RandomNumberGenerator
) -> PackedFloat32Array:
	var how: Dictionary = TONES[name]
	var bright: PackedFloat32Array = _table(name, freq, true)
	var dark: PackedFloat32Array = _table(name, freq, false)
	var attack: float = minf(how.attack, seconds * 0.6)
	var release: float = how.release
	var count: int = int((seconds + release) * RATE)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var held: int = int(seconds * RATE)
	var rise: float = 1.0 / maxf(attack * RATE, 1.0)
	var fall: float = 1.0 / (release * RATE)
	var settle: float = 1.0 / (float(how.get("settle", 0.5)) * RATE)
	var sag: float = how.get("sag", 0.12)
	var depth: float = float(how.get("vibrato", 0.0)) / 1200.0 * log(2.0)
	var breath: float = how.get("breath", 0.0)
	var cents: Array = how.get("detune", [0.0])
	for voice: float in cents:
		var phase: float = rng.randf() * Synth.TABLE
		var step: float = freq * pow(2.0, voice / 1200.0) * Synth.TABLE / RATE
		var sway: float = rng.randf() * TAU
		var rate: float = TAU * (5.0 + voice * 0.03) / RATE
		var air: float = 0.0
		var share: float = 1.0 / sqrt(cents.size())
		for i: int in count:
			var level: float = minf(1.0, i * rise)
			var age: float = exp(-i * settle * 2.0)
			level *= 1.0 - sag * (1.0 - age)
			if i > held:
				var left: float = 1.0 - (i - held) * fall
				level *= left * left
			var late: float = clampf((i - 5000) * 0.0001, 0.0, 1.0)
			phase += step * (1.0 + depth * late * sin(i * rate + sway))
			if phase >= Synth.TABLE:
				phase -= Synth.TABLE
			var at: int = int(phase)
			var part: float = phase - at
			var a: float = bright[at] + (bright[at + 1] - bright[at]) * part
			var b: float = dark[at] + (dark[at + 1] - dark[at]) * part
			var value: float = b + (a - b) * age
			if breath > 0.0:
				air += (rng.randf_range(-1.0, 1.0) - air) * 0.35
				value += air * breath * (1.0 + 3.0 * age)
			out[i] += value * level * share
	return out


## The wave of a sustained instrument near `freq`, about equally loud for all.
func _table(name: StringName, freq: float, bright: bool) -> PackedFloat32Array:
	var key: String = "%s %.2f %s" % [name, freq, bright]
	if _tables.has(key):
		return _tables[key]
	var how: Dictionary = TONES[name]
	var harmonics: PackedFloat32Array = PackedFloat32Array()
	var power: float = 0.0
	for h: int in mini(40, int(RATE * 0.4 / freq)):
		var strength: float = 0.0
		if how.has("formants"):
			var hz: float = freq * (h + 1)
			strength = 0.05 / (h + 1)
			for formant: Array in how.formants:
				var off: float = (hz - formant[0]) / (110.0 + formant[0] * 0.12)
				strength += formant[1] * exp(-off * off) / sqrt(h + 1.0)
		else:
			strength = pow(h + 1.0, -float(how.bright if bright else how.dark))
			if h % 2 == 1:
				strength *= how.get("odd", 1.0)
		harmonics.append(strength)
		power += strength * strength
	for h: int in harmonics.size():
		harmonics[h] *= 0.45 / sqrt(maxf(power, 0.0001))
	_tables[key] = Synth.table(harmonics, freq)
	return _tables[key]


func _string(
	how: Array, midi: int, seconds: float, rng: RandomNumberGenerator
) -> PackedFloat32Array:
	var freq: float = hertz(midi)
	# High strings die sooner. A note let go early is damped a little after.
	var rings: float = float(how[0]) * pow(2.0, (60 - midi) / 26.0)
	var count: int = int(minf(rings * 1.6, maxf(seconds, 0.2) + rings * 0.7) * RATE)
	var length: float = RATE / freq - 0.5
	var span: int = int(length)
	var part: float = length - span
	var line: PackedFloat32Array = Synth.noise(span + 1, rng)
	Synth.soften(line, lerpf(9000.0, 1800.0, how[1]) + freq)
	var top: float = Synth.peak(line)
	Synth.scale(line, 0.9 / maxf(top, 0.01))
	var keep: float = pow(0.001, 1.0 / (freq * rings))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var head: int = 0
	var last: float = 0.0
	var size: int = line.size()
	for i: int in count:
		var next: int = head + 1 if head + 1 < size else 0
		var now: float = line[head] * part + line[next] * (1.0 - part)
		line[head] = (now + last) * 0.5 * keep
		last = now
		out[i] = now
		head = next
	var tail: int = mini(count, int(0.08 * RATE))
	for i: int in tail:
		out[count - 1 - i] *= float(i) / tail
	# The wooden body: a soft low copy.
	var body: PackedFloat32Array = out.duplicate()
	Synth.soften(body, 260.0)
	Synth.mix(out, body, 0, float(how[2]) * 2.0)
	return out


func _bell(how: Array, freq: float) -> PackedFloat32Array:
	var count: int = int(float(how[0]) * RATE)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	for partial: Array in how[1]:
		var step: float = TAU * freq * float(partial[0]) / RATE
		if step > PI * 0.9:
			continue
		var fade: float = exp(-6.0 * float(partial[2]) / count)
		var level: float = float(partial[1]) * 0.6
		for i: int in count:
			out[i] += sin(i * step) * level
			level *= fade
	for i: int in 40:
		out[i] *= i / 40.0
	return out


func _thump(
	from: float, to: float, seconds: float, rattle: float, dull: float, rng: RandomNumberGenerator
) -> PackedFloat32Array:
	var count: int = int(seconds * RATE)
	var skin: PackedFloat32Array = Synth.noise(count, rng)
	Synth.soften(skin, dull)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var phase: float = 0.0
	for i: int in count:
		var t: float = float(i) / count
		phase += TAU * (to + (from - to) * exp(-t * 14.0)) / RATE
		var level: float = (1.0 - t) * exp(-t * 3.0)
		out[i] = sin(phase) * level * (1.0 - rattle * 0.5) + skin[i] * rattle * exp(-t * 9.0)
	return out


func _hiss(
	seconds: float, above: float, attack: float, rng: RandomNumberGenerator
) -> PackedFloat32Array:
	var out: PackedFloat32Array = Synth.noise(int(seconds * RATE), rng)
	Synth.thin(out, above)
	Synth.thin(out, above * 0.6)
	var rise: float = maxf(attack * RATE, 1.0)
	for i: int in out.size():
		var t: float = float(i) / out.size()
		out[i] *= minf(1.0, i / rise) * exp(-t * 5.0) * (1.0 - t) * 0.5
	return out
