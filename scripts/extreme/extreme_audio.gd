extends Node
## ExtremeAudio - the Extreme soundtrack: layers that grow with the run
## instead of one loud track.
##
## Sound styles (the player picks one; the music-free one is the default):
##   cinematic - a low drone, a heartbeat pulse, the ride and the place.
##   nature    - only the ride, the wind, the place and the weather.
##   rhythm    - a dhol-and-tak beat that speeds up with the run.
##
## Every style has, whatever the style:
##   ride   the ride's own sound: a recorded car engine and motorbike engine
##          (both change gear as they speed up), a deep inboard engine for
##          the boat, a propeller for the plane, footsteps for the runner.
##   hull   the boat only: water rushing past the hull, faster with speed.
##   wind   air rushing past; much louder and higher on the plane.
##   place  the map's own background (PLACES): waves on the sea coast,
##          flowing water on rivers and lakes, traffic and horns in the
##          city, birds on land by day and frogs and crickets at night (the
##          theme's daylight decides), and what is below the plane faintly.
##   rain   rain that comes and goes with the weather; thunder in a storm.
##
## Recorded loops are in assets/Audio/extreme (CC0, see CREDITS.md); the
## propeller, the sea surf, the horns and the musical layers are made here
## in code. If a file is missing the code-made sound is used instead.
##
## Intensity follows the run: the musical layers grow from 25% to 100% of
## the player's Extreme volume as the speed climbs and lift a little during
## an event; the place and the rain stay steady. Everything goes through an
## "Extreme" bus with a gentle compressor and a hard limiter (-3 dB ceiling)
## into SFX, so the soundtrack can never get painfully loud, and the game's
## SFX switch still mutes it.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const RATE := 22050
const BUS := "Extreme"
const CEILING_DB := -3.0
const SND := "res://assets/Audio/extreme/%s.ogg"
const BIRDS := "res://assets/Audio/ambience/morning_birds.ogg"
const NIGHT := "res://assets/Audio/ambience/pond_frogs_birds.ogg"

## Each map's background: sea, river (rivers, lakes, canals, waterfalls),
## city, sky (the plane's maps) or land (everything else).
const PLACES := {
	"sea": ["marine_drive", "kuakata", "st_martin"],
	"river": ["padma_bridge", "guava_canal", "haor", "sundarbans_canal", "kaptai_lake", "jaflong",
		"firefly_river", "madhabkunda", "kaptai"],
	"city": ["dhaka_city", "karnaphuli_tunnel"],
	"sky": ["sajek_sky", "padma_sky", "sundarbans_sky", "bay_sky", "storm_sky", "dhaka_night_sky"],
}
## What the plane hears faintly far below on each sky map.
const SKY_BELOW := {"padma_sky": "river", "sundarbans_sky": "river", "bay_sky": "sea", "dhaka_night_sky": "city"}

static var _cache: Dictionary = {}

var _layers: Dictionary = {}
var _targets: Dictionary = {}
var _sound: String = "cinematic"
var _ride: String = "car"
var _map: String = ""
var _place: String = "land"
var _below: String = ""
var _weather: String = "sun"
var _slowmo: bool = false
var _level: float = 0.25
var _volume: float = 0.8
var _night: float = 0.0
var _accent_in: float = 6.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	if not GameManager.is_extreme_mode():
		queue_free()
		return
	add_to_group("extreme_audio")
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	_sound = ExtremeMode.get_sound()
	_ride = ExtremeMode.get_ride()
	_map = ExtremeMaps.current()
	_place = place_of(_map)
	_below = str(SKY_BELOW.get(_map, ""))
	_volume = clampf(ExtremeMode.get_volume(), 0.0, 1.0)
	_ensure_bus()
	for key: String in layers_for(_ride, _map, _sound):
		_add_layer(key, layer_stream(key, _ride))
	GameManager.game_over_triggered.connect(_on_game_over)


## The background a map has: "sea", "river", "city", "sky" or "land".
static func place_of(map_id: String) -> String:
	for place: String in PLACES:
		if (PLACES[place] as Array).has(map_id):
			return place
	return "land"


## The layers a run has, for a ride, a map and a sound style.
static func layers_for(ride: String, map_id: String, sound: String) -> Array[String]:
	var out: Array[String] = ["wind", "ride", "rain"]
	if ride == "boat":
		out.append("hull")
	var place := place_of(map_id)
	var below := str(SKY_BELOW.get(map_id, ""))
	if place == "sea" or below == "sea":
		out.append("surf")
	if place == "sea" or place == "river" or below == "river":
		out.append("water")
	if place == "city" or below == "city":
		out.append("city")
	if place == "land" or place == "river":
		out.append("birds")
		out.append("night")
	match sound:
		ExtremeMode.SOUND_CINEMATIC:
			out.append("drone")
			out.append("pulse")
		ExtremeMode.SOUND_RHYTHM:
			out.append("beat")
	return out


## The looping sound of one layer.
static func layer_stream(key: String, ride: String) -> AudioStream:
	match key:
		"wind":
			return _wind_loop()
		"ride":
			return _ride_loop(ride)
		"hull":
			return _file_loop(SND % "water_hull", "")
		"water":
			return _file_loop(SND % "water_river", "")
		"surf":
			return _surf_loop()
		"city":
			return _file_loop(SND % "city_traffic", "")
		"birds":
			return _file_loop(BIRDS, "")
		"night":
			return _file_loop(NIGHT, "")
		"rain":
			return _file_loop(SND % "rain", "rain_synth")
		"drone":
			return _drone_loop()
		"pulse":
			return _pulse_loop()
		"beat":
			return _beat_loop()
	return null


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
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.name = "Layer_%s" % key
	player.stream = stream
	player.bus = BUS
	player.volume_db = -60.0
	add_child(player)
	# Recorded loops start at a random point so two runs never sound alike.
	var length := stream.get_length()
	player.play(_rng.randf_range(0.0, length * 0.8) if key != "ride" and length > 1.0 else 0.0)
	_layers[key] = player
	_targets[key] = 0.0


func set_weather(weather: String) -> void:
	_weather = weather


func set_slowmo(on: bool) -> void:
	_slowmo = on


## Linear loudness each layer aims for (before the player's volume).
func layer_targets() -> Dictionary:
	return _targets.duplicate()


## The layers this run plays.
func layer_names() -> Array:
	return _layers.keys()


## The sound a layer plays (tests).
func layer_stream_of(key: String) -> AudioStream:
	return (_layers[key] as AudioStreamPlayer).stream if _layers.has(key) else null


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
	# Night (daylight 1.3..1.9 and later) turns the birds into frogs and crickets.
	var d := float(ExtremeMode.daylight_for_time(t))
	_night = move_toward(_night, clampf((d - 1.3) / 0.6, 0.0, 1.0), delta * 0.2)
	_set_targets(ratio)
	for key: String in _layers:
		var player: AudioStreamPlayer = _layers[key]
		var linear: float = 0.0
		if on:
			match key:
				"ride", "wind", "hull":
					# There from the start, a bit louder as the run grows.
					linear = float(_targets[key]) * (0.45 + 0.55 * _level) * _volume
				"drone", "pulse", "beat":
					linear = float(_targets[key]) * _level * _volume
				_:
					# The place and the weather stay steady.
					linear = float(_targets[key]) * _volume
		var goal_db: float = linear_to_db(maxf(linear, 0.0005))
		player.volume_db = move_toward(player.volume_db, goal_db, delta * 18.0)
		player.stream_paused = player.volume_db < -55.0 and linear < 0.001
		var pitch := _pitch_for(key, ratio)
		if _slowmo:
			pitch *= 0.7
		player.pitch_scale = lerpf(player.pitch_scale, pitch, clampf(delta * 2.0, 0.0, 1.0))
	if on:
		_accents(delta)


func _set_targets(ratio: float) -> void:
	var storm: float = 1.0 if _weather == "storm" else (0.5 if _weather == "rain" else 0.0)
	var plane := _ride == "plane"
	for key: String in _layers:
		var v := 0.0
		match key:
			"wind":
				# The plane is all air: the rush of the wind past the wings.
				v = (0.55 + 0.4 * ratio if plane else 0.22 + 0.3 * ratio) + 0.3 * storm
			"ride":
				match _ride:
					"runner":
						v = 0.5 + 0.2 * ratio
					"plane":
						v = 0.5 + 0.2 * ratio
					"boat":
						v = 0.45 + 0.2 * ratio
					_:
						v = 0.5 + 0.25 * ratio
			"hull":
				v = 0.35 + 0.45 * ratio
			"water":
				v = 0.12 if plane else (0.25 if _ride == "boat" else 0.4)
			"surf":
				v = 0.15 if plane else 0.5
			"city":
				v = 0.12 if plane else 0.45
			"birds":
				v = 0.4 * (1.0 - _night) * (1.0 - 0.6 * storm)
			"night":
				v = 0.45 * _night * (1.0 - 0.5 * storm)
			"rain":
				v = 0.75 * storm
			"drone":
				v = 0.35 + 0.45 * _level
			"pulse":
				v = 0.15 + 0.85 * _level
			"beat":
				v = 0.3 + 0.7 * _level
		_targets[key] = v


## Tempo / pitch follows the speed; Slow Motion drops it.
func _pitch_for(key: String, ratio: float) -> float:
	var pitch := 1.0
	match key:
		"ride":
			match _ride:
				"car", "bike":
					# Gears: the engine climbs, drops at each shift, climbs again.
					var g := ratio * 4.999
					var gear := floorf(g)
					pitch = lerpf(0.82, 1.18, g - gear) + gear * 0.07
				"boat":
					# A deep inboard engine: low, rising slowly.
					pitch = lerpf(0.55, 0.78, ratio)
				"plane":
					pitch = lerpf(0.92, 1.25, ratio)
				_:
					# The runner's stride quickens.
					pitch = lerpf(0.85, 1.4, ratio)
			if GameManager.extreme_speed_scale > 1.05:
				pitch *= 1.12
		"hull":
			pitch = lerpf(0.85, 1.2, ratio)
		"pulse", "beat":
			pitch = lerpf(0.9, 1.35, _level)
		"wind":
			pitch = lerpf(1.05, 1.4, ratio) if _ride == "plane" else lerpf(0.9, 1.2, ratio)
	return pitch


## Now and then a sound of the place: horns and rickshaw bells in the city,
## a ship's horn on the sea coast.
func _accents(delta: float) -> void:
	_accent_in -= delta
	if _accent_in > 0.0:
		return
	var place := _below if _ride == "plane" else _place
	var quiet := -16.0 if _ride == "plane" else 0.0
	match place:
		"city":
			_accent_in = _rng.randf_range(3.5, 8.0)
			if _rng.randf() < 0.6:
				_one_shot(_horn_sound(_rng.randi_range(0, 2)), -15.0 + quiet, _rng.randf_range(0.92, 1.1))
			else:
				_one_shot(_bell_sound(), -17.0 + quiet, _rng.randf_range(0.95, 1.08))
		"sea":
			_accent_in = _rng.randf_range(18.0, 32.0)
			_one_shot(_ship_horn_sound(), -14.0 + quiet, _rng.randf_range(0.9, 1.05))
		_:
			_accent_in = 30.0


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


## A recorded thunderclap, near or far.
func thunder() -> void:
	var near := _rng.randf() < 0.5
	var stream := _file_once(SND % ("thunder_near" if near else "thunder_far"))
	if stream == null:
		stream = _thunder_sound()
	_one_shot(stream, -3.0 if near else -5.0, _rng.randf_range(0.9, 1.05))


## Two short rising tones before a random event.
func event_warning() -> void:
	_one_shot(_alert_sound(), -7.0)


func _one_shot(stream: AudioStream, db: float, pitch: float = 1.0) -> void:
	if not AudioManager.is_sfx_enabled() or stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = BUS
	player.pitch_scale = pitch
	player.volume_db = db + linear_to_db(maxf(_volume, 0.05))
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)


# =============================================================================
# Sound making
# =============================================================================

## A recorded file as a loop (or the code-made fallback when it is missing).
static func _file_loop(path: String, fallback: String) -> AudioStream:
	var key := "file_" + path
	if _cache.has(key):
		return _cache[key]
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		var src := load(path) as AudioStream
		if src != null:
			stream = src.duplicate()
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			elif stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = true
	if stream == null and fallback == "rain_synth":
		stream = _rain_loop()
	_cache[key] = stream
	return stream


## A recorded file played once.
static func _file_once(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as AudioStream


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


## The ride's own loop: recorded engines and footsteps, a code-made propeller.
static func _ride_loop(ride: String) -> AudioStream:
	var key := "ride_%s" % ride
	if _cache.has(key):
		return _cache[key]
	var stream: AudioStream = null
	match ride:
		"car", "boat":
			# The boat uses the car engine far lower: a deep inboard engine.
			stream = _file_loop(SND % "car_engine", "")
		"bike":
			stream = _file_loop(SND % "bike_engine", "")
		"plane":
			stream = _propeller_loop()
		_:
			stream = _file_loop(SND % "run_steps", "")
	if stream == null:
		stream = _synth_ride_loop(ride)
	_cache[key] = stream
	return stream


## The code-made ride sounds, used only when a recorded file is missing.
static func _synth_ride_loop(ride: String) -> AudioStream:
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
			"car", "boat":
				var f := 62.0
				var saw := fmod(t * f, 1.0) * 2.0 - 1.0
				v = saw * 0.32 + sin(TAU * f * 2.0 * t) * 0.18 + sin(TAU * f * 0.5 * t) * 0.25
				v *= 0.75 + 0.25 * sin(TAU * 31.0 * t)
			"bike":
				var f := 96.0
				var saw := fmod(t * f, 1.0) * 2.0 - 1.0
				v = saw * 0.28 + sin(TAU * f * 1.5 * t) * 0.14
				v *= 0.7 + 0.3 * sin(TAU * 48.0 * t)
			_:
				var beat := fmod(t * 3.0, 1.0)
				low = lerpf(low, rng.randf_range(-1.0, 1.0), 0.25)
				v = low * exp(-beat * 18.0) * 0.8 + sin(TAU * 70.0 * t) * exp(-beat * 22.0) * 0.4
		s[i] = v * 0.7
	return _make(s, true)


## A propeller: the blades' buzz (88 Hz and its harmonics, beating as the
## blades pass) over a breath of air. Whole cycles in 2 s, so it loops clean.
static func _propeller_loop() -> AudioStream:
	if _cache.has("propeller"):
		return _cache["propeller"]
	var n := RATE * 2
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var air := 0.0
	var air2 := 0.0
	for i in n:
		var t := float(i) / RATE
		var f := 88.0
		var saw := fmod(t * f, 1.0) * 2.0 - 1.0
		var buzz := saw * 0.22 + sin(TAU * f * t) * 0.3 + sin(TAU * f * 2.0 * t) * 0.14 + sin(TAU * f * 3.0 * t) * 0.07
		# Blade pass: the chop of each blade (22 Hz, three blades at 440 rpm).
		var chop := 0.62 + 0.38 * absf(sin(TAU * 11.0 * t))
		air = lerpf(air, rng.randf_range(-1.0, 1.0), 0.35)
		air2 = lerpf(air2, air, 0.5)
		s[i] = (buzz * chop + air2 * 0.32 * chop) * 0.75
	var stream := _make(s, true)
	_cache["propeller"] = stream
	return stream


## Waves on a beach: a swell that breaks every four seconds and hisses up the
## sand, over a low roar. 8 s loop.
static func _surf_loop() -> AudioStream:
	if _cache.has("surf"):
		return _cache["surf"]
	var n := RATE * 9
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var low := 0.0
	var mid := 0.0
	var hi := 0.0
	for i in n:
		var t := float(i) / RATE
		var x := rng.randf_range(-1.0, 1.0)
		low = lerpf(low, x, 0.02)
		mid = lerpf(mid, x, 0.12)
		hi = lerpf(hi, x, 0.55)
		# Two breaks in each 9 s: 4 s and 5 s apart, so it never ticks.
		var phase := fmod(t, 9.0)
		var local := phase if phase < 4.0 else phase - 4.0
		var span := 4.0 if phase < 4.0 else 5.0
		var k := local / span
		var crash := pow(sin(PI * minf(k * 1.6, 1.0)), 2.0) * (1.0 - k * 0.5)
		s[i] = low * 2.4 * (0.6 + 0.4 * crash) + mid * 0.9 * crash + (hi - mid) * 0.55 * crash * crash
	var stream := _make(_seamless(s), true)
	_cache["surf"] = stream
	return stream


## Code-made rain (only when the recorded rain is missing).
static func _rain_loop() -> AudioStream:
	var n := RATE * 3
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var prev := 0.0
	for i in n:
		var x := rng.randf_range(-1.0, 1.0)
		var drop := rng.randf_range(-1.0, 1.0) * (0.8 if rng.randf() < 0.002 else 0.0)
		s[i] = (x - prev) * 0.25 + drop
		prev = x
	return _make(_seamless(s), true)


## A car or CNG horn: one of three, two quick beeps or one long one.
static func _horn_sound(kind: int) -> AudioStream:
	var key := "horn_%d" % kind
	if _cache.has(key):
		return _cache[key]
	var notes: Array = [[[0.0, 0.16], [0.22, 0.38]], [[0.0, 0.5]], [[0.0, 0.12], [0.18, 0.3], [0.36, 0.48]]][kind]
	var f: float = [415.0, 350.0, 520.0][kind]
	var n := int(RATE * 0.6)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / RATE
		var env := 0.0
		for note: Array in notes:
			var a: float = note[0]
			var b: float = note[1]
			if t >= a and t <= b:
				env = minf(1.0, minf((t - a) * 80.0, (b - t) * 60.0))
		var sq := signf(sin(TAU * f * t)) * 0.3 + signf(sin(TAU * f * 1.26 * t)) * 0.25
		s[i] = sq * env * 0.55
	var stream := _make(s, false)
	_cache[key] = stream
	return stream


## A rickshaw bell: two bright rings.
static func _bell_sound() -> AudioStream:
	if _cache.has("bell"):
		return _cache["bell"]
	var n := int(RATE * 0.9)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for start: float in [0.0, 0.16]:
			var dt := t - start
			if dt >= 0.0:
				v += (sin(TAU * 2300.0 * dt) * 0.5 + sin(TAU * 3450.0 * dt) * 0.25 + sin(TAU * 5200.0 * dt) * 0.1) * exp(-dt * 9.0)
		s[i] = v * 0.5
	var stream := _make(s, false)
	_cache["bell"] = stream
	return stream


## A ship's horn far off: a low two-note blast that swells and fades.
static func _ship_horn_sound() -> AudioStream:
	if _cache.has("ship_horn"):
		return _cache["ship_horn"]
	var n := int(RATE * 2.4)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / RATE
		var env := minf(1.0, t / 0.35) * minf(1.0, (2.4 - t) / 0.9)
		var v := sin(TAU * 110.0 * t) * 0.45 + sin(TAU * 165.0 * t) * 0.3 + sin(TAU * 220.0 * t) * 0.15 + sin(TAU * 330.0 * t) * 0.06
		s[i] = v * env * 0.6
	var stream := _make(s, false)
	_cache["ship_horn"] = stream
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
