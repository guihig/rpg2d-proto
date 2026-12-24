extends RefCounted
## Turns the recipes of sfx_content.gd into sound. A sound is a few layers on top
## of each other; a layer is a wave whose pitch slides from one note to another,
## or noise through a filter that moves. Options (all in seconds, hertz, shares):
##   at      starts later            a     attack (default 0.002)
##   p       how fast it dies: 1 slow … 6 a snap (default 3)
##   hold    stays loud this long before dying
##   lp      [from, to] low-pass     bp    [from, to] band-pass (whistle, wind)
##   q       how narrow bp is (default 2)
##   hp      cuts what is below
##   vib     [times per second, share of the pitch]
##   trem    [times per second, depth]
##   fm      [ratio, strength] a second tone bends this one (metal, growls)
##   bend    how early the pitch slides (default 3; 1 = evenly)

const Synth = preload("res://tools/content/audio/synth.gd")
const RATE: int = Synth.RATE
## Loudness every sound is brought to; SoundData.volume_db says the rest.
const LEVEL: float = 0.24
## …but its peaks are never pushed further than this into the limiter.
const LOUDEST_PEAK: float = 1.5


static func layer(
	wave: String, from: float, to: float, seconds: float, gain: float = 1.0, more: Dictionary = {}
) -> Dictionary:
	var made: Dictionary = {"wave": wave, "from": from, "to": to, "d": seconds, "gain": gain}
	made.merge(more)
	return made


static func render(recipe: Dictionary, take: int) -> PackedFloat32Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("%s %d" % [recipe.id, take])
	var seconds: float = 0.0
	for part: Dictionary in recipe.layers:
		seconds = maxf(seconds, float(part.d) + float(part.get("at", 0.0)))
	var ring: float = recipe.get("room", 0.0)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(int((seconds + (0.25 + ring if ring > 0.0 else 0.0)) * RATE))
	# Takes differ a little in pitch, like two real blows would.
	var shift: float = 1.0 if take == 0 else rng.randf_range(0.88, 1.13)
	for part: Dictionary in recipe.layers:
		Synth.mix(out, _wave(part, shift, rng), int(float(part.get("at", 0.0)) * RATE), part.gain)
	if ring > 0.0:
		Synth.mix(out, Synth.room(out, ring), 0, 0.25 + ring * 0.35)
	Synth.thin(out, 35.0)
	# Judged by what small speakers play (and ears notice), not by the deep end.
	var heard: PackedFloat32Array = out.duplicate()
	Synth.thin(heard, 220.0)
	var gain: float = LEVEL / maxf(Synth.loudness(heard), 0.0001)
	Synth.scale(out, minf(gain, LOUDEST_PEAK / maxf(Synth.peak(out), 0.0001)))
	Synth.limit(out, 0.6)
	out = _without_silence(out)
	Synth.trim_ends(out)
	return out


static func _without_silence(sound: PackedFloat32Array) -> PackedFloat32Array:
	var end: int = sound.size()
	while end > 200 and absf(sound[end - 1]) < 0.0015:
		end -= 1
	return sound.slice(0, end)


static func _wave(part: Dictionary, shift: float, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var count: int = int(float(part.d) * RATE)
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(count)
	var from: float = part.from * shift
	var slide: float = part.to * shift / maxf(from, 1.0)
	var vib: Array = part.get("vib", [0.0, 0.0])
	var fm: Array = part.get("fm", [0.0, 0.0])
	var bend: float = part.get("bend", 3.0)
	var wave: String = part.wave
	var phase: float = 0.0
	var other: float = 0.0
	for i: int in count:
		if wave == "noise":
			out[i] = rng.randf_range(-1.0, 1.0)
			continue
		var t: float = float(i) / count
		var freq: float = from * pow(slide, 1.0 - pow(1.0 - t, bend))
		if vib[1] > 0.0:
			freq *= 1.0 + vib[1] * sin(TAU * vib[0] * i / RATE)
		if fm[1] > 0.0:
			other = fposmod(other + freq * fm[0] / RATE, 1.0)
			freq *= 1.0 + fm[1] * sin(TAU * other)
		phase = fposmod(phase + freq / RATE, 1.0)
		match wave:
			"sine":
				out[i] = sin(TAU * phase)
			"tri":
				out[i] = 1.0 - 4.0 * absf(phase - 0.5)
			"saw":
				out[i] = 2.0 * phase - 1.0
			"square":
				out[i] = 0.7 if phase < 0.5 else -0.7
			"pulse":
				out[i] = 0.8 if phase < 0.25 else -0.4
	_filter(out, part)
	_shape(out, part)
	return out


static func _filter(sound: PackedFloat32Array, part: Dictionary) -> void:
	if part.has("lp") or part.has("bp"):
		var narrow: bool = part.has("bp")
		var range_hz: Array = part.bp if narrow else part.lp
		var damp: float = 1.0 / float(part.get("q", 2.0 if narrow else 0.8))
		var low: float = 0.0
		var band: float = 0.0
		var ratio: float = float(range_hz[1]) / float(range_hz[0])
		var k: float = 0.0
		for i: int in sound.size():
			if i % 32 == 0:
				var hz: float = range_hz[0] * pow(ratio, float(i) / sound.size())
				k = 2.0 * sin(PI * minf(hz, RATE * 0.16) / RATE)
			low += k * band
			var high: float = sound[i] - low - damp * band
			band += k * high
			sound[i] = band if narrow else low
	if part.has("hp"):
		Synth.thin(sound, part.hp)


static func _shape(sound: PackedFloat32Array, part: Dictionary) -> void:
	var count: int = sound.size()
	var rise: float = maxf(float(part.get("a", 0.002)) * RATE, 1.0)
	var hold: float = float(part.get("hold", 0.0)) * RATE
	var power: float = part.get("p", 3.0)
	var trem: Array = part.get("trem", [0.0, 0.0])
	for i: int in count:
		var level: float = minf(1.0, i / rise)
		if i > hold:
			level *= pow(1.0 - (i - hold) / maxf(count - hold, 1.0), power)
		if trem[1] > 0.0:
			level *= 1.0 - trem[1] * (0.5 + 0.5 * sin(TAU * trem[0] * i / RATE))
		sound[i] *= level
