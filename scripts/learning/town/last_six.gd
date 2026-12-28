extends "res://scripts/learning/town/shape_hide.gd"
## ছয় বন্ধু মঞ্চে (2.24, final check 3 of 4) - all six friends stand on the stage together, all in the same kind of face, alone or at the end. One is called; the child finds him
## among all the others. (What their left hand does is asked in stage 3.)

const X := [1240.0, 1076.0, 912.0, 748.0, 584.0, 420.0]


func _ready() -> void:
	super._ready()
	game_title = "ছয় বন্ধু মঞ্চে"
	assessment = true
	first_line = "sh_last_six"
	answer_size = Vector2(156, 224)
	var weak := func(l: String) -> float: return Mastery.score(ListenManager.form_item(l, "final"))
	var six := SIX.duplicate()
	six.shuffle()
	six.sort_custom(func(a: String, b: String) -> bool: return weak.call(a) < weak.call(b))
	_plan = [["room", ListenManager.form_item(six[0], "final")], ["room", six[1]], ["room", ListenManager.form_item(six[2], "final")], ["room", ListenManager.form_item(six[3], "final")]]
	rounds_total = 4


func _build_board() -> void:
	var rug := Control.new()
	rug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rug.draw.connect(func() -> void:
		var wood := StyleBoxFlat.new()
		wood.bg_color = Color("A9683A")
		wood.border_color = Color("F2B63C")
		wood.border_width_top = 14
		wood.set_corner_radius_all(20)
		rug.draw_style_box(wood, Rect2(320, 640, 1020, 120)))
	board.add_child(rug)


func _start_round(question: Dictionary) -> void:
	super(question)
	clear(_answers)
	_open = true
	var form := ListenManager.form_of(str(question["correct"]))
	_retask({"isolated": "একা চেহারায় ডাকা বন্ধুকে ছোঁও", "final": "শেষের চেহারায় ডাকা বন্ধুকে ছোঁও"}[form])
	var six := SIX.duplicate()
	six.shuffle()
	for i in 6:
		var pal := _thing_with(ListenManager.form_item(six[i], form), i)
		pal.put(Vector2(X[i], 552))
		pal.pressed.connect(_answer_tile.bind(pal))
		board.add_child(pal)
		pal.hop()
		_answers.append(pal)


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	joy(from)
	var up := send(str(_current["correct"]), from, Vector2(830, 440), 1.5)
	create_tween().tween_property(up, "modulate:a", 0.0, 0.3).set_delay(1.3).finished.connect(up.queue_free)
	if i == rounds_total - 1:
		_doel.call("say_next", "sh_last_six_done", "", 2.8)


func _all_done() -> float:
	return 1.8


func _choice_control(_item: String) -> Control:
	for tile in _answers:
		if is_instance_valid(tile) and _right(tile):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
