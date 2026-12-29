extends "res://scripts/learning/activities/medals.gd"
## আমের ঝুড়ি (level 1.11) - baskets stand on the mat, each with a letter. A mango comes rolling and calls a
## name: it is carried (or sent with a touch) into the basket of that letter.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const VIEW := [Vector3(0.0, 3.5, 19.6), Vector3(0.0, 0.62, 11.6), 39.0]
const START := Vector3(0.0, 0.05, 14.35)

var _mango: Node3D
var _drag: bool = false
var _full: Dictionary = {}            # how many lie in a letter's basket
var _touch: Button


func _ready() -> void:
	game_title = "আমের ঝুড়ি"
	many = 6
	choices = 3
	task_find = "শুনে ঠিক ঝুড়িতে দাও"
	super._ready()


func _make_place() -> void:
	Garden.bare = Rect2(-5.0, 9.6, 10.4, 6.0)
	place = Garden.build(stage, false, true)
	Garden.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-3.9, 0.0, 12.8), 1.0, 1.35, "Squat")
	_touch = clear_button(func() -> void: pass)
	_touch.gui_input.connect(_on_mango)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.6, 0.0, 13.0), 2.1, 2.75)
	_doel.call("set_home", Vector2(1370, 620))
	_doel.set("bubble_offset", Vector2(-90, -260))


func _medal_size() -> float:
	return 0.80


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * 2.15, 0.04, 11.75))


func _carry(node: Node3D, _i: int, id: String) -> Node3D:
	place.call("put", "fruit_basket", Vector3.ZERO, 1.35, 0.0, node)
	for k in int(_full.get(id, 0)) + 2:
		place.call("put", "fruit_mango", Vector3(0.5 * sin(k * 2.4), 0.74 + 0.03 * k, 0.42 * cos(k * 1.9)), 1.5, k * 1.1, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 0.50, 1.06)
	on.rotation.x = -0.28
	node.add_child(on)
	return on


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_mango = Node3D.new()
	place.add_child(_mango)
	place.call("put", "fruit_mango", Vector3.ZERO, 2.1, 0.4, _mango)
	_mango.position = START + Vector3(4.6, 0.0, 0.3)
	var roll := create_tween()
	roll.tween_property(_mango, "position", START, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	roll.parallel().tween_property(_mango, "rotation:z", TAU, 0.9)


func _on_mango(event: InputEvent) -> void:
	if _mango == null or _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var at := _to_board((event as InputEventMouseButton).global_position)
		if (event as InputEventMouseButton).pressed:
			_drag = true
		elif _drag:
			_drag = false
			for i in _marks.size():
				var c: Vector2 = stage.call("project", (_marks[i]["node"] as Node3D).position + Vector3(0.0, 0.5, 0.0))
				if at.distance_to(c) < 190.0:
					_pick(i)
					if not _round_locked:
						_back()
					return
			_back()
	elif event is InputEventMouseMotion and _drag:
		_mango.position = stage.call("before", _to_board((event as InputEventMouseMotion).global_position), 6.4)


func _back() -> void:
	create_tween().tween_property(_mango, "position", START, 0.35).set_trans(Tween.TRANS_SINE)


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var id := str(_marks[i]["id"])
	_full[id] = int(_full.get(id, 0)) + 1
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var fruit := _mango
	_mango = null
	var from := fruit.position
	var to := node.position + Vector3(0.0, 0.90, 0.05)
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		fruit.position = from.lerp(to, f) + Vector3(0.0, 1.1 * sin(PI * f), 0.0)
		fruit.scale = Vector3.ONE * lerpf(1.0, 0.68, f), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		place.call("sparkle", to + Vector3(0.0, 0.2, 0.2), 16)
		AudioManager.play_coin_sound()
		fruit.reparent(node))
	fly.tween_property(node, "scale", Vector3(1.06, 0.92, 1.06), 0.1)
	fly.tween_property(node, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	fly.tween_interval(0.9)
	fly.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	if _mango and is_instance_valid(_mango):
		var c: Vector2 = stage.call("project", _mango.position + Vector3(0.0, 0.2, 0.0))
		_touch.position = c - Vector2(110, 110)
		_touch.size = Vector2(220, 220)
		_touch.visible = true
	else:
		_touch.visible = false


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _round == 1 and _mango and not _drag and _still > 3.0 and not _round_locked and not _marks.is_empty():
		var from: Vector2 = stage.call("project", _mango.position)
		var to: Vector2 = stage.call("project", (_marks[_marks.size() / 2]["node"] as Node3D).position)
		HandArt.draw(ci, from.lerp(to, smoothstep(0.1, 0.8, fmod(t * 0.4, 1.0))), 1.0, 1.0, 0.0)
