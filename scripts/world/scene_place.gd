extends RefCounted
## ScenePlace - the ids of the places and times of day the world can show,
## and which place the run being played goes through.

const PLACE_CLASSIC: String = "classic"
const PLACE_VILLAGE: String = "village"
const PLACE_GHAT: String = "ghat"
const PLACE_TEA: String = "tea"
const PLACE_BEACH: String = "beach"
const PLACE_SUNDARBANS: String = "sundarbans"
const PLACE_FAIR: String = "fair"
## Adventure-mode places for the boat (AdventureMode): a canal through the
## guava orchards of Barishal and the wide water of Tanguar Haor.
const PLACE_GUAVA: String = "guava"
const PLACE_HAOR: String = "haor"
const WATER_PLACES: Array[String] = [PLACE_GUAVA, PLACE_HAOR]

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

const TIME_MORNING: String = "morning"
const TIME_NOON: String = "noon"
const TIME_AFTERNOON: String = "afternoon"
const TIME_EVENING: String = "evening"
const TIME_NIGHT: String = "night"


## The place of the run being played now: the vehicle's place, or the runner's map.
static func current_place() -> String:
	var vehicle_place: String = AdventureMode.scene_place()
	if not vehicle_place.is_empty():
		return vehicle_place
	# The runner's map id; newer maps build their own place.
	var runner_map: String = AdventureMode.ExtremeMode.get_place("runner")
	var runner_scene: String = AdventureMode.ExtremeMaps.scene_of(runner_map)
	return runner_scene if not runner_scene.is_empty() else runner_map


## A run starts at noon; ExtremeDirector then moves the sky on through
## sunset, rain, storm, fog and night.
static func current_time() -> String:
	return TIME_NOON


## Rice fields grow only in the village.
static func has_paddy() -> bool:
	var place: String = current_place()
	return place == PLACE_CLASSIC or place == PLACE_VILLAGE


static func is_dark() -> bool:
	var time: String = current_time()
	return time == TIME_EVENING or time == TIME_NIGHT


## The boat places: the path itself is water.
static func is_water_place() -> bool:
	var place: String = current_place()
	# Extreme's own water maps (Sundarbans canal, St Martin) float too.
	return WATER_PLACES.has(place) or AdventureMode.ExtremeMaps.is_water_scene(place)
