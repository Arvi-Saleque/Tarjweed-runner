extends "res://scripts/learning/stages/scene.gd"
## Level 1.6 ends at sunset: the boat comes home with its bamboo, the bamboo maker is glad, and as
## it grows dark a first small light glows in the grass: the next level's riddle.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const COME := [Vector3(-3.0, 2.3, 7.6), Vector3(-1.6, 0.8, -1.6), 42.0]
const MEET := [Vector3(-0.6, 2.2, 8.2), Vector3(1.4, 0.95, 1.6), 40.0]
const GRASS := [Vector3(-3.6, 1.25, 7.4), Vector3(-2.6, 0.55, 4.0), 38.0]

var _canal_stage: Control
var _canal: Node3D
var _boat: Node3D
var _glows: Node3D
var _maker: Dictionary


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_canal.get("boat").visible = false
	_canal.call("dusk", 0.75)
	_boat = RowBoat.build(_canal_stage, _canal, Vector3(-9.0, 0.0, -2.4), -PI * 0.5, 1.15)
	for k in 4:
		_boat.call("load_up", _canal.call("put", "bamboo_bundle", Vector3(-9.0, 0.4, -2.4), 1.0, 0.0, _canal), 0.05)
	_maker = _canal.call("add_maker", Vector3(2.75, 0.2, 3.4), -35.0)
	_glows = _canal.call("add_glows", [Vector3(-3.0, 0.75, 4.3), Vector3(-1.9, 0.95, 4.0), Vector3(-3.9, 1.05, 3.8)])
	_glows.visible = false
	_canal.call("send_away", "butterfly")


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(520, 540))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_canal_stage, COME, COME, 0.01)
	_boat.call("go", [Vector3(-4.0, 0.0, -2.2), Vector3(-0.6, 0.0, 0.3), Vector3(0.7, 0.0, 1.0)], 6.0)
	create_tween().tween_method(func(k: float) -> void: _canal.call("dusk", k), 0.75, 1.0, 5.0)
	await _wait(3.0)
	_look(_canal_stage, COME, MEET, 3.2)
	await _wait(3.4)
	if _over:
		return
	_canal.get("life").call("play", _maker, "wave")
	await _tell("মিস্ত্রি", "s16_end_1", 5.0)
	if _over:
		return
	for k in 4:   # from the boat to the bank
		var bundle: Node3D = (_boat.get("bundles") as Array)[3 - k]
		bundle.reparent(_canal)
		var from := bundle.transform
		var to := Transform3D(Basis(Vector3.UP, 0.25).scaled(Vector3.ONE * 0.72), Vector3(-1.75, 0.20, 3.35) + [Vector3(0, 0, 0.56), Vector3.ZERO, Vector3(0, 0.42, 0.28), Vector3(-1.35, 0, 0.45)][k])
		var fly := create_tween()
		fly.tween_interval(0.35 * k)
		fly.tween_method(func(f: float) -> void:
			bundle.transform = from.interpolate_with(to, f)
			bundle.position.y += 1.1 * sin(PI * f), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	_canal.get("life").call("play", _maker, "talk")
	await _wait(2.4)
	_hush_teller()
	create_tween().tween_method(func(k: float) -> void: _canal.call("night", k), 0.0, 0.55, 3.4)
	await _say("s16_end_2", 4.6)
	if _over:
		return
	_look(_canal_stage, MEET, GRASS, 2.4)
	await _wait(1.8)
	_glows.visible = true
	_canal_stage.call("act", _boat.get("doel"), "Surprise", 1.6)
	await _say("s16_end_3", 3.4)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
