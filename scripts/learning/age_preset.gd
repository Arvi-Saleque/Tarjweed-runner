extends RefCounted
## AgePreset - how much help the LEARNING gets, kept apart from how fast
## or bumpy the ride is (PlayDifficulty: সহজ / মাঝারি / কঠিন).
##
## Age (set by a grown-up in বড়দের কোণা):
##   "4-5"  two answers to pick from, Doel offers help soon, every letter
##          is said twice, the run is a little slower and lane changes
##          are judged more kindly
##   "6-7"  three answers (the game as it was)
##   "8-10" up to four answers, help comes later
## Arabic level (separate from age):
##   "new"     all letters are new: full introductions
##   "some"    knows some letters: shorter introductions
##   "reads"   reads already: introductions can be skipped, checks ask more
## Nothing here ever times an answer: learning questions wait for the child.

const AGE_KEY := "learning_age"
const LEVEL_KEY := "learning_arabic_level"
const AGES: Array[String] = ["4-5", "6-7", "8-10"]
const AGE_NAMES := {"4-5": "৪–৫ বছর", "6-7": "৬–৭ বছর", "8-10": "৮–১০ বছর"}
const LEVELS: Array[String] = ["new", "some", "reads"]
const LEVEL_NAMES := {"new": "একদম নতুন", "some": "কিছু হরফ চেনে", "reads": "পড়তে পারে"}

const TABLE := {
	"4-5": {"choices": 2, "hint_seconds": 6.0, "say_twice": true, "run_speed": 0.88,
		"lane_grace": 0.45, "rounds": 5, "pairs": 3},
	"6-7": {"choices": 3, "hint_seconds": 9.0, "say_twice": false, "run_speed": 1.0,
		"lane_grace": 0.32, "rounds": 6, "pairs": 4},
	"8-10": {"choices": 4, "hint_seconds": 14.0, "say_twice": false, "run_speed": 1.06,
		"lane_grace": 0.28, "rounds": 7, "pairs": 6},
}


static func get_age() -> String:
	var age := str(SaveManager.get_setting(AGE_KEY, "6-7"))
	return age if AGES.has(age) else "6-7"


static func set_age(age: String) -> void:
	if AGES.has(age):
		SaveManager.set_setting(AGE_KEY, age)


static func get_level() -> String:
	var level := str(SaveManager.get_setting(LEVEL_KEY, "new"))
	return level if LEVELS.has(level) else "new"


static func set_level(level: String) -> void:
	if LEVELS.has(level):
		SaveManager.set_setting(LEVEL_KEY, level)


static func value(name: String) -> Variant:
	return (TABLE[get_age()] as Dictionary).get(name)


## Answers offered in a learning question (2-4). The reads level adds one.
static func choices() -> int:
	var n := int(value("choices"))
	if get_level() == "reads":
		n += 1
	return clampi(n, 2, 4)


## Seconds before Doel offers help in an activity (never a time limit).
static func hint_seconds() -> float:
	return float(value("hint_seconds"))


static func rounds() -> int:
	return int(value("rounds"))


## Rounds of a game that is about so few letters: each comes about twice, more is boring (owner, 2026-12-27).
static func rounds_for(letters: int) -> int:
	return 4 if letters <= 2 else (5 if letters == 3 else 6)


static func memory_pairs() -> int:
	return int(value("pairs"))


static func say_twice() -> bool:
	return bool(value("say_twice"))


## Letter runs only: speed factor and late-lane grace (seconds).
static func run_speed_factor() -> float:
	return float(value("run_speed"))


static func lane_grace() -> float:
	return float(value("lane_grace"))


## Gate lanes in a mission run: 2 for the youngest, 3 otherwise.
static func run_lanes() -> int:
	return 2 if get_age() == "4-5" else 3


## Questions in a learning check (the mission's own count, a little more
## for readers, a little less for the youngest).
static func check_questions(base: int) -> int:
	match get_age():
		"4-5":
			base = maxi(3, base - 1)
		"8-10":
			base += 1
	return base


static func short_intro() -> bool:
	return get_level() != "new"
