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
var _run_: Array[float] = [0.0, 0.0, 0.0]


func _ready() -> void:
	game_title = "কাচের নলে পানি"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_tubes"
	done_wait = 2.0
	answer_size = Vector2(232, 145)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	fixed_places = true
	super._ready()


func _build_board() -> void:              # (no tray: the answers are the signs under the pipes)
	_water = Control.new()
	_water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_water.draw.connect(func() -> void:
		_draw_pipes()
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


## One copper tank at the left feeds all three: the pipe runs along behind them, with a branch down to each. Where water goes, it shows.
func _draw_pipes() -> void:
	var y := TOP + 8.0
	var run := func(a: Vector2, b: Vector2, wide: float) -> void:
		_water.draw_line(a, b, Color("8A4420"), wide + 8.0, true)
		_water.draw_line(a, b, Color("D97A46"), wide, true)
		var side := (b - a).normalized().orthogonal() * wide * 0.22
		_water.draw_line(a + side, b + side, Color("F6B48A"), wide * 0.18, true)
	run.call(Vector2(X[0], y), Vector2(306, y), 26.0)
	run.call(Vector2(306, y - 12.0), Vector2(306, 470), 26.0)
	for x: float in X:
		_water.draw_circle(Vector2(x, y), 27.0, Color("8A5A14"), true, -1.0, true)
		_water.draw_circle(Vector2(x, y), 22.0, Color("F2B63C"), true, -1.0, true)
	_water.draw_style_box(KidUI.make_style(Color("D97A46"), Color("8A4420"), 7, 46, 0), Rect2(222, 452, 168, 226))
	_water.draw_rect(Rect2(226, 496, 160, 14), Color("F2B63C"))
	_water.draw_rect(Rect2(226, 620, 160, 14), Color("F2B63C"))
	_water.draw_style_box(KidUI.make_style(Color("BFE9F7"), Color("F2B63C"), 7, 18, 0), Rect2(274, 524, 64, 84))
	var left := 74.0 * (1.0 - 0.22 * (_level[0] + _level[1] + _level[2]))
	_water.draw_rect(Rect2(281, 531.0 + 70.0 - left * 0.94, 50, left * 0.94), Color("3FA9E0"))
	for i in 3:
		if _run_[i] > 0.0:                # drops of light run along the pipe to it
			for k in 9:
				var g := fmod(k / 9.0 + _t * 0.9, 1.0)
				var long: float = 470.0 - y + X[i] - 306.0
				var d: float = g * long
				var at := Vector2(306, 470.0 - d) if d < 470.0 - y else Vector2(306.0 + d - (470.0 - y), y)
				_water.draw_circle(at, 7.0, Color(0.74, 0.94, 1.0, 0.95 * _run_[i]), true, -1.0, true)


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
	stand_anywhere(X, 768.0)


func _keeps_tile() -> bool:
	return true


func _grow(_i: int, from: Vector2) -> void:
	var i := nearest(X, from.x)
	_wet[i] += 1
	var go := create_tween()
	go.tween_property(_valves[i], "rotation", _valves[i].rotation + TAU, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_open))
	go.tween_callback(func() -> void: _run_[i] = 1.0)
	go.tween_method(func(f: float) -> void: _level[i] = f, _level[i], minf(1.0, _wet[i] * 0.5), 0.9).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void: create_tween().tween_method(func(f: float) -> void: _run_[i] = f, 1.0, 0.0, 0.5))
	go.tween_callback(func() -> void: joy(Vector2(X[i], 400)))


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.4)
	on.tween_callback(func() -> void:      # (every pipe gets what it still wants)
		for i in _level.size():
			create_tween().tween_method(func(f: float) -> void: _level[i] = f, _level[i], 1.0, 0.7))
	on.tween_interval(0.4)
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
			_valves[i].rotation += delta * 1.6      # (the wheel below is a small turbine now)
