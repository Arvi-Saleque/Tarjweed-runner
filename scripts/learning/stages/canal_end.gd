extends "res://scripts/learning/stages/scene.gd"
## Level 1.5 ends: both signs stand; Doel flies over the water to the bamboo, and beside the
## jetty a boat rocks: the next level's journey.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const START := [Vector3(-3.6, 2.2, 9.6), Vector3(-0.2, 1.1, 2.0), 42.0]
const FAR := [Vector3(2.9, 2.7, 3.2), Vector3(5.4, 0.8, -8.2), 38.0]
const BOAT := [Vector3(2.7, 2.1, 7.4), Vector3(6.0, 0.4, 0.4), 40.0]

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _bird: Node3D


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_hero = _canal.call("add_hero", Vector3(-2.6, 0.2, 4.6), 0.55, 1.34)
	_bird = _canal_stage.call("add_doel", Vector3(-1.5, 0.2, 5.2), 2.3, 0.35)
	for k in 2:
		var x := 0.95 - 1.55 * k
		_canal.call("put", "sign_pole", Vector3(x, 0.15, 3.7), 1.0, 0.0, _canal)
		var plate := Letters3D.sign(_canal_stage, str(ListenManager.get_letter(["08_dal", "09_dhal"][k]).get("letter", "")), 1.0)
		_canal.add_child(plate)
		plate.position = Vector3(x, 1.31, 3.85)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(500, 560))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_canal_stage, START, START, 0.01)
	await _wait(0.8)
	_canal_stage.call("act", _hero, "Point", 2.2)
	_look(_canal_stage, START, FAR, 3.4)
	var from := _bird.position
	_canal_stage.call("act", _bird, "WingCelebrate", 3.2)
	create_tween().tween_method(func(f: float) -> void: _bird.position = from.lerp(Canal.BAMBOO + Vector3(-0.6, 1.95, -0.9), f) + Vector3(0.0, 1.3 * sin(PI * f), 0.0), 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	await _wait(4.4)
	if _over:
		return
	_look(_canal_stage, FAR, BOAT, 2.4)
	await _wait(1.8)
	for k in 3:
		_canal.call("ring", Canal.BOAT + Vector3(0.4 * k - 0.4, 0.0, 0.6), 1.6, 2.0)
	await _say("s15_end_1", 3.0)
	await _say("s15_end_2", 4.4)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
