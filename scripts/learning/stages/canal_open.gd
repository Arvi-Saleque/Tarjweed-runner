extends "res://scripts/learning/stages/scene.gd"
## Level 1.5 begins: along the cart's track the child comes to the canal. Doel sees the
## bamboo on the other side, and two great leaves come floating.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const WordCard = preload("res://scripts/learning/stages/word_card.gd")
const NEAR := [Vector3(-2.2, 1.55, 8.3), Vector3(-2.6, 0.95, 2.6), 40.0]
const FAR := [Vector3(1.4, 2.3, 4.6), Vector3(5.2, 0.9, -8.0), 38.0]
const HIGH := [Vector3(-0.2, 4.6, 10.4), Vector3(0.0, 0.2, -0.6), 42.0]

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _bird: Node3D
var _leaves: Array[Node3D] = []
var _go: Button


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_hero = _canal.call("add_hero", Vector3(-3.35, 0.2, 4.35), 0.95, 1.34, "Squat")
	_bird = _canal_stage.call("add_doel", Vector3(-6.5, 3.6, 3.0), 2.3, -0.4)
	for k in 2:
		_leaves.append(_canal.call("put", "lotus_leaf", Vector3(-1.7 + 3.1 * k, Canal.WATER_Y + 0.02, -9.0), 1.15, 2.0 * k, _canal))
		_leaves[k].visible = false


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(900, 560))
	_doel.set("bubble_offset", Vector2(-60, -330))
	var view: Array = _canal.get("view")
	_look(_canal_stage, view, NEAR, 3.6)
	_fly(_canal.get("doel_home"), 2.2)
	await _wait(3.0)
	await _say("s15_open_1", 4.2, func() -> void:
		_canal_stage.call("act", _bird, "Surprise", 1.4)
		_canal_stage.call("play_anim", _hero, ["SquatPoint"] as Array[String]))
	if _over:
		return
	_look(_canal_stage, NEAR, FAR, 2.6)
	await _wait(1.6)
	await _say("s15_open_2", 5.6)
	if _over:
		return
	_look(_canal_stage, FAR, HIGH, 2.4)
	_canal_stage.call("play_anim", _hero, ["Squat"] as Array[String])
	for k in 2:
		var leaf := _leaves[k]
		leaf.visible = true
		leaf.position = Vector3(-7.5 + 1.5 * k, Canal.WATER_Y + 0.02, -3.2 + 0.8 * k)
		var come := create_tween()
		come.tween_property(leaf, "position", Vector3(-1.7 + 3.1 * k, Canal.WATER_Y + 0.02, 0.2 - 0.3 * k), 5.0 + 0.5 * k).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		come.parallel().tween_property(leaf, "rotation:y", leaf.rotation.y + 1.6, 5.0)
	await _wait(2.0)
	await _say("s15_open_3", 3.6)
	if _over:
		return
	_go = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	_go.name = "Go"
	_go.position = Vector2(640, 744)
	_go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(_go)
	KidUI.breathe(_go, 0.03, 1.6)


## Doel flies in a bow to `to`.
func _fly(to: Vector3, seconds: float) -> void:
	var from := _bird.position
	_canal_stage.call("act", _bird, "WingCelebrate", seconds)
	var go := create_tween()
	go.tween_method(func(f: float) -> void: _bird.position = from.lerp(to, f) + Vector3(0.0, 0.7 * sin(PI * f), 0.0), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)
	go.tween_property(_bird, "rotation:y", 0.35, 0.3)
