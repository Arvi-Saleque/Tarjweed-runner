extends "res://scripts/learning/stages/scene.gd"
## Level 1.13 ends: the postman's bag stands on the platform, the train whistles and goes on; behind the station lies the field of the fair. The
## sweet shop is there, and out of its sack sugar runs over the ground: the next level.

const Train = preload("res://scripts/learning/activities/train_stage.gd")
const TrainSet = preload("res://scripts/learning/stage/train_set.gd")
const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const START := [Vector3(-1.0, 2.6, 10.4), Vector3(1.0, 1.5, 0.0), 44.0]
const FAIR := [Vector3(-2.0, 4.2, 9.4), Vector3(0.0, 3.4, -8.0), 52.0]
const SWEET := [Vector3(1.9, 1.9, 0.6), Vector3(3.2, 0.9, -7.0), 44.0]
const SACK := Vector3(2.3, 0.0, -5.6)

var _rail_stage: Control
var _rail: Node3D
var _train: Node3D
var _hero: Node3D
var _fair_stage: Control
var _fair: Node3D
var _pours: bool = false
var _wait_drop: float = 0.0


func _build() -> void:
	_fair_stage = _stage()
	_fair = Fair.build(_fair_stage)
	_fair.call("put", "sugar_sack", SACK, 1.0, 0.7, _fair)
	_rail_stage = _stage()
	_rail = Train.build(_rail_stage)
	_train = TrainSet.build(_rail, Vector3(2.4, 0.0, 0.0), ["car_coach_red", "car_coach_blue", "car_coach_red", "car_flowers"])
	_hero = _rail.call("add_hero", Vector3(-0.8, 0.0, 2.8), 2.8, 1.12)
	_rail.call("put", "post_bag", Vector3(-1.9, 0.0, 2.9), 0.95, 0.3, _rail)
	_rail_stage.call("add_doel", Vector3(0.4, 0.0, 3.0), 1.8, 1.2)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(470, 500))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_fair_stage.visible = false
	_fair_stage.call("freeze", true)
	_look(_rail_stage, START, START, 0.01)
	await _wait(0.8)
	TrainSet.sound("whistle", 0.02)
	_rail.call("signal_go", true)
	_rail_stage.call("act", _hero, "Wave", 3.0)
	create_tween().tween_property(_train, "position:x", 26.0, 4.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _say("s113_end_4", 3.6)
	if _over:
		return
	await _change(_rail_stage, _fair_stage, Color("FFF4DC"), func() -> void: _look(_fair_stage, FAIR, FAIR, 0.01))
	await _wait(1.0)
	await _say("s113_end_2", 3.0)
	if _over:
		return
	_pours = true
	_look(_fair_stage, FAIR, SWEET, 3.0)
	await _wait(2.6)
	await _say("s113_end_3", 4.4)
	if _over:
		return
	await _say("s113_end_5", 4.8)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _process(delta: float) -> void:
	super._process(delta)
	if _pours:
		_wait_drop -= delta
		if _wait_drop <= 0.0:
			_wait_drop = 0.05
			_fair.call("_drop", SACK + Vector3(0.30, 0.30, 0.36), Vector3(0.35 + 0.3 * randf(), 0.3, 0.4 + 0.3 * randf()), 0.8, 0.045, Color(1, 1, 1))
