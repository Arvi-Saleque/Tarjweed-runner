extends RefCounted
## StageBook - which stages there are. The three that are made stand in MADE; a later one is one line in LATER, the path of its StageDef. Everything that goes over "all stages" asks here (the way through them,
## the little adventure, the pages for grown-ups, the save's lists, the voices), so that none of it has to be changed for a new stage.
##
## Nothing is loaded for being listed: a StageDef is a small script without pictures or sounds; the games, maps and models of a stage are paths in it and come when they are opened.

const MADE: Array[String] = ["res://scripts/learning/stage_defs/letters.gd", "res://scripts/learning/stage_defs/joined.gd", "res://scripts/learning/stage_defs/murakkab.gd"]
## Stages after the third. (Empty: this snapshot holds stages 1 to 3.)
const LATER: Array[String] = []

static var _all: Array = []                 # StageDefs, by order()
static var _later: Array = []               # those that are not of the first three
static var _tests: Array = []               # put in by a test, gone with it


static func _fill() -> void:
	_all = []
	_later = []
	for path in MADE:
		_all.append((load(path) as GDScript).new())
	for path in LATER:
		var one: RefCounted = (load(path) as GDScript).new()
		if one.is_test():
			push_error("StageBook: %s is a stage for tests and does not belong in the game" % path)
			continue
		_later.append(one)
	_later.append_array(_tests)
	for one: RefCounted in _later.duplicate():      # (a second stage of the same name would ask itself for its levels for ever)
		if _all.any(func(made: RefCounted) -> bool: return made.world() == one.world()):
			push_error("StageBook: there is a stage \"%s\" already" % one.world())
			_later.erase(one)
	_all.append_array(_later)
	_all.sort_custom(func(a: RefCounted, b: RefCounted) -> bool: return a.order() < b.order())


## Every stage that is known, ready or not.
static func all() -> Array:
	if _all.is_empty():
		_fill()
	return _all


## The later ones that children may see. (Asked very often: with none it is an empty list and costs nothing.)
static func later() -> Array:
	if _all.is_empty():
		_fill()
	return _later.filter(func(one: RefCounted) -> bool: return one.is_ready()) if not _later.is_empty() else _later


static func of(world: String) -> RefCounted:
	for one: RefCounted in all():
		if one.world() == world:
			return one
	return null


## Is it one of the later stages, and ready?
static func has(world: String) -> bool:
	return later().any(func(one: RefCounted) -> bool: return one.world() == world)


## The stages of the game in their order, as far as they are given to children.
static func ids() -> Array[String]:
	var out: Array[String] = []
	for one: RefCounted in all():
		if one.is_ready():
			out.append(one.world())
	return out


## The later stage a thing, a level belongs to, null: none of them.
static func of_item(id: String) -> RefCounted:
	for one: RefCounted in later():
		if one.owns(id):
			return one
	return null


static func of_level(id: String) -> RefCounted:
	for one: RefCounted in later():
		if not one.level_prefix().is_empty() and id.begins_with(one.level_prefix()):
			return one
	return null


## The script of a step in any later stage, "" when there is none. what: "games" or "scenes".
static func script_of(step: String, what: String) -> String:
	for one: RefCounted in later():
		var those: Dictionary = one.call(what)
		if those.has(step):
			return str(those[step])
	return ""


## The picture of a step in the row over the game (a keepsake of assets/premium/ui/rewards), "": none.
static func picture_of(step: String) -> String:
	for one: RefCounted in later():
		if (one.pictures() as Dictionary).has(step):
			return str(one.pictures()[step])
	return ""


## May this never be hidden, taken apart, put together or shown wrong? The one question for all stages.
static func is_protected(id: String) -> bool:
	return all().any(func(one: RefCounted) -> bool: return one.protected_items().has(id))


## Keys of the save that later stages have of their own; kind: "learning" or "adventure". (Also of those that are not ready: a wipe is a wipe.)
static func save_keys(kind: String) -> Array[String]:
	var out: Array[String] = []
	all()
	for one: RefCounted in _later:
		var those: Dictionary = one.save_keys()
		for key: String in those:
			if those[key] == kind:
				out.append(key)
	return out


# For tests ----------------------------------------------------------------------------------------------------------------------

## Puts stages into the running game (never in the one that is given away). An empty list takes them out again.
static func use_for_test(defs: Array) -> void:
	if not OS.is_debug_build():
		return
	_tests = defs
	_all = []
	_later = []
	Lang.use(Lang.code())
	ListenManager.call("forget_sounds")
