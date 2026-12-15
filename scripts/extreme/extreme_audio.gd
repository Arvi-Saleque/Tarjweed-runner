extends Node
## ExtremeAudio - the Extreme soundtrack, made in code (no sound files):
## layers that grow with the run instead of one loud track.
##
## Sound styles (the player picks one; the music-free one is the default):
##   cinematic - a low drone, a heartbeat pulse and wind. No music.
##   nature    - only wind, the engine / water and the weather.
##   rhythm    - a dhol-and-tak beat that speeds up with the run.
## Every style has the ride's own sound (engine, wheels, water, steps).
##
## Intensity follows the run: it grows smoothly from 25% to 100% of the
## player's Extreme volume as the speed climbs, lifts a little during an
## event, and is eased so nothing jumps. The engine changes gear as it
## speeds up (car and bike). Everything goes through an "Extreme" bus with a
## gentle compressor and a hard limiter (-3 dB ceiling) into SFX, so the
## soundtrack can never get painfully loud, and the game's SFX switch still
## mutes it.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const RATE := 22050
const BUS := "Extreme"
const CEILING_DB := -3.0

static var _cache: Dictionary = {}

var _layers: Dictionary = {}
var _targets: Dictionary = {}
var _sound: String = "cinematic"
var _ride: String = "car"
var _weather: String = "sun"
var _slowmo: bool = false
var _level: float = 0.25
var _volume: float = 0.8


func _ready() -> void:
	if not GameManager.is_extreme_mode():
		queue_free()
		return
	add_to_group("extreme_audio")
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_sound = ExtremeMode.get_sound()
	_ride = ExtremeMode.get_ride()
	_volume = clampf(ExtremeMode.get_volume(), 0.0, 1.0)
	_ensure_bus()
	_add_layer("wind", _wind_loop())
	_add_layer("ride", _ride_loop(_ride))
	match _sound:
		ExtremeMode.SOUND_CINEMATIC:
			_add_layer("drone", _drone_loop())
			_add_layer("pulse", _pulse_loop())
		ExtremeMode.SOUND_RHYTHM:
			_add_layer("beat", _beat_loop())
	GameManager.game_over_triggered.connect(_on_game_over)


static func ensure_bus() -> void:
	if AudioServer.get_bus_index(BUS) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, BUS)
	var target := "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	AudioServer.set_bus_send(index, target)
	var comp := AudioEffectCompressor.new()
	comp.threshold = -14.0
	comp.ratio = 3.0
	comp.attack_us = 2000.0
	comp.release_ms = 220.0
	AudioServer.add_bus_effect(index, comp)
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = CEILING_DB
	AudioServer.add_bus_effect(index, limiter)


func _ensure_bus() -> void:
	ensure_bus()


func _add_layer(key: String, stream: AudioStream) -> void:
	var player := AudioStreamPlayer.new()
	player.name = "Layer_%s" % key
	player.stream = stream
	player.bus = BUS
	player.volume_db = -60.0
	add_child(player)
	player.play()
	_layers[key] = player
	_targets[key] = 0.0


func set_weather(weather: String) -> void:
	_weather = weather


func set_slowmo(on: bool) -> void:
	_slowmo = on


## Linear loudness each layer aims for (before the player's volume).
func layer_targets() -> Dictionary:
	return _targets.duplicate()


func current_level() -> float:
	return _level


func _process(delta: float) -> void:
	var t: float = GameManager.play_time + ExtremeMode.time_offset
	var goal_level: float = lerpf(0.25, 1.0, clampf(ExtremeMode.intensity_for_time(t), 0.0, 1.0))
	if not ExtremeEvents.kind_at(t).is_empty():
		goal_level = minf(goal_level + 0.15, 1.0)
	_level = move_toward(_level, goal_level, delta * 0.35)
	var on: bool = AudioManager.is_sfx_enabled() and GameManager.is_playing()
	var ratio: float = clampf(GameManager.get_speed_ratio(), 0.0, 1.0)
	var storm: float = 1.0 if _weather == "storm" else (0.5 if _weather == "rain" else 0.0)
	_targets["wind"] = 0.35 + 0.35 * ratio + 0.3 * storm
	_targets["ride"] = 0.55 + 0.25 * ratio
	if _layers.has("drone"):
		_targets["drone"] = 0.35 + 0.45 * _level
		_targets["pulse"] = 0.15 + 0.85 * _level
	if _layers.has("beat"):
		_targets["beat"] = 0.3 + 0.7 * _level
	for key: String in _layers:
		var player: AudioStreamPlayer = _layers[key]
		var linear: float = float(_targets[key]) * _level * _volume if on else 0.0
		if key == "ride" or key == "wind":
			# The ride and the wind are there from the start, a bit louder.
			linear = float(_targets[key]) * (0.45 + 0.55 * _level) * _volume if on else 0.0
		var goal_db: float = linear_to_db(maxf(linear, 0.0005))
		player.volume_db = move_toward(player.volume_db, goal_db, delta * 18.0)
		# Tempo / pitch follows the speed; Slow Motion drops it.
		var pitch := 1.0
		match key:
			"ride":
				if _ride == "car" or _ride == "bike":
					# Gears: the engine climbs, drops at each shift, climbs again.
					var g := ratio * 4.999
					var gear := floorf(g)
					pitch = lerpf(0.82, 1.18, g - gear) + gear * 0.07
				else:
					pitch = lerpf(0.85, 1.45, ratio)
				if GameManager.extreme_speed_scale > 1.05:
					pitch *= 1.12
			"pulse", "beat":
				pitch = lerpf(0.9, 1.35, _level)
			"wind":
				pitch = lerpf(0.9, 1.2, ratio)
		if _slowmo:
			pitch *= 0.7
		player.pitch_scale = lerpf(player.pitch_scale, pitch, clampf(delta * 2.0, 0.0, 1.0))


func _on_game_over() -> void:
	for key: String in _layers:
		var player: AudioStreamPlayer = _layers[key]
		var tween := create_tween()
		tween.tween_property(player, "volume_db", -60.0, 1.0)


# --- One-shot sounds -----------------------------------------------------

func whoosh() -> void:
	_one_shot(_whoosh_sound(), -6.0)


func power_up() -> void:
	_one_shot(_rise_sound(), -4.0)


func thunder() -> void:
	_one_shot(_thunder_sound(), -3.0)


## Two short rising tones before a random event.
func event_warning() -> void:
	_one_shot(_alert_sound(), -7.0)


func _one_shot(stream: AudioStream, db: float) -> void:
	if not AudioManager.is_sfx_enabled():
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = BUS
	player.volume_db = db + linear_to_db(maxf(_volume, 0.05))
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)


# =============================================================================
# Sound making
# =============================================================================

static func _make(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream


## A loop whose ends meet: the last 10% fades into the start.
static func _seamless(samples: PackedFloat32Array) -> PackedFloat32Array:
	var n := samples.size()
	var fade := int(n * 0.1)
	var out := PackedFloat32Array()
	out.resize(n - fade)
	for i in n - fade:
		out[i] = samples[i]
	for i in fade:
		var k := float(i) / float(fade)
		out[i] = samples[n - fade + i] * (1.0 - k) + samples[i] * k
	return out


static func _wind_loop() -> AudioStream:
	if _cache.has("wind"):
		return _cache["wind"]
	var n := RATE * 3
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var low := 0.0
	var band := 0.0
	for i in n:
		var t := float(i) / RATE
		low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.05)
		band = lerpf(band, low, 0.3)
		var gust := 0.6 + 0.4 * sin(TAU * 0.33 * t) * sin(TAU * 0.21 * t + 1.0)
		s[i] = band * 0.9 * gust
	var stream := _make(_seamless(s), true)
	_cache["wind"] = stream
	return stream


static func _ride_loop(ride: String) -> AudioStream:
	var key := "ride_%s" % ride
	if _cache.has(key):
		return _cache[key]
	var n := RATE * 2
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var low := 0.0
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		match ride:
			"car":
				# An engine: a buzzy low note with firing pulses.
				var f := 62.0
				var saw := fmod(t * f, 1.0) * 2.0 - 1.0
				v = saw * 0.32 + sin(TAU * f * 2.0 * t) * 0.18 + sin(TAU * f * 0.5 * t) * 0.25
				v *= 0.75 + 0.25 * sin(TAU * 31.0 * t)
			"bike":
				var f := 96.0
				var saw := fmod(t * f, 1.0) * 2.0 - 1.0
				v = saw * 0.28 + sin(TAU * f * 1.5 * t) * 0.14
				v *= 0.7 + 0.3 * sin(TAU * 48.0 * t)
			"boat":
				# Water rushing past and a small outboard hum.
				low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.12)
				v = low * 0.6 + sin(TAU * 110.0 * t) * 0.08 * (0.6 + 0.4 * sin(TAU * 4.0 * t))
			_:
				# Running feet: soft thuds twice a second on the gravel.
				var beat := fmod(t * 3.0, 1.0)
				low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.25)
				v = low * exp(-beat * 18.0) * 0.8 + sin(TAU * 70.0 * t) * exp(-beat * 22.0) * 0.4
		s[i] = v * 0.7
	var stream := _make(s, true)
	_cache[key] = stream
	return stream


static func _drone_loop() -> AudioStream:
	if _cache.has("drone"):
		return _cache["drone"]
	var n := RATE * 4
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / RATE
		# 55 Hz with its fifth, slowly breathing (4 s loop, whole cycles).
		var swell := 0.7 + 0.3 * sin(TAU * 0.25 * t)
		s[i] = (sin(TAU * 55.0 * t) * 0.5 + sin(TAU * 82.5 * t) * 0.25 + sin(TAU * 110.0 * t) * 0.12) * swell * 0.8
	var stream := _make(s, true)
	_cache["drone"] = stream
	return stream


static func _pulse_loop() -> AudioStream:
	if _cache.has("pulse"):
		return _cache["pulse"]
	# A heartbeat: lub-dub every 0.75 s (80 bpm), pitch speeds it up.
	var n := int(RATE * 0.75)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for hit in [[0.0, 1.0], [0.22, 0.7]]:
			var dt: float = t - float(hit[0])
			if dt >= 0.0:
				var f := 58.0 - 20.0 * minf(dt * 10.0, 1.0)
				v += sin(TAU * f * dt) * exp(-dt * 14.0) * float(hit[1])
		s[i] = v * 0.9
	var stream := _make(s, true)
	_cache["pulse"] = stream
	return stream


static func _beat_loop() -> AudioStream:
	if _cache.has("beat"):
		return _cache["beat"]
	# Two bars of a dhol-style beat at 100 bpm: boom . tak boom | boom tak . tak
	var beat_len := 60.0 / 100.0 / 2.0
	var pattern: Array = [["boom", 0], ["tak", 2], ["boom", 3], ["boom", 4], ["tak", 5], ["tak", 7]]
	var n := int(RATE * beat_len * 8.0)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for hit in pattern:
			var dt: float = t - float(hit[1]) * beat_len
			if dt < 0.0 or dt > 0.4:
				continue
			if str(hit[0]) == "boom":
				var f := 70.0 - 25.0 * minf(dt * 8.0, 1.0)
				v += sin(TAU * f * dt) * exp(-dt * 9.0) * 0.9
			else:
				v += (sin(TAU * 420.0 * dt) * 0.4 + rng.randf_range(-1.0, 1.0) * 0.35) * exp(-dt * 30.0)
		# A soft shaker on every half beat.
		var sub := fmod(t, beat_len * 0.5)
		v += rng.randf_range(-1.0, 1.0) * exp(-sub * 60.0) * 0.08
		s[i] = v * 0.8
	var stream := _make(s, true)
	_cache["beat"] = stream
	return stream


static func _whoosh_sound() -> AudioStream:
	if _cache.has("whoosh"):
		return _cache["whoosh"]
	var n := int(RATE * 0.45)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var low := 0.0
	for i in n:
		var k := float(i) / float(n)
		low = lerpf(low, rng.randf_range(-1.0, 1.0), lerpf(0.05, 0.4, k))
		s[i] = low * sin(PI * k) * 0.9
	var stream := _make(s, false)
	_cache["whoosh"] = stream
	return stream


static func _rise_sound() -> AudioStream:
	if _cache.has("rise"):
		return _cache["rise"]
	var n := int(RATE * 0.5)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var k := float(i) / float(n)
		phase += TAU * lerpf(330.0, 990.0, k * k) / RATE
		s[i] = (sin(phase) * 0.5 + sin(phase * 2.0) * 0.15) * minf(1.0, k * 20.0) * (1.0 - k) * 0.9
	var stream := _make(s, false)
	_cache["rise"] = stream
	return stream


static func _thunder_sound() -> AudioStream:
	if _cache.has("thunder"):
		return _cache["thunder"]
	var n := int(RATE * 2.2)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var low := 0.0
	for i in n:
		var k := float(i) / float(n)
		low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.02)
		var crackle := rng.randf_range(-1.0, 1.0) * exp(-k * 25.0) * 0.3
		s[i] = (low * 2.2 + crackle) * minf(1.0, k * 30.0) * pow(1.0 - k, 1.4)
	var stream := _make(s, false)
	_cache["thunder"] = stream
	return stream


static func _alert_sound() -> AudioStream:
	if _cache.has("alert"):
		return _cache["alert"]
	var n := int(RATE * 0.42)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var k := float(i) / float(n)
		var f := 620.0 if k < 0.45 else 880.0
		phase += TAU * f / RATE
		var local := fmod(k, 0.5) / 0.45
		var env := minf(1.0, local * 30.0) * maxf(0.0, 1.0 - local) if local <= 1.0 else 0.0
		s[i] = (sin(phase) * 0.55 + sin(phase * 3.0) * 0.12) * env * 0.8
	var stream := _make(s, false)
	_cache["alert"] = stream
	return stream
