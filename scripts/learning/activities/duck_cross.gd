extends "res://scripts/learning/activities/medals.gd"
## হাঁসের ছানা পার করি (level 1.5) - a duckling has stayed behind on this bank, its mother calls from over
## there. Leaves with letters float before it, row by row; the leaf whose name is heard carries it on. A wrong
## leaf only dips; the duckling sits on its own and waits. Nobody ever falls into the water.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const VIEW := [Vector3(0.0, 7.2, 9.4), Vector3(0.0, 0.35, -1.7), 41.0]
const ROWS: Array[float] = [1.15, -0.35, -1.85, -3.30, -4.70]

## Letters from before, for the rounds in which they come back.
var extra: Array = []
var _duck: Node3D
var _mother: Dictionary = {}
var _new: Array[String] = []
var _home: bool = false
var _hop_from := Vector3(0.0, 0.0, 2.7)


func _ready() -> void:
	game_title = "হাঁসের ছানা পার করি"
	if not only.is_empty():
		_new.assign(only)
	else:
		_new = pool_override.duplicate()
	only = _new + extra
	many = ROWS.size()
	line_find = ""
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	for lily: Node3D in place.get("lilies"):   # the middle belongs to the letters
		lily.visible = absf(lily.position.x) > 4.6
	_hero = place.call("add_hero", Vector3(-3.3, 0.2, 3.2), PI - 0.5, 1.15)
	_hop_from.y = place.call("ground", 0.0, 2.7)
	_duck = place.call("critter", "duckling", _hop_from, 2.1, place)
	_duck.rotation.y = PI * 0.5
	_mother = place.get("life").call("add", "duck", Vector3(1.0, 0.24, -6.3), "stay", {"clips": ["idle"], "first": "idle", "yaw": 0.0, "size": 1.9})
	place.get("life").call("ready_up")


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(1.75, 0.2, 3.7), 1.9, 2.1)
	_doel.call("set_home", Vector2(1370, 640))
	_doel.set("bubble_offset", Vector2(-90, -250))


## New, new, one from before, new, one from before.
func _pick_correct() -> String:
	var from: Array = extra if _round in [3, 5] and not extra.is_empty() else _new
	if _round == 1:
		_order = _new.duplicate()
		_order.shuffle()
	if from == _new and not _order.is_empty():
		return _order.pop_front()
	return from.pick_random()


func _make_question(_count: int) -> Dictionary:
	var correct := _pick_correct()
	var out: Array[String] = [correct]
	var rest: Array = (_new + (extra if _round > 1 else [])).filter(func(id: String) -> bool: return id != correct)
	rest.shuffle()
	for id: String in rest:
		if out.size() < (2 if _round == 1 else 3) and _fits_choice(id, out):
			out.append(id)
	out.shuffle()
	return {"correct": correct, "choices": out}


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * 2.35, Canal.WATER_Y + 0.03, ROWS[_round - 1]))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	place.call("put", "lotus_leaf", Vector3.ZERO, 0.92, 1.7 * i + _round, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 0.42, 0.05)
	on.rotation.x = -0.72
	node.add_child(on)
	return on


func _medal_size() -> float:
	return 1.02


func _good(i: int) -> void:
	var to: Vector3 = (_marks[i]["rest"] as Transform3D).origin + Vector3(0.0, 0.10, 0.0)
	var leaf := place.call("put", "lotus_leaf", to - Vector3(0.0, 0.10, 0.0), 0.92, 1.7 * i + _round, place) as Node3D
	leaf.visible = false
	stage.call("act", _hero, "Clap", 1.2)
	var face: Node3D = _marks[i]["face"]
	var go := create_tween()
	go.tween_interval(0.55)
	go.tween_property(face, "scale", Vector3.ONE * 0.02, 0.25)
	go.tween_callback(func() -> void: leaf.visible = true)
	go.tween_callback(_hop.bind(to))
	go.tween_interval(1.0)
	go.tween_callback(_round_done)


func _hop(to: Vector3) -> void:
	var from := _duck.position
	_duck.rotation.y = atan2(-(to.z - from.z), to.x - from.x)
	var jump := create_tween()
	jump.tween_method(func(f: float) -> void:
		_duck.position = from.lerp(to, f) + Vector3(0.0, 0.85 * sin(PI * f), 0.0), 0.0, 1.0, 0.55)
	jump.tween_callback(func() -> void:
		place.call("ring", Vector3(to.x, Canal.WATER_Y + 0.02, to.z), 1.6)
		AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/plop.ogg"), 0.3))


## A wrong leaf dips under once.
func _bad(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var y: float = (_marks[i]["rest"] as Transform3D).origin.y
	var dip := create_tween()
	dip.tween_property(node, "position:y", y - 0.12, 0.15)
	dip.tween_property(node, "position:y", y, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	place.call("ring", node.position, 1.3)


func _finish() -> void:
	if _home:
		super._finish()
		return
	_home = true
	_set_marks([])
	var by: Vector3 = (_mother["pos"] as Vector3) + Vector3(-0.75, 0.0, 0.25)
	var from: Array = VIEW
	create_tween().tween_method(func(f: float) -> void:
		stage.call("look", (from[0] as Vector3).lerp(Vector3(0.3, 2.6, 0.2), f), (from[1] as Vector3).lerp(Vector3(0.6, 0.5, -6.0), f), 41.0), 0.0, 1.0, 1.8).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.7).timeout
	_hop(by)
	await get_tree().create_timer(0.9).timeout
	place.call("sparkle", by + Vector3(0.4, 0.8, 0.3), 26)
	_doel.call("say", "duck_home", "", 3.0)
	await get_tree().create_timer(1.4).timeout
	await tell_words(["nahr", "tariq"])
	if is_inside_tree():
		_finish()
