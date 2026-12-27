extends "res://scripts/learning/town/shape_game.gd"
## যার বাক্স তার কাছে - every letter has a box with its plain face on it. The shapes come one after the other, and the child puts each
## into the box of its letter. Nothing is said before: the shape itself has to be read; its name is heard when it lies in the box.

const BOX := preload("res://assets/premium/ui/play/T_TownBox.webp")

## Told by the level: the shapes go by their rooms (start, middle, end) and not by their letters.
var by_room: bool = false
var _boxes: Array[Tile] = []
var _tile: Tile
var _queue: Array[String] = []


func _ready() -> void:
	game_title = "যার বাক্স তার কাছে" if not by_room else "যার ঘর তার কাছে"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_queue.append(ListenManager.form_item(letter, form))
	_queue.shuffle()
	_queue = _queue.slice(0, 8)
	rounds_total = _queue.size()


func _build_board() -> void:
	super._build_board()
	if by_room:
		rope(700.0, MID - 330.0, MID + 330.0)
		for i in 3:
			var room := new_room(FORMS[i + 1], Vector2(MID + 330.0 - 330.0 * i, 556.0), Vector2(220, 250))
			room.item = FORMS[i + 1]
			room.pressed.connect(_into.bind(room))
			_boxes.append(room)
		return
	for i in letters.size():
		var box := Tile.new().setup(BOX, Vector2(300, 262) if letters.size() < 4 else Vector2(250, 218))
		box.put(Vector2(MID - (i - (letters.size() - 1) * 0.5) * (344.0 if letters.size() < 4 else 270.0), 720.0))
		box.item = letters[i]
		var sign_ := make_letter(letter_text(letters[i]), box.size * Vector2(0.5, 0.70), box.size * Vector2(0.30, 0.26), Kit.INK)
		box.add_child(sign_)
		box.pressed.connect(_into.bind(box))
		board.add_child(box)
		_boxes.append(box)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _queue[_round - 1], "choices": letters}


func _start_round(question: Dictionary) -> void:
	_busy = false
	_retask("যার বাক্স তার কাছে দাও" if not by_room else "যার ঘর তার কাছে দাও")
	_tile = new_tile(str(question["correct"]), Vector2(MID, 408), 226.0 if not by_room else 196.0)
	_tile.carries = true
	_tile.scale = Vector2.ONE * 0.2
	create_tween().tween_property(_tile, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tile.pressed.connect(func() -> void: _tile.hop())
	_tile.dropped.connect(func(at: Vector2) -> void:
		for box in _boxes:
			if Rect2(box.position, box.size).grow(24.0).has_point(at):
				_into(box)
				return
		_tile.go_home())


func _ask_again() -> void:
	if _round == 1 or _round_missed:
		ask("sh_boxes" if not by_room else "sh_place", "", 3.0)


func _key(item: String) -> String:
	return ListenManager.base_id(item) if not by_room else ListenManager.form_of(item)


func _into(box: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if box.item != _key(item):
		mark(item, false, box.item if not by_room else ListenManager.form_item(ListenManager.base_id(item), box.item))
		_tile.go_home()
		box.shake()
		if not by_room:
			name_it(box.item)          # (the box says whose it is)
		_doel.call("say", "sh_look_dots" if not by_room else "sh_look_arm", "", 2.6)
		if _round_misses >= 2:
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	_tile.still = true
	var go := create_tween()
	go.tween_property(_tile, "position", box.position + box.size * Vector2(0.5, 0.20) - _tile.size * 0.5, 0.26).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_property(_tile, "scale", Vector2.ONE * 0.45, 0.26)
	go.tween_property(_tile, "position:y", box.position.y + box.size.y * 0.42 - _tile.size.y * 0.5, 0.16)
	go.parallel().tween_property(_tile, "modulate:a", 0.0, 0.16)
	go.tween_callback(func() -> void:
		_tile.queue_free()
		box.hop()
		AudioManager.play_impact()
		name_it(item)
		_joy_at(box.middle()))
	go.tween_interval(1.3)
	go.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for box in _boxes:
		if box.item == _key(item):
			return box
	return null


func right_move() -> Array:
	if _busy or _round_locked or not is_instance_valid(_tile):
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["drag", _tile.middle(), (_choice_control(_tile.item) as Tile).middle()]
