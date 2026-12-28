extends "res://scripts/learning/isles/mk_game.gd"
## আমি নিজেই পড়ি (3.31) - a murakkab stands there, and the child says its letters itself, from the right. Nobody hears it but whoever sits beside it: the game never says it was right. It may listen
## and compare, try again, or say that it has read it. That is kept as practice, never as something known.

## Told by the level: [list of Revision, how many it holds, from which on].
var personal: Array = []
var _word: Control
var _keys: Array[Control] = []
var _heard := false


func _ready() -> void:
	game_title = "আমি নিজেই পড়ি"
	clean_board = true
	super._ready()
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(300, 236, 1060, 400))
	for one: Array in [["Listen", "শুনে মিলিয়ে দেখি", "blue", 300.0, 380.0, _listen], ["Again", "আবার চেষ্টা করি", "cream", 696.0, 350.0, _try], ["Done", "পড়া শেষ", "green", 1062.0, 300.0, _read]]:
		var key: Button = Kit.PillButton.new().setup(one[1], one[2], Vector2(one[4], 112), 36, "", true)
		key.name = one[0]
		key.position = Vector2(one[3], 716)
		if one[2] == "cream":
			key.get("word").add_theme_color_override("font_color", Kit.GREEN)
			key.get("word").add_theme_constant_override("outline_size", 0)
		key.pressed.connect(one[5])
		board.add_child(key)
		_keys.append(key)


func _start_round(question: Dictionary) -> void:
	if is_instance_valid(_word):
		_word.queue_free()
	_busy = false
	_heard = false
	task("ডান দিক থেকে হরফের নাম বলো")
	_word = word(str(question["correct"]), Vector2(MID, 436), Vector2(900, 290), 300.0)
	_word.call("hop")
	_doel.call("say", "mk_alone" if _round == 1 else "mk_alone_next", "", 3.0)


## The names one after the other, each letter shining: the child compares by itself.
func _listen() -> void:
	if _busy or _round_locked or _round == 0:
		return
	_busy = true
	_heard = true
	await name_all(_word)
	_busy = false


func _try() -> void:
	if _busy or _round_locked or _round == 0:
		return
	_word.call("hop")
	_doel.call("say", "mk_alone_again", "", 2.4)


func _read() -> void:
	if _busy or _round_locked or _round == 0:
		return
	_round_locked = true
	preload("res://scripts/learning/mastery.gd").record(str(_current["correct"]), "practice", true, _heard, "", true, "mk_alone")
	_doel.call("hide_help")
	stage.call("act", _child3d, "Celebrate", 1.2)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if place.own.has("cheer"):
		(place.own["cheer"] as Callable).call()
	await wait(0.8)
	_round_done()


func _ask_again() -> void:
	if _round >= 1 and not _busy:
		_doel.call("say", "mk_alone_next", "", 2.6)


## (Doel's words keep off the three buttons too.)
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	for key in _keys:
		out.append(board.get_transform() * Rect2(key.position, key.size))
	return out


func _choice_control(_item: String) -> Control:
	return null


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3, "mistakes": 0, "hints": 0, "rounds": 0, "slips": 0, "missed": [], "mixed": []})
	queue_free()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _keys.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	var key := _keys[2] if _heard or _round % 2 == 0 else _keys[0]
	return ["tap", key.position + key.size * 0.5, Vector2.ZERO]
