extends "res://scripts/learning/town/shape_build.gd"
## তারার লণ্ঠন (2.12) - the inventor's lamp throws a star on the ceiling for every tablet that is laid into it. With the eighth the stars join to a sailing boat, the
## room grows dark, and there is a sky inside the house. (A machine of our tale; no signs of the zodiac.)

const LAMP := preload("res://assets/premium/ui/play/T_TownStarlamp.webp")
const EYE := Vector2(830, 474)
## The boat of stars, and which of them are joined.
const SKY := [Vector2(1090, 372), Vector2(1000, 436), Vector2(640, 436), Vector2(560, 384), Vector2(800, 386), Vector2(800, 236), Vector2(1000, 356), Vector2(650, 350)]
const LINES := [[0, 1], [1, 2], [2, 3], [3, 4], [4, 0], [4, 5], [5, 6], [6, 4], [5, 7], [7, 4]]

var _night: ColorRect
var _light: Control
var _lit: Array[float] = []
var _joined := 0.0
var _t := 0.0


func _ready() -> void:
	game_title = "তারার লণ্ঠন"
	kinds = ["room", "who"]
	first_line = "sh_lamp"
	show_at = Vector2(420, 560)
	show_size = 168.0
	super._ready()


func _build_thing() -> void:
	_night = ColorRect.new()
	_night.color = Color(0.03, 0.05, 0.20, 0.30)
	_night.position = Vector2(-600, -400)
	_night.size = Vector2(2800, 1800)
	_night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_night)
	_light = Control.new()
	_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_light.draw.connect(func() -> void: shine(_light, EYE, _lit, _joined, _t))
	board.add_child(_light)
	add_picture(LAMP, Rect2(EYE.x - 82, EYE.y - 10, 164, 213))


static func star_at(on: Control, at: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array()
	for k in 10:
		points.append(at + Vector2.from_angle(-PI * 0.5 + PI * k / 5.0) * (r if k % 2 == 0 else r * 0.48))
	on.draw_colored_polygon(points, color)


## The beam of the lamp and what it throws on the ceiling.
static func shine(on: Control, eye: Vector2, lit: Array[float], joined: float, t: float) -> void:
	if joined > 0.0:                     # the whole ceiling is a sky
		for k in 90:
			var at := Vector2(fmod(k * 397.0, 2000.0) - 200.0, fmod(k * 211.0, 900.0) - 60.0)
			on.draw_circle(at, 1.6 + k % 3, Color(1, 1, 0.92, joined * (0.45 + 0.4 * sin(t * 1.4 + k))), true, -1.0, true)
	var bright := minf(1.0, lit.size() / 8.0)
	if bright > 0.0:
		on.draw_colored_polygon(PackedVector2Array([eye + Vector2(-16, 0), eye + Vector2(16, 0), Vector2(1200, 216), Vector2(460, 216)]), Color(0.72, 0.86, 1.0, 0.05 + 0.10 * bright))
	for one: Array in LINES:
		if joined > 0.0:
			var a: Vector2 = SKY[one[0]]
			on.draw_line(a, a.lerp(SKY[one[1]], joined), Color(1.0, 0.90, 0.55, 0.9), 5.0, true)
	for i in lit.size():
		on.draw_circle(SKY[i], 40.0 * lit[i], Color(1.0, 0.86, 0.40, 0.20))
		star_at(on, SKY[i], (24.0 + 3.0 * sin(t * 3.0 + i)) * lit[i], Color("FFD75A"))


func _grow(i: int, from: Vector2) -> void:
	send(str(_current["correct"]), from, EYE + Vector2(0, 120), 0.30, func(tile: Tile) -> void:
		tile.queue_free()
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		_lit.append(0.0)
		create_tween().tween_method(func(f: float) -> void: _lit[i] = f, 0.0, 1.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(_night, "color:a", 0.30 + 0.05 * (i + 1), 0.6)
		joy(SKY[i]))


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.4)
	on.tween_property(_night, "color:a", 0.90, 1.2)
	on.parallel().tween_callback(func() -> void:
		stage.call("act", _child3d, "Celebrate", 3.0)
		stage.call("act", _doel3d, "WingCelebrate", 2.0)
		# The eye goes up to the ceiling with the child's.
		var eye: Camera3D = stage.get("camera")
		if eye:
			create_tween().tween_property(eye, "rotation:x", eye.rotation.x + 0.16, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT))
	on.parallel().tween_property(self, "_joined", 1.0, 1.4)
	on.tween_callback(func() -> void: _doel.call("say", "sh_lamp_done", "", 3.4))
	return 6.0


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _light:
		_light.queue_redraw()
