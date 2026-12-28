extends "res://scripts/learning/town/shape_hands.gd"
## কে কোন হাত ধরে? (2.19) - the hands game of 2.1 once more, only to see and to laugh: ب takes both hands, but দাল and রা take the right hand only; the friend at the left
## stretches out, the letter shakes its head, and the friend goes back. Nothing is asked about it: the rule belongs to Qaida page 16 (stage 3).

const WHO := ["02_ba", "08_dal", "10_ra"]

var _tried: Array[bool] = [false, false]


func _ready() -> void:
	super._ready()
	game_title = "কে কোন হাত ধরে?"
	rounds_total = 3


func _make_question(_count: int) -> Dictionary:
	return {"correct": WHO[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	_busy = false
	letters = [str(question["correct"])]
	_tried = [false, false]
	_held = [false, false]
	_retask("দুই পাশের বন্ধুকে ছোঁও")
	for i in 2:
		_friends[i].home = AT + Vector2((1.0 if i == 0 else -1.0) * FAR, 0.0) - _friends[i].size * 0.5
		_friends[i].go_home(0.2)
		_ropes[i].modulate.a = 0.0
	for form: String in _slots:              # (only the rooms this letter has)
		letter_on(_slots[form], "")
		(_slots[form] as Tile).visible = form == "isolated" or ListenManager.real_forms(letters[0]).has(form)
	letter_on(_card, letters[0])
	letter_on(_slots["isolated"], letters[0])


func _ask_again() -> void:
	ask(["sh_shake", "sh_shake_dal", "sh_shake_ra"][_round - 1], letters[0], 3.4)


func _toggle(i: int) -> void:
	if _busy or _round_locked:
		return
	_tried[i] = true
	if i == 1 and _round > 1:                 # this hand is not taken
		_busy = true
		AudioManager.play_ui_sound(AudioManager.ui_release)
		var friend := _friends[1]
		var go := create_tween()
		go.tween_property(friend, "position", friend.home + Vector2(46, 0), 0.25).set_trans(Tween.TRANS_SINE)
		go.tween_callback(_card.shake)
		go.tween_interval(0.35)
		go.tween_property(friend, "position", friend.home, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		go.tween_callback(func() -> void:
			_busy = false
			_doel.call("say", "sh_shake_no", "", 2.8)
			_maybe_done())
		return
	_held[i] = not _held[i]
	var side := 1.0 if i == 0 else -1.0
	_friends[i].home = AT + Vector2(side * (FAR - (46.0 if _held[i] else 0.0)), 0.0) - _friends[i].size * 0.5
	_friends[i].go_home(0.3)
	create_tween().tween_property(_ropes[i], "modulate:a", 1.0 if _held[i] else 0.0, 0.2)
	AudioManager.play_impact()
	var item := ListenManager.form_item(letters[0], _form())
	letter_on(_card, item)
	_card.hop()
	name_it(letters[0])
	letter_on(_slots[_form()], item)
	(_slots[_form()] as Tile).hop()
	_maybe_done()


func _maybe_done() -> void:
	if _tried[0] and _tried[1] and not _round_locked:
		_well_done(["sh_shake_both", "sh_shake_one", "sh_shake_done"][_round - 1])


func _next_friend() -> int:
	return 1 if _tried[0] else 0


func right_move() -> Array:
	return ["", Vector2.ZERO, Vector2.ZERO] if _busy else super()
