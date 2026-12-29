extends RefCounted
## WeatherChoice - the weather of a letter run: রোদ (sun), বৃষ্টি (rain) or
## ঝড় (storm). Settings > ছবি > আবহাওয়া can fix one; "নিজে থেকে" (by
## itself, the default) lets each run pick, more often wet and wild on the
## harder levels: সহজ is mostly sunny with a little light rain, মাঝারি is
## sun or rain, কঠিন can also bring a storm. The weather never changes the
## letters, the gates or the stars; rain only slows the run a little.

const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")

const KEY := "weather_choice"
const AUTO := "auto"
const SUN := "sun"
const RAIN := "rain"
const STORM := "storm"
const CHOICES: Array[String] = [AUTO, SUN, RAIN, STORM]
const NAMES := {AUTO: "নিজে থেকে", SUN: "রোদ", RAIN: "বৃষ্টি", STORM: "ঝড়"}


static func get_choice() -> String:
	var choice := str(SaveManager.get_setting(KEY, AUTO))
	return choice if CHOICES.has(choice) else AUTO


static func cycle_choice() -> String:
	var index := CHOICES.find(get_choice())
	var next: String = CHOICES[(index + 1) % CHOICES.size()]
	SaveManager.set_setting(KEY, next)
	return next


static func get_choice_name(choice: String = "") -> String:
	if choice.is_empty():
		choice = get_choice()
	return str(NAMES.get(choice, NAMES[AUTO]))


## The run of 3.17, on the island where the wind blows: its weather changes on the way.
static func in_breeze() -> bool:
	return str(preload("res://scripts/learning/mission_session.gd").active.get("id", "")) == "s3_l17"


## The weather for the run that is starting now.
static func pick_for_run() -> String:
	var choice := get_choice()
	if choice != AUTO:
		return choice
	if in_breeze():                          # (3.17: the shower comes and goes by itself, see Weather)
		return SUN
	var roll := randf()
	match PlayDifficulty.get_id():
		PlayDifficulty.MEDIUM:
			return SUN if roll < 0.55 else RAIN
		PlayDifficulty.HARD:
			if roll < 0.4:
				return SUN
			return RAIN if roll < 0.75 else STORM
	return SUN if roll < 0.8 else RAIN


## How much of the normal speed a run keeps in this weather.
static func speed_factor(weather: String) -> float:
	match weather:
		RAIN:
			return 0.94
		STORM:
			return 0.9
	return 1.0
