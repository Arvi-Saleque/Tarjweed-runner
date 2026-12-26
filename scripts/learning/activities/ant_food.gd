extends "res://scripts/ui/mini_games/mini_game.gd"
## খাবার পৌঁছে দাও (stage 1.4) - from the side: an ant carries food home. The child
## draws a leaf out of its way, lays a stick over the wheel's rut, and opens two
## gates: of the stones that block the way the one whose letter is heard rolls off.
## Nothing can go wrong for the ant: it waits until the way is free.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const GestureLayerScript = preload("res://scripts/learning/activities/gesture_layer.gd")
## The way: [what, x]. The rut lies between 0.6 and 2.9.
const WAY := [["leaf", -5.6], ["gate", -3.0], ["stick", 1.75], ["gate", 4.7]]
const Z := 1.35

var stage: Control
var ants: Node3D
var gesture: Control
var _ant: Dictionary = {}
var _things: Dictionary = {}           # step -> node
var _at: int = 0
var _eye: float = -7.4
var _stones: Array[Node3D] = []
var _buttons_: Array[Button] = []
var _ids: Array[String] = []
var _stick_lies: bool = false
var _arrived: bool = false


func _ready() -> void:
	game_title = "খাবার পৌঁছে দাও"
	super._ready()
	rounds_total = 2
	gesture.connect("slip", note_slip)


func _choice_count() -> int:
	return mini(3, _pool.size())


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	ants = AntWorld.new()
	stage.world.add_child(ants)
	ants.fill(stage, 0)
	ants.clear_front(1.85)
	ants.lift = func(x: float, z: float) -> float:
		if _stick_lies and absf(z - Z) < 0.7 and x > -0.3 and x < 3.8:
			return maxf(ants.height(x, z), lerpf(ants.height(-0.3, Z), ants.height(3.8, Z), (x + 0.3) / 4.1) + 0.20)
		return NAN
	_ant = ants.add_ant(Vector3(-9.4, 0.0, Z), 1.35, PI * 0.5, "hold", true)
	ants.animals.ready_up()
	var leaf := stage.call("add_village", "big_leaf", ants.on_ground(WAY[0][1], Z) - Vector3(0.0, 0.12, 0.0), 1.05, PI * 0.5, ants) as MeshInstance3D
	leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_things[0] = leaf
	var stick := stage.call("add_village", "wood_stick", ants.on_ground(-0.9, 2.7) + Vector3(0.0, 0.05, 0.0), 1.04, 0.35, ants) as MeshInstance3D
	stick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_things[2] = stick
	gesture = GestureLayerScript.new()
	gesture.size = BASE_SIZE
	_aim()


func _build_header() -> void:
	super._build_header()
	_root.add_child(gesture)


## Seen from the side, a little ahead of the ant.
func _aim() -> void:
	stage.look(Vector3(_eye + 0.9, 2.15, Z + 7.0), Vector3(_eye + 0.9, 1.05, Z - 1.0), 36.0)


# =============================================================================
# Step by step along the way
# =============================================================================

func _next_round() -> void:
	if not is_inside_tree():
		return
	if _doel and _at == 0:
		_doel.call("set_home", Vector2(130, 330))
	if _at >= WAY.size():
		super._next_round()   # (nothing is left: the end)
		return
	var what := str(WAY[_at][0])
	var stop: float = float(WAY[_at][1]) - (1.75 if what != "stick" else 2.35)
	_round_locked = true
	ants.walk(_ant, [Vector2(stop, Z)], 2.1, _arrive.bind(what))


func _arrive(what: String) -> void:
	if not is_inside_tree():
		return
	match what:
		"leaf":
			_doel.call("say", "food_leaf", "", 3.0)
			_retask("পাতাটা সরাও")
			var leaf: Node3D = _things[0]
			var from: Vector2 = stage.call("project", leaf.position + Vector3(0.0, 0.7, 0.0))
			var to := from + Vector2(120.0, -330.0)
			var rest := leaf.position
			gesture.call("start_drag", from, Rect2(to - Vector2(70, 70), Vector2(140, 140)), func() -> void:
				var off := create_tween()
				off.tween_property(leaf, "position", leaf.position + Vector3(4.0, 5.0, -2.0), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
				off.parallel().tween_property(leaf, "rotation", Vector3(1.2, 2.4, 0.8), 0.8)
				_go_on(), func(p: Vector2) -> void:
				leaf.position = rest + (stage.call("before", p, 7.4) as Vector3) - (stage.call("before", from, 7.4) as Vector3)
				leaf.rotation.z = clampf((p.x - from.x) * 0.002, -0.5, 0.5), "grab", Color("FFC94A"))
		"stick":
			_doel.call("say", "food_stick", "", 3.4)
			_retask("কাঠি দিয়ে সেতু বানাও")
			var stick: Node3D = _things[2]
			var lie: Vector3 = Vector3(1.75, lerpf(ants.height(-0.3, Z), ants.height(3.8, Z), 0.5) - 0.02, Z)
			var from: Vector2 = stage.call("project", stick.position + Vector3(0.0, 0.2, 0.0))
			var to: Vector2 = stage.call("project", lie)
			var rest := stick.position
			gesture.call("start_drag", from, Rect2(to - Vector2(90, 60), Vector2(180, 120)), func() -> void:
				var down := create_tween()
				down.tween_property(stick, "position", lie, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
				down.parallel().tween_property(stick, "rotation", Vector3(0.0, 0.0, 0.02), 0.25)
				down.tween_callback(func() -> void:
					_stick_lies = true
					AudioManager.play_coin_sound()
					_go_on()), func(p: Vector2) -> void:
				var f := clampf(p.distance_to(from) / maxf(1.0, to.distance_to(from)), 0.0, 1.0)
				stick.position = rest.lerp(lie, f) + Vector3(0.0, 0.8 * sin(PI * f), 0.0)
				stick.rotation.y = lerpf(0.35, 0.0, f), "grab", Color("FFC94A"))
		"gate":
			if _round == 0:
				_doel.call("say", "food_gate", "", 3.6)
			_retask("শুনে পাথর সরাও")
			super._next_round()


func _go_on() -> void:
	_at += 1
	get_tree().create_timer(0.35).timeout.connect(_next_round)


## Three stones stand in the way, one behind the other's shoulder, each on its edge.
func _start_round(question: Dictionary) -> void:
	_clear_gate()
	_ids.assign(question.get("choices", []))
	var x: float = WAY[_at][1]
	for i in _ids.size():
		var stone := Node3D.new()
		ants.add_child(stone)
		var body := stage.call("add_village", "letter_stone", Vector3.ZERO, 1.05, 0.0, stone) as MeshInstance3D
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.rotation.x = PI * 0.5
		var letter := Letters3D.letter(letter_text(_ids[i]), Vector2(0.70, 0.60))
		var lay := Node3D.new()
		lay.position.z = 0.335
		lay.add_child(letter)
		stone.add_child(lay)
		stone.position = ants.on_ground(x + (float(i) - 0.5 * float(_ids.size() - 1)) * 1.42 + 0.55, Z) + Vector3(0.0, 0.64, 0.10 * (i % 2))
		_stones.append(stone)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.pressed.connect(_pick.bind(i))
		_root.add_child(button)
		_buttons_.append(button)
		stone.scale = Vector3.ONE * 0.05
		create_tween().tween_property(stone, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.10 * i)


func _pick(i: int) -> void:
	if _round_locked or _too_early() or i >= _stones.size():
		return
	var stone := _stones[i]
	if not _answer(_ids[i]):
		var no := create_tween()
		for a: float in [0.14, -0.12, 0.07, 0.0]:
			no.tween_property(stone, "rotation:z", a, 0.09)
		return
	ListenManager.play_letter_sound(_ids[i])
	_joy_at(_to_board(stage.get_global_transform() * (stage.call("project", stone.position) as Vector2)))
	ants.animals.play(_ant, "cheer")
	# The right one hops for joy and rolls away, and the others with it.
	var roll := create_tween()
	roll.tween_property(stone, "scale", Vector3.ONE * 1.15, 0.15)
	roll.tween_property(stone, "scale", Vector3.ONE, 0.2)
	roll.tween_interval(0.5)
	roll.tween_callback(func() -> void:
		for k in _stones.size():
			var one := _stones[k]
			var off := create_tween().set_parallel(true)
			off.tween_property(one, "position", one.position + Vector3(0.4, -0.35, -3.0 - 0.4 * k), 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).set_delay(0.08 * k)
			off.tween_property(one, "rotation:x", -1.3, 0.8).set_delay(0.08 * k)
			off.tween_property(one, "scale", Vector3.ONE * 0.3, 0.8).set_delay(0.08 * k))
	roll.tween_interval(0.9)
	roll.tween_callback(func() -> void:
		_clear_gate()
		_go_on())


func _clear_gate() -> void:
	for one in _stones:
		one.queue_free()
	for one in _buttons_:
		one.queue_free()
	_stones.clear()
	_buttons_.clear()
	_ids.clear()


func _finish() -> void:
	if _arrived:
		super._finish()
		return
	_arrived = true
	var d: Vector3 = ants.door
	ants.walk(_ant, [Vector2(d.x - 0.5, d.z + 1.6), Vector2(d.x, d.z + 0.3), Vector2(d.x + 0.1, d.z - 0.7)], 2.0, func() -> void: _ant["pos"] = Vector3(0, -60, 0))
	_doel.call("say", "food_home", "", 3.4)
	var from: Array = [stage.camera.position, Vector3(_eye + 0.9, 1.05, Z - 1.0)]
	var see := create_tween()
	see.tween_method(func(f: float) -> void: stage.look((from[0] as Vector3).lerp(d + Vector3(-1.9, 1.5, 5.6), f), (from[1] as Vector3).lerp(d + Vector3(0.0, 0.3, 0.0), f), lerpf(36.0, 40.0, f)), 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE)
	see.tween_interval(2.4)
	see.tween_callback(_finish)


func _process(delta: float) -> void:
	super._process(delta)
	if not _arrived:
		_eye = lerpf(_eye, (_ant["pos"] as Vector3).x + 0.6, 1.0 - exp(-3.0 * delta))
		_aim()
	for i in mini(_stones.size(), _buttons_.size()):
		var c: Vector2 = stage.call("project", _stones[i].position)
		_buttons_[i].position = c - Vector2(100, 100)
		_buttons_[i].size = Vector2(200, 200)


func _choice_control(letter_id: String) -> Control:
	var i := _ids.find(letter_id)
	return _buttons_[i] if i >= 0 and i < _buttons_.size() else null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	out.assign(_buttons_)
	return out
