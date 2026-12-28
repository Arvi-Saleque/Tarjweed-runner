extends "res://scripts/learning/town/shape_hands.gd"
## কে কোন হাত ধরে? (2.19) - the hands game of 2.1 once more, only to see and to laugh: ب takes both hands, but দাল and রা take the right hand only; the friend at the left
## stretches out, the letter shakes its head, and the friend goes back. Nothing is asked about it: the rule belongs to Qaida page 16 (stage 3).

const ARM := preload("res://assets/premium/ui/play/T_TownArm.webp")
const PALS := [preload("res://assets/premium/ui/play/T_TownPalF.webp"), preload("res://assets/premium/ui/play/T_TownPalB.webp")]
const STAR := preload("res://assets/premium/ui/rewards/R_star.png")
const ARM_SIZE := Vector2(156, 72)
const WHO := ["02_ba", "08_dal", "10_ra"]

var _tried: Array[bool] = [false, false]
var _own: Array[TextureRect] = []      # the hands of the letter: right, left
var _their: Array[TextureRect] = []    # the hands of the friends
var _reach: Array[float] = [0.0, 0.0]  # how far a friend stretches out
var _give: Array[float] = [0.0, 0.0]   # how far the letter gives its hand


func _ready() -> void:
	super._ready()
	game_title = "কে কোন হাত ধরে?"
	rounds_total = 3


func _build_board() -> void:
	super._build_board()
	for i in 2:
		var friend := _friends[i]
		friend.picture.texture = PALS[i]
		friend.picture.size = Vector2(150, 214)
		friend.picture.position = Vector2(FRIEND * 0.5 - 75.0, -30.0)
		friend.get_node("Face").queue_free()
		add_picture(STAR, Rect2(FRIEND * 0.5 - 34.0, 92.0, 68, 68), friend)
		for own: bool in [true, false]:
			var arm := add_picture(ARM, Rect2(Vector2.ZERO, ARM_SIZE))
			arm.flip_h = (i == 0) != own       # (the picture points to the right)
			(_own if own else _their).append(arm)
			board.move_child(arm, _friends[0].get_index())
	_hang_arms()


## The hands come out from behind the letter and from behind the friends; a friend that waits waves.
func _hang_arms() -> void:
	for i in _their.size():
		var side := 1.0 if i == 0 else -1.0
		var waits := 1.0 - maxf(_reach[i], _give[i])
		var x := AT.x + side * (BIG * 0.5 - ARM_SIZE.x * 0.5 - 14.0 + 92.0 * _give[i])
		_own[i].position = Vector2(x, AT.y + 6.0) - ARM_SIZE * 0.5
		_own[i].visible = _give[i] > 0.02
		var inner := _friends[i].middle().x - side * (18.0 + 62.0 * maxf(0.35, _reach[i]))
		_their[i].position = Vector2(inner, AT.y + 6.0) - ARM_SIZE * 0.5
		_their[i].pivot_offset = Vector2(ARM_SIZE.x if i == 0 else 0.0, ARM_SIZE.y * 0.5)
		_their[i].rotation = side * waits * (0.45 + 0.22 * sin(_t * 6.0 + i))


func _process(delta: float) -> void:
	super(delta)
	_hang_arms()


func _move_hand(i: int, reach: float, give: float, seconds: float = 0.3) -> void:
	var go := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_method(func(f: float) -> void: _reach[i] = f, _reach[i], reach, seconds)
	go.tween_method(func(f: float) -> void: _give[i] = f, _give[i], give, seconds)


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
		_move_hand(i, 0.0, 0.0)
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
		_move_hand(1, 1.0, 0.0)              # (the friend stretches out, but no hand comes on this side)
		go.tween_property(friend, "position", friend.home + Vector2(46, 0), 0.25).set_trans(Tween.TRANS_SINE)
		go.tween_callback(_card.shake)
		go.tween_interval(0.55)
		go.tween_callback(func() -> void: _move_hand(1, 0.0, 0.0, 0.35))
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
	_move_hand(i, 1.0 if _held[i] else 0.0, 1.0 if _held[i] else 0.0)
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
