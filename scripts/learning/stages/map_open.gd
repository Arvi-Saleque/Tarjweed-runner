extends "res://scripts/learning/stages/scene.gd"
## Level 1.10 begins: under a mango tree the child opens the old paper. Two leaves have fallen on it;
## a finger takes them away, and under them lie the two new letters.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const PaperMap = preload("res://scripts/learning/stage/paper_map.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const WIDE := [Vector3(1.0, 2.7, 17.4), Vector3(-1.8, 1.3, 8.0), 44.0]
const NEAR := [Vector3(-2.5, 2.45, 13.0), Vector3(-4.15, 0.62, 10.3), 38.0]
const SHEET := Vector3(-4.0, 0.55, 10.7)

var _garden_stage: Control
var _garden: Node3D
var _hero: Node3D
var _paper: Node3D
var _leaves: Array[Node3D] = []
var _gesture: Control
var _off: bool = false


func _build() -> void:
	_garden_stage = _stage()
	Garden.bare = Rect2(-6.4, 9.0, 5.0, 4.4)
	_garden = Garden.build(_garden_stage, false, true)
	Garden.bare = Rect2()
	_hero = _garden.call("add_hero", Vector3(-5.35, 0.0, 10.3), 1.25, 1.25, "Squat")
	_garden_stage.call("add_doel", Vector3(-2.75, 0.0, 10.7), 2.0, 2.9)
	_paper = Node3D.new()
	_paper.position = SHEET
	_paper.rotation = Vector3(0.62, -0.12, 0.0)
	_garden.add_child(_paper)
	PaperMap.build(_garden, _paper, 1.15)
	_paper.scale = Vector3(0.12, 1.0, 1.0)
	for k in 2:
		var x := 0.38 if k == 0 else -0.38
		var glyph := Letters3D.letter(["ط", "ظ"][k], Vector2(0.36, 0.34))
		var lay := Node3D.new()
		lay.rotation.x = -PI * 0.5
		lay.position = Vector3(x, 0.115, -0.08)
		lay.add_child(glyph)
		_garden.call("put", "leaf_medal", Vector3(x, 0.045, -0.08), 0.42, 0.0, _paper)
		_paper.add_child(lay)
		var leaf := _garden.call("put", "big_leaf", Vector3(x, 0.10, -0.06), 0.30, 0.4 - 0.9 * k, _paper) as Node3D
		leaf.scale = Vector3(0.30, 0.10, 0.30)
		_leaves.append(leaf)


func _more() -> void:
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1080, 520))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_garden_stage, WIDE, WIDE, 0.01)
	await _wait(0.8)
	_look(_garden_stage, WIDE, NEAR, 3.2)
	await _wait(2.8)
	_doel.call("say", "s110_open_1", "", 3.6)
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	create_tween().tween_property(_paper, "scale:x", 1.0, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _wait(1.1)
	_garden_stage.call("play_anim", _hero, ["SquatPoint"] as Array[String])
	await _say("s110_open_2", 4.4)
	for k in 2:
		await _sweep(k)
		if _over:
			return
	await _say("s110_open_3", 3.4)
	if not _over:
		_end(finished)


## A leaf goes with the finger, off the paper.
func _sweep(k: int) -> void:
	var leaf := _leaves[k]
	_off = false
	var spot := func() -> Vector2: return _on_board(_garden_stage, leaf.global_position - _garden.global_position)
	var side := 1.0 if k == 0 else -1.0
	var goal := func() -> Rect2: return Rect2((spot.call() as Vector2) + Vector2(side * 330.0 - 150.0, -150.0), Vector2(300, 300))
	var from: Rect2 = goal.call()
	_gesture.call("start_drag", spot, from, func() -> void: _off = true)
	while not _off and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over:
		return
	AudioManager.play_coin_sound()
	var away := create_tween()
	away.tween_property(leaf, "position", leaf.position + Vector3(side * 1.9, 0.5, 0.3), 0.6).set_trans(Tween.TRANS_SINE)
	away.parallel().tween_property(leaf, "rotation:y", leaf.rotation.y + 2.0, 0.6)
	away.tween_callback(func() -> void: leaf.visible = false)
	var glyph := (leaf.global_position - _garden.global_position)
	_garden.call("sparkle", glyph + Vector3(0.0, 0.2, 0.1), 14)
	ListenManager.play_letter_sound(["16_taa", "17_zaa"][k])
	await _wait(1.6)


func _book_at() -> Vector2:
	return _on_board(_garden_stage, SHEET)


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_book_at()) < 280.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _book_at(), t, 60.0)
