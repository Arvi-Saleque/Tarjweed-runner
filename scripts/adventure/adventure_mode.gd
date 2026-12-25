extends RefCounted
## AdventureMode - how the player travels through a run: on foot, or in a
## car, a bike, a boat or a plane, and which place that ride goes through.
## The choice itself is kept by ExtremeMode, the maps by ExtremeMaps.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")

const RUNNER := "runner"
const CAR := "car"
const BIKE := "bike"
const BOAT := "boat"
const PLANE := "plane"
const MODES: Array[String] = [RUNNER, CAR, BIKE, BOAT, PLANE]

const MODE_NAMES := {
	RUNNER: "দৌড়",
	CAR: "গাড়ি",
	BIKE: "বাইক",
	BOAT: "নৌকা",
	PLANE: "বিমান",
}
## Places for the vehicle modes: id -> scene place (ScenePlace), sign,
## time of day and which modes may use it.
const PLACES := {
	"marine_drive": {"scene": "beach", "name": "কক্সবাজারের মেরিন ড্রাইভ", "short": "মেরিন ড্রাইভ", "time": "afternoon"},
	"village_road": {"scene": "village", "name": "গ্রামের মেঠোপথ", "short": "গ্রামের পথ", "time": "morning"},
	"tea_garden": {"scene": "tea", "name": "সিলেটের চা বাগান", "short": "চা বাগান", "time": "morning"},
	"guava_canal": {"scene": "guava", "name": "বরিশালের পেয়ারা বাগান", "short": "পেয়ারা বাগান", "time": "morning"},
	"haor": {"scene": "haor", "name": "সুনামগঞ্জের টাঙ্গুয়ার হাওর", "short": "টাঙ্গুয়ার হাওর", "time": "afternoon"},
}
## Camera offsets: a little higher and further back with a vehicle, so the
## whole vehicle and the letter cards fit in the picture.
const CAMERA := {
	RUNNER: {"offset": Vector3(0.0, 3.0, 5.5), "look": Vector3(0.0, 1.0, -5.0)},
	CAR: {"offset": Vector3(0.0, 3.4, 6.4), "look": Vector3(0.0, 0.9, -6.0)},
	BIKE: {"offset": Vector3(0.0, 3.1, 5.9), "look": Vector3(0.0, 1.0, -5.5)},
	BOAT: {"offset": Vector3(0.0, 3.6, 6.8), "look": Vector3(0.0, 0.6, -6.5)},
	# Extreme only: the plane is chased from behind and a little above.
	"plane": {"offset": Vector3(0.0, 1.9, 6.2), "look": Vector3(0.0, 0.3, -9.0)},
}

## A test or a screenshot can force a mode for one run without saving it.
static var override_mode: String = ""
static var override_place: String = ""


static func get_mode() -> String:
	if MODES.has(override_mode):
		return override_mode
	return ExtremeMode.get_ride()


static func is_vehicle() -> bool:
	return get_mode() != RUNNER


## The plane flies at three heights, with no ground under it.
static func is_plane() -> bool:
	return get_mode() == PLANE


static func is_boat() -> bool:
	return is_vehicle() and get_mode() == BOAT


## The runner, the car and the bike hop; a boat steers around things.
static func can_jump() -> bool:
	return get_mode() != BOAT


static func get_mode_name(mode: String = "") -> String:
	if mode.is_empty():
		mode = get_mode()
	return str(MODE_NAMES.get(mode, MODE_NAMES[RUNNER]))


## The chosen map of a ride ("" for the runner, see ScenePlace).
static func get_place(mode: String = "") -> String:
	if mode.is_empty():
		mode = get_mode()
	if mode == get_mode() and ExtremeMaps.maps_for(mode).has(override_place):
		return override_place
	if mode == RUNNER:
		return ""
	return ExtremeMode.get_place(mode)


static func get_place_name(place: String, short: bool = false) -> String:
	if not PLACES.has(place) and ExtremeMaps.exists(place):
		return ExtremeMaps.name_of(place, short)
	var info: Dictionary = PLACES.get(place, {})
	return str(info.get("short" if short else "name", ""))


## The ScenePlace id the world builds for this run ("" = follow the stage).
static func scene_place() -> String:
	if not is_vehicle():
		return ""
	return ExtremeMaps.scene_of(get_place())


static func scene_time() -> String:
	if not is_vehicle():
		return ""
	return str(PLACES.get(get_place(), {}).get("time", ""))


## The sign at the start of the run, for a vehicle place.
## Marine Drive is a paved road with lines; the other places keep their
## earth paths.
static func paved_road() -> bool:
	if is_vehicle() and bool(ExtremeMaps.info(get_place()).get("paved", false)):
		return true
	return is_vehicle() and get_place() == "marine_drive"


static func sign_text() -> String:
	if not is_vehicle():
		return ""
	return get_place_name(get_place())


static func camera_offset() -> Vector3:
	var mode := get_mode()
	return CAMERA.get(mode, CAMERA[RUNNER])["offset"]


static func camera_look() -> Vector3:
	var mode := get_mode()
	return CAMERA.get(mode, CAMERA[RUNNER])["look"]
