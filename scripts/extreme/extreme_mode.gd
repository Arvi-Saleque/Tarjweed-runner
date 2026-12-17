extends RefCounted
## ExtremeMode - settings, records and the difficulty curve of the Extreme
## Adventure: an endless survival run for teenagers and grown-ups.
##
## Extreme is a game of its own beside the letters game. It has no letters,
## no lessons, no voice prompts, no stars and no stage progress; it never
## reads or writes ListenManager's learning data, and nothing in it unlocks
## or changes a learning reward. It reuses the run itself (WorldGenerator,
## PlayerController, the car/bike/boat rigs, the Bangladeshi places, the
## weather and the garage looks) and keeps its own records per ride.
##
## Everything is kept in SaveManager settings under "extreme_*" keys:
##   extreme_enabled   bool   a grown-up can hide Extreme (behind the maths gate)
##   extreme_ride      runner | car | bike | boat | plane
##   extreme_place_%s  the map of a ride (ExtremeMaps ids; the old ids kept)
##   extreme_theme_%s  the theme of a map (ExtremeMaps.THEMES)
##   extreme_plane     the aircraft (PlaneCatalog), extreme_plane_color
##   extreme_fps       bool, a frame counter on the HUD (for phone checks)
##   extreme_sound     cinematic | nature | rhythm  (music-free by default)
##   extreme_shake     0 off, 1 soft, 2 full camera shake
##   extreme_flash     bool, lightning flashes on screen
##   extreme_haptics   bool, phone vibration
##   extreme_volume    0..1, the Extreme soundtrack layers
##   extreme_difficulty hard | extreme | nightmare
##   extreme_records   {ride: {...}} for Extreme, {"ride:hard": {...}} and
##                     {"ride:nightmare": {...}} for the other two levels

const MODE := "extreme"
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")

const KEY_ENABLED := "extreme_enabled"
const KEY_RIDE := "extreme_ride"
const KEY_PLACE := "extreme_place_%s"
const KEY_SOUND := "extreme_sound"
const KEY_SHAKE := "extreme_shake"
const KEY_FLASH := "extreme_flash"
const KEY_HAPTICS := "extreme_haptics"
const KEY_VOLUME := "extreme_volume"
const KEY_RECORDS := "extreme_records"
const KEY_DIFFICULTY := "extreme_difficulty"
const KEY_FPS := "extreme_fps"

## Three levels. Each has its own speed curve per ride, how soon it reaches
## its top level, how tight the rows get there, how often power-ups and
## events come, and how many mistakes it forgives.
const DIFFICULTIES: Array[String] = ["hard", "extreme", "nightmare"]
const DIFFICULTY_NAMES := {
	"hard": "হার্ড",
	"extreme": "এক্সট্রিম",
	"nightmare": "নাইটমেয়ার",
}
const DIFFICULTY_LINES := {
	"hard": "দ্রুত, একটা ভুল মাফ",
	"extreme": "খুব দ্রুত, ভুলের সুযোগ নেই",
	"nightmare": "সর্বোচ্চ গতি, জটিল বাধা, ঝড়-রাত",
}
const DIFFICULTY_COLORS := {
	"hard": Color("FFB02E"),
	"extreme": Color("FF5A1F"),
	"nightmare": Color("B44CFF"),
}
## top_time: seconds until the top level (speed and row gaps stop changing).
## min_gap: seconds between rows at the top level. rest: seconds between
## power-up breathers. spare: mistakes forgiven in a run. events: seconds
## between random events. shield_every: a Shield every n-th breather.
const DIFFICULTY_RULES := {
	"hard": {"top_time": 240.0, "min_gap": 0.62, "rest": Vector2(18.0, 24.0), "spare": 1,
		"events": Vector2(38.0, 50.0), "shield_every": 2, "combo": 0.0},
	"extreme": {"top_time": 160.0, "min_gap": 0.55, "rest": Vector2(24.0, 32.0), "spare": 0,
		"events": Vector2(28.0, 38.0), "shield_every": 3, "combo": 0.6},
	"nightmare": {"top_time": 100.0, "min_gap": 0.5, "rest": Vector2(34.0, 44.0), "spare": 0,
		"events": Vector2(18.0, 26.0), "shield_every": 5, "combo": 1.0},
}
## Game speed (m/s) per ride: start, and top for hard / extreme / nightmare.
## The world of each ride is built at its own scale, so the speedometer
## shows each ride in its own unit at believable numbers (SPEED_UNITS).
const RIDE_SPEEDS := {
	"runner": {"start": 12.0, "top": [30.0, 34.0, 38.0]},
	"car": {"start": 16.0, "top": [42.0, 48.0, 54.0]},
	"bike": {"start": 14.0, "top": [34.0, 38.0, 42.0]},
	"boat": {"start": 12.0, "top": [32.0, 36.0, 40.0]},
	"plane": {"start": 18.0, "top": [44.0, 50.0, 56.0]},
}
## [unit, game m/s -> shown number]. Car: real km/h. Runner: a sprint
## (13 to 40 km/h). Bike: a mountain bike (20 to 59 km/h). Boat: knots.
const SPEED_UNITS := {
	"runner": ["কিমি/ঘ", 1.05],
	"car": ["কিমি/ঘ", 3.6],
	"bike": ["কিমি/ঘ", 1.4],
	"boat": ["নট", 1.1],
	"plane": ["কিমি/ঘ", 4.6],
}

const RIDES: Array[String] = ["runner", "car", "bike", "boat", "plane"]
const RIDE_NAMES := {
	"runner": "দৌড়",
	"car": "গাড়ি",
	"bike": "বাইক",
	"boat": "নৌকা",
	"plane": "বিমান",
}
const RIDE_LINES := {
	"runner": "লাফ, স্লাইড, ডানে-বামে",
	"car": "ট্রাফিক, র‍্যাম্প, নাইট্রো",
	"bike": "পাহাড়ি পথ, কাদা, সরু সাঁকো",
	"boat": "স্রোত, ঢেউ, ভাসমান গাছ",
	"plane": "৩ উচ্চতা, মেঘ, বেলুন, চূড়া",
}
## Every Extreme map is a real place in Bangladesh: ExtremeMaps keeps them
## all (the old ids are the same, so saved choices still work).
const RIDE_PLACES := ExtremeMaps.RIDE_MAPS
const RUNNER_PLACE_NAMES := {
	"village": "গ্রামের মেঠোপথ",
	"sundarbans": "সুন্দরবনের পথ",
}

const SOUND_CINEMATIC := "cinematic"
const SOUND_NATURE := "nature"
const SOUND_RHYTHM := "rhythm"
const SOUNDS: Array[String] = [SOUND_CINEMATIC, SOUND_NATURE, SOUND_RHYTHM]
const SOUND_NAMES := {
	SOUND_CINEMATIC: "সিনেমাটিক শব্দ (বাজনা ছাড়া)",
	SOUND_NATURE: "শুধু প্রকৃতি আর ইঞ্জিন",
	SOUND_RHYTHM: "ঢোলের ছন্দ (বাজনা)",
}

## Speed (m/s) at each moment of the run. 0-30 s normal, 30-60 faster,
## 60-90 rain, 90-120 storm, 120+ extreme. After two minutes it keeps
## climbing (and the rows keep getting tighter) until the top level at five
## minutes; from then on it stays there, where one small mistake ends the run.
const SPEED_CURVE: Array[Vector2] = [
	Vector2(0.0, 14.0),
	Vector2(30.0, 18.0),
	Vector2(60.0, 22.0),
	Vector2(90.0, 26.0),
	Vector2(120.0, 30.0),
	Vector2(210.0, 38.0),
	Vector2(300.0, 46.0),
]
## The shape every level and ride follows (speeds of the original car
## curve; speed_for_time maps it onto the ride's own start and top speed and
## squeezes it into the level's top_time).
const BASE_START := 14.0
const BASE_TOP := 46.0
const BASE_TOP_TIME := 300.0
const PHASE_TIMES: Array[float] = [0.0, 30.0, 60.0, 90.0, 120.0]
const PHASE_NAMES: Array[String] = ["শুরু", "গতি বাড়ছে", "বৃষ্টি নামছে", "ঝড়", "এক্সট্রিম"]

## A test or the video can start a run further along the curve.
static var time_offset: float = 0.0

## The level and ride the curve functions answer for (see configure).
static var _cfg_ride: String = ""
static var _cfg_diff: String = ""
static var _k: float = 1.0
static var _v0: float = 14.0
static var _v1: float = 46.0
static var _rules: Dictionary = {}


## Reads the chosen ride and level (or takes them from a test) and sets the
## curve up for them. Called when a run starts; cheap to call again.
static func configure(ride: String = "", diff: String = "") -> void:
	if ride.is_empty():
		ride = get_ride()
	if diff.is_empty():
		diff = get_difficulty()
	_cfg_ride = ride
	_cfg_diff = diff
	_rules = DIFFICULTY_RULES.get(diff, DIFFICULTY_RULES["extreme"])
	_k = BASE_TOP_TIME / float(_rules["top_time"])
	var speeds: Dictionary = RIDE_SPEEDS.get(ride, RIDE_SPEEDS["car"])
	_v0 = float(speeds["start"])
	_v1 = float((speeds["top"] as Array)[maxi(DIFFICULTIES.find(diff), 0)])


static func _ensure() -> void:
	if _cfg_ride.is_empty():
		configure()


static func rules() -> Dictionary:
	_ensure()
	return _rules


static func get_difficulty() -> String:
	var diff := str(SaveManager.get_setting(KEY_DIFFICULTY, "extreme"))
	return diff if DIFFICULTIES.has(diff) else "extreme"


static func set_difficulty(diff: String) -> void:
	if DIFFICULTIES.has(diff):
		SaveManager.set_setting(KEY_DIFFICULTY, diff)


static func current_difficulty() -> String:
	_ensure()
	return _cfg_diff


static func current_ride() -> String:
	_ensure()
	return _cfg_ride


static func top_time() -> float:
	_ensure()
	return float(_rules["top_time"])


static func start_speed() -> float:
	_ensure()
	return _v0


static func top_speed() -> float:
	_ensure()
	return _v1


## Curve time: the run time squeezed so every level reaches its top at its
## own top_time (the weather, the phases and the sound follow it too).
static func curve_t(t: float) -> float:
	_ensure()
	return t * _k


## The speedometer: [number, unit] for a game speed on a ride.
static func display_speed(game_speed: float, ride: String = "") -> Array:
	if ride.is_empty():
		ride = current_ride()
	var unit: Array = SPEED_UNITS.get(ride, SPEED_UNITS["car"])
	return [int(round(game_speed * float(unit[1]))), str(unit[0])]


static func is_enabled() -> bool:
	return bool(SaveManager.get_setting(KEY_ENABLED, true))


static func set_enabled(on: bool) -> void:
	SaveManager.set_setting(KEY_ENABLED, on)


static func get_ride() -> String:
	var ride := str(SaveManager.get_setting(KEY_RIDE, "car"))
	return ride if RIDES.has(ride) else "car"


static func set_ride(ride: String) -> void:
	if RIDES.has(ride):
		SaveManager.set_setting(KEY_RIDE, ride)


static func get_place(ride: String = "") -> String:
	if ride.is_empty():
		ride = get_ride()
	var places: Array = RIDE_PLACES.get(ride, [])
	if places.is_empty():
		return ""
	var place := str(SaveManager.get_setting(KEY_PLACE % ride, places[0]))
	# A map a later phase replaced opens the map that took its place.
	place = str((ExtremeMaps.RENAMED.get(ride, {}) as Dictionary).get(place, place))
	return place if places.has(place) else str(places[0])


static func set_place(ride: String, place: String) -> void:
	var places: Array = RIDE_PLACES.get(ride, [])
	if places.has(place):
		SaveManager.set_setting(KEY_PLACE % ride, place)


static func get_sound() -> String:
	var sound := str(SaveManager.get_setting(KEY_SOUND, SOUND_CINEMATIC))
	return sound if SOUNDS.has(sound) else SOUND_CINEMATIC


static func set_sound(sound: String) -> void:
	if SOUNDS.has(sound):
		SaveManager.set_setting(KEY_SOUND, sound)


static func get_shake() -> int:
	return clampi(int(SaveManager.get_setting(KEY_SHAKE, 1)), 0, 2)


static func set_shake(level: int) -> void:
	SaveManager.set_setting(KEY_SHAKE, clampi(level, 0, 2))


static func get_flash() -> bool:
	return bool(SaveManager.get_setting(KEY_FLASH, true))


static func set_flash(on: bool) -> void:
	SaveManager.set_setting(KEY_FLASH, on)


static func get_haptics() -> bool:
	return bool(SaveManager.get_setting(KEY_HAPTICS, true))


static func set_haptics(on: bool) -> void:
	SaveManager.set_setting(KEY_HAPTICS, on)


static func get_volume() -> float:
	return clampf(float(SaveManager.get_setting(KEY_VOLUME, 0.8)), 0.0, 1.0)


static func set_volume(value: float) -> void:
	SaveManager.set_setting(KEY_VOLUME, clampf(value, 0.0, 1.0))


static func get_fps() -> bool:
	return bool(SaveManager.get_setting(KEY_FPS, false))


static func set_fps(on: bool) -> void:
	SaveManager.set_setting(KEY_FPS, on)


# =============================================================================
# Difficulty curve
# =============================================================================

static func _base_speed(ct: float) -> float:
	if ct <= SPEED_CURVE[0].x:
		return SPEED_CURVE[0].y
	for i in range(1, SPEED_CURVE.size()):
		var a: Vector2 = SPEED_CURVE[i - 1]
		var b: Vector2 = SPEED_CURVE[i]
		if ct <= b.x:
			# Smooth steps, so the climb eases in and out (warm-up, survival,
			# then flat at the top).
			return lerpf(a.y, b.y, smoothstep(0.0, 1.0, (ct - a.x) / (b.x - a.x)) * 0.35 + (ct - a.x) / (b.x - a.x) * 0.65)
	return SPEED_CURVE[SPEED_CURVE.size() - 1].y


## Speed (m/s) at run time t for the configured ride and level.
static func speed_for_time(t: float) -> float:
	_ensure()
	var n := (_base_speed(t * _k) - BASE_START) / (BASE_TOP - BASE_START)
	return lerpf(_v0, _v1, n)


static func phase_for_time(t: float) -> int:
	var ct := curve_t(t)
	var phase := 0
	for i in PHASE_TIMES.size():
		if ct >= PHASE_TIMES[i]:
			phase = i
	return phase


## 0 until the last phase, then up to 1 at the level's top level: how much
## tighter and faster the path gets after the last phase.
static func pressure_for_time(t: float) -> float:
	return clampf((curve_t(t) - 120.0) / (BASE_TOP_TIME - 120.0), 0.0, 1.0)


## 0 at the start .. 1 half-way to the top: how wild the weather and sound are.
static func intensity_for_time(t: float) -> float:
	return clampf(curve_t(t) / 150.0, 0.0, 1.0)


# =============================================================================
# Records (per ride, kept apart from the letters game)
# =============================================================================

static func get_records() -> Dictionary:
	var data: Variant = SaveManager.get_setting(KEY_RECORDS, {})
	return (data as Dictionary).duplicate(true) if data is Dictionary else {}


## Where a ride's records for a level are kept (Extreme keeps the ride's
## own key, so records from before the levels came stay Extreme records).
static func record_key(ride: String, diff: String = "") -> String:
	if diff.is_empty():
		diff = get_difficulty()
	return ride if diff == "extreme" else "%s:%s" % [ride, diff]


static func get_record(ride: String, diff: String = "") -> Dictionary:
	var all := get_records()
	var key := record_key(ride, diff)
	var record: Dictionary = all.get(key, {}) if all.get(key, {}) is Dictionary else {}
	return {
		"score": int(record.get("score", 0)),
		"distance": int(record.get("distance", 0)),
		"time": float(record.get("time", 0.0)),
		"runs": int(record.get("runs", 0)),
	}


## Saves a finished run; returns which records it beat
## {"score": bool, "distance": bool, "time": bool, "before": old record}.
static func submit_run(ride: String, score: int, distance: int, time: float, diff: String = "") -> Dictionary:
	var before := get_record(ride, diff)
	var beat := {
		"score": score > int(before["score"]),
		"distance": distance > int(before["distance"]),
		"time": time > float(before["time"]),
		"before": before,
	}
	var after := {
		"score": maxi(score, int(before["score"])),
		"distance": maxi(distance, int(before["distance"])),
		"time": maxf(time, float(before["time"])),
		"runs": int(before["runs"]) + 1,
	}
	var all := get_records()
	all[record_key(ride, diff)] = after
	SaveManager.set_setting(KEY_RECORDS, all)
	SaveManager.save_now()
	return beat


static func ride_name(ride: String) -> String:
	return str(RIDE_NAMES.get(ride, RIDE_NAMES["car"]))


static func place_name(ride: String, place: String) -> String:
	if ExtremeMaps.exists(place) and not ExtremeMaps.info(place).has("old"):
		return ExtremeMaps.name_of(place, true)
	if ride == "runner":
		return str(RUNNER_PLACE_NAMES.get(place, ""))
	var adventure: GDScript = load("res://scripts/adventure/adventure_mode.gd")
	var places: Dictionary = adventure.get_script_constant_map().get("PLACES", {})
	var info: Dictionary = places.get(place, {})
	return str(info.get("short", ""))


## m:ss for a survival time.
static func format_time(seconds: float) -> String:
	var total := int(seconds)
	return "%d:%02d" % [int(total / 60.0), total % 60]


# =============================================================================
# Sky and weather over a run (the same for the director and the spawner)
# =============================================================================

## Weather at moment t: sun, rain or storm, and how thick the fog is (0..1).
## 0-60 s clear (a golden sunset from ~35 s), rain from 62 s, storm from
## 92 s, fog rolls in from 120 s; after 150 s it keeps cycling (storm, rain
## with fog, a short clear spell, storm in the night ...).
static func weather_for_time(run_t: float) -> String:
	var forced := ExtremeEvents.weather_override(run_t)
	if not forced.is_empty():
		return forced
	var t := curve_t(run_t)
	var themed := ExtremeMaps.theme_weather(ExtremeMaps.current_theme(), t)
	if not themed.is_empty():
		return themed
	if t < 62.0:
		return "sun"
	if t < 92.0:
		return "rain"
	if t < 150.0:
		return "storm"
	var cycle := fmod(t - 150.0, 80.0)
	if cycle < 25.0:
		return "rain"
	if cycle < 40.0:
		return "sun"
	return "storm"


static func fog_for_time(run_t: float) -> float:
	# The night event is a clear dark night (fog would light it up grey).
	if ExtremeEvents.is_active(run_t, "night"):
		return 0.0
	var t := curve_t(run_t)
	var themed := ExtremeMaps.theme_fog(ExtremeMaps.current_theme(), t)
	if themed >= 0.0:
		return themed
	if t < 115.0:
		return 0.0
	if t < 150.0:
		return clampf((t - 115.0) / 15.0, 0.0, 1.0)
	var cycle := fmod(t - 150.0, 80.0)
	# Thickest in the rain, thin in the clear spell, half in the storm.
	if cycle < 25.0:
		return 1.0
	if cycle < 40.0:
		return 0.25
	return 0.6


## Time of day as a blend: 0 noon, 1 sunset, 2 night. Noon to 35 s, sunset
## by 55 s, night by 145 s; after that it stays night with a dawn now and then.
static func daylight_for_time(run_t: float) -> float:
	var base := _daylight_base(run_t)
	if ExtremeEvents.is_active(run_t, "night"):
		# Night falls (and lifts) over 3 s, not in one frame.
		var now: Dictionary = ExtremeEvents.at(run_t)
		var w := clampf(minf(run_t - float(now["start"]), float(now["end"]) - run_t) / 3.0, 0.0, 1.0)
		return lerpf(base, 2.0, w)
	return base


static func _daylight_base(run_t: float) -> float:
	var t := curve_t(run_t)
	var themed := ExtremeMaps.theme_daylight(ExtremeMaps.current_theme(), t)
	if themed > -5.0:
		return themed
	if t < 35.0:
		return 0.0
	if t < 55.0:
		return (t - 35.0) / 20.0
	if t < 125.0:
		return 1.0
	if t < 145.0:
		return 1.0 + (t - 125.0) / 20.0
	var cycle := fmod(t - 145.0, 120.0)
	if cycle < 80.0:
		return 2.0
	if cycle < 95.0:
		return 2.0 - (cycle - 80.0) / 15.0
	if cycle < 105.0:
		return 1.0
	return 1.0 + (cycle - 105.0) / 15.0


## Extra seconds between hazard rows when it is hard to see.
static func visibility_slack(t: float) -> float:
	var w := weather_for_time(t)
	var slack := 0.0
	if w == "rain":
		slack += 0.06
	elif w == "storm":
		slack += 0.1
	slack += fog_for_time(t) * 0.08
	if daylight_for_time(t) > 1.5:
		slack += 0.04
	return slack


## Seconds of the run it takes to cover `metres` starting at curve time
## `from_t` (at the planned speed: Nitro and Slow Motion are left out).
static func time_after_distance(from_t: float, metres: float) -> float:
	var t := from_t
	var left := metres
	var step := 0.1
	var guard := 0
	while left > 0.0 and guard < 200000:
		var v := speed_for_time(t)
		if v * step >= left:
			return t + left / v
		left -= v * step
		t += step
		guard += 1
	return t
