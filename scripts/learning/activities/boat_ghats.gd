extends "res://scripts/ui/mini_games/mini_game.gd"
## সঠিক ঘাটে নৌকা নাও (level 1.6) - from behind the child, over its shoulder: two ghats lie on the
## far bank, over each hangs a letter. A letter is heard, the ghat is touched, and the child
## rows there itself. A wrong ghat: the boat only slows down and waits. Six rounds, each
## letter three times, the sides change.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HOME := Vector3(0.0, 0.0, 1.2)
const GHAT_Z := -5.7
const SIDE := 3.35
const VIEW := [Vector3(0.0, 2.75, 6.5), Vector3(0.0, 1.95, -3.4), 45.0]

var only: Array = []
var dusk: float = 0.2
var stage: Control
var place: Node3D
var _boat: Node3D
var _marks: Array[Dictionary] = []     # {id, node, button, x}
var _order: Array[String] = []
var _letters: Array[String] = []


func _ready() -> void:
	game_title = "সঠিক ঘাট"
	_letters.assign(only if not only.is_empty() else pool_override.slice(0, 2))
	pool_override = _letters.duplicate()
	rounds_total = 4
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Canal.build(stage)
	place.call("dusk", dusk)
	place.get("boat").visible = false
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	for heap: Node3D in place.get("bamboo"):
		heap.visible = false
	for lily: Node3D in place.get("lilies"):
		lily.visible = absf(lily.position.x) > 5.0
	for i in 2:
		var x := SIDE * (1.0 if i == 0 else -1.0)
		place.call("put", "dock", Vector3(x, 0.0, GHAT_Z - 0.9), 0.95, 0.0, place)
		_marks.append(_mark(i, x))
	_boat = RowBoat.build(stage, place, HOME, 0.0, 1.12)


## Over a ghat hangs the letter in its golden frame.
func _mark(i: int, x: float) -> Dictionary:
	var node := Node3D.new()
	node.position = Vector3(x, 2.45, GHAT_Z - 0.2)
	place.add_child(node)
	var face := Node3D.new()
	face.rotation.x = PI * 0.5 - 0.10
	node.add_child(face)
	place.call("put", "leaf_medal", Vector3.ZERO, 1.70, 0.0, face)
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.pressed.connect(_pick.bind(i))
	_root.add_child(button)
	return {"id": "", "node": node, "face": face, "button": button, "x": x, "lay": null}


func _write(mark: Dictionary, id: String) -> void:
	mark["id"] = id
	if mark["lay"]:
		(mark["lay"] as Node3D).queue_free()
	var lay := Node3D.new()
	lay.rotation.x = -PI * 0.5
	lay.position.y = 0.16
	lay.add_child(Letters3D.letter(letter_text(id), Vector2(1.40, 1.30)))
	(mark["face"] as Node3D).add_child(lay)
	mark["lay"] = lay


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_scene3d = stage
		_doel3d = _boat.get("doel")
		_child3d = _boat.get("hero")
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1290, 640))
		_doel.set("bubble_offset", Vector2(-40, -190))).call_deferred()


func _pick_correct() -> String:
	if _order.is_empty():
		for tries in 20:
			_order.clear()
			for k in 3:
				_order.append_array(_letters)
			_order.shuffle()
			var thrice := false
			for i in _order.size() - 2:
				thrice = thrice or (_order[i] == _order[i + 1] and _order[i] == _order[i + 2])
			if not thrice:
				break
	return _order.pop_front()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": _letters.duplicate()}


func _start_round(_question: Dictionary) -> void:
	var order := _letters.duplicate()
	order.shuffle()
	for i in 2:
		var mark := _marks[i]
		_write(mark, order[i])
		var node: Node3D = mark["node"]
		node.scale = Vector3.ONE * 0.2
		create_tween().tween_property(node, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _pick(i: int) -> void:
	if _round_locked or _too_early() or _boat_busy:
		return
	var mark := _marks[i]
	var x := float(mark["x"])
	if not _answer(str(mark["id"])):
		_boat_busy = true
		_boat.call("go", [Vector3(x * 0.32, 0.0, 0.1)], 1.1, func() -> void:
			_boat.call("go", [HOME + Vector3(0.0, 0.0, 0.05)], 1.2)
			create_tween().tween_property(_boat, "rotation:y", 0.0, 1.0)
			get_tree().create_timer(1.25).timeout.connect(func() -> void: _boat_busy = false))
		return
	_boat_busy = true
	_boat.call("go", [Vector3(x * 0.45, 0.0, -1.4), Vector3(x * 0.92, 0.0, GHAT_Z + 2.7)], 2.7, _arrived.bind(i))


var _boat_busy: bool = false


func _arrived(i: int) -> void:
	var mark := _marks[i]
	var node: Node3D = mark["node"]
	ListenManager.play_letter_sound(str(mark["id"]))
	place.call("sparkle", node.position + Vector3(0.0, 0.2, 0.5), 24)
	place.call("splash", _boat.position + Vector3(0.0, 0.0, -1.4), 0.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.4)
	var joy := create_tween()
	joy.tween_property(node, "scale", Vector3.ONE * 1.14, 0.18)
	joy.tween_property(node, "scale", Vector3.ONE, 0.25)
	joy.tween_interval(0.9)
	if _round < rounds_total:
		joy.tween_callback(func() -> void:   # round in a bow, back to the middle
			var side := signf(float(mark["x"]))
			_boat.call("go", [_boat.position + Vector3(-side * 1.6, 0.0, 0.7), Vector3(-side * 0.7, 0.0, 0.6), HOME], 2.3))
		joy.tween_interval(2.35)
		joy.tween_callback(func() -> void: _boat.rotation.y = wrapf(_boat.rotation.y, -PI, PI))
		joy.tween_property(_boat, "rotation:y", 0.0, 0.5)
	joy.tween_callback(func() -> void:
		_boat_busy = false
		_boat.rotation.y = wrapf(_boat.rotation.y, -PI, PI)
		_round_done())


## The eye follows the boat a little.
func _process(delta: float) -> void:
	super._process(delta)
	if _boat:
		var far := (_boat.position.z - HOME.z) * 0.42
		var side := _boat.position.x * 0.36
		stage.call("look", (VIEW[0] as Vector3) + Vector3(side, 0.0, far), (VIEW[1] as Vector3) + Vector3(side * 0.8, 0.0, far), VIEW[2])
	for mark in _marks:
		var c: Vector2 = stage.call("project", (mark["node"] as Node3D).position)
		var button: Button = mark["button"]
		button.position = c - Vector2(150, 150)
		button.size = Vector2(300, 400)


func _choice_control(letter_id: String) -> Control:
	for mark in _marks:
		if str(mark["id"]) == letter_id:
			return mark["button"]
	return null


func _avoid_controls() -> Array[Control]:
	return [_marks[0]["button"], _marks[1]["button"]] as Array[Control]


func _mix_answers() -> int:
	if randf() < 0.5:                      # (of two they stay or change: neither tells anything)
		return 0
	var ids := [str(_marks[0]["id"]), str(_marks[1]["id"])]
	for i in 2:
		_write(_marks[i], ids[1 - i])
		var node: Node3D = _marks[i]["node"]
		node.scale = Vector3.ONE * 0.4
		create_tween().tween_property(node, "scale", Vector3.ONE, MIX_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return 2
