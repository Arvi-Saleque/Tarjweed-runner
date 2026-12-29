extends Node
## Batch 06, the independent look at the questions of ALL 78 levels: every game is opened by the real screen of its level, many times, and what lies before the child is looked at from outside. The game is not asked
## whether its question is good: that is worked out here, from the writing (the text of a face), the sound (which recording belongs to it) and the levels before (what has been taught).
##   AQ_PART=0/8 (steps shared out)  AQ_N=5000 (questions of a game that makes them from chance)  AQ_OPEN=6 (how often a game with a plan is opened)  AQ_SEED=1  AQ_ONLY=s1_l05:check  AQ_OUT=<file .csv>
## godot --headless --path . res://tests/audit_questions.tscn

const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MiniGame = preload("res://scripts/ui/mini_games/mini_game.gd")
const ShapeGame = preload("res://scripts/learning/town/shape_game.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
## Here several of one kind lie there and the one that is different is looked for.
const ODD: Array[String] = ["odd_one", "shape_odd"]
var many := 5000
var opens := 6
var rows: Array[String] = ["level,step,script,way,questions,answers_least,answers_most,different_right_ones,most_frequent_right_pct,fair_share_pct,right_place_1,right_place_2,right_place_3,right_place_4,random_right_pct,cue_has_a_twin_pct,cue_not_asked_before_pct,twice_the_same,looks_the_same,sounds_the_same,right_one_missing,untaught_right,untaught_wrong,cue_place_least_used_pct,cue_place_not_the_last_pct"]
var _passed := 0
var _failed := 0
var screen: Control


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, "" if str(got).is_empty() else " got %s" % [got])


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	if OS.has_environment("AQ_LANG"):          # (the same seed in both languages must give the same questions)
		Lang.use(OS.get_environment("AQ_LANG"))
	many = int(OS.get_environment("AQ_N")) if OS.has_environment("AQ_N") else 5000
	opens = int(OS.get_environment("AQ_OPEN")) if OS.has_environment("AQ_OPEN") else 6
	var part := OS.get_environment("AQ_PART").split("/") if OS.has_environment("AQ_PART") else PackedStringArray(["0", "1"])
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	var jobs: Array = []
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
		for step: String in entry["steps"]:
			if MissionScreen.ACTIVITIES.has(step) or step == "check":
				jobs.append([entry, step])
	for j in jobs.size():
		var name_ := "%s:%s" % [jobs[j][0]["id"], jobs[j][1]]
		if j % int(part[1]) != int(part[0]) or OS.has_environment("AQ_ONLY") and name_ != OS.get_environment("AQ_ONLY"):
			continue
		seed((int(OS.get_environment("AQ_SEED")) if OS.has_environment("AQ_SEED") else 1) * 1000 + j)
		await _look_at(jobs[j][0], jobs[j][1])
	if OS.has_environment("AQ_OUT"):
		FileAccess.open(OS.get_environment("AQ_OUT"), FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	else:
		print("\n".join(rows))
	print("audit_questions: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


## The game as the level opens it, stopped at once.
func _open(entry: Dictionary, step: String) -> Control:
	if is_instance_valid(screen):
		screen.free()
	MissionSession.clear()
	Journey.keep_place(str(entry["id"]), step, {})
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", entry.duplicate(true))
	add_child(screen)
	for _i in 40:
		await get_tree().process_frame
		var game: Variant = screen.get("_activity")
		if is_instance_valid(game) and (game as Node).is_inside_tree():
			return game
		var go := screen.find_child("Go", true, false) as BaseButton      # (some begin with a word of what comes)
		if go and _i % 10 == 9:
			go.pressed.emit()
	return null


func _look_at(entry: Dictionary, step: String) -> void:
	Past.fresh()
	var taught := {}
	for stage: Array in [Curriculum.STAGE1, Curriculum.STAGE2, Curriculum.STAGE3]:
		for one: Dictionary in stage:
			for id: String in Curriculum.mission_letters(one):
				taught[id] = true
				taught[ListenManager.base_id(id)] = true
			if one["id"] == entry["id"]:
				break
			Journey.complete(one, 3)
		if stage.has(entry):
			break
	var name_ := "%s:%s" % [entry["id"], step]
	var game := await _open(entry, step)
	if game == null:
		rows.append("%s,%s,,no game (a story or a page)%s" % [entry["id"], step, ",".repeat(21)])
		return
	var file: String = (game.get_script() as Script).resource_path.get_file().get_basename()
	if not game is MiniGame:
		rows.append("%s,%s,%s,a scene%s" % [entry["id"], step, file, ",".repeat(21)])
		return
	var s := {"n": 0, "least": 99, "most": 0, "right": {}, "place": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "random": 0.0, "twin": 0.0, "late": 0.0, "double": 0, "looks": 0, "sounds": 0, "missing": 0, "least_used": 0.0, "not_last": 0.0, "used": {}, "last": -1, "before": [], "new_right": {}, "new_wrong": {}}
	var way := ""
	if not game is ShapeGame and game.has_method("_make_question"):
		# made from chance? then thousands of them can be made without playing
		way = "made %d times" % many
		var before: Array = []
		var total := maxi(1, int(game.get("rounds_total")))
		var tried := 0
		var dots: Array = (game.get("dot_asks") as Array).duplicate(true)
		for k in many:
			game.set("_round", k % total + 1)
			if k % total == 0:             # (another play begins)
				before.clear()
				s["used"] = {}
				s["last"] = -1
				MissionSession.asked = []
				(game.get("_recent") as Array).clear()
				game.set("dot_asks", dots.duplicate(true))
			var q: Variant = game.call("_make_question", game.call("_choice_count"))
			if not q is Dictionary or not (q as Dictionary).get("choices") is Array or (q["choices"] as Array).size() < 2 or not q["choices"][0] is String:
				break
			tried += 1
			_note(s, str(q["correct"]), q["choices"], before, taught, str(game.get("skill")) == "audio" and (game.get("_dot_ask") as Array).is_empty() and (game.get("asks") as Dictionary).is_empty())
			before.push_front(str(q["correct"]))
			MissionSession.asked.append(str(q["correct"]))
		if tried == 0:
			way = ""
	if way.is_empty():                     # a plan, or answers that lie on tiles: opened again and again
		way = "opened %d times" % opens
		for turn in opens:
			if turn > 0:
				game = await _open(entry, step)
				if game == null:
					break
			var total := int(game.get("rounds_total"))
			if int(game.get("_round")) == 0:
				await get_tree().process_frame
			s["used"] = {}
			s["last"] = -1
			s["before"] = []
			for r in mini(total, 12):
				if not is_instance_valid(game) or game.is_queued_for_deletion():
					break
				await get_tree().process_frame
				_on_tiles(s, game, taught)
				game.set("_busy", false)
				if r + 1 < total:
					game.call("_next_round")
	if s["n"] == 0:
		rows.append("%s,%s,%s,%s: no answers to choose from (done with the hand)%s" % [entry["id"], step, file, way, ",".repeat(21)])
		return
	var n := float(s["n"])
	var often: int = (s["right"] as Dictionary).values().max()
	rows.append(",".join([entry["id"], step, file, way, s["n"], s["least"], s["most"], s["right"].size(), snappedf(100.0 * often / n, 0.1), snappedf(100.0 / s["right"].size(), 0.1)] + s["place"].slice(0, 4).map(func(x: int) -> float: return snappedf(100.0 * x / n, 0.1))
		+ [snappedf(100.0 * s["random"] / n, 0.1), snappedf(100.0 * s["twin"] / n, 0.1), snappedf(100.0 * s["late"] / n, 0.1), s["double"], s["looks"], s["sounds"], s["missing"], " ".join(s["new_right"].keys()), " ".join(s["new_wrong"].keys().slice(0, 12)), snappedf(100.0 * s["least_used"] / n, 0.1), snappedf(100.0 * s["not_last"] / n, 0.1)]))
	check(s["double"] == 0 or file in ODD, "%s: an answer lies there twice (%d of %d)" % [name_, s["double"], s["n"]])
	check(s["looks"] == 0, "%s: two answers look the same (%d of %d)" % [name_, s["looks"], s["n"]])
	check(s["sounds"] == 0, "%s: asked by the ear, and two answers have the same name (%d of %d)" % [name_, s["sounds"], s["n"]])
	check(s["missing"] == 0, "%s: the right one is not there (%d of %d)" % [name_, s["missing"], s["n"]])
	check((s["new_right"] as Dictionary).is_empty(), "%s: asks what was not taught: %s" % [name_, s["new_right"].keys()])


func _note(s: Dictionary, right: String, those: Array, before: Array, taught: Dictionary, by_ear: bool, at: int = -1) -> void:
	s["n"] += 1
	s["least"] = mini(s["least"], those.size())
	s["most"] = maxi(s["most"], those.size())
	s["right"][right] = int(s["right"].get(right, 0)) + 1
	s["random"] += 1.0 / those.size()
	var place := at if at >= 0 else those.find(right)
	if place < 0:
		s["missing"] += 1
	else:
		s["place"][mini(9, place)] += 1
		var least := 999                   # (two more: the place that was right most seldom so far; any place but the last right one)
		for i in those.size():
			least = mini(least, int(s["used"].get(i, 0)))
		var seldom := range(those.size()).filter(func(i: int) -> bool: return int(s["used"].get(i, 0)) == least)
		s["least_used"] += 1.0 / seldom.size() if seldom.has(place) else 0.0
		s["not_last"] += 1.0 / those.size() if s["last"] < 0 or s["last"] >= those.size() else (1.0 / (those.size() - 1) if place != s["last"] else 0.0)
		s["used"][place] = int(s["used"].get(place, 0)) + 1
		s["last"] = place
	var ids := {}
	var looks := {}
	var sounds := {}
	for id: String in those:
		ids[id] = true
		looks[_face(id)] = true
		sounds[ListenManager.sound_id(id)] = true
		if not ListenManager.get_letter(id).is_empty() and not taught.has(id) and not taught.has(ListenManager.base_id(id)):
			s["new_right" if id == right else "new_wrong"][id] = true
	s["double"] += int(ids.size() != those.size())
	s["looks"] += int(ids.size() == those.size() and looks.size() != those.size())
	s["sounds"] += int(by_ear and sounds.size() != those.size())
	# two ways round: take one of two that look alike; never take what was asked before in this play
	var twins := those.filter(func(id: String) -> bool: return those.any(func(other: String) -> bool: return other != id and Mastery.confusable(id).has(other)))
	s["twin"] += (1.0 / twins.size() if twins.has(right) else 0.0) if not twins.is_empty() else 1.0 / those.size()
	var fresh := those.filter(func(id: String) -> bool: return not before.has(id))
	s["late"] += (1.0 / fresh.size() if fresh.has(right) else 0.0) if not fresh.is_empty() else 1.0 / those.size()


func _face(id: String) -> String:
	return str(ListenManager.get_letter(id).get("letter", id))


## The tiles that can be touched now, and which of them the game would take (by the place it names for its own test).
func _on_tiles(s: Dictionary, game: Control, taught: Dictionary) -> void:
	var move: Array = game.call("right_move") if game.has_method("right_move") else ["", Vector2.ZERO, Vector2.ZERO]
	if move[0] == "":
		return
	var tiles: Array = []
	for node in game.find_children("*", "", true, false):
		if node is Control and "item" in node and node.has_signal("pressed") and not node.get_signal_connection_list("pressed").is_empty() and not bool(node.get("still")) and (node as Control).is_visible_in_tree() and not node.is_queued_for_deletion():
			tiles.append(node)
	if tiles.size() < 2:
		return
	tiles.sort_custom(func(a: Control, b: Control) -> bool: return a.position.x < b.position.x)
	var best := 0
	for i in tiles.size():
		if (tiles[i].call("middle") as Vector2).distance_to(move[1]) < (tiles[best].call("middle") as Vector2).distance_to(move[1]):
			best = i
	if (tiles[best].call("middle") as Vector2).distance_to(move[1]) > 90.0:
		return
	var right := _what(tiles[best])
	var those: Array = tiles.map(_what)
	var item := str((game.get("_current") as Dictionary).get("correct", ""))
	if Murakkab.is_item(item):             # (a murakkab with a letter twice needs its tile twice)
		for i in range(those.size() - 1, -1, -1):
			if i != best and those.count(those[i]) > 1 and Murakkab.letters(item).count(those[i]) >= those.count(those[i]):
				those.remove_at(i)
				best -= int(i < best)
	_note(s, right, those, s["before"], taught, false, best)
	s["before"].append(right)


func _what(tile: Control) -> String:
	return str(tile.get("item")) if not str(tile.get("item")).is_empty() else "room:%s" % tile.get_meta("form", tile.get_instance_id())
