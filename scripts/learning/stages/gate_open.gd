extends "res://scripts/learning/stages/scene.gd"
## Level 1.11 begins at the gate of the mango garden: leaves hang over its two boards. A finger takes them
## away, the letters are heard, and the way into the garden is free.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const MapEnd = preload("res://scripts/learning/stages/map_end.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const WIDE := [Vector3(-2.2, 2.6, 18.8), Vector3(0.2, 1.7, 9.0), 44.0]
const NEAR := [Vector3(-0.3, 2.35, 15.6), Vector3(-0.1, 2.05, 9.6), 40.0]
const INSIDE := [Vector3(0.0, 2.4, 8.4), Vector3(0.0, 1.5, -2.0), 46.0]
const LETTERS: Array[String] = ["18_ain", "19_ghain"]

var _garden_stage: Control
var _garden: Node3D
var _hero: Node3D
var _gate: Node3D
var _covers: Array = [[], []]
var _gesture: Control
var _off: bool = false


func _build() -> void:
	_garden_stage = _stage()
	_garden = Garden.build(_garden_stage, false, true)
	_gate = MapEnd.gate(_garden, Vector3(0.0, 0.0, 10.4), true, 1.30)
	var k := 0
	for one: Node in _gate.get_children():   # the gate, then for each side: its frame and two leaves
		if one.name.begins_with("Face") or one is Node3D and one.get_child_count() > 0 and one != _gate.get_child(0):
			var glyph := Letters3D.letter(str(ListenManager.get_letter(LETTERS[k]).get("letter", "")), Vector2(0.52, 0.50))
			var lay := Node3D.new()
			lay.rotation.x = -PI * 0.5
			lay.position.y = 0.06
			lay.add_child(glyph)
			one.add_child(lay)
			k += 1
		elif k > 0 and one != _gate.get_child(0):
			(_covers[k - 1] as Array).append(one)
	_hero = _garden.call("add_hero", Vector3(-1.95, 0.0, 12.2), 2.3, 1.25)
	_garden_stage.call("add_doel", Vector3(1.75, 0.0, 12.2), 2.1, 2.5)


func _more() -> void:
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 400.0)
	_doel.call("set_home", Vector2(1190, 800))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_garden_stage, WIDE, WIDE, 0.01)
	await _wait(0.8)
	_look(_garden_stage, WIDE, NEAR, 3.0)
	await _wait(2.6)
	await _say("s111_open_1", 4.0)
	for k in 2:
		await _uncover(k)
		if _over:
			return
	_garden_stage.call("act", _hero, "Celebrate", 1.6)
	await _say("s111_open_2", 3.4)
	if _over:
		return
	_look(_garden_stage, NEAR, INSIDE, 3.0)
	await _wait(3.0)
	if not _over:
		_end(finished)


func _uncover(k: int) -> void:
	var leaves: Array = _covers[k]
	_off = false
	var spot := func() -> Vector2: return _on_board(_garden_stage, (leaves[0] as Node3D).global_position - _garden.global_position)
	var at: Vector2 = spot.call()
	var side := 1.0 if k == 0 else -1.0
	_gesture.call("start_drag", spot, Rect2(at + Vector2(side * 300.0 - 140.0, 40.0), Vector2(280, 280)), func() -> void: _off = true)
	while not _off and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over:
		return
	AudioManager.play_coin_sound()
	for q in leaves.size():
		var leaf: Node3D = leaves[q]
		var fall := create_tween()
		fall.tween_property(leaf, "position", leaf.position + Vector3(side * (0.7 + 0.3 * q), -1.75, 0.9), 0.9 + 0.2 * q).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		fall.parallel().tween_property(leaf, "rotation", Vector3(0.1, 2.0 * side, 0.2), 0.9)
	_garden.call("sparkle", (leaves[0] as Node3D).global_position - _garden.global_position + Vector3(0.0, 0.2, 0.3), 16)
	await _wait(0.5)
	ListenManager.play_letter_sound(LETTERS[k])
	await _wait(1.5)
