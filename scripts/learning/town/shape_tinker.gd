extends "res://scripts/learning/town/shape_game.gd"
## আমি আবিষ্কারক (2.12) - no question and nothing wrong: the child turns the crank, opens the pipe, lights the lamp, as long as it likes, and goes on when it likes.

const Gears = preload("res://scripts/learning/town/shape_gears.gd")
const Tubes = preload("res://scripts/learning/town/shape_tubes.gd")
const Lamp = preload("res://scripts/learning/town/shape_lamp.gd")
const CRANK := preload("res://assets/premium/ui/play/T_TownCrank.webp")
const PIPE_AT := Rect2(955, 420, 140, 310)

var _things: Array[Tile] = []          # the crank, the wheel of the pipe, the lamp
var _cogs: Array[TextureRect] = []
var _paint: Control
var _night: ColorRect
var _go_on: Button
var _speed := 0.0
var _angle := 0.0
var _level := 0.0
var _full := false
var _lit: Array[float] = []
var _joined := 0.0
var _touched := {}
var _linked := false
var _t := 0.0


func _ready() -> void:
	game_title = "আমি আবিষ্কারক"
	super._ready()
	rounds_total = 1


func _under_head() -> bool:
	return true


func _build_board() -> void:
	_night = ColorRect.new()
	_night.color = Color(0.03, 0.05, 0.20, 0.0)
	_night.position = Vector2(-600, -400)
	_night.size = Vector2(2800, 1800)
	_night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_night)
	_paint = Control.new()
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paint.draw.connect(func() -> void:
		Lamp.shine(_paint, Lamp.EYE, _lit, _joined, _t)
		Tubes.pour(_paint, PIPE_AT, _level, Color("3FA9E0"), _t))
	board.add_child(_paint)
	for i in 3:
		var cog := add_picture(Gears.COG, Rect2(Gears.peg(i) - Gears.peg(1) + Vector2(480, 520) - Vector2(69, 69), Vector2(138, 138)))
		cog.pivot_offset = Vector2(69, 69)
		_cogs.append(cog)
	add_picture(Tubes.PIPE, PIPE_AT)
	for one: Array in [[CRANK, Vector2(150, 150), Vector2(480, 690), _turn], [Tubes.VALVE, Vector2(130, 130), Vector2(1025, 780), _open], [Lamp.LAMP, Vector2(164, 213), Lamp.EYE + Vector2(0, 96), _shine]]:
		var tile := Tile.new().setup(one[0], one[1])
		tile.put(one[2])
		tile.pressed.connect(one[3])
		board.add_child(tile)
		_things.append(tile)
	var link: Button = Kit.PillButton.new().setup("সব একসাথে", "blue", Vector2(300, 92), 40)
	link.name = "Link"
	link.position = Vector2(1130, 640)
	link.pressed.connect(func() -> void:
		if not _round_locked:
			_together(not _linked))
	board.add_child(link)
	_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
	_go_on.name = "Go"
	_go_on.position = Vector2(715, 780)
	_go_on.pressed.connect(func() -> void:
		if not _round_locked:
			_round_locked = true
			_round_done())
	board.add_child(_go_on)


func _start_round(_question: Dictionary) -> void:
	_busy = false
	_retask("যা খুশি চালিয়ে দেখো")


func _ask_again() -> void:
	ask("sh_tinker", "", 4.0)


## All together: the crank turns the gears, they open the water, the water feeds the lamp, the lamp makes the sky. Touched again: rest.
func _together(on: bool) -> void:
	_linked = on
	AudioManager.play_ui_sound(AudioManager.ui_open)
	if not on:
		create_tween().tween_property(self, "_speed", 0.0, 0.8)
		if _full:
			_open()
		if not _lit.is_empty():
			while _lit.size() < 8:
				_lit.append(1.0)
			_shine()
		return
	var run := create_tween()
	run.tween_callback(func() -> void:
		create_tween().tween_property(_things[0], "rotation", _things[0].rotation + TAU * 1.5, 1.6)
		create_tween().tween_property(self, "_speed", 3.0, 1.2))
	run.tween_interval(1.3)
	run.tween_callback(func() -> void:
		if _linked and not _full:
			_open())
	run.tween_interval(1.5)
	for k in 2:
		run.tween_callback(func() -> void:
			if _linked and _lit.size() < 8:
				_shine())
		run.tween_interval(0.9)


func _turn() -> void:
	_did("crank")
	AudioManager.play_impact()
	create_tween().tween_property(_things[0], "rotation", _things[0].rotation + TAU / 2.0, 0.4)
	create_tween().tween_property(self, "_speed", 0.0 if _speed > 4.0 else _speed + 1.8, 0.5)


func _open() -> void:
	_did("pipe")
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_full = not _full
	create_tween().tween_property(_things[1], "rotation", _things[1].rotation + (TAU if _full else -TAU), 0.8)
	create_tween().tween_property(self, "_level", 1.0 if _full else 0.0, 1.4).set_trans(Tween.TRANS_SINE)


## Every touch another star, then the sky; then out again.
func _shine() -> void:
	_did("lamp")
	if _lit.size() == 8:
		_lit.clear()
		create_tween().tween_property(self, "_joined", 0.0, 0.4)
		create_tween().tween_property(_night, "color:a", 0.0, 0.6)
		return
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	for k in 4:
		_lit.append(1.0)
	create_tween().tween_property(_night, "color:a", 0.42 if _lit.size() == 4 else 0.84, 0.7)
	if _lit.size() == 8:
		create_tween().tween_property(self, "_joined", 1.0, 1.2)


func _did(what: String) -> void:
	_touched[what] = true
	_doel.call("hide_help")
	stage.call("act", _child3d, "Celebrate", 1.0)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _paint == null:
		return
	_paint.queue_redraw()
	_angle += _speed * delta
	for i in _cogs.size():
		_cogs[i].rotation = Gears.turn_of(i, _angle)


func right_move() -> Array:
	if _busy or _round_locked or _round < 1:
		return ["", Vector2.ZERO, Vector2.ZERO]
	for k in 3:
		if not _touched.has(["crank", "pipe", "lamp"][k]) or k == 2 and _lit.size() < 8 and _t < 60.0:
			return ["tap", _things[k].middle(), Vector2.ZERO]
	return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO]
