extends RefCounted
## Chime - small sounds made in code (no sound files): a bright "ting" for a
## caught firefly that climbs a note with each catch in a row, a sparkly run
## of notes for "সুপার দৌড়", a soft whoosh for the dash, and soft rain.
## Each sound is built once and kept.

const RATE := 22050
## A friendly major scale (C5 upward), so climbing catches sound like a tune.
const SCALE: Array[float] = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5, 1174.66, 1318.51]

static var _cache: Dictionary = {}


## The note for the nth catch in a row (wraps round the scale).
static func catch_note(step: int) -> AudioStream:
	return tone(SCALE[step % SCALE.size()], 0.28, 0.55)


## A clean bell-like tone: a sine with a soft octave and a quick fade.
static func tone(freq: float, seconds: float, volume: float = 0.5) -> AudioStream:
	var key := "tone_%d_%d_%d" % [int(freq), int(seconds * 100.0), int(volume * 100.0)]
	if _cache.has(key):
		return _cache[key]
	var count := int(RATE * seconds)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / RATE
		var env := minf(1.0, t * 180.0) * exp(-t * 9.0)
		var v := sin(TAU * freq * t) * 0.75 + sin(TAU * freq * 2.0 * t) * 0.18 + sin(TAU * freq * 3.01 * t) * 0.07
		data.encode_s16(i * 2, int(clampf(v * env * volume, -1.0, 1.0) * 32767.0))
	var stream := _make(data)
	_cache[key] = stream
	return stream


## A quick rising run of four notes: "সুপার দৌড়!".
static func sparkle_run() -> AudioStream:
	if _cache.has("sparkle"):
		return _cache["sparkle"]
	var notes: Array[float] = [783.99, 987.77, 1174.66, 1567.98]
	var step := int(RATE * 0.07)
	var tail := int(RATE * 0.35)
	var count := step * notes.size() + tail
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var v := 0.0
		for n in notes.size():
			var start := n * step
			if i < start:
				continue
			var t := float(i - start) / RATE
			v += sin(TAU * notes[n] * t) * exp(-t * 7.0) * minf(1.0, t * 200.0) * 0.32
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var stream := _make(data)
	_cache["sparkle"] = stream
	return stream


## A soft airy whoosh for the dash (filtered noise that swells and fades).
static func whoosh() -> AudioStream:
	if _cache.has("whoosh"):
		return _cache["whoosh"]
	var count := int(RATE * 0.45)
	var data := PackedByteArray()
	data.resize(count * 2)
	var low := 0.0
	for i in count:
		var t := float(i) / float(count)
		low = lerpf(low, randf_range(-1.0, 1.0), 0.08 + 0.25 * t)
		var env := sin(PI * t) * 0.35
		data.encode_s16(i * 2, int(clampf(low * env, -1.0, 1.0) * 32767.0))
	var stream := _make(data)
	_cache["whoosh"] = stream
	return stream


## Two seconds of gentle rain that loops (soft noise with little drops).
static func rain_loop(heavy: bool) -> AudioStream:
	var key := "rain_heavy" if heavy else "rain"
	if _cache.has(key):
		return _cache[key]
	var count := RATE * 2
	var data := PackedByteArray()
	data.resize(count * 2)
	var low := 0.0
	var level := 0.16 if heavy else 0.11
	for i in count:
		low = lerpf(low, randf_range(-1.0, 1.0), 0.35)
		var v := low * level
		if randf() < (0.0016 if heavy else 0.0009):
			v += randf_range(0.15, 0.3)
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var stream := _make(data)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	_cache[key] = stream
	return stream


## A far-away, soft rumble after a lightning flash (never a loud crack).
static func rumble() -> AudioStream:
	if _cache.has("rumble"):
		return _cache["rumble"]
	var count := int(RATE * 1.6)
	var data := PackedByteArray()
	data.resize(count * 2)
	var low := 0.0
	for i in count:
		var t := float(i) / float(count)
		low = lerpf(low, randf_range(-1.0, 1.0), 0.012)
		var env := minf(1.0, t * 6.0) * pow(1.0 - t, 1.6) * 1.6
		data.encode_s16(i * 2, int(clampf(low * env, -1.0, 1.0) * 32767.0))
	var stream := _make(data)
	_cache["rumble"] = stream
	return stream


static func _make(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream
