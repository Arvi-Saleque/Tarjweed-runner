extends RefCounted
## MissionSession - the mission being played right now, kept while the game
## goes to the 3D run and back (static, so it lives across scene changes).
## Nothing here is saved: a mission left half-way starts again from its
## beginning next time (the letters learned on the way are kept by Mastery).

static var active: Dictionary = {}
static var step: String = ""
static var awaiting_run: bool = false
## Open the mission again by itself when the home screen comes back.
static var auto_open: bool = true
static var results: Dictionary = {}
static var weak_before: Array[String] = []
static var ride: String = ""
## The letters asked so far in a level of a stage: what was not asked yet comes first, so that a
## revision really goes through all of them.
static var asked: Array[String] = []


static func start(entry: Dictionary, weak: Array[String]) -> void:
	active = entry.duplicate(true)
	step = "intro"
	awaiting_run = false
	auto_open = true
	results = {}
	weak_before = weak.duplicate()
	ride = ""
	asked = []


## Those of `pool` that were not asked yet (all of them when none is left).
static func fresh(pool: Array[String]) -> Array[String]:
	var out: Array[String] = pool.filter(func(id: String) -> bool: return not asked.has(id))
	return out if not out.is_empty() else pool


static func clear() -> void:
	active = {}
	step = ""
	awaiting_run = false
	auto_open = true
	results = {}
	weak_before = []
	ride = ""
	asked = []
	ListenManager.mission_run = {}
	ListenManager.mission_result = {}


static func is_active() -> bool:
	return not active.is_empty()
