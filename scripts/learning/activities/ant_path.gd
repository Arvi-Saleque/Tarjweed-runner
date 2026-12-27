extends "res://scripts/ui/mini_games/mini_game.gd"
## পাথরের পথ (stage 1.4) - from above: a little troop of ants wants to go home, and
## stones with letters lie before them, three side by side. The stone whose letter
## is heard turns to gold and the ants run on to it; a wrong one only wobbles. Every
## letter of the level comes once.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const FIRST_X := -6.7
const STEP := 1.55
const GAP := 1.52
const STONE := 1.04

var stage: Control
var ants: Node3D
var _troop: Array[Dictionary] = []
var _stones: Array[Node3D] = []
var _faces: Array[Vector3] = []
var _buttons_: Array[Button] = []
var _ids: Array[String] = []
var _order: Array[String] = []
var _eye: float = FIRST_X
var _home: bool = false


func _ready() -> void:
	game_title = "পাথরের পথ"
	super._ready()
	rounds_total = clampi(_pool.size(), 4, 7)
	_doel.call("set_home", Vector2(140, 790))


func _choice_count() -> int:
	return mini(3, _pool.size())


func _pick_correct() -> String:
	if _order.is_empty():
		_order = _pool.duplicate()
		_order.shuffle()
	return _order.pop_front()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	ants = AntWorld.new()
	stage.world.add_child(ants)
	ants.fill(stage, 0)
	ants.clear_front(1.75)
	for k in 5:
		_troop.append(ants.add_ant(Vector3(FIRST_X - 1.5 - 0.75 * k, 0.0, _mid(FIRST_X - 1.6) + 0.35 * (1 if k % 2 == 0 else -1)), 1.0 if k > 0 else 1.2, PI * 0.5, "idle", k % 2 == 1))
	ants.animals.ready_up()
	_aim()


## The middle of the ants' way at x (z).
func _mid(x: float) -> float:
	var way: Array[Vector3] = ants.way
	for i in way.size() - 1:
		if way[i].x <= x and way[i + 1].x >= x:
			return lerpf(way[i].z, way[i + 1].z, (x - way[i].x) / maxf(0.001, way[i + 1].x - way[i].x)) - 0.25
	return 0.0


func _aim() -> void:
	stage.look(Vector3(_eye + 0.5, 8.6, _mid(_eye) + 5.0), Vector3(_eye + 0.5, 0.0, _mid(_eye) - 1.25), 40.0)


func _start_round(question: Dictionary) -> void:
	_clear_stones()
	_ids.assign(question.get("choices", []))
	var x := FIRST_X + STEP * float(_round)
	for i in _ids.size():
		var z := _mid(x) + (float(i) - 0.5 * float(_ids.size() - 1)) * GAP
		var at: Vector3 = ants.on_ground(x + 0.12 * sin(i * 2.3 + _round), z)
		var stone := Node3D.new()
		ants.add_child(stone)
		var body := stage.call("add_village", "letter_stone", Vector3.ZERO, STONE, 0.4 * i, stone) as MeshInstance3D
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var letter := Letters3D.letter(letter_text(_ids[i]), Vector2(0.74, 0.62) * STONE)
		var lay := Node3D.new()
		lay.rotation.x = -PI * 0.5
		lay.position.y = 0.315 * STONE
		lay.add_child(letter)
		stone.add_child(lay)
		# Tilted a little to the eye, so that the letter is seen straight.
		stone.position = at + Vector3(0.0, 0.04, 0.0)
		stone.rotation.x = 0.42
		_stones.append(stone)
		_faces.append(at)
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
		for a: float in [0.16, -0.14, 0.08, 0.0]:
			no.tween_property(stone, "rotation:z", a, 0.09)
		return
	ListenManager.play_letter_sound(_ids[i])
	for k in _stones.size():
		if k != i:
			create_tween().tween_property(_stones[k], "scale", Vector3.ONE * 0.6, 0.4)
	var beat := create_tween()
	beat.tween_property(stone, "scale", Vector3.ONE * 1.15, 0.15)
	beat.tween_property(stone, "scale", Vector3.ONE, 0.25)
	_joy_at(_to_board(stage.get_global_transform() * (stage.call("project", stone.position) as Vector2)))
	# The leader first, the others in its steps, round the stone.
	var to := _faces[i]
	var x := to.x
	for k in _troop.size():
		var side := 0.42 * (1 if k % 2 == 0 else -1)
		var ant := _troop[k]
		get_tree().create_timer(0.14 * k).timeout.connect(func() -> void:
			if is_inside_tree():
				ants.walk(ant, [Vector2(x - 1.0, lerpf((ant["pos"] as Vector3).z, to.z, 0.7)), Vector2(x - 0.15 - 0.55 * k, to.z + 0.80 + side * 0.5)], 2.3))
	var on := create_tween()
	on.tween_property(self, "_eye", FIRST_X + STEP * float(_round) + 0.4, 1.3).set_trans(Tween.TRANS_SINE)
	on.tween_interval(0.35)
	on.tween_callback(_round_done)


func _clear_stones() -> void:
	for one in _stones:
		one.queue_free()
	for one in _buttons_:
		one.queue_free()
	_stones.clear()
	_buttons_.clear()
	_faces.clear()


## The last stone leads to the door.
func _finish() -> void:
	if _home or not mission_mode:
		super._finish()
		return
	_home = true
	_clear_stones()
	var d: Vector3 = ants.door
	for k in _troop.size():
		var ant := _troop[k]
		ants.walk(ant, [Vector2(d.x - 0.4, d.z + 1.4 + 0.3 * (k % 2)), Vector2(d.x, d.z + 0.3), Vector2(d.x + 0.1, d.z - 0.7)], 2.0 - 0.14 * k, func() -> void: ant["pos"] = Vector3(0, -60, 0))
	var from := _eye
	var see := create_tween()
	see.tween_method(func(f: float) -> void:
		var a := Vector3(from + 0.5, 8.6, _mid(from) + 5.0).lerp(d + Vector3(-1.6, 3.0, 6.2), f)
		stage.look(a, Vector3(from + 0.5, 0.0, _mid(from) - 1.25).lerp(d, f), 40.0), 0.0, 1.0, 2.0).set_trans(Tween.TRANS_SINE)
	see.tween_interval(2.6)
	see.tween_callback(_finish)


func _process(delta: float) -> void:
	super._process(delta)
	if not _home:
		_aim()
	for i in _stones.size():
		if i < _buttons_.size():
			var c: Vector2 = stage.call("project", _stones[i].position + Vector3(0.0, 0.25, 0.0))
			_buttons_[i].position = c - Vector2(112, 98)
			_buttons_[i].size = Vector2(224, 196)


func _choice_control(letter_id: String) -> Control:
	var i := _ids.find(letter_id)
	return _buttons_[i] if i >= 0 and i < _buttons_.size() else null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	out.assign(_buttons_)
	return out
