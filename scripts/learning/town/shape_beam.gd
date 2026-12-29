extends "res://scripts/learning/town/shape_build.gd"
## চাঁদের আলো (2.15) - the star lamp shines on the right, the ball of the moon stands dark on the left, three mirrors between them, a face under each. The right mirror turns by
## itself, the light runs over it to the moon, and the moon grows brighter every time.

const Lamp = preload("res://scripts/learning/town/shape_lamp.gd")
const MIRROR := preload("res://assets/premium/ui/play/T_TownMirror.webp")
const STAND := preload("res://assets/premium/ui/play/T_TownMirrorstand.webp")
const MOON := preload("res://assets/premium/ui/play/T_TownMoonball.webp")
const X := [1080.0, 830.0, 580.0]
const Y := 452.0
const FROM := Vector2(1290, 310)
const TO := Vector2(376, 326)

var _night: ColorRect
var _beam: Control
var _mirrors: Array[TextureRect] = []
var _moon: TextureRect
var _bright := 0.0
var _run := 0.0                        # how far the light has come (0 lamp, 1 mirror, 2 moon)
var _on := 1
var _t := 0.0


func _ready() -> void:
	game_title = "চাঁদের আলো"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_beam"
	done_wait = 2.7
	answer_size = Vector2(226, 141)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	fixed_places = true
	super._ready()


func _build_board() -> void:              # (no tray: the answers are the signs under the mirrors)
	var night := ColorRect.new()
	_night = night
	night.color = Color(0.02, 0.04, 0.14, 0.40)
	night.position = Vector2(-600, -400)
	night.size = Vector2(2800, 1800)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(night)
	_beam = Control.new()
	_beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_beam.draw.connect(_draw_beam)
	board.add_child(_beam)
	add_picture(Lamp.LAMP, Rect2(FROM - Vector2(66, 30), Vector2(150, 195)))
	_moon = add_picture(MOON, Rect2(TO - Vector2(104, 92), Vector2(208, 231)))
	for x: float in X:
		var mirror := add_picture(MIRROR, Rect2(x - 78, Y - 78, 156, 156))
		mirror.pivot_offset = Vector2(78, 78)
		add_picture(STAND, Rect2(x - 96, Y - 90, 192, 192))
		_mirrors.append(mirror)


func _word_rects() -> Array[Rect2]:
	return super() + ([board.get_transform() * Rect2(FROM - Vector2(80, 40), Vector2(180, 210))] as Array[Rect2])


func _start_round(question: Dictionary) -> void:
	super(question)
	for i in _answers.size():
		_answers[i].carries = false
		_answers[i].put(Vector2(X[i], 672))


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	_on = nearest(X, from.x)
	var mirror := _mirrors[_on]
	var go := create_tween()
	go.tween_property(mirror, "scale:x", 0.45, 0.3)
	go.tween_property(mirror, "scale:x", 0.82, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.parallel().tween_property(mirror, "rotation", 0.10, 0.3)
	go.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_sparkle))
	go.tween_property(self, "_run", 2.0, 0.7)
	go.tween_callback(func() -> void: joy(TO))
	go.tween_property(self, "_bright", (i + 1.0) / rounds_total, 0.5)
	go.tween_interval(0.35)
	go.tween_property(self, "_run", 0.0, 0.25)
	go.parallel().tween_property(mirror, "scale:x", 1.0, 0.25)
	go.parallel().tween_property(mirror, "rotation", 0.0, 0.25)


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(2.6)
	on.tween_callback(func() -> void: _doel.call("say", "sh_beam_done", "", 3.0))
	return 3.0


## At last the moon itself stands there, bright, and may be turned with a finger.
func _round_done() -> void:
	if _built < rounds_total or _go_on:
		super()
		return
	_retask("আঙুলে চাঁদটা ঘোরাও")
	for one in board.get_children():
		if one is Control and one != _night:
			create_tween().tween_property(one, "modulate:a", 0.0, 0.5)
			(one as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ball: Node3D = place.put("town_moonball", Vector3(0.0, 0.0, 4.6), 1.75, 0.0, stage.world)
	place.add_glow(Vector3(0.0, 2.3, 3.4), Vector2(8.0, 8.0), Color("FFF2C0"), false, null, 0.55)
	place.sparkle(Vector3(0.0, 2.4, 5.6), 26)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var hold_ := Control.new()
	hold_.position = Vector2(440, 215)
	hold_.size = Vector2(780, 540)
	hold_.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
			ball.rotation.y += (event as InputEventMouseMotion).relative.x * 0.012)
	board.add_child(hold_)
	create_tween().tween_property(ball, "rotation:y", 1.4, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
	_go_on.name = "Go"
	_go_on.position = Vector2(1080, 780)
	_go_on.pressed.connect(func() -> void:
		if _go_on.visible:
			_go_on.visible = false
			_round_done())
	board.add_child(_go_on)


var _go_on: Button


func right_move() -> Array:
	if _go_on:
		return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO] if _go_on.visible else ["", Vector2.ZERO, Vector2.ZERO]
	return super()


func _draw_beam() -> void:
	for k in 5:
		_beam.draw_circle(TO, 120.0 + 34.0 * k, Color(1.0, 0.95, 0.75, 0.085 * _bright), true, -1.0, true)
	# The ways the light could take, as pale dots: lamp, mirror, moon.
	for x: float in X:
		for one: Array in [[FROM, Vector2(x, Y)], [Vector2(x, Y), TO]]:
			for k in 11:
				var g := fmod(k / 11.0 + _t * 0.05, 1.0)
				_beam.draw_circle((one[0] as Vector2).lerp(one[1], g), 3.4, Color(1.0, 0.93, 0.66, 0.26), true, -1.0, true)
	if _run <= 0.0:
		return
	var mid := Vector2(X[_on], Y)
	for one: Array in [[FROM, mid, minf(1.0, _run)], [mid, TO, clampf(_run - 1.0, 0.0, 1.0)]]:
		if one[2] > 0.0:
			var end: Vector2 = (one[0] as Vector2).lerp(one[1], one[2])
			for wide: Array in [[34.0, 0.18], [18.0, 0.40], [7.0, 0.95]]:
				_beam.draw_line(one[0], end, Color(1.0, 0.92, 0.60, wide[1]), wide[0], true)
			for k in 6:                    # sparks that run along it
				var g := fmod(k / 6.0 + _t * 1.3, 1.0)
				if g < float(one[2]):
					_beam.draw_circle((one[0] as Vector2).lerp(one[1], g), 9.0, Color(1, 1, 0.92, 0.95), true, -1.0, true)
	if _run > 1.0:
		_beam.draw_circle(mid, 60.0, Color(1.0, 0.95, 0.70, 0.45), true, -1.0, true)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _beam == null:
		return
	_beam.queue_redraw()
	_night.color.a = lerpf(0.52, 0.04, _bright)      # (the whole terrace grows lighter with the moon)
	_moon.modulate = Color(0.42, 0.46, 0.66).lerp(Color(1.0, 0.99, 0.92), _bright)
