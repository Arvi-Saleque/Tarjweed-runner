extends "res://scripts/learning/town/shape_hide.gd"
## বইয়ের ট্রেন (2.19) - the little wooden train of the library takes the six friends home. At every halt three stand on the platform: a friend, one that looks nearly like him, and
## one that is no friend of the six. Who is called gets in; when all six sit the train steams away.

const ENGINE := preload("res://assets/premium/ui/play/T_TownEngine.webp")
const WAGON := preload("res://assets/premium/ui/play/T_TownWagon.webp")

const WAGONS := 496.0
const WIDE := 300.0

var _train: Control
var _wheels := 0.0
var _smoke: Array = []                 # [at, how old]
var _air: Control


func _ready() -> void:
	game_title = "বইয়ের ট্রেন"
	super._ready()
	first_line = "sh_train"
	answer_size = Vector2(178, 254)
	_plan = _six_plan(1)


func _build_board() -> void:
	tray_at = Rect2(420, 260, 820, 260)
	gap = 290.0
	var rail := Control.new()
	rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.draw.connect(func() -> void:
		var stone := StyleBoxFlat.new()
		stone.bg_color = Color("E8D2A4")
		stone.border_color = Color("B98E54")
		stone.border_width_top = 10
		stone.set_corner_radius_all(14)
		rail.draw_style_box(stone, Rect2(410, 500, 860, 52))       # the platform
		for k in 26:
			rail.draw_rect(Rect2(200.0 + 50.0 * k, 866, 26, 18), Color("8A5A2E"))
		rail.draw_line(Vector2(180, 862), Vector2(1500, 862), Color("C98A1E"), 9.0))
	board.add_child(rail)
	_train = Control.new()
	_train.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_train)
	add_picture(ENGINE, Rect2(214, 646, 286, 218), _train)
	for k in 3:
		add_picture(WAGON, Rect2(WAGONS + WIDE * k, 576, WIDE, 290), _train)
	_air = Control.new()
	_air.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_air.draw.connect(func() -> void:
		for puff: Array in _smoke:
			_air.draw_circle(puff[0], 14.0 + 26.0 * float(puff[1]), Color(1, 1, 1, 0.55 * (1.0 - float(puff[1]))), true, -1.0, true))
	board.add_child(_air)


func _start_round(question: Dictionary) -> void:
	super(question)
	_open = true
	_retask({"isolated": "একা চেহারাটা ট্রেনে তোলো", "final": "শেষের চেহারাটা ট্রেনে তোলো"}[ListenManager.form_of(str(question["correct"]))])
	for tile in _answers:
		tile.visible = true
		tile.hop()


func _look_behind(_i: int) -> void:
	pass


func _grow(i: int, from: Vector2) -> void:
	var seat := Vector2(WAGONS + WIDE * (i / 2) + WIDE * (0.262 if i % 2 == 0 else 0.738), 660.0)
	send(str(_current["correct"]), from, seat, 0.77, func(tile: Tile) -> void:
		tile.reparent(_train)
		_train.move_child(tile, 0)             # (it sits behind its window)
		_sit(tile)
		AudioManager.play_impact()
		joy(seat)
		_puff(3))


func _puff(n: int) -> void:
	for k in n:
		_smoke.append([Vector2(290.0 + _train.position.x + randf_range(-10, 10), 640.0 - 22.0 * k), 0.12 * k])


func _all_done() -> float:
	var go := create_tween()
	go.tween_interval(1.3)
	go.tween_callback(func() -> void: _doel.call("say", "sh_train_done", "", 3.0))
	for i in 6:                              # everybody jumps once more, the engine puffs, and off they go
		go.tween_callback(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			if i < _found.size():
				_jump(_found[i])
			_puff(1))
		go.tween_interval(0.13)
	go.tween_callback(func() -> void: joy(Vector2(MID, 640)))
	go.tween_property(_train, "position:x", -1700.0, 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return 4.8


func _process(delta: float) -> void:
	super(delta)
	if _air == null:
		return
	for puff: Array in _smoke:
		puff[1] = float(puff[1]) + delta * 0.8
		puff[0] += Vector2(26.0, -44.0) * delta
	_smoke = _smoke.filter(func(puff: Array) -> bool: return float(puff[1]) < 1.0)
	if _train.position.x < -4.0 and _smoke.size() < 14:
		_puff(1)
	_air.queue_redraw()
	_train.position.y = 2.0 * sin(_t * 9.0) if _smoke.size() > 0 else 0.0


func _choice_control(_item: String) -> Control:
	for tile in _answers:
		if is_instance_valid(tile) and _right(tile):
			return tile
	return null
