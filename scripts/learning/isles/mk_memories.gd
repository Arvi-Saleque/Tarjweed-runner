extends "res://scripts/learning/isles/mk_game.gd"
## সাতটি স্মৃতি (3.29) - on a wall hang seven medallions, one of every island. The child touches them in the order it likes: each opens a game it knows from there, with two murakkab of that island,
## and then its medallion shines. What shines is kept: whoever leaves comes back to it. (Only one island is loaded at a time.)

const InventIsle = preload("res://scripts/learning/isles/invent_isle.gd")
const Revision = preload("res://scripts/learning/isles/revision.gd")
const KEY := "stage3_memories"
## What was asked and missed so far, kept with them: whoever comes back goes on counting where it was.
const SUM_KEY := "stage3_memories_sum"
const PICTURES: Array[Texture2D] = [preload("res://assets/premium/ui/play/T_Memo1.webp"), preload("res://assets/premium/ui/play/T_Memo2.webp"), preload("res://assets/premium/ui/play/T_Memo3.webp"), preload("res://assets/premium/ui/play/T_Memo4.webp"), preload("res://assets/premium/ui/play/T_Memo5.webp"), preload("res://assets/premium/ui/play/T_Memo6.webp"), preload("res://assets/premium/ui/play/T_Memo7.webp")]
## The game of each medallion: [island, script, rows it asks from [page, first, last], what else is told to it, letters at least and at most].
const GAMES := [
	["coral", "mk_bridge", [15, 1, 4], {}, 2, 2],
	["bamboo", "mk_leaves", [15, 5, 10], {"more": false}, 2, 2],
	["falls", "mk_order", [16, 1, 8], {}, 3, 3],
	["gears", "mk_fault", [17, 1, 4], {"at": "giant"}, 4, 4],
	["sails", "mk_hoist", [17, 5, 8], {}, 4, 4],
	["glow", "mk_lake", [18, 1, 4], {}, 5, 5],
	["cloud", "mk_haul", [18, 5, 7], {}, 6, 7],
]
var _medals: Array[Tile] = []
var _game: Control
var _at := -1
var _sum := {"mistakes": 0, "hints": 0, "slips": 0, "rounds": 0, "helped": 0, "missed": [], "mixed": []}
var _ended := false


func _ready() -> void:
	game_title = "সাতটি স্মৃতি"
	at = "wall"
	clean_board = true
	super._ready()
	rounds_total = 1


static func kept() -> Array:
	var list: Variant = SaveManager.get_setting(KEY, [])
	return (list as Array).map(func(n: Variant) -> int: return int(n)) if list is Array else []


func _build_scene() -> void:
	TownArea.next_state = {"memories": kept(), "memories_all": 0, "key": 0, "steps": 0, "alive": 0}
	super._build_scene()


func _start_round(_question: Dictionary) -> void:
	_busy = false
	if kept().size() >= 7:
		if not preload("res://scripts/learning/journey.gd").is_passed("s3_l29"):      # (all shone, and one was called away before the end: nothing is asked twice)
			_hang()
			_round_locked = true
			_round_done.call_deferred()
			return
		SaveManager.set_setting(KEY, [])      # (played again after it was finished: from the beginning)
		SaveManager.set_setting(SUM_KEY, {})
	_sum.merge(SaveManager.get_setting(SUM_KEY, {}) as Dictionary, true)
	task("একটা স্মৃতি ছোঁও")
	_hang()
	_doel.call("say", "mk_memories" if kept().is_empty() else "mk_memories_more", "", 3.4)


## The medallions, where they hang on the wall.
func _hang() -> void:
	clear(_medals)
	var done := kept()
	for k in 7:
		var on: Vector3 = InventIsle.WALL + (InventIsle.memo_at(k) * 0.74).rotated(Vector3.UP, InventIsle.WALL_TURN)
		var medal := Tile.new().setup(PICTURES[k], Vector2(164, 164))
		medal.put(board.get_transform().affine_inverse() * (stage.camera.unproject_position(on) as Vector2))
		medal.modulate = Color.WHITE if done.has(k + 1) else Color(0.92, 0.80, 0.62)
		medal.set_meta("k", k)
		medal.pressed.connect(_enter.bind(k))
		board.add_child(medal)
		_medals.append(medal)
		if not done.has(k + 1):              # (on a narrow screen they come close: what waits lies on top)
			medal.set_meta("waits", true)
	for medal in _medals:
		if not medal.has_meta("waits"):
			medal.add_child(Kit.pic("star", Vector2(48, 48), Vector2(118, -4)))
			medal.gui_input.connect(func(_event: InputEvent) -> void: _waiting_up.call_deferred())
	_waiting_up()


## What is touched comes to the front; a medallion that shines already must not stay there, over the middle of one that still waits.
func _waiting_up() -> void:
	for medal in _medals:
		if is_instance_valid(medal) and medal.has_meta("waits"):
			medal.move_to_front()


## The murakkab a medallion asks: two of its island, the one that sits least firmly first, none of the names that belong only on clean leaves.
func _items_of(k: int) -> Array:
	var told: Array = GAMES[k]
	var all: Array[String] = []
	for row_ in range(told[2][1], int(told[2][2]) + 1):
		all.append_array(Murakkab.row(told[2][0], row_))
	all.assign(all.filter(func(id: String) -> bool: return not CLEAN.has(id) and Murakkab.letters(id).size() >= told[4] and Murakkab.letters(id).size() <= told[5]))
	all.shuffle()
	all.sort_custom(func(a: String, b: String) -> bool: return Revision.wrongs(a) > Revision.wrongs(b))
	return all.slice(0, 2)


func _enter(k: int) -> void:
	if _busy or _round_locked or is_instance_valid(_game):
		return
	if kept().has(k + 1):                  # (it shines already: only a greeting)
		_medals[k].hop()
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		return
	_busy = true
	_at = k
	_medals[k].hop()
	_doel.call("hide_help")
	AudioManager.play_ui_sound(AudioManager.ui_open)
	await wait(0.5)
	if not is_inside_tree():
		return
	var told: Array = GAMES[k]
	_game = Control.new()
	_game.set_script(load("res://scripts/learning/isles/%s.gd" % told[1]))
	for key: String in ["pool_override", "mission_mode", "frame_title", "frame_steps", "frame_step", "known_only"]:
		_game.set(key, get(key))
	_game.set("rounds_total", 2)
	_game.set("intro_line", "")
	_game.set("activity_id", "mk_memories")
	_game.set("isle", told[0])
	_game.set("items", _items_of(k))
	for key: String in told[3]:
		_game.set(key, told[3][key])
	_game.connect("finished", _back.bind(k))
	_game.connect("closed", _away)
	_game.connect("home_requested", func() -> void: home_requested.emit())
	stage.call("freeze", true)
	add_child(_game)


## Out of a game without its end: back to the wall.
func _away() -> void:
	_game = null
	stage.call("freeze", false)
	_busy = false


func _back(result: Dictionary, k: int) -> void:
	_game = null
	stage.call("freeze", false)
	for key: String in ["mistakes", "hints", "slips", "rounds", "helped"]:
		_sum[key] = int(_sum[key]) + int(result.get(key, 0))
	var done := kept()
	if not done.has(k + 1):
		done.append(k + 1)
	SaveManager.set_setting(KEY, done)
	SaveManager.set_setting(SUM_KEY, {"mistakes": _sum["mistakes"], "hints": _sum["hints"], "slips": _sum["slips"], "rounds": _sum["rounds"], "helped": _sum["helped"]})
	SaveManager.save_now()
	_hang()
	_medals[k].hop()
	place.add_glow(InventIsle.WALL + (InventIsle.memo_at(k) * 0.74 + Vector3(0.0, 0.0, 0.3)).rotated(Vector3.UP, InventIsle.WALL_TURN), Vector2(1.2, 1.2), Color("FFC65A"), false, null, 0.9)
	joy(_medals[k].middle())
	if done.size() < 7:
		await wait(1.0)
		_busy = false
		return
	_round_locked = true
	await wait(0.8)
	for medal in _medals:
		medal.hop()
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		await wait(0.18)
	await say("mk_memories_done", 3.2)
	_round_done()


## (The questions were asked in the games: their sum is what counts.)
func _finish() -> void:
	SaveManager.save_now()
	var rounds := maxi(1, int(_sum["rounds"]))
	var acc := float(rounds - int(_sum["mistakes"])) / rounds
	_sum["stars"] = 3 if acc >= 0.85 else (2 if acc >= 0.6 else 1)
	finished.emit(_sum)
	queue_free()


func _ask_again() -> void:
	if not is_instance_valid(_game) and not _busy:
		_doel.call("say", "mk_memories_more", "", 2.8)


func _choice_control(_item: String) -> Control:
	for medal in _medals:
		if is_instance_valid(medal) and not kept().has(int(medal.get_meta("k")) + 1):
			return medal
	return null


func right_move() -> Array:
	if is_instance_valid(_game) and not _game.is_queued_for_deletion():
		var move: Array = _game.call("right_move")
		if move[0] == "":
			return move
		var over: Transform2D = board.get_global_transform().affine_inverse() * (_game.get("board") as Control).get_global_transform()
		return [move[0], over * (move[1] as Vector2), over * (move[2] as Vector2)]
	if _busy or _round_locked or _round == 0 or _medals.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	var medal := _choice_control("") as Tile
	return ["tap", medal.middle(), Vector2.ZERO] if medal else ["", Vector2.ZERO, Vector2.ZERO]
