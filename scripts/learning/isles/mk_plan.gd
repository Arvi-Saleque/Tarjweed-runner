extends "res://scripts/learning/isles/mk_check.gd"
## অসম্পূর্ণ নকশা (3.8) - in the blue book there is a plan of the hanging bridge, and parts of it are missing. Every question is another one (the first letter, the last, what is in
## it, which one is it); every right answer draws one part of the plan. Practice: one may try again.

const LINE := Color("1F5E8C")
const PARTS := ["posts", "ropes", "hangers", "deck", "winch"]
## Which plan: "bridge" (3.8) or "clock" (3.14).
var plan := "bridge"
var _sheet: Control
var _have := 0
var _part := 0.0


func _ready() -> void:
	practice = true
	practice_line = "mk_plan" if plan == "bridge" else "mk_plan_" + plan
	super._ready()
	assessment = false
	game_title = "অসম্পূর্ণ নকশা"


func _build_scene() -> void:
	if plan == "bridge":
		TownArea.next_state = {"cable": 1, "bridge": 0}
	super._build_scene()


func _build_board() -> void:
	super._build_board()
	_sheet = Control.new()
	_sheet.position = Vector2(330, 236)
	_sheet.size = Vector2(1000, 640)
	_sheet.pivot_offset = _sheet.size * 0.5
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.visible = false
	add_picture(preload("res://assets/premium/ui/play/T_TownBook.webp"), Rect2(-60, -10, 1120, 660), _sheet)
	var ink := Control.new()
	ink.name = "Ink"
	ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.draw.connect(_draw_plan.bind(ink))
	_sheet.add_child(ink)
	board.add_child(_sheet)


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	if _round == 1:                          # the book lies open while Doel tells what it is about
		board.move_child(_sheet, -1)
		_busy = true
		_sheet.visible = true
		KidUI.pop_in(_sheet)
		await wait(3.6)
		if _busy:
			_sheet.visible = false
			_busy = false


func _right_one(_tile: Tile) -> void:
	await wait(0.8)
	board.move_child(_sheet, -1)
	_sheet.visible = true
	KidUI.pop_in(_sheet)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var ink := _sheet.get_node("Ink") as Control
	var grow := create_tween()
	grow.tween_method(func(f: float) -> void:
		_part = f
		ink.queue_redraw(), 0.0, 1.0, 1.1)
	await grow.finished
	_have += 1
	_part = 0.0
	ink.queue_redraw()
	if _round == rounds_total and is_inside_tree():
		await say("mk_plan_done" if plan == "bridge" else "mk_plan_" + plan + "_done", 2.4)
	else:
		await wait(0.7)
	_sheet.visible = false


## How far part k is drawn: 0 only a hint of it, 1 all.
func _far(k: int) -> float:
	return 1.0 if k < _have else (_part if k == _have else 0.0)


func _hue(k: int) -> Color:
	return Color(LINE, lerpf(0.16, 1.0, _far(k)))


func _curve(f: float, low: float) -> Vector2:
	return Vector2(lerpf(170.0, 830.0, f), low + 110.0 * sin(f * PI))


## The water clock from the side: bowl above, outlet with drops, bowl below, float, dial with its pointer.
func _draw_clock(ink: Control) -> void:
	for x: float in [330.0, 590.0]:
		ink.draw_line(Vector2(x, 130), Vector2(x, 520), Color(LINE, 0.55), 9.0, true)
	ink.draw_line(Vector2(290, 524), Vector2(630, 524), Color(LINE, 0.55), 14.0, true)
	for one: Array in [[0, 190.0], [2, 390.0]]:
		var c := Vector2(460, one[1])
		ink.draw_arc(c, 104.0, 0.0, PI, 34, _hue(one[0]), 9.0, true)
		ink.draw_line(c - Vector2(110, 0), c + Vector2(110, 0), _hue(one[0]), 7.0, true)
		if _far(one[0]) > 0.0:
			var wet := PackedVector2Array()
			for k in 19:
				wet.append(c + Vector2.from_angle(0.22 + (PI - 0.44) * k / 18.0) * 94.0)
			ink.draw_colored_polygon(wet, Color(0.30, 0.68, 0.90, 0.75 * _far(one[0])))
	ink.draw_line(Vector2(460, 294), Vector2(460, 314), _hue(1), 13.0, true)
	for k in 3:
		ink.draw_circle(Vector2(460, 330 + 22 * k), 6.0, Color(Color("3FA9DC"), lerpf(0.15, 1.0, _far(1))), true, -1.0, true)
	ink.draw_line(Vector2(410, 414), Vector2(510, 414), Color(Color("E0A02A"), lerpf(0.18, 1.0, _far(3))), 17.0, true)
	ink.draw_line(Vector2(500, 410), Vector2(500, 350), Color(Color("E0A02A"), lerpf(0.18, 1.0, _far(3))), 7.0, true)
	var d := Vector2(760, 300)
	ink.draw_arc(d, 82.0, 0.0, TAU, 44, _hue(4), 9.0, true)
	for k in 12:
		ink.draw_circle(d + Vector2.from_angle(TAU * k / 12.0) * 62.0, 4.5, _hue(4), true, -1.0, true)
	ink.draw_line(d, d + Vector2.from_angle(-PI * 0.5 + _far(4) * 1.1) * 52.0, _hue(4), 9.0, true)


func _draw_plan(ink: Control) -> void:
	if plan == "clock":
		_draw_clock(ink)
		return
	var up := 230.0
	var down := 340.0
	for x: float in [170.0, 830.0]:            # the posts and the banks
		ink.draw_line(Vector2(x, 176), Vector2(x, 420), _hue(0), 16.0, true)
		ink.draw_polyline(PackedVector2Array([Vector2(x - 78, 420), Vector2(x + 40, 420), Vector2(x + (30 if x < 500 else -30), 500)]) if x < 500 else PackedVector2Array([Vector2(x + 78, 420), Vector2(x - 40, 420), Vector2(x - 30, 500)]), _hue(0), 7.0, true)
	for k in 20:                               # the ropes
		if k / 20.0 < maxf(_far(1), 0.0) or _far(1) == 0.0:
			ink.draw_line(_curve(k / 20.0, up - 30.0), _curve((k + 1) / 20.0, up - 30.0), _hue(1), 9.0, true)
	for k in range(1, 10):                     # what the way hangs on
		if k / 10.0 <= _far(2) or _far(2) == 0.0:
			ink.draw_line(_curve(k / 10.0, up - 30.0), _curve(k / 10.0, down - 10.0), _hue(2), 5.0, true)
	for k in 12:                               # the boards
		if k / 12.0 < _far(3) or _far(3) == 0.0:
			var a := _curve((k + 0.12) / 12.0, down)
			var b := _curve((k + 0.88) / 12.0, down)
			ink.draw_line(a, b, Color(Color("B9803F"), lerpf(0.18, 1.0, _far(3))), 17.0, true)
	var c := Vector2(300, 400)                 # the winch
	ink.draw_arc(c + Vector2(-170, 92), 44.0, 0.0, TAU, 30, _hue(4), 9.0, true)
	ink.draw_line(c + Vector2(-170, 92), c + Vector2(-170 + 62.0 * cos(_far(4) * TAU), 92 + 62.0 * sin(_far(4) * TAU)), _hue(4), 9.0, true)
	ink.draw_circle(c + Vector2(-170, 92), 9.0, _hue(4), true, -1.0, true)
