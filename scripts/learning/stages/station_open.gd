extends "res://scripts/learning/stages/scene.gd"
## Level 1.13 begins at the little station: the train comes in; the child touches the engine and it whistles.

const Train = preload("res://scripts/learning/activities/train_stage.gd")
const TrainSet = preload("res://scripts/learning/stage/train_set.gd")
const WIDE := [Vector3(-2.4, 3.2, 12.0), Vector3(0.6, 1.5, -0.6), 44.0]
const NEAR := [Vector3(1.6, 2.2, 8.6), Vector3(1.2, 1.2, 0.0), 42.0]

var _rail_stage: Control
var _rail: Node3D
var _train: Node3D
var _hero: Node3D


func _build() -> void:
	_rail_stage = _stage()
	_rail = Train.build(_rail_stage)
	_train = TrainSet.build(_rail, Vector3(-19.0, 0.0, 0.0), ["car_coach_red", "car_coach_blue", "car_coach_red", "car_flowers"])
	_hero = _rail.call("add_hero", Vector3(-1.4, 0.0, 2.6), 2.6, 1.12)
	_rail_stage.call("add_doel", Vector3(-0.3, 0.0, 2.9), 1.8, 1.2)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(470, 500))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_rail_stage, WIDE, WIDE, 0.01)
	TrainSet.sound("whistle", 0.02)
	_rail.call("signal_go", true)
	create_tween().tween_property(_train, "position:x", 2.6, 4.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _wait(3.0)
	_look(_rail_stage, WIDE, NEAR, 2.6)
	await _wait(1.8)
	TrainSet.sound("steam")
	_rail.call("signal_go", false)
	_rail_stage.call("act", _hero, "Wave", 1.6)
	await _say("s113_open_1", 4.0)
	if _over:
		return
	_doel.call("say", "s113_open_2", "", 3.0)
	await _wait_for_touch()
	if _over:
		return
	TrainSet.sound("whistle", 0.02)
	for k in 8:
		_rail.call("puff", _train.position + Vector3(0.6, 0.2, 0.55 * (1.0 if k % 2 == 0 else -1.0)), Vector3(randf_range(-0.3, 0.8), 0.2, 1.1), 0.5, 1.3, Color(1, 1, 1, 0.75))
	_rail_stage.call("act", _hero, "Celebrate", 1.6)
	await _wait(2.4)
	if not _over:
		_end(finished)


func _fly_at() -> Vector2:
	return _on_board(_rail_stage, _train.position + Vector3(0.1, 0.9, 0.3))


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_fly_at()) < 300.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _fly_at(), t, 60.0)
