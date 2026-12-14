extends RefCounted
## PlayDifficulty - সহজ / মাঝারি / কঠিন for the letter run.
##
## The child (or a grown-up) picks it on the home screen, under the big
## "খেলো" button; it is remembered between visits. সহজ is the game exactly
## as it was before: no bumps on the path and the gentle speed. মাঝারি runs a
## little faster and puts soft bumps (hay, a puddle, a fallen branch) between
## some gates, to jump over. কঠিন is faster again with bumps in most gaps,
## sometimes in two lanes, with one lane always free. A bump never costs a
## life or a star: the runner only stumbles and slows for a moment.

const KEY := "play_difficulty"
const EASY := "easy"
const MEDIUM := "medium"
const HARD := "hard"
const IDS: Array[String] = [EASY, MEDIUM, HARD]
const LABELS := {EASY: "সহজ", MEDIUM: "মাঝারি", HARD: "কঠিন"}
## Colours of the three chips: green, amber, red-orange.
const COLORS := {EASY: Color("4C9A3F"), MEDIUM: Color("D98E1F"), HARD: Color("D2553A")}


static func get_id() -> String:
	var id := str(SaveManager.get_setting(KEY, EASY))
	return id if IDS.has(id) else EASY


static func set_id(id: String) -> void:
	if not IDS.has(id):
		id = EASY
	SaveManager.set_setting(KEY, id)


static func get_label(id: String = "") -> String:
	if id.is_empty():
		id = get_id()
	return str(LABELS.get(id, LABELS[EASY]))


static func get_color(id: String = "") -> Color:
	if id.is_empty():
		id = get_id()
	return COLORS.get(id, COLORS[EASY])


## Extra metres per second on top of the letter run's normal speed.
static func speed_bonus() -> float:
	match get_id():
		MEDIUM:
			return 0.8
		HARD:
			return 1.6
	return 0.0


## Bumps (and the jump button) only on মাঝারি and কঠিন.
static func has_bumps() -> bool:
	return get_id() != EASY


## Chance that a gap between two gates gets a bump.
static func bump_chance() -> float:
	match get_id():
		MEDIUM:
			return 0.5
		HARD:
			return 0.85
	return 0.0


## Chance that a bump row blocks two lanes (one lane is always left free).
static func double_bump_chance() -> float:
	return 0.35 if get_id() == HARD else 0.0


## Chance that a firefly between gates floats high, so it needs a jump.
static func high_pickup_chance() -> float:
	match get_id():
		MEDIUM:
			return 0.2
		HARD:
			return 0.35
	return 0.0
