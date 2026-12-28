extends "res://scripts/learning/town/shape_build.gd"
## রহস্যময় বাক্স (2.22) - the box makes its riddles for this child alone: six questions about the faces it has found hardest until now, each about the side of it (whose? or
## where?) that is known less (Mastery). Where nothing was hard, all letters come evenly. No list of weak things is ever shown.

const BOX := preload("res://assets/premium/ui/play/T_TownTestbox.webp")
const AT := Rect2(405, 214, 850, 634)

var _lamps: Control


func _ready() -> void:
	game_title = "রহস্যময় বাক্স"
	rounds = 6
	first_line = "sh_secret"
	tray_at = Rect2(420, 596, 820, 180)
	show_at = Vector2(830, 390)
	show_size = 200.0
	answer_size = Vector2(170, 170)
	gap = 254.0
	super._ready()
	for one: Array in _plan:                 # the side that is known less
		if one[0] == "who" and not ListenManager.is_connector(one[1]) or ListenManager.base_id(one[1]) == "29_hamza":
			continue
		var side := Mastery.weaker_side(one[1])
		if not side.is_empty():
			one[0] = "where" if side == "place" else "who"


func _build_board() -> void:
	add_picture(BOX, AT)
	_lamps = Control.new()
	_lamps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lamps.draw.connect(func() -> void:
		for i in rounds:
			var at := Vector2(AT.position.x + 425.0 + (i - 2.5) * 62.0, 868.0)
			_lamps.draw_circle(at, 20.0, Color("8A5A14"), true, -1.0, true)
			_lamps.draw_circle(at, 15.0, Color("FFD75A") if i < _built else Color("5A4636"), true, -1.0, true))
	board.add_child(_lamps)


func _start_round(question: Dictionary) -> void:
	super(question)
	if kind_now() == "room":                 # (nothing stands in the lid then but a sign of its place)
		var room := new_room(ListenManager.form_of(str(question["correct"])), Vector2(830, 306), Vector2(140, 172), false)
		room.still = true
		_face = room


func _grow(_i: int, from: Vector2) -> void:
	joy(from)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var item := str(_current["correct"])
	var tile := new_tile(item, from, 170.0)
	tile.still = true
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var go := create_tween()
	go.tween_property(tile, "position", Vector2(830, 390) - tile.size * 0.5, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(tile, "scale", Vector2.ONE * 1.15, 0.45)
	go.tween_callback(_lamps.queue_redraw)
	go.tween_property(tile, "modulate:a", 0.0, 0.3).set_delay(0.7)
	go.tween_callback(tile.queue_free)


func _all_done() -> float:
	_doel.call("say_next", "sh_secret_done", "", 3.0)
	return 2.2
