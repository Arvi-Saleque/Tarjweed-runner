extends "res://scripts/learning/isles/mk_game.gd"
## আমি শিখিয়ে দিই (3.32) - a small friend looks at a murakkab and does not know it. The child takes it apart, letter by letter, as it was once shown to it; the friend listens and then does it itself.
## "What you have learned, teach it to others": so Book Uncle said at the end of stage 2.

const FRIEND := "ছোট বন্ধু"
var _word: Control
var _tiles: Array[Tile] = []
var _step := 0                           # 0: open it, 1: name the letters, 2: the friend's turn
var _named := 0


func _ready() -> void:
	game_title = "আমি শিখিয়ে দিই"
	at = "great_book_front"
	clean_board = true
	super._ready()
	rounds_total = 1


func _build_scene() -> void:
	TownArea.next_state = {"memories_all": 1, "key": 1, "steps": 1, "alive": 1, "parts": 7}
	super._build_scene()
	preload("res://scripts/learning/stage/stage_life.gd").add(place.life, ["student_girl", Vector3(2.7, 0.0, 3.4), "stay", {"face": -50, "size": 1.3, "clips": ["look", "idle"]}, true])
	preload("res://scripts/learning/stage/stage_life.gd").add(place.life, ["student_boy", Vector3(3.9, 0.0, 3.0), "stay", {"face": -50, "size": 1.45, "clips": ["look", "idle"]}, true])


func _build_board() -> void:
	sheet(Rect2(380, 250, 860, 330))


func _start_round(question: Dictionary) -> void:
	_busy = false
	_word = word(str(question["correct"]), Vector2(MID - 20, 415), Vector2(560, 240), 260.0)
	_word.set("gap", 300.0)
	_word.connect("touched", _on_word)
	_word.call("listen", true)
	task("বন্ধুকে খুলে দেখাও")
	_doel.call("say", "c32_open_it", "", 3.0)


func _on_word(_i: int) -> void:
	if _step != 0 or _busy:
		return
	_busy = true
	_word.call("listen", false)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	await (_word.call("apart", 0.8) as Tween).finished
	if not is_inside_tree():
		return
	_step = 1
	task("হরফ ছুঁয়ে নাম শোনাও")
	var ids := Murakkab.letters(str(_current["correct"]))
	for i in ids.size():
		var tile := new_tile(ids[i], Vector2(MID - 20 + ((ids.size() - 1) * 0.5 - i) * 260.0, 730), 190.0)
		tile.pressed.connect(_name_one.bind(i))
		_tiles.append(tile)
	_doel.call("say", "c32_name_it", "", 3.0)
	_busy = false


func _name_one(i: int) -> void:
	if _busy or _step != 1:
		return
	if i != _named:                        # (from the right, one after the other)
		_tiles[i].shake()
		_doel.call("say", "mk_groups_order", "", 2.4)
		return
	_busy = true
	_word.call("paint", i, MkWord.SHINE)
	_tiles[i].hop()
	place.act("student_girl", "look")
	await hear(Murakkab.letters(str(_current["correct"]))[i])
	_named += 1
	_busy = false
	if _named < _tiles.size() or not is_inside_tree():
		return
	# now the friend: it does it by itself
	_step = 2
	_busy = true
	_round_locked = true
	clear(_tiles)
	task("এবার বন্ধু নিজে করছে")
	await wait(0.5)
	await (_word.call("join", 0.7) as Tween).finished
	await wait(0.6)
	await (_word.call("apart", 0.7) as Tween).finished
	await name_all(_word)
	if not is_inside_tree():
		return
	await (_word.call("join", 0.6) as Tween).finished
	place.act("student_girl", "wave")
	place.act("student_boy", "wave")
	stage.call("act", place.doel, "WingCelebrate", 1.8)
	joy(Vector2(MID, 420))
	await say("c32_i_can", 3.0)
	_round_done()


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3, "mistakes": 0, "hints": _hints_total, "rounds": 1, "slips": 0, "missed": [], "mixed": []})
	queue_free()


func _ask_again() -> void:
	if not _busy and _step < 2:
		_doel.call("say", "c32_open_it" if _step == 0 else "c32_name_it", "", 2.6)


func _choice_control(_item: String) -> Control:
	return _word if _step == 0 else (_tiles[_named] if _named < _tiles.size() else null)


func right_move() -> Array:
	if _busy or _round == 0 or _step == 2:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _step == 0:
		return ["tap", _word.position + (_word.call("middle_of", 0) as Vector2), Vector2.ZERO]
	return ["tap", _tiles[mini(_named, _tiles.size() - 1)].middle(), Vector2.ZERO]
