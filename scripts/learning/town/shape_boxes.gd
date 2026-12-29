extends "res://scripts/learning/town/shape_game.gd"
## যার বাক্স তার কাছে - every letter has a box with its plain face on it. The shapes come one after the other, and the child puts each
## into the box of its letter. Nothing is said before: the shape itself has to be read; its name is heard when it lies in the box.

const BOX := preload("res://assets/premium/ui/play/T_TownBox.webp")

## Told by the level: the shapes go by their rooms (start, middle, end) and not by their letters.
var by_room: bool = false
## Told by the level: the boxes stand on the landing themselves, and the shapes come out of a boat.
var real: bool = false
var _boxes: Array[Tile] = []
var _tile: Tile
var _queue: Array[String] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "যার বাক্স তার কাছে" if not by_room else "যার ঘর তার কাছে"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_queue.append(ListenManager.form_item(letter, form))
	_queue.shuffle()
	_queue = _queue.slice(0, 8)
	if not just.is_empty():
		_queue.assign(just)
	rounds_total = _queue.size()


func _build_board() -> void:
	letters.sort()                     # (as in the book, the first at the right)
	if real:
		_build_landing()
		return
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


## Three or four open boxes on the stones, each with its sign; the boat lies at the right.
func _build_landing() -> void:
	stage.call("look", Vector3(0.0, 4.2, 12.4), Vector3(0.0, 1.5, 0.0), 40.0)
	place.hero.position = Vector3(-5.0, 0.0, 3.0)
	place.doel.position = Vector3(5.3, 0.0, 3.4)
	var gap := 2.9 if letters.size() < 4 else 2.3
	var boat := place.put("town_rowboat", Vector3(7.9, -0.42, 6.0), 0.9, 0.5, stage.world) as Node3D
	stage.call("bob", boat, 0.05, 0.9)
	for i in letters.size():
		var at := Vector3(((letters.size() - 1) * 0.5 - i) * gap, 0.0, 2.6)
		place.put("town_box_open", at, 2.05 if letters.size() < 4 else 1.7, 0.0, stage.world)
		var front: Vector2 = stage.call("project", at + Vector3(0.0, 0.55, 0.75))
		var top: Vector2 = stage.call("project", at + Vector3(0.0, 1.9, 0.0))
		var wide := absf((stage.call("project", at + Vector3(1.1, 0.5, 0.7)) as Vector2).x - front.x) * 2.0
		var box := Tile.new().setup(CHIP, Vector2(wide, front.y - top.y + 90.0))
		box.put(Vector2(front.x, (front.y + top.y) * 0.5 + 20.0))
		box.item = letters[i]
		box.picture.position = Vector2(wide * 0.5 - 68.0, box.size.y - 152.0)
		box.picture.size = Vector2(136, 136)
		var sign_ := make_letter(letter_text(letters[i]), box.picture.position + Vector2(68, 68), Vector2(82, 72), Kit.INK)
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
	create_tween().tween_property(_tile, "scale", Vector2.ONE, 0.35 if not real else 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if real:                           # (out of the boat, in a bow)
		_busy = true
		var from := (stage.call("project", Vector3(7.4, 0.4, 6.0)) as Vector2) - _tile.size * 0.5
		var fly := create_tween()
		fly.tween_method(func(f: float) -> void: _tile.position = from.lerp(_tile.home, f) + Vector2(0.0, -150.0 * sin(PI * f)), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fly.tween_callback(func() -> void: _busy = false)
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
		_doel.call("say", dots_line() if not by_room else "sh_look_arm", "", 2.6)
		if _round_misses >= help_after():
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
		joy(box.middle()))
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
