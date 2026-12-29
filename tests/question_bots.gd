extends Node
## Are the questions of stage 3 honest? The very functions the games use make thousands of questions; four children answer them, and every cue by itself is measured.
##   random    touches anything
##   shortcut  knows the ways round that the audit of 2026-12-29 found (first name heard, the row most like the others, any letter that was named, "somewhere there is a gap")
##   partial   knows 70 % of the letters, by eye and by ear, and leaves out what cannot be
##   first_two knows only the first two letters of every murakkab (Batch 02); what it has not among them it guesses
##   expert    knows all; it says too whether exactly one answer is right
## None of them is ever told the right answer: they get what a child sees and hears (`seen`), the test compares afterwards.
##
## godot --headless --path . res://tests/question_bots.tscn      QB_SEED=1 QB_N=1000 QB_PART=0/6 (levels shared out) QB_OLD=1 (as it was before) QB_OUT=<folder> (two tables, .csv)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Questions = preload("res://scripts/learning/isles/mk_questions.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const MkCheck = preload("res://scripts/learning/isles/mk_check.gd")
const Before = preload("res://tests/question_bots_before.gd")
const MkGame = preload("res://scripts/learning/isles/mk_game.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const BOTS: Array[String] = ["random", "shortcut", "first_two", "partial", "expert"]
const CUES: Array[String] = ["first", "first2", "last", "count", "about_as_long", "middle_row", "heard", "not_seen", "heard_pair", "has_gap"]
## Games in which a murakkab one hears is found: how many answers lie there (else three).
const WIDE := {"mk_lake": 2, "mk_tunnel": 2, "mk_whirl": 5}

var many := 1000
var old := false
var _known := {}
var _sums := {}          # [level, kind] -> what was counted
var _passed := 0
var _failed := 0


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	many = int(OS.get_environment("QB_N")) if OS.has_environment("QB_N") else 1000
	old = OS.has_environment("QB_OLD")
	var root_seed := int(OS.get_environment("QB_SEED")) if OS.has_environment("QB_SEED") else 1
	var part := OS.get_environment("QB_PART").split("/") if OS.has_environment("QB_PART") else PackedStringArray(["0", "1"])
	var plays: Array[String] = ["mode,level,bot,plays,graded,pass_pct,three_stars_pct"]
	for n in Curriculum.STAGE3.size():
		if n % int(part[1]) != int(part[0]):
			continue
		seed(root_seed * 1000 + n)         # (every level by itself: the same numbers however the levels are shared out)
		plays.append_array(_level(n + 1, Curriculum.STAGE3[n]))
	_report(plays)
	print("question_bots: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


# The questions -----------------------------------------------------------------------------------------------------

func _maker(level: int, entry: Dictionary) -> Control:
	GameFrame.level = level
	var g: Control = (Before if old else MkCheck).new()
	var fresh: Array[String] = []
	var known: Array[String] = []
	for id in Curriculum.mission_letters(entry):
		if Murakkab.is_item(id):
			(fresh if (entry["new"] as Array).has(id) else known).append(id)
	g.set("fresh", fresh)
	g.set("known", known)
	g.set("clean_board", true)
	return g


func _level(level: int, entry: Dictionary) -> Array[String]:
	var graded: Array = []                 # the steps whose answers give the stars
	for step: String in entry["steps"]:
		var told: Dictionary = (entry.get("set", {}) as Dictionary).get(step, {})
		var path := str(MissionScreen.ACTIVITIES.get(step, ""))
		if told.has("kinds"):
			var g := _maker(level, entry)
			for key: String in ["kinds", "sure", "span", "personal"]:
				if told.has(key):
					g.set(key, told[key])
			if step == "mk_check" or step.begins_with("mk_key_") or step.begins_with("mk_exam_"):
				graded.append(g)
				continue
			for _k in ceili(many / 2.0):   # (practice: only the questions themselves)
				_ask_all(level, g, "")
			g.free()
		elif path.ends_with("mk_open.gd"):
			_opening(level, entry, told)
		elif path.ends_with("mk_groups.gd"):
			_holes(level, told)
		elif not path.is_empty() and _is_pick(path):
			_picks(level, entry, told, step, path)
	if level == 29:                        # (two of its seven games are such ones, asked for the stars: never an easy round)
		_picks(level, entry, {"items": Murakkab.all().filter(func(id: String) -> bool: return Murakkab.letters(id).size() == 2)}, "mk_leaves", "res://scripts/learning/isles/mk_leaves.gd")
		_picks(level, entry, {"items": Murakkab.all().filter(func(id: String) -> bool: return Murakkab.letters(id).size() == 5 and not MkGame.CLEAN.has(id))}, "mk_lake", "res://scripts/learning/isles/mk_lake.gd")
	var out: Array[String] = []
	if graded.is_empty():
		return out
	var score := {}
	for bot in BOTS:
		score[bot] = [0, 0]
	var rounds := 0
	for _p in many:
		_known.clear()                     # (another child: other letters it knows)
		for letter: Dictionary in ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary]):
			_known[str(letter["id"])] = randf() < 0.7
		var misses := {"random": 0, "shortcut": 0, "first_two": 0, "partial": 0, "expert": 0}
		rounds = 0
		for g: Control in graded:
			for one: Dictionary in _ask_all(level, g, "check"):
				rounds += 1
				for bot in BOTS:
					misses[bot] += int(not one[bot])
		if level == 31:                    # (its fourth part: four murakkab made of their letters)
			for id: String in Questions_exam():
				rounds += 1
				for bot in BOTS:
					misses[bot] += int(not _made(bot, id))
		for bot in BOTS:
			var stars: int = MissionScreen.stars_for({"check": {"rounds": rounds, "mistakes": misses[bot]}})
			score[bot][0] += int(stars >= 2)
			score[bot][1] += int(stars == 3)
	for bot in BOTS:
		out.append("%s,3.%02d,%s,%d,%d,%.1f,%.1f" % ["before" if old else "after", level, bot, many, rounds, 100.0 * score[bot][0] / many, 100.0 * score[bot][1] / many])
	check(score["expert"][1] == many or old, "3.%02d: whoever knows all gets three stars every time" % level)
	for g: Control in graded:
		g.free()
	return out


func _is_pick(path: String) -> bool:
	return FileAccess.get_file_as_string(path).begins_with("extends \"res://scripts/learning/isles/mk_pick.gd\"")


## All questions of a check, chosen and made as in the game.
func _ask_all(level: int, g: Control, prefix: String) -> Array:
	g.call("choose_questions")
	var out: Array = []
	for one: Array in g.get("_asked"):
		if one[0] == "read":               # (nobody hears the child: nothing to be right or wrong)
			continue
		var offered: Array = g.call("offers", one[0], one[1], one[2])
		out.append(_question(level, one[0], one[1], offered, int(g.get("_hole"))))
	return out


func _picks(level: int, entry: Dictionary, told: Dictionary, step: String, path: String) -> void:
	var g := _maker(level, entry)
	g.set("clean_board", FileAccess.get_file_as_string(path).contains("clean_board = true"))
	var items: Array = told.get("items", entry["new"])
	for k in many:
		var i := k % items.size()
		var easy := i == 0 and level != 29
		_question(level, "pick" if not easy else "pick_easy", items[i], [items[i]] + g.call("rival_words", items[i], int(WIDE.get(step, 3)) - 1, easy), 0, step)
	g.free()


func _opening(level: int, entry: Dictionary, told: Dictionary) -> void:
	var g := _maker(level, entry)
	var items: Array = told.get("items", entry["new"])
	var side := str(told.get("side", "first"))
	for k in many:
		var i := k % items.size()
		var ids := Murakkab.letters(items[i])
		var spot := 0 if side == "first" else (ids.size() - 1 if side == "last" else Positions.pick(items[i], range(ids.size())))
		var plain: Array = [ids[spot]] + g.call("rivals", ids[spot], ids, 2)
		_question(level, "open" if i > 0 else "open_easy", items[i], plain if old or i == 0 else Questions.letters_for(ids, spot, true), spot)
	g.free()


func _holes(level: int, told: Dictionary) -> void:
	var g := _maker(level, Curriculum.STAGE3[level - 1])
	for k in many:
		var id: String = told["items"][k % (told["items"] as Array).size()]
		var ids := Murakkab.letters(id)
		var spot := Positions.pick(id, range(ids.size() / 2, ids.size()) if k % 2 else range(ids.size() / 2))
		_question(level, "groups", id, [ids[spot]] + g.call("rivals", ids[spot], [], 2) if old else Questions.letters_for(ids, spot, true), spot)
	g.free()


# One question: what is seen and heard, what the four take ------------------------------------------------------------

func _question(level: int, kind: String, item: String, offered: Array, hole: int, step: String = "") -> Dictionary:
	var ids := Murakkab.letters(item)
	if kind == "chunk":                    # (three letters of it: they are all there is to tell apart)
		ids = ids.slice(hole, hole + 3)
	var right: Variant = offered[0]
	var lie := offered.duplicate()
	if kind == "wrong":                    # (here one touches a place in the row)
		right = hole
		lie = range(ids.size())
	lie.shuffle()
	var row := ids.duplicate()
	if kind == "wrong":
		row[hole] = offered[0]
	var ear := kind in ["whole", "order", "missing", "pick", "pick_easy", "open", "open_easy", "groups"]
	var eye := kind in ["parts", "first", "last", "middle", "gap", "twice", "wrong", "missing", "groups", "chunk"]
	var seen := {"ids": ids, "kind": kind, "lie": lie, "heard": ids if ear else [], "shown": ids if eye else [], "hidden": hole if kind in ["missing", "groups"] else -1, "spot": hole, "row": row, "item": item}
	var key := [level, kind]
	if not _sums.has(key):
		_sums[key] = {"n": 0, "options": 0.0, "double": 0, "unclear": 0, "place": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "cues": {}, "bots": {}, "items": {}, "answers": {}, "kept": {}}
	var s: Dictionary = _sums[key]
	s["n"] += 1
	s["options"] += lie.size()
	s["place"][mini(9, lie.find(right))] += 1
	s["items"][item] = int(s["items"].get(item, 0)) + 1
	if kind == "gap":
		var said := "nowhere" if int(right) == ids.size() - 1 else "gap"
		s["answers"][said] = int(s["answers"].get(said, 0)) + 1
	# never twice the same, and one right answer only
	var faces := {}
	for one: Variant in lie:
		faces[_face(kind, one)] = true
	s["double"] += int(faces.size() != lie.size())
	var good := lie.filter(func(one: Variant) -> bool: return _is_right(seen, one))
	s["unclear"] += int(good.size() != 1 or good[0] != right)
	for cue in CUES:
		var left := _left_by(cue, seen)
		if left.is_empty():
			continue
		s["cues"][cue] = float(s["cues"].get(cue, 0.0)) + (1.0 / left.size() if left.has(right) else 0.0)
		s["kept"][cue] = int(s["kept"].get(cue, 0)) + 1
	var out := {}
	for bot in BOTS:
		out[bot] = _takes(bot, seen) == right
		s["bots"][bot] = int(s["bots"].get(bot, 0)) + int(out[bot])
	return out


func _face(kind: String, one: Variant) -> String:
	if kind in ["whole", "pick", "pick_easy"]:
		return Questions.names(Murakkab.letters(one))
	return Questions.names(one) if one is Array else (Questions.base(one) if one is String else str(one))


## Is this answer true? Reckoned from the murakkab itself, not from what the maker said.
func _is_right(seen: Dictionary, one: Variant) -> bool:
	var ids: Array = seen["ids"]
	match str(seen["kind"]):
		"whole", "pick", "pick_easy":
			return Questions.names(Murakkab.letters(one)) == Questions.names(ids)
		"parts", "order", "chunk":
			return Questions.names(one) == Questions.names(ids)
		"gap":
			var gaps := Murakkab.gaps(seen["item"])
			return gaps.has(int(one)) if not gaps.is_empty() else int(one) == ids.size() - 1
		"twice":
			return ids.count(one) > 1
		"wrong":
			return seen["row"][one] != ids[one]
	return Questions.base(one) == Questions.base(ids[seen["spot"]])


## The names of an answer that is a row or a murakkab.
func _names(kind: String, one: Variant) -> Array:
	return (Murakkab.letters(one) if one is String else one).map(func(l: String) -> String: return Questions.base(l))


## What one cue alone leaves of the answers ([]: it says nothing about this kind of question).
func _left_by(cue: String, seen: Dictionary) -> Array:
	var kind: String = seen["kind"]
	var lie: Array = seen["lie"]
	var rows := kind in ["whole", "pick", "pick_easy", "order", "parts", "chunk"]
	var one_letter := kind in ["missing", "groups", "open", "open_easy", "first", "last", "middle"]
	var told: Array = (seen["heard"] if not (seen["heard"] as Array).is_empty() else seen["shown"]).map(func(l: String) -> String: return Questions.base(l))
	match cue:
		"first":
			return lie.filter(func(o: Variant) -> bool: return _names(kind, o)[0] == told[0]) if rows else []
		"first2":
			return lie.filter(func(o: Variant) -> bool: return _names(kind, o).slice(0, 2) == told.slice(0, 2)) if rows else []
		"last":
			return lie.filter(func(o: Variant) -> bool: return _names(kind, o)[-1] == told[-1]) if rows else []
		"count":
			return lie.filter(func(o: Variant) -> bool: return _names(kind, o).size() == told.size()) if rows else []
		"about_as_long":                   # (one letter more or less is hardly noticed)
			return lie.filter(func(o: Variant) -> bool: return absi(_names(kind, o).size() - told.size()) <= 1) if kind in ["whole", "pick", "pick_easy"] else []
		"middle_row":                      # the one most like the others; the murakkab itself is not looked at
			if not rows or lie.size() < 3:
				return []
			var s := lie.map(func(x: Variant) -> int:
				var sum := 0
				for y: Variant in lie:
					sum += Questions.same_places(_names(kind, x), _names(kind, y)) if not is_same(x, y) else 0
				return sum)
			return range(lie.size()).filter(func(i: int) -> bool: return s[i] == s.max()).map(func(i: int) -> Variant: return lie[i])
		"heard":                           # it was named, or it stands in there, wherever
			return lie.filter(func(o: String) -> bool: return told.has(Questions.base(o))) if one_letter else []
		"not_seen":                        # it stands nowhere in what is left of the writing
			if seen["hidden"] < 0:
				return []
			var rest := told.duplicate()
			rest.remove_at(seen["hidden"])
			var free := lie.filter(func(o: String) -> bool: return not rest.has(Questions.base(o)))
			return free if not free.is_empty() else lie
		"heard_pair":                      # it was named, and another answer looks or sounds like it
			if not one_letter:
				return []
			var pairs := lie.filter(func(o: String) -> bool: return told.has(Questions.base(o)) and lie.any(func(p: String) -> bool: return p != o and Questions.alike(o, [], true).has(p)))
			return pairs if not pairs.is_empty() else lie
		"has_gap":
			var last: int = Murakkab.letters(seen["item"]).size() - 1
			return lie.filter(func(o: Variant) -> bool: return int(o) != last) if kind == "gap" else []
	return []


# The four ------------------------------------------------------------------------------------------------------------

func _takes(bot: String, seen: Dictionary) -> Variant:
	var lie: Array = seen["lie"]
	var left: Array = lie
	match bot:
		"shortcut":
			left = _left_by({"whole": "first", "pick": "first", "pick_easy": "first", "order": "first", "parts": "middle_row", "chunk": "middle_row", "gap": "has_gap"}.get(seen["kind"], "heard"), seen)
		"first_two":
			left = lie.filter(func(o: Variant) -> bool: return _begins(seen, o))
		"partial":
			left = lie.filter(func(o: Variant) -> bool: return _may_be(seen, o))
		"expert":
			left = lie.filter(func(o: Variant) -> bool: return _is_right(seen, o))
	return (left if not left.is_empty() else lie).pick_random()


## Whoever knows the first two letters and nothing else: what may this answer be for it?
func _begins(seen: Dictionary, one: Variant) -> bool:
	var ids: Array = seen["ids"]
	var spot: int = seen["spot"]
	match str(seen["kind"]):
		"whole", "pick", "pick_easy", "parts", "order":
			return _names(seen["kind"], one).slice(0, 2) == ids.slice(0, 2).map(func(l: String) -> String: return Questions.base(l))
		"chunk":                           # (it may begin with the second letter)
			return spot != 1 or Questions.base(one[0]) == Questions.base(ids[0])
		"wrong":
			return int(one) >= 2 or seen["row"][one] != ids[one]
		"gap", "twice":
			return true
	return Questions.base(one) == Questions.base(ids[spot]) if spot < 2 else not range(2).any(func(k: int) -> bool: return Questions.base(ids[k]) == Questions.base(one))


func _knows(letter: String) -> bool:
	return bool(_known.get(Questions.base(letter), true))


## Two letters, for somebody who knows only some: known ones are told apart, two unknown ones not.
func _same_for_it(a: String, b: String) -> bool:
	return Questions.base(a) == Questions.base(b) if _knows(a) or _knows(b) else true


func _may_be(seen: Dictionary, one: Variant) -> bool:
	var ids: Array = seen["ids"]
	match str(seen["kind"]):
		"whole", "pick", "pick_easy", "parts", "order", "chunk":
			var row: Array = Murakkab.letters(one) if one is String else one
			return row.size() == ids.size() and range(ids.size()).all(func(i: int) -> bool: return _same_for_it(row[i], ids[i]))
		"gap":                             # (it sees the join when it knows the letter before it)
			return _is_right(seen, one) or (int(one) < ids.size() - 1 and not _knows(ids[int(one)])) or (int(one) == ids.size() - 1 and Murakkab.gaps(seen["item"]).any(func(g: int) -> bool: return not _knows(ids[g])))
		"twice":
			return ids.count(one) > 1 or not _knows(one)
		"wrong":
			return seen["row"][one] != ids[one] if _knows(seen["row"][seen["spot"]]) or _knows(ids[seen["spot"]]) else not _knows(seen["row"][one])
	return _same_for_it(one, ids[seen["spot"]])


## The four murakkab of the fourth part of 3.31.
func Questions_exam() -> Array:
	return (preload("res://scripts/learning/isles/revision.gd").list("exam", 20, false) as Array).slice(12, 16)


## Made out of its letters without a slip? (All its letters lie there and two more.)
func _made(bot: String, id: String) -> bool:
	var ids := Murakkab.letters(id)
	var chips := ids.size() + 2
	for i in ids.size():
		var sure := bot == "expert" or bot == "partial" and _knows(ids[i]) or bot == "shortcut" and i == 0 or bot == "first_two" and i < 2
		if not sure and randi() % (chips - i) != 0:
			return false
	return true


# The tables ------------------------------------------------------------------------------------------------------------

func _report(plays: Array[String]) -> void:
	var rows: Array[String] = ["mode,level,kind,questions,options," + ",".join(CUES.map(func(c: String) -> String: return "cue_" + c)) + ",strongest_cue,random,shortcut,first_two,partial,expert,twice_the_same,not_one_right,place_1,place_2,place_3,place_4,different_murakkab,most_frequent_murakkab_pct,answer_nowhere_pct"]
	for key: Array in _sums:
		var s: Dictionary = _sums[key]
		var n := float(s["n"])
		var cues: Array = CUES.map(func(c: String) -> Variant: return snappedf(s["cues"][c] / n, 0.001) if s["cues"].has(c) and s["kept"][c] == s["n"] else "")
		var strong := 0.0
		for c: Variant in cues:
			strong = maxf(strong, c) if c is float else strong
		rows.append(",".join(["before" if old else "after", "3.%02d" % key[0], key[1], s["n"], snappedf(s["options"] / n, 0.01)] + cues + [strong] + BOTS.map(func(b: String) -> float: return snappedf(s["bots"][b] / n, 0.001))
			+ [s["double"], s["unclear"], s["place"][0], s["place"][1], s["place"][2], s["place"][3], (s["items"] as Dictionary).size(), snappedf(100.0 * (s["items"] as Dictionary).values().max() / n, 0.1), snappedf(100.0 * int(s["answers"].get("nowhere", 0)) / n, 0.1) if key[1] == "gap" else ""]))
		var name_ := "3.%02d %s" % key
		check(s["double"] == 0 or old, "%s: never the same answer twice (%d of %d)" % [name_, s["double"], s["n"]])
		check(s["unclear"] == 0 or old, "%s: exactly one answer is right (%d of %d are not)" % [name_, s["unclear"], s["n"]])
		check(s["bots"]["expert"] == s["n"] or old, "%s: whoever knows it finds it" % name_)
	if OS.has_environment("QB_OUT"):
		var tag := "%s_%s" % ["before" if old else "after", OS.get_environment("QB_PART").replace("/", "-") if OS.has_environment("QB_PART") else "all"]
		for pair: Array in [["questions", rows], ["plays", plays]]:
			var f := FileAccess.open(OS.get_environment("QB_OUT").path_join("%s_%s.csv" % [pair[0], tag]), FileAccess.WRITE)
			f.store_string("\n".join(pair[1]) + "\n")
	else:
		print("\n".join(rows + plays))
