extends "res://scripts/learning/town/shape_build.gd"
## পানির পথ (2.10) - the garden from above: water waits at the spring, and six stones are missing in the channel to the great wheel. All stones have one
## form. Every right one is laid by itself into the next gap, and the water runs on to the one after it; at last it comes to the wheel.

const STONE := preload("res://assets/premium/ui/play/T_TownCanaltile.webp")
const WHEEL := preload("res://assets/premium/ui/play/T_TownWaterwheel.webp")
const FIELD := Rect2(300, 222, 1060, 452)
const PATH := [Vector2(1340, 300), Vector2(1130, 300), Vector2(1130, 420), Vector2(930, 420), Vector2(930, 300), Vector2(700, 300), Vector2(700, 560), Vector2(520, 560)]
const GAPS := [0.10, 0.25, 0.40, 0.55, 0.70, 0.87]      # where the stones are missing, along the way
const HALF := 0.029

var _ground: Control
var _wheel: TextureRect
var _length := 0.0
var _run := 0.0                        # how far the water has come (0..1)
var _t := 0.0


func _ready() -> void:
	game_title = "পানির পথ"
	rounds = 6
	answer_art = STONE
	answer_size = Vector2(158, 158)
	letter_room = Vector2(0.52, 0.44)
	show_at = Vector2(420, 330)
	show_size = 168.0
	first_line = "sh_canal"
	for i in PATH.size() - 1:
		_length += (PATH[i] as Vector2).distance_to(PATH[i + 1])
	super._ready()


func _build_thing() -> void:
	_ground = Control.new()
	_ground.size = BASE_SIZE
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ground.draw.connect(_draw_ground)
	board.add_child(_ground)
	_wheel = add_picture(WHEEL, Rect2(310, 450, 220, 220))
	_wheel.pivot_offset = Vector2(110, 110)
	_run = GAPS[0] - HALF


func _point(f: float) -> Vector2:
	var left := clampf(f, 0.0, 1.0) * _length
	for i in PATH.size() - 1:
		var long := (PATH[i] as Vector2).distance_to(PATH[i + 1])
		if left <= long:
			return (PATH[i] as Vector2).lerp(PATH[i + 1], left / long)
		left -= long
	return PATH[-1]


## The way from a to b as a line that keeps its corners.
func _part(a: float, b: float) -> PackedVector2Array:
	var out := PackedVector2Array([_point(a)])
	var at := 0.0
	for i in range(1, PATH.size() - 1):
		at += (PATH[i - 1] as Vector2).distance_to(PATH[i]) / _length
		if at > a + 0.001 and at < b - 0.001:
			out.append(PATH[i])
	out.append(_point(b))
	return out


func _line(points: PackedVector2Array, color: Color, wide: float) -> void:
	_ground.draw_polyline(points, color, wide, true)
	for i in range(1, points.size() - 1):
		_ground.draw_rect(Rect2(points[i] - Vector2.ONE * wide * 0.5, Vector2.ONE * wide), color)


func _draw_ground() -> void:
	var lawn := StyleBoxFlat.new()
	lawn.bg_color = Color("C9B46C").lerp(Color("7DBB4A"), float(_built) / rounds_total)      # (the grass grows green as the water comes)
	lawn.border_color = Color("8C6A33")
	lawn.set_border_width_all(10)
	lawn.set_corner_radius_all(34)
	_ground.draw_style_box(lawn, FIELD)
	for i in 26:
		var p := FIELD.position + Vector2(40.0 + 137.0 * (i % 8) + 60.0 * (i / 8 % 2), 60.0 + 112.0 * (i / 8))
		_ground.draw_circle(p, 9.0, lawn.bg_color.darkened(0.10))
	var from := 0.0
	var pieces: Array = []
	for i in GAPS.size():                  # the stones that are there
		pieces.append([from, float(GAPS[i]) - HALF])
		if i < _built:
			pieces.append([float(GAPS[i]) - HALF, float(GAPS[i]) + HALF])
		from = float(GAPS[i]) + HALF
	pieces.append([from, 1.0])
	for one: Array in pieces:
		_line(_part(one[0], one[1]), Color("A98A5C"), 74.0)
	for one: Array in pieces:
		_line(_part(one[0], one[1]), Color("F0DDB4"), 64.0)
	for one: Array in pieces:
		_line(_part(one[0], one[1]), Color("9A8259"), 40.0)
	for i in range(_built, GAPS.size()):   # bare earth where a stone is missing; the next one shines
		var c := _point(GAPS[i])
		var box := Rect2(c - Vector2(34, 34), Vector2(68, 68))
		_ground.draw_rect(box, Color("8A6A3E"))
		if i == _built:
			_ground.draw_rect(box.grow(4.0 + 4.0 * sin(_t * 4.0)), Color("FFE08A"), false, 7.0)
	if _run > 0.01:
		_line(_part(0.0, _run), Color("2B8FB8"), 34.0)
		_line(_part(0.0, _run), Color("5CC3E0"), 24.0)
		for k in 40:                       # light that runs along on it
			var f := fmod(k * 0.05 + _t * 0.05, 1.0)
			if f < _run:
				_ground.draw_circle(_point(f) + Vector2(sin(k * 2.0) * 7.0, cos(k * 3.0) * 7.0), 4.5, Color(1, 1, 1, 0.75), true, -1.0, true)
	_ground.draw_circle(PATH[0] - Vector2(6, 0), 52.0, Color("A98A5C"), true, -1.0, true)
	_ground.draw_circle(PATH[0] - Vector2(6, 0), 44.0, Color("5CC3E0"), true, -1.0, true)


func _start_round(question: Dictionary) -> void:
	super(question)
	_ground.queue_redraw()


func _grow(i: int, from: Vector2) -> void:
	var to := _point(GAPS[i])
	send(str(_current["correct"]), from, to, 0.44, func(tile: Tile) -> void:
		AudioManager.play_impact()
		joy(to)
		var melt := create_tween()
		melt.tween_interval(0.35)
		melt.tween_property(tile, "modulate:a", 0.0, 0.3)
		melt.tween_callback(tile.queue_free)
		var upto: float = 1.0 if i == GAPS.size() - 1 else float(GAPS[i + 1]) - HALF
		create_tween().tween_property(self, "_run", upto, 0.9).set_trans(Tween.TRANS_SINE))


func _all_done() -> float:
	var turn := create_tween()
	turn.tween_interval(1.4)
	turn.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		_doel.call("say", "sh_canal_done", "", 3.0)
		joy(Vector2(420, 560)))
	turn.tween_property(_wheel, "rotation", -0.7, 1.8).set_trans(Tween.TRANS_BACK)
	return 3.4


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _ground:
		_ground.queue_redraw()
