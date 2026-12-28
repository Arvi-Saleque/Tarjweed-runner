extends "res://scripts/learning/town/shape_game.gd"
## আমার নিজের প্রশ্ন (2.23) - the child makes the question itself: it chooses a letter, then which place it wants to ask about, then the right answer. The question goes up on
## the board, a little friend answers, right or wrong, and the child says which it was.

const BOARD := preload("res://assets/premium/ui/play/T_TownSchoolboard.webp")
const AT := Rect2(410, 212, 840, 413)
const FRIEND := preload("res://assets/premium/ui/play/T_TownPalD.webp")

var _part := 0                         # 0 letter, 1 room, 2 answer, 3 the friend answers, 4 judge
var _tiles: Array[Tile] = []
var _shown: Array[Tile] = []
var _letter := ""
var _form := ""
var _friend: Tile
var _said := ""
var _buttons: Array[Button] = []


func _ready() -> void:
	game_title = "আমার নিজের প্রশ্ন"
	super._ready()
	rounds_total = 3


func _under_head() -> bool:
	return true


func _build_board() -> void:
	add_picture(BOARD, AT)


func _start_round(_question: Dictionary) -> void:
	clear(_shown)
	clear(_buttons)
	if is_instance_valid(_friend):
		_friend.queue_free()
	_busy = false
	_part = 0
	_retask("একটা হরফ বাছো")
	clear(_tiles)
	var some := letters.duplicate()
	some.shuffle()
	for i in 6:
		var tile := new_tile(some[i], Vector2(1230.0 - 160.0 * i, 748.0), 140.0)
		tile.pressed.connect(_take_letter.bind(tile))
		tile.hop()
		_tiles.append(tile)


func _ask_again() -> void:
	ask(["sh_asker" if _round == 1 else "sh_asker_more", "sh_asker_room", "sh_asker_answer", "sh_asker_friend", "sh_asker_judge"][_part], "" if _part == 0 else _letter, 3.0)


func _take_letter(tile: Tile) -> void:
	if _part != 0 or _busy:
		return
	_letter = tile.item
	name_it(_letter)
	var up := new_tile(_letter, tile.middle(), 170.0)
	up.still = true
	_shown.append(up)
	create_tween().tween_property(up, "position", Vector2(1080, 430) - up.size * 0.5, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_part = 1
	clear(_tiles)
	_retask("কোন চেহারা জানতে চাও?")
	var forms: Array = ["isolated"] + ListenManager.real_forms(_letter)
	for i in forms.size():
		var room := new_room(forms[i], Vector2(830.0 + ((forms.size() - 1) * 0.5 - i) * 210.0, 652.0), Vector2(140, 166), false)
		var word := Kit.label(ROOM_NAMES[forms[i]], 28, Kit.GREEN)
		word.position = Vector2(4, 78)
		word.size = Vector2(132, 44)
		room.add_child(word)
		room.pressed.connect(_take_room.bind(forms[i], room))
		room.hop()
		_tiles.append(room)
	_ask_again()


func _take_room(form: String, room: Tile) -> void:
	if _part != 1 or _busy:
		return
	_form = form
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var up := new_room(form, room.middle() - Vector2(0, 100), Vector2(166, 200), false)
	up.still = true
	_shown.append(up)
	create_tween().tween_property(up, "position", Vector2(620, 430) - up.size * 0.5, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_part = 2
	_current["correct"] = ListenManager.form_item(_letter, form)
	clear(_tiles)
	_retask("ঠিক উত্তরটা বাছো")
	var items: Array[String] = [ListenManager.form_item(_letter, form)]
	for f: String in ["isolated"] + ListenManager.real_forms(_letter):
		if f != form and items.size() < 2:
			items.append(ListenManager.form_item(_letter, f))
	var more := letters.filter(func(l: String) -> bool: return l != _letter and (form == "isolated" or ListenManager.real_forms(l).has(form)))
	more.shuffle()
	items.append(ListenManager.form_item(more[0], form))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], Vector2(1070.0 - 240.0 * i, 748.0), 160.0)
		tile.pressed.connect(_take_answer.bind(tile))
		tile.hop()
		_tiles.append(tile)
	_ask_again()


func _take_answer(tile: Tile) -> void:
	if _part != 2 or _busy:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.shake()
		_doel.call("say", "sh_look_arm" if ListenManager.base_id(tile.item) == _letter else "sh_look_dots", "", 2.6)
		return
	mark(item, true)
	name_it(item)
	joy(tile.middle())
	_part = 3
	_busy = true
	_retask("বন্ধু উত্তর দিচ্ছে")
	var wrong := _tiles.filter(func(t: Tile) -> bool: return t.item != item)
	_said = item if _round == 2 else str((wrong.pick_random() as Tile).item)
	for one in _tiles:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	_friend = Tile.new().setup(FRIEND, Vector2(170, 244))
	_friend.still = true
	_friend.put(Vector2(1500, 758))
	board.add_child(_friend)
	var go := create_tween()
	# It hops to the board, between the letter and the room, and holds its answer up there.
	for k in 4:
		var x := lerpf(1415.0, 765.0, (k + 1) / 4.0)
		var y := lerpf(636.0, 512.0, (k + 1) / 4.0)
		go.tween_property(_friend, "position", Vector2(x + 80.0, y - 46.0), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		go.tween_property(_friend, "position", Vector2(x, y), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		go.tween_callback(AudioManager.play_ui_sound.bind(AudioManager.ui_click))
	go.tween_callback(func() -> void: _doel.call("say", "sh_asker_friend", "", 2.4))
	go.tween_interval(1.0)
	go.tween_callback(_friend_says)


func _friend_says() -> void:
	clear(_tiles)
	var claim := new_tile(_said, _friend.middle() + Vector2(0, 30), 168.0)
	claim.still = true
	claim.scale = Vector2.ONE * 0.4
	var lift := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lift.tween_property(claim, "position", Vector2(850, 416) - claim.size * 0.5, 0.45)
	lift.tween_property(claim, "scale", Vector2.ONE, 0.45)
	_tiles.append(claim)
	_part = 4
	_busy = false
	_retask("বন্ধু কি ঠিক বলেছে?")
	_doel.call("say_next", "sh_asker_judge", "", 2.4)
	for one: Array in [["green", "s_check", 540.0, true], ["red", "s_cross", 380.0, false]]:
		var button: Button = Kit.RoundButton.new().setup(one[0], 130.0, one[1], 0.62)
		button.position = Vector2(float(one[2]) - 65.0, 693)
		button.set_meta("yes", one[3])
		button.pressed.connect(_judge.bind(one[3]))
		board.add_child(button)
		_buttons.append(button)


func _judge(yes: bool) -> void:
	if _part != 4 or _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if yes != (_said == item):
		mark(item, false, _said if _said != item else "")
		_tiles[0].shake()
		_doel.call("say", "sh_look_dots" if ListenManager.base_id(_said) != _letter else "sh_look_arm", "", 2.6)
		return
	_round_locked = true
	_doel.call("hide_help")
	if _said != item:                        # the friend takes the right one
		letter_on(_tiles[0], item)
	_tiles[0].hop()
	_friend.hop()
	name_it(item)
	joy(_tiles[0].middle())
	var last := _round == rounds_total
	_doel.call("say", "sh_asker_done" if last else "sh_asker_thanks", "", 2.8)
	var on := create_tween()
	on.tween_interval(3.0 if last else 2.2)
	on.tween_callback(_round_done)


func _make_question(_count: int) -> Dictionary:
	return {"correct": letters[0], "choices": []}


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _tiles.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	match _part:
		0, 1:
			return ["tap", _tiles[_round % _tiles.size()].middle(), Vector2.ZERO]
		2:
			for tile in _tiles:
				if tile.item == str(_current["correct"]):
					return ["tap", tile.middle(), Vector2.ZERO]
		4:
			for button in _buttons:
				if button.get_meta("yes") == (_said == str(_current["correct"])):
					return ["tap", button.position + button.size * 0.5, Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
