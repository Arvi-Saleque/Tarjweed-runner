extends RefCounted
## Daily - "আজকের ছোট্ট অভিযান": one to three minutes with things the child has met before, chosen for it. Nobody has to: it stands beside the way, never on it. It opens nothing, gives no stars and
## no prizes, takes nothing away, and does not touch the level that was left half-way.
##
## What comes is read from what is kept anyway: the days of every letter, shape and murakkab (Mastery) and of every single letter inside a murakkab (MkPositions). Seven reasons, the strongest first:
##   1 missed alone the last time   2 mostly missed lately   3 its day has come   4 often taken for another   5 a middle or last letter of a murakkab never found alone
##   6 found only with help so far  7 known well, its far day has come
## So that nothing is forgotten behind what is hard: at most half of what is asked comes from 1 and 2, one place always belongs to what has waited longest, and what came yesterday steps back.
## A child that stayed away for weeks finds the same few minutes, never a heap; it is not told how much waits.
##
## Kept in the setting "learning_daily": {"day": day of the one that is open, "entry": it, "step", "at": questions answered in this step, "done": day it was last finished, "last": [world, games],
## "served": {id: day}}

const Mastery = preload("res://scripts/learning/mastery.gd")
const Support = preload("res://scripts/learning/support.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const KEY := "learning_daily"
const TITLE := "আজকের ছোট্ট অভিযান"
const WHY := {1: "missed last time", 2: "missed often lately", 3: "its day has come", 4: "taken for another", 5: "middle or last letter not found alone yet", 6: "only with help so far", 7: "known, checked after a long time", 8: "free practice"}
## So many questions, by how much help the child gets (Support.overall).
const LONG: Array[int] = [3, 4, 5, 6, 6]
const KEEP_SERVED := 400
## The names on clean leaves only are never taken apart, put together, hidden or shown wrong (MkGame.CLEAN).
const CLEAN: Array = Murakkab.CLEAN
## From this level of stage 3 on the island of fire flies is known.
const GLOW_FROM := 21


static func _data() -> Dictionary:
	var kept: Variant = SaveManager.get_setting(KEY, {})
	return (kept as Dictionary).duplicate(true) if kept is Dictionary else {}


# What there is to choose from ---------------------------------------------------------------------------------------

## So many levels of a stage are done one after the other.
static func levels_done(world: String) -> int:
	var n := 0
	for entry in _levels(world):
		if not Journey.is_passed(str(entry["id"])):
			break
		n += 1
	return n


static func _levels(world: String) -> Array:
	match world:
		"letters": return Curriculum.missions_of("letters")
	return Curriculum.missions_of(world) if Curriculum.is_stage(world) else []


## The stages there can be a little adventure from.
static func worlds() -> Array[String]:
	return StageBook.ids()


## Can there be a little adventure from this stage? One level of it must be done, and three things of it must have been answered.
static func can(world: String) -> bool:
	if StageBook.has(world) and not StageBook.of(world).has_daily():
		return false
	return levels_done(world) > 0 and met(world).size() >= 3


## What the child has answered before, of one stage.
static func met(world: String) -> Array[String]:
	var out: Array[String] = []
	var all := Mastery.all_records()
	for id: String in all:
		if Mastery.world_of(id) != world or not all[id] is Dictionary or ListenManager.get_letter(id).is_empty():
			continue
		var rec: Dictionary = all[id]
		if world == "joined" and not ListenManager.form_of(id) in ["initial", "medial", "final"]:      # (the many seats of the hamza stay in their levels)
			continue
		if int(rec.get("ar", 0)) + int(rec.get("aw", 0)) + int(rec.get("vr", 0)) + int(rec.get("vw", 0)) + int(rec.get("pr", 0)) + int(rec.get("ac", 0)) > 0:
			out.append(id)
	return out


## [the reason 1..7 (0: none), days it has waited] of a letter, a shape or a murakkab as a whole.
static func reason(id: String, day: int) -> Array:
	var rec := Mastery.get_record(id)
	var recent: Array = rec.get("recent", []) if rec.get("recent", []) is Array else []
	var last := int(rec.get("last", day))
	if recent.is_empty():
		return [6, maxi(0, day - last)]
	if int(recent[-1]) == 0:
		return [1, maxi(0, day - last)]
	if Mastery.state(id) == Mastery.STATE_WEAK:
		return [2, maxi(0, day - last)]
	if Mastery.come(rec, day) and Mastery.rests(rec, day) == 0:      # (found inside a murakkab a few days ago: it was seen, its turn can wait)
		return [7 if int(rec.get("box", 0)) >= 4 else 3, maxi(0, day - int(rec.get("due", day)))]
	var other := Mastery.top_confusion(id)
	if not other.is_empty() and int((rec["conf"] as Dictionary)[other]) >= 2 and int(rec.get("box", 0)) < 3 and last < day:
		return [4, day - last]
	return [0, 0]


## The same of one letter inside a murakkab.
static func reason_at(id: String, spot: int, day: int, last: int) -> Array:
	var now := Positions.of(id, spot)
	match Positions.state(id, spot):
		"wrong": return [1, maxi(0, day - last)]
		"right":
			if not Positions.due(id, spot):
				return [0, 0]
			return [7 if now[Positions.DAYS] >= 4 else 3, Positions.waited(id, spot)]
	if now[Positions.SLIPS] > 0:
		return [2, maxi(0, day - last)]
	return [5 if spot > 0 else 6, maxi(0, day - last)]


## Everything that has a reason today: {id, spot (-1: as a whole), why, waited, weight}. `free`: when nothing has one, what was not seen for longest.
static func waiting(world: String, free: bool = false) -> Array[Dictionary]:
	var day := Mastery.today()
	var served: Dictionary = _data().get("served", {}) if _data().get("served", {}) is Dictionary else {}
	var out: Array[Dictionary] = []
	var rest: Array[Dictionary] = []
	for id in met(world):
		var why := reason(id, day)
		var spot := -1
		if world == "murakkab":
			var last := int(Mastery.get_record(id).get("last", day))
			var best := why if why[0] > 0 else [9, 0]
			for s in Murakkab.letters(id).size():
				var one := reason_at(id, s, day, last)
				if one[0] > 0 and (one[0] < best[0] or one[0] == best[0] and (spot < 0 or one[1] > best[1])):
					best = one
					spot = s
			if best[0] < 9:
				why = best
			if spot < 0 and why[0] in [3, 7, 1, 2]:      # (asking for one letter of it says more than asking for the whole: the one that is wanted most)
				spot = Positions.pick(id, range(Murakkab.letters(id).size())) if randf() < 0.6 else -1
		var seen := int(served.get(id, -1000))
		why[1] = mini(int(why[1]), day - seen)      # (it waits since it was asked here the last time, also when it was found with help only: else one thing would be the oldest for ever and take the turn of all others)
		var row := {"id": id, "spot": spot, "why": why[0], "waited": why[1], "weight": 0.0}
		if why[0] == 0 or seen >= day:
			row["why"] = 8
			row["weight"] = float(day - int(Mastery.get_record(id).get("last", day))) + randf()
			rest.append(row)
			continue
		row["weight"] = (8 - int(why[0])) * 8.0 + minf(20.0, 0.5 * float(why[1])) + clampf(day - seen, 0.0, 6.0) - (4.0 if seen >= day - 1 else 0.0) + randf() * 3.0      # (the reason first; what waits long has its own place, see choose)
		out.append(row)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["weight"] > b["weight"])
	if out.is_empty() and free:
		rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["weight"] > b["weight"])
		return rest
	return out


## `many` of them: at most half because they went wrong, never the same letter twice, what waits longest gets its place.
static func choose(rows: Array[Dictionary], many: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hard := 0
	var names := {}
	# One place belongs to what has waited longest, whatever the reason (what went wrong long ago would drown among all that went wrong lately); when more waits than a week can ask, a second one.
	for place in (2 if many > 3 and rows.size() > many * 7 else 1):
		var oldest: Dictionary = {}
		for row in rows:
			if int(row["why"]) < 8 and not names.has(ListenManager.base_id(str(row["id"]))) and (oldest.is_empty() or int(row["waited"]) > int(oldest["waited"])):
				oldest = row
		if not oldest.is_empty():
			hard += int(int(oldest["why"]) <= 2)
			out.append(oldest)
			names[ListenManager.base_id(str(oldest["id"]))] = true
	for turn in 2:
		for row in rows:
			if out.size() >= many:
				break
			var name_ := ListenManager.base_id(str(row["id"]))
			if names.has(name_) or out.has(row) or turn == 0 and int(row["why"]) <= 2 and hard >= ceili(many * 0.5):
				continue
			hard += int(int(row["why"]) <= 2)
			names[name_] = true
			out.append(row)
	return out


# The adventure --------------------------------------------------------------------------------------------------------

## The one that is open today (left half-way), or a new one. {}: there is nothing to do it with yet.
static func open(world: String = "") -> Dictionary:
	var data := _data()
	var kept: Variant = data.get("entry", {})
	if kept is Dictionary and not (kept as Dictionary).is_empty() and int(data.get("day", -1)) == Mastery.today() and (world.is_empty() or kept.get("world") == world) and _sound(kept):
		return _from(kept, str(data.get("step", "")), int(data.get("at", 0)))
	var entry := build(world)
	if entry.is_empty():
		return {}
	data["day"] = Mastery.today()
	data["entry"] = entry
	data["step"] = entry["steps"][0]
	data["at"] = 0
	SaveManager.set_setting(KEY, data)
	return entry.duplicate(true)


## A kept one that cannot be read is simply made anew.
static func _sound(entry: Dictionary) -> bool:
	return entry.get("steps") is Array and (entry["steps"] as Array).size() > 1 and entry.get("set") is Dictionary and entry.get("review") is Array and (entry["review"] as Array).all(func(id: Variant) -> bool: return not ListenManager.get_letter(str(id)).is_empty())


## What was answered already is not asked again.
static func _from(kept: Dictionary, step: String, at: int) -> Dictionary:
	var entry := kept.duplicate(true)
	entry["level"] = int(entry.get("level", 1))
	var steps: Array = entry["steps"]
	var i := maxi(0, steps.find(step))
	var told: Dictionary = (entry["set"] as Dictionary).get(steps[i], {})
	for key: String in ["just", "items"]:
		if told.get(key) is Array and at > 0:
			if at >= (told[key] as Array).size():
				i = mini(i + 1, steps.size() - 1)
			else:
				told[key] = (told[key] as Array).slice(at)
				told["rounds_total"] = (told[key] as Array).size()
				told["many"] = told["rounds_total"]
				entry["began_at"] = {steps[i]: at}
	entry["steps"] = steps.slice(i)
	return entry


## Which stage needs it most today; not the one of the last time when another waits too.
static func best_world() -> String:
	var best := ""
	var most := -1.0
	var last := str((_data().get("last", ["", []]) as Array)[0]) if _data().get("last", []) is Array and not (_data().get("last", []) as Array).is_empty() else ""
	var days: Dictionary = _data().get("turns", {}) if _data().get("turns", {}) is Dictionary else {}
	for world in worlds():
		if not can(world):
			continue
		var sum := 0.0
		for row in choose(waiting(world), 4):
			sum += float(row["weight"])
		if world == last:
			sum *= 0.7
		sum *= 1.0 + minf(3.0, 0.12 * float(Mastery.today() - int(days.get(world, Mastery.today()))))      # (and a stage that has had no turn for long gets one, however much waits in the others)
		if sum >= most:
			most = sum
			best = world
	return best


static func build(world: String = "") -> Dictionary:
	if world.is_empty() or not can(world):
		world = best_world()
	if world.is_empty():
		return {}
	var rows := waiting(world, true)
	var many := LONG[Support.overall(world)]
	var those := choose(rows, many)
	if those.size() < 3:                       # (little waits: a few old friends come along)
		var had := those.map(func(row: Dictionary) -> String: return ListenManager.base_id(str(row["id"])))
		var more := met(world)
		more.shuffle()
		for id in more:
			if those.size() < 3 and not had.has(ListenManager.base_id(id)):
				had.append(ListenManager.base_id(id))
				those.append({"id": id, "spot": -1, "why": 8, "waited": 0, "weight": 0.0})
	if those.size() > 2 and int(those[0]["why"]) <= 2:      # (one begins with something that can be done)
		those.push_back(those.pop_front())
	var old: Array = (_data().get("last", ["", []]) as Array)[1] if _data().get("last", []) is Array and (_data().get("last", []) as Array).size() == 2 else []
	var entry := {"id": "daily", "daily": true, "world": world, "chapter": 0, "title": TITLE, "kind": "fireflies", "new": [], "review": [], "level": maxi(1, levels_done(world)), "check": 0, "steps": [], "set": {},
		"asked": those.map(func(row: Dictionary) -> Dictionary: return {"id": row["id"], "spot": row["spot"], "why": row["why"], "waited": row["waited"]})}
	match world:
		"letters": _letters(entry, those, old)
		"joined": _joined(entry, those, old)
		"murakkab": _murakkab(entry, those, old)
		_: StageBook.of(world).daily(entry, those, old)
	if (entry["steps"] as Array).is_empty():      # (a stage without games for it)
		return {}
	entry["steps"].append("celebrate")
	return entry


static func _add(entry: Dictionary, game: String, told: Dictionary) -> void:
	entry["steps"].append(game)
	entry["set"][game] = told


## A game that was not there the last time, when there is a choice.
static func _other(games: Array, old: Array) -> String:
	var new_ := games.filter(func(one: String) -> bool: return not old.has(one))
	return (new_ if not new_.is_empty() else games).pick_random()


static func _ids(rows: Array) -> Array:
	return rows.map(func(row: Dictionary) -> String: return row["id"])


## Stage 1: letters are heard and found (fire flies, lantern, fish); then the dots, or two that are taken for each other.
static func _letters(entry: Dictionary, rows: Array[Dictionary], old: Array) -> void:
	var ids := _ids(rows)
	var known := met("letters")
	var pool := ids.duplicate()
	for id: String in ids:                     # (those they may be taken for lie beside them)
		for other in Mastery.confusable(id, known).slice(0, 2):
			if not pool.has(other):
				pool.append(other)
	known.shuffle()
	for id in known:
		if pool.size() < 5 and not pool.has(id):
			pool.append(id)
	entry["review"] = pool
	var Dots: GDScript = load("res://scripts/learning/activities/letter_dots.gd")
	var body := func(id: String) -> String: return str((Dots.SHAPES[id] as Array)[0]) if Dots.SHAPES.has(id) else ""
	var dotted := ids.filter(func(id: String) -> bool: return not (body.call(id) as String).is_empty() and pool.any(func(o: String) -> bool: return o != id and body.call(o) == body.call(id)))
	var second := 0 if ids.size() < 4 else (1 if ids.size() == 4 else 2)
	if dotted.is_empty():
		second = 0
	var last := dotted.slice(0, second)
	var first := ids.filter(func(id: String) -> bool: return not last.has(id))
	var find := _other(["glow_find", "lantern_find", "three_fish"], old)
	var told := {"just": first, "many": first.size(), "rounds_total": first.size()}
	_add(entry, find, told)
	if not last.is_empty():
		var game := _other(["dot_fix", "dot_board"], old)
		_add(entry, game, {"just": last, "rounds_total": last.size(), "where": _other(["yard", "pond"], [])})


## Stage 2: a hidden page is found again, a seal is pressed, shapes go into the box of their letter.
static func _joined(entry: Dictionary, rows: Array[Dictionary], old: Array) -> void:
	var ids := _ids(rows)
	var only: Array = []
	for id: String in ids:
		if not only.has(ListenManager.base_id(id)):
			only.append(ListenManager.base_id(id))
	var pool: Array = ids.duplicate()
	var known := met("joined")
	known.shuffle()
	for id in known:
		if pool.size() < ids.size() + 6 and not pool.has(id):
			pool.append(id)
	for id: String in ["02_ba", "05_jim", "12_sin", "24_mim", "08_dal"]:      # (plain letters of stage 1 that may stand among them)
		pool.append(id)
	entry["review"] = pool
	var hold := ids.filter(func(id: String) -> bool: return ListenManager.is_connector(id) and ListenManager.base_id(id) != "29_hamza")
	var sealed: Array = hold.slice(0, 1 if ids.size() < 5 else 2) if ids.size() > 3 else []
	var first := ids.filter(func(id: String) -> bool: return not sealed.has(id))
	var bases := first.map(func(id: String) -> String: return ListenManager.base_id(id))
	var games := ["shape_blue"]
	if first.size() >= 3 and first.size() <= 4 and not bases.has("29_hamza"):
		games.append("shape_boxes")
	var game := _other(games, old)
	_add(entry, game, {"just": first, "only": bases if game == "shape_boxes" else only, "rounds_total": first.size()})
	if not sealed.is_empty():
		_add(entry, "shape_seal", {"just": sealed.map(func(id: String) -> Array: return ["room", id]), "only": only})


## Stage 3: single letters of murakkab are found (over a walk of lamps, or on a quiet leaf), then one murakkab is put together or lit letter by letter.
static func _murakkab(entry: Dictionary, rows: Array[Dictionary], old: Array) -> void:
	var asks: Array = []
	var whole := {}
	var most: int = [2, 3, 4, 5, 6][Support.overall("murakkab")]
	if rows.size() > 3:
		for row in rows:
			if whole.is_empty() and not CLEAN.has(row["id"]) and Murakkab.letters(row["id"]).size() <= most and int(row["why"]) != 1:
				whole = row
	var before := ""
	for row in rows:
		if row == whole:
			continue
		before = kind_for(row["id"], row["spot"], before)
		asks.append([before, row["id"], maxi(0, int(row["spot"]))])
	entry["review"] = _ids(rows)
	var known := met("murakkab")
	known.shuffle()
	for id in known:
		if entry["review"].size() < rows.size() + 8 and not entry["review"].has(id):
			entry["review"].append(id)
	var games := ["mk_quiz"]
	if int(entry["level"]) >= GLOW_FROM:
		games.append("mk_path")
	var game := _other(games, old)
	_add(entry, game, {"just": asks, "practice": true, "rounds_total": asks.size(), "practice_line": "daily_find"} if game == "mk_quiz" else {"just": asks, "isle": "glow", "rounds_total": asks.size()})
	if not whole.is_empty():
		var other := _other(["mk_make", "mk_lamps"], old)
		_add(entry, other, {"items": [whole["id"]], "rounds_total": 1} if other == "mk_make" else {"items": [whole["id"]], "lights": "flies", "line": "daily_lamps", "rounds_total": 1})


## Which question fits a letter of a murakkab. Never the kind of the last one again; the ear when only the eye has found it so far, and the other way round.
static func kind_for(id: String, spot: int, before: String) -> String:
	var many := Murakkab.letters(id).size()
	var fit: Array = []
	if spot < 0:
		fit = ["whole"] if CLEAN.has(id) or many > 7 else ["whole", "parts", "order"]
	else:
		var there := "first" if spot == 0 else ("last" if spot == many - 1 else "middle")
		fit = [there]
		if not CLEAN.has(id):
			fit.append("missing")
			if many > 2 and Positions.of(id, spot)[Positions.RIGHT] > 0:      # (a wrong letter is only shown where the right one was found before; of two letters it would be half luck)
				fit.append("wrong")
			if Positions.of(id, spot)[Positions.WAY] == 1:
				fit.append("missing")
	var other := fit.filter(func(kind: String) -> bool: return kind != before)
	return (other if not other.is_empty() else fit).pick_random()


# How it goes -----------------------------------------------------------------------------------------------------------

## The child is at this step and has answered so many of its questions.
static func keep(step: String, at: int) -> void:
	var data := _data()
	if data.get("step", "") == step and int(data.get("at", 0)) == at:
		return
	data["step"] = step
	data["at"] = at
	SaveManager.set_setting(KEY, data)


## It is over: what was asked steps back a little, and another may be begun whenever one likes.
static func finish(entry: Dictionary) -> void:
	var data := _data()
	var day := Mastery.today()
	var served: Dictionary = data.get("served", {}) if data.get("served", {}) is Dictionary else {}
	for one: Dictionary in entry.get("asked", []):
		served[one["id"]] = day
	var ids := served.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return int(served[a]) > int(served[b]))
	for id: String in ids.slice(KEEP_SERVED):
		served.erase(id)
	data["served"] = served
	data["done"] = day
	var turns: Dictionary = (data.get("turns", {}) as Dictionary).duplicate() if data.get("turns", {}) is Dictionary else {}
	for world in worlds():
		turns[world] = Mastery.today() if world == entry["world"] else int(turns.get(world, Mastery.today()))
	data["turns"] = turns
	data["last"] = [entry["world"], (entry["steps"] as Array).filter(func(step: String) -> bool: return step != "celebrate")]
	for key: String in ["entry", "step", "at", "day"]:
		data.erase(key)
	SaveManager.set_setting(KEY, data)
	PlayLog.add("daily", 1, day)
	# The old things of the village that came with revisions (lantern post, bird house ...) still do, quietly, as they always did.
	data["count"] = int(data.get("count", 0)) + 1
	SaveManager.set_setting(KEY, data)
	if int(data["count"]) % 5 == 0 and int(data["count"]) / 5 <= Rewards.REVISION_REWARDS.size():
		Rewards.grant(Rewards.REVISION_REWARDS[int(data["count"]) / 5 - 1])
	SaveManager.save_now()


static func done_today() -> bool:
	return int(_data().get("done", -1)) == Mastery.today()


## For the button: "" (not to be seen yet), "due" (something would be glad to be seen), "calm" (done today, or nothing waits: free practice).
static func sign_for(world: String = "") -> String:
	var those: Array = worlds().filter(can) if world.is_empty() else ([world] if can(world) else [])
	if those.is_empty():
		return ""
	if done_today():
		return "calm"
	return "due" if those.any(_something_waits) else "calm"


## (Home asks this every time it opens: it stops at the first thing it finds.)
static func _something_waits(world: String) -> bool:
	var day := Mastery.today()
	for id in met(world):
		if reason(id, day)[0] > 0:
			return true
		if world == "murakkab":
			for s in Murakkab.letters(id).size():
				if reason_at(id, s, day, day)[0] > 0:
					return true
	return false
