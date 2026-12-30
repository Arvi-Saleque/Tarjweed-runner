extends "res://scripts/ui/mini_games/mini_game.gd"
## TEST ONLY: the signs of a row lie mixed; they are touched from the right in their order. The least a game of its own needs: pieces (_start_round), what a touch means, the way for Doel's hand (_choice_control).

const TEACHES := "sequence"
const BREAKS := true                    # (the row lies in pieces)
var _pieces: Array[Button] = []
var _next := 0


func _start_round(question: Dictionary) -> void:
	for old in _pieces:
		old.queue_free()
	_pieces.clear()
	_next = 0
	skill = TEACHES
	var parts: Array = ListenManager.get_letter(question["correct"])["parts"]
	var spots := range(parts.size())
	spots.shuffle()
	for i in parts.size():
		var one := make_button(str(parts[i]), 60, Vector2(180, 160))
		one.position = Vector2(500 + 210 * int(spots[i]), 560)
		one.set_meta("place", i)
		one.pressed.connect(_touch.bind(one))
		_root.add_child(one)
		_pieces.append(one)


func _touch(one: Button) -> void:
	if _round_locked:
		return
	if int(one.get_meta("place")) != _next:
		_answer("")
		return
	one.disabled = true
	_next += 1
	if _next == _pieces.size() and _answer(str(_current["correct"])):
		get_tree().create_timer(0.4).timeout.connect(_round_done)


func _choice_control(_id: String) -> Control:
	return _pieces[_next] if _next < _pieces.size() else null
