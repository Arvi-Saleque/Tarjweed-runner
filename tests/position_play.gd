extends Control
## What becomes known of every single letter of the murakkab, when whole levels are played? The real games of stage 3 on the screen, level after level and again and again with one save, answered by a child
## that is told nothing but what lies there and what is heard:
##   expert     knows every letter
##   first_two  knows only the first two letters of every murakkab; the rest it guesses (never one of the two it knows)
##   front      finds the first letter, and always fails in the middle and at the end
##   random     touches anything
## right_move() is asked only when no question is open (a handle, a mirror, a word that wants to be opened, reading aloud); how often is printed. A game without eyes here fails the test.
## godot --headless --path . res://tests/position_play.tscn -- --stage3     PP_LEVELS=26,27 PP_TIMES=3 PP_BOT=expert PP_SEED=1 PP_OUT=<file> PP_SPEED=10 PP_KEEP=1 (goes on with the save that is there) PP_SHOW=2 (the second play slowly, to film it)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")

var bot := "expert"
var game: Control
var _todo: Array = []        # [play, level entry, step]
var _now: Array = []
var _t := 0.0
var _wait := 0.0
var _tried := {}
var _items := {}             # round -> its murakkab
var _turns := 0
var _pushes := 0
var _questions := 0
var _failed := 0
var _lines: Array[String] = []


func env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	bot = env("PP_BOT", "expert")
	seed(int(env("PP_SEED", "1")))
	Engine.time_scale = float(env("PP_SPEED", "10"))
	if not OS.has_environment("PP_KEEP"):
		SaveManager.clear_setting("stage3_positions")
		SaveManager.clear_setting("stage3_revision")
		SaveManager.clear_setting(Mastery.KEY)
		Mastery.forget()
	for play in int(env("PP_TIMES", "1")):
		for number in env("PP_LEVELS", "26").split(","):
			var entry: Dictionary = Curriculum.STAGE3[int(number) - 1]
			for step: String in entry["steps"]:
				if step.begins_with("mk_") and not _is_pick(step) and step not in ["mk_memories", "mk_install", "mk_teach", "mk_hands", "mk_differ"]:
					_todo.append([play + 1, entry, step])
	_begin.call_deferred()


func _is_pick(step: String) -> bool:
	return FileAccess.get_file_as_string(MissionScreen.ACTIVITIES[step]).begins_with("extends \"res://scripts/learning/isles/mk_pick.gd\"")


func _begin() -> void:
	if _todo.is_empty():
		_end()
		return
	_now = _todo.pop_front()
	if OS.has_environment("PP_SHOW"):
		if _now[0] == int(env("PP_SHOW", "2")) and Engine.time_scale > 1.0:
			print("SHOW|frame %d" % Engine.get_frames_drawn())
			Engine.time_scale = 1.0
	var level: Dictionary = _now[1].duplicate(true)
	var step: String = _now[2]
	GameFrame.level = Curriculum.STAGE3.find(_now[1]) + 1
	MissionSession.start(level, [] as Array[String])
	MissionSession.step = step
	_t = 0.0
	_tried.clear()
	_items.clear()
	_questions = 0
	game = Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES[step]))
	game.set("pool_override", Curriculum.mission_letters(level))
	game.set("mission_mode", true)
	game.set("known_only", true)
	game.set("activity_id", step)
	for key: String in level["set"].get(step, {}):
		game.set(key, level["set"][step][key])
	game.set("frame_title", str(level["title"]))
	var steps: Array[String] = []
	steps.assign(level["steps"])
	game.set("frame_steps", steps)
	game.set("frame_step", step)
	game.connect("finished", _over)
	add_child(game)


func _over(result: Dictionary) -> void:
	game = null
	_lines.append("STEP|%s|%d|%s|%s|%.1f s|%d touches|%s mistakes|%s hints|%s rounds|%s" % [bot, _now[0], _now[1]["id"], _now[2], _t, _questions, result.get("mistakes"), result.get("hints"), result.get("rounds"), " ".join(_items.values())])
	if _todo.is_empty() or _todo[0][0] != _now[0]:
		_keep(_now[0])
	_begin.call_deferred()


## Every letter of every murakkab of these levels, as it is kept now.
func _keep(play: int) -> void:
	for number in env("PP_LEVELS", "26").split(","):
		for id: String in Curriculum.STAGE3[int(number) - 1]["new"]:
			for spot in Murakkab.letters(id).size():
				_lines.append("POS|%s|%d|%s|%d|%s|%s|%s" % [bot, play, id, spot + 1, Positions.state(id, spot), "firm" if Positions.firm(id, spot) else "-", "".join(Positions.of(id, spot).map(func(n: int) -> String: return str(n)))])


func _end() -> void:
	_lines.append("position_play %s %s: %d failed, %d touches on handles and the like" % [bot, env("PP_LEVELS", "26"), _failed, _pushes])
	if OS.has_environment("PP_OUT"):
		var f := FileAccess.open(OS.get_environment("PP_OUT"), FileAccess.WRITE)
		f.store_string("\n".join(_lines) + "\n")
		print(_lines[-1])
	else:
		print("\n".join(_lines))
	get_tree().quit(mini(_failed, 1))


func _process(delta: float) -> void:
	_t += delta
	_wait -= delta
	if game == null or _wait > 0.0 or not game.is_inside_tree():
		return
	if _t > 900.0:
		_failed += 1
		_lines.append("FAIL|stands still|%s|%s|round %s" % [_now[1]["id"], _now[2], game.get("_round")])
		game.queue_free()
		game = null
		_begin.call_deferred()
		return
	_wait = 0.4 if Engine.time_scale > 1.0 else 1.3
	if int(game.get("_round")) < 1:
		return
	_items[int(game.get("_round"))] = Murakkab.text(str((game.get("_current") as Dictionary).get("correct", "")))
	if _closed():
		_push()
		return
	var seen := _look()
	if seen.is_empty():
		_push()
		return
	if float(game.get("_clock")) - float(game.get("_round_started")) < 0.5:      # (it looks first: a touch at once would count for nothing)
		_wait = 0.1
		return
	_touch(seen)


## No question is open: it was answered, something moves, or something wants to be turned, chosen or opened that has no right and wrong.
func _closed() -> bool:
	if bool(game.get("_busy")) or bool(game.get("_round_locked")) or is_instance_valid(game.get("crank_handle")):
		return true
	return game.get("_choosing") == true or game.get("_solving") == true or game.get("_coupling") == true or (game.get("_choice") is Array and not (game.get("_choice") as Array).is_empty())


func _push() -> void:
	var move: Array = game.call("right_move")
	if move[0] == "":
		return
	_pushes += 1
	var at: Vector2 = (game.get("board") as Control).get_global_transform() * (move[1] as Vector2)
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = at
		click.global_position = at
		get_viewport().push_input(click, true)


func _alive(list: Variant) -> Array:
	return (list as Array).filter(func(t: Variant) -> bool: return is_instance_valid(t) and not (t as Node).is_queued_for_deletion()) if list is Array else []


## What lies there: {kind, tiles, says (one thing for every tile), item, spot}. "letter": which one stands at `spot`? {} when nothing is asked (meeting, reading aloud).
func _look() -> Dictionary:
	var item := str((game.get("_current") as Dictionary).get("correct", ""))
	var ids := Murakkab.letters(item)
	var out := {"kind": "letter", "tiles": [], "says": [], "item": item, "ids": ids, "spot": 0}
	if game.get("kinds") is Array:
		var kind: String = game.get("_asked")[int(game.get("_round")) - 1][0]
		out["kind"] = kind if kind not in ["first", "last", "middle", "missing"] else "letter"
		if kind == "read":
			return {}
		out["tiles"] = _alive(game.get("_tiles"))
		out["says"] = out["tiles"].map(func(t: Control) -> String: return str(t.get_meta("answer")))
		out["spot"] = int(game.get("_hole"))
		out["from"] = int(game.get("_hole"))      # (chunk: seen, those letters are dark)
		if kind == "wrong":
			out["faces"] = out["tiles"].map(func(t: Control) -> String: return t.get("item"))
	elif game.get("_ring") is Array:           # discs: each is turned until it shows what one wants, then all are tried
		out["kind"] = "discs"
		out["tiles"] = _alive(game.get("_discs"))
	elif game.get("_glass") != null:           # the glass: a letter is named, where is it?
		out["kind"] = "where"
		out["spot"] = int(game.get("_asked")[int(game.get("_round")) - 1][1])
	elif game.get("_pegs") is Array:
		var second := int(game.get("_from")) >= 0
		out["tiles"] = _alive(game.get("_pegs")).slice(3 if second else 0, 6 if second else 3)
		out["spot"] = ids.size() - 1 if second else 0
	elif game.get("_chips") is Array:
		out["tiles"] = _alive(game.get("_chips"))
		var covered: Array = out["tiles"].filter(func(t: Control) -> bool: return t.has_node("Cover"))
		if not covered.is_empty():
			return {}
		out["spot"] = int(game.get("_next"))
	elif game.get("_found") is bool and game.get("_row") is Array:
		if game.get("_found"):
			out["tiles"] = _alive(game.get("_tiles"))
			out["spot"] = int(game.get("_wrong"))
		else:
			out["kind"] = "wrong"
			out["tiles"] = _alive(game.get("_row"))
			out["faces"] = out["tiles"].map(func(t: Control) -> String: return t.get("item"))
			out["says"] = range(ids.size()).map(func(i: int) -> String: return str(i))
	elif game.get("_strips") is Array:
		out["tiles"] = _alive(game.get("_tiles"))
		out["spot"] = int(game.get("_hole")) if int(game.get("_hole")) >= 0 else int(game.call("_from", game.get("_group"))) + int(game.get("_next"))
	elif game.has_method("_asks"):
		out["tiles"] = _alive(game.get("_tiles"))
		out["spot"] = int(game.call("_asked"))
	elif game.get("lights") is String:
		out["tiles"] = _alive(game.get("_tiles"))
		out["spot"] = int(game.get("_next"))
	elif game.get("_want") is String or game.get("_keys") is Array:
		return {}                              # (meeting a murakkab; reading aloud: nobody is asked)
	else:
		_failed += 1
		_lines.append("UNSUPPORTED|%s" % _now[2])
		return {}
	if out["kind"] == "letter" and int(out["spot"]) >= ids.size():
		return {}                              # (all letters are in their places: the wagons come next)
	if (out["says"] as Array).is_empty():
		out["says"] = out["tiles"].map(func(t: Control) -> String: return str(t.get("item")))
	return out


## Does this child know the letter at that place?
func _knows(spot: int) -> bool:
	return bot == "expert" or bot == "first_two" and spot < 2 or bot == "front" and spot == 0


func _base(letter: String) -> String:
	return ListenManager.base_id(letter)


func _touch(seen: Dictionary) -> void:
	var ids: Array = seen["ids"]
	var spot: int = seen["spot"]
	var tiles: Array = seen["tiles"]
	var says: Array = seen["says"]
	var key := "%s %s %d %s" % [game.get("_round"), seen["kind"], spot, game.get("_hole")]
	var gone: Array = _tried.get(key, [])
	_questions += 1
	if seen["kind"] == "where":
		var to := spot if _knows(spot) or gone.size() > 6 else [0, 1].filter(func(i: int) -> bool: return i != spot or bot != "front").pick_random() as int
		if bot == "random":
			to = randi() % ids.size()
		_tried[key] = gone + [to]
		(game.get("_word") as Control).emit_signal("touched", to)
		return
	if seen["kind"] == "discs":
		for i in tiles.size():
			var turned := int(_tried.get("%s disc %d" % [game.get("_round"), i], 0))
			if (_knows(i) and str(game.call("_shown", i)) != ids[i]) or (not _knows(i) and turned < 1 + randi() % 3):
				_tried["%s disc %d" % [game.get("_round"), i]] = turned + 1
				tiles[i].emit_signal("pressed")
				return
		_tried = {}
		(game.get("_go") as Control).emit_signal("pressed")
		return
	var left := range(tiles.size()).filter(func(i: int) -> bool: return not gone.has(says[i]))
	if left.is_empty():
		return
	var good := left.filter(func(i: int) -> bool: return _true_for_it(seen, i))
	var take: int = (good if not good.is_empty() else left).pick_random()
	_tried[key] = gone + [says[take]]          # (what was in vain is not touched again)
	if game.get("_pegs") is Array:
		game.call("_touch", (game.get("_pegs") as Array).find(tiles[take]))
		return
	tiles[take].emit_signal("pressed")


## Could this answer be right, for all that this child knows?
func _true_for_it(seen: Dictionary, i: int) -> bool:
	var ids: Array = seen["ids"]
	var said := str(seen["says"][i])
	var spot: int = seen["spot"]
	match str(seen["kind"]):
		"letter":
			if _knows(spot):
				return _base(said) == _base(ids[spot])
			if bot == "front":
				return _base(said) != _base(ids[spot])
			return bot == "random" or not range(2).any(func(k: int) -> bool: return _base(ids[k]) == _base(said))
		"whole", "parts", "order":
			var row: Array = Murakkab.letters(said) if Murakkab.is_item(said) else Array(said.split(","))
			if bot == "front":
				return row != ids
			return row.size() == ids.size() and range(ids.size()).all(func(k: int) -> bool: return not _knows(k) or _base(row[k]) == _base(ids[k])) if bot == "expert" else range(mini(row.size(), 2)).all(func(k: int) -> bool: return not _knows(k) or _base(row[k]) == _base(ids[k]))
		"chunk":
			var part: Array = Array(said.split(","))
			var from: int = seen.get("from", 0)
			if bot == "front":
				return part != ids.slice(from, from + part.size())
			return range(part.size()).all(func(k: int) -> bool: return not _knows(from + k) or _base(part[k]) == _base(ids[from + k]))
		"gap":
			var gaps := Murakkab.gaps(seen["item"])
			return bot != "expert" or (gaps.has(int(said)) if not gaps.is_empty() else int(said) == ids.size() - 1)
		"twice":
			return bot != "expert" or ids.count(said) > 1
		"wrong":
			return not _knows(int(said)) or seen["faces"][i] != ids[int(said)] if bot != "front" else seen["faces"][i] == ids[int(said)]
	return true
