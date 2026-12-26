extends "res://scripts/learning/stages/scene.gd"
## আজ আমি ভালো কাজ করব (level 1.9) - what the story asks of us, done with the hands: a leaf is taken off the
## ants' way, a thirsty plant gets water, a friend gets the fallen books back. No letters, no
## marks; a finger is enough, and a tap does it too.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const LEAF := {"at": Vector3(0.05, 0.05, 13.1), "view": [Vector3(-0.4, 1.9, 16.2), Vector3(-0.3, 0.25, 12.2), 38.0]}
const PLANT := {"at": Vector3(-5.6, 0.0, 6.4), "view": [Vector3(-3.4, 2.0, 11.4), Vector3(-5.2, 0.7, 6.2), 38.0]}
const FRIEND := {"at": Vector3(1.2, 0.0, 3.0), "view": [Vector3(2.7, 2.5, 8.2), Vector3(0.4, 0.55, 2.8), 38.0]}

var _garden_stage: Control
var _garden: Node3D
var _hero: Node3D
var _leaf: Node3D
var _can: Node3D
var _plants: Array[Node3D] = []
var _friend: Dictionary
var _books: Array[Node3D] = []
var _gesture: Control
var _done_: bool = false


func _build() -> void:
	_garden_stage = _stage()
	Garden.bare = Rect2(-7.4, 5.0, 4.0, 4.0)
	_garden = Garden.build(_garden_stage)
	Garden.bare = Rect2()
	_hero = _garden.call("add_hero", Vector3(-2.6, 0.0, 12.9), 1.2, 1.2)
	_leaf = _garden.call("put", "big_leaf", LEAF["at"], 0.52, 0.5, _garden)
	for k in 5:
		_garden.get("life").add("ant", Vector3(-2.35 + 0.42 * k, 0.02, 13.35 - 0.05 * k), "stay", {"size": 0.42, "yaw": 1.5, "clips": ["look", "idle"], "far": false})
	_plants.append(_garden.call("put", "plant_sprout", PLANT["at"], 1.5, 0.0, _garden))
	_plants.append(_garden.call("put", "plant_big", PLANT["at"], 1.5, 0.0, _garden))
	_plants.append(_garden_stage.call("add_nature", "flower_red", PLANT["at"], 1.5, 0.0, _garden))
	_plants[1].visible = false
	_plants[2].visible = false
	_can = _garden.call("put", "water_can", PLANT["at"] + Vector3(2.3, 0.0, 1.0), 1.15, PI, _garden)
	_garden.get("life").add("student_boy", FRIEND["at"] + Vector3(0.6, 0.0, -0.6), "stay", {"face": 0, "size": 1.15, "clips": ["look", "idle"]})
	_garden.get("life").call("ready_up")
	_friend = (_garden.get("life").list as Array)[-1]
	for k in 3:
		_books.append(_garden.call("put", "kid_book", FRIEND["at"] + [Vector3(-1.9, 0.02, 0.9), Vector3(-0.7, 0.02, 1.5), Vector3(-1.5, 0.02, -0.4)][k], 1.5, [0.4, -0.7, 1.3][k], _garden))


func _more() -> void:
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)


func _play() -> void:
	_doel.call("set_bubble_width", 400.0)
	_doel.call("set_home", Vector2(170, 780))
	_doel.set("bubble_offset", Vector2(-60, -360))
	_look(_garden_stage, LEAF["view"], LEAF["view"], 0.01)
	await _wait(0.8)
	await _say("deed_1", 3.6)
	await _carry(_leaf, LEAF["at"] + Vector3(1.9, 0.0, -1.7), 0.25)
	if _over:
		return
	for ant: Dictionary in _garden.get("life").list:
		if ant["kind"] == "ant":
			_garden.get("life").call("play", ant, "walk")
			ant["wait"] = 90.0
			ant["yaw"] = 1.5
			_march(ant)
	await _good()
	if _over:
		return
	_look(_garden_stage, LEAF["view"], PLANT["view"], 2.0)
	_hero.position = PLANT["at"] + Vector3(-1.5, 0.0, 0.6)
	await _wait(1.8)
	await _say("deed_2", 3.0)
	await _carry(_can, PLANT["at"] + Vector3(0.75, 0.85, 0.15), 0.0)
	if _over:
		return
	var tilt := create_tween()
	tilt.tween_property(_can, "rotation:z", 0.75, 0.4)
	for k in 16:
		await _wait(0.09)
		if _over:
			return
		_garden.call("_drop", PLANT["at"] + Vector3(0.05 + 0.14 * randf(), 1.15, 0.1 * randf()), Vector3(-0.35 * randf(), -0.4, 0.1), 0.7, 0.07, Color(0.70, 0.90, 1.0))
	for k in 2:
		_plants[k].visible = false
		_plants[k + 1].visible = true
		_plants[k + 1].scale = Vector3.ONE * 0.4
		create_tween().tween_property(_plants[k + 1], "scale", Vector3.ONE * 1.5, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_garden.call("sparkle", PLANT["at"] + Vector3(0.0, 0.8, 0.2), 14)
		await _wait(0.8)
	create_tween().tween_property(_can, "rotation:z", 0.0, 0.4)
	await _good()
	if _over:
		return
	_look(_garden_stage, PLANT["view"], FRIEND["view"], 2.0)
	_hero.position = FRIEND["at"] + Vector3(-2.9, 0.0, 0.2)
	await _wait(1.8)
	await _say("deed_3", 3.4)
	for k in 3:
		await _carry(_books[k], FRIEND["at"] + Vector3(0.55, 0.62 + 0.19 * k, -0.05), 0.0)
		if _over:
			return
	_garden.get("life").call("play", _friend, "wave")
	await _good()
	if _over:
		return
	await _say("deed_done", 4.0)
	if not _over:
		_end(finished)


## The ants go on along their way.
func _march(ant: Dictionary) -> void:
	var from: Vector3 = ant["pos"]
	create_tween().tween_method(func(f: float) -> void: ant["pos"] = from + Vector3(3.6 * f, 0.0, -0.2 * f), 0.0, 1.0, 5.0)


## A thing goes with the finger to its place (or there by itself, at a tap).
func _carry(thing: Node3D, to: Vector3, lift: float) -> void:
	var goal := func() -> Rect2:
		var c := _on_board(_garden_stage, to)
		return Rect2(c - Vector2(110, 110), Vector2(220, 220))
	_done_ = false
	var from := thing.position
	_gesture.call("start_drag", func() -> Vector2: return _on_board(_garden_stage, thing.position + Vector3(0.0, 0.15, 0.0)), goal, func() -> void: _done_ = true,
		func(at: Vector2) -> void:
			var spot: Vector3 = _garden_stage.call("ground_point", at * _root.scale.x + _root.position, 0.0)
			thing.position = Vector3(spot.x, maxf(from.y, 0.12) + lift, spot.z))
	while not _done_ and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over:
		return
	var land := create_tween()
	land.tween_property(thing, "position", to, 0.35).set_trans(Tween.TRANS_SINE)
	AudioManager.play_coin_sound()
	await _wait(0.4)


func _good() -> void:
	_garden_stage.call("act", _hero, "Clap", 1.6)
	_doel.call("say", VoiceLines.pick_right(), "", 1.6)
	_garden.call("sparkle", _hero.position + Vector3(0.0, 1.9, 0.3), 20)
	await _wait(1.8)
