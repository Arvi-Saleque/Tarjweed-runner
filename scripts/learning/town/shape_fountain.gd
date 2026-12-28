extends "res://scripts/learning/town/shape_build.gd"
## ফোয়ারার আট মুখ (2.11) - eight round fields in the wall of the great fountain are empty. Every tablet that is set wakes some water: after two a small stream,
## after four the whole basin, after six the lower bowl, after eight the top; then the sun makes a rainbow in it.

const FOUNTAIN := preload("res://assets/premium/ui/play/T_TownFountain.webp")
const AT := Rect2(330, 222, 1000, 461.5)
const MOUTH_Y := 577.0
const WATER := Color(0.80, 0.95, 1.0, 0.92)
const RAIN := ["E8505B", "F39C3D", "F7D44C", "5FBF6A", "3FA9D9", "3F63C8", "8A5BC4"]

var _bow: Control
var _water: Control
var _full := 0.0                       # how many mouths are awake (glides)
var _bow_on := 0.0
var _t := 0.0


func _ready() -> void:
	game_title = "ফোয়ারার আট মুখ"
	first_line = "sh_fountain"
	hides = ["town_fountain"]
	show_at = Vector2(440, 344)
	show_size = 180.0
	super._ready()


func _build_thing() -> void:
	_bow = _layer(_draw_bow)
	add_picture(FOUNTAIN, AT)
	_water = _layer(_draw_water)


func _layer(draws: Callable) -> Control:
	var node := Control.new()
	node.size = BASE_SIZE
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.draw.connect(draws)
	board.add_child(node)
	return node


## Mouth i, from the right to the left.
static func mouth(i: int) -> Vector2:
	return Vector2(830.0 + (3.5 - i) * 110.2, MOUTH_Y)


func _grow(i: int, from: Vector2) -> void:
	var item := str(_current["correct"])
	send(item, from, mouth(i), 0.60, func(tile: Tile) -> void:
		tile.queue_free()
		var set_ := new_tile("", mouth(i), 98.0, CHIP)
		set_.still = true
		set_.item = item
		set_.letter = make_letter(letter_text(item), set_.size * 0.5, Vector2(60, 54), Kit.INK)
		set_.add_child(set_.letter)
		AudioManager.play_impact()
		joy(mouth(i))
		create_tween().tween_property(self, "_full", i + 1.0, 0.8))


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.4)
	on.tween_callback(func() -> void:
		_doel.call("say", "sh_fountain_done", "", 3.4)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle))
	on.tween_property(self, "_bow_on", 1.0, 1.2)
	if _doel3d:                          # Doel flies once round the water
		var from := _doel3d.position
		stage.call("unbob", _doel3d)
		create_tween().tween_method(func(f: float) -> void:
			var a := f * TAU
			_doel3d.position = from + Vector3(-4.6 * (1.0 - cos(a)), 2.6 * sin(f * PI), -1.4 * sin(a))
			_doel3d.rotation.y = PI if f < 0.5 else 0.0, 0.0, 1.0, 3.4).set_delay(1.4).set_trans(Tween.TRANS_SINE)
	return 4.2


func _draw_bow() -> void:
	if _bow_on <= 0.0:
		return
	for k in 7:
		_bow.draw_arc(Vector2(1010, 640), 400.0 - 13.0 * k, PI, PI + PI * _bow_on, 60, Color(Color(RAIN[k]), 0.62), 13.5, true)


## A stream that leaps from `from` to `to`; `f` of it is there.
func _leap(from: Vector2, to: Vector2, high: float, f: float, wide: float) -> void:
	if f <= 0.02:
		return
	var way := PackedVector2Array()
	for k in 15:
		var g := f * k / 14.0
		way.append(from.lerp(to, g) - Vector2(0, high * 4.0 * g * (1.0 - g)))
	_water.draw_polyline(way, Color(0.36, 0.74, 0.90, 0.75), wide + 4.0, true)
	_water.draw_polyline(way, WATER, wide, true)
	for k in 3:
		var g := fmod(k / 3.0 + _t * 0.9, 1.0) * f
		_water.draw_circle(from.lerp(to, g) - Vector2(0, high * 4.0 * g * (1.0 - g)), wide * 0.62, Color.WHITE, true, -1.0, true)


func _draw_water() -> void:
	var part := func(n: float) -> float: return clampf((_full - (n - 1.0)), 0.0, 1.0)
	var rim := 474.0
	if _full > 0.0:                      # the water in the long basin
		_water.draw_line(Vector2(830 + 452, rim), Vector2(830 + 452 - 904.0 * minf(1.0, _full / 4.0), rim), Color("5CC3E0"), 9.0, true)
	for s: float in [1.0, -1.0]:
		_leap(Vector2(830 + s * 440, rim), Vector2(830 + s * 330, rim), 60.0, part.call(2.0), 7.0)
		for k in 3:
			_leap(Vector2(830 + s * (330 - 40 * k), rim), Vector2(830 + s * (250 - 40 * k), rim), 46.0 - 8.0 * k, part.call(4.0), 6.0)
		for k in 4:
			_leap(Vector2(830 + s * (226 - 46 * k), 388), Vector2(830 + s * (276 - 56 * k), rim), 10.0, part.call(6.0), 7.0)
		for k in 3:
			_leap(Vector2(830 + s * (112 - 40 * k), 300), Vector2(830 + s * (164 - 56 * k), 384), 12.0, part.call(8.0), 6.0)
			_leap(Vector2(830, 250), Vector2(830 + s * (96 - 30 * k), 296), 42.0 - 6.0 * k, part.call(8.0), 5.0)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _water:
		_water.queue_redraw()
		_bow.queue_redraw()
