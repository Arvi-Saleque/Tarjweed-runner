extends RefCounted
## AdventureMode - how the child travels through a letter level:
##   দৌড়  (runner)  the hero runs, as before; the stage picks the place;
##   গাড়ি  (car)     a small open car on a real Bangladeshi road;
##   বাইক  (bike)    a bicycle, scooter or rickshaw on a hill road;
##   নৌকা  (boat)    a boat on a canal or a haor;
##   বিমান (plane)   a small plane flying low over the stage's place
##                   (Learning: one height, no climbing; Extreme keeps its
##                   own three heights and maps).
##
## Only how the child moves and what is around them changes. The letters,
## the voice, the stars, the stage map and the saved progress are the same
## for every mode (ListenManager), so no mode makes a level easier or harder
## to learn. Every vehicle place is a real place in Bangladesh, named on a
## sign at the start of the run:
##   car:  কক্সবাজারের মেরিন ড্রাইভ (sea on one side), গ্রামের মেঠোপথ
##   bike: সিলেটের চা বাগান, গ্রামের মেঠোপথ
##   boat: বরিশালের পেয়ারা বাগান (a narrow canal through guava orchards),
##         সুনামগঞ্জের টাঙ্গুয়ার হাওর (wide water, hijol trees, blue hills)
##
## Saved with SaveManager settings: the mode, and per mode the place.
## The Extreme Adventure rides in the same vehicles and places but keeps
## its own choice (ExtremeMode), so it never changes the child's.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")

const MODE_KEY := "adventure_mode"
const PLACE_KEY := "adventure_place_%s"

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
## One short line under each mode tile.
const MODE_LINES := {
	RUNNER: "পায়ে হেঁটে গ্রামের পথে",
	CAR: "গাড়ি চালিয়ে সাগরপাড়ে",
	BIKE: "সাইকেলে চা বাগানে",
	BOAT: "নৌকায় খালে আর হাওরে",
	PLANE: "ছোট বিমানে গ্রামের আকাশে",
}
const MODE_COLORS := {
	RUNNER: Color("4C9A3F"),
	CAR: Color("D2553A"),
	BIKE: Color("D98E1F"),
	BOAT: Color("2E86AB"),
	PLANE: Color("7E57C2"),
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
const MODE_PLACES := {
	CAR: ["marine_drive", "village_road"],
	BIKE: ["tea_garden", "village_road"],
	BOAT: ["guava_canal", "haor"],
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
	if MODES.has(override_mode) or (override_mode == "plane" and GameManager.is_extreme_mode()):
		return override_mode
	if GameManager.is_extreme_mode():
		return ExtremeMode.get_ride()
	var mode := str(SaveManager.get_setting(MODE_KEY, RUNNER))
	return mode if MODES.has(mode) else RUNNER


static func set_mode(mode: String) -> void:
	if not MODES.has(mode):
		mode = RUNNER
	SaveManager.set_setting(MODE_KEY, mode)


## True while a letter level (or an Extreme run) is played in a car, on a
## bike or in a boat.
static func is_vehicle() -> bool:
	return GameManager.is_adventure_world() and get_mode() != RUNNER


## Extreme's plane (flies at three heights, no ground under it).
static func is_plane() -> bool:
	return GameManager.is_adventure_world() and get_mode() == "plane"


static func is_boat() -> bool:
	return is_vehicle() and get_mode() == BOAT


## The jump button and hops over bumps: the runner, the car and the bike
## hop; a boat steers around things and has a paddle push instead.
static func can_jump() -> bool:
	if not GameManager.is_adventure_world():
		return true
	if get_mode() == PLANE and not GameManager.is_extreme_mode():
		return false   # Learning's plane keeps one height (no climbing)
	return get_mode() != BOAT


static func get_mode_name(mode: String = "") -> String:
	if mode.is_empty():
		mode = get_mode()
	return str(MODE_NAMES.get(mode, MODE_NAMES[RUNNER]))


static func get_places(mode: String) -> Array:
	return MODE_PLACES.get(mode, [])


## The chosen place of a vehicle mode ("" for the runner).
static func get_place(mode: String = "") -> String:
	if mode.is_empty():
		mode = get_mode()
	if GameManager.is_extreme_mode():
		# Extreme has its own maps (ExtremeMaps); the letters game's own
		# choice below is never read or changed by an Extreme run.
		var extreme_maps: Array = ExtremeMaps.maps_for(mode)
		if mode == get_mode() and extreme_maps.has(override_place):
			return override_place
		if mode == RUNNER:
			return ""
		return ExtremeMode.get_place(mode)
	var places: Array = get_places(mode)
	if places.is_empty():
		return ""
	if mode == get_mode() and places.has(override_place):
		return override_place
	var place := str(SaveManager.get_setting(PLACE_KEY % mode, places[0]))
	return place if places.has(place) else str(places[0])


static func set_place(mode: String, place: String) -> void:
	if get_places(mode).has(place):
		SaveManager.set_setting(PLACE_KEY % mode, place)


static func get_place_name(place: String, short: bool = false) -> String:
	if not PLACES.has(place) and ExtremeMaps.exists(place):
		return ExtremeMaps.name_of(place, short)
	var info: Dictionary = PLACES.get(place, {})
	return str(info.get("short" if short else "name", ""))


## The ScenePlace id the world builds for this run ("" = follow the stage).
static func scene_place() -> String:
	if not is_vehicle():
		return ""
	if GameManager.is_extreme_mode():
		return ExtremeMaps.scene_of(get_place())
	return str(PLACES.get(get_place(), {}).get("scene", ""))


static func scene_time() -> String:
	if not is_vehicle():
		return ""
	return str(PLACES.get(get_place(), {}).get("time", ""))


## The sign at the start of the run, for a vehicle place.
## Marine Drive is a paved road with lines; the other places keep their
## earth paths.
static func paved_road() -> bool:
	if is_vehicle() and GameManager.is_extreme_mode() and bool(ExtremeMaps.info(get_place()).get("paved", false)):
		return true
	return is_vehicle() and get_place() == "marine_drive"


static func sign_text() -> String:
	if not is_vehicle():
		return ""
	return get_place_name(get_place())


static func camera_offset() -> Vector3:
	var mode := get_mode() if GameManager.is_adventure_world() else RUNNER
	return CAMERA.get(mode, CAMERA[RUNNER])["offset"]


static func camera_look() -> Vector3:
	var mode := get_mode() if GameManager.is_adventure_world() else RUNNER
	return CAMERA.get(mode, CAMERA[RUNNER])["look"]
