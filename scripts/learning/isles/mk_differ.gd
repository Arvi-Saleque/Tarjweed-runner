extends "res://scripts/learning/isles/mk_game.gd"
## কোন হরফটি বদলেছে? (3.26) - two murakkab that end alike lie one over the other. Going from the right, where do they part? The child touches that letter in the upper one. So nobody can guess
## from the end alone.

## Told by the level: [upper, lower] pairs.
var pairs: Array = []
var _words: Array[Control] = []
var _spot := 0


func _ready() -> void:
	game_title = "কোন হরফটি বদলেছে?"
	clean_board = true
	super._ready()
	rounds_total = pairs.size()


func _build_board() -> void:
	sheet(Rect2(360, 236, 940, 300))
	sheet(Rect2(360, 560, 940, 300))


func _make_question(_count: int) -> Dictionary:
	return {"correct": str(pairs[_round - 1][0]), "choices": []}


## The first place where two murakkab have not the same letter.
static func first_difference(a: Array, b: Array) -> int:
	for i in mini(a.size(), b.size()):
		if a[i] != b[i]:
			return i
	return mini(a.size(), b.size())


func _start_round(_question: Dictionary) -> void:
	clear(_words)
	_busy = false
	var pair: Array = pairs[_round - 1]
	_spot = first_difference(Murakkab.letters(pair[0]), Murakkab.letters(pair[1]))
	task("প্রথমে কোন হরফটা আলাদা? উপরে ছোঁও")
	for k in 2:
		_words.append(word(pair[k], Vector2(MID, 386 + 324 * k), Vector2(700, 210), 270.0))
	_words[0].call("listen", true)
	_words[0].connect("touched", _on_touch)
	if _round == 1:
		_doel.call("say", "mk_differ", "", 3.6)


func _on_touch(i: int) -> void:
	if _busy or _round_locked or i < 0:
		return
	var pair: Array = pairs[_round - 1]
	var ids := Murakkab.letters(pair[0])
	name_it(ids[i])
	if i != _spot:
		mark(pair[0], false, "")
		_words[0].call("paint", i, Color("C2571A"))
		_doel.call("say", "mk_differ_same" if i < _spot else "mk_differ_right", "", 2.4)
		var node := _words[0]
		get_tree().create_timer(0.9).timeout.connect(func() -> void:
			if is_instance_valid(node):
				node.call("paint", i, MkWord.INK))
		if _round_misses >= help_after():
			for k in _spot:                # (what is alike shines in both: right behind it they part)
				for one in _words:
					one.call("paint", k, MkWord.SHINE)
		return
	_round_locked = true
	mark(pair[0], true)
	_doel.call("hide_help")
	for one in _words:
		one.call("paint", _spot, MkWord.SHINE)
		one.call("hop")
	joy(Vector2(MID, 420))
	await hear(ids[_spot])
	await wait(0.3)
	await hear(Murakkab.letters(pair[1])[_spot])
	await wait(0.8)
	if _round == rounds_total and is_inside_tree():
		await say("mk_differ_done", 2.6)
	_round_done()


func _ask_again() -> void:
	if _round >= 1 and not _busy:
		_doel.call("say_next", "mk_differ_ask", "", 2.6)


func _choice_control(_item: String) -> Control:
	return _words[0] if not _words.is_empty() else null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _words.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _words[0].position + (_words[0].call("middle_of", _spot) as Vector2), Vector2.ZERO]
