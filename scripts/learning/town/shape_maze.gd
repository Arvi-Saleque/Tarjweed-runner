extends "res://scripts/learning/town/shape_build.gd"
## কারিগরের গোলকধাঁধা (2.7) - a golden ball runs in a carved board. At every turning stand three little gates; Doel names one. The ball rolls the way the
## child touches: through the right gate it goes on, before a wrong one it stops and rolls back to the turning. At the end lies a piece
## of the door's ornament.

const WOOD := preload("res://assets/premium/ui/play/T_WoodBed.webp")
const PATTERN := preload("res://assets/premium/ui/play/T_TownPattern.webp")
const AT := Rect2(330, 226, 940, 660)
const TOP := Vector2(800, 316)
const GATES_Y := 690.0

var _ways: Control
var _ball: Control
var _bend: Array = [0.0, 0.0, 0.0]


func _ready() -> void:
	game_title = "কারিগরের গোলকধাঁধা"
	rounds = 6
	kinds = ["room"]
	tray_at = Rect2(420, 600, 760, 190)
	answer_art = ROOM
	answer_size = Vector2(150, 185)
	letter_at = Vector2(0.5, 0.58)
	letter_room = Vector2(0.62, 0.40)
	gap = 270.0
	first_line = "sh_maze"
	done_wait = 1.9
	fixed_places = true
	super._ready()


func _build_board() -> void:              # (no tray: the answers are gates on the board)
	add_picture(WOOD, AT)
	_ways = Control.new()
	_ways.size = BASE_SIZE
	_ways.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ways.draw.connect(_draw_ways)
	board.add_child(_ways)
	_ball = Control.new()
	_ball.size = Vector2(76, 76)
	_ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ball.draw.connect(func() -> void:
		var c := _ball.size * 0.5
		_ball.draw_circle(c + Vector2(5, 9), 33.0, Color(0, 0, 0, 0.28), true, -1.0, true)
		_ball.draw_circle(c, 33.0, Color("9A5F08"), true, -1.0, true)
		_ball.draw_circle(c, 30.0, Color("F2B63C"), true, -1.0, true)
		_ball.draw_circle(c - Vector2(5, 6), 20.0, Color("FFD978"), true, -1.0, true)
		_ball.draw_circle(c - Vector2(10, 12), 8.0, Color("FFFBE6"), true, -1.0, true))
	board.add_child(_ball)


## A point of way i (0 at the right); every round the ways wind otherwise.
func _way(i: int, f: float) -> Vector2:
	var to := Vector2(800.0 + gap * (1 - i), GATES_Y - 96.0)
	var at := TOP.lerp(to, f)
	return at + Vector2(sin(f * TAU) * float(_bend[i]), 0.0)


func _draw_ways() -> void:
	for wide: Array in [[74.0, Color("5A3218")], [58.0, Color("8A5630")], [44.0, Color("744524")]]:
		_ways.draw_line(Vector2(TOP.x, AT.position.y + 26.0), TOP, wide[1], wide[0], true)
		_ways.draw_circle(TOP, wide[0] * 0.5, wide[1], true, -1.0, true)
		for i in 3:
			var line := PackedVector2Array()
			for k in 41:
				line.append(_way(i, k / 40.0))
			_ways.draw_polyline(line, wide[1], wide[0], true)
			_ways.draw_circle(line[-1], wide[0] * 0.5, wide[1], true, -1.0, true)


func _start_round(question: Dictionary) -> void:
	for i in 3:
		_bend[i] = randf_range(26.0, 58.0) * (1.0 if (i + _round) % 2 == 0 else -1.0)
	_ways.queue_redraw()
	super(question)
	for tile in _answers:
		tile.carries = false
	_ball.move_to_front()
	var from := Vector2(TOP.x, AT.position.y + 10.0) - _ball.size * 0.5
	_ball.position = from
	_ball.scale = Vector2.ONE
	_ball.modulate.a = 1.0
	create_tween().tween_property(_ball, "position", TOP - _ball.size * 0.5, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _roll(i: int, upto: float, seconds: float, back: bool = false) -> Tween:
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		_ball.position = _way(i, f) - _ball.size * 0.5, upto if back else 0.0, 0.0 if back else upto, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return go


func _answer_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var i := _answers.find(tile)
	if _right(tile):
		super(tile)
		return
	_busy = true                       # (the ball tries it, and comes back)
	_roll(i, 0.92, 0.8).tween_callback(func() -> void:
		_busy = false
		super._answer_tile(tile)
		_busy = true
		_roll(i, 0.92, 0.7, true).tween_callback(func() -> void: _busy = false))


func _keeps_tile() -> bool:
	return true


func _grow(i: int, _from: Vector2) -> void:
	var right := 0
	for k in _answers.size():
		if _right(_answers[k]):
			right = k
	var gate := _answers[right]
	var go := _roll(right, 1.0, 1.0)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		joy(gate.middle()))
	go.tween_property(_ball, "position", gate.middle() - _ball.size * 0.5, 0.35)
	go.parallel().tween_property(_ball, "scale", Vector2.ONE * 0.5, 0.35)
	go.parallel().tween_property(_ball, "modulate:a", 0.0, 0.35)
	var part := AtlasTexture.new()         # (a piece of ornament for every gate, kept at the side)
	part.atlas = PATTERN
	part.region = Rect2(Vector2(256 * (i % 4), 256 * (i / 4)), Vector2(256, 256))
	var piece := add_picture(part, Rect2(gate.middle() - Vector2(40, 40), Vector2(80, 80)))
	piece.modulate.a = 0.0
	var fly := create_tween()
	fly.tween_interval(1.4)
	fly.tween_property(piece, "modulate:a", 1.0, 0.1)
	fly.tween_property(piece, "position", Vector2(1300, 250 + 88 * i), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
