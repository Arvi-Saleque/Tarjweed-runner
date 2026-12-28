extends "res://scripts/learning/town/shape_build.gd"
## রহস্যময় বাক্স (2.22) - the box makes its riddles for this child alone: six questions about the faces it has found hardest until now, each about the side of it (whose? or
## where?) that is known less (Mastery). Where nothing was hard, all letters come evenly. No list of weak things is ever shown.

const BOX := preload("res://assets/premium/ui/play/T_TownTestbox.webp")
const SHUT := preload("res://assets/premium/ui/play/T_TownTestboxShut.webp")
const AT := Rect2(405, 214, 850, 634)

var _lamps: Control
var _box: TextureRect
var _light: Control
var _shut := true
var _shine := 0.0                      # the light that runs over the lid after a riddle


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
	_light = Rays.new()                      # what shines out of the box when it opens
	_light.size = Vector2(1500, 1500)
	_light.position = Vector2(830, 480)
	_light.scale = Vector2.ZERO
	_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_light)
	_box = add_picture(SHUT, AT)
	_box.pivot_offset = Vector2(AT.size.x * 0.5, AT.size.y)
	_lamps = Control.new()
	_lamps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lamps.draw.connect(func() -> void:
		for i in rounds:
			var at := Vector2(AT.position.x + 425.0 + (i - 2.5) * 62.0, 868.0)
			_lamps.draw_circle(at, 20.0, Color("8A5A14"), true, -1.0, true)
			_lamps.draw_circle(at, 15.0, Color("FFD75A") if i < _built else Color("5A4636"), true, -1.0, true)
		if _shut:
			return
		for i in _built:                     # with every riddle one more star shines on the lid
			var at := Vector2(AT.position.x + (99.0 if i % 2 == 0 else 751.0), AT.position.y + [54.0, 262.0, 108.0][i / 2])
			_lamps.draw_circle(at, 30.0, Color(1.0, 0.85, 0.4, 0.25 + 0.12 * sin(_clock * 3.0 + i)), true, -1.0, true)
			_lamps.draw_colored_polygon(Table._star(at, 21.0), Color("FFD75A"))
			_lamps.draw_colored_polygon(Table._star(at, 11.0), Color("FFF6D0"))
		if _shine > 0.0:
			_lamps.draw_rect(Rect2(AT.position + Vector2(36, 14), Vector2(778, 302)), Color(1.0, 0.88, 0.45, 0.9 * _shine), false, 12.0 * _shine + 2.0, true))
	board.add_child(_lamps)


func _process(delta: float) -> void:
	super(delta)
	_shine = maxf(0.0, _shine - delta * 0.8)
	if _lamps:
		_lamps.queue_redraw()


## The box is shut at first. It rattles, its lid flies up, light comes out, and the first riddle jumps into its places.
func _open_box() -> void:
	_busy = true
	var inside: Array[Tile] = _answers.duplicate()
	if is_instance_valid(_face):
		inside.append(_face)
	for tile in inside:
		tile.visible = false
	var go := create_tween()
	go.tween_interval(0.7)
	for k in 3:
		go.tween_callback(AudioManager.play_impact)
		for a: float in [0.022, -0.022, 0.0]:
			go.tween_property(_box, "rotation", a, 0.06)
		go.tween_interval(0.22)
	go.tween_property(_box, "scale", Vector2(1.06, 0.88), 0.18)
	go.tween_callback(func() -> void:
		_shut = false
		_box.texture = BOX
		_shine = 1.0
		AudioManager.play_ui_sound(AudioManager.ui_open)
		joy(Vector2(830, 420)))
	go.tween_property(_box, "scale", Vector2(0.98, 1.06), 0.14)
	go.parallel().tween_property(_light, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_property(_box, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		for tile in inside:
			if is_instance_valid(tile):
				tile.visible = true
				tile.hop()
		_busy = false
		_round_started = _clock)
	go.tween_property(_light, "scale", Vector2.ZERO, 0.8).set_delay(0.6)


func _start_round(question: Dictionary) -> void:
	super(question)
	if kind_now() == "room":                 # (nothing stands in the lid then but a sign of its place)
		var room := new_room(ListenManager.form_of(str(question["correct"])), Vector2(830, 306), Vector2(140, 172), false)
		room.still = true
		_face = room
	if _shut:
		_open_box()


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
	go.tween_callback(func() -> void:
		_shine = 1.0
		_box.scale = Vector2(1.02, 0.97)
		create_tween().tween_property(_box, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT))
	go.tween_property(tile, "modulate:a", 0.0, 0.3).set_delay(0.7)
	go.tween_callback(tile.queue_free)


func _all_done() -> float:
	create_tween().tween_property(_light, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(1.0)
	_doel.call("say_next", "sh_secret_done", "", 3.0)
	return 2.2
