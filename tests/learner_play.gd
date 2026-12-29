extends Node
## Ten kinds of children take the real check of a level, in the real screen of the level: the check, what comes after its mistakes, the stars. Afterwards what the game has written down is compared with what
## the child really did. It gets the question (what is shown, what is heard) and the answers that lie there; which one is right it works out itself, right_move() is never asked for a question.
##   expert, random, partial (70 % of the letters), shortcut (first name heard, the row most like the others), first_two (two letters of a murakkab)
##   hinter    knows nothing and waits until Doel points (only where she may: practice)
##   wrong     always takes a wrong one
##   recover   wrong in the first LP_SICK plays, then it has learned it
##   eye       knows by the eye, not by the ear           ear   the other way round
##   film      wrong in the questions LP_WRONG ("2,4") of the first play, right after that (to look at)
## godot --headless --path . res://tests/learner_play.tscn -- --stage2 --stage3    LP_LEVEL=s3_l26 LP_STEP=mk_check LP_BOT=wrong LP_PLAYS=3 LP_SEED=1 LP_SPEED=8 LP_OUT=<file> LP_DAYS=1 (every play on another day)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Bot = preload("res://tests/stage1_bot.gd")

var bot := "expert"
var level := ""
var step := ""
var plays := 1
var screen: Control
var hand: Node                          # (borrowed: its taps and its ring)
var _play := 1
var _t := 0.0
var _wait := 1.0
var _known := {}
var _tried := {}
var _first := {}                        # question -> [skill it shows, item, right at the first touch, helped]
var _over_at := -1.0
var _failed := 0
var _lines: Array[String] = []
var _before := {}
var _firsts := 0
var _missed_once := {}                  # what went wrong in an earlier play (for the words of the film)
var _words: Label


func env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func say(line: String) -> void:
	_lines.append(line)
	if not OS.has_environment("LP_OUT") or line.begins_with("FAIL"):
		print(line)


func check(ok: bool, what: String) -> void:
	_failed += int(not ok)
	say(("PASS|" if ok else "FAIL|") + what)


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	process_mode = Node.PROCESS_MODE_ALWAYS
	bot = env("LP_BOT", "expert")
	level = env("LP_LEVEL", "s3_l26")
	step = env("LP_STEP", "mk_check")
	plays = int(env("LP_PLAYS", "1"))
	seed(int(env("LP_SEED", "1")))
	Engine.time_scale = float(env("LP_SPEED", "8"))
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	for letter: Dictionary in ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary]):
		_known[str(letter["id"])] = randf() < 0.7
	for entry: Dictionary in Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3:
		if str(entry["id"]) == level:
			break
		Journey.complete(entry, 3)
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	_open.call_deferred()


## In a film (LP_CAPTION=1) a line at the foot says what is being done and what was written down.
func _caption(text: String) -> void:
	if not OS.has_environment("LP_CAPTION"):
		return
	if _words == null:
		var layer := CanvasLayer.new()
		layer.layer = 130
		add_child(layer)
		_words = Label.new()
		_words.add_theme_font_override("font", preload("res://fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf"))
		_words.add_theme_font_size_override("font_size", 40)
		_words.add_theme_color_override("font_color", Color.WHITE)
		var back := StyleBoxFlat.new()
		back.bg_color = Color(0.05, 0.12, 0.2, 0.86)
		back.set_content_margin_all(5)
		_words.add_theme_stylebox_override("normal", back)
		_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		layer.add_child(_words)
	_words.text = text
	_words.size = Vector2.ZERO
	_words.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE)


func _what(seen: Dictionary) -> String:
	if level.begins_with("s1_"):
		return str(seen["item"])
	return "%s %s %s" % [seen["item"], "place" if seen["skill"] == "place" else seen["kind"], seen.get("spot", "")]


func _open() -> void:
	MissionSession.clear()
	_t = 0.0
	_over_at = -1.0
	_tried.clear()
	_first.clear()
	Mastery.day_offset = (_play - 1) if OS.has_environment("LP_DAYS") else 0
	_before = JSON.parse_string(JSON.stringify(Mastery.all_records()))
	Journey.keep_place(level, step, {})
	_caption("প্রথমবার খেলা: ইচ্ছা করে কয়েকটা ভুল করা হবে" if _play == 1 else "আবার খেলা: ভুলগুলো কি এবার নিজে পারে?")
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Curriculum.mission(level).duplicate(true))
	get_tree().root.add_child(screen)


func _process(delta: float) -> void:
	_t += delta
	_wait -= delta
	if OS.has_environment("LP_PICS") and int(_t / 1.5) != int((_t - delta) / 1.5):
		_picture()
	if not is_instance_valid(screen) or not screen.is_inside_tree() or _wait > 0.0:
		return
	_wait = 0.4 if Engine.time_scale > 1.0 else 1.5
	if _t > 700.0:
		check(false, "%s %s goes on (stands still at %s)" % [level, bot, MissionSession.step])
		_end()
		return
	var game: Variant = screen.get("_activity")
	if MissionSession.step not in [step, "look_again", "celebrate", "mk_exam_2", "mk_exam_3", "mk_exam_4", "mk_key_frame", "mk_key_gems", "mk_key_shaft"]:      # (what lies between the check and the stars is not wanted here)
		if is_instance_valid(game):
			(game as Node).queue_free()
			screen.set("_activity", null)
		screen.call("_show_step", "celebrate")
		return
	if is_instance_valid(game) and (game as Node).is_inside_tree() and not (game as Node).is_queued_for_deletion():
		_over_at = -1.0
		_act(game)
		return
	if MissionSession.step == "celebrate":
		var page: Variant = screen.get("_lesson")
		if is_instance_valid(page) and (page as Node).is_inside_tree() and not (page as Node).is_queued_for_deletion():
			_caption("যাচাইয়ের পরে: যে দুটো গুলিয়েছিল, পাশাপাশি দেখা আর শোনা")
			_shoot("3_shodhrano", 3.0)
			if Engine.time_scale > 1.0 or _tried.get("page", 0) >= 4:      # (it looks and listens for a while)
				_tried["page"] = 0
				hand.call("_tap_control", page.get("go_button"))
			_tried["page"] = int(_tried.get("page", 0)) + 1
			return
		if _over_at < 0.0:
			_over_at = _t
			_caption("তারা: যাচাইয়ের প্রথম ছোঁয়া থেকে। \"ভুল থেকে শিখি\" তারা বদলায় না")
		elif _t - _over_at > (5.0 if Engine.time_scale == 1.0 else 2.0):
			_judge()
		return
	var go := screen.find_child("Go", true, false) as Button
	if go and go.is_visible_in_tree():
		hand.call("_tap_control", go)


# What lies there ---------------------------------------------------------------------------------------------------------

## {kind, item, controls, says, right (what is right, reckoned here), ear, skill}: {} when nothing is asked.
func _look(game: Control) -> Dictionary:
	var out := {"controls": [], "says": []}
	var file: String = (game.get_script() as Script).resource_path.get_file().get_basename()
	if game.get("_kind_now") is String:            # stage 1
		if bool(game.get("_round_locked")) or bool(game.call("_waiting_for_sound")) or float(game.get("_clock")) - float(game.get("_sound_at")) < 0.8:
			return {}
		out.merge({"kind": game.get("_kind_now"), "item": str(game.get("_current")["correct"]), "controls": game.get("_items"), "says": game.get("_item_ids")}, true)
		out["right"] = out["item"]
		out["skill"] = "audio" if out["kind"] == "listen" else "visual"
	elif game.get("_marks") is Array:              # the lanterns of 1.21
		if not (game.get("_current") as Dictionary).has("correct") and game.get("_part") != "meet":
			return {}
		if (game.get("_marks") as Array).any(func(one: Dictionary) -> bool: return one["busy"]):
			return {}
		if game.get("_part") == "meet":
			_caption("যাচাইয়ের পরে: ভুল হওয়া হরফগুলো আবার দেখা আর শোনা")
			_shoot("3_shodhrano", 2.0)
			for one: Dictionary in game.get("_marks"):
				if not one["heard"]:
					hand.call("_tap_control", one["button"])
					break
			return {}
		if bool(game.get("_round_locked")) or bool(game.call("_too_early")):
			return {}
		out.merge({"kind": str(game.call("_kind")) if game.has_method("_kind") else "hear", "item": str(game.get("_current")["correct"])})
		for one: Dictionary in game.get("_marks"):
			out["controls"].append(one["button"])
			out["says"].append(str(one["id"]))
		out["right"] = out["item"]
		out["skill"] = "audio" if out["kind"] == "hear" else "visual"
	elif game.get("_asked") is Array and game.get("_tiles") is Array and int(game.get("_round")) > 0:
		if bool(game.get("_busy")) or bool(game.get("_round_locked")):
			return {}
		var ask: Array = game.get("_asked")[int(game.get("_round")) - 1]
		out.merge({"kind": ask[0], "item": ask[1], "controls": (game.get("_tiles") as Array).filter(func(t: Variant) -> bool: return is_instance_valid(t) and not (t as Node).is_queued_for_deletion())}, true)
		if file.begins_with("shape"):
			var item: String = ask[1]
			out["says"] = out["controls"].map(func(t: Control) -> String: return str(t.get("item")) if not str(t.get("item")).is_empty() else ListenManager.form_item(ListenManager.base_id(item), str(t.get_meta("form"))))
			out["right"] = item
			out["skill"] = {"who": "audio", "where": "place", "room": "context"}[ask[0]]
		else:
			if ask[0] in ["show", "read"]:
				return {"push": true}
			var ids := Murakkab.letters(ask[1])
			var spot := int(game.get("_hole"))
			out["spot"] = spot
			out["says"] = out["controls"].map(func(t: Control) -> String: return str(t.get_meta("answer")))
			match str(ask[0]):
				"whole": out["right"] = ask[1]
				"parts", "order": out["right"] = ",".join(ids)
				"chunk": out["right"] = ",".join(ids.slice(spot, spot + 3))
				"gap": out["right"] = str((Murakkab.gaps(ask[1]) + [ids.size() - 1])[0])
				"wrong": out["right"] = str(range(ids.size()).filter(func(i: int) -> bool: return out["controls"][i].get("item") != ids[i])[0])
				"twice": out["right"] = ids.filter(func(one: String) -> bool: return ids.count(one) > 1)[0]
				_: out["right"] = ids[spot]
			out["skill"] = {"whole": "audio", "order": "sequence", "parts": "sequence", "chunk": "sequence", "missing": "place", "gap": "joining", "wrong": "error", "twice": "visual"}.get(ask[0], "place")
			out["ear"] = ask[0] in ["whole", "order", "missing"]
	else:
		return {"push": true}
	if not out.has("ear"):
		out["ear"] = out["skill"] == "audio"
	return out


func _base(id: String) -> String:
	return ListenManager.base_id(id)


func _may_be(seen: Dictionary, said: String, number: int) -> bool:
	var good := said == str(seen["right"])
	match bot:
		"expert": return good
		"wrong": return not good
		"recover": return good if _play > int(env("LP_SICK", "2")) else not good
		"eye": return good if not seen["ear"] else true
		"ear": return good if seen["ear"] else true
		"film": return not good if _play == 1 and str(number) in env("LP_WRONG", "2,4").split(",") else good
		"partial":
			var asked := str(seen["item"])
			return good or not (bool(_known.get(_base(asked), true)) or bool(_known.get(_base(said), true))) if not Murakkab.is_item(asked) else (good or randf() < 0.3)
		"first_two", "shortcut":
			if not Murakkab.is_item(str(seen["item"])):
				return good if bot == "first_two" else true
			var ids := Murakkab.letters(seen["item"])
			var many := 2 if bot == "first_two" else 1
			if seen["kind"] in ["whole", "order", "parts"]:
				var row: Array = Murakkab.letters(said) if Murakkab.is_item(said) else Array(said.split(","))
				return row.slice(0, many).map(_base) == ids.slice(0, many).map(_base)
			if seen["skill"] == "place":
				return good if int(seen["spot"]) < many else not ids.slice(0, many).map(_base).has(_base(said))
	return true


func _act(game: Control) -> void:
	var mend: bool = (game.get_script() as Script).resource_path.contains("mend") or (game.get_script() as Script).resource_path.ends_with("look_again.gd")
	if game.get("_round_locked") == true and game.get("_part") != "meet" or game.get("_choosing") == true or is_instance_valid(game.get("crank_handle")):
		if game.has_method("right_move") and (game.get("_choosing") != null or game.get("crank_handle") != null):      # (answered: a stone wants to be laid, a handle turned; no question is open)
			hand.call("play", "", game)
		return
	if game.get("_asked") is Array and game.get("board") != null and float(game.get("_clock")) - float(game.get("_round_started")) < 0.6:      # (it looks first)
		return
	var seen := _look(game)
	if seen.has("push"):                           # (a page to look at, or to read aloud: a button, no question)
		if game.get("errors") is Array:
			_caption("ভুল থেকে শিখি: ঠিকটা দেখানো হচ্ছে (এর জন্য কিছু পাওয়া যায় না)")
		if Engine.time_scale == 1.0 and game.find_child("Go", true, false) and _tried.get("look", 0) < 2:      # (it looks for a while)
			_tried["look"] = int(_tried.get("look", 0)) + 1
			return
		_tried["look"] = 0
		if game.get("errors") is Array and game.find_child("Go", true, false):
			_shoot("3_shodhrano", 0.0)
		if game.has_method("right_move"):
			hand.call("play", "", game)
		return
	if seen.is_empty() or (seen["controls"] as Array).is_empty():
		return
	var key := "%d %d %s" % [game.get_instance_id(), int(game.get("_round")), seen["item"]]
	if bot == "hinter" and not game.get("assessment") and not game.get("_round_hinted"):
		game.call("_give_hint")                    # (as when the child touches "show me")
		return
	if game.get("_round_missed") == false:       # (a new question, even when it is one that comes back)
		_tried.erase(key)
	var gone: Array = _tried.get(key, [])
	var number := int(game.get("_round"))
	var says: Array = seen["says"]
	var left := range(says.size()).filter(func(i: int) -> bool: return not gone.has(says[i]))
	if left.is_empty():
		return
	var fit := left.filter(func(i: int) -> bool: return _may_be(seen, says[i], number if not mend else -1))
	if bot == "hinter" and game.get("_round_hinted"):
		fit = left.filter(func(i: int) -> bool: return says[i] == str(seen["right"]))
	var take: int = (fit if not fit.is_empty() else left).pick_random()
	_tried[key] = gone + [says[take]]
	var helped: bool = game.get("_round_hinted") == true
	if OS.has_environment("LP_CAPTION") and gone.is_empty() and not _tried.has(key + " told"):
		_tried[key + " told"] = true
		var bad: bool = not mend and says[take] != str(seen["right"])
		var back: bool = not mend and _missed_once.has(_what(seen))
		if mend:
			_caption("ভুল থেকে শিখি: অন্যভাবে আবার প্রশ্ন। ঠিক হলেও \"সাহায্যে পেরেছে\" লেখা হবে")
		elif bad:
			_caption("এবার ইচ্ছা করে ভুল উত্তর")
			_shoot("1_age", 1.2)
		elif back:
			_caption("আগের ভুলটা আবার এসেছে")
		else:
			_caption("")
		if bad or back or mend:
			_wait = 2.2
			_tried.erase(key)
			return
	if game.get("_kind_now") is String:
		hand.call("_show_finger", ((seen["controls"][take] as Control).get_global_rect() as Rect2).get_center())
		game.call("_on_item_pressed", take)
	else:
		hand.call("_tap_control", seen["controls"][take])
	_wait = 0.6 if Engine.time_scale > 1.0 else 2.6
	if is_instance_valid(game) and game.get("_round_missed") != true and game.get("_round_locked") != true:      # (too early: the game has not taken it for an answer)
		_tried[key] = gone
		return
	if gone.is_empty():
		_firsts += int(number == 1)
		_first[key + (" again" if _first.has(key) else "")] = {"skill": seen["skill"], "ear": seen["ear"], "item": seen["item"], "right": says[take] == str(seen["right"]), "helped": mend or helped, "mend": mend, "kind": seen["kind"], "spot": seen.get("spot", -1)}
		if not mend:
			var good: bool = says[take] == str(seen["right"])
			if not good:
				_missed_once[_what(seen)] = true
				_shoot("2_vul", 0.5)
				_caption("খাতায় লেখা হলো: নিজে পারেনি। তারা থেকেও একটা প্রশ্ন গেল")
			elif _missed_once.has(_what(seen)):
				if _play > 1:
					_shoot("4_nije", 0.5)
				_caption("এবার নিজে পেরেছে: খাতায় লেখা হলো \"নিজে পেরেছে\", আগের ভুলও থাকল")
		say("ASK|%s|%s|play %d|%s|%s|%s%s|taken %s|%s%s" % [level, bot, _play, "mend" if mend else "check", seen["kind"], seen["item"], " " + str(seen["spot"]) if seen.has("spot") else "", says[take], "right" if says[take] == str(seen["right"]) else "wrong", " (first question)" if number == 1 else ""])


# What was written down ------------------------------------------------------------------------------------------------------

func _num(rec: Variant, key: String) -> int:
	return int((rec as Dictionary).get(key, 0)) if rec is Dictionary else 0


## The four steps of a mistake, one picture of each (LP_SHOTS=<folder>).
var _shot := {}


func _shoot(name_: String, after: float) -> void:
	if not OS.has_environment("LP_SHOTS") or _shot.has(name_):
		return
	_shot[name_] = true
	if after > 0.0:
		await get_tree().create_timer(after).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("LP_SHOTS").path_join("%s_%s.jpg" % [level, name_]), 0.86)


func _picture() -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("LP_PICS").path_join("%s_%d_%04d.jpg" % [level, _play, int(_t)]), 0.85)


## The books are compared with what the child did.
func _judge() -> void:
	var now := Mastery.all_records()
	var want := {}                          # item -> [ar aw vr vw alone]
	var kinds := {}
	for one: Dictionary in _first.values():
		if one["helped"]:
			continue
		var w: Dictionary = want.get(one["item"], {"ar": 0, "aw": 0, "vr": 0, "vw": 0, "ic": 0})
		w[("a" if one["ear"] else "v") + ("r" if one["right"] else "w")] += 1
		w["ic"] += int(one["right"])
		want[one["item"]] = w
		var k := "%s %s" % [one["item"], one["skill"]]
		kinds[k] = [int((kinds.get(k, [0, 0]) as Array)[0]) + int(one["right"]), int((kinds.get(k, [0, 0]) as Array)[1]) + int(not one["right"])]
	var alone := 0
	for item: String in now:
		var was: Variant = _before.get(item, {})
		var w: Dictionary = want.get(item, {"ar": 0, "aw": 0, "vr": 0, "vw": 0, "ic": 0})
		var fine := true
		for key: String in w:
			fine = fine and _num(now[item], key) - _num(was, key) == int(w[key])
		if not fine:
			check(false, "%s %s play %d: %s was answered %s, written down is %s" % [level, bot, _play, item, w, ["ar", "aw", "vr", "vw", "ic"].map(func(k: String) -> int: return _num(now[item], k) - _num(was, k))])
		alone += _num(now[item], "ic") - _num(was, "ic")
	var graded := _first.values().filter(func(one: Dictionary) -> bool: return not one["mend"])
	check(true, "%s %s play %d: %d questions, each written down once, in its own column, the first one too" % [level, bot, _play, graded.size()])
	for k: String in kinds:
		var item := k.get_slice(" ", 0)
		var kind := k.get_slice(" ", 1)
		var had: Variant = (_before.get(item, {}) as Dictionary).get("sk", {}) if _before.get(item, {}) is Dictionary else {}
		var had_: Array = (had as Dictionary).get(kind, [0, 0]) if had is Dictionary else [0, 0]
		var is_ := Mastery.by_kind(item, kind)
		if OS.has_environment("LP_OLD"):
			continue
		check(is_.x - int(had_[0]) == int(kinds[k][0]) and is_.y - int(had_[1]) == int(kinds[k][1]), "%s %s play %d: %s as \"%s\"" % [level, bot, _play, item, kind])
	if bot == "hinter":
		check(alone == 0, "%s hinter: nothing counts as found alone" % level)
	var check_: Dictionary = MissionSession.results.get("check", {})
	var states := {}
	for item: String in _first.values().map(func(one: Dictionary) -> String: return one["item"]):
		var st := Mastery.state(item)
		states[st] = int(states.get(st, 0)) + 1
	say("PLAY|%s|%s|%d|%d questions|%d wrong at the first touch|%d stars|mend %s|helped %d|states %s|%.0f s" % [level, bot, _play, graded.size(), graded.filter(func(one: Dictionary) -> bool: return not one["right"]).size(), Journey.stars(level) if check_.is_empty() else MissionScreen.stars_for(MissionSession.results), MissionSession.results.get("mend", {}).get("right", "-"), int(check_.get("helped", 0)), JSON.stringify(states), _t])
	_play += 1
	screen.queue_free()
	screen = null
	if _play > plays:
		_end()
		return
	_open.call_deferred()


func _end() -> void:
	set_process(false)
	Mastery.day_offset = 0
	say("learner_play %s %s: %d failed" % [level, bot, _failed])
	if OS.has_environment("LP_OUT"):
		var f := FileAccess.open(OS.get_environment("LP_OUT"), FileAccess.WRITE)
		f.store_string("\n".join(_lines) + "\n")
		print(_lines[-1])
	get_tree().quit(mini(_failed, 1))
