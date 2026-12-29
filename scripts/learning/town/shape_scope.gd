extends "res://scripts/learning/town/shape_build.gd"
## আকাশ দেখার নল (2.13) - through the round eye of the brass tube a part of the night is seen: stars, the moon, hills and the lit town. The child leads the tube with a
## finger, nearer or farther with two buttons, and finds the tablet that is asked for. (No glass and no zodiac: that age looked with the bare eye.) After a while a
## golden arrow says where to look.

const EYE := preload("res://assets/premium/ui/play/T_TownScope.webp")
const MAP := preload("res://assets/premium/ui/play/T_TownSkymap.webp")
const Lamp = preload("res://scripts/learning/town/shape_lamp.gd")
const AT := Vector2(830, 545)
const HOLE := 254.0
const LAND := Vector2(1900, 760)
const SPOTS := [Vector2(300, 350), Vector2(620, 250), Vector2(960, 390), Vector2(1290, 260), Vector2(1610, 370)]

var _pan: Control
var _focus := Vector2(950, 420)
var _near := 1.0
var _held := false
var _last := Vector2.ZERO
var _arrow: Control
var _got := 0
var _t := 0.0
var _falling: Control


func _ready() -> void:
	game_title = "আকাশ দেখার নল"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_scope"
	answer_size = Vector2(150, 150)
	fixed_places = true
	super._ready()


func _build_board() -> void:
	var night := ColorRect.new()
	night.color = Color(0.02, 0.04, 0.14, 0.45)
	night.position = Vector2(-600, -400)
	night.size = Vector2(2800, 1800)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(night)
	var hole := Control.new()
	hole.position = AT - Vector2(HOLE, HOLE)
	hole.size = Vector2(HOLE, HOLE) * 2.0
	hole.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	hole.draw.connect(func() -> void: hole.draw_circle(hole.size * 0.5, HOLE, Color("0B1238"), true, -1.0, true))
	hole.gui_input.connect(_on_hole)
	board.add_child(hole)
	_pan = Control.new()
	_pan.size = LAND
	_pan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pan.draw.connect(_draw_night)
	hole.add_child(_pan)
	var falling := Control.new()
	falling.mouse_filter = Control.MOUSE_FILTER_IGNORE
	falling.draw.connect(func() -> void:
		var g := fmod(_t, 7.0) / 0.9          # (one every seven seconds, high up, never over a tablet for long)
		if g < 1.0:
			var from := Vector2(300.0 + fmod(floorf(_t / 7.0) * 613.0, 1200.0), 60.0)
			var at := from + Vector2(330.0, 120.0) * g
			for k in 10:
				falling.draw_circle(at - Vector2(13.0, 4.7) * k, 5.0 - 0.45 * k, Color(1.0, 0.96, 0.78, (1.0 - k / 10.0) * (1.0 - g)), true, -1.0, true))
	_pan.add_child(falling)
	_falling = falling
	add_picture(EYE, Rect2(AT - Vector2(350, 350), Vector2(700, 700)))
	add_picture(MAP, Rect2(322, 700, 186, 186))
	_arrow = Control.new()
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.draw.connect(_draw_over)
	board.add_child(_arrow)
	for one: Array in [["+", Vector2(410, 440), 0.25], ["-", Vector2(410, 590), -0.25]]:
		var knob := new_tile("", one[1], 118.0, CHIP)
		var word := Kit.label(one[0], 76, Kit.GREEN)
		word.size = knob.size
		word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		word.position.y = -8.0
		knob.add_child(word)
		knob.pressed.connect(func() -> void:
			create_tween().tween_method(_zoom, _near, clampf(_near + float(one[2]), 0.75, 1.5), 0.25))
	_stand()


func _zoom(to: float) -> void:
	_near = to
	_stand()


func _stand() -> void:
	var r := Vector2(HOLE, HOLE) / _near
	_focus = _focus.clamp(r, LAND - r)
	_pan.scale = Vector2.ONE * _near
	_pan.position = Vector2(HOLE, HOLE) - _focus * _near


func _draw_night() -> void:
	_pan.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(LAND.x, 0), LAND, Vector2(0, LAND.y)]), PackedColorArray([Color("0A1036"), Color("0A1036"), Color("4A5CA8"), Color("4A5CA8")]))
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for k in 26:                         # a pale band right across, thick with small stars
		var g := k / 25.0
		_pan.draw_circle(Vector2(LAND.x * g, 430.0 - 330.0 * g + 40.0 * sin(k * 0.9)), 92.0 + 26.0 * sin(k * 1.7), Color(0.62, 0.66, 1.0, 0.035), true, -1.0, true)
	for k in 170:
		var g := dice.randf()
		_pan.draw_circle(Vector2(LAND.x * g, 430.0 - 330.0 * g + dice.randfn(0.0, 58.0)), dice.randf_range(0.8, 1.9), Color(0.86, 0.90, 1.0, dice.randf_range(0.25, 0.75)), true, -1.0, true)
	for k in 150:
		var tint: Color = [Color(1, 1, 0.92), Color(0.78, 0.88, 1.0), Color(1.0, 0.86, 0.70)][k % 3]
		_pan.draw_circle(Vector2(dice.randf() * LAND.x, dice.randf() * 520.0), dice.randf_range(1.2, 3.8), Color(tint, dice.randf_range(0.35, 0.95)), true, -1.0, true)
	for k in 11:
		Lamp.star_at(_pan, Vector2(90.0 + 177.0 * k, 70.0 + fmod(k * 271.0, 380.0)), 13.0, Color("FFE9A0"))
	_pan.draw_circle(Vector2(1460, 120), 58.0, Color("FFF2C8"), true, -1.0, true)
	_pan.draw_circle(Vector2(1434, 108), 50.0, Color("111A4A"), true, -1.0, true)
	for one: Array in [[Color("26357A"), 540.0, 70.0, 0.0042], [Color("1C2860"), 610.0, 54.0, 0.0071], [Color("141D49"), 690.0, 26.0, 0.012]]:
		var hills := PackedVector2Array([Vector2(0, LAND.y)])
		for k in 77:
			hills.append(Vector2(25.0 * k, float(one[1]) - float(one[2]) * (sin(25.0 * k * float(one[3])) + 0.5 * sin(25.0 * k * float(one[3]) * 2.3))))
		hills.append(Vector2(LAND.x, LAND.y))
		_pan.draw_colored_polygon(hills, one[0])
	for k in 16:                         # the town: domes and towers with their lights on
		var x := 60.0 + 118.0 * k + 30.0 * sin(k * 3.0)
		var tall := 60.0 + fmod(k * 37.0, 50.0)
		_pan.draw_rect(Rect2(x - 34, 680.0 - tall, 68, tall + 100), Color("2D3B80"))
		if k % 3 == 0:
			_pan.draw_circle(Vector2(x, 680.0 - tall), 34.0, Color("2C8E9C"), true, -1.0, true)
			_pan.draw_line(Vector2(x, 646.0 - tall), Vector2(x, 622.0 - tall), Color("F2B63C"), 4.0)
		for w in 2:
			_pan.draw_rect(Rect2(x - 20 + 26 * w, 696.0 - tall, 13, 22), Color("FFD36A"))


func _start_round(question: Dictionary) -> void:
	super(question)
	var spots := SPOTS.duplicate()
	spots.shuffle()
	for i in _answers.size():
		var tile := _answers[i]
		tile.carries = false
		tile.reparent(_pan, false)
		tile.put(spots[i])
		tile.gui_input.connect(_on_hole)      # (a finger that begins on a tablet leads the tube as well)


## Where something of the night stands on the board.
func _seen(at: Vector2) -> Vector2:
	return AT - Vector2(HOLE, HOLE) + _pan.position + at * _near


func _answer_tile(tile: Tile) -> void:
	if _seen(tile.middle()).distance_to(AT) < HOLE + 30.0:      # (what is outside the round eye is not there)
		super(tile)


func _on_hole(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed
		_last = _finger(event)
	elif event is InputEventMouseMotion and _held:
		_focus -= (_finger(event) - _last) / _near
		_last = _finger(event)
		_stand()


## Where the finger is on the board (a tablet under it moves along, so its own measure is no good).
func _finger(event: InputEvent) -> Vector2:
	return board.get_global_transform().affine_inverse() * (event as InputEventMouse).global_position


func _grow(_i: int, from: Vector2) -> void:
	var at := _seen(from)
	send(str(_current["correct"]), at, Vector2(415, 793), 0.30, func(tile: Tile) -> void:
		tile.queue_free()
		_got += 1
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		joy(Vector2(415, 793)))


func _all_done() -> float:
	_doel.call("say_next", "sh_scope_done", "", 2.8)
	return 2.0


func _draw_over() -> void:
	for i in _got:
		Lamp.star_at(_arrow, Vector2(415, 793) + Vector2.from_angle(-PI * 0.5 + TAU * i / 6.0) * 42.0, 15.0, Color("FFD75A"))
	var tile := _choice_control("") as Tile
	if tile == null or _round_locked or _busy or _clock - _round_started < 8.0:
		return
	var way := _seen(tile.middle()) - AT
	if way.length() < HOLE - 60.0:
		return
	var to := way.normalized()
	var tip := AT + to * (HOLE - 34.0 + 10.0 * sin(_t * 5.0))
	_arrow.draw_colored_polygon(PackedVector2Array([tip, tip - to * 58.0 + to.orthogonal() * 40.0, tip - to * 58.0 - to.orthogonal() * 40.0]), Color("FFD75A"))


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _arrow:
		_arrow.queue_redraw()
		_falling.queue_redraw()


func right_move() -> Array:
	var move := super()
	if move[0] == "":
		return move
	var way := _seen(move[1]) - AT
	if way.length() < HOLE - 80.0:
		return ["tap", AT + way, Vector2.ZERO]
	var from := AT + way.normalized() * 120.0
	return ["drag", from, from - way.limit_length(240.0)]
