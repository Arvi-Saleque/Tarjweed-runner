extends "res://scripts/learning/isles/mk_make.gd"
## পাঁচ পাপড়ির ধাঁধা (3.22) - every place for a letter lies on a petal. When all stand in their order, the flower opens and a light goes out over the water.

const OPEN := preload("res://assets/premium/ui/play/T_GlowLily.webp")
var _ink: Control
var _flower: TextureRect


func _ready() -> void:
	game_title = "পাঁচ পাপড়ির ধাঁধা"
	first_line = "mk_petals"
	slots_at = Vector2(MID, 452.0)
	slot_gap = 184.0
	place_size = 146.0
	slots_room = 930.0
	at = "lake"
	super._ready()


func _build_board() -> void:
	super._build_board()
	_ink = Control.new()
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(_draw_petals)
	board.add_child(_ink)
	_flower = add_picture(OPEN, Rect2(MID - 330, 250, 660, 420))
	_flower.pivot_offset = Vector2(330, 360)
	_flower.modulate.a = 0.0


func _start_round(question: Dictionary) -> void:
	_flower.modulate.a = 0.0
	super._start_round(question)
	_ink.queue_redraw()


func _light_slot() -> void:
	super._light_slot()
	if _ink:
		_ink.queue_redraw()


## A petal behind every place; it gets its full colour when the letter is there, and unfolds while it does.
var _open_f: Array[float] = []             # how far petal i is open


func _petal(c: Vector2, lean: float, f: float, size_: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 41:
		var t := TAU * k / 40.0
		var tip := 1.0 if sin(t) > 0.0 else 1.0 + 0.55 * pow(-sin(t), 6.0)
		pts.append(c + Vector2(96.0 * cos(t) * lerpf(0.78, 1.0, f), 118.0 * sin(t) * tip) .rotated(lean) * size_)
	return pts


func _draw_petals() -> void:
	for i in _slots.size():
		if not is_instance_valid(_slots[i]) or _busy and _next == 0:
			return
		var c := _slots[i].middle()
		var lean := (i - (_slots.size() - 1) * 0.5) * -0.16
		var f: float = _open_f[i] if i < _open_f.size() else 0.0
		var pts := _petal(c, lean, f, 1.0)
		var soft := PackedVector2Array()
		for p in pts:
			soft.append(p + Vector2(0, 9))
		_ink.draw_colored_polygon(soft, Color(0.35, 0.10, 0.25, 0.16))
		var dark := Color("FFC2DD").lerp(Color("F0559E"), f)      # (dark at the foot, light at the tip)
		var light := Color("FFEAF3").lerp(Color("FFC4E0"), f)
		var hues := PackedColorArray()
		for p in pts:
			hues.append(dark.lerp(light, clampf((c.y + 118.0 - p.y) / 290.0, 0.0, 1.0)))
		_ink.draw_polygon(pts, hues)
		for v in 5:                            # veins from the foot to the tip
			var x := (v - 2) * 30.0
			_ink.draw_line(c + Vector2(x * 0.35, 104.0).rotated(lean), c + Vector2(x, -86.0 + 9.0 * absf(v - 2)).rotated(lean), Color(1, 1, 1, 0.20 + 0.16 * f), 5.0, true)
		_ink.draw_polyline(pts, Color("F0A8C8").lerp(Color("D8468C"), f), 5.0, true)


func _process(delta: float) -> void:
	super._process(delta)
	var moved := false
	for i in _slots.size():
		if i >= _open_f.size():
			_open_f.append(0.0)
		var to := 1.0 if i < _next else 0.0
		if absf(_open_f[i] - to) > 0.002:
			_open_f[i] = move_toward(_open_f[i], to, delta * 2.4)
			moved = true
	if moved and _ink:
		_ink.queue_redraw()


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	_slots.map(func(one: Tile) -> void: one.modulate.a = 0.0)
	create_tween().tween_property(_ink, "modulate:a", 0.0, 0.3)
	_flower.scale = Vector2(0.16, 0.42)
	_flower.modulate.a = 0.0
	create_tween().tween_property(_flower, "modulate:a", 1.0, 0.35)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	create_tween().tween_property(_flower, "scale", Vector2.ONE, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for k in 2:
		GlowIsle.bloom(place, (2 * _round + k) % 8)
	await wait(1.9)
	create_tween().tween_property(_ink, "modulate:a", 1.0, 0.1).set_delay(1.2)


func _all_done() -> void:
	await say("mk_petals_done", 2.6)
