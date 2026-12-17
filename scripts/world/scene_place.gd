extends RefCounted
## ScenePlace - which place and which time of day a Letters run shows.
##
## Each stage of the Letters map is a different part of Bangladesh at a
## different time of day:
##   1 ধানক্ষেতের পথ   village (paddy fields)   morning
##   2 নদীর ঘাট        river ghat               noon
##   3 চা বাগান        tea garden hills         afternoon
##   4 সুন্দরবন        mangrove forest          evening
##   5 অক্ষর মেলা      village fair             night
##   6 অক্ষরের রূপ     sea beach                morning
##
## Settings > দৃশ্য (scene_place) can pin one place for every stage; the time
## of day always follows the stage. Other game modes keep the classic run
## (village with a Sundarbans stretch now and then, golden afternoon).

const SETTING_KEY: String = "scene_place"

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

const CHOICE_STAGE: String = "stage"
## The order Settings cycles through.
const CHOICES: Array[String] = [CHOICE_STAGE, PLACE_VILLAGE, PLACE_GHAT, PLACE_TEA, PLACE_BEACH, PLACE_SUNDARBANS, PLACE_FAIR]
const CHOICE_NAMES_BN: Dictionary = {
	CHOICE_STAGE: "স্টেজ অনুযায়ী",
	PLACE_VILLAGE: "গ্রাম",
	PLACE_GHAT: "নদীর ঘাট",
	PLACE_TEA: "চা বাগান",
	PLACE_BEACH: "সমুদ্র সৈকত",
	PLACE_SUNDARBANS: "সুন্দরবন",
	PLACE_FAIR: "মেলা",
}

const STAGE_PLACES: Array[String] = [PLACE_VILLAGE, PLACE_GHAT, PLACE_TEA, PLACE_SUNDARBANS, PLACE_FAIR, PLACE_BEACH]

const TIME_MORNING: String = "morning"
const TIME_NOON: String = "noon"
const TIME_AFTERNOON: String = "afternoon"
const TIME_EVENING: String = "evening"
const TIME_NIGHT: String = "night"
const STAGE_TIMES: Array[String] = [TIME_MORNING, TIME_NOON, TIME_AFTERNOON, TIME_EVENING, TIME_NIGHT, TIME_MORNING]


static func get_choice() -> String:
	var choice: String = String(SaveManager.get_setting(SETTING_KEY, CHOICE_STAGE))
	return choice if CHOICES.has(choice) else CHOICE_STAGE


static func set_choice(choice: String) -> void:
	if not CHOICES.has(choice):
		choice = CHOICE_STAGE
	SaveManager.set_setting(SETTING_KEY, choice)


static func cycle_choice() -> String:
	var index: int = CHOICES.find(get_choice())
	var next_choice: String = CHOICES[(index + 1) % CHOICES.size()]
	set_choice(next_choice)
	return next_choice


static func get_choice_name(choice: String = "") -> String:
	if choice == "":
		choice = get_choice()
	return String(CHOICE_NAMES_BN.get(choice, CHOICE_NAMES_BN[CHOICE_STAGE]))


## The place a stage shows when Settings is on "by stage".
static func place_for_stage(stage: int) -> String:
	return STAGE_PLACES[clampi(stage, 1, STAGE_PLACES.size()) - 1]


static func time_for_stage(stage: int) -> String:
	return STAGE_TIMES[clampi(stage, 1, STAGE_TIMES.size()) - 1]


## The place of the run being played now. "" outside the nature theme.
static func current_place() -> String:
	if not GameManager.is_nature_theme():
		return ""
	if GameManager.is_extreme_mode():
		# Extreme: the vehicle's place, or the runner's own Extreme path.
		var extreme_place: String = AdventureMode.scene_place()
		if not extreme_place.is_empty():
			return extreme_place
		# The runner's map id; Phase 2 maps build their own Extreme place.
		var runner_map: String = AdventureMode.ExtremeMode.get_place("runner")
		var runner_scene: String = AdventureMode.ExtremeMaps.scene_of(runner_map)
		return runner_scene if not runner_scene.is_empty() else runner_map
	if not GameManager.is_listen_mode():
		return PLACE_CLASSIC
	# A car, bike or boat run goes to the place of that vehicle.
	var adventure_place: String = AdventureMode.scene_place()
	if not adventure_place.is_empty():
		return adventure_place
	var choice: String = get_choice()
	if choice != CHOICE_STAGE:
		return choice
	return place_for_stage(GameManager.current_listen_stage)


static func current_time() -> String:
	# Extreme starts at noon; its director then moves the sky on through
	# sunset, rain, storm, fog and night.
	if GameManager.is_nature_theme() and GameManager.is_extreme_mode():
		return TIME_NOON
	if not GameManager.is_nature_theme() or not GameManager.is_listen_mode():
		return TIME_AFTERNOON
	var adventure_time: String = AdventureMode.scene_time()
	if not adventure_time.is_empty():
		return adventure_time
	return time_for_stage(GameManager.current_listen_stage)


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
