extends "res://scripts/learning/town/shape_build.gd"
## কাচের নলে পানি (2.12) - three glass pipes stand on the bench, under each a hand wheel and a sign with a face. The right wheel is opened: water rises in its pipe,
## bubbles in it; a pipe that is full turns the little gear on its head. The colour belongs to the pipe, it tells nothing about the answer.

const PIPE := preload("res://assets/premium/ui/play/T_TownTube.webp")
const VALVE := preload("res://assets/premium/ui/play/T_TownValve.webp")
const COG := preload("res://assets/premium/ui/play/T_TownCog.webp")
const X := [1180.0, 830.0, 480.0]
const WATERS := ["3FA9E0", "9B6FD6", "4FBF7A"]
const TOP := 222.0

var _wet: Array[int] = [0, 0, 0]
var _level: Array[float] = [0.0, 0.0, 0.0]
var _valves: Array[TextureRect] = []
var _cogs: Array[TextureRect] = []
var _water: Control
var _t := 0.0


func _ready() -> void:
	game_title = "কাচের নলে পানি"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_tubes"
	done_wait = 2.0
	answer_size = Vector2(232, 145)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	super._ready()


func _build_board() -> void:              # (no tray: the answers are the signs under the pipes)
	_water = Control.new()
	_water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_water.draw.connect(func() -> void:
		for i in 3:
			_water.draw_line(Vector2(X[i], 540), Vector2(X[i], 700), Color("9A6516"), 34.0)
			_water.draw_line(Vector2(X[i], 540), Vector2(X[i], 700), Color("F2B63C"), 24.0)
			pour(_water, Rect2(X[i] - 75, TOP, 150, 332), _level[i], Color(WATERS[i]), _t))
	board.add_child(_water)
	for i in 3:
		var cog := add_picture(COG, Rect2(X[i] + 52, TOP + 4, 84, 84))
		cog.pivot_offset = Vector2(42, 42)
		_cogs.append(cog)
		add_picture(PIPE, Rect2(X[i] - 75, TOP, 150, 332))
		var valve := add_picture(VALVE, Rect2(X[i] - 62, 552, 124, 124))
		valve.pivot_offset = Vector2(62, 62)
		_valves.append(valve)


## The water in a pipe that stands at `at`; `f` of it is full.
static func pour(on: Control, at: Rect2, f: float, color: Color, t: float) -> void:
	var inner := Rect2(at.position + at.size * Vector2(0.13, 0.11), at.size * Vector2(0.74, 0.78))
	on.draw_rect(inner, Color(0.86, 0.96, 1.0, 0.42))
	if f < 0.05:
		return
	var y := inner.end.y - inner.size.y * f
	var top := PackedVector2Array()
	for k in 9:
		top.append(Vector2(inner.position.x + inner.size.x * k / 8.0, y + 4.0 * sin(t * 3.0 + k)))
	var body := top.duplicate()
	body.append(inner.end)
	body.append(Vector2(inner.position.x, inner.end.y))
	on.draw_colored_polygon(body, Color(color, 0.86))
	on.draw_polyline(top, color.lightened(0.55), 6.0, true)
	for k in 7:
		var g := fmod(k * 0.37 + t * (0.32 + 0.05 * k), 1.0)
		var at_y := lerpf(inner.end.y - 8.0, y + 12.0, g)
		if at_y < inner.end.y - 6.0:
			on.draw_circle(Vector2(inner.position.x + inner.size.x * (0.2 + 0.6 * fmod(k * 0.61, 1.0)) + 4.0 * sin(t * 3.0 + k), at_y), 3.0 + k % 3 * 2.0, Color(1, 1, 1, 0.7), true, -1.0, true)


func _start_round(question: Dictionary) -> void:
	super(question)
	stand_where_needed(X, 768.0, _wet, 2)


func _keeps_tile() -> bool:
	return true


func _grow(_i: int, from: Vector2) -> void:
	var i := nearest(X, from.x)
	_wet[i] += 1
	var go := create_tween()
	go.tween_property(_valves[i], "rotation", _valves[i].rotation + TAU, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_open))
	go.tween_method(func(f: float) -> void: _level[i] = f, _level[i], _wet[i] * 0.5, 0.9).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void: joy(Vector2(X[i], 400)))


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.8)
	on.tween_callback(func() -> void: _doel.call("say", "sh_tubes_done", "", 3.0))
	return 2.6


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _water:
		_water.queue_redraw()
	for i in _cogs.size():
		if _level[i] >= 1.0:
			_cogs[i].rotation += delta * 2.6
