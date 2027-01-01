extends "res://scripts/ui/mini_games/mini_game.gd"
## নিজে নৌকা চালাই (level 1.6) - the child rows itself: every stroke (a swipe, or the large paddle
## button) pushes the boat on, a finger on the water steers it. Leaves swing aside when it comes.
## Now and then two floating letters close the way: the one that is heard opens it. How well
## one steers is never a matter of letters: nothing is counted but the letter.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const FROM := -17.0
const MIDDLE := -2.1

var gates: Array[float] = [-10.6, -4.2, 2.2]   # where letters close the way (x)
var only: Array = []
var dusk: float = 0.35
var stage: Control
var place: Node3D
var _boat: Node3D
var _speed: float = 0.0
var _side: float = 0.0             # where the finger wants the boat (z)
var _gate: Array[Dictionary] = []  # {id, node, button}
var _leaves: Array[Node3D] = []
var _letters: Array[String] = []
var _order: Array[String] = []
var _swipe := Vector2.ZERO
var _waiting: bool = false         # a gate is before the boat
var _still: float = 0.0
var _strokes: int = 0
var _paddle: Button
var _water: Control
var _hand: Control


class Hand extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_hand", self, t)


func _ready() -> void:
	game_title = "নিজে নৌকা চালাই"
	_letters.assign(only if not only.is_empty() else pool_override.slice(0, 2))
	pool_override = _letters.duplicate()
	rounds_total = gates.size()
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Canal.build(stage)
	place.call("dusk", dusk)
	place.call("_still", 0.0)
	place.get("boat").visible = false
	_side = MIDDLE
	for k in 9:   # leaves on the way
		var x := FROM + 3.4 + 2.35 * k
		if gates.any(func(g: float) -> bool: return absf(g + 2.2 - x) < 1.3):
			continue
		var pad := stage.call("add_nature", "lily" if k % 2 == 0 else "lily_pad", Vector3(x, Canal.WATER_Y + 0.02, MIDDLE + [0.9, -1.0, 0.3, -0.6, 1.2][k % 5]), 1.0, 1.3 * k, place) as Node3D
		pad.set_meta("own", pad.position)
		_leaves.append(pad)
	place.call("bend", [1.0])   # (at the other end the eye begins: it would be in a tree)
	_boat = RowBoat.build(stage, place, Vector3(FROM, 0.0, MIDDLE), -PI * 0.5, 1.12)
	_water = Control.new()
	_water.size = BASE_SIZE
	_water.gui_input.connect(_on_water)
	_root.add_child(_water)
	_paddle = Kit.RoundButton.new().setup("green", 190.0, "s_arrow", 0.62)
	_paddle.name = "Paddle"
	_paddle.position = Vector2(1370, 660)
	_paddle.pressed.connect(_push)
	_root.add_child(_paddle)
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)
	_aim(1.0)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_scene3d = stage
		_doel3d = _boat.get("doel")
		_child3d = _boat.get("hero")
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(330, 800))
		_doel.set("bubble_offset", Vector2(-200, -190))).call_deferred()


# =============================================================================
# The way: strokes push, the finger steers
# =============================================================================

func _next_round() -> void:
	if _round >= rounds_total:
		super._next_round()
		return
	_waiting = false
	_retask("বৈঠা টেনে এগোও")


func _on_water(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_swipe = button.position
			_steer(button.position)
		else:
			_push()
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		_steer((event as InputEventMouseMotion).position)
		if (event as InputEventMouseMotion).position.distance_to(_swipe) > 170.0:   # a long pull is a stroke
			_swipe = (event as InputEventMouseMotion).position
			_push()


func _steer(at: Vector2) -> void:
	_side = clampf(MIDDLE + (at.x - 800.0) / 800.0 * 3.0, -4.1, 0.2)


func _push() -> void:
	if _waiting or _going_home:
		return
	_still = 0.0
	_strokes += 1
	_speed = minf(3.4, _speed + 1.5)
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/splash_small.ogg"), 0.2)


var _going_home: bool = false


# =============================================================================
# Two letters close the way
# =============================================================================

func _pick_correct() -> String:
	if _order.is_empty():
		_order = _letters.duplicate()
		_order.shuffle()
		_order.append(_letters.pick_random())
	return _order.pop_front()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": _letters.duplicate()}


func _start_round(question: Dictionary) -> void:
	_retask(_task_now())
	var order: Array = (question["choices"] as Array).duplicate()
	order.shuffle()
	var big := _medal_metres()
	var x: float = gates[_round - 1] + 2.6
	for i in order.size():
		var node := Node3D.new()
		node.position = Vector3(x, -1.6, MIDDLE + (0.5 * (order.size() - 1) - i) * (2.9 if order.size() == 2 else 1.75))
		node.rotation.y = -PI * 0.5
		place.add_child(node)
		place.call("put", "lotus_leaf", Vector3(0.0, 0.02, 0.0), 0.63 * big, 0.6 * i, node)
		var face := Node3D.new()
		face.rotation.x = PI * 0.5 - 0.24
		face.position.y = 0.98
		node.add_child(face)
		place.call("put", "leaf_medal", Vector3.ZERO, big, 0.0, face)
		var lay := Node3D.new()
		lay.rotation.x = -PI * 0.5
		lay.position.y = 0.097 * big
		lay.add_child(Letters3D.letter(letter_text(order[i]), Vector2(0.82, 0.76) * big))
		face.add_child(lay)
		if order.size() == 3 and i == 1:   # (the middle one further on and higher: the child sits before it)
			node.position.x += 1.5
			face.position.y += 0.85
		create_tween().tween_property(node, "position:y", Canal.WATER_Y, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		place.call("splash", Vector3(x, 0.0, node.position.z), 0.7)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.pressed.connect(_pick.bind(i))
		_root.add_child(button)
		_gate.append({"id": order[i], "node": node, "button": button})


func _medal_metres() -> float:
	return 1.34


func _task_now() -> String:
	return "শুনে হরফ ছোঁও"


func _there_line() -> String:
	return "row_there"


func _pick(i: int) -> void:
	if _round_locked or _too_early() or i >= _gate.size():
		return
	var one := _gate[i]
	var node: Node3D = one["node"]
	if not _answer(str(one["id"])):
		var no := create_tween()
		for a: float in [0.14, -0.12, 0.07, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.12)
		return
	ListenManager.play_letter_sound(str(one["id"]))
	place.call("sparkle", node.position + Vector3(-0.4, 1.1, 0.0), 22)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var gate := _gate.duplicate()
	_gate.clear()
	for k in gate.size():   # they float aside, the way is open
		var mark: Node3D = gate[k]["node"]
		(gate[k]["button"] as Button).queue_free()
		var aside := create_tween()
		aside.tween_interval(0.7)
		aside.tween_property(mark, "position:z", mark.position.z + (2.3 if mark.position.z > MIDDLE - 0.1 else -1.9), 1.0).set_trans(Tween.TRANS_SINE)
		if gate.size() > 2:                # (three: the outer ones would stand large before the eye)
			aside.tween_property(mark, "position:y", -2.6, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	get_tree().create_timer(1.5).timeout.connect(_round_done)


## Past the last letters to the bamboo.
func _finish() -> void:
	if _going_home or not mission_mode:
		super._finish()
		return
	_going_home = true
	_paddle.visible = false
	_doel.call("say", _there_line(), "", 3.0)
	_boat.call("go", [Vector3(5.2, 0.0, -2.6), Vector3(7.6, 0.0, -3.4)], 3.6, _finish)


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	if _boat == null:
		return
	if not _going_home:
		var stop: float = gates[mini(_round, gates.size() - 1)] if _round < rounds_total else 4.0
		if not _waiting:
			_speed = maxf(0.0, _speed - delta * 1.05)
			_boat.position.x = minf(stop, _boat.position.x + _speed * delta)
			var way := _side - _boat.position.z
			_boat.position.z += clampf(way, -1.0, 1.0) * delta * minf(1.0, 0.2 + _speed * 0.5)
			_boat.rotation.y = lerp_angle(_boat.rotation.y, -PI * 0.5 - clampf(way, -1.0, 1.0) * 0.28 * minf(1.0, _speed), minf(1.0, delta * 3.0))
			_boat.call("row", _speed * 2.4)
			if _boat.position.x >= stop - 0.02 and _round < rounds_total:
				_waiting = true
				_speed = 0.0
				_boat.call("row", 0.0)
				super._next_round()
	for pad in _leaves:   # they swing aside when the boat comes, and back
		var own: Vector3 = pad.get_meta("own")
		var away := own - _boat.position
		away.y = 0.0
		var near := clampf(1.0 - away.length() / 2.0, 0.0, 1.0)
		var to := own + Vector3(0.0, 0.0, signf(away.z + 0.01)) * near * 1.5
		pad.position = pad.position.lerp(Vector3(to.x, Canal.WATER_Y + 0.02 + 0.015 * sin(_clock * 1.4 + own.x), to.z), minf(1.0, delta * 3.0))
	_aim(minf(1.0, delta * 3.0))
	for one in _gate:
		var c: Vector2 = stage.call("project", (one["node"] as Node3D).position + Vector3(0.0, 1.0, 0.0))
		var button: Button = one["button"]
		var half := 170.0 if _gate.size() == 2 else 118.0
		button.position = c - Vector2(half, 170)
		button.size = Vector2(half * 2.0, 380)


var high: float = 2.7              # how high the eye is
var aim: float = 0.75              # and where it looks
var _eye := Vector3.ZERO

func _aim(k: float) -> void:
	_eye = _eye.lerp(Vector3(_boat.position.x, 0.0, lerpf(MIDDLE, _boat.position.z, 0.6)), k)
	stage.call("look", _eye + Vector3(-4.9, high, 0.0), _eye + Vector3(4.6, aim, 0.0), 44.0)


func _draw_hand(ci: Control, t: float) -> void:
	if _waiting or _going_home or _strokes > 2 or _still < 1.6 or _round_locked:
		return
	var at := _paddle.position + Vector2(95, 95)
	HandArt.draw_ripple(ci, at, fmod(t * 0.9, 1.0), 1.5)
	HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)


func _choice_control(letter_id: String) -> Control:
	for one in _gate:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = [_paddle]
	for one in _gate:
		out.append(one["button"])
	return out


func _mix_answers() -> int:
	return _mix_things(_gate)
