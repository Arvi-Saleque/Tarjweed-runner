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
##   extreme_ride      runner | car | bike | boat
##   extreme_place_%s  the place of a ride
##   extreme_sound     cinematic | nature | rhythm  (music-free by default)
##   extreme_shake     0 off, 1 soft, 2 full camera shake
##   extreme_flash     bool, lightning flashes on screen
##   extreme_haptics   bool, phone vibration
##   extreme_volume    0..1, the Extreme soundtrack layers
##   extreme_records   {ride: {score, distance, time, runs}}

const MODE := "extreme"

const KEY_ENABLED := "extreme_enabled"
const KEY_RIDE := "extreme_ride"
const KEY_PLACE := "extreme_place_%s"
const KEY_SOUND := "extreme_sound"
const KEY_SHAKE := "extreme_shake"
const KEY_FLASH := "extreme_flash"
const KEY_HAPTICS := "extreme_haptics"
const KEY_VOLUME := "extreme_volume"
const KEY_RECORDS := "extreme_records"

const RIDES: Array[String] = ["runner", "car", "bike", "boat"]
const RIDE_NAMES := {
	"runner": "দৌড়",
	"car": "গাড়ি",
	"bike": "বাইক",
	"boat": "নৌকা",
}
const RIDE_LINES := {
	"runner": "লাফ, স্লাইড, ডানে-বামে",
	"car": "ট্রাফিক, র‍্যাম্প, নাইট্রো",
	"bike": "পাহাড়ি পথ, কাদা, সরু সাঁকো",
	"boat": "স্রোত, ঢেউ, ভাসমান গাছ",
}
## Every Extreme place is a real place in Bangladesh (ScenePlace ids for
## the runner, AdventureMode place ids for the vehicles).
const RIDE_PLACES := {
	"runner": ["village", "sundarbans"],
	"car": ["marine_drive", "village_road"],
	"bike": ["tea_garden", "village_road"],
	"boat": ["haor", "guava_canal"],
}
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
const START_SPEED := 14.0
const TOP_SPEED := 46.0
## When the run reaches its top level (speed and how tight the rows are).
const TOP_TIME := 300.0
const PHASE_TIMES: Array[float] = [0.0, 30.0, 60.0, 90.0, 120.0]
const PHASE_NAMES: Array[String] = ["শুরু", "গতি বাড়ছে", "বৃষ্টি নামছে", "ঝড়", "এক্সট্রিম"]

## A test or the video can start a run further along the curve.
static var time_offset: float = 0.0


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


# =============================================================================
# Difficulty curve
# =============================================================================

static func speed_for_time(t: float) -> float:
	if t <= SPEED_CURVE[0].x:
		return SPEED_CURVE[0].y
	for i in range(1, SPEED_CURVE.size()):
		var a: Vector2 = SPEED_CURVE[i - 1]
		var b: Vector2 = SPEED_CURVE[i]
		if t <= b.x:
			return lerpf(a.y, b.y, (t - a.x) / (b.x - a.x))
	return SPEED_CURVE[SPEED_CURVE.size() - 1].y


static func phase_for_time(t: float) -> int:
	var phase := 0
	for i in PHASE_TIMES.size():
		if t >= PHASE_TIMES[i]:
			phase = i
	return phase


## 0 until two minutes, then up to 1 at the top level (five minutes):
## how much tighter and faster the path gets after the last phase.
static func pressure_for_time(t: float) -> float:
	return clampf((t - 120.0) / (TOP_TIME - 120.0), 0.0, 1.0)


## 0 at the start .. 1 at 2.5 minutes: how wild the weather and sound are.
static func intensity_for_time(t: float) -> float:
	return clampf(t / 150.0, 0.0, 1.0)


# =============================================================================
# Records (per ride, kept apart from the letters game)
# =============================================================================

static func get_records() -> Dictionary:
	var data: Variant = SaveManager.get_setting(KEY_RECORDS, {})
	return (data as Dictionary).duplicate(true) if data is Dictionary else {}


static func get_record(ride: String) -> Dictionary:
	var all := get_records()
	var record: Dictionary = all.get(ride, {}) if all.get(ride, {}) is Dictionary else {}
	return {
		"score": int(record.get("score", 0)),
		"distance": int(record.get("distance", 0)),
		"time": float(record.get("time", 0.0)),
		"runs": int(record.get("runs", 0)),
	}


## Saves a finished run; returns which records it beat
## {"score": bool, "distance": bool, "time": bool, "before": old record}.
static func submit_run(ride: String, score: int, distance: int, time: float) -> Dictionary:
	var before := get_record(ride)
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
	all[ride] = after
	SaveManager.set_setting(KEY_RECORDS, all)
	SaveManager.save_now()
	return beat


static func ride_name(ride: String) -> String:
	return str(RIDE_NAMES.get(ride, RIDE_NAMES["car"]))


static func place_name(ride: String, place: String) -> String:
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
static func weather_for_time(t: float) -> String:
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


static func fog_for_time(t: float) -> float:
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
static func daylight_for_time(t: float) -> float:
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
