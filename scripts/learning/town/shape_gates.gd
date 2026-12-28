extends "res://scripts/learning/town/shape_build.gd"
## বাগান বাঁচাও (2.10) - three beds lie dry behind three gates: flowers, a fruit tree, and the birds' water. On every gate stands a face; the right one is
## touched, its board goes up, and the water runs into the bed behind it. Twice for each: first the earth drinks, then all is green.

const GATE := preload("res://assets/premium/ui/play/T_TownGate.webp")
const BOARD_ := preload("res://assets/premium/ui/play/T_TownSluice.webp")
const BEDS := [preload("res://assets/premium/ui/rewards/R_flower_garden.png"), preload("res://assets/premium/ui/rewards/R_mango_tree.png"), preload("res://assets/premium/ui/rewards/R_lotus_pond.png")]
const DRY := Color(0.66, 0.50, 0.30)
const X := [1200.0, 830.0, 460.0]
const GATE_Y := 236.0

var _sluices: Array[TextureRect] = []
var _beds: Array[TextureRect] = []
var _wet: Array[int] = [0, 0, 0]
var _show: Array[float] = [0.0, 0.0, 0.0]   # how green each bed is now
var _ground: Control
var _flow := [0.0, 0.0, 0.0]
var _t := 0.0


func _ready() -> void:
	game_title = "বাগান বাঁচাও"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_gates"
	done_wait = 2.6
	answer_size = Vector2(166, 104)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	super._ready()


func _build_board() -> void:              # (no tray: the answers stand on the gates)
	_ground = Control.new()
	_ground.size = BASE_SIZE
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ground.draw.connect(_draw_ground)
	board.add_child(_ground)
	for i in 3:
		var bed := add_picture(BEDS[i], Rect2(X[i] - 130, 590, 260, 260))
		bed.pivot_offset = Vector2(130, 240)
		_beds.append(bed)
		_sluices.append(add_picture(BOARD_, Rect2(X[i] - 72, GATE_Y + 118, 144, 200)))
		add_picture(GATE, Rect2(X[i] - 128, GATE_Y + 58, 256, 283))


func _draw_ground() -> void:
	for i in 3:
		var bed := StyleBoxFlat.new()
		bed.bg_color = Color("B98E54").lerp(Color("6B4423"), minf(1.0, _show[i] * 2.0))
		bed.border_color = Color("E9D2A2")
		bed.set_border_width_all(12)
		bed.set_corner_radius_all(26)
		_ground.draw_style_box(bed, Rect2(X[i] - 160, 566, 320, 310))
		if _show[i] > 0.5:
			var grass := StyleBoxFlat.new()
			grass.bg_color = Color("7DBB4A")
			grass.bg_color.a = (_show[i] - 0.5) * 2.0
			grass.set_corner_radius_all(20)
			_ground.draw_style_box(grass, Rect2(X[i] - 146, 706, 292, 156))
		var f: float = _flow[i]
		if f > 0.0:                        # out of the gate, down and into the bed
			var top := Vector2(X[i], GATE_Y + 316)
			_ground.draw_line(top, top + Vector2(0, 110.0 * minf(1.0, f * 2.0)), Color("2B8FB8"), 110.0, false)
			_ground.draw_line(top, top + Vector2(0, 110.0 * minf(1.0, f * 2.0)), Color("5CC3E0"), 92.0, false)
			for k in 7:
				var g := fmod(k / 7.0 + _t * 0.8, 1.0)
				_ground.draw_circle(top + Vector2(-36.0 + 12.0 * k, 104.0 * g), 5.0, Color(1, 1, 1, 0.8), true, -1.0, true)


func _start_round(question: Dictionary) -> void:
	super(question)
	stand_where_needed(X, GATE_Y + 48.0, _wet, 2)


func _keeps_tile() -> bool:
	return true


func _grow(_i: int, from: Vector2) -> void:
	var i := nearest(X, from.x)
	_wet[i] += 1
	var board_ := _sluices[i]
	var shut := GATE_Y + 118.0
	var go := create_tween()
	go.tween_property(board_, "position:y", shut - 92.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_open))
	go.tween_method(func(f: float) -> void: _flow[i] = f, 0.0, 1.0, 0.5)
	go.tween_method(func(f: float) -> void: _show[i] = f, _show[i], _wet[i] * 0.5, 0.9)
	go.tween_callback(func() -> void:
		joy(_beds[i].position + Vector2(130, 150)))
	go.tween_method(func(f: float) -> void: _flow[i] = f, 1.0, 0.0, 0.3)
	go.tween_property(board_, "position:y", shut, 0.3)


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(2.2)
	on.tween_callback(func() -> void:
		_doel.call("say", "sh_gates_done", "", 3.0)
		joy(Vector2(830, 640)))
	return 2.8


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _ground == null:
		return
	_ground.queue_redraw()
	for i in _beds.size():
		var g: float = _show[i]
		_beds[i].modulate = DRY.lerp(Color.WHITE, g)
		_beds[i].scale = Vector2(lerpf(0.72, 1.0, g), lerpf(0.42, 1.0, g))
