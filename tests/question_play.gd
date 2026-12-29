extends Control
## The real games of stage 3 on the screen, answered by the four children of question_bots.gd (random, shortcut, partial, expert), from the very first question on. The bot sees the tiles that lie
## there and what is heard; it is never told the right one, and it never asks right_move() while a question is open. (After a question is answered a handle may want to be turned: only then.)
## A game it does not know is not passed over in silence: UNSUPPORTED, and the test fails.
## godot --headless --path . res://tests/question_play.tscn -- --stage3      QP_LEVEL=s3_l27 QP_STEP=mk_check QP_BOT=random QP_TIMES=3 QP_SEED=1

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Bots = preload("res://tests/question_bots.gd")

var game: Control
var brain: Node = Bots.new()
var level := {}
var step := ""
var bot := "random"
var times := 1
var _t := 0.0
var _wait := 0.0
var _rounds := {}            # round -> was its first answer right?
var _failed := 0
var _tried: Array = []       # what was touched in vain in this round


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	level = Curriculum.mission(OS.get_environment("QP_LEVEL")).duplicate(true)
	step = OS.get_environment("QP_STEP")
	bot = OS.get_environment("QP_BOT") if OS.has_environment("QP_BOT") else "random"
	times = int(OS.get_environment("QP_TIMES")) if OS.has_environment("QP_TIMES") else 1
	seed(int(OS.get_environment("QP_SEED")) if OS.has_environment("QP_SEED") else 1)
	Engine.time_scale = 8.0
	_begin()


func _begin() -> void:
	GameFrame.level = Curriculum.mission_index(str(level["id"])) + 1
	MissionSession.start(level, [] as Array[String])
	MissionSession.step = step
	_rounds.clear()
	_t = 0.0
	brain.get("_known").clear()
	for letter: Dictionary in ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary]):
		brain.get("_known")[str(letter["id"])] = randf() < 0.7
	game = Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES[step]))
	game.set("pool_override", Curriculum.mission_letters(level))
	game.set("mission_mode", true)
	game.set("known_only", true)
	game.set("activity_id", step)
	var told: Dictionary = (level.get("set", {}) as Dictionary).get(step, {})
	for key: String in told:
		game.set(key, told[key])
	game.connect("finished", _over)
	add_child(game)


func _over(result: Dictionary) -> void:
	game = null
	var first := _rounds.values().count(true)
	var whole := _rounds.has(1) and _rounds.size() == int(result["rounds"]) and _rounds.size() - first == int(result["mistakes"])
	_failed += int(not whole)
	print("PLAY|%s|%s|%s|%d questions|%d wrong at the first touch|%d stars|%s" % [level["id"], step, bot, result["rounds"], result["mistakes"], MissionScreen.stars_for({"check": result}),
		"every question answered by the bot, from the first on" if whole else "FAIL: the bot answered only %s" % [_rounds.keys()]])
	times -= 1
	if times > 0:
		_begin.call_deferred()
		return
	print("question_play: %d failed" % _failed)
	brain.free()
	get_tree().quit(mini(_failed, 1))


func _process(delta: float) -> void:
	_t += delta
	_wait -= delta
	if _t > 400.0:
		print("FAIL: stands still in round %s of %s" % [game.get("_round") if game else "-", step])
		get_tree().quit(1)
		return
	if game == null or _wait > 0.0 or not game.is_inside_tree():
		return
	_wait = 0.3
	var round_ := int(game.get("_round"))
	if round_ < 1:
		return
	if bool(game.get("_round_locked")):    # (answered: what now wants to be turned or pulled is no question)
		_mechanical()
		return
	if bool(game.get("_busy")):
		if game.get("_shut") == true:      # (mk_open: the word is still closed, no question lies there yet; a touch opens it)
			_mechanical()
		return
	var seen := _look(round_)
	if seen.is_empty():
		_mechanical()                      # (a word that wants to be opened first)
		return
	if seen.has("unsupported"):
		print("UNSUPPORTED|%s|%s: the bot has no eyes for this game" % [level["id"], step])
		get_tree().quit(1)
		return
	var covered: Array = seen["tiles"].filter(func(t: Control) -> bool: return t.has_node("Cover"))
	if not covered.is_empty():             # (what hides a leaf is taken away first: that is free)
		covered[0].emit_signal("pressed")
		return
	if not _rounds.has(round_):
		_tried.clear()
	if seen["kind"] == "read":
		seen["tiles"][0].emit_signal("pressed")
		return
	var lie: Array = (seen["lie"] as Array).filter(func(o: Variant) -> bool: return not _tried.has(o))
	seen["lie"] = lie
	var taken: Variant = brain.call("_takes", bot, seen)
	var before := int(game.get("_mistakes"))
	var tile: Control = seen["tiles"][(seen["all"] as Array).find(taken)]
	_tried.append(taken)
	tile.emit_signal("pressed")
	if not _rounds.has(round_):
		_rounds[round_] = int(game.get("_mistakes")) == before


func _mechanical() -> void:
	if not game.has_method("right_move"):
		return
	var move: Array = game.call("right_move")
	if move[0] == "":
		return
	var at: Vector2 = (game.get("board") as Control).get_global_transform() * (move[1] as Vector2)
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = at
		click.global_position = at
		get_viewport().push_input(click, true)


## What a child sees and hears now, in the words of question_bots.gd; {} when no answers lie there.
func _look(round_: int) -> Dictionary:
	var item := str((game.get("_current") as Dictionary).get("correct", ""))
	var ids := Murakkab.letters(item)
	var tiles: Array = []
	var kind := ""
	if game.get("_things") is Array:
		kind = "pick"
		tiles = game.get("_things")
	elif game.get("kinds") is Array:
		kind = game.get("_asked")[round_ - 1][0]
		tiles = game.get("_tiles")
	elif game.has_method("_asks") and game.get("side") is String:
		kind = "open"
		tiles = game.get("_tiles")
	else:
		return {"unsupported": true}
	tiles = tiles.filter(func(t: Variant) -> bool: return is_instance_valid(t) and not (t as Node).is_queued_for_deletion())
	if tiles.is_empty():
		return {}
	var spot := int(game.call("_asked")) if kind == "open" else int(game.get("_hole")) if kind != "pick" else 0
	var row := ids.duplicate()
	var lie: Array = []
	for i in tiles.size():
		var said := str(tiles[i].get_meta("answer", tiles[i].get("item")))
		match kind:
			"parts", "order", "chunk":
				lie.append(Array(said.split(",")))
			"gap":
				lie.append(int(said))
			"wrong":
				lie.append(int(said))
				row[int(said)] = str(tiles[i].get("item"))
			_:
				lie.append(said)
	if kind == "chunk":                    # (three dark letters: only these are asked)
		ids = ids.slice(spot, spot + 3)
	return {"ids": ids, "kind": kind, "tiles": tiles, "lie": lie, "all": lie.duplicate(), "item": item, "spot": spot, "row": row, "hidden": spot if kind == "missing" else -1,
		"heard": ids if kind in ["whole", "order", "missing", "pick", "open"] else [], "shown": ids if kind in ["parts", "first", "last", "middle", "gap", "twice", "wrong", "missing", "chunk"] else []}
