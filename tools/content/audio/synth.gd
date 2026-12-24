extends RefCounted
## Sound-making basics for tools/build_audio.gd: envelopes, filters, a room
## (reverb), loudness and files. Everything is mono PackedFloat32Array at RATE
## unless it says otherwise. Seeded, so every run gives the same samples.

const RATE: int = 32000
const TABLE: int = 2048


## One cycle of a wave with these harmonic strengths (index 0 = the note itself),
## leaving out what `freq` would push past hearing (no aliasing).
static func table(harmonics: PackedFloat32Array, freq: float) -> PackedFloat32Array:
	var wave: PackedFloat32Array = PackedFloat32Array()
	wave.resize(TABLE + 1)
	for h: int in harmonics.size():
		if harmonics[h] == 0.0 or freq * (h + 1) > RATE * 0.45:
			continue
		var step: float = TAU * (h + 1) / TABLE
		for i: int in TABLE + 1:
			wave[i] += sin(i * step) * harmonics[h]
	return wave


static func noise(count: int, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	for i: int in count:
		out[i] = rng.randf_range(-1.0, 1.0)
	return out


## Adds `from` × `gain` into `into`, starting at sample `at`. What runs past the
## end wraps to the start when `wrap` is set (loops), or is lost.
static func mix(
	into: PackedFloat32Array, from: PackedFloat32Array, at: int, gain: float, wrap: bool = false
) -> void:
	var size: int = into.size()
	var j: int = at
	for i: int in from.size():
		if j >= size:
			if not wrap:
				return
			j -= size
		into[j] += from[i] * gain
		j += 1


## A plain low-pass (6 dB per octave), in place.
static func soften(sound: PackedFloat32Array, cutoff: float) -> void:
	var k: float = 1.0 - exp(-TAU * cutoff / RATE)
	var low: float = 0.0
	for i: int in sound.size():
		low += (sound[i] - low) * k
		sound[i] = low


## Takes away what is below `cutoff`, in place.
static func thin(sound: PackedFloat32Array, cutoff: float) -> void:
	var k: float = 1.0 - exp(-TAU * cutoff / RATE)
	var low: float = 0.0
	for i: int in sound.size():
		low += (sound[i] - low) * k
		sound[i] -= low


## The echo of `dry` in a room (only the echo). `length` 0..1 is how long it
## rings, `spread` shifts the walls, so two calls make a left and a right side.
static func room(dry: PackedFloat32Array, length: float, spread: int = 0) -> PackedFloat32Array:
	var size: int = dry.size()
	var wet: PackedFloat32Array = PackedFloat32Array()
	wet.resize(size)
	var feedback: float = 0.7 + 0.24 * length
	for walls: int in [809, 863, 926, 983, 1031, 1129]:
		var line: PackedFloat32Array = PackedFloat32Array()
		line.resize(walls + spread)
		var span: int = line.size()
		var head: int = 0
		var damp: float = 0.0
		for i: int in size:
			var out: float = line[head]
			damp += (out - damp) * 0.6
			line[head] = dry[i] + damp * feedback
			wet[i] += out * 0.16
			head += 1
			if head == span:
				head = 0
	for walls: int in [403, 320, 163]:
		var line: PackedFloat32Array = PackedFloat32Array()
		line.resize(walls + spread)
		var span: int = line.size()
		var head: int = 0
		for i: int in size:
			var held: float = line[head]
			var put: float = wet[i] + held * 0.5
			line[head] = put
			wet[i] = held - put * 0.5
			head += 1
			if head == span:
				head = 0
	return wet


static func peak(sound: PackedFloat32Array) -> float:
	var top: float = 0.0
	for value: float in sound:
		top = maxf(top, absf(value))
	return top


## How loud the loudest `window` seconds are (RMS).
static func loudness(sound: PackedFloat32Array, window: float = 0.06) -> float:
	var span: int = mini(int(window * RATE), sound.size())
	var total: float = 0.0
	var best: float = 0.0
	for i: int in sound.size():
		total += sound[i] * sound[i]
		if i >= span:
			total -= sound[i - span] * sound[i - span]
		best = maxf(best, total)
	return sqrt(best / maxi(span, 1))


static func scale(sound: PackedFloat32Array, gain: float) -> void:
	for i: int in sound.size():
		sound[i] *= gain


## Bends peaks over `knee` smoothly under 0.97 instead of cutting them off.
static func limit(sound: PackedFloat32Array, knee: float = 0.7) -> void:
	var head: float = 0.97 - knee
	for i: int in sound.size():
		var value: float = sound[i]
		if absf(value) > knee:
			sound[i] = signf(value) * (knee + head * tanh((absf(value) - knee) / head))


## Short fades so a sound never starts or ends with a click.
static func trim_ends(sound: PackedFloat32Array) -> void:
	var fade: int = mini(int(0.004 * RATE), sound.size() / 2)
	for i: int in fade:
		sound[sound.size() - 1 - i] *= float(i) / fade
	for i: int in mini(24, sound.size()):
		sound[i] *= i / 24.0


## Folds the last `overlap` seconds over the start, so noise loops without a seam.
static func seamless(sound: PackedFloat32Array, overlap: float) -> PackedFloat32Array:
	var span: int = int(overlap * RATE)
	var size: int = sound.size() - span
	var out: PackedFloat32Array = sound.slice(0, size)
	for i: int in span:
		var share: float = float(i) / span
		out[i] = out[i] * sqrt(share) + sound[size + i] * sqrt(1.0 - share)
	return out


## Writes 16-bit WAV: one array is mono, two are left and right.
static func save_wav(path: String, sides: Array[PackedFloat32Array]) -> Error:
	var count: int = sides[0].size()
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2 * sides.size())
	var at: int = 0
	for i: int in count:
		for side: PackedFloat32Array in sides:
			data.encode_s16(at, roundi(clampf(side[i], -1.0, 1.0) * 32767.0))
			at += 2
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = sides.size() == 2
	wav.data = data
	return wav.save_to_wav(path)
