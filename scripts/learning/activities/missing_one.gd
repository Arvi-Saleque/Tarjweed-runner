extends "res://scripts/learning/activities/medals.gd"
## কোনটা হারিয়ে গেছে? (level 1.8) - signs with letters stand in a row by the water, read from the right. The child
## looks at them; then one turns its back. Which one was it? Three signs wait below. After two misses it
## turns round again. The row grows from three to five.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Pond = preload("res://scripts/learning/activities/pond_stage.gd")
const BASE := Vector3(-0.7, 0.20, 4.6)
const LONG: Array[int] = [3, 4, 4, 5]

var _row: Array[Dictionary] = []      # {id, node, face}
var _gone: int = -1


func _ready() -> void:
	game_title = "কোনটা হারিয়ে গেছে?"
	many = LONG.size()
	line_find = ""
	task_find = "কোনটা হারিয়ে গেছে?"
	for id in pool_override:
		asks[id] = "missing_ask"
	super._ready()


func _make_place() -> void:
	Pond.bare = Rect2(-5.0, 3.4, 10.4, 5.4)
	place = Canal.build(stage)
	Pond.bare = Rect2()
	place.set("view", [BASE + Vector3(0.35, 3.0, 8.8), BASE + Vector3(0.35, 1.15, -0.6), 40.0])
	stage.callv("look", place.get("view"))


func _seat() -> void:
	_doel.call("set_home", Vector2(130, 330))


func _make_question(_count: int) -> Dictionary:
	var all := _pool.duplicate()
	all.shuffle()
	var row: Array[String] = []
	for id: String in all:
		if row.size() < LONG[_round - 1]:
			row.append(id)
	_gone = randi() % row.size()
	var correct := row[_gone]
	_lay_row(row)
	# The answers: it, one that still stands there, and one that never did.
	var out := [correct, row[(_gone + 1) % row.size()]]
	for id: String in all:
		if out.size() < 3 and not row.has(id):
			out.append(id)
	out.shuffle()
	return {"correct": correct, "choices": out}


func _lay_row(ids: Array[String]) -> void:
	for one in _row:
		var old: Node3D = one["node"]
		var off := old.create_tween()
		off.tween_property(old, "scale", Vector3.ONE * 0.02, 0.25)
		off.tween_callback(old.queue_free)
	_row.clear()
	for i in ids.size():
		var node := Node3D.new()
		node.position = BASE + Vector3((0.5 * (ids.size() - 1) - i) * 1.62, 0.0, -0.9)
		place.add_child(node)
		place.call("put", "sign_pole", Vector3.ZERO, 1.02, 0.0, node)
		var turn := Node3D.new()
		turn.position = Vector3(0.0, 1.52, 0.10)
		node.add_child(turn)
		var plate := Letters3D.sign(stage, letter_text(ids[i]), 1.22)
		turn.add_child(plate)
		node.scale = Vector3.ONE * 0.05
		create_tween().tween_property(node, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.10 * i)
		_row.append({"id": ids[i], "node": node, "turn": turn, "plate": plate})


## First only looking: the longer the row, the longer it stays.
func _start_round(question: Dictionary) -> void:
	_set_marks([])
	_round_locked = true
	_retask("ভালো করে দেখো")
	_doel.call("say", "missing_look", "", 2.4)
	var token := _round
	await get_tree().create_timer(2.6 + 0.7 * _row.size()).timeout
	if not is_inside_tree() or token != _round:
		return
	_turn(false)
	await get_tree().create_timer(0.7).timeout
	if not is_inside_tree() or token != _round:
		return
	_round_locked = false
	_retask(task_find)
	_round_started = _clock
	_still = 0.0
	_set_marks(question["choices"])
	_say_current()


func _say_current() -> void:
	if not _round_locked:
		super._say_current()


## The sign shows its back, or its letter again.
func _turn(shown: bool) -> void:
	var one := _row[_gone]
	var turn: Node3D = one["turn"]
	var half := create_tween()
	half.tween_property(turn, "rotation:y", PI * 0.5, 0.22)
	half.tween_callback(func() -> void: (one["plate"] as Node3D).get_node("Letter").visible = shown)
	half.tween_property(turn, "rotation:y", 0.0, 0.26)
	AudioManager.play_ui_sound(AudioManager.ui_click)


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), BASE + Vector3((0.5 * (n - 1) - i) * 1.75, 0.62, 3.0))


func _medal_size() -> float:
	return 0.98


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var to: Vector3 = (_row[_gone]["node"] as Node3D).position + Vector3(0.0, 1.52, 0.45)
	var from := node.position
	var home := create_tween()
	home.tween_method(func(f: float) -> void: node.position = from.lerp(to, f) + Vector3(0.0, 0.6 * sin(PI * f), 0.0), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	home.tween_callback(func() -> void:
		node.visible = false
		_turn(true)
		place.call("sparkle", to, 20))
	home.tween_interval(1.5)
	home.tween_callback(_round_done)


func _give_hint() -> void:
	if _round_locked or _round_hinted:
		return
	super._give_hint()
	_turn(true)
