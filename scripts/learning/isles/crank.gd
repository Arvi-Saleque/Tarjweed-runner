extends Control
## Crank - a wooden handle that the finger turns: round and round, or simply touched, touch by touch. It tells every quarter turn.

signal quarter
const ART := preload("res://assets/premium/ui/play/T_TownCrank.webp")
var angle := 0.0
var _art: TextureRect
var _held := false
var _last := 0.0
var _sum := 0.0
var _far := 0.0
var _t := 0.0
## No wooden handle is drawn: the finger turns something that stands there itself (the star key, 3.32); only rings call for it.
var bare := false


func setup(box: float) -> Control:
	size = Vector2(box, box)
	pivot_offset = size * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	_art = TextureRect.new()
	_art.texture = ART
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.size = size
	_art.pivot_offset = size * 0.5
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art.visible = not bare
	add_child(_art)
	return self


func _draw() -> void:
	if bare and not _held:
		for k in 2:
			var f := fmod(_t * 0.6 + 0.5 * k, 1.0)
			draw_arc(size * 0.5, size.x * (0.34 + 0.18 * f), 0.0, TAU, 48, Color(1.0, 0.86, 0.32, 0.9 * (1.0 - f)), 7.0, true)


func _process(delta: float) -> void:
	_t += delta
	if bare:
		queue_redraw()
	_art.rotation = lerp_angle(_art.rotation, angle, minf(1.0, delta * 9.0))
	scale = Vector2.ONE * (1.0 if _held else 1.0 + 0.04 * sin(_t * 4.0))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var at := (event as InputEventMouseButton).position - size * 0.5
		if (event as InputEventMouseButton).pressed:
			_held = true
			_last = at.angle()
			_sum = 0.0
			_far = 0.0
		elif _held:
			_held = false
			if _far < 0.35:                # (only touched: that is a quarter turn too)
				_turn()
	elif event is InputEventMouseMotion and _held:
		var now := ((event as InputEventMouseMotion).position - size * 0.5).angle()
		var step := absf(wrapf(now - _last, -PI, PI))
		_last = now
		_far += step
		_sum += step
		if _sum > PI * 0.5:
			_sum -= PI * 0.5
			_turn()


func _turn() -> void:
	angle = wrapf(angle + PI * 0.5, -PI, PI)
	AudioManager.play_ui_sound(AudioManager.ui_release)
	quarter.emit()
