extends "res://scripts/learning/stages/scene.gd"
## Level 1.11 ends: high in a tree hangs a red and green kite with a golden star, its tail torn. The wind
## shakes it loose and it sails down to the child: the next level begins with it.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const START := [Vector3(1.8, 2.4, 17.4), Vector3(-0.6, 1.5, 9.0), 42.0]
const UP := [Vector3(0.9, 1.9, 15.4), Vector3(-4.8, 3.5, 8.4), 42.0]
const DOWN := [Vector3(0.7, 1.9, 15.0), Vector3(-0.35, 1.15, 10.0), 40.0]

var _garden_stage: Control
var _garden: Node3D
var _hero: Node3D
var _kite: Node3D


func _build() -> void:
	_garden_stage = _stage()
	_garden = Garden.build(_garden_stage, false, true)
	_hero = _garden.call("add_hero", Vector3(-0.95, 0.0, 10.7), 0.6, 1.25)
	_garden_stage.call("add_doel", Vector3(1.35, 0.0, 11.4), 2.0, 2.6)
	_kite = Kite.build(_garden, 1.0, true)
	_kite.position = Vector3(-6.0, 3.9, 10.6)
	_kite.rotation = Vector3(0.3, 0.5, 0.6)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1050, 560))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_garden_stage, START, START, 0.01)
	await _wait(1.0)
	_look(_garden_stage, START, UP, 2.4)
	await _wait(2.0)
	await _say("s111_end_1", 3.6)
	if _over:
		return
	_look(_garden_stage, UP, DOWN, 3.0)
	var from := _kite.position
	var to := Vector3(0.15, 1.0, 11.6)
	create_tween().tween_method(func(f: float) -> void:
		_kite.position = from.lerp(to, f) + Vector3(1.0 * sin(f * 9.0) * (1.0 - f), 0.6 * sin(f * 7.0) * (1.0 - f), 0.4 * cos(f * 8.0) * (1.0 - f))
		_kite.rotation = Vector3(0.3 * (1.0 - f) - 0.25, lerpf(0.5, 0.1, f), 0.6 * cos(f * 9.0) * (1.0 - f)), 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	await _wait(3.4)
	_garden_stage.call("act", _hero, "Surprise", 1.4)
	await _say("s111_end_2", 4.2)
	if _over:
		return
	await _say("s111_end_3", 5.0)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
